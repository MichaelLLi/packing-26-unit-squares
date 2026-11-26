"""Negative controls on the tree structure of a certificate with nested splits.

Usage: python controls_split.py CFG.txt OUT.json CERT U
For EVERY split of the proof tree (not only the first one) the following mutants are checked with e1check:
  second child dropped (must reject), first child dropped (must), children exchanged (likely),
  split line deleted (must), split value + 1/16 and - 1/16 (likely), split axis changed (likely), split tile changed (likely);
and for every leaf: leaf deleted (must), leaf names another tile (likely).
"must": the mutant has the wrong number of leaves for its number of splits, so it cannot be a complete tree.
"""
import os, sys, json, subprocess, tempfile, collections
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from controls_neg import split_cert, run, CHECK

cfgt, outp, path, us = sys.argv[1:5]
head, proof = split_cert(path)
ntiles = int([l for l in head if l.startswith('TILES')][0].split()[1])
splits = [i for i, l in enumerate(proof) if l.startswith('S ')]
leaves = [i for i, l in enumerate(proof) if l.startswith('E ')]


def subtree_end(k):
    """index just after the subtree that starts at line k"""
    need = 1
    while need > 0:
        if proof[k].startswith('S '):
            need += 1
        elif proof[k].startswith('E '):
            need -= 1
        k += 1
    return k


def depth_of(s):
    d = 0
    for t in splits:
        if t < s and subtree_end(subtree_end(t + 1)) > s:
            d += 1
    return d


muts = []
for s in splits:
    k1 = subtree_end(s + 1); k2 = subtree_end(k1); w = proof[s].split(); d = depth_of(s)
    muts.append(('second child dropped', 'must', d, proof[:k1] + proof[k2:]))
    muts.append(('first child dropped', 'must', d, proof[:s + 1] + proof[k1:]))
    muts.append(('children exchanged', 'likely', d, proof[:s + 1] + proof[k1:k2] + proof[s + 1:k1] + proof[k2:]))
    muts.append(('split line deleted', 'must', d, proof[:s] + proof[s + 1:]))
    if w[2] in '01':
        for dv, nm in ((64, 'split value + 1/16'), (-64, 'split value - 1/16')):
            w2 = list(w); w2[3] = str(int(w[3]) + dv); muts.append((nm, 'likely', d, proof[:s] + [' '.join(w2)] + proof[s + 1:]))
        w2 = list(w); w2[2] = '1' if w[2] == '0' else '0'; muts.append(('split axis changed', 'likely', d, proof[:s] + [' '.join(w2)] + proof[s + 1:]))
    else:
        for dv, nm in ((2, 'bin split value + 2'), (-2, 'bin split value - 2')):
            w2 = list(w); w2[3] = str(max(0, int(w[3]) + dv)); muts.append((nm, 'likely', d, proof[:s] + [' '.join(w2)] + proof[s + 1:]))
    w2 = list(w); w2[1] = str((int(w[1]) + 1) % ntiles); muts.append(('split tile changed', 'likely', d, proof[:s] + [' '.join(w2)] + proof[s + 1:]))
for k in leaves:
    w = proof[k].split()
    muts.append(('leaf deleted', 'must', -1, proof[:k] + proof[k + 1:]))
    w2 = list(w); w2[1] = str((int(w[1]) + 1) % ntiles); muts.append(('leaf names another tile', 'likely', -1, proof[:k] + [' '.join(w2)] + proof[k + 1:]))

work = tempfile.mkdtemp(prefix='negs_'); f = os.path.join(work, 'm.cert'); res = []
base = run([CHECK, cfgt, path, us])
print('base', base[0], 'splits', len(splits), 'kinds', dict(collections.Counter(proof[s].split()[2] for s in splits)), 'depths', [depth_of(s) for s in splits], 'leaves', len(leaves), 'lines', len(proof), flush=True)
for n, (name, kind, d, pr) in enumerate(muts):
    open(f, 'w', newline=chr(10)).write(chr(10).join(head + pr) + chr(10))
    v, line = run([CHECK, cfgt, f, us])
    res.append(dict(name=name, kind=kind, depth=d, e1=v, e1line=line.replace(f, 'm.cert')))
    print(n, name, kind, 'depth', d, v, ' '.join(line.split()[3:])[:110], flush=True)
json.dump(dict(base=base[0], splits=len(splits), leaves=len(leaves), mutants=res), open(outp, 'w'), indent=0)
tab = collections.OrderedDict()
for r in res:
    t = tab.setdefault((r['kind'], r['name']), collections.Counter()); t['n'] += 1; t[r['e1']] += 1
print(chr(10) + 'kind | mutation | n | rejected | accepted')
for (kind, name), t in tab.items():
    print('%s | %s | %d | %d | %d' % (kind, name, t['n'], t['REJECT'], t['ACCEPT']))
