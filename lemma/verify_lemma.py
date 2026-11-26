"""Standalone exact verifier for the explicit regions of the Core Lemma (26 unit squares).

What this program proves.  LEMMA.md states Theorem 1 (proved by hand): if the 15 core squares
satisfy the hypotheses (H0)-(H3) and (G), then the side L of the container is at least
U = (7 + 3 sqrt 2)/2.  Theorem 2 states that every configuration in an explicit neighbourhood
N(T, rho, delta) of the slide family satisfies those hypotheses.  This program verifies the
hypotheses on N(T, rho, delta) for each instance listed in the certificate file, by interval
arithmetic with outward rounding, and it verifies in exact arithmetic over Q(sqrt 2) that the
catalogue position attains equality in every inequality of the proof.

Arithmetic.  Only Python integers are used.  An interval is a pair of integers (lo, hi) that
stands for [lo / 2^P, hi / 2^P]; every operation rounds lo down and hi up, so each computed
interval contains the exact range.  sqrt 2 is enclosed with an integer square root.  sin and cos
are evaluated by their Taylor series with an explicit bound for the truncation error; arguments are
restricted to |x| <= 3/2 < pi/2, where sin is increasing and cos is unimodal.  The number pi is
never needed, because the angle of a tilted square is written as pi/4 + phi and
e(pi/4 + phi) = ((cos phi - sin phi)/sqrt 2, (cos phi + sin phi)/sqrt 2).

This file imports nothing from the other scripts of this folder.

usage: python verify_lemma.py [certificate.json]      (default: region_certificate.json)
"""
import sys
import json
import time
from fractions import Fraction
from math import isqrt

P = 100
ONE = 1 << P


def _fl(num, den):
    return num // den


