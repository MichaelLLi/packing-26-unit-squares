"""d2_chk.py -- run the leaf verifier d2_leaf on the leaf-domain files of agent f1.

Inputs read (data only; none of f1's programs is read or run):
  f1_endgame/chk/<problem>_sel<k>_<g>[_<piece>].chk   leaf domains (LEAF_SPEC.md Section 6)
  f1_endgame/specs/<problem>.json                      L_exact, grid, h, role_mark, tiles

For every HLEAF block the statement (corner k, group g) is verified on the product, over
the roles of the statement, of
     octagon {x, y, x+y, y-x within the printed ranges}  x  union of the printed bin runs.
This set contains f1's leaf set D_i (the union over bins of polygon x bin) and is contained
in the set that f1's own verifier uses (independent ranges of X, Y, U, V and the hull of
the bins).

Usage: python d2_chk.py [file.chk ...]     (default: all files in f1_endgame/chk)
       options: --pattern-swap ROLE1,ROLE2   exchange the marks of two roles (control)
                --h sw,fx,fy                 override the board symmetry (control)
                --inflate E                  enlarge every octagon by E in all 8 directions (control)
                --bins-extra N               add N bins at both ends of every run (control)
                --tag NAME                   suffix of the output files
"""
import sys
import os
import re
import json
import glob
import time
import math
from fractions import Fraction as Fr

import d1_geom as G
import d2_leaf as V

F1 = r'D:\square_packing\sq26\f1_endgame'
CORNER_BY_INDEX = ['SW', 'SE', 'NW', 'NE']
_spec_cache = {}


def load_spec(problem):
    if problem not in _spec_cache:
        with open(os.path.join(F1, 'specs', problem + '.json')) as fh:
            d = json.load(fh)
        grid = [Fr(p, q) for p, q in d['grid']]
        assert len(grid) == d['K'] + 1 and grid[0] == 0 and grid[-1] == 1
        assert all(grid[j] < grid[j + 1] for j in range(len(grid) - 1))
        _spec_cache[problem] = dict(L0=Fr(d['L_exact']), grid=grid, K=d['K'], h=d['h'],
                                    role_mark={int(k): int(v) for k, v in d['role_mark'].items()},
                                    tiles=d['tiles'], unassigned=d['unassigned'])
    return _spec_cache[problem]


def parse_name(path):
    base = os.path.basename(path)[:-4]
    m = re.match(r'^(.*)_sel(\d)_(\d)(?:_(.*))?$', base)
    if not m:
        raise ValueError('cannot parse ' + base)
    return m.group(1), int(m.group(2)), int(m.group(3)), m.group(4) or ''


def parse_chk(path):
    """list of leaves; each leaf: dict mark -> (runs [(a0, a1)], q or None); and the final line"""
    leaves = []
    final = ''
    cur = None
    with open(path) as fh:
        for line in fh:
            t = line.split()
            if not t:
                continue
            if t[0] == 'HLEAF':
                cur = {}
                leaves.append((int(t[1]), cur))
            elif t[0] == 'HT':
                mark = int(t[2])
                assert t[3] == 'bins'
                runs = []
                k = 4
                while k < len(t) and t[k] != 'r':
                    a, b = t[k].split('-')
                    runs.append((int(a), int(b)))
                    k += 1
                q = None
                if k < len(t) and t[k] == 'r':
                    q = [Fr(v) for v in t[k + 1:k + 9]]
                    assert len(q) == 8
                cur[mark] = (runs, q)
            elif t[0] in ('ACCEPT', 'REJECT'):
                final = line.strip()
    return leaves, final


def below_quarter(t):
    """2 arctan(t) < pi/4  <=>  t < sqrt2 - 1  <=>  (t + 1)^2 < 2   (t >= 0)"""
    return (t + 1) ** 2 < 2


def above_quarter(t):
    return (t + 1) ** 2 > 2


def dev_intervals(role, runs, grid, extra=0):
    """deviation intervals of a role in board coordinates (LEAF_SPEC.md Section 2).
    Returns (list, error)."""
    K = len(grid) - 1
    out = []
    tilted = role in G.TILTED
    for (a0, a1) in runs:
        a0 = max(0, a0 - extra)
        a1 = min(K - 1, a1 + extra)
        lo, hi = grid[a0], grid[a1 + 1]
        if tilted:
            if lo == 0 or hi == 1:
                return None, 'tilted role with a bin at deviation -pi/4 or pi/4'
            out.append((V.AEnd('t', lo, 2), V.AEnd('t', hi, 2)))
        else:
            if below_quarter(hi):
                out.append((V.AEnd('t', lo, 0), V.AEnd('t', hi, 0)))
            elif above_quarter(lo):
                out.append((V.AEnd('t', lo, 1), V.AEnd('t', hi, 1)))
            else:
                return None, 'axis-parallel role with a bin run that contains pi/4'
    return out, ''


