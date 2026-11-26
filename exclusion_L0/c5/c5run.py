"""c5run.py -- one exploratory run: python c5run.py OUT.jsonl "u1,u2,u3,u4" LEVEL_JSON [--nocheck] [--keep DIR] [--name NAME]

LEVEL_JSON is a level of effort as in c1's configuration files (grid, maxnodes, engine, probe, maxdepth, ...),
with the grid kinds of c5lib.make_grid.  One line is appended to OUT.jsonl.
"""
import sys, json, os, tempfile, shutil, time
import c5lib

if __name__ == '__main__':
    outp, us, levs = sys.argv[1], sys.argv[2], sys.argv[3]
    lev = json.load(open(levs[1:])) if levs.startswith('@') else json.loads(levs)
    def opt(name, default=None):
        return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default
    cfg, L, rho, marks, perms, cls = c5lib.load_config()
    U = tuple(sorted(int(x) for x in us.split(',')))
    idx = c5lib.class_index(cls, perms)[U]
    U = cls[idx][0]
    workdir = tempfile.mkdtemp(prefix='c5_', dir=os.environ.get('C5_TMP') or None)
    t0 = time.time()
    t = c5lib.run_one(L, rho, marks, U, lev, workdir, check='--nocheck' not in sys.argv, keep=opt('--keep'))
    t['idx'] = idx; t['level'] = lev; t['name'] = opt('--name', ''); t['wall'] = round(time.time() - t0, 1)
    with open(outp, 'a') as f:
        f.write(json.dumps(t) + '\n')
    short = {k: v for k, v in t.items() if k not in ('surv', 'cand', 'level', 'raw')}
    print(json.dumps(short), flush=True)
    shutil.rmtree(workdir, ignore_errors=True)
