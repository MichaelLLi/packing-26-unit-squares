"""test_leafcheck.py -- control of the rigorous leaf verifier (leafcheck.py) against the engine's evaluation.

Test configurations as in hypmap_test.py (side-U packings of a class and random perturbations of their core squares).
Each tile gets a one-point domain in the bin that contains its angle.  The engine evaluates the hypotheses per corner
(key HYPPOSE: code of the first failing check, 1-3 group 1, 4-6 group 2).  leafcheck.corner_check is run on the same
domains for each corner and group.  Expected: group 1 verified iff the engine code is not 1, 2 or 3; group 2 verified
iff the engine code is -1 (when the engine code is 4, 5 or 6 group 2 must fail; when it is 1-3 group 2 is not compared).
"""
import json
import math
import os
import random
import sys

from flint import arb, fmpq

import f1lib as F
import hypmap_test as HM
import leafcheck as LC


def main():
    random.seed(3)
    for cname in ('7_10_13_17', '12_13_14_15', '5_14_16_17'):
        spec = json.load(open(os.path.join(F.HERE, 'specs', 'c%s_family_ext.json' % cname)))
        tiles = spec['tiles']; K = spec['K']
        tb = [p / q for p, q in spec['grid']]
        thb = [2 * arb(fmpq(p, q)).atan() for p, q in spec['grid']]
        core_tile = {r: tiles.index(spec['role_mark'][str(r)]) for r in F.ROLES}
        tests = []
        for c in spec['controls'][:8]:
            tests.append([list(p) for p in c])
            for rep in range(10):
                amp = random.choice([0.01, 0.03, 0.06, 0.15]); aamp = random.choice([0.01, 0.03, 0.08, 0.2])
                q = [list(p) for p in c]
                for r in F.ROLES:
                    i = core_tile[r]
                    q[i][0] += random.uniform(-amp, amp); q[i][1] += random.uniform(-amp, amp); q[i][2] += random.uniform(-aamp, aamp)
                tests.append(q)
        got = HM.engine_pose(spec, tests)
        agree = dis = skipped = 0; nver = 0
        examples = []
        for q, line in zip(tests, got):
            codes, _ = HM.parse(line)
            doms = {}
            for i, (x, y, th) in enumerate(q):
                thm = math.fmod(th, math.pi / 2)
                if thm < 0:
                    thm += math.pi / 2
                t = math.tan(thm / 2)
                a = next(a for a in range(K) if tb[a] - 1e-15 <= t <= tb[a + 1] + 1e-15)
                X = fmpq(*float(x).as_integer_ratio()); Y = fmpq(*float(y).as_integer_ratio())
                doms[i] = dict(bins=[(a, a)], r=[X, -X, Y, -Y, X + Y, -X - Y, -X + Y, X - Y])
            for k in range(4):
                code, margins = codes[k]
                if code == 7:
                    skipped += 1; continue
                # near-zero margins may legitimately differ between the two evaluations
                if any(abs(m) < 1e-6 for m in margins if m < 8.9):
                    skipped += 1; continue
                for grp in (1, 2):
                    if grp == 2 and code in (1, 2, 3):
                        continue
                    exp = (code not in (1, 2, 3)) if grp == 1 else (code == -1)
                    try:
                        LC.corner_check(doms, spec, k, grp, thb)
                        ver = True
                    except LC.LeafFail as e:
                        ver = False
                    nver += ver
                    if ver == exp:
                        agree += 1
                    else:
                        dis += 1
                        if len(examples) < 4:
                            examples.append((k, grp, code, margins))
        print('class %s h=%s: %d configurations; corner-group comparisons agreeing %d, disagreeing %d, skipped corners %d; verified %d'
              % (cname, spec['h'], len(tests), agree, dis, skipped, nver))
        for e in examples:
            print('   DISAGREE corner %d group %d engine code %d margins %s' % e)


if __name__ == '__main__':
    main()
