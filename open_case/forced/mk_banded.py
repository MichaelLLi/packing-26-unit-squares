"""mk_banded.py -- banded-grid version of a forced-class problem file (agent h1).
Every bin of the K = 270 grid in the bands is cut into f equal parts in t (exact fractions); the other bins are kept.
Default bands: 0-8, 120-149, 261-269 cut in three (bins of 1/9 degree near 0, 45 and 90 degrees), 366 bins; this is a
refinement of the K = 270 grid in the spirit of c5's grid b3.
Usage: python mk_banded.py specs/c<class>_h1A_n6.json [name] ["lo-hi:f,..."]  -> specs/c<class>_h1A_<name>.json"""
import json, math, sys
src = sys.argv[1]
name = sys.argv[2] if len(sys.argv) > 2 else 'b3n'
bands = sys.argv[3] if len(sys.argv) > 3 else '0-8:3,120-149:3,261-269:3'
fac = {}
for part in bands.split(','):
    rng, f = part.split(':'); lo, hi = [int(x) for x in rng.split('-')]
    for a in range(lo, hi + 1): fac[a] = max(fac.get(a, 1), int(f))
s = json.load(open(src)); g = s['grid']; K = s['K']; assert K == 270
new = []; o2n = []
for a in range(K):
    p, q = g[a]; p2, q2 = g[a + 1]; f = fac.get(a, 1); first = len(new)
    for j in range(f): new.append([p * (f - j) + p2 * j, q * f] if f > 1 else [p, q])
    o2n.append([first, len(new) - 1])
new.append(g[K])
s2 = dict(s, grid=new, K=len(new) - 1, grid_theta=[round(2 * math.atan(p / q), 9) for p, q in new], old2new=o2n, refined=dict(base=src, bands=bands))
out = src.replace('_n6.json', '_%s.json' % name)
json.dump(s2, open(out, 'w')); print(out, 'K', s2['K'])
