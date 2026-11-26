"""Independent regeneration and e1check of the exclusion certificates of agent c5 on the board 28107/5000 (agent e2).

Usage: python3 e2c5_run.py MANIFEST.csv OUT.jsonl --part I/N [--only nosplit|split] [--keep DIR]
MANIFEST.csv is the recheck manifest of agent c5 (one row per class: engine binary, grid file, engine options,
expected SHA-256).  For each row of my part: write the engine input from MY board configuration
(<cluster work folder>/e1/cfg/cfg_n26master_56214_10000.json) and the row, run the engine named in the row (a generator; only its
output file is used), join the proof tree to the exact header, compare the SHA-256 with the expected one, and run
e1check with my configuration and the class U.  One record per class is appended to OUT.jsonl.  Rows are taken in
decreasing order of the recorded number of cuts.  The certificate is deleted after the check unless the verdict is
not ACCEPT or the hash differs (then it is copied to --keep).
"""
import csv, hashlib, json, os, shutil, subprocess, sys, tempfile, time, resource
from fractions import Fraction as Fr
CHECK = os.path.expanduser('<cluster work folder>/e1/e1check')
CFGJ = os.path.expanduser('<cluster work folder>/e1/cfg/cfg_n26master_56214_10000.json')
CFGT = os.path.expanduser('<cluster work folder>/e1/cfg/n26master_56214_10000.txt')
NL = chr(10)
CRLF = bytes([13, 10])
LF = bytes([10])


def opt(name, default=None):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default


def frs(x):
    return '%d/%d' % (Fr(x).numerator, Fr(x).denominator)


def main():
    manp, outp = sys.argv[1:3]
    part, nparts = map(int, opt('--part', '0/1').split('/'))
    only = opt('--only'); keep = opt('--keep')
    cfg = json.load(open(CFGJ)); L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
    rows = list(csv.DictReader(open(manp)))
    if only == 'nosplit':
        rows = [r for r in rows if int(r['splits'] or 0) == 0]
    if only == 'split':
        rows = [r for r in rows if int(r['splits'] or 0) > 0]
    rows.sort(key=lambda r: (-int(r['cuts'] or 0), int(r['class_id'])))
    done = set()
    if os.path.exists(outp):
        for ln in open(outp):
            try:
                done.add(json.loads(ln)['class_id'])
            except Exception:
                pass
    todo = [r for p, r in enumerate(rows) if p % nparts == part and int(r['class_id']) not in done]
    base = os.environ.get('E1_TMP') or None
    with open(outp, 'a') as out:
        for row in todo:
            wd = tempfile.mkdtemp(prefix='e2c5_', dir=base)
            cid = int(row['class_id']); U = [int(row['u%d' % k]) for k in (1, 2, 3, 4)]
            A = [i for i in range(len(marks)) if i not in U]
            g = open(row['grid_file_on_grid']).read().split(NL); n = int(g[0]); grid = [tuple(int(x) for x in l.split()) for l in g[1:1 + n]]
            inp = os.path.join(wd, 'in.txt'); proof = os.path.join(wd, 'proof.txt')
            lines = ['L %.17g' % float(L), 'RHO %.17g' % float(rho), 'MARKS %d' % len(marks)]
            lines += ['%.17g %.17g' % (float(x), float(y)) for x, y in marks]
            lines += ['K %d' % (n - 1)] + ['%d %d' % pq for pq in grid]
            lines += ['TILES %d %s' % (len(A), ' '.join(map(str, A))), 'ASSIGNED %d %s' % (len(A), ' '.join(map(str, A)))]
            lines += ['MAXNODES %s' % row['maxnodes'], 'MINDEPTH %s' % row['mindepth'], 'WTHETA %s' % row['wtheta'], 'MAXSWEEPS %s' % row['maxsweeps'], 'DUMP 0', 'PAIRMODE %s' % row['pairmode']]
            if int(row['probe'] or 0) > 0:
                lines += ['PROBE %s' % row['probe'], 'MAXDEPTH %s' % row['maxdepth'], 'PROBESWEEPS %s' % row['probesweeps']]
            lines += ['CERT %s' % proof]
            with open(inp, 'w') as f:
                f.write(NL.join(lines) + NL)
            rec = dict(rec='e2_c5', class_id=cid, U=U, level=row['level'], engine=row['engine'], splits_in_manifest=int(row['splits'] or 0), evidence_in_manifest=row['evidence'], K=n - 1)
            t0 = time.time()
            try:
                o = subprocess.run([row['engine_binary_on_grid'], inp], capture_output=True, text=True).stdout
                res = [l for l in o.splitlines() if l.startswith('RESULT')]
                rec['engine_result'] = res[0].split()[1] if res else 'NO RESULT LINE'
            except Exception as e:
                rec['engine_result'] = 'ERROR %s' % e
            rec['etime'] = round(time.time() - t0, 1)
            if rec['engine_result'] == 'EXCLUDED' and os.path.exists(proof):
                head = ['L %s' % frs(L), 'RHO %s' % frs(rho), 'MARKS %d' % len(marks)] + ['%s %s' % (frs(x), frs(y)) for x, y in marks]
                head += ['GRID %d' % n] + ['%d %d' % pq for pq in grid] + ['TILES %d %s' % (len(A), ' '.join(map(str, A))), 'ASSIGNED %d %s' % (len(A), ' '.join(map(str, A))), 'PROOF']
                cert = os.path.join(wd, 'class_%s.cert' % '_'.join(map(str, U)))
                h = hashlib.sha256()
                with open(cert, 'wb') as f:
                    b = (NL.join(head) + NL).encode(); f.write(b); h.update(b)
                    with open(proof, 'rb') as pf:
                        b = pf.read().replace(CRLF, LF); f.write(b); h.update(b)
                os.remove(proof)
                rec['bytes'] = os.path.getsize(cert); rec['sha256'] = h.hexdigest(); rec['sha_ok'] = (h.hexdigest() == row['expected_sha256'])
                t1 = time.time()
                p = subprocess.run([CHECK, CFGT, cert, ','.join(map(str, U))], capture_output=True, text=True)
                rec['ctime'] = round(time.time() - t1, 1); rec['max_rss_children_MB'] = round(resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss / 1024.0, 1)
                last = [l for l in p.stdout.splitlines() if l.startswith(('ACCEPT', 'REJECT'))]
                if last:
                    w = last[-1].split(); rec['verdict'] = w[0]; rec['line'] = ' '.join(w[2:])[:500]
                    if w[0] == 'ACCEPT':
                        used = [x for x in w if x.startswith('used=')][0][5:]
                        rec['used_is_complement_of_U'] = (sorted(int(x) for x in used.split(',') if x) == A)
                else:
                    rec['verdict'] = 'ERROR'; rec['line'] = 'no checker line; rc=%s; %s' % (p.returncode, p.stderr[:200])
                if keep and (rec['verdict'] != 'ACCEPT' or not rec['sha_ok']):
                    os.makedirs(keep, exist_ok=True); shutil.copy(cert, os.path.join(keep, os.path.basename(cert)))
            else:
                rec['verdict'] = 'NOTREGEN'
            shutil.rmtree(wd, ignore_errors=True)
            out.write(json.dumps(rec) + NL); out.flush()
            print(json.dumps(rec)[:400], flush=True)


if __name__ == '__main__':
    main()
