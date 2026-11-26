"""Reference implementation of the single-interval test of cpverify, written separately.

It works in the original coordinates with exact rationals (gmpy2.mpq) and with generic
segment geometry: every edge is a closed segment given by its two end points, every pair of
edges is intersected by the general formula, and membership in a square is tested with the
two axis inequalities.  cpverify works in rotated integer coordinates with special formulas
for each pair type.  Agreement of the status and of the two counts (candidate points in B,
failing candidates) on every interval is the cross-check.

Usage: python cpref.py input.txt intervals.txt out.txt [--grid N]
  intervals.txt: lines "a k ..." (further columns ignored)
  out.txt: lines "a k STATUS ncand nfail" in the format of "cpverify --list"
  --grid N: additionally, for every interval, test numerically (floating point) an N x N grid of
            points of B for membership in the union of the squares; the number of uncovered grid
            points is appended as a sixth column.
Also checks that the intervals marked PASS in the third column of intervals.txt (if present)
tile [0, 1] exactly.
"""
import sys
from gmpy2 import mpq, mpz
import gmpy2

SB = 40


def read_input(path):
    tok = open(path).read().split()
    assert tok[0] == 'L' and tok[2] == 'RHO' and tok[4] == 'MARKS'
    L = mpq(tok[1]); rho = mpq(tok[3]); n = int(tok[5])
    marks = [(mpq(tok[6 + 2 * i]), mpq(tok[7 + 2 * i])) for i in range(n)]
    return L, rho, marks


def uvec(t):
    return ((1 - t * t) / (1 + t * t), 2 * t / (1 + t * t))


def cross(a, b):
    return a[0] * b[1] - a[1] * b[0]


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1]


def floor_q(x):
    return mpz(gmpy2.floor(x)) if isinstance(x, float) else x.numerator // x.denominator


def interval_data(L, rho, marks, a, k):
    """Returns None if the angle condition fails, else (um, vm, rhop, lo, hi, empty)."""
    tlo = mpq(a, mpz(1) << k); thi = mpq(a + 1, mpz(1) << k); tmid = (tlo + thi) / 2
    ul, um, uh = uvec(tlo), uvec(tmid), uvec(thi)
    assert dot(um, um) == 1
    kap = mpq(0)
    for ue in (ul, uh):
        cosd = dot(um, ue); sind = abs(cross(um, ue))
        if not (cosd > 0 and sind <= cosd):
            return None
        kap = max(kap, cosd + sind)
    two_s = mpz(1) << SB
    rhop = mpq(floor_q(rho / kap * two_s), two_s)
    Dm = L.denominator
    for x, y in marks:
        Dm = gmpy2.lcm(Dm, gmpy2.lcm(x.denominator, y.denominator))
    S = Dm * two_s
    hmin = min((ue[0] + ue[1]) / 2 for ue in (ul, uh))
    lo = mpq(floor_q(hmin * S), S); hi = L - lo
    empty = hi < lo
    if hi == lo:
        lo -= mpq(1, S); hi += mpq(1, S)
    vm = (-um[1], um[0])
    return um, vm, rhop, lo, hi, empty


def test_interval(L, rho, marks, a, k, grid=0):
    d = interval_data(L, rho, marks, a, k)
    if d is None:
        return 'ANGLE', 0, 0, -1
    um, vm, rhop, lo, hi, empty = d
    if rhop <= 0:
        return 'FAIL', 0, 1, -1
    if empty:
        return 'PASS', 0, 0, -1
    edges = []
    bc = [(lo, lo), (hi, lo), (hi, hi), (lo, hi)]
    for i in range(4):
        edges.append((bc[i], bc[(i + 1) % 4]))
    for (mx, my) in marks:
        cs = []
        for (sa, sb) in ((1, 1), (-1, 1), (-1, -1), (1, -1)):
            cs.append((mx + rhop * (sa * um[0] + sb * vm[0]), my + rhop * (sa * um[1] + sb * vm[1])))
        for i in range(4):
            edges.append((cs[i], cs[(i + 1) % 4]))
    dirs = [(e[1][0] - e[0][0], e[1][1] - e[0][1]) for e in edges]
    ncand = 0; nfail = 0
    ne = len(edges)
    for i in range(ne):
        e0 = edges[i][0]; d1 = dirs[i]
        for j in range(i + 1, ne):
            d2 = dirs[j]
            den = cross(d1, d2)
            if den == 0:
                continue
            f0 = edges[j][0]
            w = (f0[0] - e0[0], f0[1] - e0[1])
            s_ = cross(w, d2) / den
            if s_ < 0 or s_ > 1:
                continue
            t_ = cross(w, d1) / den
            if t_ < 0 or t_ > 1:
                continue
            z = (e0[0] + s_ * d1[0], e0[1] + s_ * d1[1])
            if not (lo <= z[0] <= hi and lo <= z[1] <= hi):
                continue
            ncand += 1
            ok = False
            for (mx, my) in marks:
                p = (z[0] - mx, z[1] - my)
                if abs(dot(um, p)) < rhop and abs(dot(vm, p)) < rhop:
                    ok = True; break
            if not ok:
                nfail += 1
    unc = -1
    if grid:
        import numpy as np
        g = np.linspace(float(lo), float(hi), grid)
        X, Y = np.meshgrid(g, g)
        cov = np.zeros(X.shape, dtype=bool)
        ux, uy = float(um[0]), float(um[1]); r = float(rhop)
        for (mx, my) in marks:
            px = X - float(mx); py = Y - float(my)
            cov |= (np.abs(ux * px + uy * py) <= r) & (np.abs(-uy * px + ux * py) <= r)
        unc = int((~cov).sum())
    return ('FAIL' if nfail else 'PASS'), ncand, nfail, unc


if __name__ == '__main__':
    inp, ivf, outp = sys.argv[1], sys.argv[2], sys.argv[3]
    grid = int(sys.argv[sys.argv.index('--grid') + 1]) if '--grid' in sys.argv else 0
    L, rho, marks = read_input(inp)
    rows = [ln.split() for ln in open(ivf) if ln.strip()]
    # tiling check of the PASS intervals
    leaves = sorted((mpq(int(r[0]), mpz(1) << int(r[1])), mpq(int(r[0]) + 1, mpz(1) << int(r[1]))) for r in rows if len(r) > 2 and r[2] == 'PASS')
    if leaves:
        ok = leaves[0][0] == 0 and leaves[-1][1] == 1 and all(leaves[i][1] == leaves[i + 1][0] for i in range(len(leaves) - 1))
        print('PASS intervals: %d; they tile [0,1] exactly: %s' % (len(leaves), ok), flush=True)
    with open(outp, 'w') as out:
        for r in rows:
            a, k = int(r[0]), int(r[1])
            st, nc, nf, unc = test_interval(L, rho, marks, a, k, grid)
            out.write('%d %d %s %d %d' % (a, k, st, nc, nf) + (' %d' % unc if grid else '') + '\n')
            out.flush()
    print('done', outp)
