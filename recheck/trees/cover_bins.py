"""Cover check of the classes closed by statement trees, from the restriction lines of the ACCEPTED certificates.

Usage: python trees\\cover_bins.py        (reads trees_e1check2.csv; writes cover_bins.csv and cover_bins.json)

A class is covered when every family of the class lies in a piece for which the eight statements (corners 0..3,
groups 1 and 2) of ONE pattern have an accepted certificate, or in a piece that an accepted certificate without
containment leaves excludes.  The check uses only what the header of an accepted certificate says:
  - a certificate without restriction lines speaks about every family of the class;
  - RBINS lines restrict a tile to the union of the listed ranges of bins (several lines of one tile: the union);
    restrictions of different tiles hold together.
For every tile that some certificate of the class restricts, the ends of all ranges cut the angle axis into cells.
An atom is a choice of one cell for every restricted tile.  Every family realises at least one atom (each square has
a cell that contains its angle; cells are closed), and a family that realises an atom satisfies the restrictions of
every certificate whose kept ranges contain the atom.  Hence the class is covered if every atom is covered.
Two modes:
  bins  all restricted certificates of the class have the same angle grid (same SHA-256 of the GRID lines where I
        read the headers, same number of bins otherwise): ranges are compared by bin index, atoms are counted in bins;
  t     the grids differ and I read every header (grid\\e2\\state\\h1_headers.json): each range is the closed interval
        of t = tan(theta/2) between its first and last breakpoint, as exact fractions; atoms are counted in cells.
Certificates with an RHALF line are left out; a class that is not covered without them gets the status "not checked"
and needs e1's cover_split.py with the producer's list of half-planes.  For class (10,12,13,19) the statements that
cover_split.py found covered by accepted pieces are entered as covered statements.
The pattern and the statement of a certificate are the producer's assignment; the leaf verifier must verify the
containment leaves of each certificate for that pattern and statement.
"""
import csv, itertools, json, os, re, collections
from fractions import Fraction as Fr
E2 = r'D:\square_packing\sq26\e2_recheck'
rows = [r for r in csv.DictReader(open(os.path.join(E2, 'trees_e1check2.csv'))) if r['e1check2'] == 'ACCEPT']
# test switches (not used in production): COVER_FORCE_T=1 uses mode t wherever every header is read; COVER_DROP=a.chk,b.chk
# leaves certificates out; COVER_TEST=suffix writes the outputs under another name
FORCE_T = os.environ.get('COVER_FORCE_T') == '1'; DROP = set((os.environ.get('COVER_DROP') or '').split(',')) - {''}; SUF = os.environ.get('COVER_TEST', '')
rows = [r for r in rows if r['chk'] not in DROP]
hp = os.path.join(E2, 'grid', 'e2', 'state', 'h1_headers.json')
HDR = json.load(open(hp)) if os.path.exists(hp) else {}
hl = os.path.join(E2, 'local', 'h1', 'headers.json')        # h1's files that are stored only on this PC
if os.path.exists(hl):
    for k_, v_ in json.load(open(hl)).items():
        HDR.setdefault(k_, v_)
bycls = collections.defaultdict(list)
for r in rows:
    bycls[r['cls']].append(r)
STM = [(str(k), str(g)) for k in range(4) for g in (1, 2)]
virtual = collections.defaultdict(list)
cs = r'D:\square_packing\sq26\e1_checker\logs\cover_split_10_12_13_19_certified.json'
if os.path.exists(cs):
    d = json.load(open(cs))
    f1pat = next((r['pattern'] for r in rows if r['cls'] == '(10,12,13,19)' and r['source'] == 'f1'), '')
    for t, v in d['trees'].items():
        if v.get('atoms_not_covered_by_my_certified_pieces') == 0 and not d.get('problems'):
            k, g = t.split(',')
            virtual['(10,12,13,19)'].append(dict(restriction_lines='', H_leaves='1', pattern=f1pat, spec='', corner=k, group=g, K='270', source='f1', chk=''))


def lines_of(r):
    return [l.split() for l in r['restriction_lines'].split('; ') if l]


def keeps_everything(r):
    # RBINS lines that keep every bin 0..K-1 of their tile restrict nothing (h1's file full02_x4: RBINS 5 0 541, K = 542)
    keep = {}
    for w in lines_of(r):
        keep.setdefault(int(w[1]), set()).update(range(int(w[2]), int(w[3]) + 1))
    return all(s == set(range(int(r['K']))) for s in keep.values())


def header(r):
    """Header facts read from the stored file, if they agree with the restriction lines of my record."""
    h = HDR.get((r.get('chk') or '')[:-4])
    if not h:
        return None
    if sorted((a, b, c) for a, b, c, _, _ in h['rbins']) != sorted((int(w[1]), int(w[2]), int(w[3])) for w in lines_of(r)) or str(h['K']) != str(r['K']):
        return None
    return h


