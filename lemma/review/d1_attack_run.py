"""d1_attack_run.py -- task C experiments with the local minimiser (d1_attack_lib).

  python d1_attack_run.py inside      : C(i)  many starts inside reference_isotropic and family_isotropic
  python d1_attack_run.py phi         : C(iii) centre square held at a rotation phi0, bound of Theorem 1 checked
  python d1_attack_run.py radius      : C(ii) isotropic tolerance beyond the region, with continuation
  python d1_attack_run.py advance     : C(ii) one arm advanced toward the tip, small tolerance around it
Each experiment writes attack_<name>.json and attack_<name>.txt.
"""
import sys
import json
import math
import time
import numpy as np

import d1_geom as G
import d1_attack_lib as A

U = G.U_FLOAT
FCTX = G.FloatCtx()
TOL_GAP = 1e-9          # a result is accepted as a valid configuration if all violations are below this
T_FAM = dict(A=(0.0, 0.30), C=(0.0, 0.63), T=(0.0, 0.21))


def valid(o):
    return o['min_gap'] > -TOL_GAP and o['low_viol'] < TOL_GAP and o.get('region_viol', 0.0) < TOL_GAP


def cfg_of(x):
    P = x[:3 * A.NSQ].reshape(A.NSQ, 3)
    return {i: (float(P[A.POS[i], 0]), float(P[A.POS[i], 1]), float(P[A.POS[i], 2])) for i in A.CORE}


def theorem1_bound(cfg, Lx, Ly):
    """right-hand side of the first inequality of Theorem 1 without the g terms, for the two
    pairs of opposite corners, from the poses; also the hypothesis margins of (H1).
    The frames use L = (Lx, Ly) only through differences, so any L may be passed."""
    poses = {i: (cfg[i][0], cfg[i][1], cfg[i][2] - G.cat_angle_float(i)) for i in cfg}
    q = {c: G.corner_quantities(FCTX, c, poses, 0.5 * (Lx + Ly), need=('H1',)) for c in G.CORNER_ORDER}
    phi = poses[15][2]
    out = {}
    for pair, sign in ((('SW', 'NE'), 1.0), (('SE', 'NW'), -1.0)):
        k1, k2 = pair
        rhs = 3.5 + (1 / math.cos(phi) + 1 / math.cos(q[k1]['psi']) + 1 / math.cos(q[k2]['psi'])
                     + (q[k1]['a'] + q[k2]['a']) * math.tan(sign * phi)) / G.SQ2
        out[k1 + k2] = rhs
    a_min = min(q['SW']['a'] + q['NE']['a'], q['SE']['a'] + q['NW']['a'])
    weak = U + ((1 / math.cos(phi) - 1) + a_min * abs(math.tan(phi))) / G.SQ2
    h1 = min(min(q[c]['m_H1a_lo'], q[c]['m_H1a_up'], q[c]['m_H1b'], q[c]['m_H1c_lo'], q[c]['m_H1c_ord'])
             for c in G.CORNER_ORDER)
    return dict(phi=phi, rhs_pairs=out, rhs=max(out.values()), weak=weak, a_min=a_min, h1_margin=h1,
                coord=3.5 + abs(math.tan(phi)) / 2 + 3 / (G.SQ2 * math.cos(phi)))


def vertex_start(model, rng):
    """start at a vertex of the tolerance box: every offset and angle at +-tolerance"""
    x = model.start_point(rng)
    for k, i in enumerate(A.CORE):
        reg = model.region[i]
        t = x[A.I_T + A.SPOS[i]] if i in A.SPOS else 0.0
        x[3 * k] = A.C0[k, 0] + t * A.SD[k, 0] + rng.choice([-1, 1]) * reg['rho']
        x[3 * k + 1] = A.C0[k, 1] + t * A.SD[k, 1] + rng.choice([-1, 1]) * reg['rho']
        x[3 * k + 2] = A.TH0[k] + rng.choice([-1, 1]) * reg['delta']
    for idx, val in model.fix.items():
        x[idx] = val
    model.init_sep(x)
    g = model.cons(x)
    x[A.I_ZETA] = min(2.0, max(0.0, -g[:A.NP * 8].min() + 1e-3))
    return x


