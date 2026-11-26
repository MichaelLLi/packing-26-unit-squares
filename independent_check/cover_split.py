"""Cover condition of LEAF_SPEC.md Section 7 for the split trees listed in a cover file of f1 (my own check).

Usage: python cover_split.py COVER.json OUT.json [--certified RECORDS_GLOB ...] [--K 270]

Model.  A family of squares determines, for every tile, a bin that contains its reduced angle and the centre of the
square.  A restriction RBINS of a tile is satisfied if that bin is kept (LEAF_SPEC.md Section 5: a breakpoint angle
satisfies the restriction of either neighbour, so one bin per square suffices).  A half-plane constraint c has the
closed sets In(c): A x + B y <= C and Out(c): A x + B y >= C; a centre lies in In(c) or in Out(c).
An ATOM is a choice of one bin for every tile that occurs in a BINS restriction and of one side (In or Out) for every
half-plane constraint.  Every family realises at least one atom, and a family that realises an atom satisfies every
piece that the atom satisfies.  Hence the pieces of a tree cover every family if every atom satisfies at least one
piece.  (Atoms that no family realises are tested as well, so the test is sufficient, not necessary.)
Checked first: for a BINS constraint, the inside and outside bins together are all K bins; for a HALF constraint,
the outside form is the exact negation (-A, -B, -C) of the inside form.
With --certified, a piece counts only if my records hold an accepted certificate (e1check2 ACCEPT) of the same tree
whose header restrictions are exactly the restrictions that the cover file gives for the piece; the H leaves of that
certificate must still be verified by the leaf verifier on chk_e1.
"""
import sys, json, glob, itertools, collections, os
from fractions import Fraction as Fr

args = sys.argv[1:]
cov = json.load(open(args[0])); outp = args[1]
K = int(args[args.index('--K') + 1]) if '--K' in args else cov.get('K', 270)
cert_globs = []
if '--certified' in args:
    k = args.index('--certified') + 1
    while k < len(args) and not args[k].startswith('--'):
        cert_globs.append(args[k]); k += 1
C = {int(k): v for k, v in cov['constraints'].items()}
problems = []


def bins_of(spec):
    s = collections.defaultdict(set)
    for t, lo, hi in spec.get('BINS', []):
        if not (0 <= lo <= hi < K):
            problems.append('bad bin range %s' % [t, lo, hi])
        s[t] |= set(range(lo, hi + 1))
    return s


kind = {}
for cid, c in sorted(C.items()):
    i, o = c['inside'], c['outside']
    if 'BINS' in i:
        bi, bo = bins_of(i), bins_of(o)
        if set(bi) != set(bo) or len(bi) != 1 or 'HALF' in i or 'HALF' in o:
            problems.append('constraint %d: unexpected form' % cid); continue
        t = list(bi)[0]
        if bi[t] | bo[t] != set(range(K)):
            problems.append('constraint %d: inside and outside bins do not cover all bins' % cid)
        kind[cid] = ('BINS', t, bi[t], bo[t])
    else:
        hi_, ho = i['HALF'], o['HALF']
        if len(hi_) != 1 or len(ho) != 1 or 'BINS' in o:
            problems.append('constraint %d: unexpected form' % cid); continue
        (t1, A1, B1, c1), (t2, A2, B2, c2) = hi_[0], ho[0]
        if not (t1 == t2 and Fr(A2) == -Fr(A1) and Fr(B2) == -Fr(B1) and Fr(c2) == -Fr(c1) and (A1, B1) != (0, 0)):
            problems.append('constraint %d: outside is not the negation of inside' % cid)
        if Fr(c1) * 1024 != int(Fr(c1) * 1024) or Fr(A1) != int(A1) or Fr(B1) != int(B1):
            problems.append('constraint %d: coefficients are not integers over 1024' % cid)
        kind[cid] = ('HALF', t1, (int(A1), int(B1), int(Fr(c1) * 1024)))


def header_lines(piece):
    """restriction lines that the cover file implies for a piece, as a sorted list (my own translation)"""
    out = []
    for cid, form in [(c, 'outside') for c in piece['violated']] + [(c, 'inside') for c in piece['inside']]:
        spec = C[cid][form]
        for (t, A, B, c) in spec.get('HALF', []):
            out.append('RHALF %d %d %d %d' % (t, int(A), int(B), int(Fr(c) * 1024)))
        for (t, lo, hi) in spec.get('BINS', []):
            out.append('RBINS %d %d %d' % (t, lo, hi))
    if piece.get('bins'):
        out.append('RBINS %d %d %d' % tuple(piece['bins']))
    return sorted(out)


