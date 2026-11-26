"""d2_leaf.py -- reviewer d1's independent verifier of containment leaves.

Statement verified.  Given, for each core square (role) used by a corner k and a group g,
a set  D = polygon x (union of angle intervals)  in BOARD coordinates, and a pattern
(board symmetry h = (sw, fx, fy), board side L0), the program proves that the hypotheses
of Theorem 1 of LEMMA.md,
    group 1:  (H1a), (H1b), (H1c)
    group 2:  there are s, s' with (H2a), (H2b), (H3a), (H3b) [east], (G)
hold for every choice of poses in the product of the sets D, after the symmetry h.

Method.  The margins are taken from d1_geom.corner_quantities (the formulas of my
Theorem 2 verifier, written from LEMMA.md Sections 1 and 3), evaluated with a number
type that keeps every quantity as an AFFINE FORM in the centre coordinates with
coefficients that are arb balls depending on the angles.  For fixed angles each margin
is affine in the centres (|x| < w is split into w - x > 0 and w + x > 0), so its minimum
over a product of convex polygons is attained at vertices; the lower bound used is
    lower(constant part) + sum over tiles of min over vertices of lower(coefficient . (v - m)),
with m the centroid of the polygon (exact rationals).  A branch and bound over the angle
intervals makes the bound positive or stops.  sin and cos of an angle interval are
enclosed from the end points (monotonicity), in arb at 128 bits; every lower bound is
rounded down when converted to a double, and sums of doubles use math.fsum rounded down.

Group 2.  On each angle sub-box where beta has one sign the program computes the interval
of constant s allowed by (H2a) and of s' allowed by (H3a), picks rational s, s' (multiples
of 2^-30) that leave equal room in (H2a), (H3a) and (G), and then verifies (H2a), (H2b),
(H3a), (H3b), 0 < s < 1, 0 < s' < 1 (east) and  |s - s'| - (m+2) tan(|beta|max / 2) > 0
with the sign of s - s' equal to the sign of beta.  s and s' may differ between sub-boxes;
Theorem 1 only needs them to exist for each configuration.
"""
import math
import heapq
import itertools
from fractions import Fraction as Fr

import flint
from flint import arb, fmpq

import d1_geom as G

flint.ctx.prec = 128
HALF_PI = arb.pi() / 2
QUARTER_PI = arb.pi() / 4
UNIT = arb(0, 1)                     # the ball [0 +- 1]


def q2arb(q):
    q = Fr(q)
    return arb(fmpq(q.numerator, q.denominator))


def lo_f(x):
    """a double that is <= every point of the ball x"""
    l = x.lower()
    v = float(l.mid() - l.rad())
    return math.nextafter(v - 1e-300 - 4e-16 * abs(v), -math.inf)


def hi_f(x):
    u = x.upper()
    v = float(u.mid() + u.rad())
    return math.nextafter(v + 1e-300 + 4e-16 * abs(v), math.inf)


def hull(a, b):
    """ball containing the interval [a, b] (a, b balls with a <= b)"""
    m = (a + b) / 2
    r = (b - a) / 2
    return m + (abs(r) + 0) * UNIT


# ----------------------------------------------------------------------------
# affine forms with arb coefficients
# ----------------------------------------------------------------------------
class AbsForm:
    __slots__ = ('x',)

    def __init__(self, x):
        self.x = x


class Pair:
    """two forms that must both be positive: w - x and w + x"""
    __slots__ = ('a', 'b')

    def __init__(self, a, b):
        self.a, self.b = a, b


class Aff:
    __slots__ = ('k', 'c')

    def __init__(self, k, c=None):
        self.k = k
        self.c = c if c is not None else {}

    @staticmethod
    def co(o):
        if isinstance(o, Aff):
            return o
        if isinstance(o, (int, Fr)):
            return Aff(q2arb(o))
        if isinstance(o, arb):
            return Aff(o)
        raise TypeError(type(o))

    def is_const(self):
        return not self.c

    def __neg__(self):
        return Aff(-self.k, {v: -a for v, a in self.c.items()})

    def __add__(self, o):
        o = Aff.co(o)
        c = dict(self.c)
        for v, a in o.c.items():
            c[v] = c[v] + a if v in c else a
        return Aff(self.k + o.k, c)

    __radd__ = __add__

    def __sub__(self, o):
        if isinstance(o, AbsForm):
            return Pair(self - o.x, self + o.x)
        o = Aff.co(o)
        c = dict(self.c)
        for v, a in o.c.items():
            c[v] = c[v] - a if v in c else -a
        return Aff(self.k - o.k, c)

    def __rsub__(self, o):
        return Aff.co(o) - self

    def __mul__(self, o):
        o = Aff.co(o)
        if o.is_const():
            return Aff(self.k * o.k, {v: a * o.k for v, a in self.c.items()})
        if self.is_const():
            return Aff(self.k * o.k, {v: a * self.k for v, a in o.c.items()})
        raise ValueError('product of two non-constant affine forms')

    __rmul__ = __mul__

    def __truediv__(self, o):
        o = Aff.co(o)
        if not o.is_const():
            raise ValueError('division by a non-constant affine form')
        return Aff(self.k / o.k, {v: a / o.k for v, a in self.c.items()})

    def __rtruediv__(self, o):
        return Aff.co(o) / self


