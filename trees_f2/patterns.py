"""patterns.py -- task A: which marks carry which core roles in the tight classes (floating point).

Board L0 = 28107/5000 with c1's marks (cfg_n26master_56214_10000.json).  Every side-U configuration of
the search is centred in the board, and each of its 8 images is classified by nearest marks.  For an
image whose unassigned set is the class representative (the lexicographically smaller of the set and its
half-turn image, as in c1's class list), every symmetry h of the board that brings the image into the
catalogue orientation gives a pattern: (h, role -> mark).  The catalogue core is symmetric under
y -> U - y with a relabelling of the roles, so the two descriptions of one pattern are merged.

Output: patterns.json (per class: patterns with counts, slide ranges, loose marks and their ranges),
patterns_summary.txt, and controls/<class>.json with example configurations per pattern.
"""
import json
import math
import os
import sys
from collections import Counter, defaultdict

import numpy as np

import f1lib as F

L, RHO, MARKS = F.load_cfg()
Lf = float(L)
MF = [(float(x), float(y)) for x, y in MARKS]
HALF = F.half_turn_perm(MARKS, L)
SH = (Lf - F.U) / 2


def canon(h, rm):
    """merge (h, role->mark) with its mirror description (fy after h, roles relabelled)."""
    h2 = (h[0], h[1], 1 - h[2])
    rm2 = tuple(rm[F.ROLES.index(F.FY_ROLE[r])] for r in F.ROLES)
    return min((h, tuple(rm)), (h2, rm2))


