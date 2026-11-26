"""f1lib.py -- shared code of agent f1 (endgame pilot).

Geometry of the Core Lemma (catalogue, slide directions, regions N(T, rho, delta)), board
symmetries, nearest-mark classification, loading of the side-U configurations.  Floating point
unless stated otherwise.  Written from LEMMA.md Sections 1 and 6 of agent b2.
"""
import glob
import json
import math
import os
from fractions import Fraction as Fr

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
SQ = os.path.dirname(HERE)
SQ2 = math.sqrt(2.0)
U = (7 + 3 * SQ2) / 2
CFG = os.path.join(HERE, 'cfg_n26master_56214_10000.json')

# ---- core roles (indices of agent a1) -------------------------------------------------------
ROLES = [0, 1, 3, 4, 6, 7, 9, 10, 12, 14, 15, 16, 18, 22, 24]
KIND = {0: 'A', 3: 'A', 6: 'A', 9: 'A', 1: 'B', 4: 'B', 7: 'B', 10: 'B', 22: 'C', 24: 'C', 15: 'Z',
        12: 'T', 18: 'T', 14: 'T', 16: 'T'}
TILTED = {12, 14, 15, 16, 18}
Z0 = (5 / 4 + 3 * SQ2 / 4, 7 / 4 + 3 * SQ2 / 4)
CAT = {0: (0.5, 0.5), 3: (U - 1.5, 0.5), 6: (0.5, U - 0.5), 9: (U - 1.5, U - 0.5),
       1: (0.5, 1.5), 4: (U - 1.5, 1.5), 7: (0.5, U - 1.5), 10: (U - 1.5, U - 1.5),
       22: (U - 0.5, 1.5), 24: (U - 0.5, U - 1.5), 15: Z0,
       12: (Z0[0] - 1 / SQ2, Z0[1] - 1 / SQ2), 18: (Z0[0] + 1 / SQ2, Z0[1] + 1 / SQ2),
       14: (Z0[0] - 1 / SQ2, Z0[1] + 1 / SQ2), 16: (Z0[0] + 1 / SQ2, Z0[1] - 1 / SQ2)}
SLIDE = {0: (1, 0), 3: (-1, 0), 6: (1, 0), 9: (-1, 0), 22: (0, 1), 24: (0, -1),
         12: (-1 / SQ2, 1 / SQ2), 18: (1 / SQ2, -1 / SQ2), 14: (-1 / SQ2, -1 / SQ2), 16: (1 / SQ2, 1 / SQ2)}
# relabelling of the roles under the reflection y -> U - y, which maps the catalogue core to itself
FY_ROLE = {0: 6, 6: 0, 1: 7, 7: 1, 3: 9, 9: 3, 4: 10, 10: 4, 12: 14, 14: 12, 16: 18, 18: 16, 22: 24, 24: 22, 15: 15}

# ---- verified instances of Theorem 2 (and hypothetical ones) --------------------------------
INSTANCES = {
    # name: (rho = delta, slides A, C, T, status)
    'family_isotropic': (0.035, (0.0, 0.30), (0.0, 0.63), (0.0, 0.21), 'verified (b2, d1)'),
    'family_ext': (0.035, (0.0, 0.33), (0.0, 0.63), (0.0, 0.24), 'verified (d1, b2 verifier)'),
    'wide_isotropic': (0.0235, (-0.05, 0.50), (-0.05, 0.70), (-0.05, 0.60), 'verified (b2, d1)'),
    'wide_ext': (0.02, (-0.05, 0.63), (-0.05, 0.70), (-0.05, 0.60), 'verified (d1, b2 verifier)'),
}


def hypothetical(tol, base='family_ext'):
    r, a, c, t, _ = INSTANCES[base]
    return (tol, a, c, t, 'HYPOTHETICAL (not verified)')


