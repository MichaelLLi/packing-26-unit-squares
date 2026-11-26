"""Status of the cover of the top board 28107/5000 on my own records (a tally, not yet a theorem).

Usage: python cover_top.py CFG.json --excl my_exclusion_records_glob ... --specs f1_spec_glob ... --trees my_tree_records_glob ...
                           [--covers cover_split_output.json ...]

Every class (orbit of 4-subsets of the 30 marks under the symmetries of the board that preserve the mark set) is put
in one of these groups:
  excluded     my checker accepted an exclusion certificate of the class on this board (USED = complement of U);
  containment  not excluded, and I hold accepted statement trees of the class.  The eight statements (4 corners,
               2 groups) are counted: "tree accepted" if my tree checker accepted an unrestricted tree for it, "pieces"
               if I only hold accepted restricted pieces (their cover must be checked separately), "missing" otherwise.
               The leaves are NOT verified here.
  problem file only / open   neither; a problem file of f1 exists or not.
"""
import sys, json, glob, itertools, collections, os
from fractions import Fraction as Fr
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cover

a = sys.argv[1:]
def grab(flag):
    if flag not in a:
        return []
    k = a.index(flag) + 1; out = []
    while k < len(a) and not a[k].startswith('--'):
        out.append(a[k]); k += 1
    return out
cfg = json.load(open(a[0])); L = Fr(cfg['L']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
nm = len(marks); k = nm - cfg['n']; perms = cover.symmetries(marks, L)
def rep(U):
    return min(tuple(sorted(p[i] for i in U)) for p in perms)
excl = {}
for g in grab('--excl'):
    for f in sorted(glob.glob(g)):
        for ln in open(f, errors='replace'):
            try:
                r = json.loads(ln)
            except Exception:
                continue
            U = tuple(r.get('U', []))
            if r.get('verdict') == 'ACCEPT' and len(set(U)) == k and set(r.get('used', [])) == set(range(nm)) - set(U):
                excl[rep(U)] = r
cont = {}
for g in grab('--specs'):
    for f in sorted(glob.glob(g)):
        d = json.load(open(f))
        if [(Fr(x), Fr(y)) for x, y in d['marks_exact']] != marks or Fr(d['L_exact']) != L:
            print('problem file with another board, ignored:', f); continue
        cont[rep(d['unassigned'])] = tuple(d['unassigned'])
trees = collections.defaultdict(lambda: collections.defaultdict(lambda: dict(tree=False, pieces=0)))
for g in grab('--trees'):
    for f in sorted(glob.glob(g)):
        for ln in open(f, errors='replace'):
            try:
                r = json.loads(ln)
            except Exception:
                continue
            if r.get('rec') != 'e1_gen_f1' or r.get('verdict') != 'ACCEPT' or r.get('K') != 270:
                continue
            e = trees[rep(r['unassigned'])][r['sel']]
            if r.get('header_restrictions'):
                e['pieces'] += 1
            else:
                e['tree'] = True
SELS = ['%d,%d' % (c, g) for c in range(4) for g in (1, 2)]
seen = set(); groups = collections.Counter(); open_ = []; rows = []; partial = []
for S in itertools.combinations(range(nm), k):
    R = rep(S)
    if R in seen:
        continue
    seen.add(R)
    st = trees.get(R, {})
    ntree = sum(1 for s in SELS if st.get(s, {}).get('tree')); npiece = sum(1 for s in SELS if not st.get(s, {}).get('tree') and st.get(s, {}).get('pieces'))
    if R in excl:
        groups['excluded'] += 1
        if R in cont:
            groups['excluded, and a problem file exists'] += 1
        if ntree + npiece:
            groups['excluded, and I also hold accepted trees'] += 1
    elif ntree == 8:
        groups['containment: 8 statement trees accepted'] += 1; rows.append((R, ntree, npiece, 0))
    elif ntree + npiece:
        groups['containment: some statements without an accepted unrestricted tree'] += 1; rows.append((R, ntree, npiece, 8 - ntree - npiece)); partial.append(R)
    elif R in cont:
        groups['problem file only'] += 1; open_.append(R)
    else:
        groups['open'] += 1; open_.append(R)
res = dict(L=str(L), classes=len(seen), symmetries=len(perms), problem_files=len(cont), groups=dict(groups), not_settled_first=open_[:20],
           statements=dict(tree_accepted=sum(r[1] for r in rows), pieces_only=sum(r[2] for r in rows), missing=sum(r[3] for r in rows)))
print(json.dumps(res))
print('classes with accepted trees and no exclusion certificate: class | statements with an accepted tree | with pieces only | missing')
for r in sorted(rows):
    print('  ', r[0], '|', r[1], '|', r[2], '|', r[3])
