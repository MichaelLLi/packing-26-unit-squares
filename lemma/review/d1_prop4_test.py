"""d1_prop4_test.py -- numerical test of Proposition 4: on the slide family x0 + t.d the
hypotheses (H1)-(H3) hold and (G) stays satisfiable for small rotations of either sign of
the inner squares iff  -1 < t_A < 1, -(2-sqrt2)/4 < t_T < (2+sqrt2)/4, and at the east
corners -1 < t_C < 1 and |t_A - t_C| < 1.  Random slide vectors, float evaluation with
d1_thm1_check.full_check; inner squares rotated by +eps and by -eps."""
import math, json
import numpy as np
import d1_geom as G, d1_thm1_check as T
U = G.U_FLOAT
CRIT = (2 - G.SQ2) / 4
rng = np.random.default_rng(3)
eps = 1e-5
n = 20000
agree = 0
dis = []
npos = 0
margin_skip = 0
for k in range(n):
    t = {}
    for i in G.SLIDERS:
        role = G.ROLE[i]
        if rng.random() < 0.5:
            t[i] = rng.uniform(-1.3, 1.3) if role != 'T' else rng.uniform(-0.4, 1.1)
        else:      # near the family ranges, so that many samples satisfy the conditions
            t[i] = rng.uniform(-0.2, 0.9) if role != 'T' else rng.uniform(-0.2, 0.9)
    pred = True
    near = False
    for c, cd in G.CORNERS.items():
        tA, tT = t[cd['A']], t[cd['T']]
        conds = [1 - abs(tA), tT + CRIT, (2 + G.SQ2) / 4 - tT]
        if cd['C'] is not None:
            tC = t[cd['C']]
            conds += [1 - abs(tC), 1 - abs(tA - tC)]
        if min(conds) <= 0:
            pred = False
        if min(abs(v) for v in conds) < 1e-3:
            near = True
    if near:
        margin_skip += 1
        continue
    ok_all = True
    for sgn in (+1, -1):
        cfg = {}
        for i in G.CORE:
            c0 = G.cat_float(i)
            d = G.slide_dir_float(i)
            tt = t.get(i, 0.0)
            th = G.cat_angle_float(i) + (sgn * eps if G.ROLE[i] == 'B' else 0.0)
            cfg[i] = (c0[0] + tt * d[0], c0[1] + tt * d[1], th)
        fc = T.full_check(cfg, U, U)
        ok_all = ok_all and fc['hyp_ok']
    npos += pred
    if ok_all == pred:
        agree += 1
    else:
        dis.append(dict(t={str(i): v for i, v in t.items()}, predicted=pred, measured=ok_all))
out = dict(samples=n, skipped_near_a_limit=margin_skip, tested=n - margin_skip,
           predicted_true=npos, agree=agree, disagree=len(dis), examples=dis[:5])
print(json.dumps(out, indent=1))
json.dump(out, open('audit_prop4_test.json', 'w'), indent=1)
