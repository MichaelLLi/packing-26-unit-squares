"""Follow-up of controls_split.py: how far can the value of a split be moved before the certificate is rejected?

Usage: python controls_splitval.py CFG.txt OUT.json CERT U --splits 2,3 --shifts 16,64,256,1024 [--c1 path] [--only e1|c1]
For each chosen split (index in the order of the file) and each shift d (units of 1/1024) the split value is
replaced by v + d and by v - d, and the file is checked by e1check and, with --c1, by c1's checker binary (black box).
A split with any value is a valid cover of the node, so a mutant is a valid certificate exactly when every later step
still verifies; two further mutants test this directly: the split line and its second child deleted ("first child
alone"), and the split line and its first child deleted ("second child alone").
"""
import os, sys, json, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from controls_neg import split_cert, run, CHECK

cfgt, outp, path, us = sys.argv[1:5]
def opt(name, default=None):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default
which = [int(x) for x in opt('--splits').split(',')]; shifts = [int(x) for x in opt('--shifts', '64').split(',')]
c1 = opt('--c1'); only = opt('--only')
head, proof = split_cert(path)
splits = [i for i, l in enumerate(proof) if l.startswith('S ')]


def subtree_end(k):
    need = 1
    while need > 0:
        if proof[k].startswith('S '):
            need += 1
        elif proof[k].startswith('E '):
            need -= 1
        k += 1
    return k


muts = []
for si in which:
    s = splits[si]; w = proof[s].split(); k1 = subtree_end(s + 1); k2 = subtree_end(k1)
    for d in shifts:
        for sg in (1, -1):
            w2 = list(w); w2[3] = str(int(w[3]) + sg * d)
            muts.append((si, proof[s], 'value %+d/1024' % (sg * d), proof[:s] + [' '.join(w2)] + proof[s + 1:]))
    muts.append((si, proof[s], 'first child alone', proof[:s] + proof[s + 1:k1] + proof[k2:]))
    muts.append((si, proof[s], 'second child alone', proof[:s] + proof[k1:k2] + proof[k2:]))
work = tempfile.mkdtemp(prefix='negv_'); f = os.path.join(work, 'm.cert'); res = []
for si, line, name, pr in muts:
    open(f, 'w', newline=chr(10)).write(chr(10).join(head + pr) + chr(10))
    rec = dict(split=si, line=line, name=name)
    if only != 'c1':
        v, l1 = run([CHECK, cfgt, f, us]); rec['e1'] = v; rec['e1line'] = ' '.join(l1.replace(f, 'm.cert').split()[3:])[:120]
    if c1 and only != 'e1':
        v, l2 = run([c1, f]); rec['c1'] = v; rec['c1line'] = l2.replace(f, 'm.cert')[:160]
    res.append(rec)
    print('split %d (%s) | %s | e1 %s | c1 %s | %s' % (si, line, name, rec.get('e1'), rec.get('c1'), rec.get('e1line', rec.get('c1line', ''))[:90]), flush=True)
json.dump(res, open(outp, 'w'), indent=0)
