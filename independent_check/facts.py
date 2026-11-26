import json, glob, collections, re, os
recs = collections.defaultdict(list)
for f in sorted(glob.glob('out/s565_*.jsonl')):
    b = os.path.basename(f)
    src = 'grid' if re.match(r's565_(p1[0-9]|p2[0-9]|r[0-9]+)[.]jsonl$', b) else 'local'
    for ln in open(f, errors='replace'):
        try: r = json.loads(ln)
        except Exception: continue
        recs[r['idx']].append((src, r))
leaves = 0; both = 0; agree = 0
for idx, lst in recs.items():
    r = lst[0][1]; leaves += int(re.search(r'leaves=(\d+)', r['line']).group(1))
    if len(set(s for s, _ in lst)) == 2:
        both += 1
        agree += len(set((x['verdict'], x.get('sha_ok'), re.search(r'cuts=.* leaves=\d+', x['line']).group(0)) for _, x in lst)) == 1
src = collections.Counter()
for idx, lst in recs.items():
    s = set(x for x, _ in lst); src['both' if len(s) == 2 else list(s)[0]] += 1
print('classes', len(recs), 'leaves', leaves, 'by source', dict(src), 'classes with a local and a cluster record', both, 'identical verdict and step counts', agree)
c1 = {}
for f in glob.glob('../coordinator/grid_out_0700/s565_*.jsonl'):
    for ln in open(f):
        try: r = json.loads(ln)
        except Exception: continue
        c1[r['idx']] = r
ban = collections.Counter(); wall = 0
for r in c1.values():
    wall += r.get('wall', 0)
    ck = r['tries'][-1].get('checker', '')
    ban[(re.search(r'ban=(\d+)', ck).group(1), re.search(r'gsteps=(\d+)', ck).group(1))] += 1
print('c1 s565 records', len(c1), 'ban/gsteps', dict(ban), 'wall hours', round(wall / 3600, 2))
names = set()
for f in ('logs/controls_neg_level0.json', 'logs/controls_neg_level2.json'):
    d = json.load(open(f)); names |= set(r['name'] for r in d); print(f, len(d), 'names', len(set(r['name'] for r in d)), collections.Counter(r['e1'] for r in d))
print('distinct mutation names over both', len(names))
