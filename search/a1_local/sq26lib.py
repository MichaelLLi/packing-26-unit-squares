"""Exact tools for packings of unit squares with coordinates in Q(sqrt 2).

Everything here is written from scratch for this analysis.  Numbers are a + b*sqrt(2)
with a, b Fractions; all comparisons are exact.

Coordinates: the container is [0, U]^2 with U = (7 + 3*sqrt 2)/2.  A square is given by
its centre (cx, cy) and a unit vector (c, s) along one edge.
"""
from fractions import Fraction as F
import itertools


class Q2:
    """a + b*sqrt(2) with rational a, b."""
    __slots__ = ("a", "b")

    def __init__(self, a=0, b=0):
        self.a = a if isinstance(a, F) else F(a)
        self.b = b if isinstance(b, F) else F(b)

    @staticmethod
    def of(x):
        return x if isinstance(x, Q2) else Q2(x)

    def __add__(self, o):
        o = Q2.of(o)
        return Q2(self.a + o.a, self.b + o.b)

    __radd__ = __add__

    def __neg__(self):
        return Q2(-self.a, -self.b)

    def __sub__(self, o):
        o = Q2.of(o)
        return Q2(self.a - o.a, self.b - o.b)

    def __rsub__(self, o):
        return Q2.of(o) - self

    def __mul__(self, o):
        o = Q2.of(o)
        return Q2(self.a * o.a + 2 * self.b * o.b, self.a * o.b + self.b * o.a)

    __rmul__ = __mul__

    def inv(self):
        d = self.a * self.a - 2 * self.b * self.b
        if d == 0:
            raise ZeroDivisionError
        return Q2(self.a / d, -self.b / d)

    def __truediv__(self, o):
        return self * Q2.of(o).inv()

    def __rtruediv__(self, o):
        return Q2.of(o) * self.inv()

    def sign(self):
        a, b = self.a, self.b
        if a >= 0 and b >= 0:
            return 1 if (a > 0 or b > 0) else 0
        if a <= 0 and b <= 0:
            return -1
        # mixed signs: compare a^2 with 2 b^2
        d = a * a - 2 * b * b
        if a > 0:  # b < 0: positive iff a^2 > 2 b^2
            return 1 if d > 0 else -1
        return 1 if d < 0 else -1  # a < 0, b > 0: positive iff 2b^2 > a^2

    def is_zero(self):
        return self.a == 0 and self.b == 0

    def __eq__(self, o):
        o = Q2.of(o)
        return self.a == o.a and self.b == o.b

    def __hash__(self):
        return hash((self.a, self.b))

    def __lt__(self, o):
        return (self - o).sign() < 0

    def __le__(self, o):
        return (self - o).sign() <= 0

    def __gt__(self, o):
        return (self - o).sign() > 0

    def __ge__(self, o):
        return (self - o).sign() >= 0

    def __float__(self):
        return float(self.a) + float(self.b) * 2 ** 0.5

    def mp(self):
        import mpmath
        return (mpmath.mpf(self.a.numerator) / self.a.denominator
                + mpmath.mpf(self.b.numerator) / self.b.denominator * mpmath.sqrt(2))

    def dec(self, digits=30):
        import mpmath
        with mpmath.workdps(digits + 15):
            return mpmath.nstr(self.mp(), digits, strip_zeros=False)

    def __repr__(self):
        if self.b == 0:
            return str(self.a)
        if self.a == 0:
            return "%s*sqrt2" % self.b
        return "%s%s%s*sqrt2" % (self.a, "+" if self.b > 0 else "-", abs(self.b))


SQ2 = Q2(0, 1)
ZERO = Q2(0)
ONE = Q2(1)
HALF = Q2(F(1, 2))
U = (Q2(7) + 3 * SQ2) / 2          # (7 + 3 sqrt 2)/2
INV_SQ2 = SQ2 / 2                  # 1/sqrt 2


def qmin(xs):
    m = None
    for x in xs:
        if m is None or x < m:
            m = x
    return m


def qmax(xs):
    m = None
    for x in xs:
        if m is None or x > m:
            m = x
    return m


