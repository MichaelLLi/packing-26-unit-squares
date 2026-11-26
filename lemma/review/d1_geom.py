"""d1_geom.py  -- geometry of the Core Lemma, written from LEMMA.md Sections 1 and 3 only.

Reviewer's own code (agent d1).  Nothing here is copied from the author's verifier.

Number types are abstracted by a small context object so that the same formulas
run in floats, in mpmath, and in python-flint ball arithmetic (arb).
"""
import math
from fractions import Fraction as Fr

SQ2 = math.sqrt(2.0)
U_FLOAT = (7.0 + 3.0 * SQ2) / 2.0

CORE = [0, 1, 3, 4, 6, 7, 9, 10, 12, 14, 15, 16, 18, 22, 24]
ROLE = {0: 'A', 3: 'A', 6: 'A', 9: 'A',
        1: 'B', 4: 'B', 7: 'B', 10: 'B',
        22: 'C', 24: 'C',
        15: 'Z',
        12: 'T', 18: 'T', 14: 'T', 16: 'T'}
TILTED = {12, 14, 15, 16, 18}

# corner table of Section 1: A, B, C, T, m and the reflection signs of the frame
CORNERS = {
    'SW': dict(A=0, B=1, C=None, T=12, m=1, sx=+1, sy=+1),
    'SE': dict(A=3, B=4, C=22, T=16, m=2, sx=-1, sy=+1),
    'NW': dict(A=6, B=7, C=None, T=14, m=1, sx=+1, sy=-1),
    'NE': dict(A=9, B=10, C=24, T=18, m=2, sx=-1, sy=-1),
}
CORNER_ORDER = ['SW', 'SE', 'NW', 'NE']

# the 14 pairs (D) and the 8 wall conditions (W)
PAIRS = [(0, 1), (3, 4), (6, 7), (9, 10), (1, 12), (4, 16), (7, 14), (10, 18),
         (12, 15), (16, 15), (14, 15), (18, 15), (22, 4), (24, 10)]
WALLS = [(1, 'x>=0'), (7, 'x>=0'), (0, 'y>=0'), (3, 'y>=0'),
         (6, 'y<=L'), (9, 'y<=L'), (22, 'x<=L'), (24, 'x<=L')]

# Catalogue centres written as (a + b*sqrt2 + u*U, ...) with rational a, b, u,
# where U = 7/2 + 3/2 sqrt2.  Stored as (ax, bx, ay, by) with U expanded.
_U = (Fr(7, 2), Fr(3, 2))          # U = 7/2 + 3/2 sqrt2


def _lin(a, u):                     # a + u*U  -> (rational, sqrt2 coefficient)
    return (Fr(a) + u * _U[0], u * _U[1])


_Z0 = ((Fr(5, 4), Fr(3, 4)), (Fr(7, 4), Fr(3, 4)))


def _add(p, q):
    return (p[0] + q[0], p[1] + q[1])


CAT_EXACT = {
    0: (_lin(Fr(1, 2), 0), _lin(Fr(1, 2), 0)),
    3: (_lin(Fr(-3, 2), 1), _lin(Fr(1, 2), 0)),
    6: (_lin(Fr(1, 2), 0), _lin(Fr(-1, 2), 1)),
    9: (_lin(Fr(-3, 2), 1), _lin(Fr(-1, 2), 1)),
    1: (_lin(Fr(1, 2), 0), _lin(Fr(3, 2), 0)),
    4: (_lin(Fr(-3, 2), 1), _lin(Fr(3, 2), 0)),
    7: (_lin(Fr(1, 2), 0), _lin(Fr(-3, 2), 1)),
    10: (_lin(Fr(-3, 2), 1), _lin(Fr(-3, 2), 1)),
    22: (_lin(Fr(-1, 2), 1), _lin(Fr(3, 2), 0)),
    24: (_lin(Fr(-1, 2), 1), _lin(Fr(-3, 2), 1)),
    15: _Z0,
    # arms: z0 -/+ (1,1)/sqrt2 and z0 -/+ (1,-1)/sqrt2 ; 1/sqrt2 = (1/2) sqrt2
    12: (_add(_Z0[0], (0, Fr(-1, 2))), _add(_Z0[1], (0, Fr(-1, 2)))),
    18: (_add(_Z0[0], (0, Fr(1, 2))), _add(_Z0[1], (0, Fr(1, 2)))),
    14: (_add(_Z0[0], (0, Fr(-1, 2))), _add(_Z0[1], (0, Fr(1, 2)))),
    16: (_add(_Z0[0], (0, Fr(1, 2))), _add(_Z0[1], (0, Fr(-1, 2)))),
}

# slide directions (Section 1); diagonal ones are (+-1,+-1)/sqrt2, stored as sign pairs
SLIDE_AXIS = {0: (1, 0), 3: (-1, 0), 6: (1, 0), 9: (-1, 0), 22: (0, 1), 24: (0, -1)}
SLIDE_DIAG = {12: (-1, 1), 18: (1, -1), 14: (-1, -1), 16: (1, 1)}   # times 1/sqrt2
SLIDERS = [0, 3, 6, 9, 22, 24, 12, 18, 14, 16]