def _range_ball(x):
    """lower and upper end of a ball as balls of (nearly) zero radius"""
    return x.lower(), x.upper()


class AffCtx:
    """number context for d1_geom.corner_quantities: every number is an Aff"""
    name = 'aff'

    def __init__(self):
        self.sqrt2 = Aff(arb(2).sqrt())
        self.pi = Aff(arb.pi())

    def const(self, q):
        return Aff(q2arb(q))

    def sin(self, x):
        assert x.is_const()
        a, b = _range_ball(x.k)
        if (a > -HALF_PI) and (b < HALF_PI):          # increasing
            return Aff(hull(a.sin(), b.sin()))
        return Aff(x.k.sin())

    def cos(self, x):
        assert x.is_const()
        a, b = _range_ball(x.k)
        if (a > -HALF_PI) and (b < arb.pi()):
            if a >= 0:                                 # decreasing on [0, pi]
                return Aff(hull(b.cos(), a.cos()))
            if b <= 0:                                 # increasing on [-pi/2, 0]
                return Aff(hull(a.cos(), b.cos()))
            if b < HALF_PI:
                ca, cb = a.cos(), b.cos()
                lo = ca if ca < cb else (cb if cb < ca else ca.union(cb).lower())
                return Aff(hull(lo, arb(1)))
        return Aff(x.k.cos())

    def absv(self, x):
        if x.is_const():
            a, b = _range_ball(x.k)
            if a >= 0:
                return Aff(x.k)
            if b <= 0:
                return Aff(-x.k)
            m = (-a).union(b).upper()
            return Aff(hull(arb(0), m))
        return AbsForm(x)


ACTX = AffCtx()


# ----------------------------------------------------------------------------
# angle intervals
# ----------------------------------------------------------------------------
class AEnd:
    """end point of a deviation interval, exact:
         kind 'rad' : the rational number val (radians)
         kind 't'   : 2 arctan(val) + shift,  shift in {0: 0, 1: -pi/2, 2: -pi/4}"""
    __slots__ = ('kind', 'val', 'shift')

    def __init__(self, kind, val, shift=0):
        self.kind, self.val, self.shift = kind, Fr(val), shift

    def arb(self):
        if self.kind == 'rad':
            return q2arb(self.val)
        x = 2 * q2arb(self.val).atan()
        if self.shift == 1:
            x = x - HALF_PI
        elif self.shift == 2:
            x = x - QUARTER_PI
        return x

    def mid(self, other):
        assert self.kind == other.kind and self.shift == other.shift
        return AEnd(self.kind, (self.val + other.val) / 2, self.shift)

    def key(self):
        return (self.kind, self.val, self.shift)


def dev_sign(iv):
    """+1 if the interval lies in [0, inf), -1 if in (-inf, 0], 0 otherwise (exact)"""
    lo, hi = iv
    if lo.kind == 'rad':
        if lo.val >= 0:
            return 1
        if hi.val <= 0:
            return -1
        return 0
    if lo.shift == 0 and hi.shift == 0:
        return 1                      # 2 arctan(t) >= 0 for t >= 0
    if lo.shift == 1 and hi.shift == 1 and hi.val <= 1:
        return -1                     # 2 arctan(t) - pi/2 <= 0 for t <= 1
    return 0


def dev_ball(iv):
    return hull(iv[0].arb(), iv[1].arb())


def iv_width(iv):
    return float((iv[1].arb() - iv[0].arb()).mid())


