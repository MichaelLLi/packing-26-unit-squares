"""Shared driver code: mark sets, classes, angle grids, engine runs and certificate files.

All problem data are exact rationals (fractions.Fraction).  The engine receives decimal
doubles; the checker receives the exact values from the certificate header.
"""
import os, sys, json, math, gzip, subprocess, itertools, tempfile, time
from fractions import Fraction as Fr

HERE = os.path.dirname(os.path.abspath(__file__))
ENGINE = os.path.join(HERE, 'engine.exe' if os.name == 'nt' else 'engine')


# ---------------------------------------------------------------- mark sets
def marks_n20(scale=Fr(99, 100)):
    """The 22 marks of Figure 3 of Bentz (arXiv:1606.03746) on the 5 x 5 board, scaled."""
    m = []
    for y in (Fr(9, 10), Fr(5, 2), Fr(41, 10)):
        for x in (1, 2, 3, 4):
            m.append((Fr(x) * scale, y * scale))
    for y in (Fr(17, 10), Fr(33, 10)):
        for x in (Fr(1, 2), Fr(3, 2), Fr(5, 2), Fr(7, 2), Fr(9, 2)):
            m.append((x * scale, y * scale))
    return sorted(m, key=lambda p: (p[1], p[0]))


def marks_n18(cap=Fr(4822876, 1000000)):
    """21-point rack of the n = 18 proof: five orbit representatives in units of cap/2000."""
    reps = [(390, 390), (617, 617), (797, 359), (1000, 716), (1000, 1000)]
    pts = set()
    for (a, b) in reps:
        for (x, y) in ((a, b), (b, a)):
            for sx in (x, 2000 - x):
                for sy in (y, 2000 - y):
                    pts.add((sx, sy))
    return sorted(((Fr(x, 2000) * cap, Fr(y, 2000) * cap) for (x, y) in pts), key=lambda p: (p[1], p[0]))


def marks_n26_rows(L):
    """30 marks of agent a3: six staggered rows of five."""
    L = Fr(L)
    m = []
    for r in range(6):
        y = Fr(9, 10) + r * (L - Fr(18, 10)) / 5
        for j in range(5):
            x = Fr(61, 100) + Fr(999, 1000) * j if r % 2 == 0 else L - Fr(61, 100) - Fr(999, 1000) * j
            m.append((x, y))
    return sorted(m, key=lambda p: (p[1], p[0]))


# ---------------------------------------------------------------- symmetries and classes
def board_symmetries(L):
    L = Fr(L)
    def mk(sw, fx, fy):
        def f(p):
            x, y = (p[1], p[0]) if sw else p
            return (L - x if fx else x, L - y if fy else y)
        return f
    return [mk(sw, fx, fy) for sw in (0, 1) for fx in (0, 1) for fy in (0, 1)]


def mark_symmetries(marks, L):
    """Permutations of the mark indices induced by the board symmetries that preserve the set."""
    idx = {p: i for i, p in enumerate(marks)}
    perms = []
    for f in board_symmetries(L):
        img = [idx.get(f(p)) for p in marks]
        if None not in img:
            perms.append(tuple(img))
    return perms


def classes(nm, k, perms):
    """Orbits of the k-subsets of range(nm) (the unassigned sets) under the permutations."""
    seen = set(); reps = []
    for U in itertools.combinations(range(nm), k):
        if U in seen:
            continue
        orb = {tuple(sorted(p[i] for i in U)) for p in perms}
        seen |= orb
        reps.append((U, len(orb)))
    return reps


# ---------------------------------------------------------------- angle grid
def angle_grid(K, Q=4096):
    """Breakpoints t_k = p_k/Q of t = tan(theta/2), nearly uniform in theta on [0, pi/2]."""
    ps = [round(math.tan(k * math.pi / (4 * K)) * Q) for k in range(K + 1)]
    ps[0] = 0; ps[K] = Q
    assert all(ps[i] < ps[i + 1] for i in range(K))
    return [(p, Q) for p in ps]


