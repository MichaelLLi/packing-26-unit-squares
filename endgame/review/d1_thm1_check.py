"""d1_thm1_check.py -- pointwise check of the hypotheses and of every displayed inequality
of the proof of Theorem 1 (LEMMA.md Sections 3 and 4) at a given configuration.

full_check(cfg, Lx, Ly) returns
  hyp_ok       : (H1), (H2), (H3) hold and (G) is satisfiable with admissible s, s'
  margins      : the smallest margin of each class
  per corner   : a, phi_kappa, psi, beta, the admissible intervals of s and s', the largest
                 slack g of (G), and the residuals of the displayed inequalities
                    res1 = (z-p).w0 - [sec psi + sec(phi)/2 + a tan(phi_kappa)]          (1)
                    res2 = Y(p) - [s sin(beta) + (1 + sec gamma) cos(beta)]              (2)
                    res3 = X(p) - [m cos(beta) - s' sin(beta)]  (west)                   (3)
                           X(p) - [(1 + sec gamma') cos(beta) - s' sin(beta)]  (east)
                    res5 = z.w0 - [sec psi + sec(phi)/2 + a tan(phi_kappa) + (m+2+g)/sqrt2]  (5)
  pair         : for {SW,NE} and {SE,NW}: (Lx+Ly)/2 minus the right-hand side of the first
                 inequality of Theorem 1 (with the g terms)
All residuals must be >= 0 (up to rounding) whenever hyp_ok holds and the configuration
satisfies (W) and (D).  Run as a script it performs the adversarial step tests
(minimise each residual subject to (W), (D) and the hypotheses)."""
import sys
import json
import math
import numpy as np

import d1_geom as G

FCTX = G.FloatCtx()
SQ2 = G.SQ2
U = G.U_FLOAT


def frame_xy(corner, pt, Lx, Ly):
    c = G.CORNERS[corner]
    return (pt[0] if c['sx'] > 0 else Lx - pt[0], pt[1] if c['sy'] > 0 else Ly - pt[1])


