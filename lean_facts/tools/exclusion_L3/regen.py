"""Regenerate one certificate with the producer's engine, as e1_run.py does (agent L3).

Usage: python3 regen.py E1DIR CFG.json LIST.json IDX out.cert
E1DIR is agent e1's folder (its subfolder gen/ holds sqlib.py and the engine).  The engine is run
at the level recorded in the list entry, with the arguments of e1_run.py; the proof tree is joined
to the exact header by sqlib.write_bundle.  Prints the SHA-256 of the file (LF line endings).
"""
import os, sys, json, hashlib, tempfile, shutil
E1 = os.path.abspath(sys.argv[1])
sys.path.insert(0, os.path.join(E1, 'gen'))
import sqlib
from fractions import Fraction as Fr


def make_grid(spec):
    if spec[0] == 'uniform':
        return sqlib.angle_grid(spec[1])
    if spec[0] == 'adaptive':
        return sqlib.angle_grid_adaptive(spec[1], spec[2], spec[3])
    if spec[0] in ('uniformq', 'bands', 'explicit'):
        import c5lib
        return c5lib.make_grid(spec)
    raise ValueError(spec)


cfg = json.load(open(sys.argv[2]))
lst = {c['idx']: c for c in json.load(open(sys.argv[3]))}
c = lst[int(sys.argv[4])]
out = sys.argv[5]
L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
lev = c['lev'] if 'lev' in c else cfg['levels'][c['level']]
grid = make_grid(lev['grid'])
U = list(c['U']); A = [i for i in range(len(marks)) if i not in U]
work = tempfile.mkdtemp(prefix='l3_', dir=os.environ.get('TMPDIR') or None)
cf = os.path.join(work, 'proof.txt')
kw = {}
if any(k in lev for k in ('engine', 'probe', 'maxdepth', 'probesweeps')):
    kw = dict(engine=lev.get('engine'), probe=lev.get('probe', 0), maxdepth=lev.get('maxdepth', 80),
              probesweeps=lev.get('probesweeps', 40))
if 'maxsweeps' in lev:
    kw['maxsweeps'] = lev['maxsweeps']
r = sqlib.run_engine(L, rho, marks, A, A, K=len(grid) - 1, grid=grid, maxnodes=lev.get('maxnodes', 1),
                     mindepth=lev.get('mindepth', 5e-4), wtheta=lev.get('wtheta', 0.6),
                     pairmode=lev.get('pairmode', 1), cert=cf, workdir=work,
                     timeout=lev.get('timeout', 3600), **kw)
ok = r['result'] == 'EXCLUDED' and os.path.exists(cf)
if ok:
    sqlib.write_bundle(out, L, rho, marks, A, A, grid, cf)
    h = hashlib.sha256(open(out, 'rb').read().replace(b'\r\n', b'\n')).hexdigest()
    print('REGEN', c['idx'], U, r['result'], r.get('nodes'), r.get('steps'), h)
else:
    print('REGEN', c['idx'], U, r['result'], 'no certificate')
shutil.rmtree(work, ignore_errors=True)
sys.exit(0 if ok else 1)
