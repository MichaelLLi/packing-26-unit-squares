"""d1_attack_lib.py -- reviewer's local minimiser of the side for the 15 core squares.

minimise L  subject to  the 8 wall conditions (W), the 14 disjointness conditions (D),
                        and membership of a neighbourhood N(T, rho, delta).

Disjointness of two convex sets is written with a free separating line per pair
(angle alpha_k and offset d_k): the four vertices of the first square lie on one side,
the four vertices of the second on the other.  This is exact (separating hyperplane
theorem) and smooth.  The solver is scipy SLSQP with analytic Jacobians and one elastic
variable zeta that keeps the subproblems feasible.  Every result is judged afterwards by
the separating-axis value computed from the poses alone (d1_geom.sat_gap, and a
high-precision copy in mp_check)."""
import math
import numpy as np
from scipy.optimize import minimize

import d1_geom as G

CORE = G.CORE
NSQ = len(CORE)
POS = {i: k for k, i in enumerate(CORE)}
PAIRS = G.PAIRS
NP = len(PAIRS)
SLIDERS = G.SLIDERS
SPOS = {i: k for k, i in enumerate(SLIDERS)}
SIG = np.array([[1, 1], [-1, 1], [-1, -1], [1, -1]], dtype=float)   # (sigma1, sigma2)

I_LX = 3 * NSQ
I_LY = 3 * NSQ + 1
I_SEP = 3 * NSQ + 2
I_T = I_SEP + 2 * NP
I_ZETA = I_T + len(SLIDERS)
NVAR = I_ZETA + 1

C0 = np.array([G.cat_float(i) for i in CORE])
TH0 = np.array([G.cat_angle_float(i) for i in CORE])
SD = np.array([G.slide_dir_float(i) for i in CORE])
WALL_LIST = G.WALLS


def make_region(rho, delta, slides=None, overrides=None):
    """rho, delta: float or dict by role.  slides: dict role -> (lo, hi) (default all 0).
    overrides: dict index -> dict(slide=(lo,hi), rho=.., delta=..) for single squares."""
    reg = {}
    for i in CORE:
        role = G.ROLE[i]
        r = rho[role] if isinstance(rho, dict) else rho
        d = delta[role] if isinstance(delta, dict) else delta
        sl = (0.0, 0.0)
        if slides is not None and role in slides and i in SPOS:
            sl = tuple(float(v) for v in slides[role])
        reg[i] = dict(rho=float(r), delta=float(d), slide=sl)
    if overrides:
        for i, o in overrides.items():
            reg[i].update(o)
    return reg


def vertices(P):
    """P: (n,3) -> (n,4,2) vertices and the derivative of each vertex w.r.t. theta"""
    c, s = np.cos(P[:, 2]), np.sin(P[:, 2])
    e = np.stack([c, s], axis=1)
    f = np.stack([-s, c], axis=1)
    V = P[:, None, :2] + 0.5 * (SIG[None, :, 0:1] * e[:, None, :] + SIG[None, :, 1:2] * f[:, None, :])
    dV = 0.5 * (SIG[None, :, 0:1] * f[:, None, :] - SIG[None, :, 1:2] * e[:, None, :])
    return V, dV