def cat_float(i):
    (ax, bx), (ay, by) = CAT_EXACT[i]
    return (float(ax) + float(bx) * SQ2, float(ay) + float(by) * SQ2)


def slide_dir_float(i):
    if i in SLIDE_AXIS:
        return (float(SLIDE_AXIS[i][0]), float(SLIDE_AXIS[i][1]))
    if i in SLIDE_DIAG:
        return (SLIDE_DIAG[i][0] / SQ2, SLIDE_DIAG[i][1] / SQ2)
    return (0.0, 0.0)


def cat_angle_float(i):
    return math.pi / 4 if i in TILTED else 0.0


# ----------------------------------------------------------------------------
# number contexts
# ----------------------------------------------------------------------------
class FloatCtx:
    name = 'float'

    def __init__(self):
        self.sqrt2 = SQ2
        self.pi = math.pi

    def const(self, q):
        return float(q)

    def sin(self, x):
        return math.sin(x)

    def cos(self, x):
        return math.cos(x)

    def absv(self, x):
        return abs(x)


class MpCtx:
    name = 'mpmath'

    def __init__(self, dps=60):
        import mpmath
        self.mp = mpmath
        mpmath.mp.dps = dps
        self.sqrt2 = mpmath.sqrt(2)
        self.pi = mpmath.pi

    def const(self, q):
        q = Fr(q)
        return self.mp.mpf(q.numerator) / self.mp.mpf(q.denominator)

    def sin(self, x):
        return self.mp.sin(x)

    def cos(self, x):
        return self.mp.cos(x)

    def absv(self, x):
        return abs(x)


class ArbCtx:
    name = 'arb'

    def __init__(self, prec=160):
        import flint
        self.flint = flint
        flint.ctx.prec = prec
        self.sqrt2 = flint.arb(2).sqrt()
        self.pi = flint.arb.pi()

    def const(self, q):
        q = Fr(q)
        return self.flint.arb(self.flint.fmpq(q.numerator, q.denominator))

    def ball(self, lo, hi):
        """rigorous enclosure of the interval [lo, hi] with rational end points"""
        lo = Fr(lo)
        hi = Fr(hi)
        assert lo <= hi
        mid = self.const((lo + hi) / 2)
        if lo == hi:
            return mid
        rad = self.const((hi - lo) / 2)
        return mid + rad * self.flint.arb(0, 1)

    def sin(self, x):
        return x.sin()

    def cos(self, x):
        return x.cos()

    def absv(self, x):
        return abs(x)


# ----------------------------------------------------------------------------
# hypotheses of Theorem 1 at one corner, from the definitions of Sections 1 and 3
# ----------------------------------------------------------------------------
def frame_point(ctx, corner, pt, L):
    """reflection rho_kappa of Section 1 (corner frames)"""
    c = CORNERS[corner]
    X = pt[0] if c['sx'] > 0 else L - pt[0]
    Y = pt[1] if c['sy'] > 0 else L - pt[1]
    return (X, Y)


def frame_angle_dev(corner, dev):
    """A reflection in one axis maps Q(c,theta) to Q(rho c, -theta); for a tilted
    square pi/4+dev goes to -pi/4-dev = pi/4-dev (mod pi/2).  So the deviation
    from the catalogue angle changes sign under SE and NW and is kept under SW, NE."""
    c = CORNERS[corner]
    return dev if c['sx'] * c['sy'] > 0 else -dev


