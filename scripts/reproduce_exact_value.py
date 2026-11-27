"""Replay the cases of the board of side 28107/5000 (the lower half of s(26) = (7 + 3 sqrt(2))/2) as the
independent re-check did, and report one verdict.

Usage:
  python scripts/reproduce_exact_value.py (CASES | --sample N --seed S | --all) --bin DIR [options]
  python scripts/reproduce_exact_value.py --make-tables WORKSPACE        (rebuilds recheck/exact_value_tasks.csv)

CASES is a comma-free list of cases written as 0-1-2-3 or "(0,1,2,3)" (the four unowned marks, as in
data/cases_28107_5000.csv). --sample N --seed S draws N excluded cases at random (Python's random.Random(S)),
restricted with --max-checker-seconds to cases whose recorded checker time is at most that value; --trees-sample
adds classes of the side argument by name. --all replays every case.

Options:
  --bin DIR        folder with the binaries engine_v1, engine_c5v1, engine_c5v3, e1check, e1check2
                   (with .exe on Windows). Build each from its single source file in this repository, e.g.
                   g++ -O2 -std=c++17 -o DIR/engine_v1 exclusion/engine_v1.cpp
                   g++ -O2 -std=c++17 -o DIR/engine_c5v1 exclusion_L0/c5/engine_c5v1.cpp     (same for c5v3)
                   g++ -O2 -std=c++17 -o DIR/e1check independent_check/e1check.cpp -lgmp   (same for e1check2)
  --jobs J         parallel processes (default 2)
  --f1-dir D       folder of agent f1 (run_rounds.py, run_hyp.py, certify.py, engine_f1, specs/) for f1 trees
  --f2-dir D       folder of agent f2 (same files) for f2 trees
  --h1-dir D       folder whose specs/ holds the problem files of agent h1, for the leaf verifier of h1 trees:
                   the files of h1's forced/specs and of h1's specs in one folder. h1's forced folder alone lacks
                   c10_12_13_19_r1, _r2, _x3 and _z3, the problem files of 25 trees of class (10,12,13,19); the
                   leaf verifier then raises FileNotFoundError and these trees are reported FAILED.
  --certs DIR      folder of the stored tree certificates of agent h1 (not in this repository)
  --json FILE      machine-readable summary (default: replay_summary.json in the working folder)
  --work DIR       scratch folder (default: a new temporary folder)

What is done for each case (the procedure of the independent re-check, agent e2):
  excluded case (13,704): the task row in recheck/exact_value_tasks.csv names the producer stream whose recorded
    digest equals the digest in data/cases_28107_5000.csv, and the engine, level and grid of that record. The engine
    is run with that level (streams c1, c4 and c5list exactly as independent_check/e1_run.py runs them through
    exclusion/sqlib.py; stream c5manifest exactly as the re-check's e2c5_run.py writes the engine input from a row of
    exclusion_L0/c5/recheck_manifest.csv); the proof tree is joined to the exact header; the SHA-256 of the file
    with Unix line endings is compared with the recorded digest; e1check is run with the board file
    independent_check/cfg/n26master_56214_10000.txt and the unowned set; the verdict must be ACCEPT and the marks
    that e1check reports as used must be disjoint from the unowned set.
  case of the side argument (51 classes): every tree of the class in recheck/trees_e1check2.csv is replayed.
    Trees of agents f1 and f2 are regenerated with independent_check/gen_f1.py (the producer's engine and header
    code as a black box, then e1check2 --leaf), with the options of the re-check's task list; trees of agent h1
    are read from --certs and their whole-file SHA-256 is compared. Then e1check2 must ACCEPT, the leaf verifier
    endgame/review/d2_chk.py must verify every containment leaf of the leaf-domain file that e1check2 wrote, and
    the cover of the class is computed from the header lines (RBINS) of the accepted certificates, by the rule
    of the re-check's cover_bins.py (see cover() below).
"""
import csv, hashlib, json, os, random, re, shutil, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor
from fractions import Fraction as Fr

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXE = '.exe' if os.name == 'nt' else ''
CFGJ = os.path.join(REPO, 'exclusion', 'cfg_n26master_56214_10000.json')
CFGJ_C4 = os.path.join(REPO, 'exclusion_L0', 'c4', 'cfg_c4_L0.json')
CFGT = os.path.join(REPO, 'independent_check', 'cfg', 'n26master_56214_10000.txt')
MANIFEST = os.path.join(REPO, 'exclusion_L0', 'c5', 'recheck_manifest.csv')
C5GRIDS = os.path.join(REPO, 'exclusion_L0', 'c5')
CASES = os.path.join(REPO, 'data', 'cases_28107_5000.csv')
STATUS = os.path.join(REPO, 'data', 'cases_28107_5000_status.csv')
TASKS = os.path.join(REPO, 'recheck', 'exact_value_tasks.csv')
TREES = os.path.join(REPO, 'recheck', 'trees_e1check2.csv')
TREETASKS = os.path.join(REPO, 'recheck', 'exact_value_tree_tasks.csv')
NL = chr(10)
STM = [(str(k), str(g)) for k in range(4) for g in (1, 2)]