class Model:
    def __init__(self, region, rect=False, fix=None, weight_zeta=50.0, free_walls=False):
        """fix: dict var index -> value (equality by bounds)."""
        self.region = region
        self.rect = rect
        self.fix = fix or {}
        self.wz = weight_zeta
        self.rho = np.array([region[i]['rho'] for i in CORE])
        self.delta = np.array([region[i]['delta'] for i in CORE])
        self.ncons = NP * 8 + len(WALL_LIST) * 4 + NSQ * 4
        self.bounds = self._bounds()

    def _bounds(self):
        b = [(None, None)] * NVAR
        for k, i in enumerate(CORE):
            b[3 * k + 2] = (TH0[k] - self.delta[k], TH0[k] + self.delta[k])
        b[I_LX] = (3.0, 9.0)
        b[I_LY] = (3.0, 9.0)
        for k, i in enumerate(SLIDERS):
            b[I_T + k] = self.region[i]['slide']
        b[I_ZETA] = (0.0, 2.0)
        for idx, val in self.fix.items():
            b[idx] = (val, val)
        return b

    def objective(self, x):
        if self.rect:
            return 0.5 * (x[I_LX] + x[I_LY]) + self.wz * x[I_ZETA]
        return x[I_LX] + self.wz * x[I_ZETA]

    def grad(self, x):
        g = np.zeros(NVAR)
        if self.rect:
            g[I_LX] = 0.5
            g[I_LY] = 0.5
        else:
            g[I_LX] = 1.0
        g[I_ZETA] = self.wz
        return g

    def cons(self, x, want_jac=False):
        P = x[:3 * NSQ].reshape(NSQ, 3)
        V, dV = vertices(P)
        Lx = x[I_LX]
        Ly = x[I_LY] if self.rect else x[I_LX]
        iLy = I_LY if self.rect else I_LX
        zeta = x[I_ZETA]
        g = np.empty(self.ncons)
        J = np.zeros((self.ncons, NVAR)) if want_jac else None
        r = 0
        for k, (i, j) in enumerate(PAIRS):
            a = x[I_SEP + 2 * k]
            d = x[I_SEP + 2 * k + 1]
            n = np.array([math.cos(a), math.sin(a)])
            nperp = np.array([-n[1], n[0]])
            ki, kj = POS[i], POS[j]
            # first square on the side n.v <= d
            g[r:r + 4] = d - V[ki] @ n + zeta
            g[r + 4:r + 8] = V[kj] @ n - d + zeta
            if want_jac:
                J[r:r + 4, 3 * ki] = -n[0]
                J[r:r + 4, 3 * ki + 1] = -n[1]
                J[r:r + 4, 3 * ki + 2] = -(dV[ki] @ n)
                J[r:r + 4, I_SEP + 2 * k] = -(V[ki] @ nperp)
                J[r:r + 4, I_SEP + 2 * k + 1] = 1.0
                J[r + 4:r + 8, 3 * kj] = n[0]
                J[r + 4:r + 8, 3 * kj + 1] = n[1]
                J[r + 4:r + 8, 3 * kj + 2] = dV[kj] @ n
                J[r + 4:r + 8, I_SEP + 2 * k] = V[kj] @ nperp
                J[r + 4:r + 8, I_SEP + 2 * k + 1] = -1.0
                J[r:r + 8, I_ZETA] = 1.0
            r += 8
        for (i, w) in WALL_LIST:
            ki = POS[i]
            if w == 'x>=0':
                g[r:r + 4] = V[ki, :, 0]
                if want_jac:
                    J[r:r + 4, 3 * ki] = 1.0
                    J[r:r + 4, 3 * ki + 2] = dV[ki, :, 0]
            elif w == 'y>=0':
                g[r:r + 4] = V[ki, :, 1]
                if want_jac:
                    J[r:r + 4, 3 * ki + 1] = 1.0
                    J[r:r + 4, 3 * ki + 2] = dV[ki, :, 1]
            elif w == 'x<=L':
                g[r:r + 4] = Lx - V[ki, :, 0]
                if want_jac:
                    J[r:r + 4, 3 * ki] = -1.0
                    J[r:r + 4, 3 * ki + 2] = -dV[ki, :, 0]
                    J[r:r + 4, I_LX] = 1.0
            elif w == 'y<=L':
                g[r:r + 4] = Ly - V[ki, :, 1]
                if want_jac:
                    J[r:r + 4, 3 * ki + 1] = -1.0
                    J[r:r + 4, 3 * ki + 2] = -dV[ki, :, 1]
                    J[r:r + 4, iLy] = 1.0
            r += 4
        # region: | c - c0 - t d | <= rho, coordinate-wise
        for k, i in enumerate(CORE):
            t = x[I_T + SPOS[i]] if i in SPOS else 0.0
            dx = P[k, 0] - C0[k, 0] - t * SD[k, 0]
            dy = P[k, 1] - C0[k, 1] - t * SD[k, 1]
            g[r] = self.rho[k] - dx
            g[r + 1] = self.rho[k] + dx
            g[r + 2] = self.rho[k] - dy
            g[r + 3] = self.rho[k] + dy
            if want_jac:
                J[r, 3 * k] = -1.0
                J[r + 1, 3 * k] = 1.0
                J[r + 2, 3 * k + 1] = -1.0
                J[r + 3, 3 * k + 1] = 1.0
                if i in SPOS:
                    it = I_T + SPOS[i]
                    J[r, it] = SD[k, 0]
                    J[r + 1, it] = -SD[k, 0]
                    J[r + 2, it] = SD[k, 1]
                    J[r + 3, it] = -SD[k, 1]
            r += 4
        if want_jac:
            return g, J
        return g

    # ------------------------------------------------------------------
    def start_point(self, rng, spread=1.0, base=None):
        """random point of the region (spread scales the offsets), separating lines from
        the best separating axis of each pair at that point"""
        x = np.zeros(NVAR)
        for k, i in enumerate(CORE):
            reg = self.region[i]
            t = rng.uniform(*reg['slide']) if i in SPOS else 0.0
            if i in SPOS:
                x[I_T + SPOS[i]] = t
            x[3 * k] = C0[k, 0] + t * SD[k, 0] + spread * rng.uniform(-reg['rho'], reg['rho'])
            x[3 * k + 1] = C0[k, 1] + t * SD[k, 1] + spread * rng.uniform(-reg['rho'], reg['rho'])
            x[3 * k + 2] = TH0[k] + spread * rng.uniform(-reg['delta'], reg['delta'])
        if base is not None:
            x[:3 * NSQ] = base[:3 * NSQ]
            x[I_T:I_T + len(SLIDERS)] = base[I_T:I_T + len(SLIDERS)]
        for idx, val in self.fix.items():
            x[idx] = val
        self.init_sep(x)
        P = x[:3 * NSQ].reshape(NSQ, 3)
        V, _ = vertices(P)
        x[I_LX] = max(V[POS[22], :, 0].max(), V[POS[24], :, 0].max()) + 0.05
        x[I_LY] = max(V[POS[6], :, 1].max(), V[POS[9], :, 1].max()) + 0.05
        if not self.rect:
            x[I_LX] = max(x[I_LX], x[I_LY])
        g = self.cons(x)
        x[I_ZETA] = min(2.0, max(0.0, -g[:NP * 8].min() + 1e-3))
        return x

    def init_sep(self, x):
        P = x[:3 * NSQ].reshape(NSQ, 3)
        V, _ = vertices(P)
        for k, (i, j) in enumerate(PAIRS):
            ki, kj = POS[i], POS[j]
            best = None
            for th in (P[ki, 2], P[ki, 2] + math.pi / 2, P[kj, 2], P[kj, 2] + math.pi / 2):
                for sgn in (0.0, math.pi):
                    a = th + sgn
                    n = np.array([math.cos(a), math.sin(a)])
                    hi_i = (V[ki] @ n).max()
                    lo_j = (V[kj] @ n).min()
                    gap = lo_j - hi_i
                    if best is None or gap > best[0]:
                        best = (gap, a, 0.5 * (hi_i + lo_j))
            x[I_SEP + 2 * k] = best[1]
            x[I_SEP + 2 * k + 1] = best[2]

    def solve(self, x0, maxiter=400, ftol=1e-13):
        cons = [dict(type='ineq', fun=lambda x: self.cons(x), jac=lambda x: self.cons(x, True)[1])]
        res = minimize(self.objective, x0, jac=self.grad, bounds=self.bounds, constraints=cons,
                       method='SLSQP', options=dict(maxiter=maxiter, ftol=ftol, disp=False))
        return res

    # ------------------------------------------------------------------
    def report(self, x):
        """honest evaluation from the poses alone"""
        P = x[:3 * NSQ].reshape(NSQ, 3)
        cfg = {i: tuple(P[POS[i]]) for i in CORE}
        return evaluate_config(cfg, self.region)


