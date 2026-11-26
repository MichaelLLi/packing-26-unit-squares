"""leafcheck.py -- rigorous verification of the hypotheses of Theorem 1 (LEMMA.md Section 3 of agent b2) on the exact
tile domains of a containment leaf, as printed by checker_f1 (lines HLEAF / HT).

Arithmetic.  An interval has exact end points (arb numbers of zero radius, python-flint, 128 bits).  Every operation
computes the candidate end points as arb balls and keeps the lower bound of the smallest and the upper bound of the
largest, so the result contains the exact range of the operation on the two intervals.  sin and cos are evaluated at the
end points; the intervals are required to lie in [-3/2, 3/2], where sin is increasing and cos is monotone on each side of
0.  A hypothesis is accepted only if the lower end of the quantity that must be positive is positive.

The formulas are those of Theorem 1 in the frame of the corner, with the parameters s, s' of (H2), (H3), (G) chosen as
rationals from a floating-point guess (s+ and s- as in the proof of Theorem 2: s+ is used when beta > 0, s- when beta < 0).
"""
from flint import arb, fmpq, ctx

ctx.prec = 128
ROLES = [0, 1, 3, 4, 6, 7, 9, 10, 12, 14, 15, 16, 18, 22, 24]
TILTED = {12, 14, 15, 16, 18}
CORNERS = [dict(A=0, B=1, C=None, T=12, m=1, sx=1, sy=1), dict(A=3, B=4, C=22, T=16, m=2, sx=-1, sy=1),
           dict(A=6, B=7, C=None, T=14, m=1, sx=1, sy=-1), dict(A=9, B=10, C=24, T=18, m=2, sx=-1, sy=-1)]


class LeafFail(Exception):
    pass


def _min(xs):
    m = xs[0]
    for x in xs[1:]:
        if x < m:
            m = x
    return m


def _max(xs):
    m = xs[0]
    for x in xs[1:]:
        if x > m:
            m = x
    return m


class Iv:
    __slots__ = ('lo', 'hi')

    def __init__(self, lo, hi=None):
        if hi is None:
            hi = lo
        lo = lo if isinstance(lo, arb) else arb(lo)
        hi = hi if isinstance(hi, arb) else arb(hi)
        self.lo = lo.lower(); self.hi = hi.upper()
        assert self.lo.rad() == 0 and self.hi.rad() == 0

    def __add__(self, o):
        o = iv(o); return Iv(self.lo + o.lo, self.hi + o.hi)

    def __neg__(self):
        return Iv(-self.hi, -self.lo)

    def __sub__(self, o):
        o = iv(o); return Iv(self.lo - o.hi, self.hi - o.lo)

    def __mul__(self, o):
        o = iv(o)
        ps = [self.lo * o.lo, self.lo * o.hi, self.hi * o.lo, self.hi * o.hi]
        return Iv(_min([p.lower() for p in ps]), _max([p.upper() for p in ps]))

    def _trig_ok(self):
        if not (self.lo > -1.5 and self.hi < 1.5):
            raise LeafFail('angle interval outside [-3/2, 3/2]')

    def sin(self):
        self._trig_ok()
        return Iv(self.lo.sin(), self.hi.sin())

    def cos(self):
        self._trig_ok()
        c1, c2 = self.lo.cos(), self.hi.cos()
        lo = _min([c1.lower(), c2.lower()])
        hi = arb(1) if (self.lo <= 0 and self.hi >= 0) else _max([c1.upper(), c2.upper()])
        return Iv(lo, hi)

    def abs(self):
        if self.lo >= 0:
            return self
        if self.hi <= 0:
            return -self
        return Iv(arb(0), _max([-self.lo, self.hi]))


def iv(x):
    return x if isinstance(x, Iv) else Iv(x)


def fq(s):
    n, d = s.split('/')
    return fmpq(int(n), int(d))


def to_q(x):
    return fmpq(int(round(x * (1 << 40))), 1 << 40)


