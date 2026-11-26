"""Regenerate one certificate: python gen_one.py CFG.json LIST.json idx out.cert   (engine at the recorded level)"""
import os, sys, json, tempfile, shutil
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, 'gen'))
import sqlib
from fractions import Fraction as Fr
cfg = json.load(open(sys.argv[1])); lst = {c['idx']: c for c in json.load(open(sys.argv[2]))}; c = lst[int(sys.argv[3])]
L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
lev = cfg['levels'][int(sys.argv[5]) if len(sys.argv) > 5 else c['level']]
grid = sqlib.angle_grid(lev['grid'][1]) if lev['grid'][0] == 'uniform' else sqlib.angle_grid_adaptive(*lev['grid'][1:])
U = c['U']; A = [i for i in range(len(marks)) if i not in U]
work = tempfile.mkdtemp(prefix='g1_'); cf = os.path.join(work, 'p.txt')
r = sqlib.run_engine(L, rho, marks, A, A, K=len(grid) - 1, grid=grid, maxnodes=lev.get('maxnodes', 1), mindepth=lev.get('mindepth', 5e-4), wtheta=lev.get('wtheta', 0.6), pairmode=lev.get('pairmode', 1), cert=cf, workdir=work, timeout=lev.get('timeout', 3600))
print(c['idx'], U, 'level', c['level'], r['result'], r.get('nodes'), r.get('steps'), 'tree file exists:', os.path.exists(cf))
if os.path.exists(cf):
    sqlib.write_bundle(sys.argv[4], L, rho, marks, A, A, grid, cf)
shutil.rmtree(work, ignore_errors=True)
