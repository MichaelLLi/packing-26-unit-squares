"""cbq.py -- task database of the clean build (one host, SQLite on the host's local disk).

Subcommands (run on the build host only):
  init                 create the tasks and their dependencies from the clone's records and sources
  summary              print counts by kind and state; write $H/state/summary.txt and a copy of the database
  phase main|pilot     set the phase (workers take only pilot tasks in phase pilot)
  requeue TASK REASON  put a failed task back to pending for one more attempt (the reason is recorded)
  mark TASK ok|failed  set the state of a task run outside the workers (lake, final)
  show TASK            print a task and its attempts

The worker (cbw.py) imports this module for claim/finish/reap.
"""
import os, sys, re, json, csv, sqlite3, time, fcntl, hashlib, collections

R = os.environ['R']; H = os.environ['H']; REPO = os.path.join(R, 'repo')
DB = os.path.join(R, 'state', 'q.db')
NL = '\n'


def connect():
    c = sqlite3.connect(DB, timeout=120, isolation_level=None)
    c.execute('PRAGMA journal_mode=WAL')
    c.execute('PRAGMA busy_timeout=120000')
    return c


def now():
    return time.time()


def schema(c):
    c.executescript('''
    CREATE TABLE IF NOT EXISTS tasks(id TEXT PRIMARY KEY, kind TEXT, args TEXT, est REAL, prio REAL, mem INTEGER,
        state TEXT, attempts INTEGER DEFAULT 0, worker TEXT, started REAL, ended REAL, pilot INTEGER DEFAULT 0, note TEXT);
    CREATE TABLE IF NOT EXISTS deps(task TEXT, dep TEXT);
    CREATE INDEX IF NOT EXISTS deps_task ON deps(task);
    CREATE INDEX IF NOT EXISTS deps_dep ON deps(dep);
    CREATE INDEX IF NOT EXISTS tasks_state ON tasks(state, kind);
    CREATE TABLE IF NOT EXISTS attempts(task TEXT, n INTEGER, worker TEXT, start REAL, end REAL, status TEXT, detail TEXT);
    CREATE TABLE IF NOT EXISTS meta(k TEXT PRIMARY KEY, v TEXT);
    ''')


# ------------------------------------------------------------------ init
def last_fact_lines():
    last = collections.OrderedDict()
    for ln in open(os.path.join(REPO, 'lean_facts/records/exclusion_L3/facts_master.tsv')):
        w = ln.rstrip(NL).split('\t')
        if len(w) >= 7:
            last[w[0]] = w
    return last


def imports(path, prefixes):
    out = []
    for ln in open(path, encoding='utf-8'):
        m = re.match(r'^import (\S+)', ln)
        if m and m.group(1).split('.')[0] in prefixes:
            out.append(m.group(1))
    return out


