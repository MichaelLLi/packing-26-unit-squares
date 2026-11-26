"""d1_census.py -- task D: how much of the known side-U family lies in the verified regions.

For every side-U configuration (four exact coordinate sets, the 330 samples of a1_local,
the side-U configurations of the search a2_search) the program tries the 8 symmetries
of the container and all assignments of 15 of the 26 squares to the 15 core roles, and
reports
  * for each instance of Table 2: is the configuration in N(T, rho, delta) ?
  * r_free: the smallest uniform tolerance for which it lies in N with the slides free
    in the (closed) ranges of Proposition 4,
  * the slides of the ten sliding squares.
Output: census_configs.json (one record per configuration), census_summary.txt.
"""
import sys
import os
import glob
import json
import math
from fractions import Fraction as Fr

import numpy as np
from scipy.optimize import linear_sum_assignment

import d1_geom as G

U = G.U_FLOAT
SQ2 = G.SQ2
A1 = r'D:\square_packing\sq26\a1_local'
A2 = r'D:\square_packing\sq26\a2_search'
CERT = r'D:\square_packing\sq26\b2_core_lemma\region_certificate.json'

ROLES = G.CORE                                    # role = core index of a1_local
C0 = np.array([G.cat_float(i) for i in ROLES])
ANG0 = np.array([G.cat_angle_float(i) for i in ROLES])
SD = np.array([G.slide_dir_float(i) for i in ROLES])
ROLE_KIND = [G.ROLE[i] for i in ROLES]
CRIT = (2 - SQ2) / 4
PROP4 = dict(A=(-1.0, 1.0), C=(-1.0, 1.0), T=(-CRIT, (2 + SQ2) / 4))
T_FAM = dict(A=(0.0, 0.30), C=(0.0, 0.63), T=(0.0, 0.21))
T_WIDE = dict(A=(-0.05, 0.50), C=(-0.05, 0.70), T=(-0.05, 0.60))


def load_instances():
    with open(CERT) as fh:
        data = json.load(fh)
    out = []
    for it in data['instances']:
        out.append(dict(name=it['name'],
                        rho={k: float(Fr(v)) for k, v in it['rho'].items()},
                        delta={k: float(Fr(v)) for k, v in it['delta'].items()},
                        slides={k: (float(Fr(v[0])), float(Fr(v[1]))) for k, v in it['slides'].items()}))
    return out


def fold(a):
    """representative in (-pi/4, pi/4] modulo pi/2"""
    a = np.mod(a + math.pi / 4, math.pi / 2) - math.pi / 4
    return a


def symmetries(P, S):
    """P: (26,3) array (x, y, theta); yields (name, transformed copy) for the 8 symmetries
    of the container [0,S]^2"""
    out = []
    for swap in (0, 1):
        for fx in (0, 1):
            for fy in (0, 1):
                Q = P.copy()
                if swap:
                    Q[:, 0], Q[:, 1] = P[:, 1].copy(), P[:, 0].copy()
                    Q[:, 2] = math.pi / 2 - P[:, 2]
                if fx:
                    Q[:, 0] = S - Q[:, 0]
                    Q[:, 2] = -Q[:, 2]
                if fy:
                    Q[:, 1] = S - Q[:, 1]
                    Q[:, 2] = -Q[:, 2]
                out.append(('s%d%d%d' % (swap, fx, fy), Q))
    return out


