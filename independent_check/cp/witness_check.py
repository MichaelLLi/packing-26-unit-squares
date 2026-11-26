"""Numerical (floating point) confirmation of a NOT PROVED witness of cpverify.

Usage: python witness_check.py input.txt log_with_WITNESS_line [radius]

Searches the witness region (angles of the reported t-interval, centres of the board within
`radius` of the reported point, default 0.05) for a pose whose distance to every mark, in the
own norm of the square, exceeds rho.  A grid search is followed by a local random search.  Prints the best pose found.
"""
import sys, math
import numpy as np


def read_input(path):
    tok = open(path).read().split()
    fr = lambda s: (int(s.split('/')[0]) / int(s.split('/')[1])) if '/' in s else float(s)
    L = fr(tok[1]); rho = fr(tok[3]); n = int(tok[5])
    marks = np.array([[fr(tok[6 + 2 * i]), fr(tok[7 + 2 * i])] for i in range(n)])
    return L, rho, marks


def minN(th, cx, cy, marks):
    c, s = np.cos(th), np.sin(th)
    dx = marks[:, 0][None, :] - cx[:, None]; dy = marks[:, 1][None, :] - cy[:, None]
    a = np.abs(c[:, None] * dx + s[:, None] * dy); b = np.abs(-s[:, None] * dx + c[:, None] * dy)
    return np.maximum(a, b).min(axis=1)


if __name__ == '__main__':
    L, rho, marks = read_input(sys.argv[1])
    rad = float(sys.argv[3]) if len(sys.argv) > 3 else 0.05
    w = None
    for ln in open(sys.argv[2]):
        if ln.startswith('WITNESS'):
            w = dict(kv.split('=') for kv in ln.split()[1:])
    if w is None:
        print('no WITNESS line'); sys.exit(1)
    x, y, tlo, thi = float(w['x']), float(w['y']), float(w['theta_lo']), float(w['theta_hi'])
    best = (-1, None)
    g = np.linspace(-rad, rad, 201)
    for th in (tlo, 0.5 * (tlo + thi), thi):
        h = (math.cos(th) + math.sin(th)) / 2
        X, Y = np.meshgrid(x + g, y + g)
        X = X.ravel(); Y = Y.ravel()
        ok = (X >= h) & (X <= L - h) & (Y >= h) & (Y <= L - h)      # centres of squares in the board
        X = X[ok]; Y = Y[ok]
        if len(X) == 0:
            continue
        v = minN(np.full(len(X), th), X, Y, marks)
        i = int(v.argmax())
        if v[i] > best[0]:
            best = (float(v[i]), (th, float(X[i]), float(Y[i])))
    # local random search inside the witness region, started from the best grid pose and from the witness point
    rng = np.random.default_rng(1)
    n = 400
    th = np.concatenate([np.full(n // 2, best[1][0]), rng.uniform(tlo, thi, n - n // 2)])
    cx = np.concatenate([np.full(n // 2, best[1][1]), np.full(n - n // 2, x)])
    cy = np.concatenate([np.full(n // 2, best[1][2]), np.full(n - n // 2, y)])
    def feas(th, cx, cy):
        h = (np.cos(th) + np.sin(th)) / 2
        return np.clip(cx, np.maximum(h, x - rad), np.minimum(L - h, x + rad)), np.clip(cy, np.maximum(h, y - rad), np.minimum(L - h, y + rad))
    cx, cy = feas(th, cx, cy)
    v = minN(th, cx, cy, marks)
    for it in range(4000):
        sc = rad * (0.995 ** it) + 1e-10
        th2 = np.clip(th + rng.normal(0, (thi - tlo) * 0.3, n), tlo, thi)
        cx2, cy2 = feas(th2, cx + rng.normal(0, sc, n), cy + rng.normal(0, sc, n))
        v2 = minN(th2, cx2, cy2, marks)
        b = v2 > v
        v[b] = v2[b]; th[b] = th2[b]; cx[b] = cx2[b]; cy[b] = cy2[b]
    i = int(v.argmax())
    if v[i] > best[0]:
        best = (float(v[i]), (float(th[i]), float(cx[i]), float(cy[i])))
    print('witness point (%.9f, %.9f), theta interval [%.12f, %.12f], search radius %g' % (x, y, tlo, thi, rad))
    print('largest min_m N found in the witness region: %.9f at theta=%.12f c=(%.9f, %.9f); rho = %.9f; exceeds rho: %s (by %.3e)'
          % (best[0], best[1][0], best[1][1], best[1][2], rho, best[0] > rho, best[0] - rho))
