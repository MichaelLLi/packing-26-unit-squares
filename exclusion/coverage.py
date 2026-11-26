"""Exact verifier of the core property of a mark set.

Claim checked: for every unit square S inside the board [0,L]^2 (centre c, side angle theta in
[0, pi/2]) some mark m satisfies N_theta(m - c) <= rho, where N_theta is the maximum norm in the
frame of S.  Equivalently the concentric square of side 2*rho of S contains a mark.

Method.  The angle parameter t = tan(theta/2) in [0,1] is cut into intervals.  For an interval with
inner shape I (a convex polygon contained in the unit square Q(theta) for every theta of the
interval; built and verified exactly by checker.Geometry), c - m in 2*rho*I implies
N_theta(m - c) <= rho for all theta of the interval.  Centres lie in the box
[h, L-h]^2 with h = min over the interval of (cos+sin)/2, attained at an endpoint.  So it suffices
that the convex polygons m + 2*rho*I cover that box.  The box is subdivided: a rectangle is accepted
when its four corners lie in one polygon (then the whole rectangle does, by convexity); otherwise it
is split in four.  If a rectangle is still not accepted at the depth limit, the angle interval is
bisected.  All arithmetic is exact rational arithmetic.

Usage: python coverage.py config.json [K0] [maxdepth]
"""
import sys, json, time
from fractions import Fraction as Fr
import checker
from checker import Q, Geometry


def covers(L, rho, marks, t0, t1, maxdepth, stats):
    """True if the polygons m + 2 rho I cover the centre box of the t-interval [t0, t1] (given as (p, q) pairs)."""
    geo = Geometry([(0, 1), t0, t1, (1, 1)] if t0[0] != 0 and t1[0] != t1[1] else
                   ([t0, t1, (1, 1)] if t0[0] == 0 and t1[0] != t1[1] else ([(0, 1), t0, t1] if t0[0] != 0 else [t0, t1])))
    a = 0 if t0[0] == 0 else 1
    verts, facets = geo.inner[a]
    fac = [(nx, ny, 2 * rho * h) for (nx, ny, h) in facets]
    h = min(Q(geo.U[k][0] + geo.U[k][1], 2 * geo.R[k]) for k in (a, a + 1))
    lo, hi = h, L - h
    if hi < lo:
        return True
    reach = Q(3, 4)

    def inside(m, x, y):
        dx, dy = x - m[0], y - m[1]
        for (nx, ny, hh) in fac:
            if nx * dx + ny * dy > hh:
                return False
        return True

    stack = [(lo, lo, hi, hi, 0, None)]
    while stack:
        x0, y0, x1, y1, d, hint = stack.pop()
        stats['cells'] += 1
        corners = ((x0, y0), (x1, y0), (x1, y1), (x0, y1))
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        found = None
        cand = ([hint] if hint is not None else []) + [k for k, m in enumerate(marks)
                                                         if k != hint and abs(m[0] - cx) <= reach and abs(m[1] - cy) <= reach]
        best = None
        for k in cand:
            m = marks[k]
            cnt = sum(1 for (x, y) in corners if inside(m, x, y))
            if cnt == 4:
                found = k; break
            if best is None or cnt > best[0]:
                best = (cnt, k)
        if found is not None:
            continue
        if d >= maxdepth:
            stats['fail'] = (float(cx), float(cy), float(x1 - x0))
            return False
        hk = best[1] if best else None
        stack += [(x0, y0, cx, cy, d + 1, hk), (cx, y0, x1, cy, d + 1, hk), (x0, cy, cx, y1, d + 1, hk), (cx, cy, x1, y1, d + 1, hk)]
    return True


def verify_core_property(L, rho, marks, K0=24, maxdepth=9, Qd=4096, verbose=True):
    L = Q(L.numerator, L.denominator); rho = Q(rho.numerator, rho.denominator)
    marks = [(Q(x.numerator, x.denominator), Q(y.numerator, y.denominator)) for x, y in marks]
    todo = [((k * Qd) // K0, ((k + 1) * Qd) // K0) for k in range(K0)]
    done = 0; stats = dict(cells=0); nint = 0; minw = Qd
    while todo:
        p0, p1 = todo.pop()
        if covers(L, rho, marks, (p0, Qd), (p1, Qd), maxdepth, stats):
            nint += 1; minw = min(minw, p1 - p0); done += p1 - p0
        else:
            if p1 - p0 < 2:
                if verbose:
                    print('FAIL at t in [%d/%d, %d/%d], cell %s' % (p0, Qd, p1, Qd, stats.get('fail')))
                return False, nint, stats
            mid = (p0 + p1) // 2
            todo += [(p0, mid), (mid, p1)]
    assert done == Qd
    if verbose:
        print('core property verified: %d angle intervals (narrowest %d/%d in t), %d rectangles examined' % (nint, minw, Qd, stats['cells']))
    return True, nint, stats


if __name__ == '__main__':
    cfg = json.load(open(sys.argv[1]))
    K0 = int(sys.argv[2]) if len(sys.argv) > 2 else 24
    md = int(sys.argv[3]) if len(sys.argv) > 3 else 9
    t0 = time.time()
    ok, nint, stats = verify_core_property(Fr(cfg['L']), Fr(cfg['rho']), [(Fr(x), Fr(y)) for x, y in cfg['marks']], K0, md)
    print('%s: L=%s rho=%s marks=%d -> %s  (%.1f s)' % (sys.argv[1], cfg['L'], cfg['rho'], len(cfg['marks']), 'COVERED' if ok else 'NOT VERIFIED', time.time() - t0))