def init():
    os.makedirs(os.path.dirname(DB), exist_ok=True)
    if os.path.exists(DB):
        sys.exit('database exists: ' + DB)
    c = connect(); schema(c)
    T = {}; D = []

    def add(tid, kind, args, est, mem=16000, pilot=0, note=''):
        assert tid not in T, tid
        T[tid] = dict(id=tid, kind=kind, args=json.dumps(args), est=float(est), mem=mem, pilot=pilot, note=note)

    # exclusion facts: the last line of each case in facts_master.tsv
    last = last_fact_lines()
    tasks = {}
    for r in csv.DictReader(open(os.path.join(REPO, 'recheck/exact_value_tasks.csv'))):
        tasks['C_%s_%s_%s_%s' % (r['u1'], r['u2'], r['u3'], r['u4'])] = r
    lc = {}
    for r in csv.DictReader(open(os.path.join(REPO, 'data/lean_certificates_28107_5000.csv'))):
        lc['C_%s_%s_%s_%s' % (r['u1'], r['u2'], r['u3'], r['u4'])] = r
    pilot_exc = set(json.load(open(os.path.join(H, 'plan', 'pilot_exc.json'))))
    for case, w in last.items():
        lean_s = float(w[5] or 600)
        eng = float(tasks.get(case, {}).get('recorded_engine_s') or 60)
        add('exc:' + case, 'exc', dict(case=case, cert_sha256=w[1], olean_sha256=w[2], source=lc[case]['lean_certificate_source']),
            lean_s + eng + 5, mem=6000, pilot=int(case in pilot_exc))
    # trees
    tp = json.load(open(os.path.join(H, 'plan', 'tree_plan.json')))
    pilot_cls = set(json.load(open(os.path.join(H, 'plan', 'pilot_tree.json'))))
    add('h1:assets', 'h1', {}, 1800, mem=8000, pilot=1)
    regs = collections.defaultdict(list)
    for cls, ents in tp.items():
        for e in ents:
            if e['kind'] in ('f1', 'f2'):
                tid = 'treg:' + e['file']
                add(tid, 'treg', dict(cls=cls, **e), 150 + float(e.get('recorded_checker_s') or 100), mem=8000, pilot=1)
                regs[cls].append(tid)
    multi = json.load(open(os.path.join(H, 'plan', 'tree_classes.json')))   # class -> {"mode": ..., ...}
    add('tstage:mk_stage', 'tstage', {}, 60, mem=4000, pilot=1)
    D += [('tstage:mk_stage', 'h1:assets')] + [('tstage:mk_stage', t) for t in regs['C_10_12_13_19']]
    src = os.path.join(REPO, 'lean_facts/sources/trees_L5')
    recs = {}
    for r in csv.DictReader(open(os.path.join(REPO, 'lean_facts/records/trees_L5/fact_records.tsv'), encoding='utf-8'), delimiter='\t'):
        recs[r['module']] = r
    tf = {}
    for r in csv.DictReader(open(os.path.join(REPO, 'lean_facts/records/trees_L5/tree_facts.tsv'), encoding='utf-8'), delimiter='\t'):
        tf[r['module']] = r
    for cls in sorted(tp):
        info = multi[cls]
        add('tgen:' + cls, 'tgen', dict(cls=cls, **info), 120 + 30 * len(tp[cls]), mem=16000, pilot=1)
        D += [('tgen:' + cls, t) for t in regs[cls]]
        if info['desc'] == 'mk_stage':
            D.append(('tgen:' + cls, 'tstage:mk_stage'))
    mods = sorted(f[:-5] for f in os.listdir(os.path.join(src, 'TreeFacts')))
    for m in mods:
        cls = re.match(r'(C_\d+_\d+_\d+_\d+)_', m).group(1)
        full = 'TreeFacts.' + m
        r = recs[full]
        est = float(r['wall_seconds']); mem = max(6000, int(int(r['peak_memory_kb']) / 1024 * 1.3) + 1000)
        add('tmod:' + m, 'tmod', dict(cls=cls, module=m, olean_sha256=tf[full]['olean_sha256'], kind=r['kind']), est, mem=mem, pilot=int(cls in pilot_cls))
        D.append(('tmod:' + m, 'tgen:' + cls))
        for imp in imports(os.path.join(src, 'TreeFacts', m + '.lean'), {'TreeFacts'}):
            D.append(('tmod:' + m, 'tmod:' + imp.split('.', 1)[1]))
    for cls in sorted(tp):
        full = 'TreeClass.' + cls; r = recs[full]
        add('tcls:' + cls, 'tcls', dict(cls=cls, module=cls, olean_sha256=tf[full]['olean_sha256']), float(r['wall_seconds']) + 5,
            mem=max(6000, int(int(r['peak_memory_kb']) / 1024 * 1.3) + 1000), pilot=int(cls in pilot_cls))
        D.append(('tcls:' + cls, 'tgen:' + cls))
        for imp in imports(os.path.join(src, 'TreeClass', cls + '.lean'), {'TreeFacts'}):
            D.append(('tcls:' + cls, 'tmod:' + imp.split('.', 1)[1]))
    # final stage
    add('lake:final', 'lake', {}, 7200, mem=32000)
    idx = os.path.join(REPO, 'lean', 'L0Index')
    chunks = sorted((f[:-5] for f in os.listdir(idx) if re.match(r'L0ex_\d+\.lean$', f)), key=lambda s: int(s.split('_')[1]))
    for ch in chunks:
        add('idx:' + ch, 'idx', dict(module=ch), 60, mem=16000)
        D.append(('idx:' + ch, 'lake:final'))
        for imp in imports(os.path.join(idx, ch + '.lean'), {'Classes_master'}):
            D.append(('idx:' + ch, 'exc:' + imp.split('.', 1)[1]))
    add('idx:L0ex', 'idxall', dict(module='L0ex'), 600, mem=80000)
    D += [('idx:L0ex', 'idx:' + ch) for ch in chunks] + [('idx:L0ex', 'lake:final')]
    add('final:s26', 'final', {}, 600, mem=200000)
    D += [('final:s26', 'idx:L0ex'), ('final:s26', 'lake:final')] + [('final:s26', 'tcls:' + cls) for cls in tp]
    # check: every dependency names a task
    for a, b in D:
        assert a in T and b in T, (a, b)
    # priority = longest path to the end (bottom level), by the estimates
    children = collections.defaultdict(list)
    for a, b in D:
        children[b].append(a)
    prio = {}
    order = topo(T, D)
    for t in reversed(order):
        prio[t] = T[t]['est'] + max([prio[x] for x in children[t]] or [0])
    c.execute('BEGIN')
    for t, v in T.items():
        c.execute('INSERT INTO tasks(id,kind,args,est,prio,mem,state,pilot,note) VALUES(?,?,?,?,?,?,?,?,?)',
                  (t, v['kind'], v['args'], v['est'], prio[t], v['mem'], 'pending', v['pilot'], v['note']))
    c.executemany('INSERT INTO deps VALUES(?,?)', sorted(set(D)))
    c.execute("INSERT INTO meta VALUES('phase','pilot')")
    c.execute("INSERT INTO meta VALUES('created',?)", (time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime()),))
    c.execute('COMMIT')
    cnt = collections.Counter(v['kind'] for v in T.values())
    print('INIT tasks=%d deps=%d %s pilot=%d est_cpu_h=%.1f' % (len(T), len(set(D)), dict(cnt), sum(v['pilot'] for v in T.values()),
                                                               sum(v['est'] for v in T.values()) / 3600))


