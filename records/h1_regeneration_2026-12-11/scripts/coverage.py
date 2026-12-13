import csv, json, os, zipfile
from collections import Counter
SRC = '<REGEN>/src'
dig = {}
for ln in open(os.path.join(SRC, 'records/h1_tree_certificates_SHA256SUMS.txt')):
    h, n = ln.split(); dig[n.lstrip('*')] = h
z = zipfile.ZipFile(os.path.join(SRC, 'records/trees_L0.zip'))
byhash = {}
kinds = Counter()
for n in z.namelist():
    if n.startswith('h1/fnodes/') or n.startswith('h1/nodes/'):
        for l in z.read(n).decode().splitlines():
            if not l.strip(): continue
            d = json.loads(l)
            if d.get('cert_sha256') and d.get('stage') != 'e1check2' or (d.get('cert_sha256') and 'engine_time' in d):
                byhash.setdefault(d['cert_sha256'], []).append((n, d.get('rec'), d.get('engine', 'NOT RECORDED'), d.get('extra'), d.get('maxtime'), d.get('host')))
have = [f for f in dig if dig[f] in byhash]
miss = [f for f in dig if dig[f] not in byhash]
print('stored files', len(dig), 'with an h1 run record of equal digest', len(have), 'without', len(miss))
print('missing:', miss)
c = Counter()
for f in have:
    r = byhash[dig[f]][0]
    c[(r[1], r[2], r[3], r[4], r[5])] += 1
for k, v in c.most_common(): print(v, k)
