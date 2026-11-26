"""make_spec.py -- builds the problem file of one (class, lemma instance): marks, tiles, angle grid, the
list of constraints that define the region of the Core Lemma in board coordinates, and control placements.

Usage: python make_spec.py U1,U2,U3,U4 INSTANCE out.json [--nwin N] [--band B] [--coarse C]
INSTANCE: a name of f1lib.INSTANCES, or hyp:TOL:BASE (hypothetical tolerance TOL with the slide ranges of
BASE), or hyp:TOL:a0,a1:c0,c1:t0,t1 (hypothetical tolerance and slide ranges).

Region in board coordinates.  The pattern of the class gives a board symmetry h and a map role -> mark.
A board configuration I is in the region when h(I) - s lies in N(T, rho, delta) in the catalogue frame,
with s = (L0 - U)/2 in both coordinates (the hypotheses of Theorem 1 are translation invariant, so any
fixed translation may be used).  For each core tile this is: the centre lies in a convex polygon with
edges parallel to the axes or the diagonals, and the angle lies within delta of 0 (mod pi/2) or of pi/4.
Each edge becomes a constraint "A x + B y <= C/1024" with an integer normal in {(+-1,0),(0,+-1),(+-1,+-1)}
and C rounded so that the constraint polygon lies inside the true one (inner margin 1e-6 before rounding).
The angle window becomes a set of bins whose breakpoints t = p/2^20 are rounded into the window (margin
1e-6 rad).  These roundings use floating-point values of sqrt 2, tan and U; the constraint set is therefore
"inside the region up to floating-point evaluation with margin 1e-6", not an exact statement.
"""
import json
import math
import os
import sys

import numpy as np

import f1lib as F

Q = 1 << 20
MARGIN = 1e-6


def build_grid(delta, nwin=3, band=0.10, coarse=0.05):
    """breakpoints in theta on [0, pi/2]; the windows [0, d], [pi/4 - d, pi/4 + d], [pi/2 - d, pi/2] with
    d = delta - MARGIN are unions of bins.  Returns (list of (p, Q), window bin ranges)."""
    d = delta - MARGIN
    w = d / nwin
    H = math.pi / 2
    n0 = nwin + max(0, math.ceil((band - d) / w))
    th = {}                                   # theta -> rounding mode (-1 down, +1 up, 0 nearest)
    for k in range(0, n0 + 1):
        th[k * w] = -1 if k == nwin else 0
        th[H - k * w] = +1 if k == nwin else 0
    for k in range(-n0, n0 + 1):
        th[math.pi / 4 + k * w] = +1 if k == -nwin else -1 if k == nwin else 0
    ths = sorted(th)
    # coarse fill of the gaps
    out = [ths[0]]
    for a, b in zip(ths, ths[1:]):
        gap = b - a
        if gap > 1.5 * w + 1e-12:
            n = math.ceil(gap / coarse)
            for k in range(1, n):
                th[a + gap * k / n] = 0
                out.append(a + gap * k / n)
        out.append(b)
    ths = out

    # rational breakpoints; window ends rounded into the window
    def tq(t, mode):
        v = math.tan(t / 2) * Q
        return int(math.floor(v)) if mode < 0 else int(math.ceil(v)) if mode > 0 else int(round(v))
    ps = [tq(t, th[t]) for t in ths]
    ps[0] = 0; ps[-1] = Q
    ps = sorted(set(ps))
    thq = [2 * math.atan(p / Q) for p in ps]
    K = len(ps) - 1
    # window bins: bins entirely inside the true windows (with margin)
    axis = [a for a in range(K) if thq[a + 1] <= delta - MARGIN / 2 or thq[a] >= H - delta + MARGIN / 2]
    tilt = [a for a in range(K) if thq[a] >= math.pi / 4 - delta + MARGIN / 2 and thq[a + 1] <= math.pi / 4 + delta - MARGIN / 2]
    return [(p, Q) for p in ps], axis, tilt


def ranges_of(bins):
    out = []
    for a in bins:
        if out and out[-1][1] == a - 1:
            out[-1][1] = a
        else:
            out.append([a, a])
    return out


def parse_instance(name):
    if name in F.INSTANCES:
        return F.INSTANCES[name]
    w = name.split(':')
    assert w[0] == 'hyp'
    tol = float(w[1])
    if len(w) == 3:
        _, a, c, t, _ = F.INSTANCES[w[2]]
    else:
        a, c, t = [tuple(float(x) for x in s.split(',')) for s in w[2:5]]
    return (tol, a, c, t, 'HYPOTHETICAL (not verified)')