class Square:
    """Unit square: centre (cx, cy), unit edge direction (c, s), all in Q(sqrt 2)."""

    def __init__(self, cx, cy, c=ONE, s=ZERO, tag=""):
        self.cx, self.cy, self.c, self.s = Q2.of(cx), Q2.of(cy), Q2.of(c), Q2.of(s)
        assert (self.c * self.c + self.s * self.s) == ONE
        self.tag = tag
        h1 = (self.c / 2, self.s / 2)
        h2 = (-self.s / 2, self.c / 2)
        self.v = [
            (self.cx - h1[0] - h2[0], self.cy - h1[1] - h2[1]),
            (self.cx + h1[0] - h2[0], self.cy + h1[1] - h2[1]),
            (self.cx + h1[0] + h2[0], self.cy + h1[1] + h2[1]),
            (self.cx - h1[0] + h2[0], self.cy - h1[1] + h2[1]),
        ]
        # outward normal of edge k (from v[k] to v[k+1])
        self.n = [(self.s, -self.c), (self.c, self.s), (-self.s, self.c), (-self.c, -self.s)]

    def tilted(self):
        return not (self.s.is_zero() or self.c.is_zero())

    def fl(self):
        import math
        return float(self.cx), float(self.cy), math.atan2(float(self.s), float(self.c))


def dot(n, p, q):
    """n . (p - q)"""
    return n[0] * (p[0] - q[0]) + n[1] * (p[1] - q[1])


def edge_sep(A, k, B):
    """min over vertices w of B of n_k . (w - v_k), with the list of minimising vertices."""
    vals = [dot(A.n[k], w, A.v[k]) for w in B.v]
    m = qmin(vals)
    return m, [j for j in range(4) if vals[j] == m]


def pair_sep(A, B):
    """Exact separating-axis value: max over the 8 edge lines of the min signed distance.

    Interiors are disjoint iff the value is >= 0.  Returns (sep, actives) where actives is
    the list of (owner, edge, vertices) attaining the max.
    """
    best = None
    act = []
    for owner, (P, Q) in enumerate(((A, B), (B, A))):
        for k in range(4):
            m, js = edge_sep(P, k, Q)
            if best is None or m > best:
                best, act = m, [(owner, k, js)]
            elif m == best:
                act.append((owner, k, js))
    return best, act


def check_packing(squares, side=U):
    """Exact check.  Returns dict with wall and pair results."""
    wall_bad = []
    wall_min = None
    n_wall = 0
    for i, sq in enumerate(squares):
        xs = [p[0] for p in sq.v]
        ys = [p[1] for p in sq.v]
        conds = [qmin(xs), side - qmax(xs), qmin(ys), side - qmax(ys)]
        for w, val in enumerate(conds):
            n_wall += 1
            if val.sign() < 0:
                wall_bad.append((i, w, val))
            if wall_min is None or val < wall_min:
                wall_min = val
    pair_bad = []
    pair_min = None
    n_pair = 0
    zero_pairs = []
    for i, j in itertools.combinations(range(len(squares)), 2):
        n_pair += 1
        sep, act = pair_sep(squares[i], squares[j])
        if sep.sign() < 0:
            pair_bad.append((i, j, sep))
        if sep.is_zero():
            zero_pairs.append((i, j))
        if pair_min is None or sep < pair_min:
            pair_min = sep
    return dict(n_wall=n_wall, wall_bad=wall_bad, wall_min=wall_min, n_pair=n_pair,
                pair_bad=pair_bad, pair_min=pair_min, zero_pairs=zero_pairs,
                ok=(not wall_bad and not pair_bad))


# ----------------------------------------------------------------------------------------
# Constructions
# ----------------------------------------------------------------------------------------

def aligned(x0, y0, tag=""):
    """Axis-aligned unit square [x0, x0+1] x [y0, y0+1]."""
    return Square(Q2.of(x0) + HALF, Q2.of(y0) + HALF, ONE, ZERO, tag)


