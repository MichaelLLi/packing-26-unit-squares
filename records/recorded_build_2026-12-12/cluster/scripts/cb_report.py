"""cb_report.py COPY REPO OUT [--pilot] -- tables and tallies of the clean build from a copy of the home records.

COPY is a copy of $H (records/, plan/, setup/, state/, final/); REPO is a clone at the run's commit.
Writes OUT/attempts.tsv (one line per attempt), OUT/modules.tsv (one line per task: its last attempt),
OUT/tally.json, and prints a summary.  Host names are replaced by host-<8 hex digits> already in the records;
the home path is replaced by <HOME> in commands.
"""
import os, sys, json, glob, csv, re, collections, gzip

COPY, REPO, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
PILOT = '--pilot' in sys.argv
HOME = '<HOME_ROOT>/'
os.makedirs(OUT, exist_ok=True)


def anon(s):
    s = str(s)
    s = re.sub(r'<HOME_ROOT>/[^/\s]+', '<HOME>', s)
    return s


atts = []
for f in sorted(glob.glob(os.path.join(COPY, 'records', 'att.*.jsonl'))):
    for ln in open(f, encoding='utf-8'):
        if ln.strip():
            atts.append(json.loads(ln))
steps = collections.defaultdict(list)
for f in sorted(glob.glob(os.path.join(COPY, 'records', 'steps.*.jsonl'))):
    for ln in open(f, encoding='utf-8'):
        if ln.strip():
            s = json.loads(ln)
            steps[(s['task'], s['attempt'])].append(s)
atts.sort(key=lambda a: (a['start'], a['task'], a['attempt']))
plan_tasks = None
dbp = os.path.join(COPY, 'state', 'q.db.copy')
lost = []
if os.path.exists(dbp):
    import sqlite3
    c = sqlite3.connect(dbp)
    plan_tasks = {r[0]: dict(kind=r[1], state=r[2], attempts=r[3], pilot=r[4], est=r[5]) for r in c.execute('SELECT id, kind, state, attempts, pilot, est FROM tasks')}
    # attempts recorded in the database without a record line (reaped as lost: the worker ended without writing)
    have = set((a['task'], a['attempt']) for a in atts)
    for t, n, w, st, en, status, det in c.execute('SELECT task, n, worker, start, end, status, detail FROM attempts'):
        if (t, n) not in have:
            lost.append(dict(task=t, attempt=n, worker=w, status=status, detail=det))
# records of the facts
last = {}
for ln in open(os.path.join(REPO, 'lean_facts', 'records', 'exclusion_L3', 'facts_master.tsv')):
    w = ln.rstrip('\n').split('\t')
    if len(w) >= 7:
        last[w[0]] = w
tf = {r['module']: r for r in csv.DictReader(open(os.path.join(REPO, 'lean_facts', 'records', 'trees_L5', 'tree_facts.tsv'), encoding='utf-8'), delimiter='\t')}
cols = ['task', 'kind', 'attempt', 'status', 'start_utc', 'end_utc', 'wall_s', 'cpu_s', 'lean_exit', 'lean_output_bytes', 'lean_wall_s', 'lean_cpu_s',
        'lean_peak_rss_kb', 'olean_sha256', 'olean_bytes', 'olean_equal_to_record', 'certificate_sha256', 'certificate_equal_to_record', 'host', 'worker_job', 'lean_command', 'lean_cwd', 'lean_env']
rows = []
for a in atts:
    d = a.get('detail') or {}
    ls = [s for s in steps[(a['task'], a['attempt'])] if s['step'] == 'lean']
    s = ls[-1] if ls else {}
    rows.append([a['task'], a['kind'], a['attempt'], a['status'], a['start'], a['end'], a['wall_s'], a['cpu_s'], s.get('exit', ''), s.get('out_bytes', ''),
                 s.get('wall_s', ''), round(s['user_s'] + s['sys_s'], 2) if s else '', s.get('maxrss_kb', ''), d.get('olean_sha256', ''), d.get('olean_bytes', ''),
                 d.get('olean_equal', ''), d.get('cert_sha256', d.get('sha256', '')), d.get('cert_equal', ''), a['host'], a['worker'],
                 anon(s.get('cmd', '')), anon(s.get('cwd', '')), anon(json.dumps(s.get('env', {})))])