def topo(T, D):
    indeg = collections.Counter(); ch = collections.defaultdict(list)
    for a, b in set(D):
        indeg[a] += 1; ch[b].append(a)
    q = [t for t in T if indeg[t] == 0]; out = []
    while q:
        t = q.pop(); out.append(t)
        for x in ch[t]:
            indeg[x] -= 1
            if indeg[x] == 0:
                q.append(x)
    assert len(out) == len(T), 'cycle'
    return out


# ------------------------------------------------------------------ worker interface
WORKER_KINDS = ('exc', 'treg', 'h1', 'tstage', 'tgen', 'tmod', 'tcls', 'idx')


def phase(c):
    return c.execute("SELECT v FROM meta WHERE k='phase'").fetchone()[0]


def claim(c, worker, remaining, kinds=WORKER_KINDS):
    """Claim the ready task of highest priority whose estimate fits the remaining time of the worker."""
    c.execute('BEGIN IMMEDIATE')
    try:
        ph = phase(c)
        q = ('SELECT id, kind, args, est, attempts FROM tasks t WHERE state=\'pending\' AND kind IN (%s) %s AND est * 1.5 + 1800 < ? '
             'AND NOT EXISTS (SELECT 1 FROM deps d JOIN tasks u ON u.id = d.dep WHERE d.task = t.id AND u.state != \'ok\') '
             'ORDER BY prio DESC LIMIT 1') % (','.join('?' * len(kinds)), 'AND pilot=1' if ph == 'pilot' else '')
        q = q.replace('est * 1.5', 'est * %.3f' % float(os.environ.get('CB_EST_FACTOR', '1.5')))
        row = c.execute(q, list(kinds) + [remaining]).fetchone()
        if not row or ph == 'stop':
            c.execute('COMMIT'); return None
        tid, kind, args, est, att = row
        n = att + 1
        c.execute("UPDATE tasks SET state='running', attempts=?, worker=?, started=?, ended=NULL WHERE id=?", (n, worker, now(), tid))
        c.execute("INSERT INTO attempts VALUES(?,?,?,?,NULL,'running',NULL)", (tid, n, worker, now()))
        c.execute('COMMIT')
        return dict(id=tid, kind=kind, args=json.loads(args), est=est, n=n)
    except Exception:
        c.execute('ROLLBACK'); raise


RETRY_STATUSES = ('LOST', 'SIGNAL', 'NOSPACE')


def finish(c, tid, n, status, detail):
    """Record the end of attempt n. ok -> ok; an infrastructure failure -> pending again (at most 3 attempts);
    any other failure -> failed (no automatic retry)."""
    c.execute('BEGIN IMMEDIATE')
    att = c.execute('SELECT attempts FROM tasks WHERE id=?', (tid,)).fetchone()[0]
    c.execute('UPDATE attempts SET end=?, status=?, detail=? WHERE task=? AND n=?', (now(), status, json.dumps(detail)[:4000], tid, n))
    if status == 'OK':
        st = 'ok'
    elif status in RETRY_STATUSES and att < 3:
        st = 'pending'
    else:
        st = 'failed'
    c.execute('UPDATE tasks SET state=?, ended=? WHERE id=?', (st, now(), tid))
    c.execute('COMMIT')
    return st


