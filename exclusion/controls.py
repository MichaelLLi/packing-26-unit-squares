"""Soundness controls: classes that contain a real packing must never be excluded.

Control A: the 4 x 5 grid of 20 unit squares in the board of side 5.
Control B: the known 26-square packings in the board of side U = (7 + 3 sqrt 2)/2, on a board of
           side slightly above U (rational).
For each packing the marks owned by its squares are computed (nearest mark in the frame of the
square), the class is formed, and the engine is run at every level of effort with the packing given
as a control placement: every node whose domains contain the placement must keep it and must not be
excluded.  The expected verdict is UNDECIDED with zero violations.

Usage: python controls.py A|B [extra levels]
"""
import sys, json, math, os
from sqlib import *
import coverage

A1 = r'D:\square_packing\sq26\a1_local'


def own_norm(c, th, m):
    dx, dy = m[0] - c[0], m[1] - c[1]
    u = (math.cos(th), math.sin(th))
    return max(abs(u[0] * dx + u[1] * dy), abs(-u[1] * dx + u[0] * dy))


def classify(poses, marks, rho):
    """Nearest mark of each square; returns (owner list, problems)."""
    mf = [(float(x), float(y)) for x, y in marks]
    owners = []; probs = []
    for k, (x, y, th) in enumerate(poses):
        d = sorted((own_norm((x, y), th, m), i) for i, m in enumerate(mf))
        if d[0][0] > float(rho) + 1e-12:
            probs.append('square %d has no mark in its core (nearest at %.4f)' % (k, d[0][0]))
        if d[1][0] - d[0][0] < 1e-9:
            print('   note: square %d is equidistant from marks %d and %d; the lower index is taken' % (k, d[0][1], d[1][1]))
        owners.append(d[0][1])
    if len(set(owners)) != len(owners):
        probs.append('two squares own the same mark')
    return owners, probs


def run_control(name, L, rho, marks, poses, levels):
    owners, probs = classify(poses, marks, rho)
    print('%s: board %s = %.6f, %d marks, %d squares' % (name, L, float(L), len(marks), len(poses)))
    if probs:
        print('   class not defined:', '; '.join(probs)); return False
    order = sorted(range(len(poses)), key=lambda k: owners[k])
    tiles = [owners[k] for k in order]; ctrl = [poses[k] for k in order]
    U = [i for i in range(len(marks)) if i not in tiles]
    print('   unassigned marks of the packing:', U)
    ok = True
    for (label, grid, maxnodes, pm) in levels:
        v2 = label.startswith('engine_v2')
        r = run_engine(L, rho, marks, tiles, tiles, K=len(grid) - 1, grid=grid, maxnodes=maxnodes, pairmode=pm, control=ctrl, timeout=3000,
                       engine='engine_v2' if v2 else None, probe=16 if v2 else 0, maxdepth=1500 if v2 else 80)
        c = r.get('control', {}); v = len(r.get('violations', []))
        good = r['result'] == 'UNDECIDED' and c.get('root_in') == '1' and c.get('violations') == '0'
        ok &= good
        print('   level %-28s result=%s nodes=%s control root_in=%s violations=%s  %s' % (label, r['result'], r.get('nodes'), c.get('root_in'), c.get('violations'), 'OK' if good else 'FAILED'), flush=True)
    return ok


def levels_default(extra):
    lv = [('adaptive(128,10,4) no split', angle_grid_adaptive(128, 10, 4), 1, 1),
          ('uniform 64 no split', angle_grid(64), 1, 1),
          ('uniform 128 no split', angle_grid(128), 1, 1),
          ('uniform 64, 60 nodes', angle_grid(64), 60, 1),
          ('uniform 32, bans+pair, 40 nodes', angle_grid(32), 40, 2),
          ('uniform 32, bans only, 40 nodes', angle_grid(32), 40, 0)]
    if extra:
        lv.append(('uniform 128, 40 nodes', angle_grid(128), 40, 1))
    if os.environ.get('C1_V2ONLY'):
        lv = [('engine_v2 probing, uniform 128, 600 nodes', angle_grid(128), 600, 1), ('engine_v2 probing, uniform 64, 3000 nodes', angle_grid(64), 3000, 1)]
    return lv


if __name__ == '__main__':
    which = sys.argv[1]; extra = len(sys.argv) > 2
    allok = True
    if which == 'A':
        L = Fr(5); rho = Fr(99999, 200000)
        marks = marks_n26_rows(L)
        for s in (Fr(1, 2), Fr(0), Fr(1), Fr(3, 10)):
            poses = [(i + 0.5, j + 0.5 + float(s), 0.0) for j in range(4) for i in range(5)]
            allok &= run_control('grid 4x5 shifted up by %s' % s, L, rho, marks, poses, levels_default(extra))
    elif which == 'B':
        rho = Fr(99999, 200000)
        # The 30 row marks lose the core property above L = 5.60, so the control uses denser staggered
        # mark sets; only the placement itself has to define a class (checked by classify()).
        Ls = sys.argv[2] if len(sys.argv) > 2 and '/' in sys.argv[2] else '56214/10000'
        L = Fr(Ls); done = 0
        for (nrow, ncol) in ((7, 6), (7, 7), (8, 7), (8, 8)):
            sx = (L - 1) / (ncol - 1); marks = []
            for r in range(nrow):
                y = Fr(3, 4) + r * (L - Fr(3, 2)) / (nrow - 1)
                xs = [Fr(1, 2) + j * sx for j in range(ncol)] if r % 2 == 0 else [Fr(1, 2) + sx / 2 + j * sx for j in range(ncol - 1)]
                marks += [(x, y) for x in xs]
            marks = sorted(marks, key=lambda p: (p[1], p[0]))
            for nm in ('seven_tilt', 'nine_tilt_sym', 'nine_tilt_split', 'nine_tilt_stack'):
                d = json.load(open(os.path.join(A1, 'coords_%s.json' % nm)))
                base = [(float(q['cx']), float(q['cy']), math.radians(float(q['angle_deg']))) for q in d['squares']]
                off = (float(L) - float(d['side'])) / 2
                poses = [(x + off, y + off, th) for (x, y, th) in base]
                owners, probs = classify(poses, marks, rho)
                if probs:
                    print('%s with %d x %d staggered marks: %s' % (nm, nrow, ncol, probs[0])); continue
                allok &= run_control('%s (centred) on board %s, %d staggered marks' % (nm, Ls, len(marks)), L, rho, marks, poses, levels_default(False)); done += 1
            if done >= 4:
                break
        if done == 0:
            allok = False
    if which == 'C':
        # Production mark set at the record side: master row set of agent c2 on the board 5.6214 (just above U).
        allok = True; rho = Fr(99999, 200000); L = Fr('56214/10000'); marks = marks_n26_master(L)
        for nm in ('seven_tilt', 'nine_tilt_sym', 'nine_tilt_split', 'nine_tilt_stack'):
            d = json.load(open(os.path.join(A1, 'coords_%s.json' % nm)))
            base = [(float(q['cx']), float(q['cy']), math.radians(float(q['angle_deg']))) for q in d['squares']]
            off = (float(L) - float(d['side'])) / 2
            for (label, dx) in (('centred', off), ('corner', 0.0)):
                poses = [(x + dx, y + dx, th) for (x, y, th) in base]
                allok &= run_control('%s (%s) on board %s, master row set' % (nm, label, L), L, rho, marks, poses, levels_default(True))
    print('CONTROLS', which, 'PASSED' if allok else 'NOT ALL PASSED')