def leaf_domains(spec, leaf, corner, group, role_mark=None, inflate=None, bins_extra=0):
    R = V.ROLE_OF[corner]
    roles = [R['B'], R['T'], 15] if group == 1 else [R['A'], R['B']] + ([R['C']] if R['C'] is not None else [])
    rm = role_mark or spec['role_mark']
    doms = {}
    for r in roles:
        mark = rm[r]
        if mark not in leaf:
            return None, 'mark %d of role %d is not a tile of the leaf' % (mark, r)
        runs, q = leaf[mark]
        if q is None or not runs:
            return None, 'empty tile %d' % mark
        if inflate:
            q = [v + inflate for v in q[:4]] + [v + 2 * inflate for v in q[4:]]
        verts = V.octagon(q)
        if len(verts) < 1:
            return None, 'empty octagon for mark %d' % mark
        devs, err = dev_intervals(r, runs, spec['grid'], bins_extra)
        if devs is None:
            return None, err + ' (role %d, mark %d)' % (r, mark)
        doms[r] = V.TileDom(verts, devs)
    return doms, ''


def run_file(path, opts):
    problem, k, g, piece = parse_name(path)
    spec = load_spec(problem)
    corner = CORNER_BY_INDEX[k]
    h = opts.get('h') or spec['h']
    pat = V.Pattern(h[0], h[1], h[2], spec['L0'])
    rm = dict(spec['role_mark'])
    if opts.get('swap'):
        r1, r2 = opts['swap']
        rm[r1], rm[r2] = rm[r2], rm[r1]
    leaves, final = parse_chk(path)
    rows = []
    t0 = time.time()
    for n, leaf in leaves:
        doms, err = leaf_domains(spec, leaf, corner, g, rm, opts.get('inflate'), opts.get('bins_extra', 0))
        if doms is None:
            rows.append(dict(leaf=n, ok=False, margin=None, binding=None, nodes=0, reason=err))
            continue
        res = V.verify_statement(pat, doms, corner, g, max_nodes=opts.get('max_nodes', 600), tighten=opts.get('tighten', 400))
        res['leaf'] = n
        rows.append(res)
    nver = sum(r['ok'] for r in rows)
    margins = [r['margin'] for r in rows if r['ok']]
    summ = dict(file=os.path.basename(path), problem=problem, unassigned=spec['unassigned'], K=spec['K'],
                corner=corner, group=g, piece=piece, h=h, leaves=len(rows), verified=nver,
                not_verified=len(rows) - nver, smallest_margin=min(margins) if margins else None,
                binding=min((r for r in rows if r['ok']), key=lambda r: r['margin'])['binding'] if margins else None,
                median_margin=sorted(margins)[len(margins) // 2] if margins else None,
                nodes=sum(r['nodes'] for r in rows), seconds=round(time.time() - t0, 1),
                f1_checker_line=final.split(' ')[0] if final else 'missing',
                f1_hleaves=int(re.search(r'hleaves=(\d+)', final).group(1)) if 'hleaves=' in final else None,
                failures=[dict(leaf=r['leaf'], reason=r['reason'][:300]) for r in rows if not r['ok']][:20])
    return summ, rows


def main():
    argv = sys.argv[1:]
    opts = {}
    files = []
    tag = ''
    k = 0
    while k < len(argv):
        a = argv[k]
        if a == '--pattern-swap':
            opts['swap'] = tuple(int(v) for v in argv[k + 1].split(',')); k += 2
        elif a == '--h':
            opts['h'] = [int(v) for v in argv[k + 1].split(',')]; k += 2
        elif a == '--inflate':
            opts['inflate'] = Fr(argv[k + 1]); k += 2
        elif a == '--bins-extra':
            opts['bins_extra'] = int(argv[k + 1]); k += 2
        elif a == '--tag':
            tag = '_' + argv[k + 1]; k += 2
        elif a == '--tighten':
            opts['tighten'] = int(argv[k + 1]); k += 2
        elif a == '--max-nodes':
            opts['max_nodes'] = int(argv[k + 1]); k += 2
        else:
            files.append(a); k += 1
    if not files:
        files = sorted(glob.glob(os.path.join(F1, 'chk', '*.chk')))
    allsum = []
    for f in files:
        try:
            summ, rows = run_file(f, opts)
        except Exception as e:      # a file that f1 is still writing, or an unknown problem
            summ = dict(file=os.path.basename(f), error=repr(e)[:200])
            rows = []
        allsum.append(summ)
        print(json.dumps({kk: vv for kk, vv in summ.items() if kk != 'failures'}), flush=True)
        for fl in summ.get('failures', []):
            print('    NOT VERIFIED leaf %d: %s' % (fl['leaf'], fl['reason']), flush=True)
        with open('leaves_%s%s.json' % (os.path.basename(f)[:-4], tag), 'w') as fh:
            json.dump([{kk: vv for kk, vv in r.items()} for r in rows], fh)
    with open('chk_summary%s.json' % tag, 'w') as fh:
        json.dump(allsum, fh, indent=1)


if __name__ == '__main__':
    main()
