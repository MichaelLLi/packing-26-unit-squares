"""Class list for the re-check: the classes that c1 recorded as closed, with the level and the recorded SHA-256.

Usage: python mklist.py out.json records_glob_or_dir ...
Only generator-side facts are taken from c1's records: index, unassigned set, level of effort, hash, step count.
"""
import sys, json, glob, os

def read(paths):
    recs = {}
    for p in paths:
        files = sorted(glob.glob(os.path.join(p, '*.jsonl'))) if os.path.isdir(p) else sorted(glob.glob(p))
        for f in files:
            for ln in open(f):
                try:
                    r = json.loads(ln)
                except Exception:
                    continue
                if r['idx'] not in recs or (r['closed'] and not recs[r['idx']]['closed']):
                    recs[r['idx']] = r
    return recs

if __name__ == '__main__':
    recs = read(sys.argv[2:])
    out = []
    for idx in sorted(recs):
        r = recs[idx]
        if not r['closed']:
            continue
        t = r['tries'][-1]
        out.append(dict(idx=idx, U=r['U'], level=r['level'], sha256=t.get('sha256'), steps=t.get('steps'), c1check=t.get('check'), c1used=t.get('checker', '').split('used=')[-1] if 'used=' in t.get('checker', '') else None))
    json.dump(out, open(sys.argv[1], 'w'))
    print('records', len(recs), 'closed', len(out), 'open', len(recs) - len(out))
