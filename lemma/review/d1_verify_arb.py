"""d1_verify_arb.py -- reviewer's own verifier of Theorem 2 of LEMMA.md.

Arithmetic: python-flint ball arithmetic (arb), 160 bits, with a best-first branch and
bound over the pose box.  Each hypothesis margin is evaluated directly from the poses
through d1_geom.corner_quantities (the definitions of Sections 1 and 3 of LEMMA.md).

For every instance, corner and hypothesis class the program returns
   LB : a rigorous lower bound of the minimum of the margin over the region, and
   UB : the value of the margin at one explicit rational point of the region,
so the true minimum lies in [LB, UB].  The instance is verified if every LB > 0.
If some UB < 0 the point is a concrete pose at which the hypothesis fails.

Usage:  python d1_verify_arb.py [--mode author|alt] [--inst name] [--L value] [--procs k]
  mode author : slide pieces and the rule for s, s' as described in Section 6 (nA, nC, mu
                taken from region_certificate.json, which define the instance).
  mode alt    : my own subdivision (nA = 11, nC = 23 pieces, same rule and mu).
"""
import sys
import json
import heapq
import math
import time
import itertools
from fractions import Fraction as Fr

import d1_geom as G

CERT = r'D:\square_packing\sq26\b2_core_lemma\region_certificate.json'


def load_instances():
    with open(CERT) as fh:
        data = json.load(fh)
    out = []
    for it in data['instances']:
        inst = dict(name=it['name'],
                    rho={k: Fr(v) for k, v in it['rho'].items()},
                    delta={k: Fr(v) for k, v in it['delta'].items()},
                    mu=Fr(it['mu']),
                    slides={k: (Fr(v[0]), Fr(v[1])) for k, v in it['slides'].items()},
                    nA=int(it['nA']), nC=int(it['nC']), nT=int(it['nT']))
        out.append(inst)
    return out


def pieces(lo, hi, n):
    if lo == hi:
        return [(lo, hi)]
    return [(lo + (hi - lo) * Fr(k, n), lo + (hi - lo) * Fr(k + 1, n)) for k in range(n)]


# ---------------------------------------------------------------------------
# pose construction from variables
# ---------------------------------------------------------------------------
def build_poses(ctx, values, squares):
    """values: dict var -> number (ctx type).  Variables are named
       'x<i>', 'y<i>' (centre offsets), 'd<i>' (angle deviation), 't<i>' (slide).
    Returns index -> (cx, cy, dev) in original coordinates, side-U catalogue."""
    poses = {}
    for i in squares:
        (ax, bx), (ay, by) = G.CAT_EXACT[i]
        cx = ctx.const(ax) + ctx.const(bx) * ctx.sqrt2
        cy = ctx.const(ay) + ctx.const(by) * ctx.sqrt2
        t = values.get('t%d' % i)
        if t is not None:
            if i in G.SLIDE_AXIS:
                dx, dy = G.SLIDE_AXIS[i]
                cx = cx + t * dx
                cy = cy + t * dy
            else:
                dx, dy = G.SLIDE_DIAG[i]
                cx = cx + t * dx / ctx.sqrt2
                cy = cy + t * dy / ctx.sqrt2
        cx = cx + values['x%d' % i]
        cy = cy + values['y%d' % i]
        poses[i] = (cx, cy, values['d%d' % i])
    return poses


def box_for(inst, squares, slide_pieces):
    """dict var -> (lo, hi) for the listed squares.  slide_pieces: index -> (lo, hi)"""
    box = {}
    for i in squares:
        role = G.ROLE[i]
        r = inst['rho'][role]
        d = inst['delta'][role]
        box['x%d' % i] = (-r, r)
        box['y%d' % i] = (-r, r)
        box['d%d' % i] = (-d, d)
        if i in slide_pieces:
            box['t%d' % i] = slide_pieces[i]
    return box


# ---------------------------------------------------------------------------
# rigorous bounds from arb
# ---------------------------------------------------------------------------
def arb_lower_float(x):
    """a float that is <= every point of the ball x"""
    lo = x.lower()
    v = float(lo.mid() - lo.rad())
    return math.nextafter(v - 1e-18 - 1e-15 * abs(v), -math.inf)