with open(os.path.join(OUT, 'attempts.tsv'), 'w', encoding='utf-8', newline='\n') as f:
    f.write('\t'.join(cols) + '\n')
    for r in rows:
        f.write('\t'.join(str(x) for x in r) + '\n')
# last attempt per task
lastatt = {}
for a in atts:
    if a['task'] not in lastatt or a['attempt'] > lastatt[a['task']]['attempt']:
        lastatt[a['task']] = a
nat = collections.Counter(a['task'] for a in atts)
T = dict(attempts=len(atts), attempts_without_record_line=len(lost), tasks_with_attempts=len(lastatt),
         tasks_with_more_than_one_attempt=sorted(t for t, n in nat.items() if n > 1), by_kind={})
kinds = collections.defaultdict(list)
for t, a in lastatt.items():
    kinds[a['kind']].append(a)
for k, L in sorted(kinds.items()):
    st = collections.Counter(a['status'] for a in L)
    e = dict(tasks=len(L), status=dict(st))
    if k in ('exc', 'tmod', 'tcls', 'idx', 'idxall', 'final'):
        ok = [a for a in L if a['status'] == 'OK']
        e['compiled'] = len(ok)
        e['olean_equal'] = sum(1 for a in ok if a['detail'].get('olean_equal') is True)
        e['olean_different'] = sum(1 for a in ok if a['detail'].get('olean_equal') is False)
        e['lean_cpu_h'] = round(sum(a['detail'].get('lean_cpu_s', 0) or 0 for a in ok) / 3600, 2)
        e['different_list'] = sorted(a['task'] for a in ok if a['detail'].get('olean_equal') is False)[:50]
    if k in ('exc', 'treg'):
        e['cert_equal'] = sum(1 for a in L if a['detail'].get('cert_equal') is True)
        e['cert_different'] = sorted(a['task'] for a in L if a['detail'].get('cert_equal') is False)
    if k == 'tgen':
        e['sources_equal_classes'] = sum(1 for a in L if a['status'] == 'OK')
    e['cpu_h_all_attempts'] = round(sum(a['cpu_s'] for a in atts if a['kind'] == k) / 3600, 2)
    T['by_kind'][k] = e
T['cpu_h_all_attempts'] = round(sum(a['cpu_s'] for a in atts) / 3600, 2)
T['hosts'] = sorted(set(a['host'] for a in atts))
T['workers'] = len(set(a['worker'] for a in atts))
if atts:
    T['first_start'] = min(a['start'] for a in atts); T['last_end'] = max(a['end'] for a in atts)
# exclusion facts: speed against the records
ratio = []
for a in kinds.get('exc', []):
    if a['status'] == 'OK':
        rec = float(last[a['task'][4:]][5] or 0)
        if rec > 0:
            ratio.append((a['detail']['lean_cpu_s'], rec))
if ratio:
    T['exc_lean_cpu_over_recorded'] = round(sum(x for x, _ in ratio) / sum(y for _, y in ratio), 3)
    T['exc_n_ratio'] = len(ratio)
if plan_tasks:
    T['database'] = {'%s %s' % k: n for k, n in collections.Counter((v['kind'], v['state']) for v in plan_tasks.values()).most_common()}
    # projection: recorded estimates of the tasks not yet done, times the measured ratio
    if 'exc_lean_cpu_over_recorded' in T:
        rem = sum(v['est'] for v in plan_tasks.values() if v['state'] != 'ok' and v['kind'] in ('exc', 'tmod', 'tcls', 'treg', 'idx'))
        T['remaining_recorded_cpu_h'] = round(rem / 3600, 1)
T['lost_attempts'] = lost[:50]
json.dump(T, open(os.path.join(OUT, 'tally.json'), 'w'), indent=1)
print(json.dumps({k: v for k, v in T.items() if k not in ('tasks_with_more_than_one_attempt', 'lost_attempts')}, indent=1)[:6000])
print('tasks with more than one attempt', len(T['tasks_with_more_than_one_attempt']), T['tasks_with_more_than_one_attempt'][:20])
