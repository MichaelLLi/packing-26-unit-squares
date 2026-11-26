"""mk_stage.py -- descriptions and hash table for the classes with several groups (agent L5).

usage: python mk_stage.py            (on this PC)

Reads   e2's table  D:\\square_packing\\sq26\\e2_recheck\\trees_e1check2.csv
        h1's records D:\\square_packing\\sq26\\h1_open_piece\\forced\\classes_h1.json
Writes  stage\\<CLASS>.desc     class description in the format of sqclasstree, with the paths of the Grid
        cert_hashes.tsv        <certificate file name> TAB <sha256> TAB <who recorded it: e2, h1 or e2+h1>
        stage\\classes.txt      the classes written, with the number of trees
        classes_plan.tsv       the 50 classes of the scope with their stage (for sync_facts.py)

A class of h1 is described from its closed pieces: the trees of a piece and the proved pieces of its statements;
pieces with the same pattern symmetry and role marks become ONE pattern, because the cover test asks for the
eight statements from one and the same pattern.  Class (10,12,13,19) is described from e2's table: the 77 trees
of f1 are regenerated on the Grid into l5_prod/certs/C_10_12_13_19, the trees of h1 are in h1/certs.
"""
import csv, json, re, os, collections

HERE = os.path.dirname(os.path.abspath(__file__))
E2 = r'D:\square_packing\sq26\e2_recheck\trees_e1check2.csv'
H1 = r'D:\square_packing\sq26\h1_open_piece\forced\classes_h1.json'
NIE = r'D:\square_packing\l0_facts\not_in_ex.txt'
GH = '<HOME>/<USER>/sq26'
H1C = GH + '/h1/certs'
PERM = [0, 2, 4, 6, 1, 3, 5, 7, 8, 11, 9, 12, 13, 14, 10]
# Three certificates of class (7,15,16,19) were produced by agent h1 on this PC and are not in h1's folder on the
# Grid; agent L5 copied them, unchanged (Windows line ends, SHA-256 of h1's record), to its own Grid folder.
LOCAL3 = {'c7_15_16_19_h1A_n6_sel1_2_qHHH', 'c7_15_16_19_h1A_n6_sel1_2_qHHL', 'c7_15_16_19_h1A_n6_sel1_2_qHLH'}
L5C = GH + '/l5_prod/certs/C_7_15_16_19'
OPEN = []      # (7,15,16,19) was closed by agent h1 at 15:43 on 26 November

rows = list(csv.DictReader(open(E2, encoding='utf-8')))
hashes = {}; conflicts = []


def put(name, sha, src):
    if not sha or sha == 'None':
        return
    if name in hashes:
        if hashes[name][0] != sha:
            conflicts.append((name, hashes[name], sha, src))
        elif src not in hashes[name][1]:
            hashes[name] = (sha, hashes[name][1] + '+' + src)
    else:
        hashes[name] = (sha, src)


for r in rows:
    if r['e1check2'] == 'ACCEPT' and r['chk']:
        put(r['chk'][:-4] + '.cert', r['cert_sha256'], 'e2')
classes = json.load(open(H1))
os.makedirs(os.path.join(HERE, 'stage'), exist_ok=True)
written = []


def write_desc(q, pats, excl, note):
    cname = 'C_%d_%d_%d_%d' % tuple(q)
    L = ['# class (%s): %s' % (','.join(map(str, q)), note), 'CLASS %d %d %d %d' % tuple(q)]
    n = 0
    for (h, marks), trees in pats.items():
        L.append('PATTERN %d %d %d %s' % (h[0], h[1], h[2], ' '.join(map(str, marks))))
        for k, g, path in sorted(trees, key=lambda t: (t[0], t[1], t[2].split('/')[-1])):
            L.append('TREE %d %d 1 10000 %s' % (k, g, path)); n += 1
    for path in excl:
        L.append('EXCL %s' % path); n += 1
    open(os.path.join(HERE, 'stage', cname + '.desc'), 'w', newline='\n').write('\n'.join(L) + '\n')
    lists = {}
    for (h, marks), trees in pats.items():
        for k, g, path in trees:
            lists.setdefault((h, marks, k, g), 0)
    written.append((cname, len(pats), n, len(excl), min([8] + [len(set((k, g) for k, g, _ in t)) for t in pats.values()])))


for c in classes:
    q = tuple(c['unassigned'])
    closed = [tuple(x) for x in c['closed_pieces']]
    pats = collections.OrderedDict(); excl = []
    for p in c['pieces']:
        for key, t in p['trees_detail'].items():
            put(t['tag'] + '.cert', t.get('cert_sha256'), 'h1')
        for sp in p.get('statement_pieces') or []:
            for name, d in sp['detail'].items():
                put(d['tag'] + '.cert', d.get('cert_sha256'), 'h1')
        if (p['problem'], p['piece']) not in closed:
            continue
        if p['kind'] == 'exclusion':
            for key in sorted(p['trees_detail']):
                excl.append('%s/%s.cert' % (H1C, p['trees_detail'][key]['tag']))
            continue
        marks = tuple(p['role_mark'][i] for i in PERM)
        trees = pats.setdefault((tuple(p['h']), marks), [])
        for key in sorted(p['trees_detail']):
            t = p['trees_detail'][key]
            if not t.get('proved'):
                continue
            k, g = [int(x) for x in key.split(',')]
            trees.append((k, g, '%s/%s.cert' % (H1C, t['tag'])))
        for sp in p.get('statement_pieces') or []:
            k, g = [int(x) for x in sp['sel'].split(',')]
            for name in sorted(sp['detail']):
                d = sp['detail'][name]
                if d.get('proved'):
                    trees.append((k, g, '%s/%s.cert' % (L5C if d['tag'] in LOCAL3 else H1C, d['tag'])))
    if c['closed'] and q not in OPEN:
        write_desc(q, pats, excl, 'from classes_h1.json, closed pieces %s' % closed)

