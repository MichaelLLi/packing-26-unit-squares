"""c5lib.py -- helpers of agent c5: angle grids with bands, class lookup, one engine run with optional exact check.

cluster specifications (first entry is the kind):
  ['uniform', K]                     c1's uniform grid with denominator 4096 (K up to about 800)
  ['uniformq', K, Q]                 the same with denominator Q
  ['adaptive', kfine, band, coarse]  c1's adaptive grid
  ['bands', Q, [[d0, d1, step], ...]] bins of width `step` degrees on [d0, d1) degrees; the bands must tile [0, 90].
                                     Breakpoints are t = round(tan(theta/2) * Q) / Q, duplicates removed.
  ['explicit', Q, [p_0, ..., p_K]]   breakpoints t_k = p_k / Q, as produced by refine_grid.
A certificate states its breakpoints explicitly, so a checker does not need this file.
"""
import os, sys, json, math, time, hashlib, subprocess, tempfile
from fractions import Fraction as Fr
import sqlib
from sqlib import run_engine, write_bundle, angle_grid, angle_grid_adaptive, mark_symmetries, classes

HERE = os.path.dirname(os.path.abspath(__file__))
FAST = os.path.join(HERE, 'checker_fast.exe' if os.name == 'nt' else 'checker_fast')
E1CHECK = os.path.join(HERE, 'e1check')
E1CFG = os.path.join(HERE, 'e1cfg_n26master_56214_10000.txt')
U_SIDE = (7 + 3 * math.sqrt(2)) / 2


def grid_bands(Q, bands):
    degs = [0.0]
    for (d0, d1, step) in bands:
        assert abs(degs[-1] - d0) < 1e-9, (degs[-1], d0)
        n = max(1, int(round((d1 - d0) / step)))
        for k in range(1, n + 1):
            degs.append(d0 + (d1 - d0) * k / n)
    assert abs(degs[-1] - 90.0) < 1e-9
    ps = [round(math.tan(math.radians(d) / 2) * Q) for d in degs]
    ps[0] = 0; ps[-1] = Q
    ps = sorted(set(ps))
    return [(p, Q) for p in ps]


def make_grid(spec):
    if spec[0] == 'uniform':
        return angle_grid(spec[1])
    if spec[0] == 'uniformq':
        return angle_grid(spec[1], Q=spec[2])
    if spec[0] == 'adaptive':
        return angle_grid_adaptive(spec[1], spec[2], spec[3])
    if spec[0] == 'bands':
        return grid_bands(spec[1], spec[2])
    if spec[0] == 'explicit':
        return [(p, spec[1]) for p in spec[2]]
    raise ValueError(spec)


