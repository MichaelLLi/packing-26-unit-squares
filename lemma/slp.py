"""Sequential linear programming for the core: minimise the side L (or another linear objective)
over core configurations inside a box, subject to the 14 pair conditions and the wall conditions.

Floating point; used for the numerical sanity checks and for the local-search part of the stress
test.  Nothing here is part of the proof.
"""
import numpy as np
import gurobipy as gp
from gurobipy import GRB

from core_geom import CORE, PAIRS, WALLS, e_, f_, vertices, separation, U

IDX = {i: k for k, i in enumerate(CORE)}
AB = ((1, 1), (-1, 1), (-1, -1), (1, -1))
ALLW = [(i, w) for i in CORE for w in ('x0', 'y0', 'xL', 'yL')]
_env = None


def env():
    global _env
    if _env is None:
        _env = gp.Env(empty=True)
        _env.setParam('OutputFlag', 0)
        _env.setParam('Threads', 2)
        _env.setParam('FeasibilityTol', 1e-9)
        _env.setParam('OptimalityTol', 1e-9)
        _env.start()
    return _env


def best_edge(P, Q):
    """Edge line (gap, owner, k) with the largest gap; owner 0 = P's edge, 1 = Q's edge."""
    best = (-np.inf, 0, 0)
    for own, (S, T) in enumerate(((P, Q), (Q, P))):
        c = np.array(S[:2])
        V = vertices(T[:2], T[2])
        for k, n in enumerate((e_(S[2]), f_(S[2]), -e_(S[2]), -f_(S[2]))):
            g = np.min((V - c) @ n) - 0.5
            if g > best[0]:
                best = (g, own, k)
    return best


def true_side(x, walls):
    X = x.reshape(-1, 3)
    Lt = 0.0
    for i, w in walls:
        if w in ('xL', 'yL'):
            V = vertices(X[IDX[i], :2], X[IDX[i], 2])
            Lt = max(Lt, V[:, 0].max() if w == 'xL' else V[:, 1].max())
    return Lt


def violation(x, L, walls=WALLS):
    X = x.reshape(-1, 3)
    m = 0.0
    for i, j in PAIRS:
        m = max(m, -separation(X[IDX[i]], X[IDX[j]]))
    for i, w in walls:
        V = vertices(X[IDX[i], :2], X[IDX[i], 2])
        if w == 'x0':
            m = max(m, -V[:, 0].min())
        elif w == 'y0':
            m = max(m, -V[:, 1].min())
        elif w == 'xL':
            m = max(m, V[:, 0].max() - L)
        else:
            m = max(m, V[:, 1].max() - L)
    return m


def linearise(x, walls):
    """Rows  a.d + cL*L + e >= b  of the linearised pair and wall conditions at x."""
    X = x.reshape(-1, 3)
    n = x.size
    A, cL, b = [], [], []
    for i, j in PAIRS:
        P, Q = X[IDX[i]], X[IDX[j]]
        g, own, k = best_edge(P, Q)
        S, T, si, ti = (P, Q, IDX[i], IDX[j]) if own == 0 else (Q, P, IDX[j], IDX[i])
        cS = S[:2]
        nrm = (e_(S[2]), f_(S[2]), -e_(S[2]), -f_(S[2]))[k]
        dn = np.array([-nrm[1], nrm[0]])
        eT, fT = e_(T[2]), f_(T[2])
        for a_, b_ in AB:
            V = T[:2] + 0.5 * (a_ * eT + b_ * fT)
            val = (V - cS) @ nrm - 0.5
            row = np.zeros(n)
            row[3 * si:3 * si + 3] = (-nrm[0], -nrm[1], (V - cS) @ dn)
            row[3 * ti:3 * ti + 3] = (nrm[0], nrm[1], 0.5 * (a_ * fT - b_ * eT) @ nrm)
            A.append(row)
            cL.append(0.0)
            b.append(-val)
    for i, w in walls:
        k = IDX[i]
        c = X[k, :2]
        eT, fT = e_(X[k, 2]), f_(X[k, 2])
        ax = 0 if w in ('x0', 'xL') else 1
        for a_, b_ in AB:
            off = 0.5 * (a_ * eT + b_ * fT)
            doff = 0.5 * (a_ * fT - b_ * eT)
            row = np.zeros(n)
            if w in ('x0', 'y0'):
                row[3 * k + ax] = 1.0
                row[3 * k + 2] = doff[ax]
                A.append(row)
                cL.append(0.0)
                b.append(-(c[ax] + off[ax]))
            else:
                row[3 * k + ax] = -1.0
                row[3 * k + 2] = -doff[ax]
                A.append(row)
                cL.append(1.0)
                b.append(c[ax] + off[ax])
    return np.array(A), np.array(cL), np.array(b)


def slp_min(x0, lo, hi, all_walls=False, iters=60, trust=0.02, obj=None, Lmax=None, tol=1e-12, W=100.0):
    """Minimise L (or obj @ x subject to L <= Lmax) over lo <= x <= hi.

    Returns x, L (smallest side for the final poses), largest violation, iterations."""
    walls = ALLW if all_walls else WALLS
    x = np.clip(np.array(x0, float), lo, hi)
    n = x.size

    def merit(y):
        Lt = true_side(y, walls)
        v = violation(y, Lt, walls)
        if obj is None:
            return Lt + W * v, Lt, v
        return obj @ y + W * (v + max(0.0, Lt - Lmax)), Lt, v
    cur, L, viol = merit(x)
    it = 0
    for it in range(1, iters + 1):
        A, cL, b = linearise(x, walls)
        m = gp.Model(env=env())
        z = m.addMVar(n + 2, lb=np.concatenate([np.maximum(lo - x, -trust), [0.0, 0.0]]),
                      ub=np.concatenate([np.minimum(hi - x, trust), [Lmax if Lmax is not None else 50.0, 10.0]]))
        full = np.hstack([A, cL[:, None], np.ones((A.shape[0], 1))])
        m.addMConstr(full, z, '>', b)
        c = np.zeros(n + 2)
        if obj is None:
            c[n] = 1.0
        else:
            c[:n] = obj
        c[n + 1] = W
        m.setObjective(c @ z, GRB.MINIMIZE)
        m.optimize()
        if m.Status != GRB.OPTIMAL:
            trust *= 0.5
            if trust < 1e-13:
                break
            continue
        step = z.X[:n]
        y = x + step
        new, Ln, vn = merit(y)
        if new <= cur + 1e-15 or trust < 1e-9:
            x, cur, L, viol = y, new, Ln, vn
            if np.max(np.abs(step)) < tol:
                break
            if np.max(np.abs(step)) < 0.3 * trust:
                pass
            else:
                trust = min(trust * 1.5, 0.05)
        else:
            trust *= 0.4
            if trust < 1e-13:
                break
    return x, L, viol, it
