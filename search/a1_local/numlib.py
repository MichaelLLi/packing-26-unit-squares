"""Floating-point geometry and a sequential-LP local minimiser of the container side.

Configuration: c (n,2) centres, th (n,) angles, S side.  Written from scratch.
"""
import numpy as np
from scipy.optimize import linprog
from scipy.sparse import coo_matrix

SQ2 = np.sqrt(2.0)
U_F = (7 + 3 * SQ2) / 2


def verts(c, th):
    cs, sn = np.cos(th), np.sin(th)
    h1 = 0.5 * np.stack([cs, sn], 1)
    h2 = 0.5 * np.stack([-sn, cs], 1)
    V = np.stack([c - h1 - h2, c + h1 - h2, c + h1 + h2, c - h1 + h2], 1)   # (n,4,2)
    Nr = np.stack([np.stack([sn, -cs], 1), np.stack([cs, sn], 1),
                   np.stack([-sn, cs], 1), np.stack([-cs, -sn], 1)], 1)     # (n,4,2)
    return V, Nr


def axis_table(V, Nr, P, Q):
    """g[p,k,j] = Nr[P,k] . (V[Q,j] - V[P,k])"""
    d = V[Q][:, None, :, :] - V[P][:, :, None, :]
    return (d * Nr[P][:, :, None, :]).sum(-1)


def all_pairs(n):
    I, J = np.triu_indices(n, 1)
    return I, J


def pair_seps(c, th, I=None, J=None):
    n = len(th)
    if I is None:
        I, J = all_pairs(n)
    V, Nr = verts(c, th)
    gA = axis_table(V, Nr, I, J).min(2)   # (np,4)
    gB = axis_table(V, Nr, J, I).min(2)
    return np.maximum(gA.max(1), gB.max(1))


def violation(c, th, S):
    """Largest constraint violation (overlap depth or wall excess); 0 if feasible."""
    V, Nr = verts(c, th)
    w = max(0.0, -V.min(), (V.max() - S))
    sep = pair_seps(c, th)
    return max(w, -sep.min(), 0.0)


def min_side(c, th):
    """Smallest S for which the wall conditions hold after the best translation."""
    V, _ = verts(c, th)
    return max(V[:, :, 0].max() - V[:, :, 0].min(), V[:, :, 1].max() - V[:, :, 1].min())


def one_vs_rest(c, th, i, S, tol=1e-13):
    """Is square i inside [0,S]^2 and interior-disjoint from all others?"""
    V, Nr = verts(c, th)
    if V[i].min() < -tol or V[i].max() > S + tol:
        return False
    d = c - c[i]
    near = np.where((np.abs(d).max(1) < 1.5) & (np.arange(len(th)) != i))[0]
    if len(near) == 0:
        return True
    P = np.full(len(near), i)
    gA = axis_table(V, Nr, P, near).min(2).max(1)
    gB = axis_table(V, Nr, near, P).min(2).max(1)
    return bool(np.maximum(gA, gB).min() >= -tol)


def _perp(a):
    return np.array([-a[1], a[0]])


def grad_row(V, Nr, c, P, k, Q, j, nvar_per=3):
    """Gradient of g = Nr[P,k].(V[Q,j]-V[P,k]) as list of (var, coef)."""
    n = Nr[P, k]
    w = V[Q, j]
    out = [(3 * P, -n[0]), (3 * P + 1, -n[1]), (3 * P + 2, -(n @ _perp(w - c[P]))),
           (3 * Q, n[0]), (3 * Q + 1, n[1]), (3 * Q + 2, n @ _perp(w - c[Q]))]
    return out