# ---------------------------------------------------------------- engine
def run_engine(L, rho, marks, tiles, assigned, K=32, maxnodes=1, mindepth=5e-4, wtheta=0.6,
               cert=None, dump=0, maxsweeps=400, timeout=None, grid=None, workdir=None, pairmode=1, control=None, engine=None, probe=0, maxdepth=80, probesweeps=40):
    """Run the engine on one sub-configuration.  Returns dict(result, nodes, leaves, steps, time, surv)."""
    grid = grid or angle_grid(K)
    fd, inp = tempfile.mkstemp(suffix='.txt', dir=workdir)
    with os.fdopen(fd, 'w') as f:
        f.write('L %.17g\nRHO %.17g\nMARKS %d\n' % (float(L), float(rho), len(marks)))
        for (x, y) in marks:
            f.write('%.17g %.17g\n' % (float(x), float(y)))
        f.write('K %d\n' % K)
        for (p, q) in grid:
            f.write('%d %d\n' % (p, q))
        f.write('TILES %d %s\n' % (len(tiles), ' '.join(map(str, tiles))))
        f.write('ASSIGNED %d %s\n' % (len(assigned), ' '.join(map(str, assigned))))
        f.write('MAXNODES %d\nMINDEPTH %.6g\nWTHETA %.6g\nMAXSWEEPS %d\nDUMP %d\nPAIRMODE %d\n' % (maxnodes, mindepth, wtheta, maxsweeps, dump, pairmode))
        if probe:
            f.write('PROBE %d' % probe + chr(10) + 'MAXDEPTH %d' % maxdepth + chr(10) + 'PROBESWEEPS %d' % probesweeps + chr(10))
        if control:
            f.write('CONTROL %d' % len(control) + chr(10))
            for (x, y, th) in control:
                f.write('%.17g %.17g %.17g' % (x, y, th) + chr(10))
        if cert:
            f.write('CERT %s\n' % cert.replace('\\', '/'))
    try:
        out = subprocess.run([os.path.join(HERE, engine + ('.exe' if os.name == 'nt' else '')) if engine else ENGINE, inp], capture_output=True, text=True, timeout=timeout).stdout
    except subprocess.TimeoutExpired:
        os.remove(inp)
        return dict(result='TIMEOUT', nodes=0, leaves=0, steps=0, time=timeout, surv=[])
    os.remove(inp)
    res = dict(result='ERROR', surv=[], raw=out)
    for line in out.splitlines():
        w = line.split()
        if w and w[0] == 'RESULT':
            res['result'] = w[1]
            for kv in w[2:]:
                k, v = kv.split('=')
                res[k] = float(v) if k == 'time' else int(v)
            K_ = K
        elif w and w[0] == 'CANDSIZE':
            res['candsize'] = float(w[1])
        elif w and w[0] == 'CAND':
            res.setdefault('cand', []).append(dict(mark=int(w[4]), x=float(w[6]), y=float(w[8]), theta=float(w[10]), dx=float(w[12]), dy=float(w[14]), bins=[int(w[16]), int(w[17]), int(w[18])]))
        elif w and w[0] == 'CONTROL':
            res['control'] = dict(kv.split('=') for kv in w[1:])
        elif w and w[0] == 'CONTROL_VIOLATION':
            res.setdefault('violations', []).append(line)
        elif w and w[0] == 'SURV':
            res['surv'].append(dict(tile=int(w[2]), mark=int(w[4]), live=int(w[6]), rng=w[7],
                                    box=tuple(float(x) for x in w[9:13])))
    return res


def frs(x):
    x = Fr(x)
    return '%d/%d' % (x.numerator, x.denominator)


def header_text(L, rho, marks, tiles, assigned, grid):
    out = ['L %s' % frs(L), 'RHO %s' % frs(rho), 'MARKS %d' % len(marks)]
    out += ['%s %s' % (frs(x), frs(y)) for (x, y) in marks]
    out += ['GRID %d' % len(grid)] + ['%d %d' % (p, q) for (p, q) in grid]
    out += ['TILES %d %s' % (len(tiles), ' '.join(map(str, tiles))), 'ASSIGNED %d %s' % (len(assigned), ' '.join(map(str, assigned))), 'PROOF']
    return '\n'.join(out) + '\n'


