"""h1_cover.py -- builds and checks the cover file of the split trees of class (10,12,13,19) (agent h1).

Input: the cover file of agent f1 (cover_10_12_13_19.json, copied into this folder; format of LEAF_SPEC.md Section 7)
and my records (collect.py).  Output: cover_10_12_13_19_h1.json in the same format, and a printed check.

What changes relative to f1's file.  The three level-3 pieces of the south-west group-2 tree that did not close,
w02_a0_r04_0 (bins 92-97 of the inner square), w02_a0_r04_1 (bins 98-102) and w02_a0_r04_2 (bins 103-107), are
replaced by 16 level-4 pieces h1_bin092 ... h1_bin107, one per angle bin of the K = 270 grid, each with the corner
square inside its angle window (constraint 0).  f1's level-4 entries x02_a0_bin092 ... x02_a0_bin113 are dropped;
the piece w02_a0_r04_3 (bins 108-113), which closed as one piece, stays a final piece.  Each h1_bin piece is proved
by one or several sub-pieces of mine; they are listed under "h1_subpieces" with their restrictions.

The check has two parts.
(1) Level of the K = 270 bins, the check of d1's d2_cover.py written again: a signature is one angle bin for each
    tile that occurs in an angle restriction and one side for each half-plane constraint; every signature must be
    admitted by a final piece.
(2) Sub-pieces: the set of a piece h1_bin<a> is {angle of tile 0 in the window W = old bins 0-5 and 264-269} x
    {angle of tile 5 in old bin a}.  A sub-piece restricts tile 0 to a union of old bins and tile 5 to a closed
    interval [t_lo, t_hi] of t = tan(theta/2) given by exact fractions (breakpoints of its own refined grid).
    The interval of old bin a is cut at all end points of the sub-pieces; for every old bin b of W and every
    resulting elementary interval there must be a sub-piece with verdict PROVED whose tile-0 bins contain b and
    whose t-interval contains the elementary interval.  Sub-pieces with half-planes are not used by this program.
A square whose angle is a breakpoint lies in two closed bins and is covered by either.
Usage: python h1_cover.py [--write]
"""
import hashlib
import itertools
import json
import os
import sys
from fractions import Fraction as Fr

import collect as C

HERE = os.path.dirname(os.path.abspath(__file__))
LO, HI = 92, 107
WINDOW = set(range(0, 6)) | set(range(264, 270))


def old_bins_of_tile0(rec, spec, g, gg):
    """tile-0 restriction of a record as a set of old (K = 270) bins; None if tile 0 is not restricted.
    A new bin belongs to one old bin (the grids are refinements of the K = 270 grid); an old bin counts as admitted
    only if all its new bins are kept."""
    if 'old2new' in spec:
        o2n = spec['old2new']
    else:
        M = rec['M']
        shift = (HI - LO + 1) * (M - 1)
        o2n = [[x, x] if x < LO else ([LO + (x - LO) * M, LO + (x - LO) * M + M - 1] if x <= HI else [x + shift, x + shift]) for x in range(270)]
    # the refinement is checked with exact fractions: the new bins of every old bin run from its lower to its upper breakpoint
    for x in range(270):
        assert gg[o2n[x][0]] == g[x] and gg[o2n[x][1] + 1] == g[x + 1], (rec['tag'], x)
    kept = None
    for r in rec['restr']:
        for (t, lo, hi) in r.get('BINS', []):
            if t == 0:
                kept = kept or set()
                kept |= set(range(lo, hi + 1))
    if kept is None:
        return None
    return set(x for x in range(270) if all(nb in kept for nb in range(o2n[x][0], o2n[x][1] + 1)))


