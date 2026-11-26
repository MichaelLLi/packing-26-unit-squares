"""d2_cover.py -- check of the cover condition of LEAF_SPEC.md Section 7 for the split trees
of class (10,12,13,19), from f1_endgame/cover_10_12_13_19.json (data only).

A family is described, as far as the restrictions are concerned, by a signature: for each
tile that occurs in an angle constraint or a bin restriction, one bin that contains its
angle; for each half-plane constraint, the side (inside or outside) on which the centre of
its tile lies.  A piece admits a signature if all its restrictions do.  The pieces of a tree
cover every family if every signature is admitted by at least one piece that has not been
replaced.  (Treating the sides of different half-planes as independent asks for more than is
needed, so a positive answer is valid.)  The program also checks that the inside and outside
forms of every constraint are complementary closed sets, and it lists which final pieces have
a PROVED record among f1's run records on this PC."""
import json, os, glob, itertools, sys
F1 = r'D:\square_packing\sq26\f1_endgame'
d = json.load(open(os.path.join(F1, 'cover_10_12_13_19.json')))
K = d['K']
cons = {int(k): v for k, v in d['constraints'].items()}
out = dict(file_time=os.path.getmtime(os.path.join(F1, 'cover_10_12_13_19.json')), K=K, trees={})
ok_all = True
# complementarity of the constraints
for cid, c in cons.items():
    if 'BINS' in c['inside']:
        ins = set(); outs = set()
        for (t, lo, hi) in c['inside']['BINS']:
            assert t == c['tile']; ins |= set(range(lo, hi + 1))
        for (t, lo, hi) in c['outside']['BINS']:
            assert t == c['tile']; outs |= set(range(lo, hi + 1))
        comp = (ins | outs) == set(range(K))
        c['_in'] = ins; c['_out'] = outs; c['_type'] = 'BINS'
    else:
        (t1, A1, B1, c1), = c['inside']['HALF']
        (t2, A2, B2, c2), = c['outside']['HALF']
        comp = (t1 == t2 == c['tile']) and (A2, B2, c2) == (-A1, -B1, -c1)
        c['_type'] = 'HALF'
    if not comp:
        ok_all = False
        print('constraint %d: inside and outside forms are NOT complementary' % cid)
print('constraints: %d, all inside/outside pairs complementary: %s' % (len(cons), ok_all))
# records of f1 on this PC
proved = {}
for f in glob.glob(os.path.join(F1, 'nodes', 'certify_hard*.jsonl')) + glob.glob(os.path.join(F1, 'grid_nodes', 'certhard', '*.jsonl')):
    for l in open(f):
        try: r = json.loads(l)
        except Exception: continue
        if r.get('rec') != 'certify' or '10_12_13_19' not in str(r.get('spec')): continue
        chk = str(r.get('chk') or '')
        name = chk[:-4].split('_sel')[-1][4:] if chk else None       # after "_sel<k>_<g>_"
        if name:
            proved[(r.get('sel'), name)] = r.get('verdict')
replaced = set(d['replaced'])
for tree in sorted(set(p['tree'] for p in d['pieces'])):
    pieces = [p for p in d['pieces'] if p['tree'] == tree]
    final = [p for p in pieces if p['piece'] not in replaced]
    used = set()
    for p in pieces:
        used |= set(p['inside']) | set(p['violated'])
    bin_tiles = sorted(set(cons[c]['tile'] for c in used if cons[c]['_type'] == 'BINS') | set(p['bins'][0] for p in pieces if p['bins']))
    half_ids = sorted(c for c in used if cons[c]['_type'] == 'HALF')
    def admits(p, bins, sides):
        for c in p['inside']:
            if cons[c]['_type'] == 'BINS':
                if bins[cons[c]['tile']] not in cons[c]['_in']: return False
            elif sides[c] != 'in': return False
        for c in p['violated']:
            if cons[c]['_type'] == 'BINS':
                if bins[cons[c]['tile']] not in cons[c]['_out']: return False
            elif sides[c] != 'out': return False
        if p['bins']:
            t, lo, hi = p['bins']
            if not (lo <= bins[t] <= hi): return False
        return True
    def uncovered(plist):
        miss = []
        nsig = 0
        for bsel in itertools.product(range(K), repeat=len(bin_tiles)):
            bins = dict(zip(bin_tiles, bsel))
            cand = [p for p in plist if all((not p['bins'] or p['bins'][0] != t or p['bins'][1] <= bins[t] <= p['bins'][2]) for t in bin_tiles)]
            for ssel in itertools.product(('in', 'out'), repeat=len(half_ids)):
                sides = dict(zip(half_ids, ssel))
                nsig += 1
                if not any(admits(p, bins, sides) for p in cand):
                    miss.append((bins, sides))
        return nsig, miss
    nsig, miss_all = uncovered(pieces)        # with the replaced pieces (the level-1 cover)
    nsig, miss_final = uncovered(final)
    npr = sum(1 for p in final if proved.get((tree, p['piece'])) == 'PROVED')
    unproved = [p['piece'] for p in final if proved.get((tree, p['piece'])) != 'PROVED']
    print('tree %s: pieces %d, replaced %d, final %d; tiles with bins %s; half-planes %s; signatures %d' % (
        tree, len(pieces), len(pieces) - len(final), len(final), bin_tiles, half_ids, nsig))
    print('   signatures not admitted by any final piece: %d%s' % (len(miss_final), ('  e.g. %s' % (miss_final[0],)) if miss_final else ''))
    print('   final pieces with a PROVED record on this PC: %d of %d; without: %s' % (npr, len(final), unproved[:40]))
    out['trees'][tree] = dict(pieces=len(pieces), final=len(final), signatures=nsig, uncovered_final=len(miss_final),
                              uncovered_example=str(miss_final[0]) if miss_final else None,
                              proved_records=npr, final_without_proved_record=unproved)
json.dump(out, open('cover_check.json', 'w'), indent=1)
