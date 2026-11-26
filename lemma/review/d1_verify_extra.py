"""d1_verify_extra.py -- controls and one extension, with the verifier d1_verify_arb.

  control_reference_0.037 : catalogue position with rho = delta = 0.037 (just outside the
        verified 0.036).  The verifier must NOT certify it; it should exhibit a pose at
        which a hypothesis fails.
  control_family_0.037    : T_fam with rho = delta = 0.037 and the author's mu.
  family_ext              : corner slides [0, 0.33], column slides [0, 0.63], arm slides
        [0, 0.24], rho = delta = 0.035, mu = 29/200.  These slide ranges contain every
        slide found in the census (largest corner slide 0.3187, largest arm slide 0.2258).
  wide_ext                : corner [-0.05, 0.63], column [-0.05, 0.70], arm [-0.05, 0.60],
        rho = delta = 0.02, mu = 1/10 (corner slides up to the geometric limit U - 5).
"""
import json
import sys
from fractions import Fraction as Fr
import d1_verify_arb as V

def iso(x):
    return {k: Fr(x) for k in 'ABCTZ'}

INST = [
    dict(name='control_reference_0.037', rho=iso('37/1000'), delta=iso('37/1000'), mu=Fr(3, 20),
         slides=dict(A=(Fr(0), Fr(0)), C=(Fr(0), Fr(0)), T=(Fr(0), Fr(0))), nA=16, nC=32, nT=16),
    dict(name='control_family_0.037', rho=iso('37/1000'), delta=iso('37/1000'), mu=Fr(29, 200),
         slides=dict(A=(Fr(0), Fr(3, 10)), C=(Fr(0), Fr(63, 100)), T=(Fr(0), Fr(21, 100))), nA=16, nC=32, nT=16),
    dict(name='family_ext', rho=iso('7/200'), delta=iso('7/200'), mu=Fr(29, 200),
         slides=dict(A=(Fr(0), Fr(33, 100)), C=(Fr(0), Fr(63, 100)), T=(Fr(0), Fr(24, 100))), nA=16, nC=32, nT=16),
    dict(name='wide_ext', rho=iso('1/50'), delta=iso('1/50'), mu=Fr(1, 10),
         slides=dict(A=(Fr(-1, 20), Fr(63, 100)), C=(Fr(-1, 20), Fr(7, 10)), T=(Fr(-1, 20), Fr(3, 5))), nA=16, nC=32, nT=16),
]

if __name__ == '__main__':
    only = sys.argv[1] if len(sys.argv) > 1 else None
    out = {}
    lines = []
    for inst in INST:
        if only and inst['name'] != only:
            continue
        with open('verify_arb_detail_extra_%s.txt' % inst['name'], 'w') as log:
            res = V.verify_instance(inst, mode='author', log=log)
        summ = V.summarise(res)
        out[inst['name']] = summ
        ok = all(v['LB'] > 0 for v in summ.values())
        refuted = [c for c, v in summ.items() if v['UB'] < 0]
        lines.append('instance %s: %s' % (inst['name'], 'VERIFIED' if ok else ('REFUTED (explicit failing pose) in classes %s' % refuted if refuted else 'NOT VERIFIED')))
        for cls in sorted(summ):
            v = summ[cls]
            lines.append('   %-10s min LB=%+.6e  min UB=%+.6e  corner=%s %s' % (cls, v['LB'], v['UB'], v['corner'], v['extra']))
            if v['UB'] < 0:
                lines.append('      failing pose (offsets x*, y*, angle deviations d*, slides t*): %s' % json.dumps(v['point']))
        print('\n'.join(lines[-40:]), flush=True)
    with open('verify_arb_extra_summary.txt', 'a') as fh:
        fh.write('\n'.join(lines) + '\n')
    with open('verify_arb_extra_%s.json' % (only or 'all'), 'w') as fh:
        json.dump(out, fh, indent=1)
