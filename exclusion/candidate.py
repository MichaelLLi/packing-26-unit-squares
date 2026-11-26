"""Candidate point of an open class: where the search of engine_v2 ends when it cannot exclude a class.

Usage: python candidate.py L rows|master u1,u2,u3,u4 [maxnodes] [out.json]

Runs engine_v2 (128 bins, probing splits).  If the class stays undecided, the stuck node with the
smallest domains is written out: for each square its mark, the centre of its remaining centre box,
the middle of its remaining angle range and the sizes of both.  The script then measures how far
this point is from a packing: the largest penetration depth over all pairs of squares (separating
axis test) and the largest wall violation.  A positive depth means the point is not a packing; it
is a starting point for a search, not a result.
"""
import sys, json, math
from sqlib import *


def sat_gap(a, b):
    """Largest separation over the four edge normals of two unit squares (negative = penetration depth)."""
    best = -1e9
    for (x, y, th) in (a, b):
        for k in range(2):
            n = (math.cos(th + k * math.pi / 2), math.sin(th + k * math.pi / 2))
            d = abs(n[0] * (b[0] - a[0]) + n[1] * (b[1] - a[1]))
            r = sum((abs(n[0] * math.cos(t) + n[1] * math.sin(t)) + abs(-n[0] * math.sin(t) + n[1] * math.cos(t))) / 2 for t in (a[2], b[2]))
            best = max(best, d - r)
    return best


if __name__ == '__main__':
    L = Fr(sys.argv[1]); rho = Fr(99999, 200000)
    M = marks_n26_rows(L) if sys.argv[2] == 'rows' else marks_n26_master(L)
    U = tuple(int(x) for x in sys.argv[3].split(','))
    maxnodes = int(sys.argv[4]) if len(sys.argv) > 4 else 3000
    A = [i for i in range(len(M)) if i not in U]
    r = run_engine(L, rho, M, A, A, K=128, grid=angle_grid(128), maxnodes=maxnodes, engine='engine_v2', probe=16, maxdepth=1500, timeout=3000)
    print('class', U, 'board', float(L), 'result', r['result'], 'nodes', r.get('nodes'), 'leaves', r.get('leaves'), 'smallest stuck node: largest domain side', r.get('candsize'))
    if r['result'] == 'UNDECIDED' and r.get('cand'):
        P = [(c['x'], c['y'], c['theta']) for c in r['cand']]
        pen = max(-sat_gap(P[i], P[j]) for i in range(len(P)) for j in range(i))
        wall = max(max(h - x, h - y, x + h - float(L), y + h - float(L)) for (x, y, t) in P for h in [(abs(math.cos(t)) + abs(math.sin(t))) / 2])
        print('   candidate point: largest pairwise penetration %.5f, largest wall violation %.5f, tilted squares (more than 2 degrees off axis): %d'
              % (pen, wall, sum(1 for (x, y, t) in P if min(t, math.pi / 2 - t) > math.radians(2))))
        out = dict(board=str(L), marks=sys.argv[2], unassigned=list(U), engine='engine_v2', bins=128, maxnodes=maxnodes, largest_domain_side=r['candsize'],
                   penetration=pen, wall_violation=wall, squares=r['cand'])
        if len(sys.argv) > 5:
            json.dump(out, open(sys.argv[5], 'w'), indent=1)