# ---- symmetries of a square [0, S]^2 --------------------------------------------------------
SYMS = [(sw, fx, fy) for sw in (0, 1) for fx in (0, 1) for fy in (0, 1)]


def sym_apply(g, P, S):
    """P: (n,3) array of (x, y, theta); g = (swap, fx, fy): first swap, then flips."""
    sw, fx, fy = g
    Q = np.array(P, dtype=float, copy=True)
    if sw:
        Q[:, 0], Q[:, 1] = P[:, 1].copy(), P[:, 0].copy()
        Q[:, 2] = math.pi / 2 - P[:, 2]
    if fx:
        Q[:, 0] = S - Q[:, 0]
        Q[:, 2] = -Q[:, 2]
    if fy:
        Q[:, 1] = S - Q[:, 1]
        Q[:, 2] = -Q[:, 2]
    return Q


def sym_point(g, p, S):
    sw, fx, fy = g
    x, y = (p[1], p[0]) if sw else (p[0], p[1])
    return (S - x if fx else x, S - y if fy else y)


def sym_inverse(g):
    sw, fx, fy = g
    return (sw, fy, fx) if sw else (sw, fx, fy)


def sym_point_inv(g, p, S):
    return sym_point(sym_inverse(g), p, S)


def fold(a):
    return np.mod(a + math.pi / 4, math.pi / 2) - math.pi / 4


# ---- marks and classes ------------------------------------------------------------------------
def load_cfg(path=CFG):
    d = json.load(open(path))
    L = Fr(d['L'])
    marks = [(Fr(x), Fr(y)) for x, y in d['marks']]
    return L, Fr(d['rho']), marks


def half_turn_perm(marks, L):
    idx = {p: i for i, p in enumerate(marks)}
    return [idx[(L - x, L - y)] for (x, y) in marks]


def owners(P, marksf):
    """nearest mark (own norm) of every square; returns (owner array, largest distance, smallest gap to 2nd)."""
    M = np.asarray(marksf)
    dx = M[None, :, 0] - P[:, None, 0]
    dy = M[None, :, 1] - P[:, None, 1]
    c = np.cos(P[:, 2])[:, None]
    s = np.sin(P[:, 2])[:, None]
    n = np.maximum(np.abs(dx * c + dy * s), np.abs(-dx * s + dy * c))
    o = n.argmin(axis=1)
    srt = np.sort(n, axis=1)
    return o, float(srt[:, 0].max()), float((srt[:, 1] - srt[:, 0]).min())


# ---- side-U configurations of the search ------------------------------------------------------
def load_configs(rundir=None, target=U, tol=1e-6):
    rundir = rundir or os.path.join(SQ, 'a2_search', 'runs')
    out = []
    for path in sorted(glob.glob(os.path.join(rundir, '*.cfg'))):
        lines = open(path).read().split('\n')
        i = 0
        while i + 26 < len(lines):
            h = lines[i].split()
            if len(h) != 3:
                i += 1
                continue
            try:
                S, viol = float(h[1]), float(h[2])
                body = [tuple(map(float, lines[i + 1 + k].split())) for k in range(26)]
            except ValueError:
                i += 1
                continue
            if any(len(b) != 3 for b in body):
                i += 1
                continue
            i += 27
            if abs(S - target) < tol and viol < 1e-9:
                out.append((os.path.basename(path) + '#' + h[0], S, np.array(body)))
    return out


# ---- matching to the catalogue ----------------------------------------------------------------
C0 = np.array([CAT[i] for i in ROLES])
ANG0 = np.array([math.pi / 4 if i in TILTED else 0.0 for i in ROLES])
MATCH_RANGES = {'A': (-0.05, 0.63), 'C': (-0.05, 0.70), 'T': (-0.05, 0.60)}


