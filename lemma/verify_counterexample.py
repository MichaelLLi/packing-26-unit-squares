"""Exact verification of the configurations in counterexamples.json.

Each item is a configuration of the 15 core squares with rational centres and rational (cos, sin).
The program checks, in exact rational arithmetic (Python Fractions) and with rational enclosures
of sqrt 2:

  1. cos^2 + sin^2 = 1 for every square;
  2. the eight wall conditions (W) of LEMMA.md for the rational side L of the item;
  3. the 14 disjointness conditions (D): for each pair an edge line of one square is exhibited
     such that all four vertices of the other square lie on its outer side (separating axis);
  4. L < U = (7 + 3 sqrt 2)/2, in the form 0 < 2L - 7 and (2L - 7)^2 < 18, and a rational lower
     bound for U - L;
  5. every centre coordinate is within the claimed half-width r of the stated point of the slide
     family, and every angle within r of its catalogue angle (|sin(deviation)| <= r - r^3/6 <= sin r).

Thus each item is a rigorous example of a core configuration that satisfies (W) and (D), lies in
the stated box and has side below U.  The program imports nothing from the other scripts.

usage: python verify_counterexample.py [counterexamples.json]
"""
import sys
import json
from fractions import Fraction as Fr
from math import isqrt

CORE = [0, 1, 3, 4, 6, 7, 9, 10, 12, 14, 15, 16, 18, 22, 24]
PAIRS = [(0, 1), (1, 12), (3, 4), (4, 16), (4, 22), (6, 7), (7, 14), (9, 10), (10, 18), (10, 24),
         (12, 15), (14, 15), (15, 16), (15, 18)]
WALLS = [(1, 'x0'), (7, 'x0'), (0, 'y0'), (3, 'y0'), (6, 'yL'), (9, 'yL'), (22, 'xL'), (24, 'xL')]
TILTED = [12, 14, 15, 16, 18]
N = 10 ** 40
_r = isqrt(2 * N * N)
S2_LO, S2_HI = Fr(_r, N), Fr(_r + 1, N)          # S2_LO <= sqrt 2 < S2_HI
assert S2_LO * S2_LO <= 2 < S2_HI * S2_HI
H = Fr(1, 2)


def interval(a, b):
    """Enclosure [lo, hi] of a + b sqrt 2 for rationals a, b."""
    return (a + b * (S2_LO if b >= 0 else S2_HI), a + b * (S2_HI if b >= 0 else S2_LO))


# catalogue centres as (a, b) meaning a + b sqrt 2, for x and y; U = 7/2 + (3/2) sqrt 2
UQ = (Fr(7, 2), Fr(3, 2))


def um(k):            # U - k
    return (UQ[0] - k, UQ[1])


Z0 = ((Fr(5, 4), Fr(3, 4)), (Fr(7, 4), Fr(3, 4)))
REF = {0: ((H, 0), (H, 0)), 1: ((H, 0), (3 * H, 0)), 3: (um(3 * H), (H, 0)), 4: (um(3 * H), (3 * H, 0)),
       6: ((H, 0), um(H)), 7: ((H, 0), um(3 * H)), 9: (um(3 * H), um(H)), 10: (um(3 * H), um(3 * H)),
       22: (um(H), (3 * H, 0)), 24: (um(H), um(3 * H)), 15: Z0}
for k, (dx, dy) in {12: (-1, -1), 18: (1, 1), 14: (-1, 1), 16: (1, -1)}.items():
    # z0 + (dx, dy)/sqrt2 = z0 + (dx, dy) sqrt2 / 2
    REF[k] = ((Z0[0][0], Z0[0][1] + Fr(dx, 2)), (Z0[1][0], Z0[1][1] + Fr(dy, 2)))
# slide directions as multiples of 1 or of 1/sqrt2 = sqrt2/2 : ((ax, bx), (ay, by)) per unit slide
SLIDE = {0: ((1, 0), (0, 0)), 3: ((-1, 0), (0, 0)), 6: ((1, 0), (0, 0)), 9: ((-1, 0), (0, 0)),
         22: ((0, 0), (1, 0)), 24: ((0, 0), (-1, 0)),
         12: ((0, Fr(-1, 2)), (0, Fr(1, 2))), 18: ((0, Fr(1, 2)), (0, Fr(-1, 2))),
         14: ((0, Fr(-1, 2)), (0, Fr(-1, 2))), 16: ((0, Fr(1, 2)), (0, Fr(1, 2)))}


