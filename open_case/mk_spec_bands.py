"""mk_spec_bands.py -- problem file of class (10,12,13,19) with an angle grid refined on several bands (agent h1).

The K = 270 grid of specs/c10_12_13_19_family_ext_n6.json is kept and every bin of a band lo-hi is cut into f
sub-bins of equal width in t = tan(theta/2) (exact fractions, denominator f 2^20), so that the sub-bins of an old
bin cover it exactly.  The problem file records, for every old bin, its first and last new bin ("old2new").
Usage: python mk_spec_bands.py NAME "lo-hi:f,lo-hi:f,..."   -> specs/c10_12_13_19_<NAME>.json
"""
import json
import math
import sys

name = sys.argv[1]
fac = {}
for part in sys.argv[2].split(','):
    rng, f = part.split(':')
    lo, hi = [int(x) for x in rng.split('-')]
    for a in range(lo, hi + 1):
        fac[a] = max(fac.get(a, 1), int(f))
s = json.load(open('specs/c10_12_13_19_family_ext_n6.json'))
g = s['grid']
K = s['K']
new = []
old2new = []
for a in range(K):
    p, q = g[a]
    p2, q2 = g[a + 1]
    assert q == q2 == 1048576
    f = fac.get(a, 1)
    first = len(new)
    for j in range(f):
        new.append([p * (f - j) + p2 * j, q * f] if f > 1 else [p, q])
    old2new.append([first, len(new) - 1])
new.append(g[K])
s2 = dict(s)
s2['grid'] = new
s2['K'] = len(new) - 1
s2['grid_theta'] = [round(2 * math.atan(p / q), 9) for p, q in new]
s2['constraints'] = []
s2['controls'] = []
s2['control_names'] = []
s2['control_violates'] = []
s2['old2new'] = old2new
s2['refined'] = dict(base='c10_12_13_19_family_ext_n6.json', bands=sys.argv[2])
json.dump(s2, open('specs/c10_12_13_19_%s.json' % name, 'w'))
print(name, 'K', s2['K'])
