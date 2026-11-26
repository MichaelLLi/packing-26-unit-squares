"""slp_polish.py -- second, independent local optimiser: sequential linear programming on the side S.

For a configuration (x_i, y_i, theta_i, S) all pair constraints are written, for the edge normal with the
largest separating-axis gap, as four smooth corner constraints; walls as 16 corner constraints per square.
Each iteration solves the LP   min dS  s.t.  g_k + grad g_k . d >= 0 (all k with g_k < 0.5),  |d|_inf <= delta
with scipy's HiGHS and accepts the step when the true merit  S + 10*max_violation  decreases.
It reports (i) the first-order decrease of the side predicted by the LP at the input point for a small
trust region (a first-order stationarity test) and (ii) the side after the SLP iterations.

usage: python slp_polish.py <cfg file> [block] [n]
"""
import sys, math
import numpy as np
from scipy.optimize import linprog

AL = np.array([1, 1, -1, -1.0]); BE = np.array([1, -1, 1, -1.0])


def load(path, block, n):
    L = [l.split() for l in open(path) if l.strip()]
    i = 0; b = 0
    while True:
        head = L[i]
        S = float(head[1]) if len(head) >= 2 else float(head[0])
        sq = np.array([[float(z) for z in L[i + 1 + k]] for k in range(n)])
        if b == block:
            return S, sq
        b += 1; i += n + 1


def constraints(v, n, near=0.5):
    """returns g (m,), J (m, 3n+1) for the near constraints, and the true max violation (closed-form SAT)"""
    x = v[0:3 * n:3]; y = v[1:3 * n:3]; t = v[2:3 * n:3]; S = v[3 * n]
    c = np.cos(t); s = np.sin(t)
    ox = 0.5 * (AL[None, :] * c[:, None] - BE[None, :] * s[:, None])
    oy = 0.5 * (AL[None, :] * s[:, None] + BE[None, :] * c[:, None])
    G = []; rows = []
    viol = 0.0
    for i in range(n):
        for j in range(i + 1, n):
            dx = x[j] - x[i]; dy = y[j] - y[i]
            if dx * dx + dy * dy > (math.sqrt(2) + near) ** 2:
                continue
            cd = c[i] * c[j] + s[i] * s[j]; sd = s[j] * c[i] - c[j] * s[i]
            h = 0.5 * (abs(cd) + abs(sd))
            a = [dx * c[i] + dy * s[i], -dx * s[i] + dy * c[i], dx * c[j] + dy * s[j], -dx * s[j] + dy * c[j]]
            ax = int(np.argmax(np.abs(a)))
            gap = abs(a[ax]) - 0.5 - h
            viol = max(viol, -gap)
            if gap > near:
                continue
            A, B = (i, j) if ax < 2 else (j, i)
            if ax % 2 == 0:
                wx, wy, wpx, wpy = c[A], s[A], -s[A], c[A]
            else:
                wx, wy, wpx, wpy = -s[A], c[A], -c[A], -s[A]
            ddx = x[B] - x[A]; ddy = y[B] - y[A]
            sg = 1.0 if (ddx * wx + ddy * wy) >= 0 else -1.0
            for k in range(4):
                g = sg * ((ddx + ox[B, k]) * wx + (ddy + oy[B, k]) * wy) - 0.5
                r = np.zeros(3 * n + 1)
                r[3 * B] = sg * wx; r[3 * B + 1] = sg * wy
                r[3 * A] = -sg * wx; r[3 * A + 1] = -sg * wy
                r[3 * B + 2] = sg * (-oy[B, k] * wx + ox[B, k] * wy)
                r[3 * A + 2] = sg * ((ddx + ox[B, k]) * wpx + (ddy + oy[B, k]) * wpy)
                G.append(g); rows.append(r)
    for i in range(n):
        hw = 0.5 * (abs(c[i]) + abs(s[i]))
        viol = max(viol, -(x[i] - hw), -(S - x[i] - hw), -(y[i] - hw), -(S - y[i] - hw))
        for k in range(4):
            X = x[i] + ox[i, k]; Y = y[i] + oy[i, k]
            for q, g in enumerate((X, S - X, Y, S - Y)):
                if g > near:
                    continue
                r = np.zeros(3 * n + 1)
                if q == 0: r[3 * i] = 1; r[3 * i + 2] = -oy[i, k]
                elif q == 1: r[3 * i] = -1; r[3 * i + 2] = oy[i, k]; r[3 * n] = 1
                elif q == 2: r[3 * i + 1] = 1; r[3 * i + 2] = ox[i, k]
                else: r[3 * i + 1] = -1; r[3 * i + 2] = -ox[i, k]; r[3 * n] = 1
                G.append(g); rows.append(r)
    return np.array(G), np.array(rows), viol


def lp_step(v, n, delta):
    g, J, viol = constraints(v, n)
    N = 3 * n + 1
    cost = np.zeros(N); cost[-1] = 1.0
    # g + J d >= 0  ->  -J d <= g.  Negative g (a residual overlap) is kept, so that the step also restores
    # feasibility; only if that LP is infeasible within the trust region are the negative values clipped.
    res = linprog(cost, A_ub=-J, b_ub=g, bounds=[(-delta, delta)] * N, method='highs')
    if res.status != 0:
        res = linprog(cost, A_ub=-J, b_ub=np.maximum(g, 0.0), bounds=[(-delta, delta)] * N, method='highs')
    if res.status != 0:
        return None, 0.0, viol
    return res.x, res.fun, viol


def main():
    path = sys.argv[1]
    block = int(sys.argv[2]) if len(sys.argv) > 2 else 0
    n = int(sys.argv[3]) if len(sys.argv) > 3 else 26
    S, sq = load(path, block, n)
    v = np.concatenate([sq.reshape(-1), [S]])
    U = (7 + 3 * math.sqrt(2)) / 2
    _, _, viol0 = constraints(v, n)
    print('input: S = %.12f (S-U = %+.3e), max violation = %.3e' % (S, S - U, viol0))
    for delta in (1e-3, 1e-5):
        d, dS, _ = lp_step(v, n, delta)
        print('first-order LP at input: trust region %.0e -> predicted change of side %+.3e  (ratio dS/delta = %+.3e)'
              % (delta, dS, dS / delta))
    delta = 0.02
    merit = lambda w: w[-1] + 10 * constraints(w, n)[2]
    m0 = merit(v)
    for it in range(400):
        d, dS, viol = lp_step(v, n, delta)
        if d is None:
            delta *= 0.5; continue
        w = v + d
        m1 = merit(w)
        if m1 < m0 - 1e-15:
            v, m0 = w, m1
            delta = min(delta * 1.5, 0.05)
        else:
            delta *= 0.4
        if delta < 1e-12:
            break
    _, _, viol = constraints(v, n)
    print('after SLP (%d iterations): S = %.12f (S-U = %+.3e), max violation = %.3e, feasible side estimate S+6*viol = %.12f'
          % (it + 1, v[-1], v[-1] - U, viol, v[-1] + 6 * viol))


if __name__ == '__main__':
    main()
