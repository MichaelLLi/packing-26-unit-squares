"""Sensitivity of the positive control: the reason fuzz must fire on configurations that are NOT valid.

Usage: python sens.py CFG.json CFG.txt PACKFILE
Takes the first packing of PACKFILE, builds the exact poses as posctl.py does, and then spoils it in three ways:
 (a) one square is pushed 0.05 towards its nearest neighbour (interiors overlap);
 (b) one square is pushed along its own axis until its mark is at own-norm distance rho + 0.003 (core condition fails);
 (c) one square is pushed until the mark of a neighbouring square lies 0.02 inside it (condition (A) fails).
For each spoiled family e1check --trace --fuzz is run with boxes of half-side 2^-30; the number of reasons that
hold must be positive, and the first one is printed.  For the unspoiled family it must be zero.
"""
import os, sys, json, subprocess, tempfile, shutil, math
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, 'gen'))
import sqlib, posctl

cfgp, cfgt, pack = sys.argv[1:4]
cfg = json.load(open(cfgp)); L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
pid, s, viol, poses = [b for b in posctl.read_blocks(pack) if b[1] <= float(L) and b[2] < 1e-8][0]
ex = [posctl.exact_pose(x, y, th, s, L) for x, y, th in poses]
assign = [min(range(len(marks)), key=lambda k: posctl.own_norm((cx, cy), t, marks[k])) for cx, cy, t in ex]
U = sorted(set(range(len(marks))) - set(assign)); A = [i for i in range(len(marks)) if i not in U]
grid = sqlib.angle_grid_adaptive(128, 10, 4)
work = tempfile.mkdtemp(prefix='sens_'); cert = os.path.join(work, 'h.cert'); open(os.path.join(work, 'empty.txt'), 'w').close()
sqlib.write_bundle(cert, L, rho, marks, A, A, grid, os.path.join(work, 'empty.txt'))
us = ','.join(map(str, U))

def q(x):
    x = Fr(round(Fr(x) * 2 ** 60), 2 ** 60); return '%d/%d' % (x.numerator, x.denominator)

def run(name, fam, seeds=(1, 2, 3)):
    tf = os.path.join(work, 'p.txt')
    with open(tf, 'w', newline='\n') as g:
        for a, (cx, cy, t) in zip(assign, fam):
            g.write('%d %s %s %d/%d\n' % (a, q(cx), q(cy), t.numerator, t.denominator))
    for sd in seeds:
        p = subprocess.run([os.path.join(HERE, 'e1check_ctl.exe' if os.name == 'nt' else 'e1check_ctl'), cfgt, cert, us, '--trace', tf, '--fuzz', str(sd), '400', '30'], capture_output=True, text=True)
        print(name, '| seed', sd, '|', ' '.join(p.stdout.split()[2:]))

def centre_dist(i, j):
    return math.hypot(float(ex[i][0] - ex[j][0]), float(ex[i][1] - ex[j][1]))

print('packing', pid, 'side', s, 'class U', U)
run('unspoiled', ex)
# (a) overlap
i = 0; j = min((k for k in range(len(ex)) if k != i), key=lambda k: centre_dist(i, k)); d = centre_dist(i, j)
fam = list(ex); fam[i] = (ex[i][0] + Fr(0.05 * float(ex[j][0] - ex[i][0]) / d), ex[i][1] + Fr(0.05 * float(ex[j][1] - ex[i][1]) / d), ex[i][2])
print('(a) tile of mark %d pushed 0.05 towards the square of mark %d (tile numbers %d and %d)' % (assign[i], assign[j], A.index(assign[i]), A.index(assign[j])))
run('(a) overlap', fam)
# (b) core
for i in range(len(ex)):
    cx, cy, t = ex[i]; u, v = posctl.axes(t); m = marks[assign[i]]
    du = float(posctl.dot(u, (m[0] - cx, m[1] - cy))); shift = du - (float(rho) + 0.003)     # move the centre along u so that u.(m - c) = rho + 0.003
    fam = list(ex); fam[i] = (cx + Fr(shift * float(u[0])), cy + Fr(shift * float(u[1])), t)
    if posctl.in_board(fam[i][:2], t, L):
        break
print('(b) tile of mark %d (tile number %d): own-norm distance of its mark raised to %.6f' % (assign[i], A.index(assign[i]), float(posctl.own_norm(fam[i][:2], t, m))))
run('(b) core', fam)
# (c) assigned mark inside
i = 9; cx, cy, t = ex[i]; u, v = posctl.axes(t)
best = None
for k in A:
    if k == assign[i]: continue
    mk = marks[k]; a = float(posctl.dot(u, (mk[0] - cx, mk[1] - cy))); b = float(posctl.dot(v, (mk[0] - cx, mk[1] - cy)))
    n = max(abs(a), abs(b))
    if best is None or n < best[0]: best = (n, k, a, b)
n, k, a, b = best
# move the centre towards the mark k along the axis of the larger coordinate until that coordinate is 0.48
if abs(a) >= abs(b):
    sh = (abs(a) - 0.48) * (1 if a > 0 else -1); fam_c = (cx + Fr(sh * float(u[0])), cy + Fr(sh * float(u[1])), t)
else:
    sh = (abs(b) - 0.48) * (1 if b > 0 else -1); fam_c = (cx + Fr(sh * float(v[0])), cy + Fr(sh * float(v[1])), t)
fam = list(ex); fam[i] = fam_c
print('(c) tile of mark %d (tile number %d) pushed until mark %d is at own-norm distance %.6f from its centre' % (assign[i], A.index(assign[i]), k, float(posctl.own_norm(fam_c[:2], t, marks[k]))))
run('(c) mark inside', fam)
shutil.rmtree(work, ignore_errors=True)