def arb_upper_float(x):
    up = x.upper()
    v = float(up.mid() + up.rad())
    return math.nextafter(v + 1e-18 + 1e-15 * abs(v), math.inf)


class Problem:
    """minimise one margin over a box"""

    def __init__(self, actx, fctx, corner, key, squares, box, s=None, sp=None, need=('H1',),
                 L_arb=None, L_float=None):
        self.actx, self.fctx = actx, fctx
        self.corner, self.key, self.squares = corner, key, squares
        self.box = box
        self.s, self.sp, self.need = s, sp, need
        self.names = sorted(box)
        self.L_arb, self.L_float = L_arb, L_float
        self.s_arb = None if s is None else actx.const(s)
        self.sp_arb = None if sp is None else actx.const(sp)
        self.s_f = None if s is None else float(s)
        self.sp_f = None if sp is None else float(sp)

    def eval_box(self, box):
        vals = {n: self.actx.ball(*box[n]) for n in self.names}
        poses = build_poses(self.actx, vals, self.squares)
        q = G.corner_quantities(self.actx, self.corner, poses, self.L_arb,
                                s=self.s_arb, sp=self.sp_arb, need=self.need)
        return q[self.key]

    def eval_point_arb(self, pt):
        vals = {n: self.actx.const(pt[n]) for n in self.names}
        poses = build_poses(self.actx, vals, self.squares)
        q = G.corner_quantities(self.actx, self.corner, poses, self.L_arb,
                                s=self.s_arb, sp=self.sp_arb, need=self.need)
        return q[self.key]

    def eval_point_float(self, pt):
        vals = {n: float(pt[n]) for n in self.names}
        poses = build_poses(self.fctx, vals, self.squares)
        q = G.corner_quantities(self.fctx, self.corner, poses, self.L_float,
                                s=self.s_f, sp=self.sp_f, need=self.need)
        return q[self.key]

    def greedy_vertex(self, box):
        """a point of the box that is a good guess for the minimiser: start from the
        midpoint, then two sweeps of coordinate-wise choice among lo, mid, hi (floats)."""
        pt = {n: (box[n][0] + box[n][1]) / 2 for n in self.names}
        best = self.eval_point_float(pt)
        for _ in range(2):
            for n in self.names:
                lo, hi = box[n]
                if lo == hi:
                    continue
                keep = pt[n]
                for cand in (lo, hi, (lo + hi) / 2):
                    if cand == keep:
                        continue
                    pt[n] = cand
                    v = self.eval_point_float(pt)
                    if v < best:
                        best = v
                        keep = cand
                pt[n] = keep
        return pt