def _ce(num, den):
    return -((-num) // den)


class I(object):
    """Closed interval with endpoints lo / 2^P and hi / 2^P (integers lo <= hi)."""
    __slots__ = ('lo', 'hi')

    def __init__(self, lo, hi):
        if lo > hi:
            raise ValueError('empty interval')
        self.lo = lo
        self.hi = hi

    @staticmethod
    def q(x):
        """Smallest representable interval that contains the rational number x."""
        x = Fraction(x)
        return I(_fl(x.numerator * ONE, x.denominator), _ce(x.numerator * ONE, x.denominator))

    @staticmethod
    def span(a, b):
        """Interval [a, b] for rationals a <= b."""
        a, b = Fraction(a), Fraction(b)
        return I(_fl(a.numerator * ONE, a.denominator), _ce(b.numerator * ONE, b.denominator))

    def __add__(self, o):
        o = _c(o)
        return I(self.lo + o.lo, self.hi + o.hi)

    __radd__ = __add__

    def __neg__(self):
        return I(-self.hi, -self.lo)

    def __sub__(self, o):
        o = _c(o)
        return I(self.lo - o.hi, self.hi - o.lo)

    def __rsub__(self, o):
        return _c(o) - self

    def __mul__(self, o):
        o = _c(o)
        c = (self.lo * o.lo, self.lo * o.hi, self.hi * o.lo, self.hi * o.hi)
        return I(_fl(min(c), ONE), _ce(max(c), ONE))

    __rmul__ = __mul__

    def __truediv__(self, o):
        o = _c(o)
        if not (o.lo > 0 or o.hi < 0):
            raise ZeroDivisionError('divisor interval contains 0')
        pairs = [(a * ONE, b) for a in (self.lo, self.hi) for b in (o.lo, o.hi)]
        return I(min(_fl(a, b) for a, b in pairs), max(_ce(a, b) for a, b in pairs))

    def divint(self, n):
        assert n > 0
        return I(_fl(self.lo, n), _ce(self.hi, n))

    def abs(self):
        if self.lo >= 0:
            return I(self.lo, self.hi)
        if self.hi <= 0:
            return I(-self.hi, -self.lo)
        return I(0, max(-self.lo, self.hi))

    def hull(self, o):
        return I(min(self.lo, o.lo), max(self.hi, o.hi))

    def lof(self):
        return self.lo / ONE

    def hif(self):
        return self.hi / ONE

    def __repr__(self):
        return '[%.12g, %.12g]' % (self.lo / ONE, self.hi / ONE)


def _c(x):
    if isinstance(x, I):
        return x
    return I.q(x)


_r = isqrt(2 * ONE * ONE)
SQRT2 = I(_r, _r + 1)                 # floor(sqrt(2) 2^P) <= sqrt(2) 2^P < floor + 1
assert _r * _r <= 2 * ONE * ONE < (_r + 1) * (_r + 1)
RT = I.q(1) / SQRT2                   # 1 / sqrt 2
LIM = I.q(Fraction(3, 2))             # all trigonometric arguments satisfy |x| <= 3/2 < pi/2


def _sincos_point(x):
    """Enclosures of sin and cos at the point x / 2^P (|x| <= 3/2 required)."""
    assert -LIM.lo <= x <= LIM.lo
    X = I(x, x)
    X2 = X * X
    # sin x = sum (-1)^k x^(2k+1)/(2k+1)! ; cos x = sum (-1)^k x^(2k)/(2k)!
    # The ratio of consecutive terms is x^2 / ((k+1)(k+2)) in absolute value.  For |x| <= 3/2 this
    # is below 1 for every k >= 1 (9/4 < 6), so from the second term on the absolute values decrease,
    # and the series alternate.  The loop stops at a term of absolute value at most 4 * 2^-P, which
    # is not the first term unless x = 0 or x^2/2 <= 4 * 2^-P, where the ratio is below 1 as well.
    # Hence the truncation error is at most the absolute value of the last term kept.
    out = []
    for start, first in ((1, X), (0, I.q(1))):
        term = first
        tot = first
        k = start
        while True:
            term = -(term * X2).divint((k + 1) * (k + 2))
            tot = tot + term
            k += 2
            bound = max(abs(term.lo), abs(term.hi))
            if bound <= 4:
                break
        out.append(I(tot.lo - bound - 1, tot.hi + bound + 1))
    return out[0], out[1]


def isin(a):
    s_lo, _ = _sincos_point(a.lo)
    s_hi, _ = _sincos_point(a.hi)
    return I(s_lo.lo, s_hi.hi)        # sin is increasing on [-3/2, 3/2]


def icos(a):
    _, c_lo = _sincos_point(a.lo)
    _, c_hi = _sincos_point(a.hi)
    if a.lo >= 0:
        return I(c_hi.lo, c_lo.hi)    # decreasing on [0, 3/2]
    if a.hi <= 0:
        return I(c_lo.lo, c_hi.hi)    # increasing on [-3/2, 0]
    return I(min(c_lo.lo, c_hi.lo), ONE)


def itan(a):
    return isin(a) / icos(a)


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1]


def vsub(a, b):
    return (a[0] - b[0], a[1] - b[1])


def vadd(a, b):
    return (a[0] + b[0], a[1] + b[1])


def rot90(a):
    return (-a[1], a[0])


# ----------------------------------------------------------------------------------------------
# The core.  Indices follow the first agent: 0,3,6,9 corner squares; 1,4,7,10 inner squares;
# 22,24 column squares; 15 centre of the plus; 12,16,14,18 arms of the plus.
# ----------------------------------------------------------------------------------------------
U_I = (I.q(7) + 3 * SQRT2).divint(2)
H = Fraction(1, 2)
CZ = ((I.q(5) + 3 * SQRT2).divint(4), (I.q(7) + 3 * SQRT2).divint(4))


def _pt(ax, bx, ay, by):
    """Point (ax + bx U, ay + by U) with rational ax, bx, ay, by."""
    return (I.q(ax) + bx * U_I, I.q(ay) + by * U_I)


