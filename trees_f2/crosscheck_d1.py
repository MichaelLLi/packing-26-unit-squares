"""crosscheck_d1.py -- pointwise control of the containment leaves with reviewer d1's formulas.

For kept checker outputs (chk/*.chk: exact tile domains of the containment leaves of a statement tree), random poses
are drawn inside the domains of the core tiles of the corner, mapped to the catalogue frame with f1lib.sym_apply, and the
hypotheses of the statement are evaluated with d1's function corner_quantities (d1_geom_copy.py is an unmodified copy of
d1_lemma_review/d1_geom.py, floating point).  Group 1: all five margins of (H1) must be positive.  Group 2: some s in
(0, 1) and, at an east corner, some s' in (0, 1) must satisfy (H2a), (H2b), (H3a), (H3b) and (G); they are searched on
a grid of 400 values each.  A point where the hypotheses fail would contradict the leaf.

Usage: python crosscheck_d1.py spec.json chk_file sel [leaves] [points per leaf]
"""
import json
import math
import random
import sys

import numpy as np

import f1lib as F
import d1_geom_copy as D

CORNER_NAME = ['SW', 'SE', 'NW', 'NE']


def parse(path):
    leaves = []
    for ln in open(path):
        if ln.startswith('HLEAF'):
            leaves.append({})
        elif ln.startswith('HT '):
            w = ln.split()
            i = int(w[1]); k = w.index('bins'); bins = []; j = k + 1
            while j < len(w) and w[j] != 'r':
                a, b = w[j].split('-'); bins.append((int(a), int(b))); j += 1
            r = []
            if j < len(w):
                for x in w[j + 1:j + 9]:
                    n, d = x.split('/'); r.append(int(n) / int(d))
            leaves[-1][i] = (bins, r)
    return leaves


def main():
    spec = json.load(open(sys.argv[1]))
    leaves = parse(sys.argv[2])
    k, grp = [int(x) for x in sys.argv[3].split(',')]
    nleaf = int(sys.argv[4]) if len(sys.argv) > 4 else 150
    npts = int(sys.argv[5]) if len(sys.argv) > 5 else 20
    rng = random.Random(1)
    h = tuple(spec['h']); Lf = spec['L']; SH = (Lf - F.U) / 2
    thq = [2 * math.atan(p / q) for p, q in spec['grid']]
    tiles = spec['tiles']
    cname = CORNER_NAME[k]
    c = D.CORNERS[cname]
    roles = [c['B']] + ([c['T'], 15] if grp == 1 else [c['A']] + ([c['C']] if c['C'] is not None else []))
    ctx = D.FloatCtx()
    sel = leaves if len(leaves) <= nleaf else rng.sample(leaves, nleaf)
    npt = nfail = 0; worst = 1e9
    svals = np.linspace(0.0005, 0.9995, 400)
    for doms in sel:
        for _ in range(npts):
            poses = {}
            for r in roles:
                bins, rr = doms[tiles.index(spec['role_mark'][str(r)])]
                for _try in range(1000):
                    x = rng.uniform(-rr[1], rr[0]); y = rng.uniform(-rr[3], rr[2])
                    if -rr[5] <= x + y <= rr[4] and -rr[7] <= y - x <= rr[6]:
                        break
                allb = [a for (a0, a1) in bins for a in range(a0, a1 + 1)]
                a = rng.choice(allb)
                th = rng.uniform(thq[a], thq[a + 1])
                Q = F.sym_apply(h, np.array([[x, y, th]]), Lf)
                a0 = math.pi / 4 if r in F.TILTED else 0.0
                dev = float(F.fold(np.array([Q[0, 2] - a0]))[0])
                poses[r] = (Q[0, 0] - SH, Q[0, 1] - SH, dev)
            npt += 1
            if grp == 1:
                q = D.corner_quantities(ctx, cname, poses, F.U, need=('H1',))
                m = min(q['m_H1a_lo'], q['m_H1a_up'], q['m_H1b'], q['m_H1c_lo'], q['m_H1c_ord'])
            else:
                beta = D.frame_angle_dev(cname, poses[c['B']][2])
                mm = c['m']
                best = -1e9
                # margins as functions of s (and s'): evaluate on grids
                m2 = []
                for s in svals:
                    q = D.corner_quantities(ctx, cname, poses, F.U, s=float(s), need=('H2',))
                    m2.append(min(q['m_H2a'], q['m_H2b']))
                m2 = np.array(m2)
                if c['C'] is not None:
                    m3 = []
                    for sp in svals:
                        q = D.corner_quantities(ctx, cname, poses, F.U, sp=float(sp), need=('H3',))
                        m3.append(min(q['m_H3a'], q['m_H3b']))
                    m3 = np.array(m3)
                    sps = svals
                else:
                    sps = np.array([0.0, 1.0]); m3 = np.array([1.0, 1.0])       # west corner: s' is any number of [0, 1]
                G = math.sin(beta) * (svals[:, None] - sps[None, :]) - (mm + 2) * (1 - math.cos(beta))
                M = np.minimum(np.minimum(m2[:, None], m3[None, :]), G + 1e-15)
                m = float(M.max())
            worst = min(worst, m)
            if not m > 0:
                nfail += 1
    print('%s sel %s: %d leaves sampled of %d, %d points; points where the hypotheses fail by d1 formulas: %d; smallest margin found %.2e'
          % (sys.argv[2].split('/')[-1].split('\\')[-1], sys.argv[3], len(sel), len(leaves), npt, nfail, worst))


if __name__ == '__main__':
    main()
