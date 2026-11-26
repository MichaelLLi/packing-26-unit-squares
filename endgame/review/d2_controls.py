"""d2_controls.py -- controls for the leaf verifier.

1. sample   : random points of the leaf domains (octagon x bins) are evaluated pointwise with
              d1_thm1_check.corner_check after the board symmetry (a second code path: floats,
              catalogue frame, s and s' decided per point).  Every point of a verified leaf
              must satisfy the group's hypotheses.
2. packings : the side-U control packings stored in f1's problem files must satisfy all
              hypotheses at all corners under the pattern.
3. inflate  : leaf boxes are enlarged (octagons by E in every direction, bin runs by N bins
              at both ends); the verifier must reject once a hypothesis fails, and for
              rejected leaves a point with a violated hypothesis is searched.
4. wrong    : wrong role maps and wrong board symmetries must be rejected.
"""
import sys
import os
import json
import glob
import math
import random
from fractions import Fraction as Fr

import d1_geom as G
import d1_thm1_check as T
import d2_leaf as V
import d2_chk as C

F1 = C.F1


def apply_h(h, L0, x, y, th):
    """LEAF_SPEC.md Section 1: sw, then fx, then fy"""
    if h[0]:
        x, y, th = y, x, math.pi / 2 - th
    if h[1]:
        x, th = L0 - x, -th
    if h[2]:
        y, th = L0 - y, -th
    return x, y, th


def point_margins(spec, h, corner, group, pose_by_role):
    """pose_by_role: role -> (x, y, theta) in board coordinates for the roles of the statement.
    Returns dict of the margins of the group (floats), computed in the catalogue frame."""
    L0 = float(spec['L0'])
    cfg = {}
    for i in G.CORE:           # roles not in the statement get their catalogue pose (unused)
        c0 = G.cat_float(i)
        cfg[i] = (c0[0], c0[1], G.cat_angle_float(i))
    for r, (x, y, th) in pose_by_role.items():
        cfg[r] = apply_h(h, L0, x, y, th)
    cc = T.corner_check(corner, cfg, L0, L0)
    m = cc['margins']
    if group == 1:
        return {k: m[k] for k in ('H1a_lo', 'H1a_up', 'H1b', 'H1c_lo', 'H1c_ord')}
    out = {'H2_width': m['H2_width'], 'G': m['G']}
    if 'H3_width' in m:
        out['H3_width'] = m['H3_width']
    return out


def roles_of(corner, group):
    R = V.ROLE_OF[corner]
    return [R['B'], R['T'], 15] if group == 1 else [R['A'], R['B']] + ([R['C']] if R['C'] is not None else [])


def sample_leaf(spec, leaf, corner, group, rng, n, role_mark=None, inflate=0.0, bins_extra=0, vertex=False):
    """n random board poses in the leaf domain (octagon x bins); returns list of pose dicts"""
    rm = role_mark or spec['role_mark']
    grid = [float(2 * math.atan(float(t))) for t in spec['grid']]
    K = spec['K']
    out = []
    per_role = {}
    for r in roles_of(corner, group):
        runs, q = leaf[rm[r]]
        qq = [float(v) + inflate for v in q[:4]] + [float(v) + 2 * inflate for v in q[4:]]
        verts = V.octagon([Fr(v).limit_denominator(10 ** 12) for v in qq])
        per_role[r] = (runs, [(float(a), float(b)) for a, b in verts])
    for _ in range(n):
        pose = {}
        for r, (runs, verts) in per_role.items():
            if vertex:
                x, y = rng.choice(verts)
            else:
                w = [rng.random() ** 2 for _ in verts]
                s = sum(w)
                x = sum(wi * v[0] for wi, v in zip(w, verts)) / s
                y = sum(wi * v[1] for wi, v in zip(w, verts)) / s
            a0, a1 = rng.choice(runs)
            a0 = max(0, a0 - bins_extra)
            a1 = min(K - 1, a1 + bins_extra)
            if vertex:
                th = rng.choice([grid[a0], grid[a1 + 1]])
            else:
                th = rng.uniform(grid[a0], grid[a1 + 1])
            pose[r] = (x, y, th)
        out.append(pose)
    return out


