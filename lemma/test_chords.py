"""Numerical tests of the three chord inequalities of the proof, each in isolation.

For random angles and offsets the squares are pushed into contact, so that the left-hand side of
the inequality takes its smallest possible value for those angles, and the inequality is evaluated
whenever its hypotheses hold.  Floating point; a sanity check of the derivation, not a proof.

(a) stack, vertical:  Y(p) >= s sin b + cos b (1 + sec(b - bA))      [A on the floor, B on A]
(b) stack, horizontal: X(p) >= -s' sin b + cos b (1 + sec(b - bC))   [C on the wall, B against C]
(c) diagonal:          (z - p).w0 >= sec psi + (sec phi)/2 + a tan phi   [arm T against Z, point p against T]

usage: python test_chords.py <seed> <samples>
"""
import sys
import numpy as np
from core_geom import e_, f_, vertices, separation

seed = int(sys.argv[1]) if len(sys.argv) > 1 else 1
N = int(sys.argv[2]) if len(sys.argv) > 2 else 20000
rng = np.random.default_rng(seed)


def push(fixed, moving_xy, th, direction, lo=-3.0, hi=3.0):
    """Smallest shift t in [lo, hi] such that the moving square at moving_xy + t*direction is
    disjoint from the fixed square for all larger shifts up to hi (bisection on the last overlap)."""
    d = np.asarray(direction, float)

    def sep(t):
        c = moving_xy + t * d
        return separation(fixed, (c[0], c[1], th))
    # the squares are disjoint at hi and overlap somewhere below; find the largest t with overlap
    ts = np.linspace(lo, hi, 601)
    ov = [t for t in ts if sep(t) < 0]
    if not ov:
        return None
    a = max(ov)
    b = a + (hi - lo) / 600
    for _ in range(60):
        m = 0.5 * (a + b)
        if sep(m) < 0:
            a = m
        else:
            b = m
    return b


worst = dict(a=np.inf, b=np.inf, c=np.inf)
count = dict(a=0, b=0, c=0)
for it in range(N):
    # ---------------- (a) and (b): A (or C) against a wall, B pushed against it ----------------
    b = rng.uniform(-0.45, 0.45)
    bA = rng.uniform(-0.45, 0.45)
    g = b - bA
    for which in ('a', 'b'):
        if which == 'a':
            # A rests on the floor Y >= 0 ; B is pushed down onto A
            VA = vertices((0.0, 0.0), bA)
            A = (0.0, -VA[:, 1].min(), bA)
            xB = rng.uniform(-1.0, 1.0)
            t = push(A, np.array([xB, 0.0]), b, (0.0, 1.0))
            if t is None:
                continue
            cB = np.array([xB, t])
            p = cB + 0.5 * (e_(b) + f_(b))
            D = cB - np.array(A[:2])
            for s in rng.uniform(0, 1, 6):
                # hypotheses: line through p - s e parallel to f traverses A, A below B
                dist = abs(D @ e_(b) + 0.5 - s)
                if dist < (np.cos(g) - abs(np.sin(g))) / 2 - 1e-9 and D @ f_(bA) + (0.5 - s) * np.sin(g) > 0:
                    slack = p[1] - (s * np.sin(b) + np.cos(b) * (1 + 1 / np.cos(g)))
                    worst['a'] = min(worst['a'], slack)
                    count['a'] += 1
        else:
            # C rests on the wall X >= 0 ; B is pushed left onto C
            VC = vertices((0.0, 0.0), bA)
            C = (-VC[:, 0].min(), 0.0, bA)
            yB = rng.uniform(-1.0, 1.0)
            t = push(C, np.array([0.0, yB]), b, (1.0, 0.0))
            if t is None:
                continue
            cB = np.array([t, yB])
            p = cB + 0.5 * (e_(b) + f_(b))
            D = cB - np.array(C[:2])
            for s in rng.uniform(0, 1, 6):
                dist = abs(D @ f_(b) + 0.5 - s)
                if dist < (np.cos(g) - abs(np.sin(g))) / 2 - 1e-9 and D @ e_(bA) - (0.5 - s) * np.sin(g) > 0:
                    slack = p[0] - (-s * np.sin(b) + np.cos(b) * (1 + 1 / np.cos(g)))
                    worst['b'] = min(worst['b'], slack)
                    count['b'] += 1
    # ---------------- (c): Z = Q(0, pi/4 + phi); line { a w0perp + r w0 } with the fixed direction w0
    phi = rng.uniform(-0.45, 0.45)
    psi = rng.uniform(-0.45, 0.45)
    w0 = np.array([1.0, 1.0]) / np.sqrt(2)
    w0p = np.array([-1.0, 1.0]) / np.sqrt(2)
    Z = (0.0, 0.0, np.pi / 4 + phi)
    off = rng.uniform(-1.0, 1.0)
    t = push(Z, off * w0p, np.pi / 4 + psi, -w0)     # arm centre = off*w0p - t*w0, pushed towards Z
    if t is None:
        continue
    cT = off * w0p - t * w0
    a = rng.uniform(-0.1, 0.6)                       # signed distance (p - z).w0perp of the line from z
    eT = e_(np.pi / 4 + psi)
    r_mid = ((cT - a * w0p) @ eT) / np.cos(psi)      # chord midpoint of T on the line
    r_in = r_mid - 0.5 / np.cos(psi)                 # first point of the chord: closest admissible p
    p = a * w0p + r_in * w0
    r_Z = ((-p) @ e_(np.pi / 4 + phi)) / np.cos(phi)
    r_T = ((cT - p) @ eT) / np.cos(psi)
    hyp = (0 < a < (np.cos(phi) - abs(np.sin(phi))) / 2 - 1e-9
           and abs((p - cT) @ w0p) < (np.cos(psi) - abs(np.sin(psi))) / 2 - 1e-9
           and 0 < r_T < r_Z)
    if hyp:
        lhs = (-p) @ w0
        worst['c'] = min(worst['c'], lhs - (1 / np.cos(psi) + 0.5 / np.cos(phi) + a * np.tan(phi)))
        count['c'] += 1
print('samples with hypotheses satisfied:', count)
print('smallest slack of each chord inequality (should be >= 0 up to rounding):', {k: float(v) for k, v in worst.items()})
