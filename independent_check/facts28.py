"""Figures for board 28/5 from my records: leaves, sources (this PC / cluster), agreement of repeated checks."""
import json, glob, collections, re, os

def load(globs):
    recs = collections.defaultdict(list)
    for g in globs:
        for f in sorted(glob.glob(g)):
            b = os.path.basename(f)
            m = re.match(r's560_p(\d+)[.]jsonl$', b)
            src = 'local' if (m and int(m.group(1)) >= 12) or b.startswith('s560last') else 'grid'
            for ln in open(f, errors='replace'):
                try:
                    r = json.loads(ln)
                except Exception:
                    continue
                recs[tuple(r['U'])].append((src, r))
    return recs

groups = (('cheap levels', ['out/s560_p*.jsonl', 'out/s560_r*.jsonl']), ('40-node level', ['out/s560deep_p*.jsonl']), ('300-node level', ['out/s560last_p*.jsonl']))
tot = collections.Counter()
for name, globs in groups:
    recs = load(globs); c = collections.Counter(); src = collections.Counter(); both = 0; agree = 0
    for U, lst in recs.items():
        r = lst[0][1]; c['classes'] += 1; c[r['verdict']] += 1; c['sha_' + str(r.get('sha_ok'))] += 1; c['disjoint_' + str(r.get('used_disjoint_U'))] += 1
        ln = r.get('line', '')
        for key in ('cuts', 'splits', 'leaves', 'filt', 'exact'):
            m = re.search(key + r'=(\d+)', ln)
            if m:
                c[key] += int(m.group(1))
        c['etime'] += r.get('etime', 0); c['ctime'] += r.get('ctime', 0)
        s = set(x for x, _ in lst); src['both' if len(s) == 2 else list(s)[0]] += 1
        if len(lst) > 1:
            both += 1
            agree += len(set((x['verdict'], x.get('sha_ok'), re.search(r'cuts=.* leaves=\d+', x.get('line', 'cuts= leaves=0')).group(0)) for _, x in lst)) == 1
    print(name, dict(c)); print('   by source', dict(src), '| classes with more than one record', both, '| identical verdict, hash flag and step counts', agree)
    for k in ('classes', 'ACCEPT', 'cuts', 'splits', 'leaves', 'filt', 'exact', 'etime', 'ctime'):
        tot[k] += c[k]
    for k, v in src.items():
        tot['src_' + k] += v
    tot['repeated'] += both; tot['repeated_agree'] += agree
print('TOTAL', dict(tot), 'engine h', round(tot['etime'] / 3600, 2), 'checker h', round(tot['ctime'] / 3600, 2))