def deviations(Q, slides):
    """Q: (n,3).  For every role k and square j: the centre deviation (coordinate-wise,
    minimised over the slide in its range), the angle deviation and the unclipped slide.
    Returns devc (15,n), deva (15,n), tproj (15,n)."""
    n = Q.shape[0]
    dx = Q[None, :, 0] - C0[:, None, 0]
    dy = Q[None, :, 1] - C0[:, None, 1]
    deva = np.abs(fold(Q[None, :, 2] - ANG0[:, None]))
    devc = np.empty((len(ROLES), n))
    tproj = np.zeros((len(ROLES), n))
    for k, i in enumerate(ROLES):
        kind = ROLE_KIND[k]
        sx, sy = SD[k]
        if kind in ('B', 'Z'):
            devc[k] = np.maximum(np.abs(dx[k]), np.abs(dy[k]))
            continue
        lo, hi = slides[kind]
        if sy == 0:               # slide along x
            t = dx[k] * sx
            tc = np.clip(t, lo, hi)
            devc[k] = np.maximum(np.abs(t - tc), np.abs(dy[k]))
        elif sx == 0:
            t = dy[k] * sy
            tc = np.clip(t, lo, hi)
            devc[k] = np.maximum(np.abs(t - tc), np.abs(dx[k]))
        else:                     # diagonal slide, d = (sx, sy) with |sx| = |sy| = 1/sqrt2
            u = dx[k] / sx        # the slide that would match the x coordinate
            v = dy[k] / sy
            t = 0.5 * (u + v)
            tc = np.clip(t, lo, hi)
            devc[k] = np.maximum(np.abs(u - tc), np.abs(v - tc)) / SQ2
        tproj[k] = t
    return devc, deva, tproj


def best_assignment(cost):
    """rows = roles, columns = squares; minimise the largest cost (bottleneck).  The
    row-wise argmin is used when it is injective; otherwise a linear assignment on a
    steep power of the cost."""
    arg = cost.argmin(axis=1)
    if len(set(arg.tolist())) == len(arg):
        return arg, cost[np.arange(len(arg)), arg].max()
    c = np.minimum(cost, 10.0)
    r, cidx = linear_sum_assignment(c ** 6)
    val = cost[r, cidx].max()
    # bottleneck refinement: try thresholds
    vals = np.unique(cost[cost <= val])
    lo, hi = 0, len(vals) - 1
    best = (cidx, val)
    while lo < hi:
        mid = (lo + hi) // 2
        thr = vals[mid]
        cc = np.where(cost <= thr, 0.0, 1.0)
        r2, c2 = linear_sum_assignment(cc)
        if cc[r2, c2].sum() == 0:
            best = (c2, thr)
            hi = mid
        else:
            lo = mid + 1
    return best[0], float(best[1])


def analyse(P, S, instances):
    """P: (26,3) configuration, S its side.  Returns a record."""
    rec = {}
    syms = symmetries(P, S)
    # --- free slides (Proposition 4 ranges)
    best = None
    for name, Q in syms:
        devc, deva, tproj = deviations(Q, PROP4)
        cost = np.maximum(devc, deva)
        arg, val = best_assignment(cost)
        if best is None or val < best[0]:
            best = (val, name, arg, tproj[np.arange(15), arg], devc[np.arange(15), arg], deva[np.arange(15), arg])
    rec['r_free'] = float(best[0])
    rec['sym_free'] = best[1]
    rec['assign_free'] = [int(a) for a in best[2]]
    rec['slides_free'] = {str(ROLES[k]): float(best[3][k]) for k in range(15) if ROLE_KIND[k] in 'ACT'}
    rec['devc_free'] = float(best[4].max())
    rec['deva_free'] = float(best[5].max())
    # --- family and wide slide ranges, isotropic tolerance needed
    for tag, sl in (('fam', T_FAM), ('wide', T_WIDE)):
        b = None
        for name, Q in syms:
            devc, deva, tproj = deviations(Q, sl)
            cost = np.maximum(devc, deva)
            arg, val = best_assignment(cost)
            if b is None or val < b[0]:
                b = (val, name, arg, tproj[np.arange(15), arg], devc[np.arange(15), arg], deva[np.arange(15), arg])
        rec['r_' + tag] = float(b[0])
        rec['sym_' + tag] = b[1]
        rec['assign_' + tag] = [int(a) for a in b[2]]
        rec['slides_' + tag] = {str(ROLES[k]): float(b[3][k]) for k in range(15) if ROLE_KIND[k] in 'ACT'}
    # --- each instance of Table 2 (normalised cost <= 1)
    cov = {}
    for inst in instances:
        rho = np.array([inst['rho'][kd] for kd in ROLE_KIND])
        dl = np.array([inst['delta'][kd] for kd in ROLE_KIND])
        b = None
        for name, Q in syms:
            devc, deva, tproj = deviations(Q, inst['slides'])
            cost = np.maximum(devc / rho[:, None], deva / dl[:, None])
            arg, val = best_assignment(cost)
            if b is None or val < b:
                b = val
        cov[inst['name']] = float(b)
    rec['norm'] = cov
    return rec