def write_bundle(path, L, rho, marks, tiles, assigned, grid, certfile):
    """Certificate file: exact problem data, then the proof tree written by the engine."""
    op = gzip.open if path.endswith('.gz') else open
    with op(path, 'wt') as g:
        g.write(header_text(L, rho, marks, tiles, assigned, grid))
        with open(certfile) as f:
            for line in f:
                g.write(line)


def dead_marks(certfile, tiles):
    """Marks of the tiles named in the terminal lines (E, M) of a proof tree."""
    out = []
    with open(certfile) as f:
        for line in f:
            if line[0] == 'E':
                out.append(tiles[int(line.split()[1])])
            elif line[0] == 'M':
                w = line.split(); out += [tiles[int(w[1])], tiles[int(w[2])]]
    return out


def find_lemma(L, rho, marks, A, K, grid=None, sizes=(2, 3, 4, 5, 6, 8, 10, 12, 16), workdir=None, **kw):
    """Exclude the class with assigned set A, then shrink the tile set around the dead tiles.
    Returns (result dict, tiles, certfile) for the smallest tile set that is still excluded."""
    workdir = workdir or tempfile.gettempdir()
    c0 = os.path.join(workdir, 'cert_full_%d.txt' % os.getpid())
    r0 = run_engine(L, rho, marks, A, A, K=K, grid=grid, cert=c0, workdir=workdir, **kw)
    if r0['result'] != 'EXCLUDED':
        return r0, list(A), None
    dm = dead_marks(c0, A)
    cx = sum(float(marks[m][0]) for m in dm) / len(dm); cy = sum(float(marks[m][1]) for m in dm) / len(dm)
    order = sorted(A, key=lambda m: (float(marks[m][0]) - cx) ** 2 + (float(marks[m][1]) - cy) ** 2)
    for k in sizes:
        if k >= len(A):
            break
        T = sorted(order[:k])
        c1 = os.path.join(workdir, 'cert_sub_%d.txt' % os.getpid())
        r1 = run_engine(L, rho, marks, T, A, K=K, grid=grid, cert=c1, workdir=workdir, **kw)
        if r1['result'] == 'EXCLUDED':
            return r1, T, c1
    return r0, list(A), c0


def angle_grid_adaptive(kfine=128, band_deg=10.0, coarse_factor=4, Q=4096):
    """Fine bins (quarter turn / kfine) within band_deg of theta = 0 and pi/2, coarser bins between."""
    step = 90.0 / kfine
    degs = [0.0]
    while degs[-1] < 90.0 - 1e-9:
        d = degs[-1]
        near = d < band_deg - 1e-9 or d > 90.0 - band_deg - 1e-9
        s = step if near else step * coarse_factor
        nxt = d + s
        if not near and nxt > 90.0 - band_deg + 1e-9:
            nxt = 90.0 - band_deg
        degs.append(min(nxt, 90.0))
    ps = [round(math.tan(math.radians(d) / 2) * Q) for d in degs]
    ps[0] = 0; ps[-1] = Q
    ps = sorted(set(ps))
    return [(p, Q) for p in ps]


def marks_n26_master(L, path=r'D:\square_packing\sq26\c2_marks\sets\R30master_L5.637.json'):
    """30 marks of agent c2 (row set valid up to L = 5.637), shifted by (L - 5.637)/2 in both coordinates."""
    import json as _json
    here = os.path.join(HERE, 'R30master_L5.637.json')
    d = _json.load(open(here if os.path.exists(here) else path))
    L = Fr(L); s = (L - Fr(d['L'])) / 2
    return sorted(((Fr(x) + s, Fr(y) + s) for x, y in d['marks']), key=lambda p: (p[1], p[0]))
