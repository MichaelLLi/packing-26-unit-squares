"""mk_forced_spec.py -- problem files of a class for each pattern found by find_patterns.py (agent h1).

For every pattern of forced/patterns_<class>.json a problem file forced/specs/c<class>_h1<letter>_n6.json is written:
f1's problem-file format (board, marks, K = 270 grid copied from f1's file of class (10,12,13,19)), with the tiles of
the class and the pattern's h and role_mark.  Letters A, B, ... follow the order h = (0,0,0) first, then the others
sorted.  The file also lists, for every pair of patterns, the tiles whose angle differs by more than 0.5 rad between
the example configurations (candidates for the restriction that separates the two arrangements).
Usage: python mk_forced_spec.py 10,13,14,16 [more classes]
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROLES = [0, 1, 3, 4, 6, 7, 9, 10, 12, 14, 15, 16, 18, 22, 24]
base = json.load(open(os.path.join(os.path.dirname(HERE), 'specs', 'c10_12_13_19_family_ext_n6.json')))


def fold(t):
    t = t % (math.pi / 2)
    return min(t, math.pi / 2 - t)


for a in sys.argv[1:]:
    un = [int(x) for x in a.split(',')]
    tag = '_'.join(map(str, un))
    d = json.load(open(os.path.join(HERE, 'patterns_%s.json' % tag)))
    pats = [p for p in d['patterns'] if p.get('h') is not None and p['residual'] is not None and p['residual'] < 0.02]
    pats.sort(key=lambda p: (p['h'] != [0, 0, 0], p['h'], p['role_mark']))
    tiles = [m for m in range(30) if m not in un]
    os.makedirs(os.path.join(HERE, 'specs'), exist_ok=True)
    info = dict(unassigned=un, patterns=[])
    for k, p in enumerate(pats):
        letter = 'ABCDEFGH'[k]
        rm = {str(r): int(m) for r, m in zip(ROLES, p['role_mark'])}
        assert len(set(rm.values())) == 15 and all(m in tiles for m in rm.values())
        spec = dict(unassigned=un, instance='h1 pattern ' + letter, L=base['L'], L_exact=base['L_exact'], rho=base['rho'], rho_exact=base['rho_exact'],
                    marks=base['marks'], marks_exact=base['marks_exact'], tiles=tiles, grid=base['grid'], K=base['K'], h=p['h'], role_mark=rm,
                    core_tiles=sorted(tiles.index(m) for m in rm.values()), loose_marks=sorted(set(tiles) - set(rm.values())), constraints=[],
                    controls=[p['poses']], control_names=['example of find_patterns.py, side U %+.3e, residual %.2e' % (p['side'] - (7 + 3 * 2 ** .5) / 2, p['residual'])],
                    control_violates=[[]], grid_theta=base['grid_theta'])
        name = 'c%s_h1%s_n6' % (tag, letter)
        json.dump(spec, open(os.path.join(HERE, 'specs', name + '.json'), 'w'))
        info['patterns'].append(dict(letter=letter, problem=name, h=p['h'], role_mark=p['role_mark'], count=p['count'], residual=p['residual'], side=p['side']))
    sep = {}
    for i in range(len(pats)):
        for j in range(i + 1, len(pats)):
            c = []
            for t, m in enumerate(tiles):
                da = abs(fold(pats[i]['poses'][t][2]) - fold(pats[j]['poses'][t][2]))
                core = [m in pats[i]['role_mark'], m in pats[j]['role_mark']]
                if da > 0.5:
                    c.append(dict(tile=t, mark=m, angle=[round(fold(pats[i]['poses'][t][2]), 3), round(fold(pats[j]['poses'][t][2]), 3)], core=core))
            sep['ABCDEFGH'[i] + 'ABCDEFGH'[j]] = c
    info['separating_tiles'] = sep
    json.dump(info, open(os.path.join(HERE, 'specs', 'info_%s.json' % tag), 'w'), indent=1)
    print(un, [(q['letter'], q['h'], q['count'], '%.1e' % q['residual']) for q in info['patterns']])
    for k, c in sep.items():
        print('   ', k, [(x['mark'], x['tile'], x['angle'], x['core']) for x in c])