def refine_grid(grid, live, factor=3, located_deg=15.0, pad=1, min_step_deg=0.0, Q=1 << 20):
    """Subdivide into `factor` parts (uniform in theta) every bin that is live, or within `pad` bins of a live bin, for a
    tile whose live bins cover at most `located_deg` degrees in total.  `live`: per tile, the list of runs [first, last]
    of live bins (LIVE lines of engine_c5v1).  Old breakpoints are kept exactly (Q must be a multiple of the old
    denominator).  Returns ['explicit', Q, [p_0, ..., p_K]]."""
    degs = grid_degrees(grid); K = len(grid) - 1
    mark = [False] * K
    for runs in live:
        tot = sum(degs[b + 1] - degs[a] for a, b in runs)
        if tot > located_deg:
            continue
        for a, b in runs:
            for j in range(max(0, a - pad), min(K - 1, b + pad) + 1):
                mark[j] = True
    ps = []
    for j in range(K):
        p, q = grid[j]
        assert Q % q == 0
        ps.append(p * (Q // q))
        if mark[j] and (degs[j + 1] - degs[j]) / factor >= min_step_deg - 1e-12:
            for k in range(1, factor):
                d = degs[j] + (degs[j + 1] - degs[j]) * k / factor
                ps.append(round(math.tan(math.radians(d) / 2) * Q))
    ps.append(grid[K][0] * (Q // grid[K][1]))
    ps = sorted(set(ps))
    return ['explicit', Q, ps]


def grid_degrees(grid):
    return [math.degrees(2 * math.atan(p / q)) for p, q in grid]


def load_config(path=None):
    path = path or os.path.join(HERE, 'cfg_n26master_56214_10000.json')
    cfg = json.load(open(path))
    L = Fr(cfg['L']); rho = Fr(cfg['rho'])
    marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
    perms = mark_symmetries(marks, L)
    cls = classes(len(marks), len(marks) - cfg['n'], perms)
    return cfg, L, rho, marks, perms, cls


def class_index(cls, perms):
    """Map from any unassigned set (sorted tuple) to the class index."""
    idx = {}
    for i, (U, _) in enumerate(cls):
        for p in perms:
            idx[tuple(sorted(p[u] for u in U))] = i
    return idx


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for blk in iter(lambda: f.read(1 << 20), b''):
            h.update(blk)
    return h.hexdigest()


def own_norm(c, th, m):
    dx, dy = m[0] - c[0], m[1] - c[1]
    u = (math.cos(th), math.sin(th))
    return max(abs(u[0] * dx + u[1] * dy), abs(-u[1] * dx + u[0] * dy))


def owners_of(poses, marksf):
    out = []
    for (x, y, th) in poses:
        d = sorted((own_norm((x, y), th, m), i) for i, m in enumerate(marksf))
        out.append((d[0][1], d[0][0], d[1][0] - d[0][0]))
    return out


def run_one(L, rho, marks, U, lev, workdir, check=True, keep=None, control=None, tag=''):
    """One engine run on the class with unassigned set U at level lev; exact check if EXCLUDED.
    Returns a dict (result, nodes, leaves, steps, etime, check, ctime, sha256, checker, surv, cand)."""
    grid = make_grid(lev['grid']); K = len(grid) - 1
    A = [i for i in range(len(marks)) if i not in U]
    cf = os.path.join(workdir, 'proof_%s%s.txt' % ('_'.join(map(str, U)), tag))
    r = run_engine(L, rho, marks, A, A, K=K, grid=grid, maxnodes=lev.get('maxnodes', 1), mindepth=lev.get('mindepth', 5e-4),
                   wtheta=lev.get('wtheta', 0.6), pairmode=lev.get('pairmode', 1), cert=cf, workdir=workdir, timeout=lev.get('timeout', 3600),
                   engine=lev.get('engine'), probe=lev.get('probe', 0), maxdepth=lev.get('maxdepth', 80), probesweeps=lev.get('probesweeps', 40),
                   control=control, maxsweeps=lev.get('maxsweeps', 400))
    t = dict(U=list(U), K=K, result=r['result'], nodes=r.get('nodes'), leaves=r.get('leaves'), steps=r.get('steps'), etime=r.get('time'))
    sw = [ln.split() for ln in r.get('raw', '').splitlines() if ln.startswith('SWEEPS ')]
    if sw:
        t['sweeps'] = int(sw[0][1]); t['sweepcap'] = int(sw[0][3])
    if control is not None:
        t['control'] = r.get('control'); t['violations'] = len(r.get('violations', []))
    print('ENGINE %s U=%s K=%d nodes=%s steps=%s time=%s' % (r['result'], ','.join(map(str, U)), K, r.get('nodes'), r.get('steps'), r.get('time')), flush=True)
    if r['result'] == 'EXCLUDED' and check:
        bundle = os.path.join(workdir, 'class_%s%s.cert' % ('_'.join(map(str, U)), tag))
        write_bundle(bundle, L, rho, marks, A, A, grid, cf)
        t0 = time.time()
        # checker of record since 12:30 on 26 November: e1's independent exact checker (c1's checker_fast accepts false
        # certificates after a split).  checker_fast is used only where e1check is not installed (small tests on the PC).
        if os.path.exists(E1CHECK) and os.path.exists(E1CFG):
            p = subprocess.run([E1CHECK, E1CFG, bundle, ','.join(map(str, U))], capture_output=True, text=True)
            out = p.stdout + chr(10) + p.stderr
            t['checker_name'] = 'e1check'
        else:
            out = subprocess.run([FAST, bundle], capture_output=True, text=True).stdout
            t['checker_name'] = 'checker_fast'
        t['ctime'] = round(time.time() - t0, 2)
        v = [ln for ln in out.splitlines() if ln.split() and ln.split()[0] in ('ACCEPT', 'REJECT')]
        t['check'] = v[0].split()[0] if v else 'ERROR'
        t['checker'] = ' '.join(x for x in (v[0].split()[2:] if v else []) if not x.startswith('tiles='))[:400]
        t['splits'] = sum(1 for ln in open(cf) if ln.startswith('S '))
        if t['check'] != 'ACCEPT':                      # keep a certificate that the checker does not accept
            rej = os.path.join(HERE, 'rejects'); os.makedirs(rej, exist_ok=True)
            import shutil as _sh
            _sh.copy(bundle, os.path.join(rej, os.path.basename(bundle)))
            t['kept'] = os.path.join(rej, os.path.basename(bundle))
        t['sha256'] = sha256_file(bundle)
        t['certbytes'] = os.path.getsize(bundle)
        if keep:
            os.makedirs(keep, exist_ok=True)
            import shutil
            shutil.move(bundle, os.path.join(keep, os.path.basename(bundle)))      # the work directory can be on another file system
        else:
            os.remove(bundle)
    elif r['result'] != 'EXCLUDED':
        lv = [[int(x) for x in ln.split()[5:]] for ln in r.get('raw', '').splitlines() if ln.startswith('LIVE ')]
        if lv:
            t['live'] = [[[w[k], w[k + 1]] for k in range(0, len(w), 2)] for w in lv]
        cv = [[int(x) for x in ln.split()[5:]] for ln in r.get('raw', '').splitlines() if ln.startswith('CLIVE ')]
        if cv:
            t['clive'] = [[[w[k], w[k + 1]] for k in range(0, len(w), 2)] for w in cv]
        t['surv'] = [(s['mark'], s['live'], s['rng'], [round(x, 4) for x in s['box']]) for s in r.get('surv', [])]
        if r.get('cand'):
            t['candsize'] = r.get('candsize')
            t['cand'] = [[c['mark'], round(c['x'], 5), round(c['y'], 5), round(c['theta'], 5), round(c['dx'], 5), round(c['dy'], 5)] + c['bins'] for c in r['cand']]
        if r['result'] == 'ERROR':
            t['raw'] = r.get('raw', '')[-500:]
    if os.path.exists(cf):
        os.remove(cf)
    return t