REF = {
    0: _pt(H, 0, H, 0), 1: _pt(H, 0, 3 * H, 0),
    3: _pt(-3 * H, 1, H, 0), 4: _pt(-3 * H, 1, 3 * H, 0),
    6: _pt(H, 0, -H, 1), 7: _pt(H, 0, -3 * H, 1),
    9: _pt(-3 * H, 1, -H, 1), 10: _pt(-3 * H, 1, -3 * H, 1),
    22: _pt(-H, 1, 3 * H, 0), 24: _pt(-H, 1, -3 * H, 1),
    15: CZ,
    12: (CZ[0] - RT, CZ[1] - RT), 18: (CZ[0] + RT, CZ[1] + RT),
    14: (CZ[0] - RT, CZ[1] + RT), 16: (CZ[0] + RT, CZ[1] - RT),
}
ONE_I = I.q(1)
ZERO_I = I.q(0)
# slide direction of each sliding square; positive slides are those that occur in the family of
# optimal packings found by the first agent
SLIDE = {0: (ONE_I, ZERO_I), 3: (-ONE_I, ZERO_I), 6: (ONE_I, ZERO_I), 9: (-ONE_I, ZERO_I),
         22: (ZERO_I, ONE_I), 24: (ZERO_I, -ONE_I),
         12: (-RT, RT), 18: (RT, -RT), 14: (-RT, -RT), 16: (RT, RT)}
# corner: A corner square, B inner square, C column square, T arm, signs of the reflection that
# moves the container corner to the origin, and the outward direction n0 of the arm at phi = 0
CORNERS = {
    'SW': dict(A=0, B=1, C=None, T=12, sx=1, sy=1, n0=(-RT, -RT)),
    'SE': dict(A=3, B=4, C=22, T=16, sx=-1, sy=1, n0=(RT, -RT)),
    'NW': dict(A=6, B=7, C=None, T=14, sx=1, sy=-1, n0=(-RT, RT)),
    'NE': dict(A=9, B=10, C=24, T=18, sx=-1, sy=-1, n0=(RT, RT)),
}


def canon(v, sx, sy):
    return (v[0] if sx > 0 else -v[0], v[1] if sy > 0 else -v[1])


class Margins(object):
    """Collects the certified lower bounds of all quantities that must be positive."""

    def __init__(self):
        self.low = {}
        self.count = 0
        self.fail = []

    def need(self, key, val, where):
        self.count += 1
        lo = val.lo
        if key not in self.low or lo < self.low[key]:
            self.low[key] = lo
        if lo <= 0:
            self.fail.append((key, where, lo / ONE))


def subdivide(lo, hi, n):
    lo, hi = Fraction(lo), Fraction(hi)
    if lo == hi:
        return [(lo, hi)]
    return [(lo + (hi - lo) * k / n, lo + (hi - lo) * (k + 1) / n) for k in range(n)]


def _roles(v):
    """A tolerance is either one rational (all squares) or a dict by role A, B, C, T, Z."""
    if isinstance(v, dict):
        return {k: Fraction(v[k]) for k in 'ABCTZ'}
    return {k: Fraction(v) for k in 'ABCTZ'}


