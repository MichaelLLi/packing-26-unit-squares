"""classify.py -- Task A of agent c5: which classes of small side hold an arrangement that is not the known family.

For every class of g1's table with smallest side in (U + 1e-6, cap) the stored configuration (g1's library) is
 (1) compared with the known side-U family role by role (d1's census routine): family deviation, number of core roles
     whose centre or angle deviation exceeds 0.035, the largest centre and angle deviations;
 (2) tested for class conditions that are active: squares whose own mark is tied with another mark;
 (3) released: the class conditions are dropped and the side is minimised from the configuration by the unconstrained
     sequential-LP minimiser of agent a2 (f1's copy).  The side reached and its family deviation are recorded.
Verdict: 'forced family' if the released minimisation reaches side U (within 1e-6); 'competitor' if it stays above
U + 1e-4; 'unclear' otherwise.  Floating point throughout.
Usage: python classify.py out.json [cap] [which=different|all] [part j/n]
"""
import sys, os, json, math, pickle, csv
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'd1_lemma_review'))
sys.path.insert(0, os.path.join(HERE, '..', 'f1_endgame'))
sys.path.insert(0, os.path.join(HERE, '..', 'g1_class_search'))
import d1_census as DC
import survivor_min as SM
import g1lib as G1
import c5lib
from famdev import detail

U = c5lib.U_SIDE

def main():
    outp = sys.argv[1]; cap = float(sys.argv[2]) if len(sys.argv) > 2 else 5.66
    which = sys.argv[3] if len(sys.argv) > 3 else 'different'
    part = sys.argv[4] if len(sys.argv) > 4 else '1/1'
    pj, pn = (int(x) for x in part.split('/'))
    rows = list(csv.DictReader(open(os.path.join(HERE, '..', 'g1_class_search', 'class_table.csv'))))
    lib = G1.Library.load(os.path.join(HERE, '..', 'g1_class_search', 'final_library_converged.pkl'))
    cfg, L, rho, marks, perms, cls = c5lib.load_config()
    sel = [r for r in rows if U + 1e-6 < float(r['smallest_side']) < cap and (which == 'all' or r['arrangement'].startswith('different'))]
    sel.sort(key=lambda r: float(r['smallest_side']))
    sel = sel[pj - 1::pn]
    out = {}
    if os.path.exists(outp):
        out = json.load(open(outp))
    for r in sel:
        cid = int(r['class_id'])
        if str(cid) in out:
            continue
        if cid not in lib.best:
            continue
        S, P, src = lib.best[cid]
        P = np.array(P, dtype=float)
        val, name, arg, tp, dc, da = detail(P, S)
        sh = (S - float(L)) / 2
        mf = [(float(x) + sh, float(y) + sh) for x, y in marks]
        own = c5lib.owners_of([tuple(p) for p in P], mf)
        ties = [i for i, (m, d0, gap) in enumerate(own) if gap < 1e-6]
        core = [int(a) for a in arg]
        bad = [int(DC.ROLES[k]) for k in range(15) if max(dc[k], da[k]) > 0.035]
        try:
            viol0, S2, viol2, P2, it = SM.minimise(P.tolist(), S, 400)
            val2 = detail(P2, S2)[0]
        except Exception as e:
            S2, viol2, val2, P2 = float('nan'), float('nan'), float('nan'), None
        if S2 + 6 * viol2 < U - 1e-9:
            verdict = 'BELOW U (check)'
        elif abs(S2 - U) < 1e-6:
            verdict = 'forced family'
        elif S2 > U + 1e-4:
            verdict = 'competitor'
        else:
            verdict = 'unclear'
        tilt = sorted(round(abs(math.degrees(DC.fold(np.array([a]))[0])), 1) for a in P[:, 2] if abs(math.degrees(DC.fold(np.array([a]))[0])) > 2.0)
        out[str(cid)] = dict(U=[int(r['u%d' % k]) for k in (1, 2, 3, 4)], side=S, family_dev=float(val), sym=name, roles_off=bad,
                             max_centre_dev=float(dc.max()), max_angle_dev=float(da.max()), ties=ties, ties_in_core=[i for i in ties if i in core],
                             released_side=S2, released_viol=viol2, released_family_dev=float(val2), verdict=verdict, tilts=tilt,
                             released=P2.tolist() if P2 is not None else None)
        print(cid, out[str(cid)]['U'], '%.6f' % S, 'dev %.3f' % val, 'roles off', bad, 'ties', len(ties), '-> released %.6f (U%+.5f) viol %.1e dev %.3f' % (S2, S2 - U, viol2, val2), verdict, flush=True)
        json.dump(out, open(outp, 'w'))

if __name__ == '__main__':
    main()
