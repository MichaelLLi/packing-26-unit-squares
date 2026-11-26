"""Write configuration files (exact problem data and levels of effort) for prove.py."""
import sys, json
from sqlib import *

LEVELS_26 = [
    dict(grid=['adaptive', 128, 10, 4], maxnodes=1),
    dict(grid=['uniform', 128], maxnodes=1),
    dict(grid=['uniform', 128], maxnodes=40, timeout=1800),
]
LEVELS_20 = [
    dict(grid=['uniform', 128], maxnodes=1),
    dict(grid=['uniform', 128], maxnodes=60, timeout=3600),
]


def write(path, n, L, rho, marks, levels, note):
    cfg = dict(n=n, L=frs(L), rho=frs(rho), marks=[[frs(x), frs(y)] for x, y in marks], levels=levels, note=note)
    json.dump(cfg, open(path, 'w'), indent=0)
    perms = mark_symmetries(marks, L)
    print(path, 'marks', len(marks), 'symmetries', len(perms), 'classes', len(classes(len(marks), len(marks) - n, perms)))


if __name__ == '__main__':
    what = sys.argv[1]
    if what == 'n20':
        write('cfg_n20_495.json', 20, Fr(99, 20), (1 - Fr(1, 100000)) / 2, marks_n20(), LEVELS_20, 'Bentz Fig. 3 marks scaled by 99/100')
    elif what == 'n26rows':
        L = Fr(sys.argv[2])
        write('cfg_n26rows_%s.json' % sys.argv[2].replace('/', '_'), 26, L, (1 - Fr(1, 100000)) / 2, marks_n26_rows(L), LEVELS_26, 'six staggered rows of five (agent a3); core side 1 - 1/100000')
    elif what == 'n26master':
        L = Fr(sys.argv[2])
        write('cfg_n26master_%s.json' % sys.argv[2].replace('/', '_'), 26, L, (1 - Fr(1, 100000)) / 2, marks_n26_master(L), LEVELS_26, 'master row set of agent c2 (R30master_L5.637) shifted to the board; core side 1 - 1/100000')
    elif what == 'n18':
        cap = Fr(4822876, 1000000)
        write('cfg_n18.json', 18, cap, (1 - Fr(1, 100000)) / 2, marks_n18(cap), LEVELS_20, '21-point rack of the n = 18 proof')