def evaluate_config(cfg, region=None):
    """cfg: index -> (cx, cy, theta) absolute.  Returns dict with
       Lx, Ly: the smallest sides allowed by (W) for this configuration as it stands
               (walls x=0 and y=0 fixed: Lx = max x of 22, 24; Ly = max y of 6, 9),
       low_viol: the largest violation of the four lower wall conditions,
       min_gap: the smallest separating-axis value over the 14 pairs,
       region_viol: the largest violation of the region (if region given)."""
    def ext(i):
        vs = G.square_vertices(*cfg[i])
        xs = [v[0] for v in vs]
        ys = [v[1] for v in vs]
        return min(xs), max(xs), min(ys), max(ys)
    Lx = max(ext(22)[1], ext(24)[1])
    Ly = max(ext(6)[3], ext(9)[3])
    low = max(-ext(1)[0], -ext(7)[0], -ext(0)[2], -ext(3)[2])
    gaps = {pr: G.sat_gap(cfg[pr[0]], cfg[pr[1]]) for pr in PAIRS}
    out = dict(Lx=Lx, Ly=Ly, L=max(Lx, Ly), low_viol=max(low, 0.0), min_gap=min(gaps.values()),
               worst_pair=min(gaps, key=gaps.get))
    if region is not None:
        out['region_viol'] = region_violation(cfg, region)[0]
    return out


