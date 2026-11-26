"""d1_gurobi.py -- reviewer's global nonconvex model for the 15 core squares.

minimise L subject to (W), (D) and membership of N(T, rho, delta).

Each square has centre (cx, cy) and (C, S) = (cos dev, sin dev), C^2 + S^2 = 1, where dev
is the deviation from the catalogue angle.  Disjointness of a pair is written with the
separating-axis theorem: two squares have disjoint interiors iff for one of the eight
(edge direction, side) choices all four vertices of the other square lie beyond the edge
line.  Each choice is a set of four bilinear inequalities; a binary selects the choice
when more than one is possible in the region.  A choice is dropped only if python-flint
ball arithmetic shows that one of its four inequalities fails on the whole region.

Gurobi output is floating point: evidence, not proof.
Usage: python d1_gurobi.py --rho 0.036 --delta 0.036 --slides none|fam|wide --time 600 --threads 4 --tag name
       [--arm IDX:SLIDE] fixes the slide of one arm (negative = advance toward the tip)
"""
import sys
import json
import math
from fractions import Fraction as Fr

import gurobipy as gp
from gurobipy import GRB

import d1_geom as G

SIG = [(1, 1), (-1, 1), (-1, -1), (1, -1)]
SQ2 = math.sqrt(2.0)


def region_from_args(rho, delta, slides, arm=None):
    reg = {}
    T = {'none': dict(A=(0, 0), C=(0, 0), T=(0, 0)),
         'fam': dict(A=(0, 0.30), C=(0, 0.63), T=(0, 0.21)),
         'wide': dict(A=(-0.05, 0.50), C=(-0.05, 0.70), T=(-0.05, 0.60))}[slides]
    for i in G.CORE:
        role = G.ROLE[i]
        sl = T[role] if role in T else (0, 0)
        reg[i] = dict(rho=rho, delta=delta, slide=(float(sl[0]), float(sl[1])))
    if arm:
        for idx, val in arm.items():
            reg[idx]['slide'] = (val, val)
    return reg


def prune_candidates(reg):
    """for each pair the list of (owner, other, axis, sign) that can separate somewhere in
    the region, decided with arb balls (a candidate is dropped only if one of its four
    vertex inequalities has a negative upper bound on the whole region)"""
    actx = G.ArbCtx(100)

    def q(x):
        return Fr(x).limit_denominator(10 ** 9) if not isinstance(x, Fr) else x

    balls = {}
    for i in G.CORE:
        r = q(reg[i]['rho'])
        d = q(reg[i]['delta'])
        # widen by a hair so that the rational conversion of floats cannot shrink the box
        r += Fr(1, 10 ** 8)
        d += Fr(1, 10 ** 8)
        (ax, bx), (ay, by) = G.CAT_EXACT[i]
        cx = actx.const(ax) + actx.const(bx) * actx.sqrt2
        cy = actx.const(ay) + actx.const(by) * actx.sqrt2
        lo, hi = q(reg[i]['slide'][0]) - Fr(1, 10 ** 8), q(reg[i]['slide'][1]) + Fr(1, 10 ** 8)
        t = actx.ball(lo, hi)
        if i in G.SLIDE_AXIS:
            dx, dy = G.SLIDE_AXIS[i]
            cx = cx + t * dx
            cy = cy + t * dy
        elif i in G.SLIDE_DIAG:
            dx, dy = G.SLIDE_DIAG[i]
            cx = cx + t * dx / actx.sqrt2
            cy = cy + t * dy / actx.sqrt2
        cx = cx + actx.ball(-r, r)
        cy = cy + actx.ball(-r, r)
        th = actx.ball(-d, d)
        if i in G.TILTED:
            th = th + actx.pi / 4
        e = (th.cos(), th.sin())
        f = (-th.sin(), th.cos())
        balls[i] = (cx, cy, e, f)
    cands = {}
    for (i, j) in G.PAIRS:
        lst = []
        for (o, qq) in ((i, j), (j, i)):
            cox, coy, eo, fo = balls[o]
            cqx, cqy, eq, fq = balls[qq]
            for an, n in (('e', eo), ('f', fo)):
                for sg in (1, -1):
                    possible = True
                    bigm = []
                    for (s1, s2) in SIG:
                        vx = cqx + (eq[0] * s1 + fq[0] * s2) / 2
                        vy = cqy + (eq[1] * s1 + fq[1] * s2) / 2
                        val = ((vx - cox) * n[0] + (vy - coy) * n[1]) * sg - actx.const(Fr(1, 2))
                        if val < 0:          # certainly negative on the whole region
                            possible = False
                            break
                        lo_ = val.lower()
                        lowf = float(lo_.mid() - lo_.rad()) - 1e-9
                        # the inequality val >= -M(1-z) is valid for z = 0 when M >= -min val
                        bigm.append(max(0.0, -lowf) + 1e-6)
                    if possible:
                        lst.append((o, qq, an, sg, bigm))
        cands[(i, j)] = lst
    return cands


