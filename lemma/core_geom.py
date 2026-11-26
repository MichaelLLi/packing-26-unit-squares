"""Floating-point geometry of the 15-square core and of the quantities used in the Core Lemma.

This module is used for exploration, for the numerical sanity checks of every step of the proof
and for the stress test.  It proves nothing.  The rigorous checks are in verify_lemma.py, which
does not import this file.

Conventions.  A unit square is Q(c, th) = { c + a e(th) + b f(th) : |a|, |b| <= 1/2 } with
e(th) = (cos th, sin th), f(th) = (-sin th, cos th).  A configuration is a dict
index -> (cx, cy, th).  Indices are those of the first agent (a1_local).
"""
import numpy as np

SQ2 = np.sqrt(2.0)
U = (7.0 + 3.0 * SQ2) / 2.0

CORE = [0, 1, 3, 4, 6, 7, 9, 10, 12, 14, 15, 16, 18, 22, 24]
ZC = 15
# corner name -> corner square A, inner square B, column square C (east corners only), arm T,
# and the reflections that bring the container corner to the origin.
CORNERS = {
    'SW': dict(A=0, B=1, C=None, T=12, fx=False, fy=False),
    'SE': dict(A=3, B=4, C=22, T=16, fx=True, fy=False),
    'NW': dict(A=6, B=7, C=None, T=14, fx=False, fy=True),
    'NE': dict(A=9, B=10, C=24, T=18, fx=True, fy=True),
}
PAIRS = [(0, 1), (1, 12), (3, 4), (4, 16), (4, 22), (6, 7), (7, 14), (9, 10), (10, 18), (10, 24),
         (12, 15), (14, 15), (15, 16), (15, 18)]
# the eight wall conditions used by the lemma: (square, wall)
WALLS = [(1, 'x0'), (7, 'x0'), (0, 'y0'), (3, 'y0'), (6, 'yL'), (9, 'yL'), (22, 'xL'), (24, 'xL')]
# slide directions of the ten sliding core squares (unit vectors)
R = 1.0 / SQ2
SLIDES = {0: (1.0, 0.0), 3: (-1.0, 0.0), 6: (1.0, 0.0), 9: (-1.0, 0.0),
          22: (0.0, 1.0), 24: (0.0, -1.0),
          12: (-R, R), 18: (R, -R), 14: (-R, -R), 16: (R, R)}


def reference(L=U):
    """Catalogue position of the core (side U when L = U)."""
    cz = np.array([5.0 / 4 + 3 * SQ2 / 4, 7.0 / 4 + 3 * SQ2 / 4])
    q = np.pi / 4
    cfg = {
        0: (0.5, 0.5, 0.0), 1: (0.5, 1.5, 0.0),
        3: (L - 1.5, 0.5, 0.0), 4: (L - 1.5, 1.5, 0.0),
        6: (0.5, L - 0.5, 0.0), 7: (0.5, L - 1.5, 0.0),
        9: (L - 1.5, L - 0.5, 0.0), 10: (L - 1.5, L - 1.5, 0.0),
        22: (L - 0.5, 1.5, 0.0), 24: (L - 0.5, L - 1.5, 0.0),
        15: (cz[0], cz[1], q),
        12: (cz[0] - R, cz[1] - R, q), 18: (cz[0] + R, cz[1] + R, q),
        14: (cz[0] - R, cz[1] + R, q), 16: (cz[0] + R, cz[1] - R, q),
    }
    return cfg


def slide(cfg, t):
    """Translate the ten sliding squares: t is a dict index -> signed slide length."""
    out = dict(cfg)
    for i, ti in t.items():
        dx, dy = SLIDES[i]
        cx, cy, th = out[i]
        out[i] = (cx + ti * dx, cy + ti * dy, th)
    return out


def e_(th):
    return np.array([np.cos(th), np.sin(th)])


def f_(th):
    return np.array([-np.sin(th), np.cos(th)])


def vertices(c, th):
    e, f = e_(th), f_(th)
    c = np.asarray(c, float)
    return np.array([c + 0.5 * (a * e + b * f) for a, b in ((1, 1), (-1, 1), (-1, -1), (1, -1))])


def separation(sq1, sq2):
    """Largest signed gap over the eight edge lines (>= 0 iff the interiors are disjoint)."""
    best = -np.inf
    for (P, Q) in ((sq1, sq2), (sq2, sq1)):
        c = np.array(P[:2])
        V = vertices(Q[:2], Q[2])
        for n in (e_(P[2]), f_(P[2]), -e_(P[2]), -f_(P[2])):
            best = max(best, np.min((V - c) @ n) - 0.5)
    return best


