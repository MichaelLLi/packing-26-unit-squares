"""run_hyp.py -- step (ii) with a native containment leaf (standard library only).

One search on the whole class (no initial restriction).  A node is closed
  - by exclusion: the propagation of c1's engine empties a tile (no family of squares exists in the node), or
  - by containment: the hypotheses (H1), (H2), (H3), (G) of Theorem 1 hold on the product of the tile domains of the
    node, for the pattern of the class (floating-point interval evaluation in engine_f1, function cornerHyp).
    Theorem 1 then gives container side >= U for every packing in the node.
A node that is neither is split on a tile of the first failing hypothesis (largest spread among x, y, angle), or by
c1's rule once those tiles are narrower than HSPLIT.  A node at the depth limit or below the size limit is OPEN; nodes
not reached within the budget are UNEXPLORED.  Each leaf carries the measure 2^-depth, so the measures of the four
kinds of leaves add up to 1.

Usage: python run_hyp.py spec.json out.jsonl [--maxnodes N] [--maxtime T] [--maxdepth D] [--hsplit H] [--wloose W]
       [--angw A] [--minspread M] [--restrict ids] [--tag TAG] [--nohyp]
--restrict id,id,...: impose the OUTSIDE of the listed constraints of the spec (for sub-problems).
"""
import json
import os
import sys
import time

import run_rounds as R


def opt(k, d):
    return type(d)(sys.argv[sys.argv.index(k) + 1]) if k in sys.argv else d


def hyp_lines(spec, maxdepth, hsplit, minspread, openprint=8, nohyp=False):
    roles = [0, 1, 3, 4, 6, 7, 9, 10, 12, 14, 15, 16, 18, 22, 24]
    tiles = spec['tiles']
    out = []
    if not nohyp:
        out.append('HYP %d %d %d %s' % (spec['h'][0], spec['h'][1], spec['h'][2], ' '.join(str(tiles.index(spec['role_mark'][str(r)])) for r in roles)))
    out.append('MAXDEPTH %d\nHSPLIT %.6g\nMINSPREAD %.6g\nOPENPRINT %d' % (maxdepth, hsplit, minspread, openprint))
    localr = opt('--localr', -1.0)
    if localr > 0:
        out.append('LOCALR %.6g' % localr)
    sel = opt('--sel', '')
    if sel:
        out.append('HYPSEL %s %s' % tuple(sel.split(',')))
    return out


def main():
    spec = json.load(open(sys.argv[1]))
    outp = sys.argv[2]
    maxnodes = opt('--maxnodes', 100000)
    maxtime = opt('--maxtime', 600.0)
    maxdepth = opt('--maxdepth', 80)
    hsplit = opt('--hsplit', 0.02)
    wloose = opt('--wloose', 1.0)
    angw = opt('--angw', 0.7)
    minspread = opt('--minspread', 2e-4)
    restrict = opt('--restrict', '')
    inside = opt('--inside', '')
    tag = opt('--tag', '')
    nohyp = '--nohyp' in sys.argv
    restr = [spec['constraints'][int(i)]['outside'] for i in restrict.split(',') if i] + [spec['constraints'][int(i)]['inside'] for i in inside.split(',') if i]
    # --bins tile:lo:hi[,tile:lo:hi...]: restrict the angle bins of tiles (several ranges of one tile form a union)
    binsopt = opt('--bins', '')
    if binsopt:
        restr.append(dict(BINS=[[int(x) for x in b.split(':')] for b in binsopt.split(',')]))
    extra = hyp_lines(spec, maxdepth, hsplit, minspread, opt('--openprint', 8), nohyp)
    r = R.run_engine(spec, restr, maxnodes, maxtime, wloose, angw, extra=extra)
    r.update(rec='hyp', tag=tag, unassigned=spec['unassigned'], spec=os.path.basename(sys.argv[1]), K=spec['K'], maxnodes=maxnodes, maxtime=maxtime, maxdepth=maxdepth,
             hsplit=hsplit, sel=opt('--sel', ''), localr=opt('--localr', -1.0), wloose=wloose, angw=angw, minspread=minspread, restrict=restrict, inside=inside, bins=opt('--bins', ''), nohyp=nohyp, when=time.strftime('%Y-%m-%d %H:%M:%S'))
    with open(outp, 'a') as f:
        f.write(json.dumps(r) + '\n')
    keys = ['result', 'nodes', 'exc', 'cont', 'open', 'unexp', 'mexc', 'mcont', 'mopen', 'munexp', 'depth', 'time', 'ctrl_n', 'ctrl_in', 'ctrl_viol', 'ctrl_contained', 'ctrl_openleaf', 'ctrl_unexplored',
            'hf1', 'hf2', 'hf3', 'hf4', 'hf5', 'hf6', 'hf7']
    print(tag, spec['unassigned'], ' '.join('%s=%s' % (k, r.get(k)) for k in keys), flush=True)
    if r['result'] == 'ERROR':
        print(r.get('raw'))


if __name__ == '__main__':
    main()
