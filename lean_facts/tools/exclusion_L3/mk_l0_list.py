"""Build the list of the classes of board L0 closed by c1's sweep, from c1's records (agent L3).
Usage: python3 mk_l0_list.py OUT.json    (reads ~/sq26/c1/out/mL0_*.jsonl)
Each entry: idx, U, level, sha256, steps, pair (reason-4 cuts), splits, memo, as recorded by c1."""
import json, glob, os, re, sys
recs = {}
for f in sorted(glob.glob(os.path.expanduser('~/sq26/c1/out/mL0_*.jsonl'))):
    for ln in open(f):
        try:
            r = json.loads(ln)
        except Exception:
            continue
        if not r.get('closed'):
            continue
        t = [t for t in r['tries'] if t.get('check') == 'ACCEPT']
        if not t:
            continue
        t = t[-1]; ck = t.get('checker', '')
        g = lambda k: int(re.search(k + r'=(\d+)', ck).group(1)) if re.search(k + r'=(\d+)', ck) else 0
        recs[tuple(r['U'])] = dict(idx=r['idx'], U=r['U'], level=t['level'], sha256=t['sha256'], steps=t['steps'],
                                   pair=g('pair'), splits=g('splits'), memo=g('memo'))
out = sorted(recs.values(), key=lambda c: c['idx'])
json.dump(out, open(sys.argv[1], 'w'))
import collections
print(len(out), dict(collections.Counter(c['level'] for c in out)),
      {l: sum(c['pair'] for c in out if c['level'] == l) for l in (0, 1, 2)},
      {l: sum(c['steps'] for c in out if c['level'] == l) for l in (0, 1, 2)})
