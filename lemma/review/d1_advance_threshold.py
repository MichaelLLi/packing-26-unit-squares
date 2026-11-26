"""d1_advance_threshold.py -- for one arm advanced by tau toward the tip (slide -tau) and an
isotropic tolerance r around that point of the slide family: the smallest r at which the
local method finds a valid core configuration with side below U - 1e-7.  Continuation
downward in r from a tolerance where many starts succeed; each r also gets fresh starts."""
import sys, json
import numpy as np
import d1_geom as G, d1_attack_lib as A, d1_attack_run as R
U = G.U_FLOAT
CRIT = (2 - G.SQ2) / 4
rng = np.random.default_rng(5)
out = []
for arm in (12,):
    for tau in (0.0, 0.05, 0.10, 0.14):
        gap = CRIT - tau
        r_hi = gap / 1.2 + 1e-4
        reg = lambda r: A.make_region(r, r, overrides={arm: dict(slide=(-tau, -tau))})
        m = A.Model(reg(r_hi))
        _, ok1 = R.batch(m, 150, 100 + arm + int(1e4 * tau), 'random', None, '')
        _, ok2 = R.batch(m, 80, 200 + arm + int(1e4 * tau), 'vertex', None, '')
        below = sorted([o for o in ok1 + ok2 if o['L'] < U - 1e-7], key=lambda o: o['L'])
        if not below:
            out.append(dict(arm=arm, advance=tau, r_start=r_hi, found_at_start=False))
            print(json.dumps(out[-1]), flush=True)
            continue
        seen = {}
        for o in below:
            seen.setdefault(round((o['L'] - U) * 2e5), o)
        pool = [o["x"] for o in list(seen.values())[:6]]
        r = r_hi
        last = (r_hi, below[0]['L'] - U)
        step = gap / 80.0
        while r - step > 0:
            r2 = r - step
            mm = A.Model(reg(r2))
            found = []
            for x in pool:
                for rep in range(3):
                    y = R.project(x, mm)
                    if rep:
                        y[:3 * A.NSQ] += rng.normal(0, 0.02 * r2 + 1e-5, 3 * A.NSQ)
                        y = R.project(y, mm)
                    res = mm.solve(y, maxiter=600)
                    rp = mm.report(res.x)
                    if R.valid(rp) and rp['L'] < U - 1e-7:
                        rp['x'] = res.x
                        found.append(rp)
            if not found:
                break
            found.sort(key=lambda o: o['L'])
            seen = {}
            for o in found:
                seen.setdefault(round((o['L'] - U) * 2e5), o)
            pool = [o["x"] for o in list(seen.values())[:6]]
            r = r2
            last = (r, found[0]['L'] - U)
        row = dict(arm=arm, advance=tau, critical_minus_advance=gap, r_start=r_hi, found_at_start=True,
                   smallest_r=last[0], L_minus_U_there=last[1], step=step, ratio_gap_over_r=gap / last[0],
                   lemma_first_order_r=gap / (2 * G.SQ2 + 1 / G.SQ2 + 0.5))
        out.append(row)
        print(json.dumps(row), flush=True)
json.dump(out, open('attack_advance_threshold.json', 'w'), indent=1)