def batch(model, n, seed, kind='random', lines=None, label=''):
    rng = np.random.default_rng(seed)
    res = []
    for s in range(n):
        x0 = vertex_start(model, rng) if kind == 'vertex' else model.start_point(rng)
        r = model.solve(x0)
        rep = model.report(r.x)
        rep['x'] = r.x
        rep['zeta'] = float(r.x[A.I_ZETA])
        res.append(rep)
    ok = [o for o in res if valid(o)]
    key = (lambda o: 0.5 * (o['Lx'] + o['Ly'])) if model.rect else (lambda o: o['L'])
    summ = dict(label=label, kind=kind, rect=model.rect, n=n, n_valid=len(ok))
    if ok:
        vals = np.array([key(o) for o in ok]) - U
        best = min(ok, key=key)
        summ.update(min=float(vals.min()), median=float(np.median(vals)), max=float(vals.max()),
                    n_below_1e7=int((vals < -1e-7).sum()), n_within_1e8=int((np.abs(vals) < 1e-8).sum()),
                    best_cfg={str(i): list(v) for i, v in cfg_of(best['x']).items()},
                    best_gap=best['min_gap'], best_low=best['low_viol'])
        # Theorem 1 bound on every valid result
        worst = None
        worst_coord = None
        for o in ok:
            b = theorem1_bound(cfg_of(o['x']), o['Lx'], o['Ly'])
            val = key(o)
            d = val - b['rhs']
            if worst is None or d < worst[0]:
                worst = (d, b['phi'], b['h1_margin'])
            dc = val - b['coord']
            if worst_coord is None or dc < worst_coord[0]:
                worst_coord = (dc, b['phi'])
        summ.update(min_side_minus_thm1=worst[0], phi_at_that=worst[1], h1_margin_at_that=worst[2],
                    min_side_minus_coordformula=worst_coord[0], phi_at_coord=worst_coord[1])
    if lines is not None:
        lines.append(json.dumps({k: v for k, v in summ.items() if k != 'best_cfg'}))
        print(lines[-1], flush=True)
    return summ, ok


def exp_inside(nscale=1.0):
    lines = []
    out = []
    specs = [('reference_isotropic', A.make_region(0.036, 0.036)),
             ('family_isotropic', A.make_region(0.035, 0.035, T_FAM)),
             ('wide_isotropic', A.make_region(0.0235, 0.0235, dict(A=(-0.05, 0.5), C=(-0.05, 0.7), T=(-0.05, 0.6))))]
    for name, reg in specs:
        for rect in (False, True):
            m = A.Model(reg, rect=rect)
            n1 = int((1500 if not rect else 500) * nscale)
            s, _ = batch(m, n1, 101 + int(rect), 'random', lines, name)
            out.append(s)
            s, _ = batch(m, int(500 * nscale), 201 + int(rect), 'vertex', lines, name)
            out.append(s)
    with open('attack_inside.json', 'w') as fh:
        json.dump(out, fh, indent=1)
    with open('attack_inside.txt', 'w') as fh:
        fh.write('\n'.join(lines) + '\n')


