"""analyze.py -- summarise the n = 26 search runs in runs/: per-job statistics and the landscape of distinct
local optima within 1% of U.  Writes runs/summary.txt, runs/landscape.txt and best_configs/*.txt"""
import glob, math, os, collections

U = (7 + 3 * math.sqrt(2)) / 2
WIN = 1.01 * U
N = 26


def read_res(path):
    rows = []
    for l in open(path):
        t = l.split()
        if len(t) == 6:
            rows.append((int(t[0]), int(t[1]), float(t[2]), float(t[3]), int(t[4]), float(t[5])))
    return rows


def read_cfg(path):
    L = [l.split() for l in open(path) if l.strip()]
    out = []
    i = 0
    while i + N < len(L) + 0 and i < len(L):
        if len(L[i]) != 3 or i + N >= len(L) + 1:
            break
        try:
            S = float(L[i][1]); sq = [tuple(float(z) for z in L[i + 1 + k]) for k in range(N)]
        except (IndexError, ValueError):
            break
        out.append((S, sq))
        i += N + 1
    return out


def fold(t):
    d = math.degrees(t) % 90.0
    return d if d <= 45.0 else d - 90.0


def sat_gap(a, b):
    (x1, y1, t1), (x2, y2, t2) = a, b
    dx, dy = x2 - x1, y2 - y1
    c1, s1, c2, s2 = math.cos(t1), math.sin(t1), math.cos(t2), math.sin(t2)
    h = .5 * (abs(c1 * c2 + s1 * s2) + abs(s2 * c1 - c2 * s1))
    return max(abs(dx * c1 + dy * s1), abs(-dx * s1 + dy * c1), abs(dx * c2 + dy * s2), abs(-dx * s2 + dy * c2)) - .5 - h


def signature(S, sq, ctol=1e-6):
    """tilt angles (deg, folded to (-45,45], rounded) of the squares held by at least two contacts"""
    n = len(sq)
    deg = [0] * n
    for i in range(n):
        for j in range(i + 1, n):
            if sat_gap(sq[i], sq[j]) < ctol:
                deg[i] += 1; deg[j] += 1
        x, y, t = sq[i]
        hw = .5 * (abs(math.cos(t)) + abs(math.sin(t)))
        for m in (x - hw, S - x - hw, y - hw, S - y - hw):
            if m < ctol:
                deg[i] += 1
    ang = collections.Counter()
    loose = 0
    for i in range(n):
        a = fold(sq[i][2])
        if deg[i] < 2:
            loose += 1
        if abs(a) > 0.02 and deg[i] >= 2:
            ang[round(abs(a), 2)] += 1
    return ang, loose


def main():
    fams = collections.OrderedDict()
    land = {}     # key = round(S,6) -> dict(count, fams, reps)
    lines = []
    for res in sorted(glob.glob('runs/*.res')):
        name = os.path.basename(res)[:-4]
        if name.startswith(('fix_', 'fix2_', 'dbg')):
            continue
        rows = read_res(res)
        if not rows:
            continue
        # merge the second-pass results (longer polish) for the starts that had not converged
        fixres = 'runs/fix_%s.res' % name
        nfix = 0
        if os.path.exists(fixres):
            fx = {r[0]: r for r in read_res(fixres)}
            nfix = len(fx)
            rows = [fx.get(r[0], r) if r[0] in fx else r for r in rows]
            rows = [(r[0], r[1], r[2], r[3], r[4], r0[5]) for r, r0 in zip(rows, read_res(res))]
        feas = [r for r in rows if r[3] < 1e-9]
        best = min([r[2] for r in feas]) if feas else float('nan')
        hits = sum(1 for r in feas if abs(r[2] - U) < 1e-6)
        below9 = sum(1 for r in feas if r[2] < U - 1e-9)
        below7 = sum(1 for r in feas if r[2] < U - 1e-7)
        inwin = sum(1 for r in feas if r[2] <= WIN)
        Es = [r[5] for r in rows if r[5] >= 0]
        zeroE = sum(1 for e in Es if e < 1e-20)
        minE = min(Es) if Es else float('nan')
        medE = sorted(Es)[len(Es) // 2] if Es else float('nan')
        unconv = sum(1 for r in rows if r[3] >= 1e-9 and r[2] < WIN and (r[5] < 0 or r[5] < 1e-12))
        lines.append('%-22s starts=%6d polished_feasible=%6d in_window=%6d at_U(1e-6)=%6d below_U-1e-9=%d below_U-1e-7=%d best-U=%+.3e unconverged_in_window=%d minE=%.3e medE=%.3e zeroE=%d'
                     % (name, len(rows), len(feas), inwin, hits, below9, below7, best - U, unconv, minE, medE, zeroE))
        cfgs = read_cfg(res[:-4] + '.cfg')
        if os.path.exists('runs/fix_%s.cfg' % name):
            cfgs += read_cfg('runs/fix_%s.cfg' % name)
        for S, sq in cfgs:
            if S > WIN:
                continue
            key = round(S, 6)
            d = land.setdefault(key, dict(count=0, fams=collections.Counter(), reps=[]))
            d['count'] += 1
            d['fams'][name.split('_')[0] + '_' + (name.split('_')[1] if '_' in name else '')] += 1
            d['reps'].append((S, sq))
    open('runs/summary.txt', 'w').write('\n'.join(lines) + '\n')
    print('\n'.join(lines))
    # merge keys that differ by rounding
    keys = sorted(land)
    merged = []
    for k in keys:
        if merged and k - merged[-1][0] < 2.5e-6:
            m = merged[-1][1]
            m['count'] += land[k]['count']; m['fams'].update(land[k]['fams']); m['reps'] += land[k]['reps']
        else:
            merged.append((k, land[k]))
    out = ['# distinct local optima with side <= 1.01 U = %.6f found by the search (polished, max violation < 1e-9)' % WIN,
           '# side, side-U, times found, number of tilted squares held by >=2 contacts (count:configs), most common tilt-angle sets, families']
    os.makedirs('best_configs', exist_ok=True)
    for k, d in merged:
        sigc = collections.Counter()
        nt = collections.Counter()
        for (S, sq) in d['reps'][:600]:
            ang, loose = signature(S, sq)
            sigc[tuple(sorted(ang.items()))] += 1
            nt[sum(ang.values())] += 1
        Smin = min(S for S, _ in d['reps'])
        top = sigc.most_common(3)
        desc = ' ; '.join('[%s] in %d' % (' '.join('%.2fx%d' % (a_, c_) for a_, c_ in sig), cnt) for sig, cnt in top)
        ntd = ','.join('%d:%d' % (kk, vv) for kk, vv in sorted(nt.items()))
        out.append('%.7f  %+.3e  found=%5d  held_tilted_count:configs={%s}  most_common_tilt_sets(deg x count): %s  found_by=%s'
                   % (Smin, Smin - U, d['count'], ntd, desc,
                      ','.join('%s:%d' % kv for kv in d['fams'].most_common(5))))
        S, sq = min(d['reps'])
        with open('best_configs/side_%.6f.txt' % k, 'w') as f:
            f.write('0 %.15f 0.000e+00\n' % S)
            for q in sq:
                f.write('%.17g %.17g %.17g\n' % q)
    open('runs/landscape.txt', 'w').write('\n'.join(out) + '\n')
    print('\n'.join(out[:60]))
    print('distinct optima in window:', len(merged))


if __name__ == '__main__':
    main()
