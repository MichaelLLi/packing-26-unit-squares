"""Task 1 of agent e2: analogues of the false split certificate for trees with restriction lines and H leaves.

Builds the files below from the split test set of agent L3 (lean_L3b\\work\\tests\\splitset) by text edits only and
runs e1check2 --leaf, e1check2 and e1check on each.  Expected verdicts of a sound tree checker are stated per file.
  r1  memo_split + RBINS on another tile (all bins kept)                      false   REJECT
  r2  k0_false + RHALF on another tile (x <= 8, nothing removed)              false   REJECT
  r3  k1_false + RBINS 25 0 54 on the split tile (all bins kept)              false   REJECT
  r4  k0_false with the leaf of the first child replaced by H                 false   REJECT (cuts of the second child)
  r5  k0_false with the leaf of the second child replaced by H                false   REJECT (cuts of the second child)
  r6  memo_split + RBINS 0 20 54, split kind 2 of tile 0 moved to bin 20: the first child is empty because of the
      restriction and the split together; the cuts are repeated in the second child            false   REJECT
  r7  ctl_valid_split_kind2 + RBINS 5 0 54 + RHALF 3 1 0 8192 (nothing removed)                valid   ACCEPT
  r8  ctl_valid_split_kind0 with both leaves replaced by H (a tree with 2 containment leaves)  ACCEPT with hleaves=2
      (a tree checker does not verify H leaves; the file shows that H is accepted only with --leaf)
"""
import os, subprocess, sys
S = r'D:\square_packing\lean_L3b\work\tests\splitset'
E = r'D:\square_packing\sq26\e1_checker'
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'restricted')
os.makedirs(OUT, exist_ok=True)
CFG = os.path.join(E, 'cfg', 'n26rows_1113_200.txt')


def load(name):
    return open(os.path.join(S, name), newline='').read().replace('\r\n', '\n').split('\n')


def add_header(lines, extra):
    k = lines.index('PROOF')
    return lines[:k] + extra + lines[k:]


def replace_leaf(lines, which):
    idx = [i for i, l in enumerate(lines) if l.startswith('E ')]
    out = list(lines)
    for w in which:
        out[idx[w]] = 'H'
    return out


files = {}
m = load('memo_split.cert'); k0 = load('k0_false.cert'); k1 = load('k1_false.cert')
v2 = load('ctl_valid_split_kind2.cert'); v0 = load('ctl_valid_split_kind0.cert')
files['r1_memo_rbins_other_tile.cert'] = ('0,1,13,19', 'REJECT', add_header(m, ['RBINS 3 0 54']))
files['r2_k0_rhalf_other_tile.cert'] = ('6,8,16,22', 'REJECT', add_header(k0, ['RHALF 3 1 0 8192']))
files['r3_k1_rbins_split_tile.cert'] = ('6,8,16,22', 'REJECT', add_header(k1, ['RBINS 25 0 54']))
files['r4_k0_first_leaf_H.cert'] = ('6,8,16,22', 'REJECT', replace_leaf(k0, [0]))
files['r5_k0_second_leaf_H.cert'] = ('6,8,16,22', 'REJECT', replace_leaf(k0, [1]))
r6 = add_header(m, ['RBINS 0 20 54'])
ks = [i for i, l in enumerate(r6) if l.startswith('S ')][0]
assert r6[ks] == 'S 0 2 0', r6[ks]
r6[ks] = 'S 0 2 20'
files['r6_memo_rbins_split_at_20.cert'] = ('0,1,13,19', 'REJECT', r6)
files['r7_valid_kind2_restricted.cert'] = ('6,8,16,22', 'ACCEPT', add_header(v2, ['RBINS 5 0 54', 'RHALF 3 1 0 8192']))
files['r8_valid_kind0_two_H.cert'] = ('6,8,16,22', 'ACCEPT', replace_leaf(v0, [0, 1]))

bad = 0
log = open(os.path.join(OUT, 'restricted_verdicts.tsv'), 'w')
log.write('file\texpected_with_leaf\te1check2_leaf\te1check2_no_leaf\te1check\tlast_line_with_leaf\n')
for name, (u, exp, lines) in files.items():
    p = os.path.join(OUT, name)
    with open(p, 'w', newline='\n') as f:
        f.write('\n'.join(lines))
    res = []
    for cmd in ([os.path.join(E, 'e1check2.exe'), CFG, p, u, '--leaf', os.path.join(OUT, name + '.chk')],
                [os.path.join(E, 'e1check2.exe'), CFG, p, u], [os.path.join(E, 'e1check.exe'), CFG, p, u]):
        r = subprocess.run(cmd, capture_output=True, text=True)
        ls = [l for l in r.stdout.splitlines() if l.strip()]
        res.append(ls[-1] if ls else '(no output) rc=%s' % r.returncode)
    v = [x.split()[0] for x in res]
    ok = (v[0] == exp) and v[1] == 'REJECT' and v[2] == 'REJECT'
    bad += (not ok)
    short = ' '.join(res[0].split()[:1] + res[0].split()[2:])[:230]
    log.write('%s\t%s\t%s\t%s\t%s\t%s\n' % (name, exp, v[0], v[1], v[2], short))
    print(name, '| expected', exp, '| --leaf:', v[0], '| no --leaf:', v[1], '| e1check:', v[2], '|', 'OK' if ok else 'UNEXPECTED', '|', short)
log.close()
print('unexpected verdicts:', bad)
sys.exit(1 if bad else 0)