def header_restrictions(tag, r, spec, headers):
    """Restrictions of a piece taken from the header of its certificate file (cert_headers.py), after checking that the
    file is the one of the record (SHA-256), that its board, marks, grid, tiles and assigned set are those of the
    problem file, and that its restriction lines equal the restrictions of the record.  None if no header is on file."""
    h = headers.get(tag + '.cert')
    if h is None or r.get('cert_sha256') != h['sha256']:
        return None
    T = spec['tiles']
    ok = (h['L'] == ['L %s' % spec['L_exact']] and h['RHO'] == ['RHO %s' % spec['rho_exact']] and h['n_marks'] == len(spec['marks_exact'])
          and h['marks_sha256'] == hashlib.sha256(chr(10).join('%s %s' % (x, y) for x, y in spec['marks_exact']).encode()).hexdigest()
          and h['n_grid'] == len(spec['grid']) and h['grid_sha256'] == hashlib.sha256(chr(10).join('%d %d' % (p, q) for p, q in spec['grid']).encode()).hexdigest()
          and h['TILES'] == ['TILES %d %s' % (len(T), ' '.join(map(str, T)))] and h['ASSIGNED'] == ['ASSIGNED %d %s' % (len(T), ' '.join(map(str, T)))])
    lines = []
    for rr in r['restr']:
        for (i, A, B, c) in rr.get('HALF', []):
            lines.append('RHALF %d %d %d %d' % (i, int(A), int(B), int(c * 1024)))
        for (i, lo, hi) in rr.get('BINS', []):
            lines.append('RBINS %d %d %d' % (i, lo, hi))
    if not ok or lines != h['restriction_lines']:
        raise AssertionError('header of %s.cert does not match its record' % tag)
    restr = []
    for ln in h['restriction_lines']:
        w = ln.split()
        assert w[0] == 'RBINS', 'half-planes are not used by this program'
        restr.append(dict(BINS=[[int(w[1]), int(w[2]), int(w[3])]]))
    return restr


def subpieces():
    recs = C.load()
    headers = {}
    for f in ('grid_nodes/cert_headers.json', 'controls/_hdr_local.json'):
        if os.path.exists(os.path.join(HERE, f)):
            headers.update(json.load(open(os.path.join(HERE, f))))
    spec1 = json.load(open(os.path.join(HERE, 'specs', 'c10_12_13_19_r1.json')))
    g = [Fr(p, q) for p, q in spec1['grid']]
    out = {}
    for tag, r in recs.items():
        if r.get('half'):
            continue
        t0, t1 = [Fr(x) for x in r['t_interval']]
        # check the exact interval against the refined grid of the record
        spec = json.load(open(os.path.join(HERE, 'specs', r['spec'])))
        gg = [Fr(p, q) for p, q in spec['grid']]
        lo, hi = r['tile5_bins']
        assert gg[lo] == t0 and gg[hi + 1] == t1, tag
        t5 = [x for rr in r['restr'] for x in rr.get('BINS', []) if x[0] == 5]
        t0r = [x for rr in r['restr'] for x in rr.get('BINS', []) if x[0] == 0]
        if r.get('sel', '0,2') != '0,2' or not t5 or (not t0r and [lo, hi] == [0, r['K'] - 1]):
            continue                     # whole statement trees and other statements are not sub-pieces of the open piece
        assert t5 == [[5, lo, hi]], tag
        hr = header_restrictions(tag, r, spec, headers)
        if hr is not None:
            r = dict(r, restr=hr)        # from here on the restrictions are those of the certificate header
        out[tag] = dict(tag=tag, grid=r['spec'], M=r['M'], K=r['K'], tile5_bins=[lo, hi], t_interval=r['t_interval'], tile0_old_bins=sorted(old_bins_of_tile0(r, spec, g, gg) if old_bins_of_tile0(r, spec, g, gg) is not None else range(270)),
                        restr=r['restr'], verdict=r.get('verdict'), engine_result=r.get('engine_result'), nodes=r.get('nodes'), exc=r.get('exc'), cont=r.get('cont'),
                        engine_time=r.get('engine_time'), checker_time=r.get('checker_time'), checker=r.get('checker'), cert_sha256=r.get('cert_sha256'), e1check2=r.get('e1check2'), e1check2_time=r.get('e1check2_time'), e1_cert_sha256=r.get('e1_cert_sha256'),
                        record=r['_file'], host=r.get('host'), header_checked=hr is not None, header_restriction_lines=(headers.get(tag + '.cert') or {}).get('restriction_lines'))
    return out, g