def exp_phi():
    lines = []
    out = []
    iz = 3 * A.POS[15] + 2
    for name, reg in (('reference_isotropic', A.make_region(0.036, 0.036)),
                      ('family_isotropic', A.make_region(0.035, 0.035, T_FAM)),
                      ('box_0.08', A.make_region(0.08, 0.08))):
        dmax = reg[15]['delta']
        for frac in (-1.0, -0.6, -0.3, -0.1, -0.03, 0.03, 0.1, 0.3, 0.6, 1.0):
            phi0 = frac * dmax
            for rect in (False, True):
                m = A.Model(reg, rect=rect, fix={iz: math.pi / 4 + phi0})
                s, ok = batch(m, 80, 300 + int(1000 * (frac + 1)) + int(rect), 'random', None, name)
                if not ok:
                    continue
                key = (lambda o: 0.5 * (o['Lx'] + o['Ly'])) if rect else (lambda o: o['L'])
                best = min(ok, key=key)
                b = theorem1_bound(cfg_of(best['x']), best['Lx'], best['Ly'])
                row = dict(region=name, rect=rect, phi0=phi0, n_valid=len(ok), min_side_minus_U=key(best) - U,
                           thm1_rhs_minus_U=b['rhs'] - U, weak_bound_minus_U=b['weak'] - U,
                           coord_formula_minus_U=b['coord'] - U, a_min=b['a_min'], h1_margin=b['h1_margin'],
                           worst_side_minus_thm1=s['min_side_minus_thm1'],
                           half_tan=abs(math.tan(phi0)) / 2,
                           cfg={str(i): list(v) for i, v in cfg_of(best['x']).items()})
                out.append(row)
                lines.append(json.dumps({k: v for k, v in row.items() if k != 'cfg'}))
                print(lines[-1], flush=True)
    with open('attack_phi.json', 'w') as fh:
        json.dump(out, fh, indent=1)
    with open('attack_phi.txt', 'w') as fh:
        fh.write('\n'.join(lines) + '\n')


def project(x, model):
    """move a point into the region of the model (clip offsets and angles), keep slides"""
    y = x.copy()
    for k, i in enumerate(A.CORE):
        reg = model.region[i]
        lo, hi = reg['slide']
        t = min(max(y[A.I_T + A.SPOS[i]], lo), hi) if i in A.SPOS else 0.0
        if i in A.SPOS:
            y[A.I_T + A.SPOS[i]] = t
        cx0 = A.C0[k, 0] + t * A.SD[k, 0]
        cy0 = A.C0[k, 1] + t * A.SD[k, 1]
        y[3 * k] = min(max(y[3 * k], cx0 - reg['rho']), cx0 + reg['rho'])
        y[3 * k + 1] = min(max(y[3 * k + 1], cy0 - reg['rho']), cy0 + reg['rho'])
        y[3 * k + 2] = min(max(y[3 * k + 2], A.TH0[k] - reg['delta']), A.TH0[k] + reg['delta'])
    model.init_sep(y)
    g = model.cons(y)
    y[A.I_ZETA] = min(2.0, max(0.0, -g[:A.NP * 8].min() + 1e-3))
    return y


def continuation(make_reg, r_values, seeds_from, lines, label, n_random=0, seed=0):
    """follow configurations with side below U while the tolerance shrinks"""
    pool = list(seeds_from)
    rows = []
    rng = np.random.default_rng(seed)
    for r in r_values:
        m = A.Model(make_reg(r))
        found = []
        for x in pool:
            for rep_ in range(3):
                y = project(x, m)
                if rep_ > 0:      # small random kick
                    y[:3 * A.NSQ] += rng.normal(0, 2e-3, 3 * A.NSQ)
                    y = project(y, m)
                res = m.solve(y)
                rep = m.report(res.x)
                rep['x'] = res.x
                if valid(rep):
                    found.append(rep)
        if n_random:
            _, ok = batch(m, n_random, seed + int(1e6 * r), 'random', None, label)
            found.extend(ok)
        if not found:
            rows.append(dict(label=label, r=r, n_valid=0))
            lines.append(json.dumps(rows[-1]))
            print(lines[-1], flush=True)
            continue
        found.sort(key=lambda o: o['L'])
        best = found[0]
        rows.append(dict(label=label, r=r, n_valid=len(found), min_L_minus_U=best['L'] - U,
                         n_below_1e7=int(sum(o["L"] < U - 1e-7 for o in found)),
                         best_gap=best['min_gap'], best_low=best['low_viol'], best_region=best['region_viol'],
                         best_cfg={str(i): list(v) for i, v in cfg_of(best['x']).items()}))
        lines.append(json.dumps({k: v for k, v in rows[-1].items() if k != 'best_cfg'}))
        print(lines[-1], flush=True)
        below = [o['x'] for o in found if o['L'] < U - 1e-7]
        # keep a diverse handful of the best
        pool = below[:8] if below else pool
    return rows