def check_instance(inst):
    """Verify (H0)-(H3) and (G) on N(T, rho, delta).  Returns a Margins object.

    Roles: A corner squares 0,3,6,9; B inner squares 1,4,7,10; C column squares 22,24;
    T arms 12,14,16,18; Z centre square 15.  rho[role] bounds the deviation of each centre
    coordinate from the slide family, delta[role] the deviation of the angle from its catalogue value.
    """
    rho = _roles(inst['rho'])
    dl = _roles(inst['delta'])
    mu = Fraction(inst['mu'])
    TA = [Fraction(x) for x in inst['slides']['A']]
    TC = [Fraction(x) for x in inst['slides']['C']]
    TT = [Fraction(x) for x in inst['slides']['T']]
    nA, nC, nT = inst['nA'], inst['nC'], inst['nT']
    M = Margins()
    # (H0): all angle ranges stay inside the domain where the formulas of the proof are valid:
    # every angle deviation is at most 3/8, so every difference of two is at most 3/4 < pi/4,
    # and every trigonometric argument below has absolute value at most 3/4 < 3/2.
    M.need('H0: 3/8 - max delta (so that |beta|, |gamma|, |alpha| < pi/4)',
           I.q(Fraction(3, 8) - max(dl.values())), 'global')
    M.need('H0: mu > 0 (all rho, delta >= 0 is asserted)', I.q(mu), 'global')
    assert min(rho.values()) >= 0 and min(dl.values()) >= 0
    box = {k: I.span(-rho[k], rho[k]) for k in rho}
    ang = {k: I.span(-dl[k], dl[k]) for k in dl}
    cs = {k: (icos(ang[k]), isin(ang[k])) for k in dl}
    half = I.q(H)

    def trav(d1, d2):
        """Lower bound of (cos g - |sin g|)/2 and enclosure of sin g for |g| <= d1 + d2."""
        g = I.span(-(d1 + d2), d1 + d2)
        cg, sg = icos(g), isin(g)
        return (cg - sg.abs()).divint(2), sg
    travBA, sinBA = trav(dl['B'], dl['A'])
    travBC, sinBC = trav(dl['B'], dl['C'])
    travZ, _ = trav(dl['Z'], 0)                   # (cos phi - |sin phi|)/2 for |phi| <= delta_Z
    travT, _ = trav(dl['T'], 0)                   # (cos psi - |sin psi|)/2 for |psi| <= delta_T
    tan_half = itan(I.span(0, dl['B'] / 2))       # tan(|beta'|/2) for |beta'| <= delta_B
    tan_half_max = I(tan_half.hi, tan_half.hi)
    cos_B, sin_B = cs['B']
    cos_A, sin_A = cs['A']
    cos_C, sin_C = cs['C']
    cos_T, sin_T = cs['T']
    cos_Z, sin_Z = cs['Z']

    for name, cd in sorted(CORNERS.items()):
        sx, sy = cd['sx'], cd['sy']
        east = cd['C'] is not None
        # ---- inner square B and its apex -----------------------------------------------------
        cB = (REF[cd['B']][0] + box['B'], REF[cd['B']][1] + box['B'])
        # canonical angle beta' = sx*sy*theta_B ranges over [-delta_B, delta_B]; the apex offset in
        # canonical coordinates is ((cos b - sin b)/2, (sin b + cos b)/2)
        qx = (cos_B - sin_B).divint(2)
        qy = (sin_B + cos_B).divint(2)
        q_real = (qx if sx > 0 else -qx, qy if sy > 0 else -qy)
        p = vadd(cB, q_real)
        # ---- (H1) diagonal line: through the apex, with the fixed direction of the catalogue diagonal
        # In original coordinates the line is p + R n0, where n0 = (-sx, -sy)/sqrt2 points from Z to
        # the corner, and t0 = rot90(n0).  In the frame of the corner, w0 = (1,1)/sqrt2 corresponds
        # to -n0, and for a vector v with frame coordinates (sx vx, sy vy):
        #     v_frame . w0perp = (-sx vx + sy vy)/sqrt2 = -(sx sy) (v . t0).
        n0 = cd['n0']
        t0 = rot90(n0)
        sgn = -(sx * sy)
        cZ = (REF[15][0] + box['Z'], REF[15][1] + box['Z'])
        wZ = vsub(p, cZ)
        wZn, wZt = dot(wZ, n0), dot(wZ, t0)
        aZ = wZt if sgn > 0 else -wZt                 # a = (p - z).w0perp in the frame of the corner
        where = '%s' % name
        M.need('H1a: a = (p - z).w0perp > 0  (line passes on the positive side of z)', aZ, where)
        M.need('H1a: (cos phi - |sin phi|)/2 - a  (line traverses Z)', travZ - aZ, where)
        # chord midpoint of Z: r_Z cos phi = (p - c_Z).n(phi) = (w.n0) cos phi + (w.t0) sin phi
        xi = wZn * cos_Z + wZt * sin_Z
        for (tl, th) in subdivide(TT[0], TT[1], nT):
            tt = I.span(tl, th)
            dT = SLIDE[cd['T']]
            cT = (REF[cd['T']][0] + tt * dT[0] + box['T'], REF[cd['T']][1] + tt * dT[1] + box['T'])
            wT = vsub(p, cT)
            wTn, wTt = dot(wT, n0), dot(wT, t0)
            where = '%s T-slide [%s, %s]' % (name, tl, th)
            M.need('H1b: (cos psi - |sin psi|)/2 - dist(c_T, line)  (line traverses T)',
                   travT - wTt.abs(), where)
            # chord midpoint of T: r_T cos psi = (p - c_T).n(psi) = (w.n0) cos psi + (w.t0) sin psi
            rT = wTn * cos_T + wTt * sin_T
            M.need('H1c: r_T cos psi  (apex before T)', rT, where)
            M.need('H1c: r_Z cos phi cos psi - r_T cos psi cos phi  (T before Z)',
                   xi * cos_T - rT * cos_Z, where)
        # ---- (H2) vertical line through A, for both choices of s -------------------------------
        cA_ref = REF[cd['A']]
        dA = SLIDE[cd['A']]
        s_choices = {}
        for (al_, ah_) in subdivide(TA[0], TA[1], nA):
            ta = I.span(al_, ah_)
            cA = (cA_ref[0] + ta * dA[0] + box['A'], cA_ref[1] + ta * dA[1] + box['A'])
            D = canon(vsub(cB, cA), sx, sy)
            s_plus = 1 - ah_ - mu
            s_minus = max(Fraction(0), -al_) + mu
            s_choices[(al_, ah_)] = (s_plus, s_minus)
            for tag, s in (('s+', s_plus), ('s-', s_minus)):
                where = '%s A-slide [%s, %s] %s=%s' % (name, al_, ah_, tag, s)
                M.need('H2: s in (0,1)', I.q(min(s, 1 - s)), where)
                # distance condition |D.e_B + 1/2 - s| < (cos g - |sin g|)/2, e_B = e(beta')
                lhs = D[0] * cos_B + D[1] * sin_B + I.q(H - s)
                M.need('H2a: (cos g - |sin g|)/2 - dist(c_A, line)  (line traverses A)',
                       travBA - lhs.abs(), where)
                # order: D.f_A + (1/2 - s) sin g > 0, f_A = f(beta'_A)
                M.need('H2b: order of A and B on the line',
                       -(D[0] * sin_A) + D[1] * cos_A + I.q(H - s) * sinBA, where)
        # ---- (H3) horizontal line through C (east corners), for both choices of s' ------------
        sp_choices = {}
        if east:
            cC_ref = REF[cd['C']]
            dC = SLIDE[cd['C']]
            for (cl_, ch_) in subdivide(TC[0], TC[1], nC):
                tc = I.span(cl_, ch_)
                cC = (cC_ref[0] + tc * dC[0] + box['C'], cC_ref[1] + tc * dC[1] + box['C'])
                D = canon(vsub(cB, cC), sx, sy)
                sp_plus = max(Fraction(0), -cl_) + mu
                sp_minus = 1 - ch_ - mu
                sp_choices[(cl_, ch_)] = (sp_plus, sp_minus)
                for tag, s in (("s'+", sp_plus), ("s'-", sp_minus)):
                    where = '%s C-slide [%s, %s] %s=%s' % (name, cl_, ch_, tag, s)
                    M.need("H3: s' in (0,1)", I.q(min(s, 1 - s)), where)
                    lhs = -(D[0] * sin_B) + D[1] * cos_B + I.q(H - s)
                    M.need('H3a: (cos g - |sin g|)/2 - dist(c_C, line)  (line traverses C)',
                           travBC - lhs.abs(), where)
                    M.need('H3b: order of C and B on the line',
                           D[0] * cos_C + D[1] * sin_C - I.q(H - s) * sinBC, where)
        else:
            sp_choices[None] = (Fraction(0), Fraction(1))
        # ---- (G) gain condition, for both signs of beta' ---------------------------------------
        m = 2 if east else 1
        rhs = (m + 2) * tan_half_max
        for ka, (s_plus, s_minus) in s_choices.items():
            for kc, (sp_plus, sp_minus) in sp_choices.items():
                where = '%s A-slide %s C-slide %s' % (name, ka, kc)
                M.need("G+: (s+ - s'+) - (m + 2) tan(delta_B/2)", I.q(s_plus - sp_plus) - rhs, where)
                M.need("G-: (s'- - s-) - (m + 2) tan(delta_B/2)", I.q(sp_minus - s_minus) - rhs, where)
    return M