def bin_status(a, subs, g, level):
    """level 'PROVED': exact; level 'engine': engine closed (floating point) or PROVED.  Returns (covered, tags used)"""
    def ok(s):
        # an exact level counts a piece only if the restriction lines of its certificate header were read and compared
        if level == 'PROVED':            # accepted by checker_f1
            return s['verdict'] == 'PROVED' and s['header_checked']
        if level == 'both':              # accepted by checker_f1 and by e1check2
            return s['verdict'] == 'PROVED' and (s.get('e1check2') or '').startswith('ACCEPT') and s['header_checked']
        if level == 'either':            # accepted by at least one of the two exact checkers
            return (s['verdict'] == 'PROVED' or (s.get('e1check2') or '').startswith('ACCEPT')) and s['header_checked']
        return s['engine_result'] in ('EXCLUDED', 'CLOSED')
    T0, T1 = g[a], g[a + 1]
    cand = [s for s in subs.values() if ok(s) and Fr(s['t_interval'][0]) < T1 and Fr(s['t_interval'][1]) > T0]
    pts = sorted(set([T0, T1] + [x for s in cand for x in (Fr(s['t_interval'][0]), Fr(s['t_interval'][1])) if T0 < x < T1]))
    used = set()
    for b in sorted(WINDOW):
        for u, v in zip(pts[:-1], pts[1:]):
            hit = [s for s in cand if b in s['tile0_old_bins'] and Fr(s['t_interval'][0]) <= u and Fr(s['t_interval'][1]) >= v]
            if not hit:
                return False, []
            # prefer the piece with the widest interval, then the smallest tag, so that the list is deterministic
            hit.sort(key=lambda s: (-(Fr(s['t_interval'][1]) - Fr(s['t_interval'][0])), -len(s['tile0_old_bins']), s['tag']))
            used.add(hit[0]['tag'])
    return True, sorted(used)


def signature_check(d):
    """part (1): every signature of the K = 270 level is admitted by a final piece (per tree)"""
    K = d['K']
    cons = {int(k): v for k, v in d['constraints'].items()}
    info = {}
    for cid, c in cons.items():
        if 'BINS' in c['inside']:
            ins = set(b for (t, lo, hi) in c['inside']['BINS'] for b in range(lo, hi + 1))
            outs = set(b for (t, lo, hi) in c['outside']['BINS'] for b in range(lo, hi + 1))
            assert (ins | outs) == set(range(K)), cid
            info[cid] = ('BINS', c['tile'], ins, outs)
        else:
            (t1, A1, B1, c1), = c['inside']['HALF']
            (t2, A2, B2, c2), = c['outside']['HALF']
            assert t1 == t2 == c['tile'] and (A2, B2, c2) == (-A1, -B1, -c1), cid
            info[cid] = ('HALF', c['tile'])
    replaced = set(d['replaced'])
    res = {}
    for tree in sorted(set(p['tree'] for p in d['pieces'])):
        pieces = [p for p in d['pieces'] if p['tree'] == tree and p['piece'] not in replaced]
        used = set(c for p in pieces for c in p['inside'] + p['violated'])
        bin_tiles = sorted(set(info[c][1] for c in used if info[c][0] == 'BINS') | set(p['bins'][0] for p in pieces if p['bins']))
        half_ids = sorted(c for c in used if info[c][0] == 'HALF')

        def admits(p, bins, sides):
            for c in p['inside']:
                if info[c][0] == 'BINS':
                    if bins[info[c][1]] not in info[c][2]:
                        return False
                elif sides[c] != 'in':
                    return False
            for c in p['violated']:
                if info[c][0] == 'BINS':
                    if bins[info[c][1]] not in info[c][3]:
                        return False
                elif sides[c] != 'out':
                    return False
            if p['bins']:
                t, lo, hi = p['bins']
                if not (lo <= bins[t] <= hi):
                    return False
            return True
        nsig = 0
        miss = []
        for bsel in itertools.product(range(K), repeat=len(bin_tiles)):
            bins = dict(zip(bin_tiles, bsel))
            cand = [p for p in pieces if all((not p['bins'] or p['bins'][0] != t or p['bins'][1] <= bins[t] <= p['bins'][2]) for t in bin_tiles)]
            for ssel in itertools.product(('in', 'out'), repeat=len(half_ids)):
                sides = dict(zip(half_ids, ssel))
                nsig += 1
                if not any(admits(p, bins, sides) for p in cand):
                    miss.append((bins, sides))
        res[tree] = dict(final_pieces=len(pieces), signatures=nsig, not_admitted=len(miss), example=str(miss[0]) if miss else None)
    return res