def exp_radius():
    lines = []
    out = []
    # plain random and vertex starts at several tolerances
    for r in (0.04, 0.05, 0.06, 0.07, 0.08, 0.09, 0.095, 0.10, 0.11, 0.12):
        m = A.Model(A.make_region(r, r))
        s, _ = batch(m, 400, 500 + int(1000 * r), 'random', lines, 'box_%.3f' % r)
        s['r'] = r
        out.append(s)
        s, _ = batch(m, 200, 700 + int(1000 * r), 'vertex', lines, 'box_%.3f' % r)
        s['r'] = r
        out.append(s)
    with open('attack_radius.json', 'w') as fh:
        json.dump(out, fh, indent=1)
    with open('attack_radius.txt', 'w') as fh:
        fh.write(chr(10).join(lines) + chr(10))


def exp_cont():
    """continuation downward in the tolerance from the configurations found at 0.12"""
    lines = []
    out = []
    m = A.Model(A.make_region(0.12, 0.12))
    _, ok = batch(m, 400, 4242, 'random', None, 'seed')
    below = sorted([o for o in ok if o['L'] < U - 1e-7], key=lambda o: o['L'])
    seeds = [o['x'] for o in below[:12]]
    rvals = [0.12 - 0.002 * k for k in range(0, 9)] + [0.104 - 0.0005 * k for k in range(1, 30)]
    rows = continuation(lambda r: A.make_region(r, r), rvals, seeds, lines, 'continuation_isotropic', n_random=0, seed=9)
    out.extend(rows)
    # tolerance on centres only (angles held within 0.036) and on angles only
    rows = continuation(lambda r: A.make_region(r, 0.036), [0.16 - 0.002 * k for k in range(0, 40)], seeds, lines,
                        'continuation_rho_with_delta_0.036', seed=10)
    out.extend(rows)
    with open('attack_cont.json', 'w') as fh:
        json.dump(out, fh, indent=1)
    with open('attack_cont.txt', 'w') as fh:
        fh.write(chr(10).join(lines) + chr(10))


def exp_advance():
    lines = []
    out = []
    crit = (2 - G.SQ2) / 4
    for arm in (12, 16, 14, 18):
        for tau in (0.10, 0.14, 0.145, 0.1464, 0.147, 0.15, 0.16):
            for r in (0.0005, 0.001, 0.002, 0.005, 0.01, 0.02, 0.03, 0.036):
                reg = A.make_region(r, r, overrides={arm: dict(slide=(-tau, -tau))})
                m = A.Model(reg)
                s, ok = batch(m, 40, 900 + arm + int(1e4 * tau) + int(1e5 * r), 'random', None, '')
                s2, ok2 = batch(m, 20, 901 + arm + int(1e4 * tau) + int(1e5 * r), 'vertex', None, '')
                allok = ok + ok2
                if not allok:
                    continue
                best = min(allok, key=lambda o: o['L'])
                row = dict(arm=arm, advance=tau, advance_minus_crit=tau - crit, r=r, n_valid=int(len(allok)),
                           min_L_minus_U=best['L'] - U, n_below_1e7=int(sum(o["L"] < U - 1e-7 for o in allok)),
                           lemma_first_order=2 * G.SQ2 * r + (1 / G.SQ2 + 0.5) * r - (crit - tau),
                           best_cfg={str(i): list(v) for i, v in cfg_of(best['x']).items()})
                out.append(row)
                lines.append(json.dumps({k: v for k, v in row.items() if k != 'best_cfg'}))
                print(lines[-1], flush=True)
    with open('attack_advance.json', 'w') as fh:
        json.dump(out, fh, indent=1)
    with open('attack_advance.txt', 'w') as fh:
        fh.write('\n'.join(lines) + '\n')


if __name__ == '__main__':
    what = sys.argv[1]
    t0 = time.time()
    if what == 'inside':
        exp_inside(float(sys.argv[2]) if len(sys.argv) > 2 else 1.0)
    elif what == 'phi':
        exp_phi()
    elif what == 'radius':
        exp_radius()
    elif what == 'advance':
        exp_advance()
    elif what == 'cont':
        exp_cont()
    print('done %s in %.0f s' % (what, time.time() - t0))
