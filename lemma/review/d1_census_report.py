"""d1_census_report.py -- tables and pictures from census_configs.json (task D).
Also evaluates the hypotheses of Theorem 1 pointwise at every configuration (with the
assignment and symmetry of the wide-slide matching) and checks the validity of the
configurations with extreme slides as packings of all 26 squares in high precision."""
import json
import math
import collections
import numpy as np

import d1_geom as G
import d1_census as C
import d1_thm1_check as T

U = G.U_FLOAT
CORNER_SQ = (0, 3, 6, 9)
COLUMN_SQ = (22, 24)
ARM_SQ = (12, 14, 16, 18)
ROLE_COL = {'A': '#f4c27a', 'B': '#e98b6d', 'C': '#9ecae1', 'Z': '#756bb1', 'T': '#bcbddc'}


def sym_by_name(P, S, name):
    for nm, Q in C.symmetries(P, S):
        if nm == name:
            return Q
    raise KeyError(name)


def all_pairs_check(P, S, dps=40):
    """all 26 squares: smallest separating-axis value over the 325 pairs and the largest
    wall violation, in mpmath with dps digits (the stored floats are taken as exact)."""
    import mpmath as mp
    mp.mp.dps = dps
    n = P.shape[0]
    V = []
    AX = []
    for k in range(n):
        cx, cy, th = mp.mpf(P[k, 0]), mp.mpf(P[k, 1]), mp.mpf(P[k, 2])
        co, si = mp.cos(th), mp.sin(th)
        V.append([(cx + (s1 * co - s2 * si) / 2, cy + (s1 * si + s2 * co) / 2)
                  for s1, s2 in ((1, 1), (-1, 1), (-1, -1), (1, -1))])
        AX.append([(co, si), (-si, co)])
    worst = None
    for i in range(n):
        for j in range(i + 1, n):
            if (P[i, 0] - P[j, 0]) ** 2 + (P[i, 1] - P[j, 1]) ** 2 > 2.1:
                continue
            best = None
            for nrm in AX[i] + AX[j]:
                pi_ = [nrm[0] * v[0] + nrm[1] * v[1] for v in V[i]]
                pj_ = [nrm[0] * v[0] + nrm[1] * v[1] for v in V[j]]
                g = max(min(pj_) - max(pi_), min(pi_) - max(pj_))
                if best is None or g > best:
                    best = g
            if worst is None or best < worst[0]:
                worst = (best, i, j)
    Sm = mp.mpf(S)
    wall = max(max(max(-v[0], -v[1], v[0] - Sm, v[1] - Sm) for v in V[k]) for k in range(n))
    return float(worst[0]), (worst[1], worst[2]), float(wall)


def svg_picture(P, S, assign, fname, title=''):
    """P: (26,3) in the matched symmetry; assign: list of 15 square indices for G.CORE"""
    sc = 90.0
    pad = 20
    W = S * sc + 2 * pad
    out = ['<svg xmlns="http://www.w3.org/2000/svg" width="%.0f" height="%.0f" viewBox="0 0 %.1f %.1f">' % (W, W + 24, W, W + 24),
           '<rect x="0" y="0" width="%.1f" height="%.1f" fill="white"/>' % (W, W + 24),
           '<rect x="%d" y="%d" width="%.2f" height="%.2f" fill="none" stroke="black" stroke-width="2"/>' % (pad, pad, S * sc, S * sc)]
    role_of = {assign[k]: G.CORE[k] for k in range(15)}
    for j in range(P.shape[0]):
        vs = G.square_vertices(P[j, 0], P[j, 1], P[j, 2])
        pts = ' '.join('%.2f,%.2f' % (pad + v[0] * sc, pad + (S - v[1]) * sc) for v in vs)
        if j in role_of:
            col = ROLE_COL[G.ROLE[role_of[j]]]
            lab = '%s%d' % (G.ROLE[role_of[j]], role_of[j])
        else:
            col = '#f0f0f0'
            lab = ''
        out.append('<polygon points="%s" fill="%s" stroke="#333" stroke-width="1"/>' % (pts, col))
        if lab:
            out.append('<text x="%.1f" y="%.1f" font-size="12" text-anchor="middle" font-family="sans-serif">%s</text>' % (
                pad + P[j, 0] * sc, pad + (S - P[j, 1]) * sc + 4, lab))
    out.append('<text x="%d" y="%.1f" font-size="12" font-family="sans-serif">%s</text>' % (pad, W + 16, title))
    out.append('</svg>')
    with open(fname, 'w') as fh:
        fh.write('\n'.join(out))


