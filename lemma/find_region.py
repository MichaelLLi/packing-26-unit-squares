"""Search for explicit regions N(T, rho, delta) on which the hypotheses of the Core Lemma hold.

This is the code that FINDS the regions.  It works in floating point with a naive interval class
(no directed rounding) and proves nothing.  Its output, region_certificate.json, lists the
instances (slide ranges T, tolerances rho and delta by role, subdivision, margin mu).  The exact
program verify_lemma.py re-derives every inequality for these instances with outward-rounded
integer arithmetic and does not import this file.

Roles: A corner squares 0,3,6,9; B inner squares 1,4,7,10; C column squares 22,24;
T arms 12,14,16,18; Z centre square 15.

usage: python find_region.py
"""
import json
import math
from fractions import Fraction

SQ2 = math.sqrt(2.0)
R = 1 / SQ2
U = (7 + 3 * SQ2) / 2


class F(object):
    __slots__ = ('lo', 'hi')

    def __init__(self, lo, hi=None):
        self.lo = lo
        self.hi = lo if hi is None else hi

    def __add__(self, o):
        o = _f(o)
        return F(self.lo + o.lo, self.hi + o.hi)
    __radd__ = __add__

    def __neg__(self):
        return F(-self.hi, -self.lo)

    def __sub__(self, o):
        o = _f(o)
        return F(self.lo - o.hi, self.hi - o.lo)

    def __rsub__(self, o):
        return _f(o) - self

    def __mul__(self, o):
        o = _f(o)
        c = (self.lo * o.lo, self.lo * o.hi, self.hi * o.lo, self.hi * o.hi)
        return F(min(c), max(c))
    __rmul__ = __mul__

    def abs(self):
        if self.lo >= 0:
            return F(self.lo, self.hi)
        if self.hi <= 0:
            return F(-self.hi, -self.lo)
        return F(0.0, max(-self.lo, self.hi))


def _f(x):
    return x if isinstance(x, F) else F(float(x))


def fsin(a):
    return F(math.sin(a.lo), math.sin(a.hi))


def fcos(a):
    if a.lo >= 0:
        return F(math.cos(a.hi), math.cos(a.lo))
    if a.hi <= 0:
        return F(math.cos(a.lo), math.cos(a.hi))
    return F(min(math.cos(a.lo), math.cos(a.hi)), 1.0)


CZ = (5 / 4 + 3 * SQ2 / 4, 7 / 4 + 3 * SQ2 / 4)
REF = {0: (0.5, 0.5), 1: (0.5, 1.5), 3: (U - 1.5, 0.5), 4: (U - 1.5, 1.5), 6: (0.5, U - 0.5), 7: (0.5, U - 1.5),
       9: (U - 1.5, U - 0.5), 10: (U - 1.5, U - 1.5), 22: (U - 0.5, 1.5), 24: (U - 0.5, U - 1.5), 15: CZ,
       12: (CZ[0] - R, CZ[1] - R), 18: (CZ[0] + R, CZ[1] + R), 14: (CZ[0] - R, CZ[1] + R), 16: (CZ[0] + R, CZ[1] - R)}
SLIDE = {0: (1, 0), 3: (-1, 0), 6: (1, 0), 9: (-1, 0), 22: (0, 1), 24: (0, -1),
         12: (-R, R), 18: (R, -R), 14: (-R, -R), 16: (R, R)}
CORNERS = {'SW': (0, 1, None, 12, 1, 1, (-R, -R)), 'SE': (3, 4, 22, 16, -1, 1, (R, -R)),
           'NW': (6, 7, None, 14, 1, -1, (-R, R)), 'NE': (9, 10, 24, 18, -1, -1, (R, R))}


def sub(lo, hi, n):
    if lo == hi:
        return [(lo, hi)]
    return [(lo + (hi - lo) * k / n, lo + (hi - lo) * (k + 1) / n) for k in range(n)]