def reap(c):
    """Running attempts whose lock is free belong to a dead worker: record them as LOST."""
    out = []
    rows = c.execute("SELECT id, attempts FROM tasks WHERE state='running'").fetchall()
    for tid, n in rows:
        lk = lockpath(tid)
        try:
            fd = os.open(lk, os.O_RDWR | os.O_CREAT, 0o600)
        except OSError:
            continue
        try:
            fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except OSError:
            os.close(fd); continue          # held: the worker is alive
        # free: check again in the database that it is still the same attempt, then record it as lost
        st = c.execute('SELECT state, attempts, started FROM tasks WHERE id=?', (tid,)).fetchone()
        if st and st[0] == 'running' and st[1] == n and now() - (st[2] or 0) > 30:
            out.append((tid, n, finish(c, tid, n, 'LOST', dict(reason='lock free: the worker process ended without a result'))))
        fcntl.flock(fd, fcntl.LOCK_UN); os.close(fd)
    return out


def lockpath(tid):
    return os.path.join(R, 'locks', re.sub(r'[^A-Za-z0-9_.-]', '_', tid) + '.lock')


def summary(c, write=True):
    rows = c.execute('SELECT kind, state, COUNT(*), SUM(est) FROM tasks GROUP BY kind, state ORDER BY kind, state').fetchall()
    multi = c.execute('SELECT COUNT(*) FROM tasks WHERE attempts > 1').fetchone()[0]
    ph = phase(c)
    lines = ['%s phase=%s tasks_with_more_than_one_attempt=%d' % (time.strftime('%Y-%m-%d %H:%M:%S'), ph, multi)]
    for k, s, n, e in rows:
        lines.append('%-7s %-8s %6d  est_h=%.1f' % (k, s, n, (e or 0) / 3600))
    fails = c.execute("SELECT id, attempts FROM tasks WHERE state='failed' LIMIT 50").fetchall()
    for f in fails:
        lines.append('FAILED %s attempts=%d' % f)
    txt = NL.join(lines) + NL
    if write:
        os.makedirs(os.path.join(H, 'state'), exist_ok=True)
        tmp = os.path.join(H, 'state', 'summary.txt.tmp')
        open(tmp, 'w').write(txt); os.replace(tmp, os.path.join(H, 'state', 'summary.txt'))
        b = sqlite3.connect(os.path.join(H, 'state', 'q.db.copy.tmp'))
        c.backup(b); b.close()
        os.replace(os.path.join(H, 'state', 'q.db.copy.tmp'), os.path.join(H, 'state', 'q.db.copy'))
    return txt


def main():
    cmd = sys.argv[1]
    if cmd == 'init':
        init(); return
    c = connect()
    if cmd == 'summary':
        print(summary(c))
    elif cmd == 'phase':
        c.execute("UPDATE meta SET v=? WHERE k='phase'", (sys.argv[2],)); print('phase', sys.argv[2])
    elif cmd == 'requeue':
        tid, reason = sys.argv[2], ' '.join(sys.argv[3:])
        c.execute('BEGIN IMMEDIATE')
        st = c.execute('SELECT state FROM tasks WHERE id=?', (tid,)).fetchone()
        assert st and st[0] == 'failed', st
        c.execute("UPDATE tasks SET state='pending', note=COALESCE(note,'') || ? WHERE id=?", (' requeued: ' + reason, tid))
        c.execute('COMMIT'); print('requeued', tid)
    elif cmd == 'mark':
        tid, st = sys.argv[2], sys.argv[3]
        c.execute('UPDATE tasks SET state=?, ended=? WHERE id=?', (st, now(), tid)); print(tid, st)
    elif cmd == 'show':
        tid = sys.argv[2]
        print(c.execute('SELECT * FROM tasks WHERE id=?', (tid,)).fetchone())
        for r in c.execute('SELECT * FROM attempts WHERE task=? ORDER BY n', (tid,)):
            print(r)
    else:
        sys.exit(__doc__)


if __name__ == '__main__':
    main()
