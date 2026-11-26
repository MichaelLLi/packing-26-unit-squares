"""Numerical control of the cover claim on the final intervals, by a criterion different from the one cpverify uses.

Usage: python edge_sample.py input.txt intervals.txt [N]

If the box B of an interval were not covered by the squares Q_m, the boundary of the uncovered
set inside B would contain pieces of edges of the squares, and the points just outside such a
piece would be uncovered.  For every interval marked PASS the script therefore places N points
(default 4000) along each edge of each square, shifted outward by 1e-7, keeps those inside B,
and counts the points that lie in no square (floating point; closed squares).  It also tests
the four corners of B.  The inner squares and the box are computed with the exact code of
cpref.py and then converted to floating point.
"""
import sys
import numpy as np
from gmpy2 import mpq
import cpref

if __name__ == '__main__':
    inp, ivf = sys.argv[1], sys.argv[2]
    N = int(sys.argv[3]) if len(sys.argv) > 3 else 4000
    L, rho, marks = cpref.read_input(inp)
    mk = np.array([[float(x), float(y)] for x, y in marks])
    rows = [ln.split() for ln in open(ivf) if ln.strip()]
    s = np.linspace(0.0, 1.0, N)
    eps = 1e-7
    tot_pts = 0; tot_unc = 0; nint = 0; worst = None
    for r in rows:
        if r[2] != 'PASS':
            continue
        a, k = int(r[0]), int(r[1])
        d = cpref.interval_data(L, rho, marks, a, k)
        um, vm, rhop, lo, hi, empty = d
        if empty:
            continue
        ux, uy = float(um[0]), float(um[1]); rp = float(rhop); lo = float(lo); hi = float(hi)
        U = np.array([ux, uy]); V = np.array([-uy, ux])
        pts = [np.array([[lo, lo], [lo, hi], [hi, lo], [hi, hi]])]
        for (mx, my) in mk:
            for nrm, tng in ((U, V), (-U, V), (V, U), (-V, U)):
                base = np.array([mx, my]) + (rp + eps) * nrm
                pts.append(base[None, :] + ((2 * s - 1) * rp)[:, None] * tng[None, :])
        P = np.concatenate(pts)
        inb = (P[:, 0] >= lo) & (P[:, 0] <= hi) & (P[:, 1] >= lo) & (P[:, 1] <= hi)
        P = P[inb]
        cov = np.zeros(len(P), dtype=bool)
        for (mx, my) in mk:
            px = P[:, 0] - mx; py = P[:, 1] - my
            cov |= (np.abs(ux * px + uy * py) <= rp) & (np.abs(-uy * px + ux * py) <= rp)
        unc = int((~cov).sum())
        tot_pts += len(P); tot_unc += unc; nint += 1
        if unc and worst is None:
            worst = (a, k, unc)
    print('INPUT %s: final intervals %d, edge points inside B tested %d, uncovered %d%s'
          % (inp, nint, tot_pts, tot_unc, '' if worst is None else ' (first interval with uncovered points: a=%d k=%d, %d points)' % worst))