def main():
    un = tuple(int(x) for x in sys.argv[1].split(','))
    iname = sys.argv[2]
    outp = sys.argv[3]

    def opt(k, d):
        return type(d)(sys.argv[sys.argv.index(k) + 1]) if k in sys.argv else d
    inst = parse_instance(iname)
    delta = inst[0]
    nwin = opt('--nwin', 3)
    grid, axis_bins, tilt_bins = build_grid(delta, nwin, opt('--band', 0.10), opt('--coarse', 0.05))
    K = len(grid) - 1
    L, RHO, MARKS = F.load_cfg()
    Lf = float(L)
    SH = (Lf - F.U) / 2
    pats = json.load(open(os.path.join(F.HERE, 'patterns.json')))
    cl = [c for c in pats['classes'] if tuple(c['unassigned']) == un]
    assert cl, 'class not in patterns.json'
    assert len(cl[0]['patterns']) == 1, 'several patterns: not supported by the complement design'
    pat = cl[0]['patterns'][0]
    h = tuple(pat['h'])
    tiles = [m for m in range(30) if m not in un]
    cons = []
    core_marks = {}
    for r in F.ROLES:
        m = pat['role_mark'][str(r)]
        ti = tiles.index(m)
        core_marks[m] = r
        tilted = r in F.TILTED
        wb = tilt_bins if tilted else axis_bins
        ob = [a for a in range(K) if a not in set(wb)]
        cons.append(dict(id=len(cons), mark=m, tile=ti, role=r, kind=F.KIND[r], type='ang',
                         desc='angle of role %d (%s, mark %d) within delta of %s' % (r, F.KIND[r], m, 'pi/4' if tilted else '0 mod pi/2'),
                         inside=dict(BINS=[[ti, a, b] for a, b in ranges_of(wb)]),
                         outside=dict(BINS=[[ti, a, b] for a, b in ranges_of(ob)])))
        poly = F.role_polygon(r, inst, shrink=MARGIN)
        pb = [F.sym_point_inv(h, (x + SH, y + SH), Lf) for (x, y) in poly]
        pb = F.convex_hull(pb)
        cx = sum(p[0] for p in pb) / len(pb); cy = sum(p[1] for p in pb) / len(pb)
        for (a, b, c) in F.halfplanes(pb):
            s = max(abs(a), abs(b))
            A, B = int(round(a / s)), int(round(b / s))
            assert abs(A * b - B * a) < 1e-9, 'edge is not axis-parallel or diagonal'
            cint = c * math.hypot(A, B)
            C = math.floor(cint * 1024)
            # which side of the slide family this edge bounds, for the diagnosis
            cons.append(dict(id=len(cons), mark=m, tile=ti, role=r, kind=F.KIND[r], type='half', normal=[A, B], C=C,
                             slack_from_centroid=round(C / 1024 / math.hypot(A, B) - (a * cx + b * cy), 5),
                             desc='centre of role %d (%s, mark %d): %d x + %d y <= %d/1024' % (r, F.KIND[r], m, A, B, C),
                             inside=dict(HALF=[[ti, A, B, C / 1024]]),
                             outside=dict(HALF=[[ti, -A, -B, -C / 1024]])))
    # controls: examples of the class, in tile order
    ctl = json.load(open(os.path.join(F.HERE, 'controls', 'class_%s.json' % '_'.join(map(str, un)))))
    controls = []; cnames = []
    seen = set()
    for ex in ctl['patterns'][0]['examples']:
        key = (ex['name'], tuple(ex['g']))
        if key in seen:
            continue
        seen.add(key)
        own = ex['owners']
        controls.append([ex['poses'][own.index(m)] for m in tiles])
        cnames.append('%s g=%s%s' % (ex['name'], ex['g'], (' extreme slide %.4f of role %s' % (ex['slide'], ex['extreme_role'])) if 'slide' in ex else ''))
    # which constraints each control violates (float evaluation; expected root_in of the outside problems)
    viol = []
    thq = [2 * math.atan(p / q) for p, q in grid]
    for cpos in controls:
        v = []
        for c in cons:
            x, y, t = cpos[c['tile']]
            if c['type'] == 'half':
                A, B = c['normal']
                if A * x + B * y > c['C'] / 1024 + 1e-9:
                    v.append(c['id'])
            else:
                tf = math.fmod(t, math.pi / 2)
                if tf < 0:
                    tf += math.pi / 2
                ok = any(thq[a] - 1e-12 <= tf <= thq[b + 1] + 1e-12 for (_, a, b) in c['inside']['BINS']) or \
                    (tf < 1e-12 and any(b == K - 1 for (_, a, b) in c['inside']['BINS']))
                if not ok:
                    v.append(c['id'])
        viol.append(v)
    spec = dict(unassigned=list(un), instance=iname, inst=inst, L=Lf, L_exact=str(L), rho=float(RHO), rho_exact=str(RHO),
                marks=[[float(x), float(y)] for x, y in MARKS], marks_exact=[[str(x), str(y)] for x, y in MARKS],
                tiles=tiles, grid=grid, K=K, h=list(h), role_mark=pat['role_mark'], core_tiles=sorted(tiles.index(m) for m in core_marks),
                loose_marks=pat['loose_marks'], constraints=cons, controls=controls, control_names=cnames, control_violates=viol,
                grid_theta=[round(t, 6) for t in thq])
    json.dump(spec, open(outp, 'w'))
    print('%s: class %s instance %s (%s) K=%d constraints=%d controls=%d; controls outside the region: %d'
          % (outp, un, iname, inst[4], K, len(cons), len(controls), sum(1 for v in viol if v)))
    for k, v in enumerate(viol):
        if v:
            print('   control %d (%s) violates %s' % (k, cnames[k], [cons[i]['desc'] for i in v]))


if __name__ == '__main__':
    main()