certified = {}
for g in cert_globs:
    for f in sorted(glob.glob(g)):
        for ln in open(f, errors='replace'):
            try:
                r = json.loads(ln)
            except Exception:
                continue
            if r.get('rec') == 'e1_gen_f1' and r.get('verdict') == 'ACCEPT' and r.get('unassigned') == cov['class_unassigned']:
                certified[(r['sel'], r.get('piece') or '')] = sorted(r.get('header_restrictions', []))
replaced = set(cov['replaced'])
res = dict(problems=problems, trees={})
for tree in sorted(set(p['tree'] for p in cov['pieces'])):
    pieces = [p for p in cov['pieces'] if p['tree'] == tree and p['piece'] not in replaced]
    allp = [p for p in cov['pieces'] if p['tree'] == tree]
    cids = sorted(set(c for p in allp for c in p['inside'] + p['violated']))
    bin_tiles = sorted(set(kind[c][1] for c in cids if kind[c][0] == 'BINS') | set(p['bins'][0] for p in allp if p.get('bins')))
    halfs = [c for c in cids if kind[c][0] == 'HALF']
    # per piece: allowed bins per tile, required side per half-plane constraint
    def compile_piece(p):
        # header semantics (LEAF_SPEC.md Section 5): the RBINS lines of one tile give the UNION of their ranges;
        # a tile without RBINS lines keeps all bins; every RHALF line is imposed.
        kept = {}; side = {}
        for c in p['inside']:
            if kind[c][0] == 'BINS': kept.setdefault(kind[c][1], set()).update(kind[c][2])
            else: side[c] = 'in'
        for c in p['violated']:
            if kind[c][0] == 'BINS': kept.setdefault(kind[c][1], set()).update(kind[c][3])
            else: side[c] = 'out'
        if p.get('bins'):
            t, lo, hi = p['bins']; kept.setdefault(t, set()).update(range(lo, hi + 1))
        allow = {t: (kept[t] if t in kept else set(range(K))) for t in bin_tiles}
        return allow, side
    def uncovered(plist):
        comp = [compile_piece(p) for p in plist]; bad = 0; first = None
        for sides in itertools.product(('in', 'out'), repeat=len(halfs)):
            sd = dict(zip(halfs, sides))
            ok = [(allow, p) for (allow, side), p in zip(comp, plist) if all(sd[c] == s for c, s in side.items())]
            # atoms over the bins of the bin tiles: count the tuples of bins that no piece allows
            if len(bin_tiles) == 0:
                if not ok: bad += 1; first = first or (sd, ())
                continue
            # inclusion over the product space: enumerate the first tile, then the others
            t0 = bin_tiles[0]; rest = bin_tiles[1:]
            for a0 in range(K):
                ok0 = [allow for allow, p in ok if a0 in allow[t0]]
                if not rest:
                    if not ok0: bad += 1; first = first or (sd, (a0,))
                    continue
                for combo in itertools.product(range(K), repeat=len(rest)):
                    if not any(all(combo[k] in allow[t] for k, t in enumerate(rest)) for allow in ok0):
                        bad += 1; first = first or (sd, (a0,) + combo)
        return bad, first
    natoms = (2 ** len(halfs)) * (K ** len(bin_tiles))
    bad_all, first_all = uncovered(pieces)
    entry = dict(pieces_listed=len(allp), pieces_replaced=len(allp) - len(pieces), pieces_in_the_cover=len(pieces), half_plane_constraints=len(halfs), tiles_with_bin_restrictions=bin_tiles,
                 atoms=natoms, atoms_not_covered_by_the_listed_pieces=bad_all, first_uncovered=str(first_all) if first_all else None)
    if cert_globs:
        have = []; missing = []; mismatch = []
        for p in pieces:
            key = (tree, p['piece'])
            if key not in certified: missing.append(p['piece'])
            elif certified[key] != header_lines(p): mismatch.append(p['piece'])
            else: have.append(p)
        bad_c, first_c = uncovered(have)
        entry.update(pieces_with_my_accepted_certificate_and_equal_restrictions=len(have), pieces_without_my_accepted_certificate=missing, pieces_whose_header_differs_from_the_cover_file=mismatch,
                     atoms_not_covered_by_my_certified_pieces=bad_c, first_uncovered_certified=str(first_c) if first_c else None)
    res['trees'][tree] = entry
json.dump(res, open(outp, 'w'), indent=1)
print(json.dumps(res, indent=1)[:6000])