# ----------------------------------------------------------------------------
# domains
# ----------------------------------------------------------------------------
class TileDom:
    """polygon (exact rational vertices, board coordinates) and a list of deviation
    intervals (board frame, deviation from the catalogue angle of the role)"""

    def __init__(self, verts, devs):
        self.verts = [(Fr(x), Fr(y)) for x, y in verts]
        n = len(self.verts)
        self.m = (sum(v[0] for v in self.verts) / n, sum(v[1] for v in self.verts) / n)
        self.dv = [(q2arb(v[0] - self.m[0]), q2arb(v[1] - self.m[1])) for v in self.verts]
        self.devs = devs


def rect(xlo, xhi, ylo, yhi):
    return [(xlo, ylo), (xhi, ylo), (xhi, yhi), (xlo, yhi)]


def clip_halfplane(poly, a, b, c):
    """keep the part of the convex polygon with a x + b y <= c (exact)"""
    out = []
    n = len(poly)
    for i in range(n):
        p, q = poly[i], poly[(i + 1) % n]
        fp = a * p[0] + b * p[1] - c
        fq = a * q[0] + b * q[1] - c
        if fp <= 0:
            out.append(p)
        if (fp < 0 and fq > 0) or (fp > 0 and fq < 0):
            t = fp / (fp - fq)
            out.append((p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])))
    # remove repeated points
    res = []
    for p in out:
        if not res or p != res[-1]:
            res.append(p)
    if len(res) > 1 and res[0] == res[-1]:
        res.pop()
    return res


def octagon(q):
    """q = (q0..q7): maxima of x, -x, y, -y, x+y, -x-y, -x+y, x-y.  Returns the vertices
    of {x <= q0, -x <= q1, y <= q2, -y <= q3, x+y <= q4, -x-y <= q5, -x+y <= q6, x-y <= q7}"""
    q = [Fr(v) for v in q]
    poly = rect(-q[1], q[0], -q[3], q[2])
    for (a, b, c) in ((1, 1, q[4]), (-1, -1, q[5]), (-1, 1, q[6]), (1, -1, q[7])):
        poly = clip_halfplane(poly, Fr(a), Fr(b), c)
        if not poly:
            return []
    return poly


class Pattern:
    def __init__(self, sw, fx, fy, L0):
        self.sw, self.fx, self.fy = int(sw), int(fx), int(fy)
        self.L0 = Fr(L0)
        self.asign = -1 if (self.sw + self.fx + self.fy) % 2 else 1


def poses_for(pattern, doms, dev_boxes, roles):
    """catalogue poses (Aff centre coordinates, Aff constant deviation) of the given
    roles.  The centre variables are the board deviations from the polygon centroid."""
    poses = {}
    L0 = Aff(q2arb(pattern.L0))
    for r in roles:
        d = doms[r]
        x = Aff(q2arb(d.m[0]), {(r, 0): arb(1)})
        y = Aff(q2arb(d.m[1]), {(r, 1): arb(1)})
        if pattern.sw:
            x, y = y, x
        if pattern.fx:
            x = L0 - x
        if pattern.fy:
            y = L0 - y
        dev = dev_ball(dev_boxes[r])
        if pattern.asign < 0:
            dev = -dev
        poses[r] = (x, y, Aff(dev))
    return poses, L0


def form_lb(F, doms, s_vals=None):
    """rigorous lower bound of the affine form F over the product of the polygons"""
    k = F.k
    parts = []
    by_tile = {}
    for v, a in F.c.items():
        if isinstance(v, str):                 # parameter s or s'
            if s_vals is None or v not in s_vals:
                raise ValueError('parameter %s without a value' % v)
            k = k + a * s_vals[v]
        else:
            by_tile.setdefault(v[0], [None, None])[v[1]] = a
    parts.append(lo_f(k))
    for r, (cx, cy) in by_tile.items():
        best = None
        for (dx, dy) in doms[r].dv:
            t = None
            if cx is not None:
                t = cx * dx
            if cy is not None:
                t = cy * dy if t is None else t + cy * dy
            val = lo_f(t)
            if best is None or val < best:
                best = val
        parts.append(best)
    return math.nextafter(math.fsum(parts), -math.inf)


def strip_param(F, name):
    """the form F without its term in the parameter `name`, and the coefficient"""
    c = dict(F.c)
    a = c.pop(name, None)
    return Aff(F.k, c), a


def flatten(forms):
    out = []
    for name, f in forms:
        if isinstance(f, Pair):
            out.append((name + '(w-x)', f.a))
            out.append((name + '(w+x)', f.b))
        else:
            out.append((name, f))
    return out


# ----------------------------------------------------------------------------
# verification
# ----------------------------------------------------------------------------
ROLE_OF = {c: dict(A=d['A'], B=d['B'], C=d['C'], T=d['T'], Z=15) for c, d in G.CORNERS.items()}


