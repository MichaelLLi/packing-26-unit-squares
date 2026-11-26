"""Recount the sets and cases of each board and check the cover, from data/boards.json and data/cases_<board>.csv only.

Usage: python data/recount.py        (Python standard library only)

For each board: the 30 marks are read as exact fractions; the half turn about the centre of the board, (x, y) -> (L-x, L-y),
is checked to map the mark set onto itself, and its permutation of the marks is computed from the coordinates. The
C(30,4) sets of four unowned marks are split into orbits under {identity, half turn}. Then every row of the cases table
whose certificate was accepted by the independent checker (column independent_check_accepted = yes) is mapped to its
orbit, and the script reports how many of the 27,405 sets are covered by such a row or its image.
"""
import json, csv, os, itertools
from fractions import Fraction as F

HERE = os.path.dirname(os.path.abspath(__file__))
boards = json.load(open(os.path.join(HERE, 'boards.json')))
for name, b in boards.items():
    L = F(b['side'])
    m = [(F(x), F(y)) for x, y in b['marks']]
    idx = {p: i for i, p in enumerate(m)}
    perm = [idx.get((L - x, L - y)) for x, y in m]
    if None in perm:
        print('%s: the half turn does not map the marks onto themselves' % name); continue
    sets = list(itertools.combinations(range(len(m)), 4))
    orbit = {}
    for s in sets:
        img = tuple(sorted(perm[i] for i in s))
        orbit[s] = min(s, img)
    reps = set(orbit.values())
    covered = set()
    rows = 0
    with open(os.path.join(HERE, 'cases_%s.csv' % name)) as g:
        for r in csv.DictReader(g):
            if r['independent_check_accepted'] != 'yes':
                continue
            rows += 1
            s = tuple(sorted(int(r[k]) for k in ('u1', 'u2', 'u3', 'u4')))
            covered.add(s); covered.add(tuple(sorted(perm[i] for i in s)))
    print('%s: side %s, %d marks, %d sets, %d cases (orbits); %d accepted rows cover %d of %d sets'
          % (name, b['side'], len(m), len(sets), len(reps), rows, len(covered), len(sets)))
