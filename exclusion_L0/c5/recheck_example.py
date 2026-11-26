"""recheck_example.py -- regenerates one certificate from recheck_manifest.csv alone (no code of agent c5 or c1 is imported)
and compares its SHA-256 with the expected one.  Usage: python recheck_example.py class_id [engine_binary]
On Windows the engine binary is <engine>.exe in this folder; on the cluster the manifest names the binary."""
import sys, os, csv, json, subprocess, hashlib, tempfile
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
cid = sys.argv[1]
row = [r for r in csv.DictReader(open(os.path.join(HERE, 'recheck_manifest.csv'))) if r['class_id'] == cid][0]
cfg = json.load(open(os.path.join(HERE, 'cfg_n26master_56214_10000.json')))
L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
U = [int(row['u%d' % k]) for k in (1, 2, 3, 4)]
A = [i for i in range(len(marks)) if i not in U]
g = open(os.path.join(HERE, row['grid_file'])).read().split('\n')
n = int(g[0]); grid = [tuple(int(x) for x in l.split()) for l in g[1:1 + n]]
wd = tempfile.mkdtemp(dir=os.path.join(HERE, 'tmp'))
inp = os.path.join(wd, 'in.txt'); proof = os.path.join(wd, 'proof.txt').replace(chr(92), '/')
with open(inp, 'w') as f:
    f.write('L %.17g\nRHO %.17g\nMARKS %d\n' % (float(L), float(rho), len(marks)))
    for x, y in marks:
        f.write('%.17g %.17g\n' % (float(x), float(y)))
    f.write('K %d\n' % (n - 1))
    for p, q in grid:
        f.write('%d %d\n' % (p, q))
    f.write('TILES %d %s\n' % (len(A), ' '.join(map(str, A))))
    f.write('ASSIGNED %d %s\n' % (len(A), ' '.join(map(str, A))))
    f.write('MAXNODES %s\nMINDEPTH %s\nWTHETA %s\nMAXSWEEPS %s\nDUMP 0\nPAIRMODE %s\n' % (row['maxnodes'], row['mindepth'], row['wtheta'], row['maxsweeps'], row['pairmode']))
    if int(row['probe']) > 0:
        f.write('PROBE %s\nMAXDEPTH %s\nPROBESWEEPS %s\n' % (row['probe'], row['maxdepth'], row['probesweeps']))
    f.write('CERT %s\n' % proof)
eng = sys.argv[2] if len(sys.argv) > 2 else (os.path.join(HERE, row['engine'] + '.exe') if os.name == 'nt' else row['engine_binary_on_grid'])
out = subprocess.run([eng, inp], capture_output=True, text=True).stdout
res = [l for l in out.splitlines() if l.startswith('RESULT')][0]
frs = lambda x: '%d/%d' % (Fr(x).numerator, Fr(x).denominator)
head = ['L %s' % frs(L), 'RHO %s' % frs(rho), 'MARKS %d' % len(marks)] + ['%s %s' % (frs(x), frs(y)) for x, y in marks]
head += ['GRID %d' % n] + ['%d %d' % pq for pq in grid] + ['TILES %d %s' % (len(A), ' '.join(map(str, A))), 'ASSIGNED %d %s' % (len(A), ' '.join(map(str, A))), 'PROOF']
data = ('\n'.join(head) + '\n').encode() + open(proof, 'rb').read().replace(b'\r\n', b'\n')
h = hashlib.sha256(data).hexdigest()
print(cid, U, row['level'], res.split()[1], 'bytes', len(data), 'expected', row['certificate_bytes'], 'HASH EQUAL' if h == row['expected_sha256'] else 'HASH DIFFERS')