def wall_slack(cfg, L, all_walls=False):
    """Smallest slack of the wall conditions (the eight of the lemma, or all four walls for all)."""
    m = np.inf
    if all_walls:
        for i in cfg:
            V = vertices(cfg[i][:2], cfg[i][2])
            m = min(m, V.min(), (L - V).min())
        return m
    for i, w in WALLS:
        V = vertices(cfg[i][:2], cfg[i][2])
        if w == 'x0':
            m = min(m, V[:, 0].min())
        elif w == 'y0':
            m = min(m, V[:, 1].min())
        elif w == 'xL':
            m = min(m, (L - V[:, 0]).min())
        else:
            m = min(m, (L - V[:, 1]).min())
    return m


def min_side(cfg, all_walls=False):
    """Smallest L for which the wall conditions hold (lower walls are assumed satisfied)."""
    m = 0.0
    for i, w in WALLS:
        V = vertices(cfg[i][:2], cfg[i][2])
        if w == 'xL':
            m = max(m, V[:, 0].max())
        elif w == 'yL':
            m = max(m, V[:, 1].max())
    if all_walls:
        for i in cfg:
            V = vertices(cfg[i][:2], cfg[i][2])
            m = max(m, V.max())
    return m


def wrap(a):
    """Reduce an angle to (-pi/4, pi/4] modulo pi/2."""
    return a - (np.pi / 2) * np.round(a / (np.pi / 2))


def canon(sq, L, fx, fy):
    """Pose in the reflected frame in which the container corner is the origin."""
    cx, cy, th = sq
    X = L - cx if fx else cx
    Y = L - cy if fy else cy
    b = -th if (fx != fy) else th
    return np.array([X, Y]), b


def corner_data(cfg, L, name):
    """All quantities of one corner: apex, stack lines, diagonal line."""
    cd = CORNERS[name]
    fx, fy = cd['fx'], cd['fy']
    cB, bB = canon(cfg[cd['B']], L, fx, fy)
    cA, bA = canon(cfg[cd['A']], L, fx, fy)
    bB = wrap(bB)
    bA = wrap(bA)
    eB, fB = e_(bB), f_(bB)
    p = cB + 0.5 * (eB + fB)
    out = dict(name=name, beta=bB, betaA=bA, p=p, m=(2 if cd['C'] is not None else 1))

    gam = bB - bA
    eA, fA = e_(bA), f_(bA)

    def vert(s):
        z = p - s * eB
        a = (z - cA) @ eA + np.tan(gam) * ((z - cA) @ fA)
        rmid = -((z - cA) @ fA) / np.cos(gam)
        margin = min((1 - abs(np.tan(gam))) / 2 - abs(a), -0.5 - rmid)
        bound = s * np.sin(bB) + np.cos(bB) * (1 + 1 / np.cos(gam))
        return margin, bound
    out['vert'] = vert
    if cd['C'] is not None:
        cC, bC = canon(cfg[cd['C']], L, fx, fy)
        bC = wrap(bC)
        eC, fC = e_(bC), f_(bC)
        gamc = bB - bC
        out['betaC'] = bC

        def horiz(s):
            z = p - s * fB
            b = (z - cC) @ fC - np.tan(gamc) * ((z - cC) @ eC)
            rmid = -((z - cC) @ eC) / np.cos(gamc)
            margin = min((1 - abs(np.tan(gamc))) / 2 - abs(b), -0.5 - rmid)
            bound = -s * np.sin(bB) + np.cos(bB) * (1 + 1 / np.cos(gamc))
            return margin, bound
    else:
        def horiz(s):
            return min(s, 1 - s) + 1.0, np.cos(bB) - s * np.sin(bB)   # always admissible on [0,1]
    out['horiz'] = horiz

    # diagonal line: in the frame of the corner it is { p + r w0 }, w0 = (1,1)/sqrt2 (fixed direction)
    w0 = np.array([R, R])
    w0p = np.array([-R, R])
    zf, thz = canon(cfg[ZC], L, fx, fy)
    phik = wrap(thz - np.pi / 4)                 # angle of Z in the frame is pi/4 + phik
    cTf, thT = canon(cfg[cd['T']], L, fx, fy)
    psi = wrap(thT - np.pi / 4)                  # angle of the arm in the frame is pi/4 + psi
    a = (p - zf) @ w0p                           # signed distance from z to the line (catalogue sqrt2/4)
    dT = (p - cTf) @ w0p                         # signed distance from c_T to the line
    rT = ((cTf - p) @ e_(np.pi / 4 + psi)) / np.cos(psi)     # chord midpoint of T on the line
    rZ = ((zf - p) @ e_(np.pi / 4 + phik)) / np.cos(phik)    # chord midpoint of Z on the line
    out.update(a=a, dT=dT, rT=rT, rZ=rZ, phik=phik, psi=psi, zw0=(zf - p) @ w0,
               diag_margin=min(a, (np.cos(phik) - abs(np.sin(phik))) / 2 - a,
                               (np.cos(psi) - abs(np.sin(psi))) / 2 - abs(dT), rT, rZ - rT))
    return out


