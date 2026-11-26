"""d1_exact_check.py -- reviewer's exact rational check of a core configuration.

A configuration is given by rational centres and rational unit vectors (cos, sin) of the
edge direction e of each of the 15 core squares, and a rational side L.  The program
verifies with Python Fractions only:
  * cos^2 + sin^2 = 1 for every square,
  * the 8 wall conditions (W) for the side L,
  * disjoint interiors for the 14 pairs (D), by the separating-axis theorem: two convex
    polygons have disjoint interiors iff on one of the edge normals of the two polygons
    the projections are intervals that do not overlap in their interiors (exact rationals),
  * L < U, that is 2L - 7 > 0 and (2L - 7)^2 < 18,
and, with python-flint balls for sqrt2 and the angles, the largest deviation of the
centre coordinates and of the angles from a stated point of the slide family.

Usage: python d1_exact_check.py author     (the two configurations of b2_core_lemma/counterexamples.json)
       python d1_exact_check.py mine FILE  (configurations in my own JSON format, see rationalise())
"""
import sys
import json
import math
from fractions import Fraction as Fr

import d1_geom as G

SIG = [(1, 1), (-1, 1), (-1, -1), (1, -1)]


def verts(sq):
    x, y, c, s = sq
    out = []
    for s1, s2 in SIG:
        # e = (c, s), f = (-s, c)
        out.append((x + (s1 * c - s2 * s) / 2, y + (s1 * s + s2 * c) / 2))
    return out


def exact_gap(sq1, sq2):
    """largest over the four edge directions of the gap between the two projections,
    scaled by nothing (the directions are exact unit vectors).  >= 0 iff interiors disjoint."""
    v1, v2 = verts(sq1), verts(sq2)
    best = None
    for (x, y, c, s) in (sq1, sq2):
        for n in ((c, s), (-s, c)):
            p1 = [n[0] * v[0] + n[1] * v[1] for v in v1]
            p2 = [n[0] * v[0] + n[1] * v[1] for v in v2]
            g = max(min(p2) - max(p1), min(p1) - max(p2))
            if best is None or g > best:
                best = g
    return best


def check(squares, L, centre_slides=None, verbose=True, name=''):
    """squares: dict index -> (x, y, cos, sin) as Fractions.  Returns a dict of results."""
    res = dict(name=name)
    res['unit'] = all(c * c + s * s == 1 for (_, _, c, s) in squares.values())
    V = {i: verts(squares[i]) for i in squares}
    slacks = []
    for i, w in G.WALLS:
        for v in V[i]:
            if w == 'x>=0':
                slacks.append(v[0])
            elif w == 'y>=0':
                slacks.append(v[1])
            elif w == 'x<=L':
                slacks.append(L - v[0])
            else:
                slacks.append(L - v[1])
    res['wall_min_slack'] = min(slacks)
    res['walls_ok'] = min(slacks) >= 0
    gaps = {pr: exact_gap(squares[pr[0]], squares[pr[1]]) for pr in G.PAIRS}
    res['pair_min_gap'] = min(gaps.values())
    res['pairs_ok'] = min(gaps.values()) >= 0
    t = 2 * L - 7
    res['L_below_U'] = (t > 0 and t * t < 18) or t <= 0
    res['L'] = L
    # deviation from the slide-family point (ball arithmetic)
    actx = G.ArbCtx(200)
    Uarb = actx.const(Fr(7, 2)) + actx.const(Fr(3, 2)) * actx.sqrt2
    res['U_minus_L_lower'] = float((Uarb - actx.const(L)).lower())
    devc = 0.0
    deva = 0.0
    for i, (x, y, c, s) in squares.items():
        (ax, bx), (ay, by) = G.CAT_EXACT[i]
        cx = actx.const(ax) + actx.const(bx) * actx.sqrt2
        cy = actx.const(ay) + actx.const(by) * actx.sqrt2
        t_ = Fr(0)
        if centre_slides and i in centre_slides:
            t_ = Fr(centre_slides[i])
        if i in G.SLIDE_AXIS:
            cx = cx + actx.const(t_ * G.SLIDE_AXIS[i][0])
            cy = cy + actx.const(t_ * G.SLIDE_AXIS[i][1])
        elif i in G.SLIDE_DIAG:
            cx = cx + actx.const(t_ * G.SLIDE_DIAG[i][0]) / actx.sqrt2
            cy = cy + actx.const(t_ * G.SLIDE_DIAG[i][1]) / actx.sqrt2
        dx = abs(actx.const(x) - cx)
        dy = abs(actx.const(y) - cy)
        devc = max(devc, float(dx.upper()), float(dy.upper()))
        ang = actx.flint.arb.atan2(actx.const(s), actx.const(c)) if hasattr(actx.flint.arb, 'atan2') else None
        if ang is None:
            ang = (actx.const(s) / actx.const(c)).atan()
        if i in G.TILTED:
            ang = ang - actx.pi / 4
        deva = max(deva, float(abs(ang).upper()))
    res['max_centre_dev_upper'] = devc
    res['max_angle_dev_upper'] = deva
    res['ok'] = bool(res['unit'] and res['walls_ok'] and res['pairs_ok'] and res['L_below_U'])
    if verbose:
        print('configuration %s' % name)
        print('   unit direction vectors (exact): %s' % res['unit'])
        print('   8 wall conditions (exact): %s, smallest slack %.3e' % (res['walls_ok'], float(res['wall_min_slack'])))
        print('   14 pairs with disjoint interiors (exact separating axis): %s, smallest gap %.3e' % (
            res['pairs_ok'], float(res['pair_min_gap'])))
        print('   L = %s = %.10f ; L < U (exact, (2L-7)^2 < 18): %s ; U - L > %.6e' % (
            L, float(L), res['L_below_U'], res['U_minus_L_lower']))
        print('   largest deviation from the stated slide-family point: centres < %.9f, angles < %.9f rad' % (
            devc, deva))
        print('   RESULT: %s' % ('VALID core configuration with side below U' if res['ok'] else 'NOT a counterexample'))
    return res


