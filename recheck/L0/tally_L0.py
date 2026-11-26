"""State of the board L0 = 28107/5000 (master marks) on the records of agents e1 and e2.  A tally, not a theorem.

Usage: python L0\\tally_L0.py          (run after fetch_e2.sh and trees\\mk_trees_table.py)
Every class (orbit of the 27,405 four-subsets of the 30 marks under the symmetries of the board that keep the mark
set; enumerated with e1's cover.py) is put in exactly one group:
  excluded      an exclusion certificate of the class was regenerated (hash equal to the producer's record) and
                accepted by e1check, with USED equal to the complement of U.  Records: e1's and my runs of e1_run.py
                on the lists of c1 and c4, and my run of e2c5_run.py on c5's manifest.
  trees         not excluded; e1check2 accepted an unrestricted tree for each of the eight statements of the class
                (f1's and f2's classes), with the leaves still to be verified on my leaf-domain files.
  pieces        not excluded and not in "trees"; e1check2 accepted certificates of the class with restriction lines or
                trees of h1; the cover of the class by pieces is a separate check (cover_split.py, h1's cover).
  neither       none of the above.
The producers' own lists are read only to say how many classes each producer holds as closed.
"""
import csv, glob, json, os, sys, collections
from fractions import Fraction as Fr
ROOT = r'D:\square_packing\sq26'
E1 = os.path.join(ROOT, 'e1_checker'); E2 = os.path.join(ROOT, 'e2_recheck'); G = os.path.join(E2, 'grid')
sys.path.insert(0, E1)
import cover
cfg = json.load(open(os.path.join(E1, 'cfg', 'cfg_n26master_56214_10000.json')))
L = Fr(cfg['L']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]; nm = len(marks)
perms = cover.symmetries(marks, L)
import itertools


def rep(U):
    return min(tuple(sorted(p[i] for i in U)) for p in perms)


classes = sorted(set(rep(U) for U in itertools.combinations(range(nm), nm - cfg['n'])))
excl = {}; bad = []; nrec = collections.Counter()


def take(tag, U, verdict, sha_ok, used_ok, extra):
    nrec[(tag, verdict)] += 1
    if verdict in ('REJECT', 'ERROR') or (verdict == 'ACCEPT' and not (sha_ok and used_ok)):
        bad.append(dict(source=tag, U=list(U), verdict=verdict, sha_ok=sha_ok, used_ok=used_ok, **extra))
    if verdict == 'ACCEPT' and sha_ok and used_ok:
        excl.setdefault(rep(U), dict(source=tag, **extra))


files = set()
for tag, pats in (('c1', ['mL0*_p*.jsonl']), ('c4', ['c4L0*_p*.jsonl']), ('c5(old format)', ['c5L0*_p*.jsonl'])):
    for d in (os.path.join(G, 'e1', 'out'), os.path.join(E1, 'out')):
        for pat in pats:
            for f in sorted(glob.glob(os.path.join(d, pat))):
                if os.path.basename(f) in files and d == os.path.join(E1, 'out'):
                    continue
                files.add(os.path.basename(f))
                for ln in open(f, errors='replace'):
                    try:
                        r = json.loads(ln)
                    except Exception:
                        continue
                    if 'verdict' not in r:
                        continue
                    U = tuple(r['U'])
                    used_ok = set(r.get('used', [])) == set(range(nm)) - set(U)
                    sp = [t for t in r.get('line', '').split() if t.startswith('splits=')]
                    take(tag, U, r['verdict'], bool(r.get('sha_ok')), used_ok, dict(splits=int(sp[0][7:]) if sp else None, run='e1_run.py'))
for f in sorted(glob.glob(os.path.join(G, 'e2', 'L0', 'out', 'c5*_p*.jsonl'))):
    for ln in open(f, errors='replace'):
        try:
            r = json.loads(ln)
        except Exception:
            continue
        sp = [t for t in r.get('line', '').split() if t.startswith('splits=')]
        take('c5', tuple(r['U']), r.get('verdict'), bool(r.get('sha_ok')), bool(r.get('used_is_complement_of_U')), dict(splits=int(sp[0][7:]) if sp else None, run='e2c5_run.py'))