def corner_check(corner, cfg, Lx, Ly):
    c = G.CORNERS[corner]
    sg = 1.0 if c['sx'] * c['sy'] > 0 else -1.0
    m = c['m']

    def pose(i):
        x, y = frame_xy(corner, cfg[i][:2], Lx, Ly)
        dev = sg * (cfg[i][2] - G.cat_angle_float(i))
        # representative in (-pi/4, pi/4]
        dev = (dev + math.pi / 4) % (math.pi / 2) - math.pi / 4
        return x, y, dev

    def e(t):
        return (math.cos(t), math.sin(t))

    def f(t):
        return (-math.sin(t), math.cos(t))

    def dot(u, v):
        return u[0] * v[0] + u[1] * v[1]

    w0 = (1 / SQ2, 1 / SQ2)
    w0p = (-1 / SQ2, 1 / SQ2)
    bx, by, beta = pose(c['B'])
    eb, fb = e(beta), f(beta)
    p = (bx + 0.5 * (eb[0] + fb[0]), by + 0.5 * (eb[1] + fb[1]))
    zx, zy, phi = pose(15)
    tx, ty, psi = pose(c['T'])
    ax, ay, betaA = pose(c['A'])
    out = dict(beta=beta, phi=phi, psi=psi, m=m)
    # (H1)
    a = dot((p[0] - zx, p[1] - zy), w0p)
    hT = dot((p[0] - tx, p[1] - ty), w0p)
    rT = dot((tx - p[0], ty - p[1]), e(math.pi / 4 + psi)) / math.cos(psi)
    rZ = dot((zx - p[0], zy - p[1]), e(math.pi / 4 + phi)) / math.cos(phi)
    mar = dict(H1a_lo=a, H1a_up=(math.cos(phi) - abs(math.sin(phi))) / 2 - a,
               H1b=(math.cos(psi) - abs(math.sin(psi))) / 2 - abs(hT), H1c_lo=rT, H1c_ord=rZ - rT)
    out['a'] = a
    # (H2): admissible s
    gam = beta - betaA
    cap = (math.cos(gam) - abs(math.sin(gam))) / 2
    K = dot((bx - ax, by - ay), eb) + 0.5
    M0 = dot((bx - ax, by - ay), f(betaA))
    s_lo, s_hi = max(0.0, K - cap), min(1.0, K + cap)
    sn = math.sin(gam)
    # M0 + (1/2 - s) sin(gam) > 0
    if sn > 1e-300:
        s_hi = min(s_hi, 0.5 + M0 / sn)
    elif sn < -1e-300:
        s_lo = max(s_lo, 0.5 + M0 / sn)
    elif M0 <= 0:
        s_lo, s_hi = 1.0, 0.0
    mar['H2_width'] = s_hi - s_lo if abs(gam) < math.pi / 4 else -1.0
    out['s_range'] = (s_lo, s_hi)
    east = c['C'] is not None
    if east:
        cx, cy, betaC = pose(c['C'])
        gamp = beta - betaC
        capp = (math.cos(gamp) - abs(math.sin(gamp))) / 2
        Kp = dot((bx - cx, by - cy), fb) + 0.5
        M0p = dot((bx - cx, by - cy), e(betaC))
        sp_lo, sp_hi = max(0.0, Kp - capp), min(1.0, Kp + capp)
        snp = math.sin(gamp)
        # M0p - (1/2 - s') sin(gam') > 0
        if snp > 1e-300:
            sp_lo = max(sp_lo, 0.5 - M0p / snp)
        elif snp < -1e-300:
            sp_hi = min(sp_hi, 0.5 - M0p / snp)
        elif M0p <= 0:
            sp_lo, sp_hi = 1.0, 0.0
        mar['H3_width'] = sp_hi - sp_lo if abs(gamp) < math.pi / 4 else -1.0
    else:
        sp_lo, sp_hi = 0.0, 1.0
        gamp = 0.0
    out['sp_range'] = (sp_lo, sp_hi)
    # (G): the best admissible pair (limits of the open intervals)
    if beta > 0:
        s, sp = s_hi, sp_lo
    elif beta < 0:
        s, sp = s_lo, sp_hi
    else:
        s, sp = 0.5 * (s_lo + s_hi), 0.5 * (sp_lo + sp_hi)
    g = math.sin(beta) * (s - sp) - (m + 2) * (1 - math.cos(beta))
    # strictness: with open intervals (G) is satisfiable iff g > 0 when beta != 0
    mar['G'] = g if beta != 0 else 1.0
    out['g'] = g
    out['s'] = s
    out['sp'] = sp
    out['margins'] = mar
    out['hyp_ok'] = all(v > 0 for k, v in mar.items())
    # residuals
    sec = lambda t: 1 / math.cos(t)
    res1 = dot((zx - p[0], zy - p[1]), w0) - (sec(psi) + sec(phi) / 2 + a * math.tan(phi))
    res2 = p[1] - (s * math.sin(beta) + (1 + sec(gam)) * math.cos(beta))
    if east:
        res3 = p[0] - ((1 + sec(gamp)) * math.cos(beta) - sp * math.sin(beta))
    else:
        res3 = p[0] - (m * math.cos(beta) - sp * math.sin(beta))
    res5 = dot((zx, zy), w0) - (sec(psi) + sec(phi) / 2 + a * math.tan(phi) + (m + 2 + g) / SQ2)
    out.update(res1=res1, res2=res2, res3=res3, res5=res5)
    return out


def full_check(cfg, Lx, Ly):
    q = {k: corner_check(k, cfg, Lx, Ly) for k in G.CORNER_ORDER}
    phi = (cfg[15][2] - math.pi / 4 + math.pi / 4) % (math.pi / 2) - math.pi / 4
    pair = {}
    for (k1, k2), sign in ((('SW', 'NE'), 1.0), (('SE', 'NW'), -1.0)):
        rhs = 3.5 + (1 / math.cos(phi) + 1 / math.cos(q[k1]['psi']) + 1 / math.cos(q[k2]['psi'])
                     + (q[k1]['a'] + q[k2]['a']) * math.tan(sign * phi)) / SQ2 + (q[k1]['g'] + q[k2]['g']) / 2
        pair[k1 + k2] = 0.5 * (Lx + Ly) - rhs
    margins = {}
    for k in q:
        for name, v in q[k]['margins'].items():
            margins[name] = min(margins.get(name, 1e9), v)
    a_min = min(q['SW']['a'] + q['NE']['a'], q['SE']['a'] + q['NW']['a'])
    weak = U + ((1 / math.cos(phi) - 1) + a_min * abs(math.tan(phi))) / SQ2
    return dict(hyp_ok=all(q[k]['hyp_ok'] for k in q), margins=margins, corners=q, pair=pair, phi=phi,
                min_res=min(min(q[k]['res1'], q[k]['res2'], q[k]['res3'], q[k]['res5']) for k in q),
                min_pair=min(pair.values()), weak_minus=0.5 * (Lx + Ly) - weak, a_min=a_min)


