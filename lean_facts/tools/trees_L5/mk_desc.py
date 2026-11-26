"""mk_desc.py -- class description (format of sqclasstree) for the statement trees of one problem file of f1.
usage: python3 mk_desc.py SPEC.json CERTDIR OUT.txt
Every file CERTDIR/<name>_sel<k>_<g>[_<piece>].cert, as gen_f1.py of agent e1 writes it, becomes one TREE line
of the pattern of the problem file; the margin is 1/10000."""
import json, sys, os, re
spec = json.load(open(sys.argv[1])); d = os.path.abspath(sys.argv[2]); out = sys.argv[3]
name = os.path.basename(sys.argv[1]).replace('.json', '')
rm = spec['role_mark']; h = spec['h']
order = [0, 3, 6, 9, 1, 4, 7, 10, 12, 16, 14, 18, 22, 24, 15]   # A SW,SE,NW,NE; B; T SW,SE,NW,NE; CSE; CNE; Z
marks = [rm[str(r)] for r in order]
L = ['CLASS %d %d %d %d' % tuple(spec['unassigned']), 'PATTERN %d %d %d %s' % (h[0], h[1], h[2], ' '.join(map(str, marks)))]
trees = []
for f in sorted(os.listdir(d)):
    m = re.match(re.escape(name) + r'_sel(\d)_(\d)(_.*)?\.cert$', f)
    if m:
        trees.append((int(m.group(1)), int(m.group(2)), f))
for k, g, f in sorted(trees):
    L.append('TREE %d %d 1 10000 %s' % (k, g, os.path.join(d, f)))
open(out, 'w').write('\n'.join(L) + '\n')
print('\n'.join(L[:2])); print('trees', len(trees))
