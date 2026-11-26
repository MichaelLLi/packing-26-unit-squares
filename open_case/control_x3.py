"""control_x3.py -- positive control of the engine on the banded grid x3 (agent h1).

The 15 side-U packings of class (10,12,13,19) stored in f1's problem file are given to the engine as placements.
The run is the statement (south-west corner, group 2) on f1's piece a0_b0 (corner square and inner square inside their
angle windows, inner square inside the four half-planes of its region), which contains all 15 packings, with the
grid x3.  Required: no packing is lost by propagation (violations = 0) and every packing ends in a containment leaf.
Usage: python control_x3.py [grid]
"""
import json
import sys

import run_hyp as H
import run_rounds as R

gname = sys.argv[1] if len(sys.argv) > 1 else 'x3'
base = json.load(open('specs/c10_12_13_19_family_ext_n6.json'))
spec = json.load(open('specs/c10_12_13_19_%s.json' % gname))
o2n = spec['old2new']


def bins(tile, lo, hi):
    return [tile, o2n[lo][0], o2n[hi][1]]


restr = [dict(BINS=[bins(0, 0, 5), bins(0, 264, 269)]), dict(BINS=[bins(5, 0, 5), bins(5, 264, 269)])]
for cid in (6, 7, 8, 9):
    restr.append(base['constraints'][cid]['inside'])
spec2 = dict(spec, controls=base['controls'])
sys.argv = ['x', '--sel', '0,2', '--localr', '1.6']
extra = H.hyp_lines(spec2, 110, 0.02, 2e-4, 0)
r = R.run_engine(spec2, restr, 100000, 900.0, 1.0, 0.7, extra=extra)
keys = ['result', 'nodes', 'exc', 'cont', 'open', 'time', 'ctrl_n', 'ctrl_in', 'ctrl_viol', 'ctrl_contained', 'ctrl_openleaf', 'ctrl_unexplored']
out = {k: r.get(k) for k in keys}
out['grid'] = gname
out['K'] = spec['K']
print(json.dumps(out))
open('controls/control_%s.json' % gname, 'w').write(json.dumps(out, indent=1))