# ---------------------------------------------------------------------------
# adversarial step tests
# ---------------------------------------------------------------------------
def step_tests(n_starts=12, box=0.2, seed=5, eps=1e-4):
    import d1_attack_lib as A
    from scipy.optimize import minimize
    rng = np.random.default_rng(seed)
    wide = dict(A=(-0.3, 0.6), C=(-0.3, 0.7), T=(-0.12, 0.6))
    reg = A.make_region(box, box, wide)
    lines = []
    results = []

    def cfg_from(x):
        P = x[:3 * A.NSQ].reshape(A.NSQ, 3)
        return {i: (float(P[A.POS[i], 0]), float(P[A.POS[i], 1]), float(P[A.POS[i], 2])) for i in A.CORE}

    for corner in G.CORNER_ORDER:
        for key in ('res1', 'res2', 'res3', 'res5'):
            model = A.Model(reg, rect=True, weight_zeta=50.0)

            def obj(x, corner=corner, key=key):
                cc = corner_check(corner, cfg_from(x), x[A.I_LX], x[A.I_LY])
                return cc[key] + 50.0 * x[A.I_ZETA]

            def hyp_cons(x, corner=corner):
                cc = corner_check(corner, cfg_from(x), x[A.I_LX], x[A.I_LY])
                mm = cc['margins']
                return np.array([mm[k] - eps for k in sorted(mm)])

            def num_grad(fun, x, h=1e-7):
                f0 = np.atleast_1d(fun(x))
                J = np.zeros((f0.size, x.size))
                for k in range(x.size):
                    xp = x.copy()
                    xp[k] += h
                    xm = x.copy()
                    xm[k] -= h
                    J[:, k] = (np.atleast_1d(fun(xp)) - np.atleast_1d(fun(xm))) / (2 * h)
                return J

            best = None
            nvalid = 0
            for st in range(n_starts):
                x0 = model.start_point(rng, spread=rng.uniform(0.05, 0.6))
                x0[A.I_LX] += 0.3
                x0[A.I_LY] += 0.3
                cons = [dict(type='ineq', fun=lambda x: model.cons(x), jac=lambda x: model.cons(x, True)[1]),
                        dict(type='ineq', fun=hyp_cons, jac=lambda x: num_grad(hyp_cons, x))]
                res = minimize(obj, x0, jac=lambda x: num_grad(obj, x)[0], bounds=model.bounds, constraints=cons,
                               method='SLSQP', options=dict(maxiter=300, ftol=1e-13))
                x = res.x
                rep = model.report(x)
                cfg = cfg_from(x)
                # honest container for this configuration: walls from the poses
                Lx, Ly = rep['Lx'], rep['Ly']
                if rep['min_gap'] < -1e-9 or rep['low_viol'] > 1e-9:
                    continue
                cc = corner_check(corner, cfg, Lx, Ly)
                if not cc['hyp_ok']:
                    continue
                nvalid += 1
                if best is None or cc[key] < best[0]:
                    best = (cc[key], cc, rep, cfg)
            row = dict(corner=corner, residual=key, n_starts=n_starts, n_valid_with_hypotheses=nvalid)
            if best is not None:
                row.update(min_residual=best[0], min_gap=best[2]['min_gap'],
                           margins={k: round(v, 6) for k, v in best[1]['margins'].items()},
                           beta=best[1]['beta'], phi=best[1]['phi'], psi=best[1]['psi'])
            results.append(row)
            lines.append(json.dumps(row))
            print(lines[-1], flush=True)
    with open('audit_step_tests.json', 'w') as fh:
        json.dump(results, fh, indent=1)
    return results


if __name__ == '__main__':
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 12
    step_tests(n_starts=n)