# class (10,12,13,19) from e2's table
q = (10, 12, 13, 19)
pats = collections.OrderedDict(); nf1 = nh1 = 0; usedrows = []
for r in rows:
    if tuple(int(x) for x in re.findall(r'\d+', r['cls'])) != q or r['e1check2'] != 'ACCEPT':
        continue
    m = re.match(r'h=\((\d),(\d),(\d)\); roles (.*)$', r['pattern'])
    h = tuple(int(m.group(i)) for i in (1, 2, 3)); rm = [int(x) for x in m.group(4).split()]
    marks = tuple(rm[i] for i in PERM)
    name = r['chk'][:-4] + '.cert'
    kg = (int(r['corner']), int(r['group']))
    # One cover out of the accepted trees: the six whole trees of f1, the pieces of f1 for statement (1,2),
    # and the tree full02_x4 of h1 for statement (0,2).  The other accepted trees of e2's table are a second
    # cover of statement (0,2) by pieces, whole trees on the grid of 542 bins, and .e1cert copies.
    if r['source'] == 'f1':
        if not (re.search(r'_sel\d_\d\.cert$', name) or kg == (1, 2)):
            usedrows.append((r, name, 'no', 'piece of the second cover of statement (0,2); statement (0,2) is covered by full02_x4'))
            continue
        path = '%s/l5_prod/certs/C_10_12_13_19/%s' % (GH, name); nf1 += 1
    else:
        if name != 'full02_x4.cert':
            why = ('copy of another accepted tree in the file format .e1cert' if '__e1cert' in name else
                   'whole tree on the grid of 542 bins; the statement is covered by the whole tree of f1 at K = 270' if name.startswith('tree_') else
                   'piece of the second cover of statement (0,2); statement (0,2) is covered by full02_x4')
            usedrows.append((r, name, 'no', why))
            continue
        path = '%s/%s' % (H1C, name); nh1 += 1
    pats.setdefault((h, marks), []).append((int(r['corner']), int(r['group']), path))
    usedrows.append((r, name, 'yes', 'whole tree of f1 at K = 270' if (r['source'] == 'f1' and kg != (1, 2)) else
                     ('piece of f1 for statement (1,2)' if r['source'] == 'f1' else 'tree of h1 for the whole statement (0,2), grid of 542 bins')))
write_desc(q, pats, [], "from e2's table: %d trees of f1 (regenerated), %d trees of h1 (stored)" % (nf1, nh1))

T = ['source\tcorner\tgroup\tcertificate\tK\tcuts\trestriction_lines\tsha256\tused\treason']
for r, name, u, why in sorted(usedrows, key=lambda x: (x[0]['corner'], x[0]['group'], x[1])):
    T.append('\t'.join([r['source'], r['corner'], r['group'], name, r['K'], r['cuts'], r['restriction_lines'], r['cert_sha256'], u, why]))
open(os.path.join(HERE, 'stage', 'C_10_12_13_19_trees_of_e2.tsv'), 'w', encoding='utf-8', newline='\n').write('\n'.join(T) + '\n')
print('class (10,12,13,19): rows', len(usedrows), 'used', sum(1 for x in usedrows if x[2] == 'yes'), collections.Counter(x[3] for x in usedrows if x[2] == 'no'))
open(os.path.join(HERE, 'cert_hashes.tsv'), 'w', newline='\n').write(''.join('%s\t%s\t%s\n' % (n, v[0], v[1]) for n, v in sorted(hashes.items())))
open(os.path.join(HERE, 'stage', 'classes.txt'), 'w', newline='\n').write(''.join('%s patterns=%d trees=%d excl=%d\n' % w[:4] for w in written))
for w in written:
    print('%s patterns=%d files=%d exclusion=%d statements_with_a_tree_in_the_poorest_pattern=%d' % w)
print('hash table', len(hashes), 'names;', collections.Counter(v[1] for v in hashes.values()))
print('CONFLICTS', conflicts)

# the plan of the 50 classes
nie = []
for ln in open(NIE):
    w = ln.split()
    if len(w) >= 5 and all(x.isdigit() for x in w[:5]):
        nie.append(tuple(int(x) for x in w[1:5]))
single = set()
for ln in open(os.path.join(HERE, 'prod_tasks.txt')):
    w = ln.split()
    if w and int(w[0]) <= 43:
        single.add(w[2])
staged = set(w[0] for w in written)
P = []
for q in sorted(nie):
    c = 'C_%d_%d_%d_%d' % q
    if c in single:
        P.append((c, 'one group, regenerated', ''))
    elif c in staged:
        P.append((c, 'several groups', ''))
    else:
        P.append((c, 'open', 'not closed by the search (agent h1)'))
open(os.path.join(HERE, 'classes_plan.tsv'), 'w', encoding='utf-8', newline='\n').write(''.join('%s\t%s\t%s\n' % p for p in P))
print('plan', collections.Counter(p[1] for p in P))
