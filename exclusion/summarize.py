"""Summary and cover check of a run of prove.py.

Usage: python summarize.py config.json out_dir_or_files... [--table]

Reads all records, and checks independently of prove.py that the closed classes cover every choice
of the unassigned marks: a record counts only if the exact checker printed ACCEPT and the marks its
certificate used are disjoint from the unassigned set; the orbit of that set under the symmetries
of the mark set is then marked as excluded.  Prints the number of subsets covered, the classes
closed at each level of effort, the open classes and the CPU time.
"""
import os, sys, json, glob, itertools, collections
from sqlib import *


def read_records(paths):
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


def summarize(cfgp, paths, verbose=True):
    cfg = json.load(open(cfgp))
    L = Fr(cfg['L']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
    nm = len(marks); k = nm - cfg['n']
    perms = mark_symmetries(marks, L)
    cls = classes(nm, k, perms)
    recs = read_records(paths)
    covered = set(); bylevel = collections.Counter(); wall = 0.0; etime = 0.0; ctime = 0.0; openc = []
    nodes = collections.Counter(); leaves = 0
    for idx, r in sorted(recs.items()):
        wall += r.get('wall', 0)
        for t in r['tries']:
            etime += t.get('etime') or 0; ctime += t.get('ctime') or 0
        ok = False
        if r['closed']:
            t = r['tries'][-1]
            used = set()
            for tok in t.get('checker', '').split():
                if tok.startswith('used='):
                    used = set(int(x) for x in tok[5:].split(',') if x)
            U = tuple(r['U'])
            if t.get('check') == 'ACCEPT' and used and not (used & set(U)) and len(U) == k:
                ok = True
                for p in perms:
                    covered.add(tuple(sorted(p[i] for i in U)))
                bylevel[r['level']] += 1; leaves += t.get('leaves') or 0; nodes[t.get('nodes')] += 1
        if not ok:
            openc.append(idx)
    total = sum(1 for _ in itertools.combinations(range(nm), k))
    missing = [idx for idx in range(len(cls)) if idx not in recs]
    res = dict(marks=nm, unassigned=k, symmetries=len(perms), classes=len(cls), records=len(recs), closed=sum(bylevel.values()),
               bylevel=dict(sorted(bylevel.items())), open=len(openc), missing=len(missing), subsets_total=total, subsets_covered=len(covered),
               terminal_regions=leaves, cpu_hours=round(wall / 3600, 2), engine_hours=round(etime / 3600, 2), checker_hours=round(ctime / 3600, 2),
               complete=(len(covered) == total))
    if verbose:
        print(json.dumps(res))
        if openc:
            print('open classes (index, unassigned set):', [(i, recs[i]['U']) for i in openc[:40]], '...' if len(openc) > 40 else '')
    return res, recs, openc


if __name__ == '__main__':
    summarize(sys.argv[1], [a for a in sys.argv[2:] if not a.startswith('--')])