def lemma_report(cfg, L, choose=None):
    """Evaluate hypotheses and the chain of inequalities of Theorem 1.

    choose(name, corner_data) -> (s, s') ; default: best admissible pair found on a grid.
    Returns a dict with margins, the individual chord inequalities and the final lower bounds.
    """
    phi = wrap(cfg[ZC][2] - np.pi / 4)
    rep = dict(phi=phi, corners={})
    hyp = np.inf
    gmin = np.inf
    for name in CORNERS:
        d = corner_data(cfg, L, name)
        m = d['m']
        if choose is None:
            s, sp, gain = best_pair(d)
        else:
            s, sp = choose(name, d)
            gain = np.sin(d['beta']) * (s - sp)
        mv, bv = d['vert'](s)
        mh, bh = d['horiz'](sp)
        G = gain - (m + 2) * (1 - np.cos(d['beta']))
        c = dict(s=s, sp=sp, m=m, gain=gain, G=G,
                 stack_margin=min(mv, mh, s, 1 - s), diag_margin=d['diag_margin'],
                 chordY=d['p'][1] - bv, chordX=d['p'][0] - bh,
                 # step 1 of the proof: (z - p).w0 >= sec psi + sec phi / 2 + a tan phi_k
                 chordD=d['zw0'] - (1 / np.cos(d['psi']) + 0.5 / np.cos(d['phik']) + d['a'] * np.tan(d['phik'])),
                 beta=d['beta'], psi=d['psi'], phik=d['phik'], a=d['a'], dT=d['dT'])
        rep['corners'][name] = c
        hyp = min(hyp, c['stack_margin'], c['diag_margin'])
        gmin = min(gmin, G)
    C = rep['corners']

    def pair(n1, n2):
        c1, c2 = C[n1], C[n2]
        return (3.5 + (1 / np.cos(c1['phik']) + 1 / np.cos(c1['psi']) + 1 / np.cos(c2['psi'])
                       + (c1['a'] + c2['a']) * np.tan(c1['phik'])) / SQ2 + (c1['G'] + c2['G']) / 2)
    rep['L_I'] = pair('SW', 'NE')
    rep['L_II'] = pair('SE', 'NW')
    rep['L_lower'] = max(rep['L_I'], rep['L_II'])
    rep['hyp_margin'] = hyp      # smallest margin of the crossing and order conditions
    rep['G_min'] = gmin          # smallest value of the gain condition (G) (must be >= 0)
    return rep


def best_pair(d, grid=41):
    """Admissible (s, s') maximising the gain sin(beta) (s - s') on a grid."""
    ss = np.linspace(0.0, 1.0, grid)[1:-1]
    sb = np.sin(d['beta'])
    adm_s = [s for s in ss if d['vert'](s)[0] > 0]
    sps = np.linspace(0.0, 1.0, grid) if d['m'] == 1 else ss
    adm_p = [s for s in sps if d['horiz'](s)[0] > 0]
    if not adm_s or not adm_p:
        return 0.5, 0.5, -np.inf
    if sb >= 0:
        s, sp = max(adm_s), min(adm_p)
    else:
        s, sp = min(adm_s), max(adm_p)
    return s, sp, sb * (s - sp)


def pack(cfg):
    return np.array([cfg[i] for i in CORE]).ravel()


def unpack(x):
    x = np.asarray(x, float).reshape(len(CORE), 3)
    return {i: tuple(x[k]) for k, i in enumerate(CORE)}


def feasibility(cfg, L, all_walls=False):
    """Smallest slack over the pair and wall conditions (>= 0 means a packing of the core)."""
    m = wall_slack(cfg, L, all_walls)
    for i, j in PAIRS:
        m = min(m, separation(cfg[i], cfg[j]))
    return m


if __name__ == '__main__':
    cfg = reference()
    print('U =', U)
    print('feasibility at reference:', feasibility(cfg, U, True))
    rep = lemma_report(cfg, U)
    for k, c in rep['corners'].items():
        print(k, {a: (round(float(b), 6) if isinstance(b, (float, np.floating)) else b) for a, b in c.items()})
    print('L_I, L_II, U:', rep['L_I'], rep['L_II'], U)