def frame_and_block(a=2, b=3):
    """Friedman's rectangle packing (survey section 3): 2a^2+2a aligned squares in four
    corner staircases plus a b x b block at 45 degrees centred in the rectangle
    W x H, W = a + 1/2 + b/sqrt 2, H = W + 1.  Returns (staircase squares, block dict)."""
    W = Q2(a) + HALF + b * INV_SQ2
    H = W + 1
    stairs = []
    for i in range(a):
        for j in range(a - i):
            stairs.append(aligned(i, j, "TL(%d,%d)" % (i, j)))
    for i in range(a):
        for j in range(a - i):
            stairs.append(aligned(W - 1 - i, j, "TR(%d,%d)" % (i, j)))
    for i in range(a):
        for j in range(a - i):
            stairs.append(aligned(i, H - 1 - j, "BL(%d,%d)" % (i, j)))
    for i in range(a):
        for j in range(a - i):
            stairs.append(aligned(W - 1 - i, H - 1 - j, "BR(%d,%d)" % (i, j)))
    block = {}
    cx0, cy0 = W / 2, H / 2
    for p in range(b):
        for q in range(b):
            # block axes u = (1,1)/sqrt2 and v = (1,-1)/sqrt2
            du = Q2(2 * p - (b - 1)) / 2
            dv = Q2(2 * q - (b - 1)) / 2
            cx = cx0 + (du + dv) * INV_SQ2
            cy = cy0 + (du - dv) * INV_SQ2
            block[(p, q)] = Square(cx, cy, INV_SQ2, INV_SQ2, "T(%d,%d)" % (p, q))
    return W, H, stairs, block


def nine_tilt(column="sym"):
    """The (a, b) = (2, 3) packing of 26 squares with nine tilted squares.

    column: 'sym'   -> column squares at y = 0, 1, (U-1)/2, U-2, U-1 (catalogue square-26b)
            'split' -> y = 0, 1, U-3, U-2, U-1 (catalogue square-26)
            'stack' -> y = 0, 1, 2, 3, 4 (tracker rule)
    """
    W, H, stairs, block = frame_and_block(2, 3)
    assert H == U
    ys = {"sym": [Q2(0), Q2(1), (U - 1) / 2, U - 2, U - 1],
          "split": [Q2(0), Q2(1), U - 3, U - 2, U - 1],
          "stack": [Q2(k) for k in range(5)]}[column]
    col = [aligned(W, y, "C%d" % k) for k, y in enumerate(ys)]
    tilted = [block[key] for key in sorted(block)]
    return stairs + tilted + col


def seven_tilt():
    """Seven-tilt arrangement read from catalogue file square-26c.svg: the two side corner
    squares of the tilted block are replaced by aligned squares at mid height."""
    W, H, stairs, block = frame_and_block(2, 3)
    # side corners of the block: the two cells whose centres are at (W/2 -+ sqrt 2, H/2)
    keep = []
    for key in sorted(block):
        sq = block[key]
        if sq.cy == H / 2 and (sq.cx == W / 2 - SQ2 or sq.cx == W / 2 + SQ2):
            continue
        keep.append(sq)
    assert len(keep) == 7
    mid = (U - 1) / 2
    pockets = [aligned(0, mid, "PL"), aligned(W - 1, mid, "PR")]
    ys = [Q2(0), Q2(1), mid, U - 2, U - 1]
    col = [aligned(W, y, "C%d" % k) for k, y in enumerate(ys)]
    return stairs + keep + pockets + col


def reorder_nine_like_seven(sqs9):
    """Put the two side-corner tilted squares of the nine-tilt list in the positions that
    the pocket squares have in the seven-tilt list, so that index i is the same physical
    square in both lists."""
    W = U - 1
    H = U
    stairs = sqs9[:12]
    tilted = sqs9[12:21]
    col = sqs9[21:]
    keep, left, right = [], None, None
    for sq in tilted:
        if sq.cy == H / 2 and sq.cx == W / 2 - SQ2:
            left = sq
        elif sq.cy == H / 2 and sq.cx == W / 2 + SQ2:
            right = sq
        else:
            keep.append(sq)
    left.tag += "=PL"
    right.tag += "=PR"
    return stairs + keep + [left, right] + col


# ----------------------------------------------------------------------------------------
# Contacts and first-order constraint rows
# ----------------------------------------------------------------------------------------

NV = 3  # variables per square: vx, vy, omega