def bnb_min(prob, tol=2e-6, max_nodes=3000):
    """best-first branch and bound.  Returns dict(LB, UB, point, nodes, status)."""
    box0 = dict(prob.box)
    val = prob.eval_box(box0)
    lb0 = arb_lower_float(val)
    pt = prob.greedy_vertex(box0)
    ub = arb_upper_float(prob.eval_point_arb(pt))
    best_pt = pt
    if ub < 0:      # the margin is negative at an explicit point: the hypothesis fails there
        return dict(LB=lb0, UB=ub, point={k: str(v) for k, v in best_pt.items()}, nodes=1, status='refuted')
    heap = [(lb0, 0, box0)]
    counter = 1
    nodes = 1
    done_lb = math.inf          # smallest LB among closed leaves
    status = 'ok'
    while heap:
        lb, _, box = heapq.heappop(heap)
        if lb >= ub - tol:
            done_lb = min(done_lb, lb)
            # every other box in the heap has LB >= lb
            break
        if nodes >= max_nodes:
            done_lb = min(done_lb, lb)
            status = 'node_limit'
            break
        # choose the variable whose bisection raises the bound most; if no bisection
        # raises it appreciably (this happens when the overestimate comes from cos of an
        # angle interval that contains 0, which one bisection does not shrink), bisect the
        # angle or slide variable that is widest relative to its range in the root box
        best = None
        trials = {}
        for n in prob.names:
            lo, hi = box[n]
            if lo == hi:
                continue
            mid = (lo + hi) / 2
            b1 = dict(box)
            b1[n] = (lo, mid)
            b2 = dict(box)
            b2[n] = (mid, hi)
            l1 = arb_lower_float(prob.eval_box(b1))
            l2 = arb_lower_float(prob.eval_box(b2))
            score = min(l1, l2)
            width = float(hi - lo)
            trials[n] = (score, width, n, b1, l1, b2, l2)
            if best is None or score > best[0] + 1e-15 or (abs(score - best[0]) <= 1e-15 and width > best[1]):
                best = trials[n]
        if best is not None and best[0] - lb < 0.05 * (ub - lb):
            cand = [n for n in trials if n[0] in 'dt']
            if cand:
                def relw(n):
                    w0 = float(box0[n][1] - box0[n][0])
                    return trials[n][1] / w0 if w0 > 0 else 0.0
                best = trials[max(cand, key=relw)]
        if best is None:        # a point box
            done_lb = min(done_lb, lb)
            continue
        _, _, n, b1, l1, b2, l2 = best
        for bb, ll in ((b1, l1), (b2, l2)):
            ll = max(ll, lb)    # children inherit the parent's bound
            heapq.heappush(heap, (ll, counter, bb))
            counter += 1
            nodes += 1
            p2 = prob.greedy_vertex(bb)
            u2 = arb_upper_float(prob.eval_point_arb(p2))
            if u2 < ub:
                ub = u2
                best_pt = p2
                if ub < 0:
                    return dict(LB=min(lb, ll), UB=ub, point={k: str(v) for k, v in best_pt.items()},
                                nodes=nodes, status='refuted')
    LB = done_lb if done_lb < math.inf else ub
    return dict(LB=LB, UB=ub, point={k: str(v) for k, v in best_pt.items()}, nodes=nodes, status=status)


# ---------------------------------------------------------------------------
# one instance
# ---------------------------------------------------------------------------
def s_rule(inst, pieceA, pieceC, east):
    """Section 6: s_+ = 1 - hi_A - mu, s_- = max(0, -lo_A) + mu ; at east corners
    s'_+ = max(0, -lo_C) + mu, s'_- = 1 - hi_C - mu ; at west corners s'_+ = 0, s'_- = 1."""
    mu = inst['mu']
    s_plus = 1 - pieceA[1] - mu
    s_minus = max(Fr(0), -pieceA[0]) + mu
    if east:
        sp_plus = max(Fr(0), -pieceC[0]) + mu
        sp_minus = 1 - pieceC[1] - mu
    else:
        sp_plus, sp_minus = Fr(0), Fr(1)
    return s_plus, s_minus, sp_plus, sp_minus


