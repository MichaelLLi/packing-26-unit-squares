"""tally.py -- counts for one family of engine runs.

usage: python tally.py n known "glob of .res files" [regular_side ...]
Prints: chains, converged (max violation < 1e-9), hits (converged, |side - known| < 1e-7), chains below known - 1e-9,
unconverged chains within 1e-4 of known, counts at each given regular side (|diff| < 1e-6), and the most frequent sides.
Also usable as a module: tally(...).
"""
import glob, sys
from collections import Counter


def read_res(pattern):
    rows = []
    for f in sorted(glob.glob(pattern)):
        for ln in open(f):
            p = ln.split()
            if len(p) < 6:
                continue
            try:
                rows.append((int(p[0]), int(p[1]), float(p[2]), float(p[3]), int(p[4]), float(p[5]), f))
            except ValueError:
                pass
    return rows


def tally(known, pattern, regular=(), top=8, quiet=False):
    rows = read_res(pattern)
    n = len(rows)
    conv = [r for r in rows if r[3] < 1e-9]
    hits = sum(1 for r in conv if abs(r[2] - known) < 1e-7)
    below = [r for r in conv if r[2] < known - 1e-9]
    below7 = [r for r in conv if r[2] < known - 1e-7]
    unc = [r for r in rows if r[3] >= 1e-9 and abs(r[2] - known) < 1e-4]
    reg = {s: sum(1 for r in conv if abs(r[2] - s) < 1e-6) for s in regular}
    c = Counter(round(r[2], 6) for r in conv)
    res = dict(chains=n, converged=len(conv), hits=hits, below9=len(below), below7=len(below7), unconverged_near=len(unc), regular=reg,
               best=min((r[2] for r in conv), default=float('nan')), sides=sorted(c.items())[:top],
               min_side_any=min((r[2] for r in rows), default=float('nan')))
    if not quiet:
        print(pattern)
        print('  chains %d  converged %d  hits %d (%.3f%%)  below known-1e-9: %d  below known-1e-7: %d  unconverged within 1e-4: %d'
              % (n, len(conv), hits, 100.0 * hits / max(n, 1), len(below), len(below7), len(unc)))
        if conv:
            print('  best converged side %.12f (known %+.2e)' % (res['best'], res['best'] - known))
        for s, k in reg.items():
            print('  at regular side %.7f: %d (%.2f%%)' % (s, k, 100.0 * k / max(n, 1)))
        print('  lowest sides (side, count):', ', '.join('%.6f x%d' % (s, k) for s, k in res['sides']))
    return res


if __name__ == '__main__':
    tally(float(sys.argv[2]), sys.argv[3], [float(x) for x in sys.argv[4:]])