def main():
    recs = json.load(open('census_configs.json'))
    instances = C.load_instances()
    items = C.load_exact() + C.load_a1_samples() + C.load_best()
    srch, counts = C.load_search()
    items += srch
    assert len(items) == len(recs)
    lines = []
    P_ = lambda s: (lines.append(s), print(s, flush=True))
    by_src = collections.OrderedDict()
    for r in recs:
        by_src.setdefault(r['source'], []).append(r)
    names = [i['name'] for i in instances]
    P_('COVERAGE (number of configurations inside N(T, rho, delta), best of 8 symmetries and all assignments)')
    P_('%-22s' % 'instance' + ''.join('%14s' % s for s in by_src) + '%14s' % 'all')
    P_('%-22s' % 'configurations' + ''.join('%14d' % len(v) for v in by_src.values()) + '%14d' % len(recs))
    for n in names:
        row = '%-22s' % n
        for s, R in by_src.items():
            row += '%14d' % sum(r['norm'][n] <= 1.0 for r in R)
        row += '%14d' % sum(r['norm'][n] <= 1.0 for r in recs)
        P_(row)
    P_('')
    P_('SMALLEST UNIFORM TOLERANCE')
    for s, R in by_src.items():
        rf = np.array([r['r_free'] for r in R])
        rfam = np.array([r['r_fam'] for r in R])
        rw = np.array([r['r_wide'] for r in R])
        P_('%-12s n=%5d  r_free (Prop. 4 slides): max %.3e   r_fam (T_fam): max %.4f, %d above 1e-4   r_wide (T_wide): max %.3e' % (
            s, len(R), rf.max(), rfam.max(), int((rfam > 1e-4).sum()), rw.max()))
    P_('')
    P_('SLIDES (assignment of the T_wide matching; four corner squares, two column squares, four arms per configuration)')
    for src_sel, label in ((None, 'all sources'), ('a1_samples', 'a1 samples'), ('a2_runs', 'search')):
        A, Cc, Tt = [], [], []
        for r in recs:
            if src_sel and r['source'] != src_sel:
                continue
            for k, v in r['slides_wide'].items():
                k = int(k)
                (A if k in CORNER_SQ else Cc if k in COLUMN_SQ else Tt).append(v)
        for nm, arr, ref in (('corner', A, 0.30), ('column', Cc, 0.63), ('arm', Tt, 0.21)):
            arr = np.array(arr)
            q = np.quantile(arr, [0.5, 0.9, 0.99, 0.999])
            P_('  %-11s %-7s n=%6d  min %+.2e  median %.4f  90%% %.4f  99%% %.4f  99.9%% %.4f  max %.6f   share below 1e-6: %.3f   above T_fam end %.2f: %d' % (
                label, nm, len(arr), arr.min(), q[0], q[1], q[2], q[3], arr.max(), float((np.abs(arr) < 1e-6).mean()), ref, int((arr > ref).sum())))
    P_('')
    # pointwise hypotheses with the wide matching
    nok = 0
    worst = {}
    min_pair = 1e9
    max_pair = -1e9
    for it, r in zip(items, recs):
        Q = sym_by_name(it['P'], it['side'], r['sym_wide'])
        cfg = {G.CORE[k]: (Q[a, 0], Q[a, 1], Q[a, 2]) for k, a in enumerate(r['assign_wide'])}
        fc = T.full_check(cfg, it['side'], it['side'])
        nok += fc['hyp_ok']
        for k, v in fc['margins'].items():
            worst[k] = min(worst.get(k, 1e9), v)
        min_pair = min(min_pair, fc['min_pair'])
        max_pair = max(max_pair, max(fc['pair'].values()))
        r['hyp_ok'] = bool(fc['hyp_ok'])
    P_('POINTWISE HYPOTHESES OF THEOREM 1 (float evaluation at each configuration)')
    P_('  hypotheses hold at %d of %d configurations' % (nok, len(recs)))
    P_('  smallest margins over all configurations: ' + ', '.join('%s %.4f' % (k, v) for k, v in sorted(worst.items())))
    P_('  side minus right-hand side of Theorem 1, over both pairs of corners: min %.2e, max %.2e' % (min_pair, max_pair))
    P_('')
    # configurations with a slide outside T_fam
    out = [(it, r) for it, r in zip(items, recs) if r['r_fam'] > 1e-4]
    P_('CONFIGURATIONS WITH A SLIDE OUTSIDE T_fam: %d' % len(out))
    out.sort(key=lambda p: -p[1]['r_fam'])
    for it, r in out:
        sw = r['slides_wide']
        ex = {k: round(v, 4) for k, v in sw.items()
              if (int(k) in CORNER_SQ and v > 0.30) or (int(k) in COLUMN_SQ and v > 0.63) or (int(k) in ARM_SQ and v > 0.21)}
        gap, pr, wall = all_pairs_check(it['P'], it['side'])
        P_('  %-26s side-U %+.1e  slides beyond T_fam %s  tolerance needed with T_fam %.4f; as a packing of 26 squares (40 digits): smallest gap %+.1e, largest wall violation %+.1e' % (
            r['name'], it['side'] - U, ex, r['r_fam'], gap, wall))
    # pictures: largest arm slide and largest corner slide
    def pick(sqset):
        best = None
        for it, r in zip(items, recs):
            m = max(v for k, v in r['slides_wide'].items() if int(k) in sqset)
            if best is None or m > best[0]:
                best = (m, it, r)
        return best
    for tag, sqset in (('arm', ARM_SQ), ('corner', CORNER_SQ), ('column', COLUMN_SQ)):
        m, it, r = pick(sqset)
        Q = sym_by_name(it['P'], it['side'], r['sym_wide'])
        fn = 'census_max_%s_slide.svg' % tag
        svg_picture(Q, it['side'], r['assign_wide'], fn, '%s: largest %s slide %.4f (roles A corner, B inner, C column, T arm, Z centre)' % (r['name'], tag, m))
        P_('picture %s: %s, slide %.6f' % (fn, r['name'], m))
    # validity of a random sample as packings of 26 squares
    rng = np.random.default_rng(1)
    idx = rng.choice(len(items), 300, replace=False)
    gaps, walls = [], []
    for k in idx:
        gap, pr, wall = all_pairs_check(items[k]['P'], items[k]['side'], dps=30)
        gaps.append(gap)
        walls.append(wall)
    P_('VALIDITY SAMPLE: 300 random configurations as packings of 26 squares: smallest pair gap %.2e, largest wall violation %.2e' % (min(gaps), max(walls)))
    with open('census_summary.txt', 'w') as fh:
        fh.write('\n'.join(lines) + '\n')
    with open('census_configs.json', 'w') as fh:
        json.dump(recs, fh)


if __name__ == '__main__':
    main()