def min_margin(rho, dl, mu, TA, TC, TT, nA, nC, nT):
    """Smallest (floating-point) lower bound over all inequalities; rho, dl are dicts by role."""
    worst = min(3 / 8 - max(dl.values()), mu)
    box = {k: F(-rho[k], rho[k]) for k in rho}
    ang = {k: F(-dl[k], dl[k]) for k in dl}
    cs = {k: (fcos(ang[k]), fsin(ang[k])) for k in dl}

    def trav(d1, d2):
        g = F(-(d1 + d2), d1 + d2)
        return (fcos(g) - fsin(g).abs()) * 0.5, fsin(g)
    travBA, sinBA = trav(dl['B'], dl['A'])
    travBC, sinBC = trav(dl['B'], dl['C'])
    travZ, _ = trav(dl['Z'], 0.0)
    travT, _ = trav(dl['T'], 0.0)
    th = math.tan(dl['B'] / 2)
    cB_, sB_ = cs['B']
    cA_, sA_ = cs['A']
    cC_, sC_ = cs['C']
    cT_, sT_ = cs['T']
    cZ_, sZ_ = cs['Z']
    for name, (A, B, C, T, sx, sy, n0) in CORNERS.items():
        cB = (REF[B][0] + box['B'], REF[B][1] + box['B'])
        qx = (cB_ - sB_) * 0.5
        qy = (sB_ + cB_) * 0.5
        p = (cB[0] + (qx if sx > 0 else -qx), cB[1] + (qy if sy > 0 else -qy))
        t0 = (-n0[1], n0[0])
        cZ = (REF[15][0] + box['Z'], REF[15][1] + box['Z'])
        wZ = (p[0] - cZ[0], p[1] - cZ[1])
        wZn = wZ[0] * n0[0] + wZ[1] * n0[1]
        wZt = wZ[0] * t0[0] + wZ[1] * t0[1]
        # diagonal line with the fixed catalogue direction: a = -(sx sy) (p - z).t0 in the corner frame
        aZ = wZt if (sx * sy) < 0 else -wZt
        xi = wZn * cZ_ + wZt * sZ_
        worst = min(worst, aZ.lo, (travZ - aZ).lo)
        for tl, th_ in sub(TT[0], TT[1], nT):
            tt = F(tl, th_)
            d = SLIDE[T]
            cT = (REF[T][0] + tt * d[0] + box['T'], REF[T][1] + tt * d[1] + box['T'])
            wT = (p[0] - cT[0], p[1] - cT[1])
            wTn = wT[0] * n0[0] + wT[1] * n0[1]
            wTt = wT[0] * t0[0] + wT[1] * t0[1]
            rT = wTn * cT_ + wTt * sT_
            worst = min(worst, (travT - wTt.abs()).lo, rT.lo, (xi * cT_ - rT * cZ_).lo)
        s_ch = {}
        for al_, ah_ in sub(TA[0], TA[1], nA):
            ta = F(al_, ah_)
            d = SLIDE[A]
            cA = (REF[A][0] + ta * d[0] + box['A'], REF[A][1] + ta * d[1] + box['A'])
            D = ((cB[0] - cA[0]) * sx, (cB[1] - cA[1]) * sy)
            sp, sm = 1 - ah_ - mu, max(0.0, -al_) + mu
            s_ch[(al_, ah_)] = (sp, sm)
            for s in (sp, sm):
                lhs = D[0] * cB_ + D[1] * sB_ + (0.5 - s)
                worst = min(worst, s, 1 - s, (travBA - lhs.abs()).lo,
                            (-(D[0] * sA_) + D[1] * cA_ + (0.5 - s) * sinBA).lo)
        sp_ch = {}
        if C is not None:
            for cl_, ch_ in sub(TC[0], TC[1], nC):
                tc = F(cl_, ch_)
                d = SLIDE[C]
                cC = (REF[C][0] + tc * d[0] + box['C'], REF[C][1] + tc * d[1] + box['C'])
                D = ((cB[0] - cC[0]) * sx, (cB[1] - cC[1]) * sy)
                sp, sm = max(0.0, -cl_) + mu, 1 - ch_ - mu
                sp_ch[(cl_, ch_)] = (sp, sm)
                for s in (sp, sm):
                    lhs = -(D[0] * sB_) + D[1] * cB_ + (0.5 - s)
                    worst = min(worst, s, 1 - s, (travBC - lhs.abs()).lo,
                                (D[0] * cC_ + D[1] * sC_ - (0.5 - s) * sinBC).lo)
        else:
            sp_ch[None] = (0.0, 1.0)
        m = 2 if C is not None else 1
        rhs = (m + 2) * th
        for (sp, sm) in s_ch.values():
            for (pp, pm) in sp_ch.values():
                worst = min(worst, sp - pp - rhs, pm - sm - rhs)
    return worst


