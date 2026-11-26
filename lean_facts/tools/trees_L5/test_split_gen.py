"""test_split_gen.py -- tests of gen_class_facts_split.py on this PC (agent L5).

usage: python test_split_gen.py
Uses the seven local certificates of class (7,10,13,17) (e1's kept files; statement (0,2) uses the file of (2,2)).
Test 1: without GEN_SPLIT, the output folder equals that of L1's gen_class_facts.py file by file.
Test 2: with GEN_SPLIT=1 every tree gets its own module C_7_10_13_17_g0_p<i>; for every tree, the prefix text
        followed by the proof lines of its rest text is the original certificate, byte for byte; the class module
        imports exactly the modules written and places every tree in the list of its statement.
Test 3: with GEN_SPLIT=3 the eight trees form modules of 3, 3 and 2 trees and the same reconstruction holds.
"""
import os, sys, subprocess, shutil, filecmp, hashlib, re

HERE = os.path.dirname(os.path.abspath(__file__))
KEEP = 'D:/square_packing/sq26/e1_checker/work/f1keep'
ORIG = 'D:/square_packing/lean_final/tools/gen_class_facts.py'
NEW = os.path.join(HERE, 'gen_class_facts_split.py')
T = os.path.join(HERE, 'test_split'); shutil.rmtree(T, ignore_errors=True); os.makedirs(T)
L = ['CLASS 7 10 13 17', 'PATTERN 1 0 0 ' + ' '.join(str(x) for x in range(15))]   # the marks are not read by the generator
trees = []
for k in range(4):
    for g in (1, 2):
        fk, fg = (2, 2) if (k, g) == (0, 2) else (k, g)
        p = '%s/c7_10_13_17_family_ext_n6_sel%d_%d.cert' % (KEEP, fk, fg)
        assert os.path.exists(p), p
        trees.append((k, g, p)); L.append('TREE %d %d 1 10000 %s' % (k, g, p))
open(os.path.join(T, 'desc.txt'), 'w', newline='\n').write('\n'.join(L) + '\n')


def run(script, out, env=None):
    e = dict(os.environ); e.pop('GEN_SPLIT', None)
    if env:
        e.update(env)
    r = subprocess.run([sys.executable, script, os.path.join(T, 'desc.txt'), os.path.join(T, out)], capture_output=True, env=e)
    assert r.returncode == 0, r.stderr.decode()[-800:]
    return r.stdout.decode()


def files(d):
    return sorted(os.path.relpath(os.path.join(r, f), d).replace(os.sep, '/') for r, _, fs in os.walk(d) for f in fs)


# Test 1
o1 = run(ORIG, 'orig'); o2 = run(NEW, 'new0')
f1 = files(os.path.join(T, 'orig')); f2 = files(os.path.join(T, 'new0'))
assert f1 == f2, (f1, f2)
for f in f1:
    assert filecmp.cmp(os.path.join(T, 'orig', f), os.path.join(T, 'new0', f), shallow=False), f
assert o1 == o2
print('test 1 passed: %d files identical without GEN_SPLIT, and the printed lines are identical' % len(f1))


def check(out, n, want_sizes):
    txt = run(NEW, out, {'GEN_SPLIT': str(n)})
    d = os.path.join(T, out)
    mods = sorted(f[:-5] for f in os.listdir(os.path.join(d, 'TreeFacts')))
    sizes = {}
    placed = {}
    for ln in txt.splitlines():
        w = ln.split()
        if w and w[0] == 'TREE':
            m, ti, k, g, fname = w[1], int(w[2][1:]), int(w[3][2:]), int(w[4][2:]), w[-1]
            sizes[m] = sizes.get(m, 0) + 1
            pre = open(os.path.join(d, 'split', m + '_prefix.cert'), 'rb').read()
            rest = open(os.path.join(d, 'split', '%s_t%d.rest' % (m, ti)), 'rb').read()
            head = pre[:pre.index(b'PROOF')]
            assert rest.startswith(head), 'the rest text does not begin with the header'
            proof_rest = rest[rest.index(b'PROOF'):].split(b'\n', 1)[1] if b'\n' in rest[rest.index(b'PROOF'):] else b''
            orig = open('%s/%s' % (KEEP, fname), 'rb').read()
            assert pre + proof_rest == orig, 'reconstruction differs for %s %d' % (m, ti)
            assert hashlib.sha256(orig).hexdigest() == w[w.index('sha256') + 1]
            placed[(m, ti)] = (k, g)
            mod = open(os.path.join(d, 'TreeFacts', m + '.lean'), encoding='utf-8').read()
            east = 'true' if k in (1, 3) else 'false'; north = 'true' if k in (2, 3) else 'false'
            assert 'def s%d : Sel := pat.sel tc0.cert %s %s %d ((1 : Rat) / 10000)' % (ti, east, north, g) in mod
            assert 'namespace TreeFacts.%s\n' % m in mod and 'include_str "../split/%s_t%d.rest"' % (m, ti) in mod
    assert sorted(sizes) == mods and sorted(sizes.values(), reverse=True) == want_sizes, (sizes, mods)
    cm = open(os.path.join(d, 'TreeClass', 'C_7_10_13_17.lean'), encoding='utf-8').read()
    imps = sorted(re.findall(r'^import TreeFacts\.(\S+)$', cm, re.M))
    assert imps == mods, (imps, mods)
    field = {(0, 1): 'sw1', (0, 2): 'sw2', (1, 1): 'se1', (1, 2): 'se2', (2, 1): 'nw1', (2, 2): 'nw2', (3, 1): 'ne1', (3, 2): 'ne2'}
    for (m, ti), kg in placed.items():
        line = [x for x in cm.splitlines() if x.strip().startswith(field[kg] + ' := ')]
        assert len(line) == 1 and ('TreeFacts.%s.tc0.steps ++ TreeFacts.%s.r%d⟩' % (m, m, ti)) in line[0], (m, ti, kg)
        assert ('TreeFacts.%s.t%d ' % (m, ti)) in cm
    assert len(placed) == 8
    return mods


m1 = check('new1', 1, [1] * 8)
assert m1 == ['C_7_10_13_17_g0_p%d' % i for i in range(8)]
print('test 2 passed: GEN_SPLIT=1 writes', ', '.join(m1))
m3 = check('new3', 3, [3, 3, 2])
print('test 3 passed: GEN_SPLIT=3 writes', ', '.join(m3))
shutil.rmtree(T, ignore_errors=True)
