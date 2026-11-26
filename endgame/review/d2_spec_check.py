"""d2_spec_check.py -- do the formulas of LEAF_SPEC.md Sections 2 and 3 (frames by the signs
sigma_x, sigma_y, eps; statements (k,1) and (k,2) in board coordinates) express the hypotheses
of Theorem 1 of LEMMA.md after the board symmetry h?

For random board poses, all 8 symmetries h and the 4 corners, the quantities of the
specification, coded here from its text, are compared with d1_thm1_check.corner_check applied
to the catalogue poses h(pose) (my code of the first review, written from LEMMA.md).  This
tests the specification, not f1's programs."""
import math, random, json
import d1_geom as G, d1_thm1_check as T
from d2_controls import apply_h

L0 = 5.6214
SQ2 = math.sqrt(2.0)
rng = random.Random(7)

def spec_quantities(h, k, board):
    """board: role -> (x, y, theta) with theta in [0, pi/2].  Returns the quantities of Section 3."""
    sw, fx, fy = h
    sx, sy = [(1, 1), (-1, 1), (1, -1), (-1, -1)][k]
    sigx = sx * (-1) ** fx
    sigy = sy * (-1) ** fy
    eps = sx * sy * (-1) ** (sw + fx + fy)
    corner = G.CORNER_ORDER[k]
    cd = G.CORNERS[corner]
    def frame(role):
        x, y, th = board[role]
        a, b = (y, x) if sw else (x, y)
        X, Y = sigx * a, sigy * b
        if role in G.TILTED:
            dev = th - math.pi / 4
        else:
            dev = th if th < math.pi / 4 else th - math.pi / 2
        return X, Y, (X + Y) / SQ2, (-X + Y) / SQ2, eps * dev
    bX, bY, bU, bV, beta = frame(cd['B'])
    aX, aY, _, _, betaA = frame(cd['A'])
    _, _, tU, tV, psi = frame(cd['T'])
    _, _, zU, zV, phi = frame(15)
    pU = bU + math.cos(beta) / SQ2
    pV = bV + math.sin(beta) / SQ2
    out = {}
    out['H1a_lo'] = pV - zV
    out['H1a_up'] = (math.cos(phi) - abs(math.sin(phi))) / 2 - (pV - zV)
    out['H1b'] = (math.cos(psi) - abs(math.sin(psi))) / 2 - abs(pV - tV)
    qT = (tU - pU) * math.cos(psi) + (tV - pV) * math.sin(psi)
    qZ = (zU - pU) * math.cos(phi) + (zV - pV) * math.sin(phi)
    out['H1c_lo'] = qT / math.cos(psi)
    out['H1c_ord'] = (qZ * math.cos(psi) - qT * math.cos(phi)) / (math.cos(psi) * math.cos(phi))
    gam = beta - betaA
    d = (bX - aX) * math.cos(beta) + (bY - aY) * math.sin(beta)
    w = (math.cos(gam) - abs(math.sin(gam))) / 2
    Mb = -(bX - aX) * math.sin(betaA) + (bY - aY) * math.cos(betaA)
    s_lo, s_hi = max(0.0, d + 0.5 - w), min(1.0, d + 0.5 + w)
    sn = math.sin(gam)
    if sn > 0: s_hi = min(s_hi, 0.5 + Mb / sn)
    elif sn < 0: s_lo = max(s_lo, 0.5 + Mb / sn)
    out['s_lo'], out['s_hi'] = s_lo, s_hi
    if cd['C'] is not None:
        cX, cY, _, _, betaC = frame(cd['C'])
        gp = beta - betaC
        dp = -(bX - cX) * math.sin(beta) + (bY - cY) * math.cos(beta)
        wp = (math.cos(gp) - abs(math.sin(gp))) / 2
        Mc = (bX - cX) * math.cos(betaC) + (bY - cY) * math.sin(betaC)
        sp_lo, sp_hi = max(0.0, dp + 0.5 - wp), min(1.0, dp + 0.5 + wp)
        snp = math.sin(gp)
        if snp > 0: sp_lo = max(sp_lo, 0.5 - Mc / snp)
        elif snp < 0: sp_hi = min(sp_hi, 0.5 - Mc / snp)
        out['sp_lo'], out['sp_hi'] = sp_lo, sp_hi
    out['beta'] = beta
    return out

maxdiff = 0.0
n = 0
worst = None
for trial in range(4000):
    h = (rng.randint(0, 1), rng.randint(0, 1), rng.randint(0, 1))
    # catalogue-like configuration, perturbed, then moved to the board by the inverse of h
    cat = {}
    for i in G.CORE:
        c0 = G.cat_float(i)
        dev = rng.uniform(-0.25, 0.25)
        cat[i] = (c0[0] + rng.uniform(-0.25, 0.25), c0[1] + rng.uniform(-0.25, 0.25), G.cat_angle_float(i) + dev)
    # inverse of h: undo fy, then fx, then sw
    board = {}
    for i, (x, y, th) in cat.items():
        if h[2]: y, th = L0 - y, -th
        if h[1]: x, th = L0 - x, -th
        if h[0]: x, y, th = y, x, math.pi / 2 - th
        board[i] = (x, y, th % (math.pi / 2))
    cfg = {i: apply_h(h, L0, *board[i]) for i in G.CORE}
    for k, corner in enumerate(G.CORNER_ORDER):
        cc = T.corner_check(corner, cfg, L0, L0)
        sq = spec_quantities(h, k, board)
        pairs = [(sq[key], cc['margins'][key]) for key in ('H1a_lo', 'H1a_up', 'H1b', 'H1c_lo', 'H1c_ord')]
        pairs += [(sq['s_lo'], cc['s_range'][0]), (sq['s_hi'], cc['s_range'][1]), (sq['beta'], cc['beta'])]
        if 'sp_lo' in sq:
            pairs += [(sq['sp_lo'], cc['sp_range'][0]), (sq['sp_hi'], cc['sp_range'][1])]
        for a, b in pairs:
            n += 1
            dd = abs(a - b)
            if dd > maxdiff:
                maxdiff = dd; worst = (h, corner, a, b)
res = dict(configurations=4000, comparisons=n, largest_difference=maxdiff, worst=str(worst))
print(json.dumps(res))
json.dump(res, open('spec_check.json', 'w'), indent=1)
