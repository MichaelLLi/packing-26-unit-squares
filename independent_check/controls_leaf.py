"""Controls for the additions of e1check2 (RHALF, RBINS, H).

Usage: python controls_leaf.py restr CFG.txt OUT.json CERT U      certificate with RHALF / RBINS lines (an exclusion piece)
       python controls_leaf.py hleaf CFG.txt OUT.json CERT U      certificate with H leaves
Each mutant is checked by e1check2 --leaf; one mutant is checked without --leaf.
"must": the mutant cannot be accepted by a correct checker.  "likely": acceptance is not logically excluded.
"benign": the mutant is still a valid certificate of the same statement.  "by design": accepted, and the counts of
the final line show the change (an H leaf is never checked by the tree checker).
"""
import os, sys, json, subprocess, tempfile, re
HERE = os.path.dirname(os.path.abspath(__file__))
CHECK = os.path.join(HERE, 'e1check2.exe' if os.name == 'nt' else 'e1check2')
mode, cfgt, outp, path, us = sys.argv[1:6]
lines = open(path).read().replace('\r\n', '\n').split('\n')
while lines and lines[-1] == '':
    lines.pop()
p = lines.index('PROOF'); head, proof = lines[:p + 1], lines[p + 1:]
work = tempfile.mkdtemp(prefix='ctll_'); f = os.path.join(work, 'm.cert'); leaf = os.path.join(work, 'm.chk')
res = []


def run(name, kind, h, pr, withleaf=True):
    open(f, 'w', newline=chr(10)).write(chr(10).join(h + pr) + chr(10))
    cmd = [CHECK, cfgt, f, us] + (['--leaf', leaf] if withleaf else [])
    out = subprocess.run(cmd, capture_output=True, text=True).stdout
    ln = [l for l in out.splitlines() if l.split()[:1] and l.split()[0] in ('ACCEPT', 'REJECT')]
    v = ln[-1].split()[0] if ln else 'ERROR'
    msg = ' '.join(ln[-1].split()[3:]) if ln else out[:200]
    if v == 'ACCEPT':
        msg = ' '.join(re.findall(r'(?:cuts|splits|leaves|hleaves|rhalf|rbins)=\d+', msg))
    res.append(dict(name=name, kind=kind, verdict=v, message=msg[:160]))
    print('%s | %s | %s | %s' % (kind, name, v, msg[:130]), flush=True)


run('unchanged', 'benign', head, proof)
restr = [i for i, l in enumerate(head) if l.startswith(('RHALF', 'RBINS'))]
ins = len(head) - 1                                        # position of PROOF
if mode == 'restr':
    run('unchanged, checked without --leaf', 'must', head, proof, withleaf=False)
    run('all restriction lines deleted', 'must' if '--has-packings' in sys.argv else 'likely', [l for i, l in enumerate(head) if i not in restr], proof)
    for i in restr:
        run('line "%s" deleted' % head[i], 'likely', head[:i] + head[i + 1:], proof)
    for i in restr:
        w = head[i].split()
        if w[0] == 'RHALF':
            w2 = list(w); w2[4] = str(int(w[4]) + 100); run('%s: constant + 100/1024 (weaker)' % head[i], 'likely', head[:i] + [' '.join(w2)] + head[i + 1:], proof)
            w2 = list(w); w2[4] = str(int(w[4]) - 100); run('%s: constant - 100/1024 (stronger)' % head[i], 'benign', head[:i] + [' '.join(w2)] + head[i + 1:], proof)
            w2 = [w[0], w[1], str(-int(w[2])), str(-int(w[3])), str(-int(w[4]))]; run('%s: half-plane reversed' % head[i], 'likely', head[:i] + [' '.join(w2)] + head[i + 1:], proof)
            w2 = list(w); w2[1] = str(int(w[1]) + 1); run('%s: applied to the next tile' % head[i], 'likely', head[:i] + [' '.join(w2)] + head[i + 1:], proof)
        else:
            w2 = list(w); w2[2] = str(max(0, int(w[2]) - 20)); w2[3] = str(int(w[3]) + 20 if int(w[3]) + 20 < 270 else int(w[3])); run('%s: range widened by 20 bins' % head[i], 'likely', head[:i] + [' '.join(w2)] + head[i + 1:], proof)
            w2 = list(w); w2[1] = str(int(w[1]) + 1); run('%s: applied to the next tile' % head[i], 'likely', head[:i] + [' '.join(w2)] + head[i + 1:], proof)
    run('added "RHALF 0 1 0 100000" (x <= 97.7, implied)', 'benign', head[:ins] + ['RHALF 0 1 0 100000'] + head[ins:], proof)
    run('added "RHALF 0 0 0 5"', 'must', head[:ins] + ['RHALF 0 0 0 5'] + head[ins:], proof)
    run('added "RHALF 26 1 0 5" (tile out of range)', 'must', head[:ins] + ['RHALF 26 1 0 5'] + head[ins:], proof)
    run('added "RHALF 0 1 0" (too few numbers)', 'must', head[:ins] + ['RHALF 0 1 0'] + head[ins:], proof)
    run('added "RBINS 0 5 0" (empty range)', 'must', head[:ins] + ['RBINS 0 5 0'] + head[ins:], proof)
    run('added "RBINS 0 0 270" (bin out of range)', 'must', head[:ins] + ['RBINS 0 0 270'] + head[ins:], proof)
    run('added "RFOO 1" before PROOF', 'must', head[:ins] + ['RFOO 1'] + head[ins:], proof)
    run('restriction lines moved after PROOF', 'must', [l for i, l in enumerate(head) if i not in restr], [head[i] for i in restr] + proof)
else:
    hs = [i for i, l in enumerate(proof) if l.strip() == 'H']; es = [i for i, l in enumerate(proof) if l.startswith('E ')]; ss = [i for i, l in enumerate(proof) if l.startswith('S ')]
    print('H leaves', len(hs), 'E leaves', len(es), 'splits', len(ss), flush=True)
    run('unchanged, checked without --leaf', 'must', head, proof, withleaf=False)
    run('first H line deleted', 'must', head, proof[:hs[0]] + proof[hs[0] + 1:])
    run('last H line deleted', 'must', head, proof[:hs[-1]] + proof[hs[-1] + 1:])
    run('first H line written as "H 0"', 'must', head, proof[:hs[0]] + ['H 0'] + proof[hs[0] + 1:])
    run('one H line appended after the tree', 'must', head, proof + ['H'])
    if ss:
        s = ss[0]
        run('first split line deleted', 'must', head, proof[:s] + proof[s + 1:])
        run('tree cut off after the first H leaf', 'must' if hs[0] < len(proof) - 1 else 'benign', head, proof[:hs[0] + 1])
        run('first split replaced by an H leaf (rest of the tree deleted)', 'by design', head, proof[:s] + ['H'])
    if es:
        run('first E leaf replaced by H', 'by design', head, proof[:es[0]] + ['H'] + proof[es[0] + 1:])
    c0 = [i for i, l in enumerate(proof) if l.startswith('C ')]
    k = c0[len(c0) // 2]; w = proof[k].split(); w[5] = str(int(w[5]) - 2 ** 16)
    run('one cut constant C - 2^16 (as in the earlier controls)', 'may', head, proof[:k] + [' '.join(w)] + proof[k + 1:])
json.dump(res, open(outp, 'w'), indent=0)
