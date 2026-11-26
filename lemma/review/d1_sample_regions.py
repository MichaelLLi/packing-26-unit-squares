"""d1_sample_regions.py -- float sampling of the eleven regions with the pointwise checker
d1_thm1_check.full_check (which decides the existence of s, s' itself and does not use the
rule of Section 6).  For each instance: random points and random vertices of the tolerance
box around random slide-family points.  Also the same with the tolerances multiplied by 1.25."""
import json, math
import numpy as np
import d1_geom as G, d1_thm1_check as T, d1_census as C
U = G.U_FLOAT
rng = np.random.default_rng(11)
out = []
for inst in C.load_instances():
    for scale in (1.0, 1.25):
        nfail = 0
        worst = {}
        N = 4000
        for k in range(N):
            cfg = {}
            vertex = (k % 2 == 0)
            for i in G.CORE:
                role = G.ROLE[i]
                c0 = G.cat_float(i)
                d = G.slide_dir_float(i)
                lo, hi = inst['slides'].get(role, (0.0, 0.0)) if i in G.SLIDERS else (0.0, 0.0)
                t = rng.uniform(lo, hi) if not vertex else rng.choice([lo, hi])
                r = inst['rho'][role] * scale
                dl = inst['delta'][role] * scale
                if vertex:
                    ox, oy, od = rng.choice([-r, r]), rng.choice([-r, r]), rng.choice([-dl, dl])
                else:
                    ox, oy, od = rng.uniform(-r, r), rng.uniform(-r, r), rng.uniform(-dl, dl)
                cfg[i] = (c0[0] + t * d[0] + ox, c0[1] + t * d[1] + oy, G.cat_angle_float(i) + od)
            fc = T.full_check(cfg, U, U)
            if not fc['hyp_ok']:
                nfail += 1
            for kk, v in fc['margins'].items():
                if kk != 'G':
                    worst[kk] = min(worst.get(kk, 1e9), v)
        row = dict(instance=inst['name'], scale=scale, samples=N, hypotheses_fail=nfail,
                   smallest={k: round(v, 5) for k, v in worst.items()})
        out.append(row)
        print(json.dumps(row), flush=True)
json.dump(out, open('sample_regions.json', 'w'), indent=1)
