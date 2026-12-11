"""run_all_hyp.py -- the eight statement trees (4 corners x {H1, H2+H3+G}) for a list of classes.

For each class the problem file with the given uniform angle grid is built if missing, then run_hyp.py is
called once per statement.  Records go to nodes/<tag>/class_<U>.jsonl (one line per tree).

Usage: python run_all_hyp.py TAG NWIN [--classes first:last] [--jobs J] [--maxtime T] [--maxnodes N] [--maxdepth D] [--localr R]
NWIN: number of angle bins in the window of half-width 0.035 (bin width 0.035/NWIN, the same everywhere).
"""
import json
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
PY = sys.executable


def opt(k, d):
    return type(d)(sys.argv[sys.argv.index(k) + 1]) if k in sys.argv else d


def main():
    tag = sys.argv[1]
    nwin = int(sys.argv[2])
    jobs = opt('--jobs', 8)
    maxtime = opt('--maxtime', 600.0)
    maxnodes = opt('--maxnodes', 5000000)
    maxdepth = opt('--maxdepth', 110)
    localr = opt('--localr', 1.6)
    rng = opt('--classes', '0:39')
    a, b = [int(x) for x in rng.split(':')]
    pats = json.load(open(os.path.join(HERE, 'patterns.json')))
    classes = [tuple(c['unassigned']) for c in pats['classes']][a:b]
    os.makedirs(os.path.join(HERE, 'nodes', tag), exist_ok=True)
    os.makedirs(os.path.join(HERE, 'specs'), exist_ok=True)
    tasks = []
    for un in classes:
        name = '_'.join(map(str, un))
        spec = os.path.join(HERE, 'specs', 'c%s_family_ext_n%d.json' % (name, nwin))
        if not os.path.exists(spec):
            subprocess.run([PY, os.path.join(HERE, 'make_spec.py'), ','.join(map(str, un)), 'family_ext', spec, '--nwin', str(nwin), '--band', '0.10',
                            '--coarse', '%.6f' % (0.035 / nwin)], capture_output=True, text=True)
        out = os.path.join(HERE, 'nodes', tag, 'class_%s.jsonl' % name)
        done = set()
        if os.path.exists(out):
            for ln in open(out):
                try:
                    done.add(json.loads(ln)['sel'])
                except Exception:
                    pass
        for k in range(4):
            for g in (1, 2):
                sel = '%d,%d' % (k, g)
                if sel not in done:
                    tasks.append((un, spec, out, sel))

    def work(t):
        un, spec, out, sel = t
        r = subprocess.run([PY, os.path.join(HERE, 'run_hyp.py'), spec, out, '--maxnodes', str(maxnodes), '--maxtime', str(maxtime), '--maxdepth', str(maxdepth),
                            '--sel', sel, '--localr', str(localr), '--tag', 'sel' + sel, '--openprint', '5'], capture_output=True, text=True, cwd=HERE)
        return r.stdout.strip()
    with ThreadPoolExecutor(max_workers=jobs) as ex:
        for line in ex.map(work, tasks):
            print(line[:330], flush=True)


if __name__ == '__main__':
    main()