def control_sample(files, n_per_leaf=20, seed=1, max_leaves=400):
    rng = random.Random(seed)
    rows = []
    for f in files:
        problem, k, g, piece = C.parse_name(f)
        spec = C.load_spec(problem)
        corner = C.CORNER_BY_INDEX[k]
        leaves, final = C.parse_chk(f)
        if len(leaves) > max_leaves:
            leaves = rng.sample(leaves, max_leaves)
        npts = 0
        nbad = 0
        worst = {}
        for n, leaf in leaves:
            for vertex in (False, True):
                for pose in sample_leaf(spec, leaf, corner, g, rng, n_per_leaf // 2, vertex=vertex):
                    m = point_margins(spec, spec['h'], corner, g, pose)
                    npts += 1
                    if min(m.values()) <= 0:
                        nbad += 1
                    for kk, v in m.items():
                        if kk != 'G':
                            worst[kk] = min(worst.get(kk, 1e9), v)
        rows.append(dict(file=os.path.basename(f), corner=corner, group=g, leaves=len(leaves), points=npts,
                         points_violating=nbad, smallest_margins={kk: round(v, 6) for kk, v in worst.items()}))
        print(json.dumps(rows[-1]), flush=True)
    return rows


def control_packings(problems):
    rows = []
    for problem in problems:
        with open(os.path.join(F1, 'specs', problem + '.json')) as fh:
            d = json.load(fh)
        spec = C.load_spec(problem)
        tiles = d['tiles']
        nfail = 0
        ntot = 0
        worst = {}
        for ctl in d.get('controls', []):
            by_mark = {tiles[j]: tuple(ctl[j]) for j in range(len(tiles))}
            for corner in G.CORNER_ORDER:
                for g in (1, 2):
                    pose = {r: by_mark[spec['role_mark'][r]] for r in roles_of(corner, g)}
                    m = point_margins(spec, spec['h'], corner, g, pose)
                    ntot += 1
                    if min(m.values()) <= 0:
                        nfail += 1
                    for kk, v in m.items():
                        if kk != 'G':
                            worst[kk] = min(worst.get(kk, 1e9), v)
        rows.append(dict(problem=problem, h=spec['h'], controls=len(d.get('controls', [])), statements=ntot,
                         failing=nfail, smallest_margins={kk: round(v, 5) for kk, v in worst.items()}))
        print(json.dumps(rows[-1]), flush=True)
    return rows


def control_inflate(files, seed=3):
    rng = random.Random(seed)
    rows = []
    settings = [(Fr(0), 0), (Fr(1, 1000), 0), (Fr(3, 1000), 0), (Fr(1, 100), 0), (Fr(3, 100), 0), (Fr(1, 10), 0),
                (Fr(0), 1), (Fr(0), 3), (Fr(0), 10), (Fr(0), 30)]
    for f in files:
        problem, k, g, piece = C.parse_name(f)
        spec = C.load_spec(problem)
        corner = C.CORNER_BY_INDEX[k]
        leaves, final = C.parse_chk(f)
        if len(leaves) > 60:
            leaves = rng.sample(leaves, 60)
        pat = V.Pattern(spec['h'][0], spec['h'][1], spec['h'][2], spec['L0'])
        for (E, N) in settings:
            nver = 0
            nrej = 0
            nrej_with_point = 0
            npts_acc = 0
            nbad_acc = 0
            for n, leaf in leaves:
                doms, err = C.leaf_domains(spec, leaf, corner, g, None, E if E else None, N)
                ok = False
                if doms is not None:
                    ok = V.verify_statement(pat, doms, corner, g, max_nodes=300, tighten=0)['ok']
                if ok:
                    nver += 1
                    # soundness: no point of an accepted enlarged domain may violate the hypotheses
                    for vertex in (True, False):
                        for pose in sample_leaf(spec, leaf, corner, g, rng, 100, inflate=float(E), bins_extra=N, vertex=vertex):
                            npts_acc += 1
                            if min(point_margins(spec, spec['h'], corner, g, pose).values()) <= 0:
                                nbad_acc += 1
                    continue
                nrej += 1
                # search a point of the enlarged domain at which the group's hypotheses fail
                found = False
                for vertex in (True, False):
                    for pose in sample_leaf(spec, leaf, corner, g, rng, 300, inflate=float(E), bins_extra=N, vertex=vertex):
                        m = point_margins(spec, spec['h'], corner, g, pose)
                        if min(m.values()) <= 0:
                            found = True
                            break
                    if found:
                        break
                nrej_with_point += found
            rows.append(dict(file=os.path.basename(f), corner=corner, group=g, leaves=len(leaves), inflate=float(E),
                             bins_extra=N, verified=nver, rejected=nrej, rejected_with_violating_point=nrej_with_point,
                             points_in_accepted=npts_acc, violating_points_in_accepted=nbad_acc))
            print(json.dumps(rows[-1]), flush=True)
    return rows


def control_wrong(files):
    rows = []
    variants = [('correct pattern', {}),
                ('arms 12 and 16 exchanged', dict(swap=(12, 16))),
                ('arms 14 and 18 exchanged', dict(swap=(14, 18))),
                ('corner and inner square of SW exchanged (roles 0, 1)', dict(swap=(0, 1))),
                ('inner squares 4 and 10 exchanged', dict(swap=(4, 10))),
                ('column squares 22 and 24 exchanged', dict(swap=(22, 24))),
                ('corner squares 3 and 9 exchanged', dict(swap=(3, 9))),
                ('centre 15 and arm 12 exchanged', dict(swap=(15, 12))),
                ('symmetry (0,0,0)', dict(h=[0, 0, 0])), ('symmetry (1,0,0)', dict(h=[1, 0, 0])),
                ('symmetry (0,1,0)', dict(h=[0, 1, 0])), ('symmetry (0,0,1)', dict(h=[0, 0, 1])),
                ('symmetry (1,1,0)', dict(h=[1, 1, 0])), ('symmetry (1,0,1)', dict(h=[1, 0, 1])),
                ('symmetry (0,1,1)', dict(h=[0, 1, 1])), ('symmetry (1,1,1)', dict(h=[1, 1, 1]))]
    for f in files:
        problem, k, g, piece = C.parse_name(f)
        spec = C.load_spec(problem)
        for name, opts in variants:
            if 'h' in opts and opts['h'] == spec['h']:
                name = name + ' = the pattern'
            o = dict(opts)
            o['max_nodes'] = 60
            o['tighten'] = 0
            summ, rows_ = C.run_file(f, o)
            uses = set(roles_of(C.CORNER_BY_INDEX[k], g))
            affected = True
            if 'swap' in opts:
                affected = bool(uses & set(opts['swap']))
            rows.append(dict(file=os.path.basename(f), corner=summ['corner'], group=g, variant=name,
                             statement_uses_changed_roles=affected, leaves=summ['leaves'], verified=summ['verified'],
                             rejected=summ['not_verified']))
            print(json.dumps(rows[-1]), flush=True)
    return rows


if __name__ == '__main__':
    what = sys.argv[1]
    files = sorted(glob.glob(os.path.join(F1, 'chk', '*.chk')))
    files = [f for f in files if C.parse_chk(f)[0]]
    if what == 'sample':
        out = control_sample(files)
    elif what == 'packings':
        probs = sorted(set(C.parse_name(f)[0] for f in files))
        probs += [os.path.basename(p)[:-5] for p in sorted(glob.glob(os.path.join(F1, 'specs', '*family_ext_n6.json')))]
        out = control_packings(sorted(set(probs)))
    elif what == 'inflate':
        sel = [f for f in files if '_n6_' in f and '7_10_13_17' in f]
        out = control_inflate(sel)
    elif what == 'wrong':
        sel = [f for f in files if '_n6_' in f and '7_10_13_17' in f]
        out = control_wrong(sel)
    json.dump(out, open('controls_%s.json' % what, 'w'), indent=1)
