"""recheck.py (runs on the cluster) -- re-check of one certificate with e1's independent exact checker e1check (agent c5).

Usage: python3 recheck.py MANIFEST.csv LINE OUT.jsonl
The certificate of line LINE (1-based, header not counted) of the manifest is regenerated from the manifest alone
(engine binary, grid file, engine input), its SHA-256 is compared with the expected one, and e1check is run on it.
One JSON line is appended to OUT.jsonl.  A certificate that e1check does not accept, or whose hash differs, is kept
in <cluster work folder>/c5/rejects/."""
import sys, os, csv, json, subprocess, hashlib, tempfile, time, shutil
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
E1 = os.path.join(HERE, 'e1check'); E1CFG = os.path.join(HERE, 'e1cfg_n26master_56214_10000.txt')
man, line, outp = sys.argv[1], int(sys.argv[2]), sys.argv[3]
row = list(csv.DictReader(open(man)))[line - 1]
cfg = json.load(open(os.path.join(HERE, 'cfg_n26master_56214_10000.json')))
L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
U = [int(row['u%d' % k]) for k in (1, 2, 3, 4)]
A = [i for i in range(len(marks)) if i not in U]
gf = row['grid_file_on_grid'] if os.path.exists(row['grid_file_on_grid']) else os.path.join(HERE, 'recheck', row['grid_file'])
g = open(gf).read().split('\n')
n = int(g[0]); grid = [tuple(int(x) for x in l.split()) for l in g[1:1 + n]]
wd = tempfile.mkdtemp(prefix='rc_', dir=os.environ.get('TMPDIR') or '/tmp')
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
    f.write('MAXNODES %s\nMINDEPTH %s\nWTHETA %s\nMAXSWEEPS %s\nDUMP 0\nPAIRMODE %s\n' % (row['maxnodes'], row['mindepth'], row['wtheta'], row['maxsweeps'], row['pairmode']))
    if int(row['probe']) > 0:
        f.write('PROBE %s\nMAXDEPTH %s\nPROBESWEEPS %s\n' % (row['probe'], row['maxdepth'], row['probesweeps']))
    f.write('CERT %s\n' % proof)
t0 = time.time()
out = subprocess.run([row['engine_binary_on_grid'], inp], capture_output=True, text=True).stdout
et = time.time() - t0
res = ([l for l in out.splitlines() if l.startswith('RESULT')] or ['RESULT ERROR'])[0].split()[1]
rec = dict(class_id=int(row['class_id']), U=U, level=row['level'], source=row.get('source', 'c5'), engine=row['engine'], engine_result=res, engine_s=round(et, 1), expected_sha256=row['expected_sha256'])
if res == 'EXCLUDED':
    frs = lambda x: '%d/%d' % (Fr(x).numerator, Fr(x).denominator)
    head = ['L %s' % frs(L), 'RHO %s' % frs(rho), 'MARKS %d' % len(marks)] + ['%s %s' % (frs(x), frs(y)) for x, y in marks]
    head += ['GRID %d' % n] + ['%d %d' % pq for pq in grid] + ['TILES %d %s' % (len(A), ' '.join(map(str, A))), 'ASSIGNED %d %s' % (len(A), ' '.join(map(str, A))), 'PROOF']
    cert = os.path.join(wd, 'class_%s.cert' % '_'.join(map(str, U)))
    nspl = 0
    with open(cert, 'w') as c:
        c.write('\n'.join(head) + '\n')
        for l in open(proof):
            nspl += l.startswith('S ')
            c.write(l)
    h = hashlib.sha256(open(cert, 'rb').read()).hexdigest()
    rec.update(sha256=h, sha_equal=(h == row['expected_sha256']), splits=int(nspl), cert_bytes=os.path.getsize(cert))
    t0 = time.time()
    p = subprocess.run([E1, E1CFG, cert, ','.join(map(str, U))], capture_output=True, text=True)
    rec['e1_s'] = round(time.time() - t0, 1)
    lines = [l for l in (p.stdout + '\n' + p.stderr).splitlines() if l.strip()]
    v = [l for l in lines if l.split()[0] in ('ACCEPT', 'REJECT')]
    rec['e1check'] = v[0].split()[0] if v else 'ERROR'
    rec['e1_line'] = (v[0] if v else ' | '.join(lines[-3:]))[:400]
    if rec['e1check'] != 'ACCEPT' or not rec['sha_equal']:
        os.makedirs(os.path.join(HERE, 'rejects'), exist_ok=True)
        shutil.copy(cert, os.path.join(HERE, 'rejects', os.path.basename(cert)))
        rec['kept'] = os.path.join(HERE, 'rejects', os.path.basename(cert))
with open(outp, 'a') as f:
    f.write(json.dumps(rec) + '\n')
print(json.dumps(rec)[:600])
shutil.rmtree(wd, ignore_errors=True)
