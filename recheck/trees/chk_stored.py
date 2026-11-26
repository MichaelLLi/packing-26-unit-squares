"""Check stored tree certificates with e1check2 (agent e2).  The producer's checker and leaf verifier are not used.

Usage: python3 chk_stored.py LIST.txt OUTDIR CHKDIR INDEX
LIST.txt holds one certificate path per line; INDEX (1-based) selects the line.  For that file the script reads the
header up to the line PROOF, takes U = the marks that are not in TILES, collects the restriction lines RHALF and RBINS,
computes the SHA-256 of the bytes of the file, and runs
    e1check2 CONFIG CERT U --leaf CHKDIR/<stem>.chk
with CONFIG = the board 28107/5000 with the master marks.  One record is written to OUTDIR/<stem>.jsonl.
"""
import hashlib, json, os, subprocess, sys, time
HERE = os.path.dirname(os.path.abspath(__file__))
CHECK = os.path.join(HERE, 'e1check2')
CFG = os.path.join(HERE, 'cfg', 'n26master_56214_10000.txt')
if os.name == 'nt':      # on the PC: e1's Windows build of the same source and e1's board file
    CHECK = os.path.join('D:' + os.sep, 'square_packing', 'sq26', 'e1_checker', 'e1check2.exe')
    CFG = os.path.join('D:' + os.sep, 'square_packing', 'sq26', 'e1_checker', 'cfg', 'n26master_56214_10000.txt')
lst = [l.strip() for l in open(sys.argv[1]) if l.strip()]
outdir, chkdir, idx = sys.argv[2], sys.argv[3], int(sys.argv[4])
path = lst[idx - 1]
stem = os.path.basename(path)
stem = stem[:stem.rindex('.')] + ('__e1cert' if path.endswith('.e1cert') else '')
os.makedirs(outdir, exist_ok=True); os.makedirs(chkdir, exist_ok=True)
outp = os.path.join(outdir, stem + '.jsonl')
if os.path.exists(outp) and any('"verdict"' in l for l in open(outp)):
    print('already recorded', stem); sys.exit(0)
rec = dict(rec='e2_chk_stored', path=path, stem=stem, bytes=os.path.getsize(path), mtime=int(os.path.getmtime(path)))
h = hashlib.sha256(); hl = hashlib.sha256()
with open(path, 'rb') as f:
    while True:
        b = f.read(1 << 24)
        if not b:
            break
        h.update(b); hl.update(b.replace(b'\r\n', b'\n'))
rec['sha256'] = h.hexdigest(); rec['sha256_lf'] = hl.hexdigest()
restr = []; tiles = None; nmarks = None; L = None; ngrid = None
with open(path, 'r', errors='replace') as f:
    for ln in f:
        w = ln.split()
        if not w:
            continue
        if w[0] == 'PROOF':
            break
        if w[0] == 'L': L = w[1]
        if w[0] == 'MARKS': nmarks = int(w[1])
        if w[0] == 'GRID': ngrid = int(w[1])
        if w[0] == 'TILES': tiles = [int(x) for x in w[2:]]
        if w[0] in ('RHALF', 'RBINS'): restr.append(' '.join(w))
U = [m for m in range(nmarks)] if tiles is None else [m for m in range(nmarks) if m not in tiles]
rec.update(L=L, K=(ngrid - 1 if ngrid else None), unassigned=U, header_restrictions=restr)
chk = os.path.join(chkdir, stem + '.chk')
t0 = time.time()
p = subprocess.run([CHECK, CFG, path, ','.join(map(str, U)), '--leaf', chk], capture_output=True, text=True)
rec['checker_time'] = round(time.time() - t0, 1)
last = [l for l in p.stdout.splitlines() if l.startswith(('ACCEPT', 'REJECT'))]
rec['e1check2'] = (' '.join(last[-1].split()[:1] + last[-1].split()[2:])[:600] if last else 'no verdict: rc=%s %s' % (p.returncode, p.stderr[:200]))
rec['verdict'] = last[-1].split()[0] if last else 'ERROR'
rec['chk'] = os.path.basename(chk)
with open(outp, 'w') as f:
    f.write(json.dumps(rec) + '\n')
print(json.dumps(rec)[:900], flush=True)