def build(reg, threads=4, time_limit=600, logfile=None, rect=False, fix_phi=None, cands=None, form='binary'):
    m = gp.Model('core15')
    if logfile:
        m.Params.LogFile = logfile
    m.Params.Threads = threads
    m.Params.NonConvex = 2
    m.Params.TimeLimit = time_limit
    m.Params.FeasibilityTol = 1e-9
    m.Params.OptimalityTol = 1e-9
    m.Params.IntFeasTol = 1e-9
    m.Params.MIPGap = 0.0
    m.Params.MIPGapAbs = 1e-8
    m.Params.NodefileStart = 3.0
    m.Params.NodefileDir = '.'
    U = G.U_FLOAT
    cx, cy, C, S, t = {}, {}, {}, {}, {}
    for i in G.CORE:
        c0 = G.cat_float(i)
        d = reg[i]['delta']
        r = reg[i]['rho']
        lo, hi = reg[i]['slide']
        sd = G.slide_dir_float(i)
        xs = [c0[0] + lo * sd[0], c0[0] + hi * sd[0]]
        ys = [c0[1] + lo * sd[1], c0[1] + hi * sd[1]]
        cx[i] = m.addVar(lb=min(xs) - r, ub=max(xs) + r, name='cx%d' % i)
        cy[i] = m.addVar(lb=min(ys) - r, ub=max(ys) + r, name='cy%d' % i)
        C[i] = m.addVar(lb=math.cos(d), ub=1.0, name='C%d' % i)
        S[i] = m.addVar(lb=-math.sin(d), ub=math.sin(d), name='S%d' % i)
        m.addConstr(C[i] * C[i] + S[i] * S[i] == 1.0, name='unit%d' % i)
        if i in G.SLIDERS and (lo != 0 or hi != 0):
            t[i] = m.addVar(lb=lo, ub=hi, name='t%d' % i)
            ex = cx[i] - sd[0] * t[i]
            ey = cy[i] - sd[1] * t[i]
        else:
            ex, ey = cx[i], cy[i]
        m.addConstr(ex >= c0[0] - r)
        m.addConstr(ex <= c0[0] + r)
        m.addConstr(ey >= c0[1] - r)
        m.addConstr(ey <= c0[1] + r)
    if fix_phi is not None:
        m.addConstr(S[15] == math.sin(fix_phi))
        m.addConstr(C[15] == math.cos(fix_phi))
    if rect:
        Lx = m.addVar(lb=3.0, ub=9.0, name='Lx')
        Ly = m.addVar(lb=3.0, ub=9.0, name='Ly')
        m.setObjective(0.5 * (Lx + Ly), GRB.MINIMIZE)
    else:
        Lx = m.addVar(lb=3.0, ub=9.0, name='L')
        Ly = Lx
        m.setObjective(Lx, GRB.MINIMIZE)

    def axes(i):
        if i in G.TILTED:
            e = ((C[i] - S[i]) / SQ2, (C[i] + S[i]) / SQ2)
            f = (-(C[i] + S[i]) / SQ2, (C[i] - S[i]) / SQ2)
        else:
            e = (C[i], S[i])
            f = (-S[i], C[i])
        return e, f

    AX = {i: axes(i) for i in G.CORE}

    def vert(i, s1, s2):
        e, f = AX[i]
        return (cx[i] + 0.5 * (s1 * e[0] + s2 * f[0]), cy[i] + 0.5 * (s1 * e[1] + s2 * f[1]))

    for (i, w) in G.WALLS:
        for (s1, s2) in SIG:
            vx, vy = vert(i, s1, s2)
            if w == 'x>=0':
                m.addConstr(vx >= 0)
            elif w == 'y>=0':
                m.addConstr(vy >= 0)
            elif w == 'x<=L':
                m.addConstr(vx <= Lx)
            else:
                m.addConstr(vy <= Ly)
    if cands is None:
        cands = prune_candidates(reg)
    nbin = 0
    nline = 0
    sep = {}

    def cat_axis(i, an):
        th = G.cat_angle_float(i) + (math.pi / 2 if an == 'f' else 0.0)
        return (math.cos(th), math.sin(th))

    for pr in G.PAIRS:
        lst = cands[pr]
        if not lst:
            raise RuntimeError('no separating choice possible for pair %s' % (pr,))
        i, j = pr
        # catalogue direction of each candidate normal, oriented from i to j
        dirs = []
        for (o, qq, an, sg, bigm) in lst:
            n0 = cat_axis(o, an)
            sgn = sg if o == i else -sg
            dirs.append((sgn * n0[0], sgn * n0[1]))
        same = all(abs(d[0] - dirs[0][0]) < 1e-9 and abs(d[1] - dirs[0][1]) < 1e-9 for d in dirs)
        if form == 'line' and same and len(lst) > 1:
            # one free separating line with normal N0 + u N0perp; by the separating-axis
            # theorem a separating edge normal deviates from N0 by at most the larger delta
            N0 = dirs[0]
            N0p = (-N0[1], N0[0])
            umax = math.tan(max(reg[i]['delta'], reg[j]['delta'])) * (1 + 1e-9) + 1e-12
            u = m.addVar(lb=-umax, ub=umax, name='u_%d_%d' % pr)
            d = m.addVar(lb=-20, ub=20, name='d_%d_%d' % pr)
            sep[pr] = (u, d, N0, N0p)
            nline += 1
            for (s1, s2) in SIG:
                vx, vy = vert(i, s1, s2)
                m.addQConstr(N0[0] * vx + N0[1] * vy + u * (N0p[0] * vx + N0p[1] * vy) <= d)
                vx, vy = vert(j, s1, s2)
                m.addQConstr(N0[0] * vx + N0[1] * vy + u * (N0p[0] * vx + N0p[1] * vy) >= d)
            continue
        zs = []
        for (o, qq, an, sg, bigm) in lst:
            n = AX[o][0] if an == 'e' else AX[o][1]
            if len(lst) > 1:
                z = m.addVar(vtype=GRB.BINARY, name='z_%d_%d_%d%s%+d' % (pr[0], pr[1], o, an, sg))
                zs.append(z)
                nbin += 1
            else:
                z = None
            for kv, (s1, s2) in enumerate(SIG):
                vx, vy = vert(qq, s1, s2)
                expr = sg * ((vx - cx[o]) * n[0] + (vy - cy[o]) * n[1]) - 0.5
                if z is None:
                    m.addQConstr(expr >= 0)
                else:
                    m.addQConstr(expr >= -bigm[kv] * (1 - z))
        if zs:
            m.addConstr(gp.quicksum(zs) >= 1)
    m.update()
    # start: the catalogue position (side U)
    for i in G.CORE:
        c0 = G.cat_float(i)
        lo, hi = reg[i]['slide']
        sd = G.slide_dir_float(i)
        tt = min(max(0.0, lo), hi)
        cx[i].Start = c0[0] + tt * sd[0]
        cy[i].Start = c0[1] + tt * sd[1]
        C[i].Start = 1.0
        S[i].Start = 0.0
        if i in t:
            t[i].Start = tt
    for pr, (u, d, N0, N0p) in sep.items():
        u.Start = 0.0
    return m, dict(cx=cx, cy=cy, C=C, S=S, t=t, Lx=Lx, Ly=Ly, nbin=nbin, nline=nline, cands=cands)