def verify_instance(inst, mode='author', L=None, tol=2e-6, log=None):
    actx = G.ArbCtx(160)
    fctx = G.FloatCtx()
    if L is None:
        L_arb = actx.const(Fr(7, 2)) + actx.const(Fr(3, 2)) * actx.sqrt2
        L_float = G.U_FLOAT
    else:
        L_arb = actx.const(Fr(L))
        L_float = float(Fr(L))
    if mode == 'author':
        nA, nC = inst['nA'], inst['nC']
    else:
        nA, nC = 11, 23
    res = {}       # class -> list of (corner, LB, UB, info)

    def record(cls, corner, r, extra=''):
        res.setdefault(cls, []).append(dict(corner=corner, LB=r['LB'], UB=r['UB'], nodes=r.get('nodes', 0),
                                            status=r.get('status', 'ok'), point=r.get('point'), extra=extra))
        if log is not None:
            log.write('%-22s %-3s %-12s LB=%+.6e UB=%+.6e nodes=%d %s %s\n' % (
                inst['name'], corner, cls, r['LB'], r['UB'], r.get('nodes', 0), r.get('status', ''), extra))
            log.flush()

    half_tan = None
    for corner in G.CORNER_ORDER:
        c = G.CORNERS[corner]
        east = c['C'] is not None
        A, B, T, C = c['A'], c['B'], c['T'], c['C']
        # ---- (H1): squares B, Z, T ; the slide of T is a branch-and-bound variable
        sqs = [B, 15, T]
        box = box_for(inst, sqs, {T: inst['slides']['T']})
        for key in ('m_H1a_lo', 'm_H1a_up', 'm_H1b', 'm_H1c_lo', 'm_H1c_ord'):
            sq_used = [B, 15] if key.startswith('m_H1a') else sqs
            bx = {k: v for k, v in box.items() if int(k[1:]) in sq_used}
            # corner_quantities needs all three squares; give unused ones a point box
            for k, v in box.items():
                if k not in bx:
                    mid = (v[0] + v[1]) / 2
                    bx[k] = (mid, mid)
            prob = Problem(actx, fctx, corner, key, sqs, bx, need=('H1',), L_arb=L_arb, L_float=L_float)
            # the loose classes need no tight bracket
            # the loose classes (margins near 0.4 and 0.85) need no tight bracket
            t = tol if key in ('m_H1a_up', 'm_H1b', 'm_H1a_lo') else (0.01 if key == 'm_H1c_lo' else 0.05)
            r = bnb_min(prob, tol=t)
            record(key[2:], corner, r)
        # ---- (H2): squares A, B, for every piece of the A slide and both values of s
        pA = pieces(inst['slides']['A'][0], inst['slides']['A'][1], nA)
        pC = pieces(inst['slides']['C'][0], inst['slides']['C'][1], nC) if east else [(Fr(0), Fr(0))]
        for (lo, hi) in pA:
            s_plus, s_minus, _, _ = s_rule(inst, (lo, hi), pC[0], east)
            for tag, s in (('+', s_plus), ('-', s_minus)):
                if not (0 < s < 1):
                    record('s_range', corner, dict(LB=-1.0, UB=-1.0), 's%s=%s piece=[%s,%s]' % (tag, s, lo, hi))
                    continue
                box = box_for(inst, [A, B], {A: (lo, hi)})
                for key in ('m_H2a', 'm_H2b'):
                    prob = Problem(actx, fctx, corner, key, [A, B], box, s=s, need=('H2',),
                                   L_arb=L_arb, L_float=L_float)
                    r = bnb_min(prob, tol=tol if key == 'm_H2a' else 1e-3)
                    record(key[2:] + tag, corner, r, 'piece=[%s,%s] s=%s' % (lo, hi, s))
        # ---- (H3): squares C, B at the east corners
        if east:
            for (lo, hi) in pC:
                _, _, sp_plus, sp_minus = s_rule(inst, pA[0], (lo, hi), east)
                for tag, sp in (('+', sp_plus), ('-', sp_minus)):
                    if not (0 < sp < 1):
                        record('s_range', corner, dict(LB=-1.0, UB=-1.0), "s'%s=%s piece=[%s,%s]" % (tag, sp, lo, hi))
                        continue
                    box = box_for(inst, [C, B], {C: (lo, hi)})
                    for key in ('m_H3a', 'm_H3b'):
                        prob = Problem(actx, fctx, corner, key, [C, B], box, sp=sp, need=('H3',),
                                       L_arb=L_arb, L_float=L_float)
                        r = bnb_min(prob, tol=tol if key == 'm_H3a' else 1e-3)
                        record(key[2:] + tag, corner, r, "piece=[%s,%s] s'=%s" % (lo, hi, sp))
        # ---- (G): s_+ - s'_+ > (m+2) tan(delta_B/2) and s'_- - s_- > (m+2) tan(delta_B/2)
        dB = actx.const(inst['delta']['B'])
        tan_half = (dB / 2).tan()
        need_gap = tan_half * (c['m'] + 2)
        worst_plus = None
        worst_minus = None
        for a_piece in pA:
            for c_piece in pC:
                s_plus, s_minus, sp_plus, sp_minus = s_rule(inst, a_piece, c_piece, east)
                gp = s_plus - sp_plus
                gm = sp_minus - s_minus
                if worst_plus is None or gp < worst_plus[0]:
                    worst_plus = (gp, a_piece, c_piece)
                if worst_minus is None or gm < worst_minus[0]:
                    worst_minus = (gm, a_piece, c_piece)
        for tag, w in (('+', worst_plus), ('-', worst_minus)):
            marg = actx.const(w[0]) - need_gap
            r = dict(LB=arb_lower_float(marg), UB=arb_upper_float(marg), nodes=1, status='ok')
            record('G' + tag, corner, r, 'gap=%s need=%.6f' % (w[0], float(need_gap.mid())))
            # direct form: cos(beta/2)(s-s') - (m+2) sin(beta/2) > 0 for beta in [0, delta_B]
            hb = actx.ball(0, inst['delta']['B'] / 2)
            direct = hb.cos() * actx.const(w[0]) - hb.sin() * (c['m'] + 2)
            r2 = dict(LB=arb_lower_float(direct), UB=arb_upper_float(direct), nodes=1, status='ok')
            record('Gdirect' + tag, corner, r2, 'one ball for beta/2')
    return res


