"""Numerical sampling control for the core property (floating point; this is not a proof).

Usage: python sample.py input.txt [N_uniform] [seed]

g(theta, c) = min over the marks of N_theta(m - c).  CP(L, M, rho) says g <= rho on every pose
(theta in [0, pi/2], c in [h(theta), L - h(theta)]^2).  The script evaluates g on
  (1) N_uniform poses drawn uniformly (default 10^7),
  (2) poses with theta within 2e-3 of 0, pi/4, pi/2 (10^6 each, a tenth of them exactly at the angle),
  (3) poses with one or both coordinates of the centre on a wall bound or within 1e-3 of it (3*10^6),
  (4) a local random search started from the 400 best poses found.
It reports the largest g of each group and rho minus the overall largest g.
"""
import sys, math, time
import numpy as np


def read_input(path):
    tok = open(path).read().split()
    fr = lambda s: (int(s.split('/')[0]) / int(s.split('/')[1])) if '/' in s else float(s)
    L = fr(tok[1]); rho = fr(tok[3]); n = int(tok[5])
    marks = np.array([[fr(tok[6 + 2 * i]), fr(tok[7 + 2 * i])] for i in range(n)])
    return L, rho, marks


def g(th, cx, cy, marks):
    c, s = np.cos(th), np.sin(th)
    out = np.full(th.shape, np.inf)
    for (mx, my) in marks:
        dx = mx - cx; dy = my - cy
        out = np.minimum(out, np.maximum(np.abs(c * dx + s * dy), np.abs(-s * dx + c * dy)))
    return out


def centres(rng, th, L, mode):
    h = (np.cos(th) + np.sin(th)) / 2
    w = L - 2 * h
    n = len(th)
    ux = rng.random(n); uy = rng.random(n)
    if mode == 'wall':
        # snap one or both coordinates to a wall bound or to within 1e-3 of it
        k = rng.integers(0, 6, n)
        eps = np.where(rng.random(n) < 0.5, 0.0, rng.random(n) * 1e-3)
        side = rng.random(n) < 0.5
        vx = np.where(side, eps / w, 1 - eps / w)
        eps2 = np.where(rng.random(n) < 0.5, 0.0, rng.random(n) * 1e-3)
        side2 = rng.random(n) < 0.5
        vy = np.where(side2, eps2 / w, 1 - eps2 / w)
        ux = np.where(k != 1, vx, ux)       # k = 0: x on wall, k = 1: y on wall, k >= 2: both
        uy = np.where(k != 0, vy, uy)
    return h + w * ux, h + w * uy


if __name__ == '__main__':
    inp = sys.argv[1]
    NU = int(float(sys.argv[2])) if len(sys.argv) > 2 else 10**7
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    L, rho, marks = read_input(inp)
    rng = np.random.default_rng(seed)
    t0 = time.time()
    CH = 10**6
    tops = []   # (g, th, cx, cy) arrays of the best poses of each chunk
    res = {}

    def run(name, th, mode='uni'):
        cx, cy = centres(rng, th, L, mode)
        v = g(th, cx, cy, marks)
        i = np.argsort(v)[-200:]
        tops.append((v[i], th[i], cx[i], cy[i]))
        res[name] = max(res.get(name, -1), float(v.max()))
        res.setdefault('count_' + name, 0); res['count_' + name] += len(th)
        res.setdefault('viol_' + name, 0); res['viol_' + name] += int((v > rho).sum())

    for _ in range(NU // CH):
        run('uniform', rng.random(CH) * (math.pi / 2))
    for a0, nm in ((0.0, 'theta~0'), (math.pi / 4, 'theta~pi/4'), (math.pi / 2, 'theta~pi/2')):
        d = (rng.random(CH) * 2 - 1) * 2e-3
        d[: CH // 10] = 0.0
        run(nm, np.clip(a0 + d, 0.0, math.pi / 2))
    for _ in range(3):
        run('walls', rng.random(CH) * (math.pi / 2), 'wall')
    # local random search from the best poses
    v = np.concatenate([t[0] for t in tops]); th = np.concatenate([t[1] for t in tops])
    cx = np.concatenate([t[2] for t in tops]); cy = np.concatenate([t[3] for t in tops])
    i = np.argsort(v)[-400:]
    v, th, cx, cy = v[i].copy(), th[i].copy(), cx[i].copy(), cy[i].copy()
    for it in range(6000):
        sc = 0.02 * (0.997 ** it) + 1e-9
        th2 = np.clip(th + rng.normal(0, sc, len(th)) * (rng.random(len(th)) < 0.7), 0.0, math.pi / 2)
        h = (np.cos(th2) + np.sin(th2)) / 2
        cx2 = np.clip(cx + rng.normal(0, sc, len(th)), h, L - h)
        cy2 = np.clip(cy + rng.normal(0, sc, len(th)), h, L - h)
        v2 = g(th2, cx2, cy2, marks)
        b = v2 > v
        v[b] = v2[b]; th[b] = th2[b]; cx[b] = cx2[b]; cy[b] = cy2[b]
    j = int(v.argmax())
    res['local'] = float(v[j])
    allmax = max(res[k] for k in ('uniform', 'theta~0', 'theta~pi/4', 'theta~pi/2', 'walls', 'local'))
    print('INPUT %s L=%.6f rho=%.9f marks=%d seed=%d' % (inp, L, rho, len(marks), seed))
    for k in ('uniform', 'theta~0', 'theta~pi/4', 'theta~pi/2', 'walls'):
        print('  group %-11s poses %9d  largest g %.9f  poses with g > rho: %d' % (k, res['count_' + k], res[k], res['viol_' + k]))
    print('  local search from the 400 best poses: largest g %.9f at theta=%.9f c=(%.6f, %.6f); g > rho: %s' % (res['local'], th[j], cx[j], cy[j], res['local'] > rho))
    print('  overall largest g found %.9f; rho - largest g = %.3e; any pose with g > rho: %s' % (allmax, rho - allmax, allmax > rho))
    print('  time %.0f s' % (time.time() - t0))
