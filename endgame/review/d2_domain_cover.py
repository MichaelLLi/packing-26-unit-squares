"""d2_domain_cover.py -- a necessary condition on f1's leaf-domain files, tested from data.

A statement tree covers every family of its class.  A side-U packing of the class is such a
family and cannot lie in an exclusion leaf, so in every tree it must lie in the domain of at
least one containment leaf (all 26 tiles: centre inside the printed octagon, angle inside a
printed run of bins).  The program takes the side-U configurations of the search (a2_search)
in their 8 images, centred in the board, assigns marks by the smallest own norm (c1's SPEC.md
Section 1), keeps the images whose unassigned set is the class or its half-turn image (the
latter are turned by a half turn), and counts for each tree the packings that lie in no leaf.
Expected: none.  Floating point, tolerance 1e-7.

Usage: python d2_domain_cover.py [max configurations per tree, default all]"""
import os, sys, glob, json, math
from fractions import Fraction as Fr
import numpy as np
import d1_census as CEN
import d2_chk as C

TOL = 1e-7
F1 = C.F1
cfg = json.load(open(os.path.join(F1, 'cfg_n26master_56214_10000.json')))
L0 = float(Fr(cfg['L']))
RHO = float(Fr(cfg['rho']))
MARKS = np.array([[float(Fr(a)), float(Fr(b))] for a, b in cfg['marks']])


def assign(P):
    """P: (26,3) in the board.  Returns (mark index chosen by each square, largest own norm)"""
    c, s = np.cos(P[:, 2]), np.sin(P[:, 2])
    d = MARKS[None, :, :] - P[:, None, :2]                      # (26, 30, 2)
    a = np.abs(d[:, :, 0] * c[:, None] + d[:, :, 1] * s[:, None])
    b = np.abs(-d[:, :, 0] * s[:, None] + d[:, :, 1] * c[:, None])
    N = np.maximum(a, b)
    idx = N.argmin(axis=1)
    return idx, N[np.arange(26), idx].max()


def class_packings(unassigned):
    """all images of the side-U search configurations whose class is `unassigned`;
    returns array (n, 30, 3) indexed by mark (nan for unassigned marks)"""
    U = sorted(unassigned)
    Uh = sorted(29 - i for i in U)
    srch, counts = CEN.load_search()
    out = []
    nimg = 0
    for it in srch:
        S = it['side']
        for name, Q in CEN.symmetries(it['P'], S):
            Q = Q.copy()
            Q[:, :2] += (L0 - S) / 2.0
            Q[:, 2] = np.mod(Q[:, 2], math.pi / 2)
            idx, nmax = assign(Q)
            nimg += 1
            if len(set(idx.tolist())) != 26 or nmax > RHO + 1e-9:
                continue
            Un = sorted(set(range(30)) - set(idx.tolist()))
            if Un == Uh and Uh != U:
                Q[:, 0] = L0 - Q[:, 0]
                Q[:, 1] = L0 - Q[:, 1]
                idx, nmax = assign(Q)
                Un = sorted(set(range(30)) - set(idx.tolist()))
            if Un != U:
                continue
            arr = np.full((30, 3), np.nan)
            arr[idx] = Q
            out.append(arr)
    return np.array(out), nimg


def tree_arrays(path):
    problem, k, g, piece = C.parse_name(path)
    spec = C.load_spec(problem)
    leaves, final = C.parse_chk(path)
    tiles = spec['tiles']
    theta = np.array([2 * math.atan(float(t)) for t in spec['grid']])
    maxr = max(len(leaf[m][0]) for n, leaf in leaves for m in tiles)
    Qb = np.zeros((len(leaves), 26, 8))
    R = np.full((len(leaves), 26, maxr, 2), np.nan)
    for li, (n, leaf) in enumerate(leaves):
        for ti, m in enumerate(tiles):
            runs, q = leaf[m]
            Qb[li, ti] = [float(v) for v in q]
            for ri, (a0, a1) in enumerate(runs):
                R[li, ti, ri] = (theta[a0], theta[a1 + 1])
    return spec, k, g, piece, tiles, Qb, R


def count_uncovered(packs, tiles, Qb, R, batch=400):
    X = packs[:, tiles, 0]
    Y = packs[:, tiles, 1]
    TH = packs[:, tiles, 2]
    F = np.stack([X, -X, Y, -Y, X + Y, -X - Y, -X + Y, X - Y], axis=2)        # (n, 26, 8)
    nleaf = np.zeros(len(packs), dtype=int)
    for b0 in range(0, len(packs), batch):
        f = F[b0:b0 + batch]
        th = TH[b0:b0 + batch]
        pos = (f[:, None, :, :] <= Qb[None, :, :, :] + TOL).all(axis=3)        # (b, leaves, 26)
        with np.errstate(invalid='ignore'):
            ang = ((th[:, None, :, None] >= R[None, :, :, :, 0] - TOL) & (th[:, None, :, None] <= R[None, :, :, :, 1] + TOL)).any(axis=3)
        inside = (pos & ang).all(axis=2)                                       # (b, leaves)
        nleaf[b0:b0 + batch] = inside.sum(axis=1)
    return nleaf


def main():
    maxn = int(sys.argv[1]) if len(sys.argv) > 1 else None
    files = [f for f in sorted(glob.glob(os.path.join(F1, 'chk', '*.chk'))) if C.parse_chk(f)[0]]
    cache = {}
    rows = []
    rng = np.random.default_rng(1)
    for f in files:
        spec, k, g, piece, tiles, Qb, R = tree_arrays(f)
        key = tuple(spec['unassigned'])
        if key not in cache:
            packs, nimg = class_packings(spec['unassigned'])
            cache[key] = packs
            print('class %s: %d of %d images of side-U configurations' % (key, len(packs), nimg), flush=True)
        packs = cache[key]
        if maxn and len(packs) > maxn:
            packs = packs[rng.choice(len(packs), maxn, replace=False)]
        nleaf = count_uncovered(packs, tiles, Qb, R)
        row = dict(file=os.path.basename(f), class_=list(key), K=spec['K'], corner=C.CORNER_BY_INDEX[k], group=g, piece=piece,
                   leaves=int(Qb.shape[0]), packings=int(len(packs)), in_no_leaf=int((nleaf == 0).sum()),
                   in_one_leaf=int((nleaf == 1).sum()), in_several_leaves=int((nleaf > 1).sum()),
                   largest_number_of_leaves=int(nleaf.max()) if len(nleaf) else 0)
        rows.append(row)
        print(json.dumps(row), flush=True)
    json.dump(rows, open('domain_cover.json', 'w'), indent=1)


if __name__ == '__main__':
    main()