def opt(name, default=None):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default


def sha_lf_file(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        h.update(f.read().replace(b'\r\n', b'\n'))
    return h.hexdigest()


def sha_raw_file(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        while True:
            b = f.read(1 << 24)
            if not b:
                break
            h.update(b)
    return h.hexdigest()


def case_key(s):
    return tuple(int(x) for x in re.findall(r'\d+', s))


def cls_name(k):
    return '(%s)' % ','.join(map(str, k))


# ------------------------------------------------------------------ tables (built once from the workspace)
def make_tables(ws):
    """Write recheck/exact_value_tasks.csv and recheck/exact_value_tree_tasks.csv from the re-check's job lists
    and records (read only). For each excluded case the stream is the one whose recorded digest equals the digest of
    data/cases_28107_5000.csv; the recorded engine and checker seconds come from the accepted re-check record of
    that digest."""
    import glob
    cases = list(csv.DictReader(open(CASES)))
    status = {case_key(r['cls']): r for r in csv.DictReader(open(STATUS))}
    lists = {}
    for tag, f in (('c1', 'mL0_full.json'), ('c4', 'c4_full.json'), ('c5list', 'c5_full.json')):
        for r in json.load(open(os.path.join(ws, 'e2_recheck', 'grid', 'e1', 'lists', f))):
            lists.setdefault(r['sha256'], []).append((tag, r))
    man = {}
    for r in csv.DictReader(open(MANIFEST)):
        man.setdefault(r['expected_sha256'], []).append(r)
    rec = {}            # (U, stream) -> (etime, ctime, record file)
    for f in glob.glob(os.path.join(ws, 'e2_recheck', 'grid', 'e1', 'out', '*.jsonl')):
        tag = 'c1' if os.path.basename(f).startswith('mL0') else 'c4' if os.path.basename(f).startswith('c4') else 'c5list'
        for ln in open(f, errors='replace'):
            try:
                r = json.loads(ln)
            except ValueError:
                continue
            if r.get('verdict') == 'ACCEPT' and r.get('sha_ok'):
                rec.setdefault((tuple(r['U']), tag), (r.get('etime'), r.get('ctime'), 'grid/e1/out/' + os.path.basename(f)))
    for f in glob.glob(os.path.join(ws, 'e2_recheck', 'grid', 'e2', 'L0', 'out', '*.jsonl')):
        for ln in open(f, errors='replace'):
            try:
                r = json.loads(ln)
            except ValueError:
                continue
            if r.get('verdict') == 'ACCEPT' and r.get('sha_ok'):
                rec.setdefault((tuple(r['U']), 'c5manifest'), (r.get('etime'), r.get('ctime'), 'grid/e2/L0/out/' + os.path.basename(f)))
    out = []
    for c in cases:
        U = tuple(int(c[k]) for k in ('u1', 'u2', 'u3', 'u4')); d = c['certificate_sha256']
        cands = [(t, r) for t, r in lists.get(d, []) if tuple(r['U']) == U]
        cands += [('c5manifest', r) for r in man.get(d, []) if tuple(int(r['u%d' % k]) for k in (1, 2, 3, 4)) == U]
        st = status.get(U, {})
        row = dict(u1=U[0], u2=U[1], u3=U[2], u4=U[3], status_producer=st.get('exclusion_source', ''), expected_sha256=d)
        if not cands:
            row.update(stream='', note='no job record with this digest')
        else:
            # prefer the stream whose accepted re-check record exists (the five cases of c5_full.json were re-checked
            # through the c5 manifest only)
            cands.sort(key=lambda c: (U, c[0]) not in rec)
            tag, r = cands[0]
            row['stream'] = tag
            if tag == 'c5manifest':
                row['level'] = json.dumps(dict(manifest_class_id=int(r['class_id'])))
                row['engine'] = r['engine']
            else:
                row['level'] = json.dumps(dict(index=r['level']) if 'lev' not in r else dict(lev=r['lev']))
                row['engine'] = (r.get('lev') or {}).get('engine') or ('engine_v1' if tag == 'c4' else 'engine (engine_v1 source)')
            e = rec.get((U, tag))
            row['recorded_engine_s'], row['recorded_checker_s'], row['record'] = e if e else ('', '', '')
            row['note'] = '' if len(cands) == 1 else 'digest also in: ' + ','.join(t for t, _ in cands[1:])
        out.append(row)
    cols = ['u1', 'u2', 'u3', 'u4', 'status_producer', 'stream', 'engine', 'level', 'expected_sha256', 'recorded_engine_s', 'recorded_checker_s', 'record', 'note']
    with open(TASKS, 'w', newline='') as g:
        w = csv.DictWriter(g, cols, lineterminator='\n'); w.writeheader(); w.writerows(out)
    # trees: options of each regenerated tree from the re-check's task lists (f1) and f2's records (f2)
    f1opt = {}
    # the task list that ran on the cluster (122 trees), then a task list written by the re-check's own
    # independent_check/mk_f1_tasks.py from f1's command files (give it with --f1-tasks FILE; see docs/REPLAY.md)
    extra = [opt('--f1-tasks')] if opt('--f1-tasks') else []
    for lf in extra + glob.glob(os.path.join(ws, 'e1_checker', 'grid_out', 'e1_f1', 'lists', '*.txt')):
        for line in open(lf):
            w = line.split()
            if 'gen_f1.py' not in line:
                continue
            k = [i for i, x in enumerate(w) if x.endswith('gen_f1.py')][0]
            name = os.path.basename(w[k + 3])[:-6]
            o = [x for x in w[k + 4:]]
            if '--chk' in o:
                j = o.index('--chk'); del o[j:j + 2]
            f1opt[name] = ' '.join(o)
    f2opt = {}
    for f in glob.glob(os.path.join(ws, 'e2_recheck', 'grid', 'f2', 'nodes', 'cert', '*.jsonl')):
        for ln in open(f):
            r = json.loads(ln)
            if r.get('verdict') != 'PROVED' or r.get('inside') or r.get('restrict') or r.get('bins'):
                continue
            a = r.get('argv') or []
            mt = a[a.index('--maxtime') + 1] if '--maxtime' in a else '3000'
            f2opt[r['spec'].replace('.json', '') + '_sel' + r['sel'].replace(',', '_')] = '--sel %s --maxtime %s' % (r['sel'], mt)
    hrec = {}
    for f in glob.glob(os.path.join(ws, 'e2_recheck', 'grid', 'e2', 'h1', 'out', '*.jsonl')) + glob.glob(os.path.join(ws, 'e2_recheck', 'local', 'h1', 'out', '*.jsonl')):
        try:
            r = json.loads(open(f).read().strip().split(NL)[-1])
            hrec.setdefault(r['sha256'], (r.get('stem'), r.get('checker_time')))
        except Exception:
            pass
    trows = []
    for r in csv.DictReader(open(TREES)):
        stem = r['chk'][:-4]
        t = dict(source=r['source'], cls=r['cls'], spec=r['spec'], corner=r['corner'], group=r['group'], piece=r['piece'],
                 pattern=r['pattern'], restriction_lines=r['restriction_lines'], H_leaves=r['H_leaves'], chk=r['chk'],
                 cert_sha256=r['cert_sha256'], verdict_of_record=r['e1check2'])
        if r['source'] == 'f1':
            t['gen_options'] = f1opt.get(stem, ''); t['stored_file'] = ''
        elif r['source'] == 'f2':
            t['gen_options'] = f2opt.get(stem, ''); t['stored_file'] = ''
        else:
            t['gen_options'] = ''; s = hrec.get(r['cert_sha256'])
            t['stored_file'] = (s[0] + '.cert') if s and s[0] else ''
            t['recorded_checker_s'] = s[1] if s else ''
        trows.append(t)
    cols = ['source', 'cls', 'spec', 'corner', 'group', 'piece', 'pattern', 'restriction_lines', 'H_leaves', 'chk', 'cert_sha256',
            'verdict_of_record', 'gen_options', 'stored_file', 'recorded_checker_s']
    with open(TREETASKS, 'w', newline='') as g:
        w = csv.DictWriter(g, cols, lineterminator='\n', extrasaction='ignore'); w.writeheader(); w.writerows(trows)
    import collections
    print('excluded tasks', len(out), dict(collections.Counter(r['stream'] for r in out)), 'without record time', sum(1 for r in out if not r.get('recorded_checker_s')))
    print('tree tasks', len(trows), dict(collections.Counter((t['source'], bool(t['gen_options'] or t['stored_file'])) for t in trows)))


# ------------------------------------------------------------------ excluded cases
def setup_gen(work, bindir):
    """A generator folder as independent_check/e1_run.py expects it: sqlib.py and c5lib.py with the engines next to them."""
    g = os.path.join(work, 'gen'); os.makedirs(g, exist_ok=True)
    shutil.copy(os.path.join(REPO, 'exclusion', 'sqlib.py'), g)
    shutil.copy(os.path.join(REPO, 'exclusion_L0', 'c5', 'c5lib.py'), g)
    for b in ('engine_v1', 'engine_v2'):            # engine_v2 is named by no record of this board; copied if present
        if os.path.exists(os.path.join(bindir, b + EXE)):
            shutil.copy(os.path.join(bindir, b + EXE), g)
    shutil.copy(os.path.join(bindir, 'engine_v1' + EXE), os.path.join(g, 'engine' + EXE))    # engine.cpp = engine_v1.cpp
    return g


def run_e1check(bindir, cert, U, A):
    t = time.time()
    p = subprocess.run([os.path.join(bindir, 'e1check' + EXE), CFGT, cert, ','.join(map(str, U))], capture_output=True, text=True)
    r = dict(ctime=round(time.time() - t, 1))
    last = [l for l in p.stdout.splitlines() if l.startswith(('ACCEPT', 'REJECT'))]
    if not last:
        r.update(verdict='ERROR', line='no checker line; rc=%s %s' % (p.returncode, p.stderr[:200])); return r
    w = last[-1].split(); r['verdict'] = w[0]; r['line'] = ' '.join(w[2:])[:300]
    if w[0] == 'ACCEPT':
        used = [int(x) for x in [x for x in w if x.startswith('used=')][0][5:].split(',') if x]
        r['used_disjoint_U'] = not (set(used) & set(U))
    return r


def replay_excluded(task, bindir, work, cfg, cfg4, man):
    sys.path.insert(0, os.path.join(work, 'gen'))
    import sqlib
    U = [int(task[k]) for k in ('u1', 'u2', 'u3', 'u4')]
    L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
    A = [i for i in range(len(marks)) if i not in U]
    res = dict(kind='excluded', case=cls_name(U), stream=task['stream'], engine=task['engine'], expected_sha256=task['expected_sha256'])
    if not task['stream']:
        res.update(status='skipped', reason=task['note']); return res
    wd = tempfile.mkdtemp(prefix='x_', dir=work)
    cert = os.path.join(wd, 'class_%s.cert' % '_'.join(map(str, U)))
    proof = os.path.join(wd, 'proof.txt')
    t0 = time.time(); lev = json.loads(task['level'])
    if task['stream'] == 'c5manifest':
        row = man[lev['manifest_class_id']]
        g = open(os.path.join(C5GRIDS, row['grid_file'])).read().split(NL); n = int(g[0]); grid = [tuple(int(x) for x in l.split()) for l in g[1:1 + n]]
        inp = os.path.join(wd, 'in.txt')          # the engine input exactly as e2c5_run.py of the re-check writes it
        lines = ['L %.17g' % float(L), 'RHO %.17g' % float(rho), 'MARKS %d' % len(marks)]
        lines += ['%.17g %.17g' % (float(x), float(y)) for x, y in marks]
        lines += ['K %d' % (n - 1)] + ['%d %d' % pq for pq in grid]
        lines += ['TILES %d %s' % (len(A), ' '.join(map(str, A))), 'ASSIGNED %d %s' % (len(A), ' '.join(map(str, A)))]
        lines += ['MAXNODES %s' % row['maxnodes'], 'MINDEPTH %s' % row['mindepth'], 'WTHETA %s' % row['wtheta'], 'MAXSWEEPS %s' % row['maxsweeps'], 'DUMP 0', 'PAIRMODE %s' % row['pairmode']]
        if int(row['probe'] or 0) > 0:
            lines += ['PROBE %s' % row['probe'], 'MAXDEPTH %s' % row['maxdepth'], 'PROBESWEEPS %s' % row['probesweeps']]
        lines += ['CERT %s' % proof.replace('\\', '/')]
        with open(inp, 'w') as f:
            f.write(NL.join(lines) + NL)
        o = subprocess.run([os.path.join(bindir, row['engine'] + EXE), inp], capture_output=True, text=True).stdout
        rl = [l for l in o.splitlines() if l.startswith('RESULT')]
        res['engine_result'] = rl[0].split()[1] if rl else 'NO RESULT LINE'
        res['grid'] = row['grid_file']
        if res['engine_result'] == 'EXCLUDED' and os.path.exists(proof):
            sqlib.write_bundle(cert, L, rho, marks, A, A, grid, proof)
    else:
        if 'lev' in lev:
            lv = lev['lev']
        else:
            lv = (cfg4 if task['stream'] == 'c4' else cfg)['levels'][int(lev['index'])]
        if lv['grid'][0] == 'uniform':
            grid = sqlib.angle_grid(lv['grid'][1])
        elif lv['grid'][0] == 'adaptive':
            grid = sqlib.angle_grid_adaptive(lv['grid'][1], lv['grid'][2], lv['grid'][3])
        else:
            import c5lib
            grid = c5lib.make_grid(lv['grid'])
        kw = {}
        if any(k in lv for k in ('engine', 'probe', 'maxdepth', 'probesweeps')):
            kw = dict(engine=lv.get('engine'), probe=lv.get('probe', 0), maxdepth=lv.get('maxdepth', 80), probesweeps=lv.get('probesweeps', 40))
        if 'maxsweeps' in lv:
            kw['maxsweeps'] = lv['maxsweeps']
        r = sqlib.run_engine(L, rho, marks, A, A, K=len(grid) - 1, grid=grid, maxnodes=lv.get('maxnodes', 1), mindepth=lv.get('mindepth', 5e-4),
                             wtheta=lv.get('wtheta', 0.6), pairmode=lv.get('pairmode', 1), cert=proof, workdir=wd, timeout=lv.get('timeout', 3600), **kw)
        res['engine_result'] = r['result']; res['grid'] = json.dumps(lv['grid'])[:60]
        if r['result'] == 'EXCLUDED':
            sqlib.write_bundle(cert, L, rho, marks, A, A, grid, proof)
    res['etime'] = round(time.time() - t0, 1)
    if os.path.exists(cert):
        d = sha_lf_file(cert); res['sha256'] = d; res['digest_equal'] = (d == task['expected_sha256'])
        res.update(run_e1check(bindir, cert, U, A))
        ok = res['digest_equal'] and res.get('verdict') == 'ACCEPT' and res.get('used_disjoint_U')
        res['status'] = 'accepted' if ok else 'FAILED'
    else:
        res.update(status='FAILED', reason='engine did not return EXCLUDED')
    shutil.rmtree(wd, ignore_errors=True)
    return res


# ------------------------------------------------------------------ trees of the side argument
def read_header(path):
    grid = []; rb = []; rh = []; tiles = None; nm = None
    with open(path, 'r', errors='replace') as f:
        for ln in f:
            w = ln.split()
            if not w:
                continue
            if w[0] == 'PROOF':
                break
            if w[0] == 'MARKS':
                nm = int(w[1])
            elif w[0] == 'GRID':
                for _ in range(int(w[1])):
                    p, q = f.readline().split(); grid.append(Fr(int(p), int(q)))
            elif w[0] == 'TILES':
                tiles = [int(x) for x in w[2:]]
            elif w[0] == 'RBINS':
                rb.append((int(w[1]), int(w[2]), int(w[3])))
            elif w[0] == 'RHALF':
                rh.append(' '.join(w))
    U = list(range(nm)) if tiles is None else [m for m in range(nm) if m not in tiles]
    return dict(U=U, rbins=[(t, grid[lo], grid[hi + 1]) for t, lo, hi in rb], rhalf=rh, K=len(grid) - 1)


import threading
_LEAF_LOCK = threading.Lock()


def leaf_verify(chk, spec_dir, name):
    """d2_chk.run_file of the leaf reviewer on one leaf-domain file, with the producer's problem files. The module
    reads its problem files from the global F1, so one call runs at a time."""
    sys.path.insert(0, os.path.join(REPO, 'endgame', 'review'))
    with _LEAF_LOCK:
        import d2_chk as C
        C.F1 = spec_dir; C._spec_cache.clear()
        d = os.path.join(os.path.dirname(chk), 'named'); os.makedirs(d, exist_ok=True)
        dst = os.path.join(d, name); shutil.copyfile(chk, dst)
        summ, _ = C.run_file(dst, {})
        os.remove(dst)
    return summ['leaves'], summ['verified']


def replay_tree(t, a, work):
    bindir = a['bin']
    res = dict(kind='tree', case=t['cls'], source=t['source'], chk=t['chk'], expected_sha256=t['cert_sha256'])
    wd = tempfile.mkdtemp(prefix='t_', dir=work); chkd = os.path.join(wd, 'chk'); os.makedirs(chkd)
    t0 = time.time()
    if t['source'] in ('f1', 'f2'):
        pdir = a['f1'] if t['source'] == 'f1' else a['f2']
        if not pdir or not t['gen_options']:
            res.update(status='skipped', reason='no producer folder given' if not pdir else 'no task options in the records'); return res
        gd = os.path.join(wd, 'gen'); os.makedirs(os.path.join(gd, 'cfg'))
        shutil.copy(os.path.join(REPO, 'independent_check', 'gen_f1.py'), gd)
        shutil.copy(os.path.join(bindir, 'e1check2' + EXE), gd)
        shutil.copy(CFGT, os.path.join(gd, 'cfg'))
        outp = os.path.join(wd, 'rec.jsonl')
        cmd = [sys.executable, os.path.join(gd, 'gen_f1.py'), pdir, os.path.join(pdir, 'specs', t['spec']), outp] + t['gen_options'].split() + ['--chk', chkd, '--work', wd, '--keep']
        subprocess.run(cmd, cwd=pdir, capture_output=True, text=True)
        try:
            r = json.loads(open(outp).read().strip().split(NL)[-1])
        except Exception:
            res.update(status='FAILED', reason='generator wrote no record'); return res
        res['sha256'] = r.get('sha256_lf'); res['digest_equal'] = (r.get('sha256_lf') == t['cert_sha256'])
        res['verdict'] = r.get('verdict'); res['checker_s'] = r.get('checker_time'); res['engine_s'] = r.get('engine_time')
        certs = [f for f in os.listdir(wd) if f.endswith('.cert')]
        res['header'] = read_header(os.path.join(wd, certs[0])) if certs else None
        chk = os.path.join(chkd, r.get('chk', '')); spec_dir = pdir
        lname = r.get('chk', '')
    else:
        if not a['certs'] or not t['stored_file'] or not os.path.exists(os.path.join(a['certs'], t['stored_file'])):
            res.update(status='skipped', reason='stored certificate absent'); shutil.rmtree(wd, ignore_errors=True); return res
        path = os.path.join(a['certs'], t['stored_file'])
        d = sha_raw_file(path); res['sha256'] = d; res['digest_equal'] = (d == t['cert_sha256'])
        hd = read_header(path); res['header'] = hd
        chk = os.path.join(chkd, t['stored_file'][:-5] + '.chk')
        t1 = time.time()
        p = subprocess.run([os.path.join(bindir, 'e1check2' + EXE), CFGT, path, ','.join(map(str, hd['U'])), '--leaf', chk], capture_output=True, text=True)
        res['checker_s'] = round(time.time() - t1, 1)
        last = [l for l in p.stdout.splitlines() if l.startswith(('ACCEPT', 'REJECT'))]
        res['verdict'] = last[-1].split()[0] if last else 'ERROR'
        spec_dir = a['h1specs']
        # the name under which the leaf reviewer reads the file (as the re-check's leaves_d1.py names it)
        lname = '%s_sel%s_%s_%s.chk' % (t['spec'][:-5], t['corner'], t['group'], t['piece'].replace('_sel', '_s'))
    res['leaves'] = res['leaves_verified'] = None
    if res.get('verdict') == 'ACCEPT' and os.path.exists(chk):
        if spec_dir:
            try:
                res['leaves'], res['leaves_verified'] = leaf_verify(chk, spec_dir, lname)
            except Exception as ex:
                res['leaf_error'] = repr(ex)[:200]
    res['wall'] = round(time.time() - t0, 1)
    ok = res.get('digest_equal') and res.get('verdict') == 'ACCEPT' and res['leaves'] is not None and res['leaves'] == res['leaves_verified']
    res['status'] = 'accepted' if ok else 'FAILED'
    shutil.rmtree(wd, ignore_errors=True)
    return res


def cover(trees):
    """Cover of one class from the header lines of its accepted certificates (rule of the re-check's cover_bins.py).
    Every tile restricted by some RBINS line has its angle axis cut at the ends of all ranges into closed cells; an
    atom is one cell per restricted tile. An atom is covered if a certificate without containment leaves (H_leaves 0)
    keeps it, or if for one pattern each of the eight statements (corner 0..3, group 1, 2) has a certificate that
    keeps it. A header line "RHALF i A B C" restricts the centre of tile i to the closed half-plane
    A x + B y <= C/1024, and the line with (-A, -B, -C) is the opposite closed half-plane; the two together are the
    whole plane. An atom therefore also has one side for every half-plane that occurs in a header, and a certificate
    keeps an atom only if each of its RHALF lines has the chosen side (the model of independent_check/cover_split.py,
    read from the headers alone)."""
    acc = [t for t in trees if t['status'] == 'accepted' and t.get('header')]
    acc2 = acc

    def half(line):          # 'RHALF i A B C' -> (the half-plane up to sign, the sign of this line)
        i, A, B, C = (int(x) for x in line.split()[1:5])
        return (i,) + max((A, B, C), (-A, -B, -C)), (1 if (A, B, C) >= (-A, -B, -C) else -1)
    halfs = sorted(set(half(l)[0] for t in acc for l in t['header']['rhalf']))
    hs = {id(t): [(halfs.index(h), s) for h, s in map(half, t['header']['rhalf'])] for t in acc}
    tiles = sorted(set(tt for t in acc2 for tt, _, _ in t['header']['rbins']))
    cells = {}
    for tt in tiles:
        b = sorted(set([Fr(0), Fr(1)] + [x for t in acc2 for t2, lo, hi in t['header']['rbins'] if t2 == tt for x in (lo, hi)]))
        cells[tt] = list(zip(b[:-1], b[1:]))
    n = 2 ** len(halfs)
    for tt in tiles:
        n *= len(cells[tt])
    if n > 2000000:
        return dict(status='not computed', atoms=n)

    def keeps(t, atom):
        for tt, (a, b) in zip(tiles, atom):
            rs = [(lo, hi) for t2, lo, hi in t['header']['rbins'] if t2 == tt]
            if rs and not any(lo <= a and b <= hi for lo, hi in rs):
                return False
        return True
    import itertools
    bad = 0; first = None
    for atom in itertools.product(*[cells[tt] for tt in tiles]):
        k1 = [t for t in acc2 if keeps(t, atom)]
        for sides in itertools.product((1, -1), repeat=len(halfs)):
            k = [t for t in k1 if all(sides[j] == s for j, s in hs[id(t)])]
            okk = any(t['H_leaves'] == '0' for t in k)
            if not okk:
                pats = {}
                for t in k:
                    pats.setdefault(t['pattern'], set()).add((t['corner'], t['group']))
                okk = any(len(s) == 8 for s in pats.values())
            if not okk:
                bad += 1
                first = first or [(tt, str(a), str(b)) for tt, (a, b) in zip(tiles, atom)] + [('RHALF %d %d %d %d' % h, s) for h, s in zip(halfs, sides)]
    st = 'covered' if bad == 0 else 'not covered'
    return dict(status=st, atoms=n, atoms_not_covered=bad, first_atom_not_covered=first, half_planes=len(halfs))


# ------------------------------------------------------------------ main
def main():
    if '--make-tables' in sys.argv:
        make_tables(opt('--make-tables')); return
    T0 = time.time()
    c0 = os.times()
    bindir = opt('--bin')
    if not bindir:
        sys.exit('give --bin DIR (see the header of this script)')
    a = dict(bin=os.path.abspath(bindir), f1=opt('--f1-dir'), f2=opt('--f2-dir'), h1specs=opt('--h1-dir'), certs=opt('--certs'))
    jobs = int(opt('--jobs', 2))
    tasks = list(csv.DictReader(open(TASKS)))
    byU = {case_key('%s %s %s %s' % (t['u1'], t['u2'], t['u3'], t['u4'])): t for t in tasks}
    trees = list(csv.DictReader(open(TREETASKS)))
    bycls = {}
    for t in trees:
        bycls.setdefault(case_key(t['cls']), []).append(t)
    status = {case_key(r['cls']): r['group'] for r in csv.DictReader(open(STATUS))}
    side = [k for k, g in status.items() if g in ('trees', 'pieces')]
    sel_x, sel_t = [], []
    if '--all' in sys.argv:
        sel_x = sorted(byU); sel_t = sorted(side)
    elif '--sample' in sys.argv:
        rng = random.Random(int(opt('--seed', 0)))
        mx = float(opt('--max-checker-seconds', 1e18))
        pool = sorted(k for k, t in byU.items() if t['recorded_checker_s'] and float(t['recorded_checker_s']) <= mx)
        bystream = {}
        for k in pool:
            bystream.setdefault(byU[k]['stream'], []).append(k)
        N = int(opt('--sample'))
        # --per-stream K cases of every producer stream first (default 1), then the rest at random from the pool
        for s in sorted(bystream):
            sel_x += rng.sample(bystream[s], min(len(bystream[s]), int(opt('--per-stream', 1))))
        rest = [k for k in pool if k not in sel_x]
        sel_x += rng.sample(rest, max(0, N - len(sel_x)))
        if opt('--trees-sample'):
            sel_t = [case_key(x) for x in opt('--trees-sample').split(';')]
    else:
        for x in [v for v in sys.argv[1:] if re.match(r'^\(?\d+[-,]\d+[-,]\d+[-,]\d+\)?$', v)]:
            k = case_key(x)
            (sel_x if k in byU else sel_t).append(k)
    work = opt('--work') or tempfile.mkdtemp(prefix='sq26replay_')
    os.makedirs(work, exist_ok=True)
    setup_gen(work, a['bin'])
    cfg = json.load(open(CFGJ)); cfg4 = json.load(open(CFGJ_C4))
    man = {int(r['class_id']): r for r in csv.DictReader(open(MANIFEST))}
    print('replay of the board of side 28107/5000: %d excluded cases, %d classes of the side argument, %d processes' % (len(sel_x), len(sel_t), jobs), flush=True)
    results = []

    def one_x(k):
        r = replay_excluded(byU[k], a['bin'], work, cfg, cfg4, man)
        print('%-8s %-16s %-10s %-11s engine %-8s digest_equal=%s e1check=%s used_disjoint=%s engine_s=%s checker_s=%s %s' % (
            r['status'], r['case'], r['stream'], r['engine'], r.get('engine_result', '-'), r.get('digest_equal'), r.get('verdict'), r.get('used_disjoint_U'),
            r.get('etime'), r.get('ctime'), r.get('reason', '')), flush=True)
        return r

    def one_t(t):
        r = replay_tree(t, a, work)
        print('%-8s %-16s %-3s %-45s digest_equal=%s e1check2=%s leaves=%s verified=%s checker_s=%s %s' % (
            r['status'], r['case'], r['source'], r['chk'][:45], r.get('digest_equal'), r.get('verdict'), r.get('leaves'), r.get('leaves_verified'),
            r.get('checker_s'), r.get('reason', '') or r.get('leaf_error', '')), flush=True)
        return r
    with ThreadPoolExecutor(jobs) as ex:
        results += list(ex.map(one_x, sel_x))
        tl = [t for k in sel_t for t in bycls.get(k, [])]
        tres = list(ex.map(one_t, tl))
    classes = []
    for k in sel_t:
        rs = [r for r in tres if case_key(r['case']) == k]
        sk = [r for r in rs if r['status'] == 'skipped']
        if not rs:
            c = dict(kind='class', case=cls_name(k), status='skipped', reason='no tree rows')
        elif sk:
            c = dict(kind='class', case=cls_name(k), status='skipped', reason='%d of %d trees could not be replayed (%s)' % (len(sk), len(rs), sk[0].get('reason')), trees=len(rs))
        else:
            cv = cover([dict(r, **next(t for t in bycls[k] if t['chk'] == r['chk'])) for r in rs])
            ok = all(r['status'] == 'accepted' for r in rs) and cv['status'] == 'covered'
            c = dict(kind='class', case=cls_name(k), status='accepted' if ok else 'FAILED', trees=len(rs), cover=cv)
        classes.append(c)
        print('class %-16s %s %s' % (c['case'], c['status'], c.get('reason', '') or json.dumps(c.get('cover'))[:200]), flush=True)
    for r in tres:
        r.pop('header', None)
    c1 = os.times()
    cpu = (c1.user - c0.user) + (c1.system - c0.system) + (c1.children_user - c0.children_user) + (c1.children_system - c0.children_system)
    allr = results + tres
    cnt = dict(cases_selected=len(sel_x) + len(sel_t),
               excluded=dict(replayed=sum(r['status'] != 'skipped' for r in results), accepted=sum(r['status'] == 'accepted' for r in results),
                             digest_equal=sum(bool(r.get('digest_equal')) for r in results), failed=sum(r['status'] == 'FAILED' for r in results),
                             skipped=sum(r['status'] == 'skipped' for r in results)),
               trees=dict(replayed=sum(r['status'] != 'skipped' for r in tres), accepted=sum(r['status'] == 'accepted' for r in tres),
                          digest_equal=sum(bool(r.get('digest_equal')) for r in tres), failed=sum(r['status'] == 'FAILED' for r in tres),
                          skipped=sum(r['status'] == 'skipped' for r in tres)),
               classes_of_side_argument=dict(accepted=sum(c['status'] == 'accepted' for c in classes), failed=sum(c['status'] == 'FAILED' for c in classes),
                                             skipped=sum(c['status'] == 'skipped' for c in classes)))
    failed = cnt['excluded']['failed'] + cnt['trees']['failed'] + cnt['classes_of_side_argument']['failed']
    skipped = cnt['excluded']['skipped'] + cnt['classes_of_side_argument']['skipped']
    verdict = 'FAIL' if failed else ('PASS' if not skipped else 'PASS FOR THE CASES REPLAYED (some cases skipped)')
    wall = time.time() - T0
    print('VERDICT: %s' % verdict)
    print('counts: %s' % json.dumps(cnt))
    print('wall time %.0f s, CPU time %.0f s (this process and its children; on Windows os.times() does not report the children, see the JSON)' % (wall, cpu))
    for c in classes:
        if c['status'] == 'skipped':
            print('not replayed: class %s: %s' % (c['case'], c['reason']))
    for r in results:
        if r['status'] == 'skipped':
            print('not replayed: case %s: %s' % (r['case'], r.get('reason')))
    cpu_sum = sum((r.get('etime') or 0) + (r.get('ctime') or 0) for r in results) + sum((r.get('wall') or 0) for r in tres)
    summ = dict(verdict=verdict, counts=cnt, wall_seconds=round(wall, 1), cpu_seconds_os_times=round(cpu, 1),
                sum_of_case_wall_seconds=round(cpu_sum, 1), jobs=jobs, results=allr, classes=classes)
    jp = opt('--json', 'replay_summary.json')
    with open(jp, 'w', newline='\n') as g:
        json.dump(summ, g, indent=1, default=str)
    print('summary written to %s' % jp)
    if not opt('--work'):
        shutil.rmtree(work, ignore_errors=True)
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