def role_geom(dom, role, c, h, thb):
    """dom: dict(bins=[(a, b), ...], r=[8 rationals]) of the tile; intervals X, Y, U, V, ang in the frame of corner c.
    r = max over the live polygons of x, -x, y, -y, x + y, -x - y, -x + y, x - y."""
    sw, fx, fy = h
    r = dom['r']
    if len(r) != 8:
        raise LeafFail('tile has no live polygon')
    xr = (-r[1], r[0]); yr = (-r[3], r[2]); pr = (-r[5], r[4]); mr = (-r[7], r[6])      # x, y, x + y, y - x
    sgx = c['sx'] * (-1 if fx else 1); sgy = c['sy'] * (-1 if fy else 1)

    def sc(t, s):
        return t if s > 0 else (-t[1], -t[0])
    a_, b_ = (yr, xr) if sw else (xr, yr)
    X = sc(a_, sgx); Y = sc(b_, sgy)
    bma = (-mr[1], -mr[0]) if sw else mr                 # b - a
    if sgx == sgy:
        XpY = sc(pr, sgx); YmX = sc(bma, sgx)
    else:
        XpY = sc((-bma[1], -bma[0]), sgx); YmX = sc(pr, sgy)
    s2inv = Iv(1 / arb(2).sqrt())
    g = dict(X=Iv(*X), Y=Iv(*Y), U=Iv(*XpY) * s2inv, V=Iv(*YmX) * s2inv)
    pi = arb.pi()
    ends = []
    for (a0, a1) in dom['bins']:
        for a in range(a0, a1 + 1):
            lo, hi = thb[a], thb[a + 1]
            if role in TILTED:
                ends += [lo - pi / 4, hi - pi / 4]
            elif hi < pi / 4:
                ends += [lo, hi]
            elif lo > pi / 4:
                ends += [lo - pi / 2, hi - pi / 2]
            else:
                raise LeafFail('bin of an axis-parallel role straddles pi/4')
    if not ends:
        raise LeafFail('tile has no live bin')
    ang = Iv(_min([e.lower() for e in ends]), _max([e.upper() for e in ends]))
    sh = -1 if (sw + fx + fy) % 2 else 1
    if c['sx'] * c['sy'] * sh < 0:
        ang = -ang
    q = (pi / 4).lower()
    if not (ang.hi < q and -ang.lo < q):
        raise LeafFail('angle representative not in (-pi/4, pi/4)')
    g['ang'] = ang
    return g


