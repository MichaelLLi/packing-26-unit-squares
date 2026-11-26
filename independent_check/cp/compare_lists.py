"""Compare the single-interval results of cpverify (--list) with those of cpref.py, and with the dump of the production run.

Usage: python compare_lists.py name   (reads logs/name.list_cpp.txt, logs/name.list_ref6.txt, logs/name.intervals.txt)
"""
import sys
name = sys.argv[1]
rd = lambda p: [ln.split() for ln in open(p) if ln.strip()]
cpp = rd('logs/%s.list_cpp.txt' % name); ref = rd('logs/%s.list_ref6.txt' % name); dump = rd('logs/%s.intervals.txt' % name)
out = []
same = len(cpp) == len(ref) and all(c[:5] == r[:5] for c, r in zip(cpp, ref))
out.append('intervals tested by cpverify in the run: %d' % len(dump))
out.append('status, number of candidate points in B and number of failing candidates agree between cpverify and cpref.py on all %d intervals: %s' % (len(cpp), same))
if not same:
    bad = [(c, r) for c, r in zip(cpp, ref) if c[:5] != r[:5]]
    out.append('first differences: %s' % bad[:10])
out.append('status in the dump of the run equals the status of the single-interval test: %s' % (len(dump) == len(cpp) and all(d[:3] == c[:3] for d, c in zip(dump, cpp))))
P = [r for r in ref if r[2] == 'PASS']; F = [r for r in ref if r[2] == 'FAIL']; A = [r for r in ref if r[2] == 'ANGLE']
out.append('PASS %d, FAIL %d, ANGLE %d' % (len(P), len(F), len(A)))
out.append('grid 300 x 300 over B (floating point): uncovered grid points on PASS intervals in total: %d; FAIL intervals with at least one uncovered grid point: %d of %d'
           % (sum(int(r[5]) for r in P), sum(1 for r in F if int(r[5]) > 0), len(F)))
out.append('candidate points on PASS intervals: %d' % sum(int(r[3]) for r in P))
open('logs/%s.xcheck.log' % name, 'a').write('\n'.join(out) + '\n')
print(name); print('\n'.join(out))
