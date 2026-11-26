"""mk_used.py -- which accepted trees the tree facts use (agent L5).

usage: python mk_used.py        (on this PC, after mk_stage.py)

Writes stage\\trees_used.tsv: one line for every accepted tree of e2's table that belongs to a class of the scope
(the 51 classes of l0_facts\\not_in_ex.txt), and one line for every tree that a class description uses and e2's
table does not list (recorded by agent h1 only).  A tree is used when its certificate is in the description of
its class: for a class in one group these are the eight trees regenerated in the task (prod_tasks.txt), for a
class with several groups the TREE and EXCL lines of stage\\<CLASS>.desc.  sync_facts.py copies the table to
D:\\square_packing\\l5_facts\\trees_used.tsv.
"""
import csv, re, os, collections

HERE = os.path.dirname(os.path.abspath(__file__))
E2 = r'D:\square_packing\sq26\e2_recheck\trees_e1check2.csv'
rows = list(csv.DictReader(open(E2, encoding='utf-8')))
plan = [ln.rstrip('\n').split('\t') for ln in open(os.path.join(HERE, 'classes_plan.tsv'), encoding='utf-8')]
stage = {p[0]: p[1] for p in plan}
hashes = {}
for ln in open(os.path.join(HERE, 'cert_hashes.tsv')):
    w = ln.rstrip('\n').split('\t')
    hashes[w[0]] = (w[1], w[2])
used = collections.defaultdict(dict)        # class -> certificate name -> (corner, group) or 'excl'
for c, st in stage.items():
    if st == 'several groups':
        for ln in open(os.path.join(HERE, 'stage', c + '.desc')):
            w = ln.split()
            if w and w[0] == 'TREE':
                used[c][w[5].split('/')[-1]] = (w[1], w[2])
            elif w and w[0] == 'EXCL':
                used[c][w[1].split('/')[-1]] = ('exclusion', '')
reason10 = {}
p = os.path.join(HERE, 'stage', 'C_10_12_13_19_trees_of_e2.tsv')
if os.path.exists(p):
    for ln in list(open(p, encoding='utf-8'))[1:]:
        w = ln.rstrip('\n').split('\t')
        reason10[w[3]] = w[9]
T = ['class\tsource\tcorner\tgroup\tcertificate\tK\tcuts\tsha256\tin_e2_table\tused\tnote']
seen = collections.defaultdict(set); cnt = collections.Counter()
for r in rows:
    q = tuple(int(x) for x in re.findall(r'\d+', r['cls']))
    c = 'C_%d_%d_%d_%d' % q
    if c not in stage or r['e1check2'] != 'ACCEPT':
        continue
    name = r['chk'][:-4] + '.cert'
    seen[c].add(name)
    if stage[c] == 'one group, regenerated':
        u, note = 'yes', 'regenerated in the task of the class'
    elif stage[c] == 'open':
        u, note = 'no', 'class not closed by the search; no fact yet'
    elif name in used[c]:
        u, note = 'yes', reason10.get(name, 'in the description of the class')
    else:
        u, note = 'no', reason10.get(name, 'not needed: its piece is not among the closed pieces that cover the class')
    cnt[(stage[c], u)] += 1
    T.append('\t'.join([c, r['source'], r['corner'], r['group'], name, r['K'], r['cuts'], r['cert_sha256'], 'yes', u, note]))
for c in used:
    for name, kg in sorted(used[c].items()):
        if name not in seen[c]:
            cnt[('several groups', 'yes, not in e2 table')] += 1
            T.append('\t'.join([c, 'h1', kg[0], kg[1], name, '', '', hashes.get(name, ('', ''))[0], 'no', 'yes', "recorded by agent h1 only (classes_h1.json); the hash is compared with h1's record"]))
open(os.path.join(HERE, 'stage', 'trees_used.tsv'), 'w', encoding='utf-8', newline='\n').write('\n'.join(T) + '\n')
print(len(T) - 1, 'lines;', dict(cnt))
