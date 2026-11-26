"""Exact check of packings of n unit squares in a square (agent g1).

Input: a clsearch .cfg file (blocks "cid k S viol u1 u2 u3 u4" + n lines "x y theta").
For each selected block:
  1. theta -> t = tan(theta/2) rounded to a rational with denominator at most 10^12; then
     cos = (1-t^2)/(1+t^2) and sin = 2t/(1+t^2) are exact rationals with cos^2 + sin^2 = 1.
  2. the centres are the binary doubles as exact rationals, multiplied by (1+eps); the side is S(1+eps).
     Unit squares keep their size, so a dilation of the centres opens every gap.
  3. exact separating-axis test of all pairs: on a unit axis w the gap is
     |d.w| - 1/2 - (|u'.w| + |v'.w|)/2, where (u', v') is the frame of the other square; a pair passes
     if one of the four axes has gap >= 0 (interiors disjoint).  Exact wall test: x - h >= 0, S - x - h >= 0
     with h = (|cos| + |sin|)/2, the same for y.
  4. bisection for the smallest eps in [0, 1e-6] at which all conditions hold exactly (60 steps).
  5. exact comparison of the valid side S' with U = (7 + 3 sqrt 2)/2:  S' < U  <=>  2S' <= 7 or (2S'-7)^2 < 18.
A configuration counts as a packing below U only if the last test holds for an exactly valid S'.

Usage: python verify_exact.py file.cfg [k smallest sides, default 10] [side cap, default U - 1e-12]
"""
import math
import sys
from fractions import Fraction as Fr

import g1lib as G

HALF = Fr(1, 2)


def exact_cfg(S, cfg, eps, tden=10 ** 12):
    Q = []
    for x, y, th in cfg:
        th = math.fmod(th, math.pi / 2)
        if th < 0:
            th += math.pi / 2
        t = Fr(math.tan(th / 2)).limit_denominator(tden)
        c = (1 - t * t) / (1 + t * t)
        s = 2 * t / (1 + t * t)
        assert c * c + s * s == 1 and c >= 0 and s >= 0
        Q.append((Fr(x) * (1 + eps), Fr(y) * (1 + eps), c, s))
    return Fr(S) * (1 + eps), Q


def pair_gap(a, b):
    """Largest exact separating gap over the four axes."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    best = None
    for own, oth in ((a, b), (b, a)):
        c, s = own[2], own[3]
        co, so = oth[2], oth[3]
        for wx, wy in ((c, s), (-s, c)):
            ext = (abs(co * wx + so * wy) + abs(-so * wx + co * wy)) / 2
            g = abs(dx * wx + dy * wy) - HALF - ext
            if best is None or g > best:
                best = g
    return best


def check(Sx, Q):
    nbad = 0
    worst = None
    n = len(Q)
    for i in range(n):
        for j in range(i + 1, n):
            g = pair_gap(Q[i], Q[j])
            nbad += g < 0
            if worst is None or g < worst:
                worst = g
    wworst = None
    for x, y, c, s in Q:
        h = (abs(c) + abs(s)) / 2
        for m in (x - h, Sx - x - h, y - h, Sx - y - h):
            nbad += m < 0
            if wworst is None or m < wworst:
                wworst = m
    return nbad, worst, wworst


def below_U(Sx):
    return 2 * Sx <= 7 or (2 * Sx - 7) ** 2 < 18


def smallest_valid(S, cfg):
    """Return (eps, exact side, valid at eps = 0?) or None if not valid even at eps = 1e-6."""
    lo, hi = Fr(0), Fr(1, 10 ** 6)
    Sx, Q = exact_cfg(S, cfg, lo)
    if check(Sx, Q)[0] == 0:
        return lo, Sx, True
    Sx, Q = exact_cfg(S, cfg, hi)
    if check(Sx, Q)[0] != 0:
        return None
    for _ in range(60):
        mid = (lo + hi) / 2
        Sx, Q = exact_cfg(S, cfg, mid)
        if check(Sx, Q)[0] == 0:
            hi = mid
        else:
            lo = mid
    Sx, Q = exact_cfg(S, cfg, hi)
    assert check(Sx, Q)[0] == 0
    return hi, Sx, False


def main():
    path = sys.argv[1]
    k = int(sys.argv[2]) if len(sys.argv) > 2 else 10
    cap = float(sys.argv[3]) if len(sys.argv) > 3 else G.U - 1e-12
    blocks = sorted(G.read_cfg(path), key=lambda b: b[2])
    sel = [b for b in blocks if b[2] < cap][:k]
    print(f"{path}: {len(blocks)} configurations, {sum(1 for b in blocks if b[2] < cap)} with reported side below the cap {cap!r}; checking {len(sel)}")
    anybelow = False
    for cid, kk, S, viol, un, cfg in sel:
        r = smallest_valid(S, cfg)
        if r is None:
            print(f"class {cid} {un} start {kk}: reported S-U {S - G.U:+.3e} viol {viol:.1e}: not valid even at eps = 1e-6")
            continue
        eps, Sx, at0 = r
        b = below_U(Sx)
        anybelow = anybelow or b
        print(f"class {cid} {un} start {kk}: reported S-U {S - G.U:+.3e} viol {viol:.1e}; smallest valid dilation {float(eps):.3e}; "
              f"exact valid side S'-U {float(Sx) - G.U:+.3e}; (2S'-7)^2-18 = {float((2 * Sx - 7) ** 2 - 18):+.3e}; S' < U exactly: {b}")
    print("ANY EXACTLY VALID SIDE BELOW U:", anybelow)


if __name__ == "__main__":
    main()