def build_rows(c, th, S, reach, rng=None, flush_tol=1e-7, relax_corners=False, labels=None, corner_out=None):
    """Linearised constraints  g0 + grad . d >= 0  for all pairs and walls within `reach`.

    Returns (rows, g0) with rows a list of lists of (var, coef); var 3n is the side.
    Flush contacts (antiparallel edges on one line) give rows at the two inner points of
    the four collinear edge ends, which is the exact first-order condition.  For other
    pairs the least-penetration edge line is used with every vertex of the other square.
    """
    n = len(th)
    V, Nr = verts(c, th)
    rows, g0 = [], []
    # walls
    for i in range(n):
        for j in range(4):
            x, y = V[i, j]
            rx, ry = x - c[i, 0], y - c[i, 1]
            if x < reach:
                rows.append([(3 * i, 1.0), (3 * i + 2, -ry)]); g0.append(x)
                if labels is not None: labels.append(("wall", i, "x0"))
            if y < reach:
                rows.append([(3 * i + 1, 1.0), (3 * i + 2, rx)]); g0.append(y)
                if labels is not None: labels.append(("wall", i, "y0"))
            if S - x < reach:
                rows.append([(3 * n, 1.0), (3 * i, -1.0), (3 * i + 2, ry)]); g0.append(S - x)
                if labels is not None: labels.append(("wall", i, "xS"))
            if S - y < reach:
                rows.append([(3 * n, 1.0), (3 * i + 1, -1.0), (3 * i + 2, -rx)]); g0.append(S - y)
                if labels is not None: labels.append(("wall", i, "yS"))
    I, J = all_pairs(n)
    dc = c[I] - c[J]
    m = (dc ** 2).sum(1) < (SQ2 + reach + 0.05) ** 2
    I, J = I[m], J[m]
    TA = axis_table(V, Nr, I, J)   # (np,4,4)
    TB = axis_table(V, Nr, J, I)
    fA = TA.min(2)
    fB = TB.min(2)
    for p in range(len(I)):
        i, j = I[p], J[p]
        nrows_before = len(rows)
        if labels is not None and len(labels) < nrows_before:
            labels.extend([lastlab] * (nrows_before - len(labels)))
        lastlab = ("pair", int(i), int(j))
        kA = int(fA[p].argmax())
        kB = int(fB[p].argmax())
        sA, sB = fA[p, kA], fB[p, kB]
        sep = max(sA, sB)
        if sep > reach:
            continue
        nA, nB = Nr[i, kA], Nr[j, kB]
        if abs(sA - sB) < flush_tol and (nA @ nB) < -1 + 1e-9:
            # flush or parallel-edge contact: inner two of the four edge ends
            t = _perp(nA)
            pts = [(t @ V[i, kA], 0, kA), (t @ V[i, (kA + 1) % 4], 0, (kA + 1) % 4),
                   (t @ V[j, kB], 1, kB), (t @ V[j, (kB + 1) % 4], 1, (kB + 1) % 4)]
            ia = sorted(pts[:2])
            ib = sorted(pts[2:])
            lo, hi = max(ia[0][0], ib[0][0]), min(ia[1][0], ib[1][0])
            if hi - lo > 1e-7:
                pts.sort()
                for (_, owner, vidx) in pts[1:3]:
                    if owner == 1:   # vertex of j against edge line kA of i
                        rows.append(grad_row(V, Nr, c, i, kA, j, vidx)); g0.append(TA[p, kA, vidx])
                    else:            # vertex of i against edge line kB of j
                        rows.append(grad_row(V, Nr, c, j, kB, i, vidx)); g0.append(TB[p, kB, vidx])
                continue
            # collinear edges meeting end to end: fall through to the corner treatment
        # candidate axes within flush_tol of the best
        cands = [(0, k) for k in range(4) if fA[p, k] > sep - flush_tol] + \
                [(1, k) for k in range(4) if fB[p, k] > sep - flush_tol]
        # distinct directions?
        dirs = []
        for (o, k) in cands:
            nn = Nr[i, k] if o == 0 else -Nr[j, k]
            if not any(nn @ d > 1 - 1e-9 for d in dirs):
                dirs.append(nn)
        if len(dirs) > 1:
            if corner_out is not None:
                # hand back every candidate axis as an alternative (a disjunction)
                opts = []
                for (o, k) in cands:
                    orow, og = [], []
                    for jj in range(4):
                        if o == 0 and TA[p, k, jj] < sep + reach + 0.3:
                            orow.append(grad_row(V, Nr, c, i, k, j, jj)); og.append(TA[p, k, jj])
                        if o == 1 and TB[p, k, jj] < sep + reach + 0.3:
                            orow.append(grad_row(V, Nr, c, j, k, i, jj)); og.append(TB[p, k, jj])
                    opts.append((orow, og))
                corner_out.append(dict(i=int(i), j=int(j), options=opts))
                continue
            if relax_corners:
                continue
            o, k = cands[rng.integers(len(cands))] if rng is not None else cands[0]
        else:
            o, k = cands[0]
        if o == 0:
            for jj in range(4):
                if TA[p, k, jj] < sep + reach + 0.3:
                    rows.append(grad_row(V, Nr, c, i, k, j, jj)); g0.append(TA[p, k, jj])
        else:
            for jj in range(4):
                if TB[p, k, jj] < sep + reach + 0.3:
                    rows.append(grad_row(V, Nr, c, j, k, i, jj)); g0.append(TB[p, k, jj])
    if labels is not None and len(labels) < len(rows):
        labels.extend([lastlab] * (len(rows) - len(labels)))
    return rows, np.array(g0)


def rows_to_sparse(rows, nvar):
    r, cidx, v = [], [], []
    for ri, row in enumerate(rows):
        for (k, coef) in row:
            r.append(ri); cidx.append(k); v.append(coef)
    return coo_matrix((v, (r, cidx)), shape=(len(rows), nvar)).tocsr()


