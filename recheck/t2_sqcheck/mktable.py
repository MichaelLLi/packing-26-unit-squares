"""Table and tallies of the split-certificate re-check (helper e2a).

Usage: python mktable.py work.json records_dir split_certs.csv

Reads the worklist (882 certificates with splits, from c1's records) and my records (records/*.jsonl, one JSON line
per class, written by e2a_run.py).  Writes one CSV row per certificate of the worklist and prints the tallies per
board.  A certificate without a record has empty result columns and status "not run".
"""
import sys, json, glob, os, csv, collections

work = json.load(open(sys.argv[1])); recdir = sys.argv[2]; outcsv = sys.argv[3]
recs = {}; bad = 0; dup = 0
for f in sorted(glob.glob(os.path.join(recdir, '*.jsonl'))):
    if os.path.basename(f).startswith('test_'):
        continue
    for ln in open(f, errors='replace'):
        try:
            r = json.loads(ln)
        except Exception:
            bad += 1; continue
        k = (r['tag'], r['idx'])
        if k in recs:
            dup += 1
        recs[k] = r

def lean(r):
    return r.get('sq_pool') or r.get('sq_plain') or {}

rows = []; tally = collections.OrderedDict()
for c in work:
    r = recs.get((c['tag'], c['idx']))
    b = c['board']; t = tally.setdefault(b, collections.Counter())
    t['with_splits'] += 1; t['flagged'] += bool(c['flagged'])
    row = dict(board=b, list=c['tag'], idx=c['idx'], U=' '.join(map(str, c['U'])), level=c['level'], c1_nodes=c['c1_nodes'], c1_steps=c['steps'],
               c1_splits=c['c1_splits'], c1_memo=c['c1_memo'], flagged_by_L3=int(bool(c['flagged'])))
    if r is None:
        row.update(status='not run'); rows.append(row); continue
    t['run'] += 1; t['flagged_run'] += bool(c['flagged'])
    e1 = r.get('e1', {}); sq = lean(r)
    row.update(status='run', engine=r['engine'], nodes=r.get('nodes'), steps=r.get('steps'), cuts=e1.get('cuts'), splits=e1.get('splits'),
               sqcheck_cuts=sq.get('cuts'), sqcheck_splits=sq.get('splits'), sha_ok=r.get('sha_ok'), e1check=r.get('e1_verdict'), sqcheck=r.get('sq_verdict'),
               sqcheck_binary='+'.join(k[3:] for k in ('sq_plain', 'sq_pool') if k in r), used_equal=r.get('used_equal'),
               used_is_complement_of_U=r.get('used_is_complement_of_U'), counters_equal=r.get('counters_equal'),
               engine_s=r.get('etime'), e1check_s=e1.get('cpu'), sqcheck_s=sq.get('cpu'), finding=int(bool(r.get('finding'))))
    rows.append(row)
    t['engine_excluded'] += (r['engine'] == 'EXCLUDED'); t['sha_ok'] += bool(r.get('sha_ok')); t['e1_accept'] += (r.get('e1_verdict') == 'ACCEPT')
    t['sq_accept'] += (r.get('sq_verdict') == 'ACCEPT'); t['used_equal'] += bool(r.get('used_equal')); t['used_complement'] += bool(r.get('used_is_complement_of_U'))
    t['counters_equal'] += bool(r.get('counters_equal')); t['finding'] += bool(r.get('finding')); t['splits'] += (e1.get('splits') or 0); t['cuts'] += (e1.get('cuts') or 0)
    t['nodes_equal_c1'] += (r.get('nodes') == c['c1_nodes']); t['splits_equal_c1'] += (e1.get('splits') == c['c1_splits']); t['steps_equal_c1'] += bool(r.get('steps_equal_c1'))
    t['cfg_same'] += bool(r.get('cfg_json_equals_txt'))
    t['sq_tiles_complement'] += bool(r.get('sq_tiles_is_complement_of_U'))
    t['flag_ok'] += bool(c['flagged'] and not r.get('finding'))
    for k, v in (('cpu_engine', r.get('etime') or 0), ('cpu_e1', e1.get('cpu') or 0), ('cpu_sq_pool', (r.get('sq_pool') or {}).get('cpu') or 0), ('cpu_sq_plain', (r.get('sq_plain') or {}).get('cpu') or 0)):
        t[k] += v
cols = ['board', 'list', 'idx', 'U', 'level', 'status', 'engine', 'nodes', 'steps', 'cuts', 'splits', 'c1_nodes', 'c1_steps', 'c1_splits', 'c1_memo', 'flagged_by_L3', 'sha_ok', 'e1check', 'sqcheck',
        'sqcheck_binary', 'used_equal', 'used_is_complement_of_U', 'sqcheck_cuts', 'sqcheck_splits', 'counters_equal', 'engine_s', 'e1check_s', 'sqcheck_s', 'finding']
with open(outcsv, 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=cols); w.writeheader()
    for row in rows:
        w.writerow({k: row.get(k, '') for k in cols})
print('records', len(recs), 'unreadable lines', bad, 'repeated', dup, 'records outside worklist', len(set(recs) - {(c['tag'], c['idx']) for c in work}))
tot = collections.Counter()
for b, t in tally.items():
    print(b, json.dumps({k: (round(v, 1) if isinstance(v, float) else v) for k, v in t.items()}))
    tot.update(t)
print('ALL', json.dumps({k: (round(v, 1) if isinstance(v, float) else v) for k, v in tot.items()}))
print('CPU-hours in records (engine wall + e1check cpu + sqcheck cpu):', round((tot['cpu_engine'] + tot['cpu_e1'] + tot['cpu_sq_pool'] + tot['cpu_sq_plain']) / 3600, 2))
rem_cuts = sum(c['steps'] for c in work if (c['tag'], c['idx']) not in recs)
rates = [1000.0 * lean(r).get('cpu', 0) / r['steps'] for k, r in recs.items() if r.get('steps') and lean(r).get('cpu')]
json.dump(dict(boards={b: dict(t) for b, t in tally.items()}, all=dict(tot), records=len(recs), lean_ms_per_cut_min=(min(rates) if rates else None), lean_ms_per_cut_max=(max(rates) if rates else None), remaining_cuts=rem_cuts, total_cuts=sum(c['steps'] for c in work),
               findings=[dict(tag=k[0], idx=k[1], U=r['U'], engine=r['engine'], sha_ok=r.get('sha_ok'), e1check=r.get('e1_verdict'), sqcheck=r.get('sq_verdict'),
                              used_equal=r.get('used_equal'), kept=r.get('kept')) for k, r in recs.items() if r.get('finding')]),
          open(os.path.join(os.path.dirname(os.path.abspath(outcsv)), 'tally.json'), 'w'), indent=1)
for k, r in recs.items():
    if r.get('finding'):
        print('FINDING', k, r['U'], r['engine'], r.get('sha_ok'), r.get('e1_verdict'), r.get('sq_verdict'), r.get('used_equal'), r.get('kept'))
