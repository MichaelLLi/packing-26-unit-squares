"""Regenerate one certificate from a manifest row (agent L3; after c5's recheck_example.py).

Usage: python3 regen_manifest.py MANIFEST.csv CFG.json class_id out.cert
The manifest row names the engine binary on the Grid, the grid file and the engine input
(columns as in c5's recheck_manifest.md).  The engine input is written as that note describes, the
engine is run, and the certificate is the exact header followed by the proof tree.  Prints the
SHA-256 (LF line endings); exit code 0 only if the engine reports EXCLUDED.
"""
import sys, os, csv, json, subprocess, hashlib, tempfile, shutil
from fractions import Fraction as Fr

man, cfgp, cid, out = sys.argv[1:5]
row = [r for r in csv.DictReader(open(man)) if r['class_id'] == cid][0]
cfg = json.load(open(cfgp))
L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
U = [int(row['u%d' % k]) for k in (1, 2, 3, 4)]
A = [i for i in range(len(marks)) if i not in U]
g = open(row['grid_file_on_grid']).read().split('\n')
n = int(g[0]); grid = [tuple(int(x) for x in l.split()) for l in g[1:1 + n]]
wd = tempfile.mkdtemp(prefix='l3m_', dir=os.environ.get('TMPDIR') or None)
inp = os.path.join(wd, 'in.txt'); proof = os.path.join(wd, 'proof.txt')
with open(inp, 'w') as f:
    f.write('L %.17g\nRHO %.17g\nMARKS %d\n' % (float(L), float(rho), len(marks)))
    for x, y in marks:
        f.write('%.17g %.17g\n' % (float(x), float(y)))
    f.write('K %d\n' % (n - 1))
    for p, q in grid:
        f.write('%d %d\n' % (p, q))
    f.write('TILES %d %s\n' % (len(A), ' '.join(map(str, A))))
    f.write('ASSIGNED %d %s\n' % (len(A), ' '.join(map(str, A))))
    f.write('MAXNODES %s\nMINDEPTH %s\nWTHETA %s\nMAXSWEEPS %s\nDUMP 0\nPAIRMODE %s\n'
            % (row['maxnodes'], row['mindepth'], row['wtheta'], row['maxsweeps'], row['pairmode']))
    if int(row['probe'] or 0) > 0:
        f.write('PROBE %s\nMAXDEPTH %s\nPROBESWEEPS %s\n' % (row['probe'], row['maxdepth'], row['probesweeps']))
    f.write('CERT %s\n' % proof)
res = subprocess.run([row['engine_binary_on_grid'], inp], capture_output=True, text=True).stdout
line = ([l for l in res.splitlines() if l.startswith('RESULT')] or ['RESULT NONE'])[0]
ok = line.split()[1] == 'EXCLUDED' and os.path.exists(proof)
if ok:
    frs = lambda x: '%d/%d' % (Fr(x).numerator, Fr(x).denominator)
    head = ['L %s' % frs(L), 'RHO %s' % frs(rho), 'MARKS %d' % len(marks)] + ['%s %s' % (frs(x), frs(y)) for x, y in marks]
    head += ['GRID %d' % n] + ['%d %d' % pq for pq in grid]
    head += ['TILES %d %s' % (len(A), ' '.join(map(str, A))), 'ASSIGNED %d %s' % (len(A), ' '.join(map(str, A))), 'PROOF']
    data = ('\n'.join(head) + '\n').encode() + open(proof, 'rb').read().replace(b'\r\n', b'\n')
    with open(out, 'wb') as f:
        f.write(data)
    print('REGEN', cid, U, row['level'], line.split()[1], hashlib.sha256(data).hexdigest())
else:
    print('REGEN', cid, U, row['level'], line, 'no certificate')
shutil.rmtree(wd, ignore_errors=True)
sys.exit(0 if ok else 1)