def best_mu(rho, dl, T, n):
    best = (-1e9, None)
    for k in range(1, 60):
        mu = 0.005 * k
        w = min_margin(rho, dl, mu, T['A'], T['C'], T['T'], *n)
        if w > best[0]:
            best = (w, mu)
    return best


ROLES = 'ABCTZ'


def scaled(shape_rho, shape_dl, x):
    return ({k: shape_rho[k] * x if shape_rho[k] >= 0 else -shape_rho[k] for k in ROLES},
            {k: shape_dl[k] * x if shape_dl[k] >= 0 else -shape_dl[k] for k in ROLES})


def max_scale(shape_rho, shape_dl, T, n):
    """Largest x on the grid 1/2000 with a positive margin.  A positive shape entry is multiplied
    by x; a negative entry -v means the fixed value v."""
    lo, hi = 0, 400
    while hi - lo > 1:
        mid = (lo + hi) // 2
        rho, dl = scaled(shape_rho, shape_dl, mid / 2000)
        w, mu = best_mu(rho, dl, T, n)
        if w > 2e-4:
            lo = mid
        else:
            hi = mid
    return lo / 2000


def frac(x, den=2000):
    return str(Fraction(round(x * den), den))


if __name__ == '__main__':
    n = (16, 32, 16)
    Tref = dict(A=(0.0, 0.0), C=(0.0, 0.0), T=(0.0, 0.0))
    Tfam = dict(A=(0.0, 0.3), C=(0.0, 0.63), T=(0.0, 0.21))
    Twide = dict(A=(-0.05, 0.5), C=(-0.05, 0.7), T=(-0.05, 0.6))
    insts = []
    one = {k: 1.0 for k in ROLES}

    def add(name, T, shape_rho, shape_dl, n=n):
        x = max_scale(shape_rho, shape_dl, T, n)
        if x == 0:
            print('%-28s no positive scale found' % name)
            return
        rho, dl = scaled(shape_rho, shape_dl, x)
        w, mu = best_mu(rho, dl, T, n)
        print('%-28s rho %s  delta %s  mu = %.3f  float margin %.5f'
              % (name, {k: round(v, 4) for k, v in rho.items()}, {k: round(v, 4) for k, v in dl.items()}, mu, w),
              flush=True)
        insts.append(dict(name=name, rho={k: frac(rho[k], 4000) for k in ROLES},
                          delta={k: frac(dl[k], 4000) for k in ROLES}, mu=frac(mu, 1000),
                          slides=dict(A=[frac(T['A'][0], 100), frac(T['A'][1], 100)],
                                      C=[frac(T['C'][0], 100), frac(T['C'][1], 100)],
                                      T=[frac(T['T'][0], 100), frac(T['T'][1], 100)]),
                          nA=n[0], nC=n[1], nT=n[2]))

    fixed = lambda v: {k: -v for k in ROLES}
    # isotropic: the same tolerance for every centre coordinate and every angle
    add('reference_isotropic', Tref, one, one)
    add('family_isotropic', Tfam, one, one)
    add('wide_isotropic', Twide, one, one)
    # prescribed rho, largest delta
    add('family_rho_0.040', Tfam, fixed(0.040), one)
    add('family_rho_0.010', Tfam, fixed(0.010), one)
    add('family_rho_0.001', Tfam, fixed(0.001), one)
    # prescribed delta, largest rho
    add('family_delta_0.010', Tfam, one, fixed(0.010))
    add('family_delta_0.001', Tfam, one, fixed(0.001))
    # tight tolerance on the five rigid squares (B and Z), largest common tolerance on the sliding ones
    for v in (0.010, 0.005, 0.001):
        sr = {'A': 1.0, 'C': 1.0, 'T': 1.0, 'B': -v, 'Z': -v}
        add('family_rigid_%.3f' % v, Tfam, sr, sr)
    with open('region_certificate.json', 'w') as fh:
        json.dump(dict(note='instances found by find_region.py (floating point); to be verified by verify_lemma.py',
                       instances=insts), fh, indent=1)
    print('wrote region_certificate.json with', len(insts), 'instances')