# ---------------------------------------------------------------------------
# loaders
# ---------------------------------------------------------------------------
def load_exact():
    out = []
    for nm in ('nine_tilt_sym', 'nine_tilt_split', 'nine_tilt_stack', 'seven_tilt'):
        with open(os.path.join(A1, 'coords_%s.json' % nm)) as fh:
            d = json.load(fh)
        P = np.zeros((26, 3))
        for sq in d['squares']:
            i = sq['index']
            P[i, 0] = float(Fr(sq['cx_a'])) + float(Fr(sq['cx_b'])) * SQ2
            P[i, 1] = float(Fr(sq['cy_a'])) + float(Fr(sq['cy_b'])) * SQ2
            P[i, 2] = math.radians(float(sq['angle_deg']))
        out.append(dict(source='a1_exact', name=nm, side=U, viol=0.0, P=P))
    return out


def load_a1_samples():
    out = []
    for f in sorted(glob.glob(os.path.join(A1, 'explore_*.json'))):
        with open(f) as fh:
            d = json.load(fh)
        for smp in d['samples']:
            P = np.zeros((26, 3))
            P[:, :2] = np.array(smp['c'])
            P[:, 2] = np.array(smp['th'])
            out.append(dict(source='a1_samples', name='%s#%d' % (os.path.basename(f)[:-5], smp['sample']),
                            side=U, viol=float(smp['viol']), P=P))
    return out


def parse_cfg(path):
    blocks = []
    with open(path) as fh:
        lines = fh.read().split('\n')
    k = 0
    n = len(lines)
    while k < n:
        parts = lines[k].split()
        if len(parts) != 3:
            k += 1
            continue
        try:
            ident = parts[0]
            side = float(parts[1])
            viol = float(parts[2])
            rows = [lines[k + 1 + j].split() for j in range(26)]
            if any(len(r) != 3 for r in rows):
                k += 1
                continue
            P = np.array([[float(v) for v in r] for r in rows])
        except (ValueError, IndexError):
            k += 1
            continue
        blocks.append((ident, side, viol, P))
        k += 27
    return blocks


def load_search(max_side_dev=1e-6, max_viol=1e-9):
    out = []
    counts = {}
    for f in sorted(glob.glob(os.path.join(A2, 'runs', '*.cfg'))):
        base = os.path.basename(f)[:-4]
        nall = 0
        nU = 0
        for ident, side, viol, P in parse_cfg(f):
            nall += 1
            if abs(side - U) <= max_side_dev and viol < max_viol:
                nU += 1
                out.append(dict(source='a2_runs', name='%s#%s' % (base, ident), side=side, viol=viol, P=P))
        counts[base] = (nall, nU)
    return out, counts


def load_best():
    out = []
    for f in sorted(glob.glob(os.path.join(A2, 'best_configs', 'U_tilted_*.txt'))) + \
            [os.path.join(A2, 'best_configs', 'side_5.621320.txt')]:
        for ident, side, viol, P in parse_cfg(f):
            out.append(dict(source='a2_best', name=os.path.basename(f)[:-4], side=side, viol=viol, P=P))
    return out


def main():
    instances = load_instances()
    items = load_exact() + load_a1_samples() + load_best()
    srch, counts = load_search()
    items += srch
    print('configurations: exact %d, a1 samples %d, best %d, search side-U %d' % (
        sum(i['source'] == 'a1_exact' for i in items), sum(i['source'] == 'a1_samples' for i in items),
        sum(i['source'] == 'a2_best' for i in items), len(srch)), flush=True)
    recs = []
    for n, it in enumerate(items):
        rec = analyse(it['P'], it['side'], instances)
        rec.update(source=it['source'], name=it['name'], side=it['side'], viol=it['viol'])
        recs.append(rec)
        if n % 2000 == 0:
            print(n, flush=True)
    with open('census_configs.json', 'w') as fh:
        json.dump(recs, fh)
    with open('census_counts_per_file.json', 'w') as fh:
        json.dump(counts, fh, indent=1)
    print('written census_configs.json with %d records' % len(recs))


if __name__ == '__main__':
    main()