def summarise(res):
    """class -> (min LB, UB at that entry, worst corner, total nodes, any node_limit)"""
    out = {}
    for cls, lst in res.items():
        worst = min(lst, key=lambda d: d['LB'])
        if min(d['UB'] for d in lst) < 0:
            worst = min(lst, key=lambda d: d['UB'])
        out[cls] = dict(LB=worst['LB'], UB=min(d['UB'] for d in lst), corner=worst['corner'],
                        nodes=sum(d['nodes'] for d in lst),
                        node_limit=any(d['status'] == 'node_limit' for d in lst),
                        extra=worst.get('extra', ''), point=worst.get('point'))
    return out


def run_one(args):
    name, mode, L = args
    inst = [i for i in load_instances() if i['name'] == name][0]
    t0 = time.time()
    tagL = '' if L is None else '_L%s' % str(L).replace('/', 'over')
    logname = 'verify_arb_detail_%s_%s%s.txt' % (mode, name, tagL)
    with open(logname, 'w') as log:
        res = verify_instance(inst, mode=mode, L=L, log=log)
    summ = summarise(res)
    return name, summ, time.time() - t0


def main():
    mode = 'author'
    only = None
    L = None
    procs = 4
    argv = sys.argv[1:]
    k = 0
    while k < len(argv):
        if argv[k] == '--mode':
            mode = argv[k + 1]; k += 2
        elif argv[k] == '--inst':
            only = argv[k + 1]; k += 2
        elif argv[k] == '--L':
            L = argv[k + 1]; k += 2
        elif argv[k] == '--procs':
            procs = int(argv[k + 1]); k += 2
        else:
            raise SystemExit('unknown argument ' + argv[k])
    insts = load_instances()
    names = [i['name'] for i in insts if only is None or i['name'] == only]
    jobs = [(n, mode, L) for n in names]
    if procs > 1 and len(jobs) > 1:
        import multiprocessing as mp
        with mp.Pool(min(procs, len(jobs))) as pool:
            results = pool.map(run_one, jobs)
    else:
        results = [run_one(j) for j in jobs]
    tagL = '' if L is None else '_L%s' % str(L).replace('/', 'over')
    summary = {}
    lines = []
    all_ok = True
    for name, summ, dt in results:
        summary[name] = summ
        ok = all(v['LB'] > 0 for v in summ.values())
        all_ok = all_ok and ok
        lines.append('instance %s  mode=%s  L=%s  time=%.1fs  %s' % (name, mode, L or 'U', dt,
                                                                    'VERIFIED' if ok else 'NOT VERIFIED'))
        for cls in sorted(summ):
            v = summ[cls]
            lines.append('   %-10s min LB=%+.6e  min UB=%+.6e  worst corner=%s nodes=%d%s  %s' % (
                cls, v['LB'], v['UB'], v['corner'], v['nodes'], ' NODE_LIMIT' if v['node_limit'] else '', v['extra']))
    lines.append('ALL VERIFIED' if all_ok else 'SOME INSTANCE NOT VERIFIED')
    text = '\n'.join(lines)
    print(text)
    with open('verify_arb_summary_%s%s%s.txt' % (mode, '' if only is None else '_' + only, tagL), 'w') as fh:
        fh.write(text + '\n')
    with open('verify_arb_summary_%s%s%s.json' % (mode, '' if only is None else '_' + only, tagL), 'w') as fh:
        json.dump(summary, fh, indent=1)


if __name__ == '__main__':
    main()
