"""more_controls.py -- a copy of a problem file with a larger set of control packings.

Usage: python more_controls.py spec_in.json spec_out.json N
All side-U configurations of the search are centred in the board and classified in their 8 images; the images whose
unassigned set equals the class of the problem file are collected, and N of them (random, seed 5) become the controls.
"""
import json
import random
import sys

import numpy as np

import f1lib as F


def main():
    spec = json.load(open(sys.argv[1]))
    N = int(sys.argv[3])
    un = tuple(spec['unassigned'])
    L, RHO, MARKS = F.load_cfg()
    Lf = float(L)
    MF = [(float(x), float(y)) for x, y in MARKS]
    tiles = spec['tiles']
    found = []
    for (name, S, P) in F.load_configs():
        Pc = P.copy(); off = (Lf - S) / 2
        Pc[:, 0] += off; Pc[:, 1] += off
        for g in F.SYMS:
            I = F.sym_apply(g, Pc, Lf)
            own, worst, gap = F.owners(I, MF)
            if len(set(own.tolist())) != 26:
                continue
            if tuple(sorted(set(range(30)) - set(own.tolist()))) != un:
                continue
            ol = own.tolist()
            found.append(('%s g=%s' % (name, list(g)), [I[ol.index(m)].tolist() for m in tiles]))
    random.Random(5).shuffle(found)
    sel = found[:N]
    spec['controls'] = [c for _, c in sel]
    spec['control_names'] = [n for n, _ in sel]
    spec.pop('control_violates', None)
    json.dump(spec, open(sys.argv[2], 'w'))
    print('class %s: %d images of side-U configurations in the class, %d taken as controls' % (un, len(found), len(sel)))


if __name__ == '__main__':
    main()