def main():
    f1 = json.load(open(os.path.join(HERE, 'cover_10_12_13_19.json')))
    subs, g = subpieces()
    drop = set('x02_a0_bin%03d' % b for b in range(92, 114))
    pieces = [p for p in f1['pieces'] if p['piece'] not in drop]
    status = {}
    for a in range(LO, HI + 1):
        okP, usedP = bin_status(a, subs, g, 'PROVED')
        okB, usedB = bin_status(a, subs, g, 'both')
        okX, usedX = bin_status(a, subs, g, 'either')
        okE, usedE = bin_status(a, subs, g, 'engine')
        used = usedB if okB else (usedP if okP else (usedX if okX else usedE))
        status[a] = dict(proved=okP, proved_by_both_checkers=okB, accepted_by_a_checker=okX, engine_closed=okE, subpieces=used)
        st = ('PROVED by sub-pieces (checker_f1 and e1check2)' if okB else ('PROVED by sub-pieces (checker_f1)' if okP else (
              'accepted by e1check2, checker_f1 not complete' if okX else ('closed by the engine (floating point), exact check not complete' if okE else 'open'))))
        pieces.append(dict(level=4, tree='0,2', piece='h1_bin%03d' % a, inside=[0], violated=[], bins=[5, a, a], h1_status=st, h1_subpieces=used))
    replaced = [x for x in f1['replaced'] if x != 'w02_a0_r04_3']
    doc = dict(note='Cover of the two split statement trees of class (10,12,13,19), version of agent h1. Format of cover_10_12_13_19.json of agent f1 '
                    '(LEAF_SPEC.md Section 7) with two additions: the keys h1_status and h1_subpieces of the level-4 pieces h1_bin092 to h1_bin107, and the table '
                    '"h1_subpieces". Level 4 replaces the level-3 pieces w02_a0_r04_0, w02_a0_r04_1 and w02_a0_r04_2 (bins 92 to 107 of the inner square, tile 5) '
                    'by one piece per angle bin of the K = 270 grid; w02_a0_r04_3 (bins 108 to 113) stays a final piece. A piece h1_bin<a> imposes constraint 0 '
                    '(corner square inside its angle window) and bin a of tile 5; it is proved by the sub-pieces listed for it, whose tile-5 restriction is a closed '
                    'interval of t = tan(theta/2) with exact end points (a bin or sub-bin of the refined grid named in "grid") and whose tile-0 restriction is a set '
                    'of K = 270 bins. h1_cover.py checks both levels.',
               class_unassigned=f1['class_unassigned'], K=f1['K'], constraints=f1['constraints'], pieces=pieces, replaced=replaced,
               h1_subpieces={t: {k: v for k, v in s.items() if k != 'restr'} | dict(restrictions=s['restr']) for t, s in sorted(subs.items())},
               h1_bins={str(a): status[a] for a in status})
    # verdicts of f1's own pieces and direct trees, read from f1's records on the cluster (grid_f1_certhard/verdicts.json; not rerun by me)
    vf = os.path.join(HERE, 'grid_f1_certhard', 'verdicts.json')
    f1v = json.load(open(vf)) if os.path.exists(vf) else {}
    f1sum = {}
    if f1v:
        for p in doc['pieces']:
            if not p['piece'].startswith('h1_bin'):
                p['f1_record_verdict'] = (f1v.get(p['piece']) or [None])[0]
        for tree in ('0,2', '1,2'):
            fin = [p for p in doc['pieces'] if p['tree'] == tree and p['piece'] not in replaced and not p['piece'].startswith('h1_bin')]
            f1sum[tree] = dict(final_pieces_of_f1=len(fin), with_PROVED_record=sum(1 for p in fin if p.get('f1_record_verdict') == 'PROVED'),
                               without=[p['piece'] for p in fin if p.get('f1_record_verdict') != 'PROVED'])
        doc['f1_direct_trees'] = {k: dict(verdict=v[0], sel=v[1], nodes=v[2]) for k, v in f1v.items() if k.startswith('direct_')}
        doc['f1_records_read'] = 'verdicts of f1 (checker_f1 and leafcheck) read from <cluster work folder>/f1/nodes/certhard on the cluster at 11:21 on 26 November (grid_f1_certhard/verdicts.json)'
    # verdicts of e1check2 on f1's pieces, regenerated and checked by agent e1 (records in e1_checker/grid_out/e1_f1/out_f1; not rerun by me)
    import glob
    e1v = {}
    for f in glob.glob(os.path.join(os.path.dirname(HERE), 'e1_checker', 'grid_out', 'e1_f1', 'out_f1', 'c10_12_13_19*.jsonl')):
        for l in open(f):
            try:
                r = json.loads(l)
            except Exception:
                continue
            if r.get('rec') == 'e1_gen_f1':
                e1v[(r.get('sel'), r.get('piece') or 'direct')] = r.get('verdict')
    if e1v:
        for p in doc['pieces']:
            if not p['piece'].startswith('h1_bin'):
                p['e1check2_record_verdict'] = e1v.get((p['tree'], p['piece']))
        for tree in ('0,2', '1,2'):
            fin = [p for p in doc['pieces'] if p['tree'] == tree and p['piece'] not in replaced and not p['piece'].startswith('h1_bin')]
            f1sum.setdefault(tree, {})['accepted_by_e1check2_in_e1_records'] = sum(1 for p in fin if p.get('e1check2_record_verdict') == 'ACCEPT')
        doc['e1_direct_trees'] = {k[0]: v for k, v in sorted(e1v.items()) if k[1] == 'direct'}
        doc['e1_records_read'] = 'verdicts of e1check2 read from e1_checker/grid_out/e1_f1/out_f1 on this PC at 12:35 on 26 November (newest file 12:12)'
        doc['checker_of_record'] = 'e1check2 (checker_f1 accepts a false certificate; see RESULTS.md Part 3)'
    sig = signature_check(doc)
    doc['h1_check'] = dict(signature_check=sig, bins_proved_checker_f1=[a for a in status if status[a]['proved']],
                           bins_proved_both_checkers=[a for a in status if status[a]['proved_by_both_checkers']],
                           bins_accepted_by_a_checker=[a for a in status if status[a]['accepted_by_a_checker']],
                           bins_engine_closed=[a for a in status if status[a]['engine_closed']],
                           bins_open=[a for a in status if not status[a]['engine_closed']])
    doc['h1_check']['f1_pieces'] = f1sum
    for tree, r in f1sum.items():
        print('tree %s: final pieces of f1 %d, with a PROVED record of f1 %d, accepted by e1check2 in e1 records %s, without f1 record %s' % (
            tree, r['final_pieces_of_f1'], r['with_PROVED_record'], r.get('accepted_by_e1check2_in_e1_records'), r['without']))
    if f1v:
        print('direct trees of f1:', {k: v['verdict'] for k, v in sorted(doc['f1_direct_trees'].items())})
    for tree, r in sig.items():
        print('tree %s: final pieces %d, signatures %d, not admitted by a final piece: %d %s' % (tree, r['final_pieces'], r['signatures'], r['not_admitted'], r['example'] or ''))
    for a in range(LO, HI + 1):
        print('bin %d: checker_f1 %s, both checkers %s, a checker %s, engine %s, sub-pieces %s' % (
            a, status[a]['proved'], status[a]['proved_by_both_checkers'], status[a]['accepted_by_a_checker'], status[a]['engine_closed'], status[a]['subpieces']))
    c = doc['h1_check']
    print('of 16 bins: accepted by checker_f1 %d, by both checkers %d, by at least one checker %d, closed by the engine %d, open %d' % (
        len(c['bins_proved_checker_f1']), len(c['bins_proved_both_checkers']), len(c['bins_accepted_by_a_checker']), len(c['bins_engine_closed']), len(c['bins_open'])))
    if '--write' in sys.argv:
        json.dump(doc, open(os.path.join(HERE, 'cover_10_12_13_19_h1.json'), 'w'), indent=1)
        print('written cover_10_12_13_19_h1.json')


if __name__ == '__main__':
    main()