def vel_row(sq, idx, p, n, sign, row):
    """Add sign * n . velocity_of_body_point(p) to the sparse row (dict var -> Q2)."""
    rx, ry = p[0] - sq.cx, p[1] - sq.cy
    coef = [n[0], n[1], n[0] * (-ry) + n[1] * rx]
    for t in range(3):
        if not coef[t].is_zero():
            key = NV * idx + t
            row[key] = row.get(key, ZERO) + sign * coef[t]


def clean(row):
    return {k: v for k, v in row.items() if not v.is_zero()}


def wall_contacts(squares, side=U):
    """Rows for vertices lying on the walls.  Variable index 3N is the side rate sigma."""
    N = len(squares)
    S = NV * N
    out = []
    for i, sq in enumerate(squares):
        for k, p in enumerate(sq.v):
            if p[0].is_zero():
                row = {}
                vel_row(sq, i, p, (ONE, ZERO), 1, row)
                out.append(dict(kind="wall", wall="x=0", i=i, vertex=k, p=p, row=clean(row)))
            if p[1].is_zero():
                row = {}
                vel_row(sq, i, p, (ZERO, ONE), 1, row)
                out.append(dict(kind="wall", wall="y=0", i=i, vertex=k, p=p, row=clean(row)))
            if p[0] == side:
                row = {S: ONE}
                vel_row(sq, i, p, (ONE, ZERO), -1, row)
                out.append(dict(kind="wall", wall="x=S", i=i, vertex=k, p=p, row=clean(row)))
            if p[1] == side:
                row = {S: ONE}
                vel_row(sq, i, p, (ZERO, ONE), -1, row)
                out.append(dict(kind="wall", wall="y=S", i=i, vertex=k, p=p, row=clean(row)))
    return out


def pair_contacts(squares):
    """Classify every zero-gap pair and produce first-order rows.

    Types:
      'flush'  : one contact normal, the two squares share a segment of positive length.
                 Rows: gap velocity >= 0 at the two ends of the shared segment.
      'point'  : one contact normal, a single vertex of one square on an edge line of the
                 other.  One row.
      'corner' : two or more distinct contact normals are active (vertex against vertex).
                 The first-order condition is a disjunction; no row is produced (the LP
                 is then a relaxation).
    """
    out = []
    for i, j in itertools.combinations(range(len(squares)), 2):
        A, B = squares[i], squares[j]
        sep, act = pair_sep(A, B)
        if not sep.is_zero():
            continue
        # contact normals pointing from A to B
        dirs = []
        for owner, k, js in act:
            n = A.n[k] if owner == 0 else (-B.n[k][0], -B.n[k][1])
            if not any(n[0] == d[0] and n[1] == d[1] for d in dirs):
                dirs.append(n)
        if len(dirs) > 1:
            # contact point(s): common vertices
            pts = [p for p in A.v if any(p[0] == q[0] and p[1] == q[1] for q in B.v)]
            out.append(dict(kind="pair", type="corner", i=i, j=j, ndirs=len(dirs), pts=pts,
                            rows=[], n_vertex_constraints=0))
            continue
        n = dirs[0]
        t = (-n[1], n[0])  # direction along the contact line
        # candidate points: vertices of B on A's active edge line, vertices of A on B's line
        owners = sorted(set(o for o, k, js in act))
        ptsA, ptsB = [], []
        for owner, k, js in act:
            if owner == 0:
                ptsB += [B.v[jj] for jj in js]     # B vertices on A's edge line
                edgeA = (A.v[k], A.v[(k + 1) % 4])
            else:
                ptsA += [A.v[jj] for jj in js]     # A vertices on B's edge line
                edgeB = (B.v[k], B.v[(k + 1) % 4])
        origin = (ptsA + ptsB)[0]

        def par(p):
            return t[0] * (p[0] - origin[0]) + t[1] * (p[1] - origin[1])

        if owners == [0, 1]:
            # both edge lines active with the same normal: flush contact
            ia = sorted([par(edgeA[0]), par(edgeA[1])], key=float)
            ib = sorted([par(edgeB[0]), par(edgeB[1])], key=float)
            lo = qmax([ia[0], ib[0]])
            hi = qmin([ia[1], ib[1]])
            assert hi >= lo
            if hi == lo:
                raise RuntimeError("degenerate flush contact with single normal")
            ends = []
            for val in (lo, hi):
                ends.append((origin[0] + t[0] * val, origin[1] + t[1] * val))
            # count vertex-against-edge constraints: vertices of either square inside the
            # closed shared segment
            nvc = 0
            for p in list(edgeA) + list(edgeB):
                if lo <= par(p) <= hi:
                    nvc += 1
            rows = []
            for p in ends:
                row = {}
                vel_row(B, j, p, n, 1, row)
                vel_row(A, i, p, n, -1, row)
                rows.append(dict(p=p, row=clean(row)))
            out.append(dict(kind="pair", type="flush", i=i, j=j, n=n, length=hi - lo,
                            rows=rows, n_vertex_constraints=nvc))
        else:
            pts = ptsB if owners == [0] else ptsA
            assert len(pts) == 1, "single active edge line with %d vertices" % len(pts)
            p = pts[0]
            row = {}
            vel_row(B, j, p, n, 1, row)
            vel_row(A, i, p, n, -1, row)
            out.append(dict(kind="pair", type="point", i=i, j=j, n=n, vertex_of=("B" if owners == [0] else "A"),
                            rows=[dict(p=p, row=clean(row))], n_vertex_constraints=1))
    return out