out = []
for cls in sorted(bycls, key=lambda c: [int(x) for x in re.findall(r'\d+', c)]):
    rs = bycls[cls]
    Ks = set(r['K'] for r in rs)
    has_half = any('RHALF' in r['restriction_lines'] for r in rs)
    e = dict(cls=cls, source='+'.join(sorted(set(r['source'] for r in rs))), accepted_certificates=len(rs), K='/'.join(sorted(Ks)),
             H_leaves=sum(int(r['H_leaves'] or 0) for r in rs), patterns=len(set(r['pattern'] or r['spec'] for r in rs if int(r['H_leaves'] or 0) > 0)))
    rs = [r for r in rs if 'RHALF' not in r['restriction_lines']]
    rs = [dict(r, restriction_lines='') if (r['restriction_lines'] and keeps_everything(r)) else r for r in rs]
    restricted = [r for r in rs if r['restriction_lines']]
    grids = set(((header(r) or {}).get('grid_sha256') or ('K' + r['K'])) for r in restricted)
    dropped = False
    if len(grids) <= 1 and not (FORCE_T and restricted and all(header(r) for r in restricted)):
        mode = 'bins'; K = int(restricted[0]['K']) if restricted else 1; dom = (0, K)
    elif all(header(r) for r in restricted):
        mode = 't'; dom = (Fr(0), Fr(1))
    else:
        # several grids and not every header read: only the certificates without restriction lines are used
        mode = 'bins'; rs = [r for r in rs if not r['restriction_lines']]; dom = (0, 1); dropped = True
    rs = rs + virtual.get(cls, [])
    pieces = []
    for r in rs:
        keep = collections.defaultdict(list)
        if r['restriction_lines']:
            if mode == 't':
                for t, lo, hi, tlo, thi in header(r)['rbins']:
                    keep[t].append((Fr(tlo), Fr(thi)))
            else:
                for w in lines_of(r):
                    if w[0] != 'RBINS':
                        raise SystemExit('unexpected restriction line ' + ' '.join(w))
                    keep[int(w[1])].append((int(w[2]), int(w[3]) + 1))
        pieces.append(dict(keep=keep, excl=int(r['H_leaves'] or 0) == 0, pattern=r['pattern'] or r['spec'], stm=(r['corner'], r['group'])))
    tiles = sorted(set(t for p in pieces for t in p['keep']))
    cells = {}
    for t in tiles:
        bps = sorted(set([dom[0], dom[1]] + [x for p in pieces for iv in p['keep'].get(t, []) for x in iv]))
        cells[t] = [(bps[i], bps[i + 1]) for i in range(len(bps) - 1)]
    total = 0; missing = 0; firstmiss = None
    for combo in itertools.product(*[cells[t] for t in tiles]):
        size = 1
        if mode == 'bins':
            for (a, b) in combo:
                size *= (b - a)
        total += size
        atom = dict(zip(tiles, combo))
        inside = [p for p in pieces if all(any(lo <= atom[t][0] and atom[t][1] <= hi for lo, hi in ivs) for t, ivs in p['keep'].items())]
        ok = any(p['excl'] for p in inside)
        bypat = collections.defaultdict(set)
        for p in inside:
            if not p['excl']:
                bypat[p['pattern']].add(p['stm'])
        ok = ok or any(all(s in st for s in STM) for st in bypat.values())
        if not ok:
            missing += size
            if firstmiss is None:
                firstmiss = dict(atom=dict((str(t), [str(c[0]), str(c[1] - 1 if mode == 'bins' else c[1])]) for t, c in zip(tiles, combo)),
                                 statements_missing=[','.join(s) for s in STM if not any(s in st for st in bypat.values())])
    st = 'covered' if missing == 0 else 'NOT covered'
    if has_half or dropped:
        used = 'the certificates without restriction lines' + (' and e1 cover_split.py for statement ' + ' and '.join(v['corner'] + ',' + v['group'] for v in virtual[cls]) if virtual.get(cls) else '')
        st = ('covered by ' + used) if missing == 0 else 'not checked (pieces with RHALF lines or on several angle grids are needed)'
    e.update(status=st, mode=mode, unit='bins' if mode == 'bins' else 'cells', restricted_tiles=' '.join(map(str, tiles)), atoms=total, atoms_not_covered=missing,
             grids_of_restricted_certificates=len(grids))
    if firstmiss:
        e['first_atom_not_covered'] = json.dumps(firstmiss)
    out.append(e)
cols = ['cls', 'source', 'status', 'accepted_certificates', 'H_leaves', 'patterns', 'K', 'grids_of_restricted_certificates', 'mode', 'unit', 'restricted_tiles', 'atoms', 'atoms_not_covered', 'first_atom_not_covered']
with open(os.path.join(E2, 'cover_bins%s.csv' % SUF), 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=cols); w.writeheader()
    for e in out:
        w.writerow({k: e.get(k, '') for k in cols})
summ = dict(classes_with_accepted_trees=len(out), by_status=dict(collections.Counter(e['status'] for e in out)),
            covered=[e['cls'] for e in out if e['status'].startswith('covered')], not_covered=[(e['cls'], e['atoms_not_covered'], e['atoms'], e['unit']) for e in out if e['status'] == 'NOT covered'],
            not_checked=[e['cls'] for e in out if e['status'].startswith('not checked')], covered_with_qualification=[(e['cls'], e['status']) for e in out if e['status'].startswith('covered by')],
            headers_read=len(HDR))
json.dump(summ, open(os.path.join(E2, 'cover_bins%s.json' % SUF), 'w'), indent=1)
print(json.dumps(dict(classes_with_accepted_trees=summ['classes_with_accepted_trees'], by_status=summ['by_status'], not_covered=summ['not_covered'][:12], not_checked=summ['not_checked'],
                      covered_with_qualification=summ['covered_with_qualification'], headers_read=summ['headers_read']), indent=1))