def first_order_lp(c, th, S, tol=1e-9, relax_corners=True, rng=None):
    """min sigma over the first-order cone at a configuration that is feasible up to tol.
    Constraints with gap below tol are treated as active (g0 = 0); others are ignored.
    Returns (min sigma, number of active rows)."""
    n = len(th)
    rows, g0 = build_rows(c, th, S, reach=tol, rng=rng, relax_corners=relax_corners)
    act = [r for r, g in zip(rows, g0) if g < tol]
    nvar = 3 * n + 1
    A = rows_to_sparse(act, nvar)
    cost = np.zeros(nvar)
    cost[-1] = 1
    res = linprog(cost, A_ub=-A, b_ub=np.zeros(len(act)), bounds=[(-1, 1)] * nvar, method="highs")
    return res.fun, len(act)


def slp_minimise(c, th, S, delta0=0.02, delta_min=1e-11, max_iter=600, rho=1000.0, reg=1e-6, delta_max=0.05,
                 rng=None, verbose=False):
    """Sequential linear programming: minimise S + rho * (largest violation).

    Each step solves an LP in (d, sigma, t, u): linearised constraints + t >= 0, |d| <= delta,
    u >= |d| with a small weight reg (keeps unconstrained squares still).
    Returns dict(c, th, S, viol, iters).
    """
    n = len(th)
    c = c.copy(); th = th.copy()
    nd = 3 * n
    delta = delta0
    it = 0
    hist = []
    while it < max_iter and delta > delta_min:
        it += 1
        viol = violation(c, th, S)
        rows, g0 = build_rows(c, th, S, reach=4 * delta + 1e-9, rng=rng)
        m = len(rows)
        # variables: d (nd), sigma, t, u (nd)
        nvar = nd + 2 + nd
        A = rows_to_sparse(rows, nd + 1)
        from scipy.sparse import hstack, vstack, identity, csr_matrix
        tcol = csr_matrix(np.ones((m, 1)))
        A1 = hstack([A, tcol, csr_matrix((m, nd))])              # g0 + A d + t >= 0
        Id = identity(nd, format="csr")
        Z1 = csr_matrix((nd, 2))
        A2 = hstack([-Id, Z1, Id])                                # u - d >= 0
        A3 = hstack([Id, Z1, Id])                                 # u + d >= 0
        Aub = -vstack([A1, A2, A3]).tocsr()
        # scaled unknowns (d, sigma, t, u) / delta so that solver tolerances are relative
        bub = np.concatenate([g0 / delta, np.zeros(2 * nd)])
        cost = np.concatenate([np.zeros(nd), [1.0, rho], np.full(nd, reg)])
        bounds = [(-1, 1)] * nd + [(-1, 4), (0, None)] + [(0, 1)] * nd
        res = linprog(cost, A_ub=Aub, b_ub=bub, bounds=bounds, method="highs")
        if res.status != 0:
            delta *= 0.5
            continue
        d = res.x[:nd] * delta
        sig = res.x[nd] * delta
        tt = res.x[nd + 1] * delta
        c2 = c + d.reshape(n, 3)[:, :2]
        th2 = th + d.reshape(n, 3)[:, 2]
        S2 = S + sig
        viol2 = violation(c2, th2, S2)
        merit_old = S + rho * viol
        merit_new = S2 + rho * viol2
        pred = merit_old - (S + sig + rho * tt)
        if verbose:
            print("it %3d delta %.2e S %.12f sig %+.3e viol %.2e -> %.2e pred %.2e act %.2e"
                  % (it, delta, S, sig, viol, viol2, pred, merit_old - merit_new))
        if pred < 1e-13 * max(1.0, rho * delta):
            # nothing to gain at this radius: keep the point, shrink
            delta *= 0.25
            continue
        ratio = (merit_old - merit_new) / pred
        if ratio > 1e-4:
            c, th, S = c2, th2, S2
            if ratio > 0.7:
                delta = min(delta * 1.5, delta_max)
            elif ratio < 0.25:
                delta *= 0.5
        else:
            delta *= 0.5
    return dict(c=c, th=th, S=S, viol=violation(c, th, S), iters=it)


def polish(c, th, S, rng=None):
    """Final clean-up at tiny trust regions so that the reported side is feasible to 1e-13."""
    r = slp_minimise(c, th, S, delta0=1e-6, delta_min=1e-13, max_iter=120, rng=rng)
    return r


def load_exact(name):
    """Float arrays (c, th, tags) from a coords_<name>.json file written by 01_build_verify."""
    import json
    with open("coords_%s.json" % name) as f:
        doc = json.load(f)
    c = np.array([[float(r["cx"]), float(r["cy"])] for r in doc["squares"]])
    th = np.array([np.pi / 4 if r["angle_deg"] == 45 else 0.0 for r in doc["squares"]])
    tags = [r["tag"] for r in doc["squares"]]
    return c, th, tags