# ----------------------------------------------------------------------------------------------
# Exact arithmetic over Q(sqrt 2): the catalogue position attains equality everywhere.
# ----------------------------------------------------------------------------------------------
class Q2(object):
    """a + b sqrt 2 with rational a, b."""
    __slots__ = ('a', 'b')

    def __init__(self, a, b=0):
        self.a = Fraction(a)
        self.b = Fraction(b)

    def __add__(self, o):
        o = _q2(o)
        return Q2(self.a + o.a, self.b + o.b)

    __radd__ = __add__

    def __neg__(self):
        return Q2(-self.a, -self.b)

    def __sub__(self, o):
        o = _q2(o)
        return Q2(self.a - o.a, self.b - o.b)

    def __rsub__(self, o):
        return _q2(o) - self

    def __mul__(self, o):
        o = _q2(o)
        return Q2(self.a * o.a + 2 * self.b * o.b, self.a * o.b + self.b * o.a)

    __rmul__ = __mul__

    def sign(self):
        a, b = self.a, self.b
        if b == 0:
            return (a > 0) - (a < 0)
        if a == 0:
            return (b > 0) - (b < 0)
        if a > 0 and b > 0:
            return 1
        if a < 0 and b < 0:
            return -1
        # opposite signs: compare a^2 with 2 b^2
        d = a * a - 2 * b * b
        sd = (d > 0) - (d < 0)
        return sd if a > 0 else -sd

    def __eq__(self, o):
        o = _q2(o)
        return self.a == o.a and self.b == o.b

    def __repr__(self):
        return '%s + %s*sqrt2' % (self.a, self.b)


