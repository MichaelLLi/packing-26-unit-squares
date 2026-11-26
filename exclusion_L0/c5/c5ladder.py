"""c5ladder.py -- ladder with grids refined on the survivors (agent c5).

Usage: python c5ladder.py OUT.jsonl "u1,u2,u3,u4" LADDER_JSON [--nocheck] [--name NAME] [--keep DIR]

LADDER_JSON is a list of levels.  A level is a level of c5run.py, except that its grid may be
  ["refine", factor, located_deg, pad, min_step_deg (optional: bins are not cut below this width)]
                                         the grid of the previous level, with every bin subdivided into `factor` parts where a
                                         located tile is live in the surviving root node of the previous level (c5lib.refine_grid).
                                         With "refine_on": "cand" in the level, the smallest stuck node of the previous level is
                                         used instead of its root node (CLIVE lines of engine_c5v3).
The explicit grid that was used is written into the record of each try, so the try can be repeated as a plain level
with grid ["explicit", Q, [...]].  The ladder stops at the first level whose certificate the exact checker accepts.
One line per class is appended to OUT.jsonl in the format of c1's prove.py (idx, U, closed, tries, level), plus the grids.
"""
import sys, json, os, tempfile, shutil, time
import c5lib

if __name__ == '__main__':
    outp, us, lads = sys.argv[1], sys.argv[2], sys.argv[3]
    ladder = json.load(open(lads[1:])) if lads.startswith('@') else json.loads(lads)
    def opt(name, default=None):
        return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default
    cfg, L, rho, marks, perms, cls = c5lib.load_config()
    if opt('--board'):                       # experiment on another board of the master family (marks shifted with the board)
        from fractions import Fraction as Fr
        import sqlib
        L = Fr(opt('--board')); marks = sqlib.marks_n26_master(L)
    U = tuple(sorted(int(x) for x in us.split(',')))
    idx = c5lib.class_index(cls, perms)[U]
    U = cls[idx][0]
    workdir = tempfile.mkdtemp(prefix='c5_', dir=os.environ.get('C5_TMP') or None)
    rec = dict(idx=idx, U=list(U), closed=False, tries=[], name=opt('--name', ''), orbit=cls[idx][1], board=opt('--board', '28107/5000'))
    grid_spec = None; live = None; t0 = time.time()
    # a level with "repeat": n is applied up to n times in a row (useful with a "refine" grid: refine, run, refine, run, ...)
    ladder = [dict(lev, _rep=k) for lev in ladder for k in range(int(lev.get('repeat', 1)))]
    for li, lev in enumerate(ladder):
        lev = dict(lev); lev.pop('repeat', None); lev.pop('_rep', None)
        if lev['grid'][0] == 'refine':
            if live is None:
                break
            g = lev['grid']
            lev['grid'] = c5lib.refine_grid(c5lib.make_grid(grid_spec), live, factor=g[1], located_deg=g[2], pad=g[3], min_step_deg=(g[4] if len(g) > 4 else 0.0))
            lev['refined_from'] = g
            if lev['grid'] == grid_spec or (grid_spec[0] == 'explicit' and lev['grid'][2] == grid_spec[2]):
                rec.setdefault('skipped', []).append(li)      # the refinement changed nothing: go to the next level
                continue
        grid_spec = lev['grid']
        t = c5lib.run_one(L, rho, marks, U, lev, workdir, check='--nocheck' not in sys.argv, keep=opt('--keep'), tag='_l%d' % li)
        live = t.get('clive') if (lev.get('refine_on') == 'cand' or (ladder[li + 1].get('refine_on') == 'cand' if li + 1 < len(ladder) else False)) else t.get('live')
        t['level'] = li; t['spec'] = lev
        if t.get('surv'):                    # summary of the stuck root node: box sizes of the tiles (median, tenth smallest) and total live bins
            bs = sorted(max(s[3][1] - s[3][0], s[3][3] - s[3][2]) for s in t['surv'])
            t['box_med'] = round(bs[len(bs) // 2], 5); t['box_10th'] = round(bs[min(9, len(bs) - 1)], 5); t['live_sum'] = sum(s[1] for s in t['surv'])
        if len(rec['tries']) >= 2:
            for key in ('surv', 'cand', 'live', 'clive'):
                rec['tries'][-2].pop(key, None)
            if not rec['tries'][-2].get('check'):
                rec['tries'][-2]['spec'] = dict(rec['tries'][-2]['spec'], grid=['omitted', rec['tries'][-2]['K']]) if rec['tries'][-2]['spec']['grid'][0] == 'explicit' else rec['tries'][-2]['spec']
        rec['tries'].append(t)
        print(json.dumps({k: v for k, v in t.items() if k not in ('surv', 'cand', 'spec', 'raw', 'live', 'clive')}), flush=True)
        if '--control' in sys.argv:          # control run on a class that holds a real packing: every level is run
            if t['result'] == 'EXCLUDED':
                rec['control_excluded'] = rec.get('control_excluded', []) + [li]
            continue
        if t['result'] == 'EXCLUDED' and (t.get('check') == 'ACCEPT'):
            rec['closed'] = True; rec['level'] = li
            break
        if t['result'] == 'EXCLUDED' and '--nocheck' in sys.argv:
            rec['excluded_unchecked'] = True; rec['level'] = li
            break
    rec['wall'] = round(time.time() - t0, 1)
    with open(outp, 'a') as f:
        f.write(json.dumps(rec) + '\n')
    shutil.rmtree(workdir, ignore_errors=True)