def verts(sq):
    x, y, c, s = sq
    return [(x + (a * c - b * s) / 2, y + (a * s + b * c) / 2) for a, b in ((1, 1), (-1, 1), (-1, -1), (1, -1))]


def separated(P, Q):
    """Largest, over the eight edge lines, of the smallest signed distance of the other square's
    vertices beyond the line (exact).  A value >= 0 proves that the interiors are disjoint."""
    best = None
    for S, T in ((P, Q), (Q, P)):
        x, y, c, s = S
        V = verts(T)
        for n in ((c, s), (-s, c), (-c, -s), (s, -c)):
            g = min((vx - x) * n[0] + (vy - y) * n[1] for vx, vy in V) - H
            if best is None or g > best:
                best = g
    return best


def check(item):
    ok = True
    sq = {int(k): (Fr(v['x']), Fr(v['y']), Fr(v['cos']), Fr(v['sin'])) for k, v in item['squares'].items()}
    L = Fr(item['L'])
    r = Fr(item['claimed_half_width'])
    msgs = []
    # 1
    e1 = all(c * c + s * s == 1 for (_, _, c, s) in sq.values()) and sorted(sq) == sorted(CORE)
    msgs.append('unit direction vectors, 15 squares: %s' % e1)
    # 2
    wmin = None
    for i, w in WALLS:
        V = verts(sq[i])
        if w == 'x0':
            g = min(v[0] for v in V)
        elif w == 'y0':
            g = min(v[1] for v in V)
        elif w == 'xL':
            g = L - max(v[0] for v in V)
        else:
            g = L - max(v[1] for v in V)
        wmin = g if wmin is None else min(wmin, g)
    e2 = wmin >= 0
    msgs.append('eight wall conditions, smallest slack %.3e: %s' % (float(wmin), e2))
    # 3
    pmin = min(separated(sq[i], sq[j]) for i, j in PAIRS)
    e3 = pmin >= 0
    msgs.append('14 pairs have disjoint interiors, smallest separation %.3e: %s' % (float(pmin), e3))
    # 4
    d = 2 * L - 7
    e4 = d > 0 and d * d < 18
    u_lo = Fr(7, 2) + Fr(3, 2) * S2_LO
    msgs.append('L = %s = %.10f < U: %s ; U - L > %.6e' % (item['L'], float(L), e4, float(u_lo - L)))
    # 5
    slides = {int(k): Fr(v) for k, v in item.get('centre_slides', {}).items()}
    dmax = Fr(0)
    for i in CORE:
        (ax, bx), (ay, by) = REF[i]
        if i in slides:
            (sax, sbx), (say, sby) = SLIDE[i]
            ax, bx = ax + slides[i] * sax, bx + slides[i] * sbx
            ay, by = ay + slides[i] * say, by + slides[i] * sby
        for val, (a, b) in ((sq[i][0], (ax, bx)), (sq[i][1], (ay, by))):
            lo, hi = interval(a, b)
            dmax = max(dmax, abs(val - lo), abs(val - hi))
    sin_r_lower = r - r ** 3 / 6
    amax_ok = True
    for i in CORE:
        _, _, c, s = sq[i]
        if i in TILTED:
            # deviation phi from pi/4: sin phi = (s - c)/sqrt2, cos phi = (s + c)/sqrt2 > 0
            amax_ok = amax_ok and (s + c > 0) and ((s - c) ** 2 <= 2 * sin_r_lower ** 2)
        else:
            amax_ok = amax_ok and (c > 0) and (abs(s) <= sin_r_lower)
    e5 = dmax <= r and amax_ok
    msgs.append('all centre coordinates within %s of the %s (largest deviation < %.6f), all angles within %s rad: %s'
                % (item['claimed_half_width'], item['centre'], float(dmax) + 1e-12, item['claimed_half_width'], e5))
    return e1 and e2 and e3 and e4 and e5, msgs


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else 'counterexamples.json'
    with open(path) as fh:
        doc = json.load(fh)
    allok = True
    for item in doc['items']:
        ok, msgs = check(item)
        allok = allok and ok
        print('item %s' % item['name'])
        for m in msgs:
            print('   ' + m)
        print('   RESULT: %s' % ('VERIFIED: a core configuration with (W), (D) and side below U' if ok else 'FAILED'))
    print('overall: %s' % ('ALL VERIFIED' if allok else 'SOME CHECK FAILED'))
    return 0 if allok else 1


if __name__ == '__main__':
    sys.exit(main())