def corner_quantities(ctx, corner, poses, L, s=None, sp=None, need=('H1', 'H2', 'H3')):
    """poses: dict index -> (cx, cy, dev) in ORIGINAL coordinates, dev = angle minus
    catalogue angle (0 for A, B, C squares; pi/4 for Z and T).  Angles are assumed to
    be the representatives of Section 1, that is |dev| < pi/4.
    Returns a dict of the quantities that enter (H1a)...(H3b).  Every 'margin' m_* must
    be > 0 for the hypothesis to hold."""
    c = CORNERS[corner]
    half = ctx.const(Fr(1, 2))
    rt2 = ctx.sqrt2
    out = {}

    def dot(u, v):
        return u[0] * v[0] + u[1] * v[1]

    def sub(u, v):
        return (u[0] - v[0], u[1] - v[1])

    def evec(th):
        return (ctx.cos(th), ctx.sin(th))

    def fvec(th):
        return (-ctx.sin(th), ctx.cos(th))

    w0 = (1 / rt2, 1 / rt2)
    w0p = (-1 / rt2, 1 / rt2)
    quarter_pi = ctx.pi / 4

    # B and its apex
    bx, by, bdev = poses[c['B']]
    b = frame_point(ctx, corner, (bx, by), L)
    beta = frame_angle_dev(corner, bdev)
    e = evec(beta)
    f = fvec(beta)
    p = (b[0] + (e[0] + f[0]) * half, b[1] + (e[1] + f[1]) * half)
    out['beta'] = beta
    out['p'] = p

    if 'H1' in need:
        zx, zy, zdev = poses[15]
        z = frame_point(ctx, corner, (zx, zy), L)
        phi = frame_angle_dev(corner, zdev)
        tx, ty, tdev = poses[c['T']]
        cT = frame_point(ctx, corner, (tx, ty), L)
        psi = frame_angle_dev(corner, tdev)
        a = dot(sub(p, z), w0p)
        capZ = (ctx.cos(phi) - ctx.absv(ctx.sin(phi))) * half
        hT = dot(sub(p, cT), w0p)
        capT = (ctx.cos(psi) - ctx.absv(ctx.sin(psi))) * half
        eT = evec(quarter_pi + psi)
        eZ = evec(quarter_pi + phi)
        rT = dot(sub(cT, p), eT) / ctx.cos(psi)
        rZ = dot(sub(z, p), eZ) / ctx.cos(phi)
        out.update(a=a, phi=phi, psi=psi, rT=rT, rZ=rZ,
                   m_H1a_lo=a, m_H1a_up=capZ - a,
                   m_H1b=capT - ctx.absv(hT),
                   m_H1c_lo=rT, m_H1c_ord=rZ - rT,
                   zw0=dot(z, w0), zpw0=dot(sub(z, p), w0), pw0=dot(p, w0))

    if 'H2' in need and s is not None:
        ax, ay, adev = poses[c['A']]
        aA = frame_point(ctx, corner, (ax, ay), L)
        betaA = frame_angle_dev(corner, adev)
        gam = beta - betaA
        cap = (ctx.cos(gam) - ctx.absv(ctx.sin(gam))) * half
        lhs = dot(sub(b, aA), e) + half - s
        out['gamma'] = gam
        out['m_H2a'] = cap - ctx.absv(lhs)
        out['m_H2b'] = dot(sub(b, aA), fvec(betaA)) + (half - s) * ctx.sin(gam)

    if 'H3' in need and c['C'] is not None and sp is not None:
        cx, cy, cdev = poses[c['C']]
        cc = frame_point(ctx, corner, (cx, cy), L)
        betaC = frame_angle_dev(corner, cdev)
        gamp = beta - betaC
        cap = (ctx.cos(gamp) - ctx.absv(ctx.sin(gamp))) * half
        lhs = dot(sub(b, cc), f) + half - sp
        out['gammap'] = gamp
        out['m_H3a'] = cap - ctx.absv(lhs)
        out['m_H3b'] = dot(sub(b, cc), evec(betaC)) - (half - sp) * ctx.sin(gamp)

    return out


# ----------------------------------------------------------------------------
# float helpers used by the attack and the census
# ----------------------------------------------------------------------------
def square_vertices(cx, cy, th):
    c, s = math.cos(th), math.sin(th)
    ex, ey = 0.5 * c, 0.5 * s
    fx, fy = -0.5 * s, 0.5 * c
    return [(cx + ex + fx, cy + ey + fy), (cx - ex + fx, cy - ey + fy),
            (cx - ex - fx, cy - ey - fy), (cx + ex - fx, cy + ey - fy)]


def sat_gap(sq1, sq2):
    """separating-axis value of two unit squares (cx, cy, theta): the largest, over the
    four edge directions, of the gap between the projections.  >= 0 iff the interiors
    are disjoint; a negative value is minus the penetration depth along the best axis."""
    best = -1e30
    for (cx, cy, th) in (sq1, sq2):
        for k in range(2):
            a = th + k * math.pi / 2
            nx, ny = math.cos(a), math.sin(a)
            p1 = [nx * (sq1[0]) + ny * (sq1[1])]
            c1 = nx * sq1[0] + ny * sq1[1]
            c2 = nx * sq2[0] + ny * sq2[1]
            r1 = 0.5 * (abs(math.cos(sq1[2] - a)) + abs(math.sin(sq1[2] - a)))
            r2 = 0.5 * (abs(math.cos(sq2[2] - a)) + abs(math.sin(sq2[2] - a)))
            g = abs(c1 - c2) - r1 - r2
            if g > best:
                best = g
    return best


def catalogue_config():
    """dict index -> (cx, cy, theta) for the 15 core squares, catalogue position, side U"""
    return {i: (cat_float(i)[0], cat_float(i)[1], cat_angle_float(i)) for i in CORE}


def min_side(cfg):
    """smallest L for which the eight wall conditions (W) hold after the best translation
    of the configuration: returns (Lx, Ly) with Lx = max x(22,24) - min x(1,7) and
    Ly = max y(6,9) - min y(0,3).  For a configuration in absolute coordinates the side
    is max of the absolute extents, see min_side_abs."""
    def ext(i):
        vs = square_vertices(*cfg[i])
        xs = [v[0] for v in vs]
        ys = [v[1] for v in vs]
        return min(xs), max(xs), min(ys), max(ys)
    x_lo = min(ext(1)[0], ext(7)[0])
    x_hi = max(ext(22)[1], ext(24)[1])
    y_lo = min(ext(0)[2], ext(3)[2])
    y_hi = max(ext(6)[3], ext(9)[3])
    return x_hi - x_lo, y_hi - y_lo, x_lo, y_lo