def widest(box, roles):
    best = None
    for r in roles:
        w = iv_width(box[r])
        if best is None or w > best[0]:
            best = (w, r)
    return best


def bisect(box, r):
    lo, hi = box[r]
    m = lo.mid(hi)
    b1 = dict(box)
    b1[r] = (lo, m)
    b2 = dict(box)
    b2[r] = (m, hi)
    return b1, b2


def eval_group1(pattern, doms, corner, box):
    R = ROLE_OF[corner]
    roles = [R['B'], R['T'], 15]
    poses, L0 = poses_for(pattern, doms, box, roles)
    q = G.corner_quantities(ACTX, corner, poses, L0, need=('H1',))
    forms = flatten([('H1a:a', q['m_H1a_lo']), ('H1a:cap-a', q['m_H1a_up']), ('H1b', q['m_H1b']),
                     ('H1c:rT', q['m_H1c_lo']), ('H1c:rZ-rT', q['m_H1c_ord'])])
    return [(n, form_lb(f, doms)) for n, f in forms]


def to_grid(x, down=True, bits=30):
    """rational multiple of 2^-bits below (or above) the double x"""
    s = 1 << bits
    v = math.floor(x * s) if down else math.ceil(x * s)
    return Fr(v, s)


def eval_group2(pattern, doms, corner, box):
    """returns (ok, margins dict, info).  box: role -> deviation interval; beta has one sign."""
    R = ROLE_OF[corner]
    east = R['C'] is not None
    roles = [R['A'], R['B']] + ([R['C']] if east else [])
    poses, L0 = poses_for(pattern, doms, box, roles)
    sv = Aff(arb(0), {'s': arb(1)})
    spv = Aff(arb(0), {'sp': arb(1)})
    q = G.corner_quantities(ACTX, corner, poses, L0, s=sv, sp=spv, need=('H2', 'H3'))
    m = G.CORNERS[corner]['m']
    # sign of beta in the frame of the corner, decided from the exact end points
    cd = G.CORNERS[corner]
    sign = dev_sign(box[R['B']]) * pattern.asign * cd['sx'] * cd['sy']
    if sign == 0:
        return False, {}, 'beta changes sign on the box'
    e0, e1 = box[R['B']][0].arb(), box[R['B']][1].arb()
    bmax = abs(e0).union(abs(e1)).upper()   # upper bound of |beta| on the box
    if not (bmax < QUARTER_PI):
        return False, {}, 'beta not below pi/4'
    need = max(0.0, hi_f((bmax / 2).tan() * (m + 2)))
    # (H2a): w - (d + 1/2 - s) > 0 and w + (d + 1/2 - s) > 0
    P, cP = strip_param(q['m_H2a'].a, 's')       # coefficient of s is +1
    Qf, cQ = strip_param(q['m_H2a'].b, 's')      # coefficient of s is -1
    assert cP is not None and cQ is not None and (cP - 1).contains(0) and cP.rad() == 0
    s_lo = -form_lb(P, doms)                     # need s > s_lo
    s_hi = form_lb(Qf, doms)                     # need s < s_hi
    S_lo, S_hi = max(s_lo, 0.0), min(s_hi, 1.0)
    if east:
        Pp, _ = strip_param(q['m_H3a'].a, 'sp')
        Qp, _ = strip_param(q['m_H3a'].b, 'sp')
        sp_lo = -form_lb(Pp, doms)
        sp_hi = form_lb(Qp, doms)
        Sp_lo, Sp_hi = max(sp_lo, 0.0), min(sp_hi, 1.0)
    info = dict(s_range=(s_lo, s_hi))
    if east:
        info['sp_range'] = (sp_lo, sp_hi)
    # choose s, s'
    if east:
        if sign > 0:
            t = min((S_hi - Sp_lo - need) / 3.0, (S_hi - S_lo) / 2.0, (Sp_hi - Sp_lo) / 2.0)
            if t <= 0:
                return False, {}, info
            s = to_grid(S_hi - t, down=True)
            sp = to_grid(Sp_lo + t, down=False)
        else:
            t = min((Sp_hi - S_lo - need) / 3.0, (S_hi - S_lo) / 2.0, (Sp_hi - Sp_lo) / 2.0)
            if t <= 0:
                return False, {}, info
            s = to_grid(S_lo + t, down=False)
            sp = to_grid(Sp_hi - t, down=True)
    else:
        if sign > 0:
            sp = Fr(0)
            t = min((S_hi - need) / 2.0, (S_hi - S_lo) / 2.0)
            if t <= 0:
                return False, {}, info
            s = to_grid(S_hi - t, down=True)
        else:
            sp = Fr(1)
            t = min((1.0 - S_lo - need) / 2.0, (S_hi - S_lo) / 2.0)
            if t <= 0:
                return False, {}, info
            s = to_grid(S_lo + t, down=False)
    vals = {'s': q2arb(s), 'sp': q2arb(sp)}
    forms = [('H2a', q['m_H2a']), ('H2b', q['m_H2b'])]
    if east:
        forms += [('H3a', q['m_H3a']), ('H3b', q['m_H3b'])]
    margins = {n: form_lb(f, doms, vals) for n, f in flatten(forms)}
    # (G) in the form (s - s') sign - (m+2) tan(|beta|max/2) > 0 ; exact rationals minus an upper bound
    gap = (s - sp) * sign
    margins['G'] = math.nextafter(float(gap) - need, -math.inf) - 1e-15
    margins['s in (0,1)'] = float(min(s, 1 - s))
    if east:
        margins["s' in (0,1)"] = float(min(sp, 1 - sp))
    ok = all(v > 0 for v in margins.values()) and 0 < s < 1 and ((0 < sp < 1) if east else (0 <= sp <= 1))
    info.update(s=str(s), sp=str(sp), sign=sign)
    return ok, margins, info


