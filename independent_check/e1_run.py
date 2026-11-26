"""Re-check of closed classes: regenerate each certificate with c1's engine (black box) and check it with e1check.

Usage: python e1_run.py CFG.json CFG.txt LIST.json OUT.jsonl --part I/N [--chunk 8] [--limit M] [--keep DIR]

LIST.json comes from mklist.py.  The class with position p in the list is handled by part p % N == I.
For each class the engine is run at the recorded level with the arguments of c1's prove.py; if it prints
EXCLUDED the proof tree is joined to the exact header (sqlib.write_bundle, generator side) and the file is
checked by e1check.  One record per class is appended to OUT.jsonl:
  verdict  ACCEPT | REJECT | NOTREGEN (engine did not return EXCLUDED) | ERROR
  sha_ok   SHA-256 of the regenerated file (LF line endings) equals the one recorded by c1
The certificate is deleted after the check unless --keep is given.
"""
import os, sys, json, time, hashlib, subprocess, tempfile, shutil
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, 'gen'))
import sqlib
from fractions import Fraction as Fr

CHECK = os.path.join(HERE, 'e1check.exe' if os.name == 'nt' else 'e1check')


def make_grid(spec):
    if spec[0] == 'uniform':
        return sqlib.angle_grid(spec[1])
    if spec[0] == 'adaptive':
        return sqlib.angle_grid_adaptive(spec[1], spec[2], spec[3])
    if spec[0] in ('uniformq', 'bands', 'explicit'):
        import c5lib                      # grid kinds of agent c5 (generator side; a copy of c5lib.py in gen/)
        return c5lib.make_grid(spec)
    raise ValueError(spec)


def sha_lf(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        h.update(f.read().replace(b'\r\n', b'\n'))
    return h.hexdigest()


def main():
    cfgp, cfgt, listp, outp = sys.argv[1:5]
    def opt(name, default=None):
        return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default
    part, nparts = map(int, opt('--part', '0/1').split('/'))
    chunk = int(opt('--chunk', 8)); limit = int(opt('--limit', 10 ** 9)); keep = opt('--keep')
    cfg = json.load(open(cfgp))
    L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
    lst = json.load(open(listp))
    done = set()
    if os.path.exists(outp):
        for ln in open(outp):
            try:
                done.add(json.loads(ln)['idx'])
            except Exception:
                pass
    todo = [c for p, c in enumerate(lst) if p % nparts == part and c['idx'] not in done][:limit]
    skipglob = opt('--skipglob')          # record files of other workers: classes recorded there are skipped
    if '--reverse' in sys.argv:
        todo.reverse()
    import glob as _glob, re as _re
    def others_done():
        s = set()
        if skipglob:
            for f in _glob.glob(skipglob):
                try:
                    for ln in open(f, errors='replace'):
                        m = _re.match(r'\{"idx": (\d+),.*"verdict": "(ACCEPT|REJECT|NOTREGEN)"', ln)
                        if m and ln.rstrip().endswith('}'):
                            s.add(int(m.group(1)))
                except Exception:
                    pass
        return s
    work = tempfile.mkdtemp(prefix='e1_', dir=os.environ.get('E1_TMP') or None)
    if keep:
        os.makedirs(keep, exist_ok=True)
    grids = {}
    with open(outp, 'a') as out:
        for k in range(0, len(todo), chunk):
            od = others_done()
            items = [c for c in todo[k:k + chunk] if c['idx'] not in od]; recs = []; bundles = []
            for c in items:
                lev = c['lev'] if 'lev' in c else cfg['levels'][c['level']]      # c5's records carry the level itself
                gk = json.dumps(lev['grid'])
                if gk not in grids:
                    grids[gk] = make_grid(lev['grid'])
                grid = grids[gk]
                U = list(c['U']); A = [i for i in range(len(marks)) if i not in U]
                cf = os.path.join(work, 'proof_%d.txt' % c['idx'])
                t0 = time.time()
                kw = {}
                if any(k in lev for k in ('engine', 'probe', 'maxdepth', 'probesweeps')):
                    # levels of the later configurations name the engine binary and its probing options (as in c1's prove.py);
                    # they need the later sqlib.py in gen/ and the named binary next to it
                    kw = dict(engine=lev.get('engine'), probe=lev.get('probe', 0), maxdepth=lev.get('maxdepth', 80), probesweeps=lev.get('probesweeps', 40))
                if 'maxsweeps' in lev:
                    kw['maxsweeps'] = lev['maxsweeps']
                r = sqlib.run_engine(L, rho, marks, A, A, K=len(grid) - 1, grid=grid, maxnodes=lev.get('maxnodes', 1), mindepth=lev.get('mindepth', 5e-4),
                                     wtheta=lev.get('wtheta', 0.6), pairmode=lev.get('pairmode', 1), cert=cf, workdir=work, timeout=lev.get('timeout', 3600), **kw)
                rec = dict(idx=c['idx'], U=U, level=c.get('level'), name=c.get('name'), engine=r['result'], nodes=r.get('nodes'), steps=r.get('steps'), etime=round(time.time() - t0, 2))
                if r['result'] == 'EXCLUDED':
                    b = os.path.join(work, 'class_%s.cert' % '_'.join(map(str, U)))
                    sqlib.write_bundle(b, L, rho, marks, A, A, grid, cf)
                    rec['sha_ok'] = (sha_lf(b) == c.get('sha256'))
                    bundles.append((rec, b))
                else:
                    rec['verdict'] = 'NOTREGEN'
                if os.path.exists(cf):
                    os.remove(cf)
                recs.append(rec)
            if bundles:
                lf = os.path.join(work, 'list.txt')
                with open(lf, 'w') as f:
                    for rec, b in bundles:
                        f.write('%s %s\n' % (b.replace('\\', '/'), ','.join(map(str, rec['U']))))
                t0 = time.time()
                res = subprocess.run([CHECK, cfgt, '@' + lf], capture_output=True, text=True)
                ct = (time.time() - t0) / len(bundles)
                lines = [ln for ln in res.stdout.splitlines() if ln.split()[:1] and ln.split()[0] in ('ACCEPT', 'REJECT')]
                for n, (rec, b) in enumerate(bundles):
                    rec['ctime'] = round(ct, 2)
                    if n < len(lines) and lines[n].split()[1] == b.replace('\\', '/'):
                        w = lines[n].split()
                        rec['verdict'] = w[0]
                        rec['line'] = ' '.join(w[2:])[:400]
                        if w[0] == 'ACCEPT':
                            used = [x for x in w if x.startswith('used=')][0][5:]
                            rec['used'] = [int(x) for x in used.split(',') if x]
                            rec['used_disjoint_U'] = not (set(rec['used']) & set(rec['U']))
                    else:
                        rec['verdict'] = 'ERROR'; rec['line'] = ('no checker line; rc=%s; %s' % (res.returncode, res.stderr[:200]))
                    if keep and rec['verdict'] != 'ACCEPT':
                        shutil.copy(b, os.path.join(keep, os.path.basename(b)))
                    os.remove(b)
            for rec in recs:
                out.write(json.dumps(rec) + '\n')
            out.flush()
    shutil.rmtree(work, ignore_errors=True)


if __name__ == '__main__':
    main()
