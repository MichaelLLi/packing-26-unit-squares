"""Production pipeline: exclude classes with the engine and verify every exclusion with the exact checker.

Usage: python prove.py config.json start end out.jsonl [--keep DIR] [--chunk N] [--maxlevel M]

Classes [start, end) of the class list of the configuration are processed in chunks.  For each
level of effort the engine runs on every class of the chunk that is still open; each proof tree it
writes is joined to the exact problem data, and all of them are passed to one run of checker_fast.
A class counts as closed only when the checker prints ACCEPT for its certificate.  Certificates are
deleted after checking (their SHA-256 is recorded) unless --keep is given; they can be regenerated
by running the same level again.
"""
import os, sys, json, time, hashlib, subprocess, tempfile, shutil
from sqlib import *

FAST = os.path.join(HERE, 'checker_fast.exe' if os.name == 'nt' else 'checker_fast')


def load_config(path):
    cfg = json.load(open(path))
    L = Fr(cfg['L']); rho = Fr(cfg['rho'])
    marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
    perms = mark_symmetries(marks, L)
    cls = classes(len(marks), len(marks) - cfg['n'], perms)
    return cfg, L, rho, marks, perms, cls


def make_grid(spec):
    if spec[0] == 'uniform':
        return angle_grid(spec[1])
    if spec[0] == 'adaptive':
        return angle_grid_adaptive(spec[1], spec[2], spec[3])
    raise ValueError(spec)


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for blk in iter(lambda: f.read(1 << 20), b''):
            h.update(blk)
    return h.hexdigest()


def prove_chunk(L, rho, marks, items, levels, workdir, keep=None):
    """items: list of (idx, U).  Returns {idx: record}."""
    recs = {idx: dict(idx=idx, U=list(U), closed=False, tries=[]) for idx, U in items}
    pending = list(items)
    for li, lev in enumerate(levels):
        if not pending:
            break
        grid = make_grid(lev['grid']); K = len(grid) - 1
        bundles = []
        for idx, U in pending:
            A = [i for i in range(len(marks)) if i not in U]
            cf = os.path.join(workdir, 'proof_%d.txt' % idx)
            r = run_engine(L, rho, marks, A, A, K=K, grid=grid, maxnodes=lev.get('maxnodes', 1), mindepth=lev.get('mindepth', 5e-4),
                           wtheta=lev.get('wtheta', 0.6), pairmode=lev.get('pairmode', 1), cert=cf, workdir=workdir, timeout=lev.get('timeout', 3600),
                           engine=lev.get('engine'), probe=lev.get('probe', 0), maxdepth=lev.get('maxdepth', 80), probesweeps=lev.get('probesweeps', 40))
            t = dict(level=li, result=r['result'], nodes=r.get('nodes'), leaves=r.get('leaves'), steps=r.get('steps'), etime=r.get('time'))
            if r['result'] == 'EXCLUDED':
                bundle = os.path.join(workdir, 'class_%s.cert' % '_'.join(map(str, U)))
                write_bundle(bundle, L, rho, marks, A, A, grid, cf)
                bundles.append((idx, bundle))
            elif li == len(levels) - 1:
                t['surv'] = [(s['mark'], s['live'], [round(x, 3) for x in s['box']]) for s in r.get('surv', [])]
                if r.get('cand'):
                    t['candsize'] = r.get('candsize'); t['cand'] = [[c['mark'], round(c['x'], 5), round(c['y'], 5), round(c['theta'], 5), round(c['dx'], 5), round(c['dy'], 5)] + c['bins'] for c in r['cand']]
            if os.path.exists(cf):
                os.remove(cf)
            recs[idx]['tries'].append(t)
        if bundles:
            lst = os.path.join(workdir, 'list.txt')
            open(lst, 'w').write('\n'.join(b for _, b in bundles) + '\n')
            t0 = time.time()
            out = subprocess.run([FAST, '@' + lst], capture_output=True, text=True).stdout
            ct = (time.time() - t0) / len(bundles)
            verdict = {}
            for ln in out.splitlines():
                w = ln.split()
                if len(w) >= 2 and w[0] in ('ACCEPT', 'REJECT'):
                    verdict[os.path.normpath(w[1])] = (w[0], ln)
            for idx, b in bundles:
                v = verdict.get(os.path.normpath(b), ('ERROR', 'no checker output'))
                t = recs[idx]['tries'][-1]
                t['check'] = v[0]; t['ctime'] = round(ct, 2)
                if v[0] == 'ACCEPT':
                    t['sha256'] = sha256_file(b)
                    t['checker'] = ' '.join(x for x in v[1].split()[2:] if not x.startswith('tiles='))
                    recs[idx]['closed'] = True; recs[idx]['level'] = li
                    if keep:
                        shutil.move(b, os.path.join(keep, os.path.basename(b)))
                else:
                    t['checker'] = v[1][:300]
                if os.path.exists(b):
                    os.remove(b)
            os.remove(lst)
        pending = [(idx, U) for idx, U in pending if not recs[idx]['closed']]
    return recs


if __name__ == '__main__':
    cfgp, start, end, outp = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
    def opt(name, default=None):
        return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default
    keep = opt('--keep'); chunk = int(opt('--chunk', 20)); maxlevel = int(opt('--maxlevel', 99)); stride = int(opt('--stride', 1))
    cfg, L, rho, marks, perms, cls = load_config(cfgp)
    levels = cfg['levels'][:maxlevel + 1]
    workdir = tempfile.mkdtemp(prefix='c1_', dir=os.environ.get('C1_TMP') or None)
    if keep:
        os.makedirs(keep, exist_ok=True)
    done = set()
    if os.path.exists(outp):
        for ln in open(outp):
            try:
                r_ = json.loads(ln)
                if r_['closed'] or '--retry-open' not in sys.argv:
                    done.add(r_['idx'])
            except Exception:
                pass
    only = set(json.load(open(opt('--only')))) if opt('--only') else None
    todo = [idx for idx in range(start, min(end, len(cls)), stride) if idx not in done and (only is None or idx in only)]
    if opt('--part'):                      # --part j/n : every n-th class of the list, starting with the j-th (1-based)
        pj, pn = (int(x) for x in opt('--part').split('/'))
        todo = todo[pj - 1::pn]
    with open(outp, 'a') as out:
        for k in range(0, len(todo), chunk):
            items = [(idx, cls[idx][0]) for idx in todo[k:k + chunk]]
            t0 = time.time()
            recs = prove_chunk(L, rho, marks, items, levels, workdir, keep=keep)
            wall = (time.time() - t0) / len(items)
            for idx, _ in items:
                recs[idx]['orbit'] = cls[idx][1]; recs[idx]['wall'] = round(wall, 2)
                out.write(json.dumps(recs[idx]) + '\n')
            out.flush()
    shutil.rmtree(workdir, ignore_errors=True)
