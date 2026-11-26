"""d2_test_regions.py -- test of the leaf verifier on product boxes where the answer is known
from my review of Theorem 2: the box of half-width r around the catalogue position (all
centre coordinates and angles) satisfies all hypotheses for r = 0.036 and violates (H1a),
(H1b) at explicit poses for r = 0.037.  Also boxes around slide-family points."""
import sys, time, json
from fractions import Fraction as Fr
import d1_geom as G
import d2_leaf as V

def cat_rational(i, t=Fr(0)):
    """rational point within 1e-15 of the catalogue centre of role i slid by t"""
    (ax, bx), (ay, by) = G.CAT_EXACT[i]
    s2 = Fr(14142135623730950488, 10 ** 19)          # sqrt2 to 1e-19
    x = ax + bx * s2
    y = ay + by * s2
    if i in G.SLIDE_AXIS:
        x += t * G.SLIDE_AXIS[i][0]; y += t * G.SLIDE_AXIS[i][1]
    elif i in G.SLIDE_DIAG:
        x += t * G.SLIDE_DIAG[i][0] / s2; y += t * G.SLIDE_DIAG[i][1] / s2
    return x, y

def box_domains(r, slides=None, split_zero=True, extra=Fr(1, 10 ** 12)):
    doms = {}
    r = Fr(r)
    for i in G.CORE:
        t = Fr(slides.get(i, 0)) if slides else Fr(0)
        x, y = cat_rational(i, t)
        e = r + extra
        if split_zero:
            devs = [(V.AEnd('rad', -r), V.AEnd('rad', 0)), (V.AEnd('rad', 0), V.AEnd('rad', r))]
        else:
            devs = [(V.AEnd('rad', -r), V.AEnd('rad', r))]
        doms[i] = V.TileDom(V.rect(x - e, x + e, y - e, y + e), devs)
    return doms

def run(r, slides=None, label='', max_nodes=3000):
    pat = V.Pattern(0, 0, 0, Fr(28107, 5000))
    doms = box_domains(r, slides)
    out = []
    for corner in G.CORNER_ORDER:
        for group in (1, 2):
            t0 = time.time()
            res = V.verify_statement(pat, doms, corner, group, max_nodes=max_nodes)
            out.append(dict(label=label, r=float(r), corner=corner, group=group, ok=res['ok'], margin=res['margin'],
                            binding=res['binding'], nodes=res['nodes'], seconds=round(time.time() - t0, 2),
                            reason=res['reason'][:160]))
            print(json.dumps(out[-1]), flush=True)
    return out

if __name__ == '__main__':
    allout = []
    allout += run(Fr(36, 1000), label='catalogue box 0.036 (verified in my first review)')
    allout += run(Fr(37, 1000), label='catalogue box 0.037 (refuted in my first review)', max_nodes=600)
    sl = {0: Fr(3, 10), 3: Fr(3, 10), 6: 0, 9: Fr(1, 10), 22: Fr(63, 100), 24: Fr(63, 100), 12: Fr(21, 100), 16: 0, 14: Fr(1, 10), 18: Fr(21, 100)}
    allout += run(Fr(35, 1000), slides=sl, label='family point with extreme slides, box 0.035')
    json.dump(allout, open('test_regions.json', 'w'), indent=1)
