"""Turn numerical core configurations with side below U into exact rational ones.

The stress test finds, outside the region of the lemma, configurations of the 15 core squares that
satisfy the wall and disjointness conditions (W), (D) of LEMMA.md up to 1e-9 and have side L < U.
This script makes such a configuration exact: the centres are multiplied by 1 + eps (which opens
every contact by at least eps/2), every angle is replaced by a nearby angle with rational sine and
cosine, and every centre coordinate by a nearby rational.  The result is written to
counterexamples.json and is checked in exact rational arithmetic by verify_counterexample.py,
which does not import this file.

Two configurations are produced:
  1. the best configuration found by stress_local.py in the box of half-width 0.1 around the
     catalogue position;
  2. a configuration near the family point in which arm 12 is slid by -0.15, just beyond the limit
     -(2 - sqrt 2)/4 = -0.1464 of Proposition 4, found here in a box of half-width 0.01.
"""
import json
from fractions import Fraction
import numpy as np
from core_geom import CORE, U, reference, slide, pack, unpack, vertices, feasibility, WALLS
from slp import slp_min, IDX

EPS = 2e-5
DEN = 10 ** 9


def rational_pose(cx, cy, th):
    t = Fraction(round(np.tan(th / 2) * DEN), DEN)
    c = (1 - t * t) / (1 + t * t)
    s = 2 * t / (1 + t * t)
    return Fraction(round(cx * DEN), DEN), Fraction(round(cy * DEN), DEN), c, s


def make(x, name, centre_desc, centre_cfg, claimed_r):
    cfg = unpack(np.array(x))
    out = {}
    Lmax = Fraction(0)
    for i in CORE:
        cx, cy, th = cfg[i]
        X, Y, c, s = rational_pose(cx * (1 + EPS), cy * (1 + EPS), th)
        out[str(i)] = dict(x=str(X), y=str(Y), cos=str(c), sin=str(s))
        if (i, 'xL') in WALLS:
            Lmax = max(Lmax, X + (abs(c) + abs(s)) / 2)
        if (i, 'yL') in WALLS:
            Lmax = max(Lmax, Y + (abs(c) + abs(s)) / 2)
    L = Fraction(int(Lmax * 10 ** 8) + 1, 10 ** 8)
    return dict(name=name, centre=centre_desc, claimed_half_width=str(claimed_r), L=str(L),
                centre_slides={str(k): str(v) for k, v in centre_cfg.items()}, squares=out)


items = []
with open('stress_local_reference_seed11.json') as fh:
    res = json.load(fh)
r01 = [r for r in res if abs(r['r'] - 0.1) < 1e-12][0]
print('box 0.1 around the catalogue position: numerical L - U = %+.3e' % (r01['best']['L'] - U))
items.append(make(r01['best']['x'], 'catalogue_box_0.1', 'catalogue position', {}, Fraction(1002, 10000)))

rng = np.random.default_rng(5)
sl = Fraction(-15, 100)
base = pack(slide(reference(), {12: float(sl)}))
r = 0.01
best = (np.inf, None)
for run in range(12):
    x0 = base + rng.uniform(-r, r, base.size) * (run > 0)
    x, L, viol, it = slp_min(x0, base - r, base + r, iters=150)
    if viol < 1e-9 and L < best[0]:
        best = (L, x)
print('arm 12 slid by -0.15, box 0.01: numerical L - U = %+.3e' % (best[0] - U))
items.append(make(best[1], 'arm_slide_-0.15_box_0.01', 'family point with arm 12 slid by -3/20', {12: sl},
                  Fraction(102, 10000)))
with open('counterexamples.json', 'w') as fh:
    json.dump(dict(note='exact rational core configurations with side below U; see verify_counterexample.py',
                   items=items), fh, indent=1)
print('wrote counterexamples.json')