def rationalise(cfg, L_float, shrink=2e-9, den=10 ** 12):
    """float configuration -> exact rational one.  Angles: t = tan(theta/2) rounded to a
    rational, (cos, sin) = ((1-t^2)/(1+t^2), 2t/(1+t^2)).  Centres: rounded to multiples of
    1/den.  To absorb the rounding and the solver tolerance the configuration is dilated
    about the origin by (1 + shrink) and L is taken as the smallest side that contains the
    dilated configuration, rounded up."""
    sq = {}
    for i, (x, y, th) in cfg.items():
        t = Fr(math.tan(th / 2)).limit_denominator(10 ** 8)
        c = (1 - t * t) / (1 + t * t)
        s = 2 * t / (1 + t * t)
        k = 1 + Fr(shrink)
        sq[i] = (Fr(round(x * den), den) * k, Fr(round(y * den), den) * k, c, s)
    return sq


def needed_side(sq):
    V = {i: verts(sq[i]) for i in sq}
    Lx = max(max(v[0] for v in V[22]), max(v[0] for v in V[24]))
    Ly = max(max(v[1] for v in V[6]), max(v[1] for v in V[9]))
    low = min(min(v[0] for v in V[1]), min(v[0] for v in V[7]), min(v[1] for v in V[0]), min(v[1] for v in V[3]))
    return max(Lx, Ly), low


def main():
    mode = sys.argv[1]
    out = []
    if mode == 'author':
        with open(r'D:\square_packing\sq26\b2_core_lemma\counterexamples.json') as fh:
            data = json.load(fh)
        for it in data['items']:
            sq = {int(i): (Fr(v['x']), Fr(v['y']), Fr(v['cos']), Fr(v['sin'])) for i, v in it['squares'].items()}
            slides = {int(k): Fr(v) for k, v in (it.get('centre_slides') or {}).items()}
            r = check(sq, Fr(it['L']), slides, name='author:' + it['name'])
            r['claimed_half_width'] = it['claimed_half_width']
            out.append(r)
        fn = 'exact_check_author_counterexamples.json'
    else:
        with open(sys.argv[2]) as fh:
            data = json.load(fh)
        for it in data:
            cfg = {int(i): tuple(v) for i, v in it['cfg'].items()}
            sq = rationalise(cfg, it.get('L'))
            L, low = needed_side(sq)
            if low < 0:
                # translate so that the lower walls hold exactly
                sq = {i: (x - low, y - low, c, s) for i, (x, y, c, s) in sq.items()}
                L, low = needed_side(sq)
            L = Fr(math.ceil(L * 10 ** 12), 10 ** 12)
            slides = {int(k): Fr(v).limit_denominator(10 ** 6) for k, v in (it.get('centre_slides') or {}).items()}
            r = check(sq, L, slides, name='mine:' + it['name'])
            r['squares'] = {str(i): [str(v) for v in sq[i]] for i in sq}
            out.append(r)
        fn = sys.argv[3] if len(sys.argv) > 3 else 'exact_check_mine.json'
    with open(fn, 'w') as fh:
        json.dump([{k: (str(v) if isinstance(v, Fr) else v) for k, v in r.items()} for r in out], fh, indent=1)


if __name__ == '__main__':
    main()
