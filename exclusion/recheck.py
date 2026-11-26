"""Regenerate certificates of recorded classes and check them again with the Python reference checker.

Usage: python recheck.py config.json records_dir N seed [--levels a,b,..] [--keep DIR]

For N classes drawn at random from the records (optionally only those closed at the given levels)
the engine is run again at the recorded level, the SHA-256 of the regenerated certificate is
compared with the recorded one, and the certificate is checked by checker.py (rational arithmetic,
written separately from checker_fast) and by checker_fast.
"""
import os, sys, json, time, random, hashlib, subprocess, tempfile, shutil
from sqlib import *
import checker
from prove import load_config, make_grid, sha256_file, FAST
from summarize import read_records

if __name__ == '__main__':
    cfgp, rdir, N, seed = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
    def opt(name, default=None):
        return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default
    levels = opt('--levels'); keep = opt('--keep')
    cfg, L, rho, marks, perms, cls = load_config(cfgp)
    recs = read_records([rdir])
    pool = sorted(i for i, r in recs.items() if r['closed'] and (levels is None or str(r['level']) in levels.split(',')))
    random.Random(seed).shuffle(pool)
    work = tempfile.mkdtemp(prefix='rc_')
    if keep:
        os.makedirs(keep, exist_ok=True)
    for idx in pool[:N]:
        r = recs[idx]; lev = cfg['levels'][r['level']]; U = tuple(r['U'])
        A = [i for i in range(len(marks)) if i not in U]
        grid = make_grid(lev['grid']); cf = os.path.join(work, 'p.txt'); b = os.path.join(work, 'class_%s.cert' % '_'.join(map(str, U)))
        e = run_engine(L, rho, marks, A, A, K=len(grid) - 1, grid=grid, maxnodes=lev.get('maxnodes', 1), cert=cf, workdir=work, timeout=lev.get('timeout', 3600))
        write_bundle(b, L, rho, marks, A, A, grid, cf)
        same = sha256_file(b) == r['tries'][-1].get('sha256')
        t0 = time.time()
        try:
            ck = checker.check_bundle(b); py = 'ACCEPT'; used = ck['used']
        except checker.Reject as ex:
            py = 'REJECT %s' % ex; used = []
        t1 = time.time()
        fo = subprocess.run([FAST, b], capture_output=True, text=True).stdout.split()
        print('class %d U=%s level %d: engine %s, sha256 equal to the recorded one: %s, checker.py %s (%.0f s, used marks disjoint from U: %s), checker_fast %s'
              % (idx, list(U), r['level'], e['result'], same, py, t1 - t0, not (set(used) & set(U)), fo[0] if fo else 'ERROR'), flush=True)
        if keep:
            import gzip
            with open(b, 'rb') as fi, gzip.open(os.path.join(keep, os.path.basename(b) + '.gz'), 'wb') as fo2:
                shutil.copyfileobj(fi, fo2)
        os.remove(b)
    shutil.rmtree(work, ignore_errors=True)