ts = json.load(open(os.path.join(E2, 'trees_summary.json'))) if os.path.exists(os.path.join(E2, 'trees_summary.json')) else {}
trees8 = {}
# "trees": the class is covered by accepted certificates according to trees\cover_bins.py (eight statements of one
# pattern for every atom, or an exclusion piece), which includes the classes with eight unrestricted trees
cb = os.path.join(E2, 'cover_bins.csv')
if os.path.exists(cb):
    for r in csv.DictReader(open(cb)):
        if r['status'].startswith('covered'):
            trees8[rep(tuple(int(x) for x in r['cls'].strip('()').split(',')))] = r['source']
else:
    for src in ('f1', 'f2'):
        for c in ts.get(src, {}).get('classes_with_8_unrestricted_statement_trees_accepted', []):
            trees8[rep(tuple(int(x) for x in c.strip('()').split(',')))] = src
pieces = collections.Counter()
if os.path.exists(os.path.join(E2, 'trees_e1check2.csv')):
    for r in csv.DictReader(open(os.path.join(E2, 'trees_e1check2.csv'))):
        if r['e1check2'] == 'ACCEPT':
            pieces[rep(tuple(int(x) for x in r['cls'].strip('()').split(',')))] += 1

# what the producers hold (their own records; not used for any verdict)
held = {}
for tag, f in (('c1', os.path.join(G, 'e1', 'lists', 'mL0_full.json')), ('c4', os.path.join(G, 'e1', 'lists', 'c4_full.json'))):
    if os.path.exists(f):
        held[tag] = set(rep(tuple(c['U'])) for c in json.load(open(f)))
mf = os.path.join(ROOT, 'c5_competitors', 'recheck_manifest.csv')        # c5's final manifest (757 rows, written 14:25)
if not os.path.exists(mf):
    mf = os.path.join(G, 'e2', 'L0', 'lists', 'c5_manifest_1400.csv')
if os.path.exists(mf):
    held['c5'] = set(rep(tuple(int(r['u%d' % k]) for k in (1, 2, 3, 4))) for r in csv.DictReader(open(mf)))
allheld = set().union(*held.values()) if held else set()

rows = []; groups = collections.Counter()
for c in classes:
    if c in excl:
        g = 'excluded'
    elif c in trees8:
        g = 'trees'
    elif c in pieces:
        g = 'pieces'
    else:
        g = 'neither'
    groups[g] += 1
    rows.append(dict(cls=' '.join(map(str, c)), group=g, exclusion_source=excl.get(c, {}).get('source', ''), exclusion_splits=excl.get(c, {}).get('splits', ''),
                     trees_source=trees8.get(c, ''), accepted_tree_certificates=pieces.get(c, 0),
                     held_closed_by=' '.join(t for t in ('c1', 'c4', 'c5') if c in held.get(t, ()))))
with open(os.path.join(E2, 'L0_classes.csv'), 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
ex_src = collections.Counter(v['source'] for v in excl.values())
ex_split = sum(1 for v in excl.values() if (v.get('splits') or 0) > 0)
out = dict(classes=len(classes), symmetries=len(perms), groups=dict(groups), excluded_by_source_of_first_record=dict(ex_src), excluded_with_splits=ex_split,
           records=dict(('%s %s' % k, n) for k, n in sorted(nrec.items())), records_not_as_expected=bad[:50], n_records_not_as_expected=len(bad),
           producers_hold=dict((k, len(v)) for k, v in held.items()), producers_hold_union=len(allheld),
           held_by_a_producer_and_not_yet_accepted_by_e1check_in_my_records=len([c for c in allheld if c not in excl]),
           held_not_yet_rechecked_by_producer=dict((k, len([c for c in v if c not in excl])) for k, v in held.items()),
           neither_and_not_held_by_any_exclusion_producer=len([c for c in classes if c not in excl and c not in trees8 and c not in pieces and c not in allheld]))
json.dump(out, open(os.path.join(E2, 'L0_tally.json'), 'w'), indent=1)
print(json.dumps(out, indent=1)[:2500])
