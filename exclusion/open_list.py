"""Write the list of class indices that are still open in a set of record files.  Usage: python open_list.py out.json files..."""
import sys, json, glob
closed = set(); seen = set()
for pat in sys.argv[2:]:
    for f in glob.glob(pat):
        for ln in open(f):
            try:
                r = json.loads(ln)
            except Exception:
                continue
            seen.add(r['idx'])
            if r['closed']:
                closed.add(r['idx'])
op = sorted(seen - closed)
json.dump(op, open(sys.argv[1], 'w'))
print('seen', len(seen), 'closed', len(closed), 'open', len(op))
