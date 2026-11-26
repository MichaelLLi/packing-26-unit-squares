from pathlib import Path
import gzip, hashlib, json, os, re, subprocess, time
here = Path(__file__).resolve().parent
repo = here.parent / 'sq26_repo'
os.environ['PATH'] = r'C:\msys64\ucrt64\bin' + os.pathsep + os.environ['PATH']
board = json.loads((repo/'data/boards.json').read_bytes())['1113_200']
table = (repo/'tests/certificates/TABLE.md').read_text(encoding='utf8')
rows = []
for path, size, digest, unused, expected in re.findall(r'\| \x60(tests/[^\x60]+)\x60 \| (\d+) \| \x60([0-9a-f]+)\x60 \| ([\d,]+) \| (ACCEPT|REJECT) \|', table):
    b = (repo/path).read_bytes()
    if path.endswith('.gz'):
        b = gzip.decompress(b)
    ctx = here/'fixture_board.txt'
    ctx.write_text('\n'.join([board['side'], board['rho'], str(len(board['marks'])), *(' '.join(m) for m in board['marks']), unused.replace(',',' ')]), encoding='ascii')
    start = time.perf_counter()
    p = subprocess.run([str(here/'checker.exe'), str(ctx)], input=b, capture_output=True, creationflags=subprocess.BELOW_NORMAL_PRIORITY_CLASS)
    msg = p.stdout.decode().strip()
    verified = len(b)==int(size) and hashlib.sha256(b).hexdigest()==digest
    rows.append([Path(path).name, expected, msg, verified, round(time.perf_counter()-start,2)])
    print(*rows[-1], flush=True)
    (here/'fixture_results.json').write_text(json.dumps(rows,indent=2),encoding='utf8')
assert len(rows)==18 and all(row[3] and row[2].split()[0]==row[1] for row in rows)