def verify_statement(pattern, doms, corner, group, max_nodes=400, min_width=1e-7, tighten=24):
    """doms: role -> TileDom for the roles of the statement.
    Returns dict(ok, margin, binding, nodes, reason)."""
    R = ROLE_OF[corner]
    east = R['C'] is not None
    if group == 1:
        roles = [R['B'], R['T'], 15]
    else:
        roles = [R['A'], R['B']] + ([R['C']] if east else [])
    for r in roles:
        if r not in doms or not doms[r].verts or not doms[r].devs:
            return dict(ok=False, margin=None, binding=None, nodes=0, reason='empty or missing domain of role %d' % r)
    worst = (math.inf, None)
    nodes = 0
    accepted = []        # group 1: (lower bound, name, box) of every accepted sub-box
    stack = [dict(zip(roles, combo)) for combo in itertools.product(*[doms[r].devs for r in roles])]
    while stack:
        box = stack.pop()
        nodes += 1
        if group == 1:
            res = eval_group1(pattern, doms, corner, box)
            mn = min(res, key=lambda t: t[1])
            ok = mn[1] > 0
            if ok and mn[1] < worst[0]:
                worst = (mn[1], mn[0])
            if ok:
                accepted.append((mn[1], len(accepted), mn[0], box))
            fail_info = mn
        else:
            ok, margins, info = eval_group2(pattern, doms, corner, box)
            if ok:
                k = min(margins, key=margins.get)
                if margins[k] < worst[0]:
                    worst = (margins[k], k)
            fail_info = (info, margins)
        if ok:
            continue
        w, r = widest(box, roles)
        if nodes >= max_nodes or w < min_width:
            return dict(ok=False, margin=None, binding=None, nodes=nodes,
                        reason='not verified on a sub-box: %s' % (str(fail_info)[:300],),
                        box={rr: (float(box[rr][0].arb().mid()), float(box[rr][1].arb().mid())) for rr in roles})
        b1, b2 = bisect(box, r)
        stack.append(b1)
        stack.append(b2)
    first = worst[0]
    if group == 1 and tighten and accepted:
        # best-first refinement of the certified margin: bisect the sub-box with the smallest
        # lower bound; a child keeps at least the bound of its parent, which is valid on it
        heapq.heapify(accepted)
        cnt = len(accepted)
        for _ in range(tighten):
            lb, _, name, box = heapq.heappop(accepted)
            w, r = widest(box, roles)
            if w < 1e-6:
                heapq.heappush(accepted, (lb, cnt, name, box)); cnt += 1
                break
            for bb in bisect(box, r):
                res = eval_group1(pattern, doms, corner, bb)
                nodes += 1
                mn = min(res, key=lambda t: t[1])
                heapq.heappush(accepted, (max(mn[1], lb), cnt, mn[0] if mn[1] >= lb else name, bb)); cnt += 1
        worst = (accepted[0][0], accepted[0][2])
    return dict(ok=True, margin=worst[0], binding=worst[1], nodes=nodes, reason='', margin_first_pass=first)