def main():
    cfgs = F.load_configs()
    print('side-U configurations:', len(cfgs), flush=True)
    cls_count = Counter()
    pat = defaultdict(lambda: defaultdict(lambda: dict(count=0, slide_lo=None, slide_hi=None, ex=[], loose={})))
    nomatch = Counter()
    worst_core = 0.0
    nimg = 0
    multi = Counter()
    for (name, S, P) in cfgs:
        Pc = P.copy()
        off = (Lf - S) / 2
        Pc[:, 0] += off
        Pc[:, 1] += off
        for g in F.SYMS:
            I = F.sym_apply(g, Pc, Lf)
            own, worst, gap = F.owners(I, MF)
            nimg += 1
            worst_core = max(worst_core, worst)
            if len(set(own.tolist())) != 26:
                nomatch['shared mark'] += 1
                continue
            un = tuple(sorted(set(range(30)) - set(own.tolist())))
            un2 = tuple(sorted(HALF[k] for k in un))
            rep = min(un, un2)
            cls_count[rep] += 1
            if un != rep:
                continue
            found = set()
            for h in F.SYMS:
                Q = F.sym_apply(h, I, Lf)
                Q[:, 0] -= SH
                Q[:, 1] -= SH
                m = F.match(Q)
                if m is None or m[1] > 1e-5:
                    continue
                arg, r, sl = m
                key = canon(h, [int(own[j]) for j in arg])
                if key in found:
                    continue
                found.add(key)
                h0, rm = key
                # recompute in the canonical description so that slides and loose data are consistent
                Qc = F.sym_apply(h0, I, Lf)
                Qc[:, 0] -= SH
                Qc[:, 1] -= SH
                mc = F.match(Qc)
                argc, rc, slc = mc
                rec = pat[rep][key]
                rec['count'] += 1
                if rec['slide_lo'] is None:
                    rec['slide_lo'] = slc.copy()
                    rec['slide_hi'] = slc.copy()
                else:
                    rec['slide_lo'] = np.minimum(rec['slide_lo'], slc)
                    rec['slide_hi'] = np.maximum(rec['slide_hi'], slc)
                core_sq = set(argc.tolist())
                for j in range(26):
                    if j in core_sq:
                        continue
                    mk = int(own[j])
                    x, y, th = I[j]
                    tf = float(F.fold(np.array([th]))[0])
                    tilt = abs(abs(tf) - math.pi / 4) < 0.3
                    d = rec['loose'].setdefault(mk, [x, x, y, y, 0, 0])
                    d[0] = min(d[0], x); d[1] = max(d[1], x); d[2] = min(d[2], y); d[3] = max(d[3], y)
                    d[4 if tilt else 5] += 1
                exd = dict(name=name, g=list(g), side=S, poses=I.tolist(), owners=own.tolist())
                if len(rec['ex']) < 6:
                    rec['ex'].append(exd)
                # examples with the largest slide of each sliding role (controls at the edge of the family)
                ext = rec.setdefault('ext', {})
                for kk, rr in enumerate(F.ROLES):
                    if rr in F.SLIDE and (rr not in ext or slc[kk] > ext[rr][0]):
                        ext[rr] = (float(slc[kk]), exd)
            if not found:
                nomatch['no catalogue match'] += 1
            multi[len(found)] += 1
    print('images', nimg, 'largest nearest-mark distance', worst_core, 'problems', dict(nomatch), flush=True)
    print('patterns per representative image:', dict(multi))
    # ---- comparison with the coordinator's census
    cmp_lines = []
    try:
        co = json.load(open(os.path.join(F.SQ, 'coordinator', 'tight_classes_U_engine_order.json')))
        cset = {tuple(c['unassigned']): c['count'] for c in co['classes']}
        mine = dict(cls_count)
        same = set(cset) == set(mine)
        diff = sum(abs(cset.get(k, 0) - mine.get(k, 0)) for k in set(cset) | set(mine))
        cmp_lines.append('coordinator engine-order census: %d classes; mine at board L0: %d classes; same set: %s; total count difference %d'
                         % (len(cset), len(mine), same, diff))
        if not same:
            cmp_lines.append('  only coordinator: %s' % sorted(set(cset) - set(mine)))
            cmp_lines.append('  only mine: %s' % sorted(set(mine) - set(cset)))
    except Exception as e:
        cmp_lines.append('coordinator engine-order file not read: %r' % e)
    try:
        co = json.load(open(os.path.join(F.SQ, 'coordinator', 'tight_classes_U.json')))
        # file order -> engine order: rows 2, 4, 6 reversed
        f2e = list(range(30))
        for r in (1, 3, 5):
            for j in range(5):
                f2e[5 * r + j] = 5 * r + 4 - j
        conv = {}
        for c in co['classes']:
            un = tuple(sorted(f2e[k] for k in c['unassigned']))
            un2 = tuple(sorted(HALF[k] for k in un))
            conv[min(un, un2)] = c['count']
        same = set(conv) == set(cls_count)
        cmp_lines.append('coordinator file-order census converted with rows 2,4,6 reversed: same class set as mine: %s; identical as written (no conversion): %s'
                         % (same, set(tuple(c['unassigned']) for c in co['classes']) == set(cls_count)))
    except Exception as e:
        cmp_lines.append('coordinator file-order census not read: %r' % e)
    print('\n'.join(cmp_lines))
    # ---- output
    out = dict(L=str(L), configurations=len(cfgs), images=nimg, classes=[])
    os.makedirs(os.path.join(F.HERE, 'controls'), exist_ok=True)
    lines = cmp_lines + ['']
    for rep, cnt in cls_count.most_common():
        ps = pat[rep]
        plist = []
        for key, rec in sorted(ps.items(), key=lambda kv: -kv[1]['count']):
            h0, rm = key
            core_marks = set(rm)
            loose = sorted(set(range(30)) - set(rep) - core_marks)
            plist.append(dict(h=list(h0), role_mark={str(r): m for r, m in zip(F.ROLES, rm)}, count=rec['count'],
                              slide_lo={str(r): round(float(v), 6) for r, v in zip(F.ROLES, rec['slide_lo']) if r in F.SLIDE},
                              slide_hi={str(r): round(float(v), 6) for r, v in zip(F.ROLES, rec['slide_hi']) if r in F.SLIDE},
                              loose_marks=loose,
                              loose={str(m): dict(x=[round(v[0], 4), round(v[1], 4)], y=[round(v[2], 4), round(v[3], 4)], tilted=v[4], axis=v[5])
                                     for m, v in sorted(rec['loose'].items())}))
        out['classes'].append(dict(unassigned=list(rep), images=cnt, images_rep=sum(p['count'] for p in plist), patterns=plist))
        json.dump(dict(unassigned=list(rep), patterns=[dict(h=list(k[0]), role_mark=list(k[1]), examples=r['ex'] + [dict(v[1], extreme_role=rr, slide=v[0]) for rr, v in sorted(r.get('ext', {}).items())])
                                                         for k, r in sorted(ps.items(), key=lambda kv: -kv[1]['count'])]),
                  open(os.path.join(F.HERE, 'controls', 'class_%s.json' % '_'.join(map(str, rep))), 'w'))
        lines.append('class %s: %d images, %d patterns' % (rep, cnt, len(plist)))
        for p in plist:
            A = max(p['slide_hi'][str(r)] for r in (0, 3, 6, 9)); C = max(p['slide_hi'][str(r)] for r in (22, 24)); T = max(p['slide_hi'][str(r)] for r in (12, 14, 16, 18))
            lines.append('   h=%s count=%d core marks %s  max slides A %.4f C %.4f T %.4f  loose marks %s'
                         % (p['h'], p['count'], [p['role_mark'][str(r)] for r in F.ROLES], A, C, T, p['loose_marks']))
    json.dump(out, open(os.path.join(F.HERE, 'patterns.json'), 'w'), indent=1)
    open(os.path.join(F.HERE, 'patterns_summary.txt'), 'w').write('\n'.join(lines) + '\n')
    print('\n'.join(lines[:80]))


if __name__ == '__main__':
    main()