def _q2(x):
    return x if isinstance(x, Q2) else Q2(x)


def exact_reference_checks():
    """Equality case: at the catalogue position every inequality of the proof is an equality."""
    r2 = Q2(0, 1)
    rt = Q2(0, Fraction(1, 2))                      # 1/sqrt2
    Uq = Q2(Fraction(7, 2), Fraction(3, 2))
    cz = (Q2(Fraction(5, 4), Fraction(3, 4)), Q2(Fraction(7, 4), Fraction(3, 4)))
    ref = {
        0: (Q2(H), Q2(H)), 1: (Q2(H), Q2(3 * H)),
        3: (Uq - 3 * H, Q2(H)), 4: (Uq - 3 * H, Q2(3 * H)),
        6: (Q2(H), Uq - H), 7: (Q2(H), Uq - 3 * H),
        9: (Uq - 3 * H, Uq - H), 10: (Uq - 3 * H, Uq - 3 * H),
        22: (Uq - H, Q2(3 * H)), 24: (Uq - H, Uq - 3 * H),
        15: cz, 12: (cz[0] - rt, cz[1] - rt), 18: (cz[0] + rt, cz[1] + rt),
        14: (cz[0] - rt, cz[1] + rt), 16: (cz[0] + rt, cz[1] - rt),
    }
    ok = True
    lines = []
    corners = {'SW': (0, 1, None, 12, 1, 1, (-rt, -rt)), 'SE': (3, 4, 22, 16, -1, 1, (rt, -rt)),
               'NW': (6, 7, None, 14, 1, -1, (-rt, rt)), 'NE': (9, 10, 24, 18, -1, -1, (rt, rt))}
    xi_tot = {}
    for name, (A, B, C, T, sx, sy, n0) in sorted(corners.items()):
        cB = ref[B]
        p = (cB[0] + sx * H, cB[1] + sy * H)                      # apex of the inner square
        # canonical coordinates of the apex: (1, 2) at west corners, (2, 2) at east corners
        Xc = p[0] if sx > 0 else Uq - p[0]
        Yc = p[1] if sy > 0 else Uq - p[1]
        m = 2 if C is not None else 1
        e1 = (Xc == Q2(m)) and (Yc == Q2(2))
        t0 = (-n0[1], n0[0])
        wz = (p[0] - cz[0], p[1] - cz[1])
        xi = wz[0] * n0[0] + wz[1] * n0[1]
        t = wz[0] * t0[0] + wz[1] * t0[1]
        wt = (p[0] - ref[T][0], p[1] - ref[T][1])
        tT = wt[0] * t0[0] + wt[1] * t0[1]
        rT = wt[0] * n0[0] + wt[1] * n0[1]
        e2 = (xi == Q2(3 * H))                                    # (z - p).w0 = sec 0 + (sec 0)/2
        # signed distances in the frame of the corner: a = (p - z).w0perp = -(sx sy) (p - z).t0
        a = t if (sx * sy) < 0 else -t
        aT = tT if (sx * sy) < 0 else -tT
        e3 = (a == Q2(0, Fraction(1, 4))) and (aT == a) and (rT == Q2(H))
        slack = Q2(H) - a                                         # 1/2 - sqrt2/4 > 0
        e4 = slack.sign() > 0 and a.sign() > 0 and slack == Q2(H, -Fraction(1, 4))
        ok = ok and e1 and e2 and e3 and e4
        xi_tot[name] = xi
        lines.append('  corner %s: apex at (%d, 2) in the corner frame: %s; (z - p).w0 = 3/2: %s; '
                     'a = (p - z).w0perp = +sqrt2/4 for Z and for the arm, (p - c_T).n = 1/2: %s; '
                     '0 < a and 1/2 - a = (2 - sqrt2)/4 > 0: %s' % (name, m, e1, e2, e3, e4))
    # the two diagonal sums are 3, and U sqrt2 = 3 + 7/sqrt2, i.e. U sqrt2 = 3 + (7/2) sqrt2
    e5 = (xi_tot['SW'] + xi_tot['NE'] == Q2(3)) and (xi_tot['NW'] + xi_tot['SE'] == Q2(3))
    e6 = (Uq * r2 == Q2(3) + Fraction(7, 2) * r2)
    ok = ok and e5 and e6
    lines.append('  (z-p).w0 summed over SW, NE and over SE, NW equals 3: %s;  U sqrt2 = 3 + (7/2) sqrt2: %s' % (e5, e6))
    # the 14 pair contacts and the 8 wall contacts have gap exactly 0 at the catalogue position
    def gap_axis(i, j, axis, sign):
        # aligned squares: gap along a coordinate axis
        d = ref[j][axis] - ref[i][axis]
        return (d if sign > 0 else -d) - 1
    aligned = [(0, 1, 1, 1), (3, 4, 1, 1), (7, 6, 1, 1), (10, 9, 1, 1), (4, 22, 0, 1), (10, 24, 0, 1)]
    e7 = all(gap_axis(i, j, ax, sg) == Q2(0) for i, j, ax, sg in aligned)
    arms = [(12, (-rt, -rt)), (18, (rt, rt)), (14, (-rt, rt)), (16, (rt, -rt))]
    e8 = all(((ref[T][0] - cz[0]) * n[0] + (ref[T][1] - cz[1]) * n[1]) == Q2(1) and
             ((ref[T][0] - cz[0]) * (-n[1]) + (ref[T][1] - cz[1]) * n[0]) == Q2(0) for T, n in arms)
    walls = [ref[1][0] - H, ref[7][0] - H, ref[0][1] - H, ref[3][1] - H,
             Uq - ref[6][1] - H, Uq - ref[9][1] - H, Uq - ref[22][0] - H, Uq - ref[24][0] - H]
    e9 = all(w == Q2(0) for w in walls)
    ok = ok and e7 and e8 and e9
    lines.append('  six aligned flush pairs have gap 0: %s; four arms are flush with Z, centred on its edges: %s; '
                 'eight wall contacts have gap 0: %s' % (e7, e8, e9))
    return ok, lines


