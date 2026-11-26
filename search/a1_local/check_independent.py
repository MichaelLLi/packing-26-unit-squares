"""Second exact checker, independent of sq26lib.py.

Reads coords_<name>.json (centres as a + b*sqrt2 with rational a, b; angle 0 or 45 degrees).
Arithmetic: pairs of Fractions with hand-written field operations.  Method: clip one square
by the four half-planes of the other (Sutherland-Hodgman) and compute the exact area of the
intersection by the shoelace formula; the packing is valid iff every one of the 325 areas is
exactly zero and every vertex lies in [0, U]^2.  (sq26lib uses a separating-axis test.)

usage: python check_independent.py <name> [<name> ...]
"""
import sys
import json
from fractions import Fraction as Fr


def add(x, y): return (x[0] + y[0], x[1] + y[1])
def sub(x, y): return (x[0] - y[0], x[1] - y[1])
def mul(x, y): return (x[0] * y[0] + 2 * x[1] * y[1], x[0] * y[1] + x[1] * y[0])


def div(x, y):
    den = y[0] * y[0] - 2 * y[1] * y[1]
    return mul(x, (y[0] / den, -y[1] / den))


def sgn(x):
    a, b = x
    if b == 0:
        return (a > 0) - (a < 0)
    if a == 0:
        return (b > 0) - (b < 0)
    if a > 0 and b > 0:
        return 1
    if a < 0 and b < 0:
        return -1
    lhs, rhs = a * a, 2 * b * b
    if lhs == rhs:
        return 0
    big_a = lhs > rhs
    return ((a > 0) - (a < 0)) if big_a else ((b > 0) - (b < 0))


Z = (Fr(0), Fr(0))
HALF = (Fr(1, 2), Fr(0))
USIDE = (Fr(7, 2), Fr(3, 2))


def square_vertices(cx, cy, ang):
    if ang == 0:
        e1 = (HALF, Z)
        e2 = (Z, HALF)
    elif ang == 45:
        q = (Fr(0), Fr(1, 4))            # (1/2) * (sqrt2/2) = sqrt2/4
        e1 = (q, q)
        e2 = (sub(Z, q), q)
    else:
        raise ValueError
    out = []
    for s1, s2 in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        x = cx
        y = cy
        x = add(x, e1[0]) if s1 > 0 else sub(x, e1[0])
        y = add(y, e1[1]) if s1 > 0 else sub(y, e1[1])
        x = add(x, e2[0]) if s2 > 0 else sub(x, e2[0])
        y = add(y, e2[1]) if s2 > 0 else sub(y, e2[1])
        out.append((x, y))
    return out


def cross(o, a, b):
    return sub(mul(sub(a[0], o[0]), sub(b[1], o[1])), mul(sub(a[1], o[1]), sub(b[0], o[0])))


def orient_ccw(poly):
    area2 = Z
    for k in range(len(poly)):
        p, q = poly[k], poly[(k + 1) % len(poly)]
        area2 = add(area2, sub(mul(p[0], q[1]), mul(q[0], p[1])))
    return poly if sgn(area2) > 0 else poly[::-1]


def clip(subject, clipper):
    """Sutherland-Hodgman: intersect polygon `subject` with convex ccw polygon `clipper`."""
    out = subject
    m = len(clipper)
    for k in range(m):
        a, b = clipper[k], clipper[(k + 1) % m]
        inp = out
        out = []
        if not inp:
            break
        for t in range(len(inp)):
            p, q = inp[t], inp[(t + 1) % len(inp)]
            sp = sgn(cross(a, b, p))
            sq = sgn(cross(a, b, q))
            if sp >= 0:
                out.append(p)
            if (sp > 0 and sq < 0) or (sp < 0 and sq > 0):
                dp = cross(a, b, p)
                dq = cross(a, b, q)
                lam = div(dp, sub(dp, dq))
                out.append((add(p[0], mul(lam, sub(q[0], p[0]))), add(p[1], mul(lam, sub(q[1], p[1])))))
    return out


def area2(poly):
    s = Z
    for k in range(len(poly)):
        p, q = poly[k], poly[(k + 1) % len(poly)]
        s = add(s, sub(mul(p[0], q[1]), mul(q[0], p[1])))
    return s


def check(name):
    with open("coords_%s.json" % name) as f:
        doc = json.load(f)
    polys = []
    for r in doc["squares"]:
        cx = (Fr(r["cx_a"]), Fr(r["cx_b"]))
        cy = (Fr(r["cy_a"]), Fr(r["cy_b"]))
        polys.append(orient_ccw(square_vertices(cx, cy, r["angle_deg"])))
    n = len(polys)
    wall_bad = 0
    for poly in polys:
        # each polygon must have area exactly 1 (unit square)
        assert area2(poly) == (Fr(2), Fr(0))
        for (x, y) in poly:
            for v in (x, y):
                if sgn(v) < 0 or sgn(sub(USIDE, v)) < 0:
                    wall_bad += 1
    pair_bad = 0
    npairs = 0
    for i in range(n):
        for j in range(i + 1, n):
            npairs += 1
            inter = clip(polys[i], polys[j])
            if len(inter) >= 3 and sgn(area2(inter)) != 0:
                pair_bad += 1
    print("%-16s squares %d  vertex-wall violations %d  pairs %d  pairs with positive intersection area %d  -> %s"
          % (name, n, wall_bad, npairs, pair_bad, "VALID" if (wall_bad == 0 and pair_bad == 0) else "INVALID"))
    return wall_bad == 0 and pair_bad == 0


if __name__ == "__main__":
    ok = True
    for nm in sys.argv[1:]:
        ok = check(nm) and ok
    sys.exit(0 if ok else 1)
