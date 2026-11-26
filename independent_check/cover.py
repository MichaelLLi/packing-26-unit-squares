"""Cover check on my own verdict records (written without c1's class list or symmetry code).

Usage: python cover.py CFG.json my_records_glob ... [--c1 c1_records_glob ...]

1. The symmetries of the board [0, L]^2 are the eight maps p -> c + g (p - c), c = (L/2, L/2), g in the dihedral
   group of the square (as 2x2 signed permutation matrices).  A symmetry counts if it maps the mark set onto itself.
2. Every k-subset of the marks (k = marks - n) is enumerated.  A subset is covered if it is the image under a
   counted symmetry of the unassigned set U of a record with verdict ACCEPT, sha-independent, whose USED set is
   disjoint from U and whose U has k elements.
3. The board is complete if every subset is covered.
With --c1 the verdicts recorded by c1 are compared class by class.
"""
import sys, json, glob, itertools, collections
from fractions import Fraction as Fr


def symmetries(marks, L):
    c = L / 2; idx = {p: i for i, p in enumerate(marks)}; perms = []
    mats = []
    for a, b, cc, d in ((1, 0, 0, 1), (0, 1, 1, 0)):
        for s1 in (1, -1):
            for s2 in (1, -1):
                mats.append((a * s1, b * s1, cc * s2, d * s2))
    assert len(set(mats)) == 8
    for (a, b, cc, d) in mats:
        img = []
        for (x, y) in marks:
            dx, dy = x - c, y - c
            q = (c + a * dx + b * dy, c + cc * dx + d * dy)
            img.append(idx.get(q))
        if None not in img:
            assert sorted(img) == list(range(len(marks)))
            perms.append(tuple(img))
    return perms


def main():
    args = sys.argv[1:]
    c1g = []
    if '--c1' in args:
        k = args.index('--c1'); c1g = args[k + 1:]; args = args[:k]
    cfg = json.load(open(args[0])); L = Fr(cfg['L']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
    assert len(set(marks)) == len(marks)
    nm = len(marks); k = nm - cfg['n']
    perms = symmetries(marks, L)
    recs = {}
    for g in args[1:]:
        for f in sorted(glob.glob(g)):
            for ln in open(f):
                try:
                    r = json.loads(ln)
                except Exception:
                    continue
                key = tuple(r['U'])
                if key not in recs or (r.get('verdict') == 'ACCEPT' and recs[key].get('verdict') != 'ACCEPT'):
                    recs[key] = r
    verd = collections.Counter(r.get('verdict') for r in recs.values())
    covered = set(); good = 0; sha = collections.Counter(); lev = collections.Counter()
    for U, r in recs.items():
        if r.get('verdict') != 'ACCEPT':
            continue
        used = set(r.get('used', []))
        if not used or (used & set(U)) or len(U) != k or len(set(U)) != k or not all(0 <= u < nm for u in U):
            continue
        # USED must contain every tile, i.e. the complement of U (checked by e1check; repeated here)
        if used != set(range(nm)) - set(U):
            continue
        good += 1; sha[r.get('sha_ok')] += 1; lev[r.get('level')] += 1
        for p in perms:
            covered.add(tuple(sorted(p[i] for i in U)))
    total = 0; missing = []
    for S in itertools.combinations(range(nm), k):
        total += 1
        if S not in covered:
            missing.append(S)
    # orbit count by my own enumeration
    seen = set(); norb = 0
    for S in itertools.combinations(range(nm), k):
        if S in seen:
            continue
        norb += 1
        for p in perms:
            seen.add(tuple(sorted(p[i] for i in S)))
    res = dict(L=str(L), marks=nm, k=k, symmetries=len(perms), subsets=total, orbits=norb, records=len(recs), verdicts=dict(verd),
               accepted_and_counted=good, sha_equal_to_c1=dict((str(a), b) for a, b in sha.items()), by_level=dict(sorted(lev.items())),
               covered=len(covered), missing=len(missing), complete=(len(missing) == 0 and len(covered) == total))
    print(json.dumps(res))
    if missing:
        print('first missing subsets:', missing[:20])
    if c1g:
        c1 = {}
        for g in c1g:
            for f in sorted(glob.glob(g)):
                for ln in open(f):
                    try:
                        r = json.loads(ln)
                    except Exception:
                        continue
                    key = tuple(r['U'])
                    if key not in c1 or (r['closed'] and not c1[key]['closed']):
                        c1[key] = r
        both = collections.Counter()
        for U, r in c1.items():
            mine = recs.get(U, {}).get('verdict', 'ABSENT')
            both[('c1 closed' if r['closed'] else 'c1 open', mine)] += 1
        print('comparison with c1 records:', dict((' / '.join(k), v) for k, v in both.items()))


if __name__ == '__main__':
    main()