def self_test():
    """Checks of the interval arithmetic against exact values."""
    ok = True
    # sin^2 + cos^2 = 1 and known rational bounds
    for x in (Fraction(0), Fraction(1, 7), Fraction(-3, 4), Fraction(3, 2), Fraction(-3, 2), Fraction(1, 1000)):
        s, c = _sincos_point(I.q(x).lo)
        one = s * s + c * c
        ok = ok and one.lo <= ONE <= one.hi and (one.hi - one.lo) < (1 << (P - 80))
    # sin(1/2) in (0.479425538604, 0.479425538605), cos(1/2) in (0.877582561890, 0.877582561891)
    s, c = _sincos_point(I.q(Fraction(1, 2)).lo)
    ok = ok and Fraction(479425538604, 10**12) < Fraction(s.lo, ONE) and Fraction(s.hi, ONE) < Fraction(479425538605, 10**12)
    ok = ok and Fraction(877582561890, 10**12) < Fraction(c.lo, ONE) and Fraction(c.hi, ONE) < Fraction(877582561891, 10**12)
    # sqrt 2 and division
    two = SQRT2 * SQRT2
    ok = ok and two.lo <= 2 * ONE <= two.hi
    third = I.q(1) / I.q(3)
    ok = ok and third.lo * 3 <= ONE <= third.hi * 3
    # interval cos on an interval containing 0, and monotonicity of sin
    c = icos(I.span(Fraction(-1, 10), Fraction(1, 5)))
    ok = ok and c.hi == ONE and c.lo < icos(I.q(Fraction(1, 5))).hi
    return ok


