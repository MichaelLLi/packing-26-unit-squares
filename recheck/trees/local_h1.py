"""Check the certificates of agent h1 that are stored on this PC (h1_open_piece\forced\certs) with e1check2 (agent e2).

Usage: python trees\local_h1.py WORKERS [name_filter]
A local file whose SHA-256 equals that of a file I already checked on the Grid is skipped (same bytes).  The others
are checked with trees\chk_stored.py (e1check2.exe --leaf, e1's Windows build of the same source); records go to
local\h1\out, leaf-domain files to local\h1\chk_e1.  The header facts of every local file (bins, hash of the GRID
lines, t-interval of every RBINS range) are written to local\h1\headers.json in the format of the Grid extraction.
"""
import glob, hashlib, json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
E = r'D:\square_packing\sq26\e2_recheck'
SRC = r'D:\square_packing\sq26\h1_open_piece\forced\certs'
PY = r'D:\square_packing\venv\Scripts\python.exe'
OUT = os.path.join(E, 'local', 'h1', 'out'); CHK = os.path.join(E, 'local', 'h1', 'chk_e1')
os.makedirs(OUT, exist_ok=True); os.makedirs(CHK, exist_ok=True)
flt = sys.argv[2] if len(sys.argv) > 2 else ''
grid_sha = {}
for f in glob.glob(os.path.join(E, 'grid', 'e2', 'h1', 'out', '*.jsonl')):
    try:
        r = json.loads(open(f).read().strip().split('\n')[-1]); grid_sha[r['sha256']] = r['stem']
    except Exception:
        pass
files = sorted(f for f in glob.glob(os.path.join(SRC, '*.cert')) if flt in os.path.basename(f))
hdr = {}; todo = []; same = []
for f in files:
    stem = os.path.basename(f)[:-5]
    h = hashlib.sha256(); grid = []; restr = []; ng = None
    with open(f, 'rb') as fh:
        while True:
            b = fh.read(1 << 24)
            if not b:
                break
            h.update(b)
    with open(f, 'r', errors='replace') as fh:
        for ln in fh:
            w = ln.split()
            if not w:
                continue
            if w[0] == 'PROOF':
                break
            if w[0] == 'GRID':
                ng = int(w[1])
                for _ in range(ng):
                    grid.append(fh.readline().split())
            elif w[0] in ('RHALF', 'RBINS'):
                restr.append(w)
    e = dict(key=[os.path.getsize(f), int(os.path.getmtime(f))], K=(ng - 1) if ng else None, grid_sha256=hashlib.sha256('\n'.join(' '.join(g) for g in grid).encode()).hexdigest(), rbins=[], rhalf=[], sha256=h.hexdigest())
    for w in restr:
        if w[0] == 'RBINS':
            t, lo, hi = int(w[1]), int(w[2]), int(w[3]); e['rbins'].append([t, lo, hi, '%s/%s' % tuple(grid[lo]), '%s/%s' % tuple(grid[hi + 1])])
        else:
            e['rhalf'].append(' '.join(w))
    hdr[stem] = e
    if h.hexdigest() in grid_sha:
        same.append((stem, grid_sha[h.hexdigest()]))
    else:
        todo.append(f)
json.dump(hdr, open(os.path.join(E, 'local', 'h1', 'headers.json'), 'w'))
json.dump(dict(same_bytes_as_a_grid_file=same, checked_here=[os.path.basename(f) for f in todo]), open(os.path.join(E, 'local', 'h1', 'local_files.json'), 'w'), indent=1)
print('local files', len(files), '| same bytes as a file checked on the Grid', len(same), '| to check here', len(todo), [os.path.basename(f) for f in todo], flush=True)
lst = os.path.join(E, 'local', 'h1', 'list.txt')
open(lst, 'w').write('\n'.join(todo) + '\n')


def run(i):
    p = subprocess.run([PY, os.path.join(E, 'trees', 'chk_stored.py'), lst, OUT, CHK, str(i + 1)], capture_output=True, text=True)
    print((p.stdout.strip().split('\n')[-1] if p.stdout.strip() else p.stderr[-300:])[:330], flush=True)


with ThreadPoolExecutor(int(sys.argv[1])) as ex:
    list(ex.map(run, range(len(todo))))
print('done', flush=True)