def all_rows(squares, side=U):
    """Flat list of (label, row) for all first-order constraints (row . d >= 0)."""
    rows = []
    for w in wall_contacts(squares, side):
        rows.append((("wall", w["wall"], w["i"], w["p"]), w["row"]))
    for c in pair_contacts(squares):
        for r in c["rows"]:
            rows.append((("pair", c["type"], c["i"], c["j"], r["p"], c["n"]), r["row"]))
    return rows


def rows_to_dense(rows, nvar):
    import numpy as np
    M = np.zeros((len(rows), nvar))
    for r, (_, row) in enumerate(rows):
        for k, v in row.items():
            M[r, k] = float(v)
    return M


# ----------------------------------------------------------------------------------------
# Exact linear algebra over Q(sqrt 2)
# ----------------------------------------------------------------------------------------

def rank_q2(mat):
    """Rank of a matrix (list of lists of Q2) by exact elimination."""
    M = [row[:] for row in mat]
    nr = len(M)
    nc = len(M[0]) if nr else 0
    r = 0
    for c in range(nc):
        piv = None
        for i in range(r, nr):
            if not M[i][c].is_zero():
                piv = i
                break
        if piv is None:
            continue
        M[r], M[piv] = M[piv], M[r]
        inv = M[r][c].inv()
        M[r] = [x * inv if not x.is_zero() else x for x in M[r]]
        for i in range(nr):
            if i != r and not M[i][c].is_zero():
                f = M[i][c]
                M[i] = [x - f * y if not y.is_zero() else x for x, y in zip(M[i], M[r])]
        r += 1
        if r == nr:
            break
    return r


def solve_q2(mat, rhs):
    """Solve mat x = rhs exactly (mat: m x n list of lists of Q2).  Returns (x, nullity)
    with free variables set to zero, or (None, None) if inconsistent."""
    m = len(mat)
    n = len(mat[0])
    M = [mat[i][:] + [rhs[i]] for i in range(m)]
    r = 0
    pivcols = []
    for c in range(n):
        piv = None
        for i in range(r, m):
            if not M[i][c].is_zero():
                piv = i
                break
        if piv is None:
            continue
        M[r], M[piv] = M[piv], M[r]
        inv = M[r][c].inv()
        M[r] = [x * inv if not x.is_zero() else x for x in M[r]]
        for i in range(m):
            if i != r and not M[i][c].is_zero():
                f = M[i][c]
                M[i] = [x - f * y if not y.is_zero() else x for x, y in zip(M[i], M[r])]
        pivcols.append(c)
        r += 1
        if r == m:
            break
    for i in range(r, m):
        if not M[i][n].is_zero():
            return None, None
    x = [ZERO] * n
    for i, c in enumerate(pivcols):
        x[c] = M[i][n]
    return x, n - len(pivcols)
