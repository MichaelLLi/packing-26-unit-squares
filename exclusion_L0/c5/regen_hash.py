"""regen_hash.py -- regenerate the certificate of closed classes on this PC from records/closed_c5.jsonl and compare the
SHA-256 (after replacing CR LF by LF) with the recorded one.  Optional: use another engine of the same family.
Usage: python regen_hash.py idx[,idx...] [engine_name]"""
import sys, os, json, hashlib, tempfile, shutil
from fractions import Fraction as Fr
import c5lib
from sqlib import run_engine, write_bundle

want = [int(x) for x in sys.argv[1].split(',')]
eng = sys.argv[2] if len(sys.argv) > 2 else None
cfg, L, rho, marks, perms, cls = c5lib.load_config()
recs = {}
for ln in open(os.path.join(c5lib.HERE, 'records', 'closed_c5.jsonl')):
    r = json.loads(ln); recs[r['idx']] = r
wd = tempfile.mkdtemp(prefix='regen_', dir=os.path.join(c5lib.HERE, 'tmp'))
for idx in want:
    r = recs[idx]; U = r['U']; ei = r['engine_input']
    grid = [(p, r['grid_denominator']) for p in r['grid_breakpoints']]
    A = [i for i in range(len(marks)) if i not in U]
    cf = os.path.join(wd, 'proof.txt')
    res = run_engine(L, rho, marks, A, A, K=len(grid) - 1, grid=grid, maxnodes=ei['maxnodes'], mindepth=ei['mindepth'], wtheta=ei['wtheta'], pairmode=ei['pairmode'],
                     cert=cf, workdir=wd, engine=eng or r['engine'], probe=ei['probe'], maxdepth=ei['maxdepth'], probesweeps=ei['probesweeps'], maxsweeps=ei['maxsweeps'])
    b = os.path.join(wd, 'class.cert')
    write_bundle(b, L, rho, marks, A, A, grid, cf)
    h = hashlib.sha256(open(b, 'rb').read().replace(b'\r\n', b'\n')).hexdigest()
    print(idx, U, r['setting'], 'recorded engine', r['engine'], 'used', eng or r['engine'], res['result'], 'steps', res.get('steps'), 'recorded steps', r['tries'][0]['steps'],
          'HASH EQUAL' if h == r['tries'][0]['sha256'] else 'HASH DIFFERS', h[:16], r['tries'][0]['sha256'][:16], flush=True)
shutil.rmtree(wd, ignore_errors=True)