def deviations(Q, ranges=MATCH_RANGES):
    """Q: (n,3) in the catalogue frame [0,U]^2.  devc[k, j]: centre deviation (max norm, minimised over
    the slide of role k in its range) of square j from role k; deva: angle deviation; t: unclipped slide."""
    n = Q.shape[0]
    dx = Q[None, :, 0] - C0[:, None, 0]
    dy = Q[None, :, 1] - C0[:, None, 1]
    deva = np.abs(fold(Q[None, :, 2] - ANG0[:, None]))
    devc = np.empty((len(ROLES), n))
    tp = np.zeros((len(ROLES), n))
    for k, i in enumerate(ROLES):
        kind = KIND[i]
        if kind in ('B', 'Z'):
            devc[k] = np.maximum(np.abs(dx[k]), np.abs(dy[k]))
            continue
        sx, sy = SLIDE[i]
        lo, hi = ranges[kind]
        if sy == 0:
            t = dx[k] * sx
            tc = np.clip(t, lo, hi)
            devc[k] = np.maximum(np.abs(t - tc), np.abs(dy[k]))
        elif sx == 0:
            t = dy[k] * sy
            tc = np.clip(t, lo, hi)
            devc[k] = np.maximum(np.abs(dx[k]), np.abs(t - tc))
        else:
            t = dx[k] * sx + dy[k] * sy          # projection on the unit slide direction
            tc = np.clip(t, lo, hi)
            devc[k] = np.maximum(np.abs(dx[k] - tc * sx), np.abs(dy[k] - tc * sy))
        tp[k] = t
    return devc, deva, tp


def match(Q, ranges=MATCH_RANGES):
    """role -> square by row-wise argmin of max(devc, deva); returns (assignment, r, slides) or None."""
    devc, deva, tp = deviations(Q, ranges)
    cost = np.maximum(devc, deva)
    arg = cost.argmin(axis=1)
    if len(set(arg.tolist())) != len(arg):
        return None
    k = np.arange(len(arg))
    return arg, float(cost[k, arg].max()), tp[k, arg]


# ---- per-square sets of a region N(T, rho, delta) in the catalogue frame ----------------------
def role_polygon(role, inst, shrink=0.0):
    """Convex polygon (ccw list of vertices) of admissible centres of the role in the catalogue frame:
    { c : |c - (cat + t d)|_inf <= rho for some t in T_role }, shrunk by `shrink` on every side."""
    rho, TA, TC, TT, _ = inst
    r = rho - shrink
    cx, cy = CAT[role]
    kind = KIND[role]
    if kind in ('B', 'Z'):
        return [(cx - r, cy - r), (cx + r, cy - r), (cx + r, cy + r), (cx - r, cy + r)]
    lo, hi = {'A': TA, 'C': TC, 'T': TT}[kind]
    sx, sy = SLIDE[role]
    p0 = (cx + lo * sx, cy + lo * sy)
    p1 = (cx + hi * sx, cy + hi * sy)
    pts = [(p[0] + a, p[1] + b) for p in (p0, p1) for a in (-r, r) for b in (-r, r)]
    return convex_hull(pts)


def convex_hull(pts):
    pts = sorted(set(pts))
    if len(pts) < 3:
        return pts

    def cr(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    lo = []
    for p in pts:
        while len(lo) >= 2 and cr(lo[-2], lo[-1], p) <= 1e-15:
            lo.pop()
        lo.append(p)
    up = []
    for p in reversed(pts):
        while len(up) >= 2 and cr(up[-2], up[-1], p) <= 1e-15:
            up.pop()
        up.append(p)
    return lo[:-1] + up[:-1]


def halfplanes(poly):
    """ccw polygon -> list of (a, b, c) with a x + b y <= c inside, (a, b) a unit outward normal."""
    out = []
    n = len(poly)
    for k in range(n):
        p, q = poly[k], poly[(k + 1) % n]
        a, b = q[1] - p[1], p[0] - q[0]
        ln = math.hypot(a, b)
        a, b = a / ln, b / ln
        out.append((a, b, a * p[0] + b * p[1]))
    return out
