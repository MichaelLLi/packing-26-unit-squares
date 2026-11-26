"""exact_check.py -- independent exact verifier for a packing of n unit squares in a square of side S.

Written separately from the search engine (sqpack.cpp); it shares no code with it.

Input: a text file with one block:  first line  "<id> <S> <viol>"  (or just "<S>"), then n lines "x y theta"
(centre and rotation angle in radians, as printed by the engine).

Method (all arithmetic in Python fractions, no floating point after the conversion step):
  1. theta_i -> rational t_i = tan(theta_i/2) rounded to a rational with bounded denominator;
     cos_i = (1-t^2)/(1+t^2), sin_i = 2t/(1+t^2) are then exact rationals with cos^2+sin^2 = 1.
  2. centres -> exact rationals (the binary doubles themselves), multiplied by (1+eps) with a rational eps;
     the side is the rational S' = S_float*(1+eps) + pad.  eps and pad are reported.
  3. every one of the n(n-1)/2 pairs is tested with the separating-axis theorem on exact corner
     coordinates: for each of the four edge directions, project all eight corners and compare intervals.
     The pair passes if some axis has a non-negative gap; the largest gap (scaled to unit axis; axes are
     exact unit vectors) is the pair margin.
  4. every corner of every square is tested against the four walls (4n wall conditions on the extreme corners).
  5. the side is compared with U = (7+3*sqrt(2))/2 exactly:  S' < U  <=>  2S' > 7 and (2S'-7)^2 < 18.
Exit status 0 and "VALID" only if every pair margin and wall margin is >= 0 exactly.
"""
import sys, math
from fractions import Fraction as Fr


def load(path, block=0):
    toks = open(path).read().split('\n')
    lines = [l.split() for l in toks if l.strip()]
    blocks = []
    i = 0
    while i < len(lines):
        head = lines[i]
        S = float(head[1]) if len(head) >= 2 else float(head[0])
        i += 1
        sq = []
        while i < len(lines) and len(lines[i]) == 3 and not (len(sq) > 0 and _is_header(lines[i])):
            sq.append(tuple(float(z) for z in lines[i]))
            i += 1
        blocks.append((S, sq))
    return blocks[block]


def _is_header(tok):
    # header lines "<id> <S> <viol>" have an integer first token and an exponent-format third token
    return tok[0].isdigit() and ('e' in tok[2].lower()) and ('.' not in tok[0])


def exact_packing(S, sq, eps=Fr(0), pad=Fr(0), tden=10**9):
    """return rational side, list of (cx, cy, c, s) rationals"""
    out = []
    for (x, y, th) in sq:
        th = math.fmod(th, math.pi / 2)
        t = Fr(math.tan(th / 2)).limit_denominator(tden)
        c = (1 - t * t) / (1 + t * t)
        s = 2 * t / (1 + t * t)
        assert c * c + s * s == 1
        out.append((Fr(x) * (1 + eps), Fr(y) * (1 + eps), c, s))
    Sx = Fr(S) * (1 + eps) + pad
    return Sx, out


def corners(q):
    cx, cy, c, s = q
    h = Fr(1, 2)
    res = []
    for a, b in ((1, 1), (1, -1), (-1, -1), (-1, 1)):
        res.append((cx + h * (a * c - b * s), cy + h * (a * s + b * c)))
    return res


def pair_margin(q1, q2):
    """largest separating gap over the four edge directions (exact); >= 0 means interiors are disjoint"""
    P1, P2 = corners(q1), corners(q2)
    best = None
    for q in (q1, q2):
        c, s = q[2], q[3]
        for (ax, ay) in ((c, s), (-s, c)):       # exact unit vectors
            p1 = [px * ax + py * ay for (px, py) in P1]
            p2 = [px * ax + py * ay for (px, py) in P2]
            gap = max(min(p2) - max(p1), min(p1) - max(p2))
            if best is None or gap > best:
                best = gap
    return best


def check(Sx, Q, verbose=True):
    n = len(Q)
    worst_pair = None
    npairs = 0
    nbad = 0
    for i in range(n):
        for j in range(i + 1, n):
            m = pair_margin(Q[i], Q[j])
            npairs += 1
            if m < 0:
                nbad += 1
            if worst_pair is None or m < worst_pair[0]:
                worst_pair = (m, i, j)
    worst_wall = None
    nwall = 0
    for i in range(n):
        P = corners(Q[i])
        xs = [p[0] for p in P]
        ys = [p[1] for p in P]
        for m in (min(xs), Sx - max(xs), min(ys), Sx - max(ys)):
            nwall += 1
            if m < 0:
                nbad += 1
            if worst_wall is None or m < worst_wall[0]:
                worst_wall = (m, i)
    return dict(n=n, npairs=npairs, nwall=nwall, nbad=nbad, worst_pair=worst_pair, worst_wall=worst_wall)


def below_U(Sx):
    """exact test S < (7+3 sqrt 2)/2"""
    return (2 * Sx <= 7) or ((2 * Sx - 7) ** 2 < 18)


def main():
    path = sys.argv[1]
    block = int(sys.argv[2]) if len(sys.argv) > 2 else 0
    eps = Fr(sys.argv[3]) if len(sys.argv) > 3 else Fr(1, 10**9)
    pad = Fr(sys.argv[4]) if len(sys.argv) > 4 else Fr(0)
    S, sq = load(path, block)
    Sx, Q = exact_packing(S, sq, eps, pad)
    r = check(Sx, Q)
    U = (7 + 3 * math.sqrt(2)) / 2
    print("n = %d, pairs tested = %d, wall conditions = %d" % (r['n'], r['npairs'], r['nwall']))
    print("float side S = %.15f, eps = %s, pad = %s" % (S, eps, pad))
    print("rational side S' = %.15f  (S' - U = %.3e)" % (float(Sx), float(Sx) - U))
    print("exact test S' < U  [(2S'-7)^2 < 18]: %s   ((2S'-7)^2 - 18 = %.3e)" % (below_U(Sx), float((2 * Sx - 7) ** 2 - 18)))
    print("smallest pair margin  = %.3e  (squares %d,%d)" % (float(r['worst_pair'][0]), r['worst_pair'][1], r['worst_pair'][2]))
    print("smallest wall margin  = %.3e  (square %d)" % (float(r['worst_wall'][0]), r['worst_wall'][1]))
    print("violated conditions   = %d" % r['nbad'])
    ok = (r['nbad'] == 0)
    print("VALID" if ok else "INVALID")
    if ok:
        print("RESULT: valid packing; for n = 26 its rational side is %s the record U" % ("BELOW" if below_U(Sx) else "not below"))
    sys.exit(0 if ok else 2)


if __name__ == '__main__':
    main()