def corner_check(doms, spec, k, grp, thb, hmu=1e-4):
    """Hypotheses of corner k, group grp (1: H1; 2: H2, H3, G), on the tile domains of one leaf.
    Returns the smallest certified margin; raises LeafFail if an inequality is not certified."""
    c = CORNERS[k]
    h = tuple(spec['h'])
    tiles = spec['tiles']

    def G(role):
        return role_geom(doms[tiles.index(spec['role_mark'][str(role)])], role, c, h, thb)
    s2inv = Iv(1 / arb(2).sqrt())
    half = Iv(fmpq(1, 2))
    B = G(c['B'])
    be = B['ang']; cb, sb = be.cos(), be.sin()
    margins = []

    def pos(x, what):
        if not (x.lo > 0):
            raise LeafFail(what)
        margins.append(float(x.lo))
    if grp == 1:
        T = G(c['T']); Z = G(15)
        pU = B['U'] + cb * s2inv; pV = B['V'] + sb * s2inv           # apex p = b + (e + f)/2
        a = pV - Z['V']; phi = Z['ang']; cph, sph = phi.cos(), phi.sin()
        pos(a, 'H1a lower'); pos((cph - sph.abs()) * half - a, 'H1a upper')
        psi = T['ang']; cps, sps = psi.cos(), psi.sin()
        pos((cps - sps.abs()) * half - (pV - T['V']).abs(), 'H1b')
        qT = (T['U'] - pU) * cps + (T['V'] - pV) * sps
        qZ = (Z['U'] - pU) * cph + (Z['V'] - pV) * sph
        pos(qT, 'H1c lower'); pos(qZ * cps - qT * cph, 'H1c order')
        return min(margins)
    A = G(c['A'])
    needP = not (be.hi <= 0)
    needM = not (be.lo >= 0)
    dX = B['X'] - A['X']; dY = B['Y'] - A['Y']
    d = dX * cb + dY * sb
    ga = be - A['ang']; sga = ga.sin()
    w = (ga.cos() - sga.abs()) * half
    cA, sA = A['ang'].cos(), A['ang'].sin()
    h2b0 = dX * (-sA) + dY * cA
    sP = to_q(min(1.0, float(d.lo) + 0.5 + float(w.lo)) - hmu)
    sM = to_q(max(0.0, float(d.hi) + 0.5 - float(w.lo)) + hmu)

    def h2(s, tag):
        if not (0 < s < 1):
            raise LeafFail('H2 range of s' + tag)
        S = Iv(s)
        pos(w - (d + half - S).abs(), 'H2a' + tag)
        pos(h2b0 + (half - S) * sga, 'H2b' + tag)
    tP, tM = fmpq(0), fmpq(1)
    h3 = None
    if c['C'] is not None:
        C = G(c['C'])
        eX = B['X'] - C['X']; eY = B['Y'] - C['Y']
        dp = (-eX) * sb + eY * cb
        gp = be - C['ang']; sgp = gp.sin()
        wp = (gp.cos() - sgp.abs()) * half
        cC, sC = C['ang'].cos(), C['ang'].sin()
        h3b0 = eX * cC + eY * sC
        tP = to_q(max(0.0, float(dp.hi) + 0.5 - float(wp.lo)) + hmu)
        tM = to_q(min(1.0, float(dp.lo) + 0.5 + float(wp.lo)) - hmu)

        def h3(t, tag):
            if not (0 < t < 1):
                raise LeafFail('H3 range of s\'' + tag)
            Tq = Iv(t)
            pos(wp - (dp + half - Tq).abs(), 'H3a' + tag)
            pos(h3b0 - (half - Tq) * sgp, 'H3b' + tag)
    m = c['m']
    if needP or not needM:
        h2(sP, '+')
        if h3:
            h3(tP, '+')
    if needM:
        h2(sM, '-')
        if h3:
            h3(tM, '-')
    if needP:
        t = (be.hi / 2).tan()
        pos(Iv(sP) - Iv(tP) - Iv(m + 2) * Iv(t.lower(), t.upper()), 'G+')
    if needM:
        t = ((-be.lo) / 2).tan()
        pos(Iv(tM) - Iv(sM) - Iv(m + 2) * Iv(t.lower(), t.upper()), 'G-')
    return min(margins)


def parse_leaves(out):
    leaves = []
    for ln in out.splitlines():
        if ln.startswith('HLEAF'):
            leaves.append({})
        elif ln.startswith('HT '):
            w = ln.split()
            i = int(w[1])
            k = w.index('bins')
            bins = []; r = []
            j = k + 1
            while j < len(w) and w[j] != 'r':
                a, b = w[j].split('-'); bins.append((int(a), int(b))); j += 1
            if j < len(w):
                r = [fq(x) for x in w[j + 1:j + 9]]
            leaves[-1][i] = dict(bins=bins, r=r)
    return leaves


def verify_output(out, spec, sel):
    """out: text printed by checker_f1.  Returns dict(hleaves, leaves_verified, leaf_fails, smallest_margin, accept)."""
    last = [ln for ln in out.splitlines() if ln.startswith('ACCEPT') or ln.startswith('REJECT')]
    acc = bool(last) and last[-1].startswith('ACCEPT')
    nh = None
    if last:
        for w in last[-1].split():
            if w.startswith('hleaves='):
                nh = int(w.split('=')[1])
    k, grp = [int(x) for x in sel.split(',')]
    thb = [2 * arb(fmpq(p, q)).atan() for p, q in spec['grid']]
    leaves = parse_leaves(out)
    ok = 0; worst = 1e9; fails = []
    for li, doms in enumerate(leaves):
        try:
            mg = corner_check(doms, spec, k, grp, thb)
            ok += 1; worst = min(worst, mg)
        except LeafFail as e:
            fails.append((li, str(e)))
    return dict(accept=acc, hleaves=len(leaves), hleaves_checker=nh, leaves_verified=ok, leaf_fails=fails[:10], n_leaf_fails=len(fails),
                smallest_margin=worst if ok else None, proved=bool(acc and ok == len(leaves) and nh == len(leaves)))