def _show(v):
    if isinstance(v, dict):
        return '{' + ', '.join('%s: %s' % (k, v[k]) for k in 'ABCTZ') + '}'
    return str(v)


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else 'region_certificate.json'
    t0 = time.time()
    print('verify_lemma.py: exact verifier for the Core Lemma, precision 2^-%d' % P)
    st = self_test()
    print('self-test of the interval arithmetic: %s' % ('passed' if st else 'FAILED'))
    okx, lines = exact_reference_checks()
    print('exact checks over Q(sqrt 2) at the catalogue position (equality case of Theorem 1): %s'
          % ('passed' if okx else 'FAILED'))
    for ln in lines:
        print(ln)
    all_ok = st and okx
    with open(path) as fh:
        cert = json.load(fh)
    print('certificate file: %s, %d instances' % (path, len(cert['instances'])))
    for inst in cert['instances']:
        t1 = time.time()
        M = check_instance(inst)
        ok = not M.fail
        all_ok = all_ok and ok
        print('-' * 100)
        print('instance %s: rho = %s, delta = %s, slides A in [%s, %s], C in [%s, %s], T in [%s, %s]'
              % (inst['name'], _show(inst['rho']), _show(inst['delta']), inst['slides']['A'][0], inst['slides']['A'][1],
                 inst['slides']['C'][0], inst['slides']['C'][1], inst['slides']['T'][0], inst['slides']['T'][1]))
        print('  subdivision: nA = %d, nC = %d, nT = %d, mu = %s; %d inequalities checked in %.1f s'
              % (inst['nA'], inst['nC'], inst['nT'], inst['mu'], M.count, time.time() - t1))
        for key in sorted(M.low):
            print('  %-78s certified lower bound %+.6f' % (key, M.low[key] / ONE))
        if ok:
            print('  RESULT: all hypotheses of Theorem 1 hold on N(T, rho, delta).  VERIFIED')
        else:
            print('  RESULT: FAILED, %d inequalities not certified; first: %s' % (len(M.fail), M.fail[0]))
    print('=' * 100)
    print('overall: %s   (%.1f s)' % ('ALL VERIFIED' if all_ok else 'SOME CHECK FAILED', time.time() - t0))
    return 0 if all_ok else 1


if __name__ == '__main__':
    sys.exit(main())
