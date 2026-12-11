"""mk_spec_refined.py -- problem file of class (10,12,13,19) with a refined angle grid (agent h1).

The grid of the problem file specs/c10_12_13_19_family_ext_n6.json of agent f1 (K = 270, breakpoints
t_j = p_j / 2^20 of t = tan(theta/2)) is kept, and each of the bins LO..HI is cut into M sub-bins of equal width
in t.  The new breakpoints between t_a and t_(a+1) are (p_a (M - j) + p_(a+1) j) / (M 2^20), j = 1..M-1, so the
sub-bins of an old bin cover it exactly.  Old bin a in LO..HI becomes the new bins LO + (a - LO) M + j; an old
bin a > HI becomes a + (HI - LO + 1)(M - 1).
Usage: python mk_spec_refined.py M [LO HI]   -> specs/c10_12_13_19_r<M>.json
"""
import json
import math
import sys

M = int(sys.argv[1])
LO = int(sys.argv[2]) if len(sys.argv) > 2 else 92
HI = int(sys.argv[3]) if len(sys.argv) > 3 else 107
s = json.load(open('specs/c10_12_13_19_family_ext_n6.json'))
g = s['grid']
K = s['K']
new = []
for a in range(K):
    p, q = g[a]
    p2, q2 = g[a + 1]
    assert q == q2 == 1048576
    if LO <= a <= HI:
        for j in range(M):
            new.append([p * (M - j) + p2 * j, q * M])
    else:
        new.append([p, q])
new.append(g[K])
s2 = dict(s)
s2['grid'] = new
s2['K'] = len(new) - 1
s2['grid_theta'] = [round(2 * math.atan(p / q), 9) for p, q in new]
s2['constraints'] = []
s2['controls'] = []
s2['control_names'] = []
s2['control_violates'] = []
s2['refined'] = dict(base='c10_12_13_19_family_ext_n6.json', M=M, lo=LO, hi=HI)
json.dump(s2, open('specs/c10_12_13_19_r%d.json' % M, 'w'))
print('K', s2['K'], 'first refined bins', s2['grid_theta'][LO:LO + M + 1])
