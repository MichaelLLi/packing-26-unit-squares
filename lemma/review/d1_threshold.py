"""d1_threshold.py -- smallest isotropic tolerance r (box centred at the catalogue position)
at which the local method still finds a valid core configuration with side below U - 1e-7.
Seeds: all valid results below U of 900 starts at r = 0.100; continuation in steps of 0.0002,
each seed followed separately (so that branches at different corners are not mixed)."""
import json
import numpy as np
import d1_geom as G, d1_attack_lib as A, d1_attack_run as R
U = G.U_FLOAT
rng = np.random.default_rng(77)
m0 = A.Model(A.make_region(0.100, 0.100))
_, ok1 = R.batch(m0, 600, 5100, 'random', None, '')
_, ok2 = R.batch(m0, 300, 7100, 'vertex', None, '')
below = sorted([o for o in ok1 + ok2 if o['L'] < U - 1e-7], key=lambda o: o['L'])
print('seeds at r = 0.100: %d valid results below U of %d valid; smallest L - U = %.6e' % (
    len(below), len(ok1) + len(ok2), below[0]['L'] - U), flush=True)
# distinct branches: cluster by rounded L
seen = {}
for o in below:
    seen.setdefault(round((o['L'] - U) * 1e6), o)
branches = list(seen.values())[:25]
print('distinct values of L among the seeds: %d (following %d)' % (len(seen), len(branches)), flush=True)
rows = []
overall = {}
for b, o in enumerate(branches):
    x = o['x']
    r = 0.100
    last = (r, o['L'] - U)
    while r > 0.085:
        r = round(r - 0.0002, 6)
        mm = A.Model(A.make_region(r, r))
        best = None
        for rep in range(4):
            y = R.project(x, mm)
            if rep > 0:
                y[:3 * A.NSQ] += rng.normal(0, 5e-4, 3 * A.NSQ)
                y = R.project(y, mm)
            res = mm.solve(y, maxiter=600)
            rp = mm.report(res.x)
            if R.valid(rp) and rp['L'] < U - 1e-7 and (best is None or rp['L'] < best[0]):
                best = (rp['L'], res.x.copy(), rp)
        if best is None:
            break
        x = best[1]
        last = (r, best[0] - U)
        if r not in overall or best[0] - U < overall[r][0]:
            overall[r] = (best[0] - U, R.cfg_of(x), best[2]['min_gap'], best[2]['low_viol'], best[2]['region_viol'])
    rows.append(dict(branch=b, start_L_minus_U=o['L'] - U, last_r=last[0], last_L_minus_U=last[1]))
    print(json.dumps(rows[-1]), flush=True)
rmin = min(overall) if overall else None
print('smallest tolerance with a valid configuration below U: r = %s, L - U = %.6e' % (rmin, overall[rmin][0] if rmin else float('nan')))
out = dict(rows=rows, smallest_r=rmin,
           by_r={str(r): dict(L_minus_U=v[0], min_gap=v[2], low_viol=v[3], region_viol=v[4]) for r, v in sorted(overall.items())},
           cfg_smallest={str(i): list(v) for i, v in overall[rmin][1].items()} if rmin else None,
           seed_best={str(i): list(v) for i, v in R.cfg_of(below[0]['x']).items()}, seed_best_L_minus_U=below[0]['L'] - U)
with open('attack_threshold.json', 'w') as fh:
    json.dump(out, fh, indent=1)
