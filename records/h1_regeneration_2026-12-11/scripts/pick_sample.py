import csv, json, os, zipfile, sys
SRC = '<REGEN>/src'
CERTS = '<CERTS>'
dig = {}
for ln in open(os.path.join(SRC, 'records/h1_tree_certificates_SHA256SUMS.txt')):
    h, n = ln.split()
    dig[n.lstrip('*')] = h
rows = [r for r in csv.DictReader(open(os.path.join(SRC, 'recheck/exact_value_tree_tasks.csv'))) if r['source'] == 'h1']
z = zipfile.ZipFile(os.path.join(SRC, 'records/trees_L0.zip'))
recs = {}
for n in z.namelist():
    if n.startswith('h1/fnodes/') or n.startswith('h1/nodes/'):
        stem = os.path.basename(n)[:-6]
        recs[stem] = [json.loads(l) for l in z.read(n).decode().splitlines() if l.strip()]
cases = ['(5,13,14,22)', '(7,10,16,19)', '(7,14,15,16)', '(7,15,16,19)', '(10,13,14,16)', '(10,13,16,19)', '(13,14,15,16)', '(10,12,13,19)']
out = []
for c in cases:
    files = sorted({r['stored_file'] for r in rows if r['cls'] == c}, key=lambda f: os.path.getsize(os.path.join(CERTS, f)))
    f = files[0]
    stem = f[:-5]
    rr = [r for r in rows if r['stored_file'] == f]
    rec = recs.get(stem)
    eng = [x for x in rec if x.get('stage') == 'engine'] if rec else None
    out.append(dict(case=c, file=f, size=os.path.getsize(os.path.join(CERTS, f)), nfiles=len(files), digest=dig[f],
                    rows=[(r['spec'], r['corner'], r['group'], r['piece'], r['restriction_lines'], r['cert_sha256'] == dig[f]) for r in rr],
                    rec=({k: v for k, v in eng[0].items() if k in ('rec', 'tag', 'problem', 'spec', 'sel', 'piece', 'restr', 'maxtime', 'hsplit', 'localr', 'extra', 'engine', 'awin', 'half', 'M', 'grid', 'tile5_bins', 'host', 'when', 'engine_time', 'nodes', 'cert_bytes')} if eng else None),
                    rec_sha=[x.get('cert_sha256') for x in rec if x.get('cert_sha256')][:1] if rec else None))
for o in sorted(out, key=lambda o: o['size']):
    print(json.dumps(o))
    print()
