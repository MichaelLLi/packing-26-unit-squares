"""Regenerate f2's PROVED trees on this PC and check them with e1check2 (agent e2), while the Grid queue is full.

Usage: python trees\\local_f2.py WORKERS [--all]
The task list comes from f2's records fetched from the Grid (grid\\f2\\nodes\\cert\\*.jsonl, verdict PROVED): spec and
statement (sel).  Each task calls e1's gen_f1.py (generator: f2's engine and header function; checker: e1check2 --leaf)
exactly as on the Grid.  Records: local\\f2\\out_f1\\<name>.jsonl, leaf-domain files: local\\f2\\chk_e1.
Without --all only the seven classes that the coordinator named are run; they are first in any case.
"""
import glob, json, os, shutil, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor
ROOT = r'D:\square_packing\sq26'
E2 = os.path.join(ROOT, 'e2_recheck'); F2 = os.path.join(ROOT, 'f2_trees'); GEN = os.path.join(ROOT, 'e1_checker', 'gen_f1.py')
PY = r'D:\square_packing\venv\Scripts\python.exe'
OUT = os.path.join(E2, 'local', 'f2', 'out_f1'); CHK = os.path.join(E2, 'local', 'f2', 'chk_e1'); LOG = os.path.join(E2, 'local', 'f2', 'logs')
for d in (OUT, CHK, LOG):
    os.makedirs(d, exist_ok=True)
first = ['5_8_17_22', '7_12_14_21', '8_10_14_17', '10_14_16_18', '11_13_14_15', '5_13_19_22', '7_10_14_16']
tasks = []
for f in sorted(glob.glob(os.path.join(E2, 'grid', 'f2', 'nodes', 'cert', '*.jsonl'))):
    for ln in open(f):
        r = json.loads(ln)
        if r.get('verdict') != 'PROVED' or r.get('inside') or r.get('restrict') or r.get('bins'):
            continue
        cls = '_'.join(map(str, r['unassigned']))
        a = r.get('argv') or []
        mt = a[a.index('--maxtime') + 1] if '--maxtime' in a else '3000'
        name = r['spec'].replace('.json', '') + '_sel' + r['sel'].replace(',', '_')
        tasks.append((first.index(cls) if cls in first else 99, r.get('checker_time', 0), cls, r['spec'], r['sel'], mt, name))
tasks.sort()
if '--all' not in sys.argv:
    tasks = [t for t in tasks if t[0] < 99]
workers = int(sys.argv[1])


def run(t):
    _, _, cls, spec, sel, mt, name = t
    outp = os.path.join(OUT, name + '.jsonl')
    if os.path.exists(outp) and os.path.getsize(outp) > 0:
        return name, 'present'
    specp = os.path.join(F2, 'specs', spec)
    if not os.path.exists(specp):
        return name, 'no spec file'
    w = tempfile.mkdtemp(prefix='e2f2_', dir=os.path.join(E2, 'local', 'f2'))
    t0 = time.time()
    with open(os.path.join(LOG, name + '.log'), 'w') as lg:
        p = subprocess.run([PY, GEN, F2, specp, outp, '--sel', sel, '--maxtime', mt, '--chk', CHK, '--work', w], stdout=lg, stderr=subprocess.STDOUT, cwd=F2)
    shutil.rmtree(w, ignore_errors=True)
    v = '?'
    if os.path.exists(outp):
        try:
            v = json.loads(open(outp).read().strip().split('\n')[-1]).get('verdict')
        except Exception:
            pass
    print(time.strftime('%H:%M:%S'), name, 'rc', p.returncode, 'verdict', v, 'wall', round(time.time() - t0), flush=True)
    return name, v


print('tasks', len(tasks), 'workers', workers, flush=True)
with ThreadPoolExecutor(workers) as ex:
    res = list(ex.map(run, tasks))
import collections
print('done', dict(collections.Counter(v for _, v in res)), flush=True)