def region_violation(cfg, region):
    """largest violation of N(T, rho, delta), minimised over the slides (exact for the
    coordinate-wise definition), and the slides that attain it"""
    worst = 0.0
    slides = {}
    for i in CORE:
        reg = region[i]
        k = POS[i]
        dx = cfg[i][0] - C0[k, 0]
        dy = cfg[i][1] - C0[k, 1]
        da = abs(cfg[i][2] - TH0[k]) - reg['delta']
        lo, hi = reg['slide']
        sx, sy = SD[k]
        if i not in SPOS:
            v = max(abs(dx), abs(dy)) - reg['rho']
            t = 0.0
        else:
            # minimise over t in [lo,hi] the max of |dx - t sx|, |dy - t sy|: convex in t
            cands = [lo, hi]
            if sx != 0:
                cands.append(dx / sx)
            if sy != 0:
                cands.append(dy / sy)
            if sx != 0 and sy != 0:
                # crossing points of the two absolute values
                for sg in (1.0, -1.0):
                    den = sx - sg * sy
                    if abs(den) > 1e-12:
                        cands.append((dx - sg * dy) / den)
            best = None
            for t in cands:
                t = min(max(t, lo), hi)
                val = max(abs(dx - t * sx), abs(dy - t * sy))
                if best is None or val < best[0]:
                    best = (val, t)
            v = best[0] - reg['rho']
            t = best[1]
        slides[i] = t
        worst = max(worst, v, da)
    return worst, slides


def mp_check(cfg, dps=50):
    """high-precision copy of evaluate_config: the poses are taken as the exact binary
    numbers stored in the floats; returns (L, low_viol, min_gap) as mpmath numbers"""
    import mpmath as mp
    mp.mp.dps = dps

    def verts(c):
        cx, cy, th = mp.mpf(c[0]), mp.mpf(c[1]), mp.mpf(c[2])
        co, si = mp.cos(th), mp.sin(th)
        out = []
        for s1, s2 in ((1, 1), (-1, 1), (-1, -1), (1, -1)):
            out.append((cx + (s1 * co - s2 * si) / 2, cy + (s1 * si + s2 * co) / 2))
        return out

    V = {i: verts(cfg[i]) for i in cfg}

    def gap(i, j):
        best = None
        for k in (i, j):
            th = mp.mpf(cfg[k][2])
            for q in range(2):
                a = th + q * mp.pi / 2
                n = (mp.cos(a), mp.sin(a))
                pi_ = [n[0] * v[0] + n[1] * v[1] for v in V[i]]
                pj_ = [n[0] * v[0] + n[1] * v[1] for v in V[j]]
                g = max(min(pj_) - max(pi_), min(pi_) - max(pj_))
                if best is None or g > best:
                    best = g
        return best

    gaps = [gap(i, j) for (i, j) in PAIRS]
    Lx = max(max(v[0] for v in V[22]), max(v[0] for v in V[24]))
    Ly = max(max(v[1] for v in V[6]), max(v[1] for v in V[9]))
    low = max(-min(v[0] for v in V[1]), -min(v[0] for v in V[7]),
              -min(v[1] for v in V[0]), -min(v[1] for v in V[3]))
    return max(Lx, Ly), Lx, Ly, low, min(gaps)


def run_starts(model, n_starts, seed, spread=1.0, maxiter=400, verbose=False, bases=None):
    rng = np.random.default_rng(seed)
    out = []
    for s in range(n_starts):
        base = None
        if bases is not None:
            base = bases[s % len(bases)]
        x0 = model.start_point(rng, spread=spread, base=base)
        res = model.solve(x0, maxiter=maxiter)
        rep = model.report(res.x)
        rep.update(obj=float(res.fun), zeta=float(res.x[I_ZETA]), status=int(res.status), nit=int(res.nit),
                   x=res.x.copy())
        out.append(rep)
        if verbose:
            print('start %3d status %d nit %3d L-U=%+.3e (Lx-U=%+.3e Ly-U=%+.3e) gap=%+.2e low=%.1e reg=%.1e zeta=%.1e' % (
                s, res.status, res.nit, rep['L'] - G.U_FLOAT, rep['Lx'] - G.U_FLOAT, rep['Ly'] - G.U_FLOAT,
                rep['min_gap'], rep['low_viol'], rep.get('region_viol', 0.0), rep['zeta']), flush=True)
    return out
