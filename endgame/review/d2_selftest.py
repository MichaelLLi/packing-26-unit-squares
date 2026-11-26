"""d2_selftest.py -- do the affine forms of d2_leaf represent the same functions as a direct
evaluation?  For leaves of f1's files, at random points (one vertex of each octagon, one end
point of a bin run for each angle, random s and s'), the value of every form, computed as
constant + sum of coefficient * (vertex - centroid) from the affine arithmetic on a degenerate
angle box, is compared with a direct arb evaluation of d1_geom.corner_quantities at the
catalogue pose h(pose) (plain arb numbers, the path of my first review)."""
import os, glob, json, random
from fractions import Fraction as Fr
from flint import arb
import d1_geom as G
import d2_leaf as V
import d2_chk as C

rng = random.Random(5)
actx = G.ArbCtx(128)
files = [f for f in sorted(glob.glob(os.path.join(C.F1, 'chk', '*.chk'))) if C.parse_chk(f)[0]]
maxdiff = 0.0
n = 0
nforms = 0
for f in files:
    problem, k, g, piece = C.parse_name(f)
    spec = C.load_spec(problem)
    corner = C.CORNER_BY_INDEX[k]
    h = spec['h']
    pat = V.Pattern(h[0], h[1], h[2], spec['L0'])
    leaves, final = C.parse_chk(f)
    for nleaf, leaf in rng.sample(leaves, min(len(leaves), 25)):
        doms, err = C.leaf_domains(spec, leaf, corner, g)
        roles = list(doms.keys())
        for trial in range(4):
            # a degenerate angle box and one vertex per tile
            box = {}
            vsel = {}
            for r in roles:
                lo, hi = rng.choice(doms[r].devs)
                e = rng.choice([lo, hi])
                box[r] = (e, e)
                vsel[r] = rng.randrange(len(doms[r].verts))
            s = Fr(rng.randrange(1, 1000), 1000)
            sp = Fr(rng.randrange(1, 1000), 1000)
            poses, L0 = V.poses_for(pat, doms, box, roles)
            sv = V.Aff(arb(0), {'s': arb(1)})
            spv = V.Aff(arb(0), {'sp': arb(1)})
            if g == 1:
                q = G.corner_quantities(V.ACTX, corner, poses, L0, need=('H1',))
                forms = V.flatten([('H1a_lo', q['m_H1a_lo']), ('H1a_up', q['m_H1a_up']), ('H1b', q['m_H1b']),
                                   ('H1c_lo', q['m_H1c_lo']), ('H1c_ord', q['m_H1c_ord'])])
            else:
                q = G.corner_quantities(V.ACTX, corner, poses, L0, s=sv, sp=spv, need=('H2', 'H3'))
                forms = [('H2a', q['m_H2a']), ('H2b', q['m_H2b'])]
                if 'm_H3a' in q:
                    forms += [('H3a', q['m_H3a']), ('H3b', q['m_H3b'])]
                forms = V.flatten(forms)
            vals = {}
            for name, F in forms:
                v = F.k
                for var, a in F.c.items():
                    if var == 's':
                        v = v + a * V.q2arb(s)
                    elif var == 'sp':
                        v = v + a * V.q2arb(sp)
                    else:
                        r, ax = var
                        v = v + a * doms[r].dv[vsel[r]][ax]
                vals[name] = v
            # direct evaluation in the catalogue frame
            dposes = {}
            L0a = V.q2arb(spec['L0'])
            for i in G.CORE:           # unused roles: catalogue pose
                (ax_, bx_), (ay_, by_) = G.CAT_EXACT[i]
                dposes[i] = (actx.const(ax_) + actx.const(bx_) * actx.sqrt2, actx.const(ay_) + actx.const(by_) * actx.sqrt2, arb(0))
            for r in roles:
                x, y = doms[r].verts[vsel[r]]
                x, y = V.q2arb(x), V.q2arb(y)
                dev = box[r][0].arb()
                if h[0]:
                    x, y, dev = y, x, -dev
                if h[1]:
                    x, dev = L0a - x, -dev
                if h[2]:
                    y, dev = L0a - y, -dev
                dposes[r] = (x, y, dev)
            dq = G.corner_quantities(actx, corner, dposes, L0a, s=V.q2arb(s), sp=V.q2arb(sp),
                                     need=('H1',) if g == 1 else ('H2', 'H3'))
            direct = {}
            if g == 1:
                direct = {'H1a_lo': dq['m_H1a_lo'], 'H1a_up': dq['m_H1a_up'], 'H1c_lo': dq['m_H1c_lo'], 'H1c_ord': dq['m_H1c_ord']}
                mb = min(float(vals['H1b(w-x)'].mid()), float(vals['H1b(w+x)'].mid()))
                dd = abs(mb - float(dq['m_H1b'].mid()))
                maxdiff = max(maxdiff, dd); nforms += 1
            else:
                direct = {'H2b': dq['m_H2b']}
                if 'm_H3b' in dq:
                    direct['H3b'] = dq['m_H3b']
                for nm in ('H2a', 'H3a'):
                    if 'm_' + nm in dq:
                        mb = min(float(vals[nm + '(w-x)'].mid()), float(vals[nm + '(w+x)'].mid()))
                        dd = abs(mb - float(dq['m_' + nm].mid()))
                        maxdiff = max(maxdiff, dd); nforms += 1
            for nm, dv in direct.items():
                dd = abs(float((vals[nm] - dv).mid()))
                maxdiff = max(maxdiff, dd); nforms += 1
            n += 1
res = dict(files=len(files), points=n, forms_compared=nforms, largest_difference=maxdiff)
print(json.dumps(res))
json.dump(res, open('selftest.json', 'w'), indent=1)