def extract(m, v):
    cfg = {}
    for i in G.CORE:
        dev = math.atan2(v['S'][i].X, v['C'][i].X)
        cfg[i] = (v['cx'][i].X, v['cy'][i].X, dev + G.cat_angle_float(i))
    return cfg


def main():
    args = dict(rho=0.036, delta=0.036, slides='none', time=600, threads=4, tag='run', rect=0, phi=None, arm=None, form='binary', focus=None)
    argv = sys.argv[1:]
    k = 0
    while k < len(argv):
        key = argv[k].lstrip('-')
        args[key] = argv[k + 1]
        k += 2
    rho, delta = float(args['rho']), float(args['delta'])
    arm = None
    if args['arm']:
        arm = {}
        for part in str(args['arm']).split(','):
            a, b = part.split(':')
            arm[int(a)] = float(b)
    reg = region_from_args(rho, delta, args['slides'], arm)
    tag = args['tag']
    fix_phi = None if args['phi'] is None else float(args['phi'])
    m, v = build(reg, threads=int(args['threads']), time_limit=float(args['time']),
                 logfile='gurobi_%s.log' % tag, rect=bool(int(args['rect'])), fix_phi=fix_phi, form=args['form'])
    if args['focus'] is not None:
        m.Params.MIPFocus = int(args['focus'])
    ncand = {('%d-%d' % pr): len(l) for pr, l in v['cands'].items()}
    print('separating choices kept per pair:', ncand, 'binaries:', v['nbin'], 'free lines:', v['nline'], flush=True)
    m.optimize()
    out = dict(tag=tag, rho=rho, delta=delta, slides=args['slides'], arm=args['arm'], phi=fix_phi,
               rect=bool(int(args['rect'])), status=int(m.Status), runtime=m.Runtime,
               nodes=m.NodeCount, bound=m.ObjBound, bound_minus_U=m.ObjBound - G.U_FLOAT,
               choices=ncand, binaries=v['nbin'], free_lines=v['nline'], form=args['form'])
    if m.SolCount > 0:
        cfg = extract(m, v)
        import d1_attack_lib as A
        rep = A.evaluate_config(cfg)
        out.update(obj=m.ObjVal, obj_minus_U=m.ObjVal - G.U_FLOAT,
                   check_L_minus_U=rep['L'] - G.U_FLOAT, check_Lx_minus_U=rep['Lx'] - G.U_FLOAT,
                   check_Ly_minus_U=rep['Ly'] - G.U_FLOAT, check_min_gap=rep['min_gap'],
                   check_low_viol=rep['low_viol'],
                   config={str(i): list(cfg[i]) for i in cfg})
    with open('gurobi_%s.json' % tag, 'w') as fh:
        json.dump(out, fh, indent=1)
    print(json.dumps({k: v_ for k, v_ in out.items() if k != 'config'}, indent=1))


if __name__ == '__main__':
    main()
