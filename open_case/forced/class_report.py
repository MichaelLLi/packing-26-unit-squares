"""class_report.py -- status of the forced-family classes handled by agent h1, per class and piece.

The tree checker of record is e1check2 (checker_f1 accepts a false certificate, RESULTS.md Part 3).  A tree is
proved when e1check2 accepts its certificate and every containment leaf is verified, on the node states written by
e1check2, by f1's leafcheck and by d1's verifier (forced/e1_leaf_verdicts.json, verify_e1.py).  The verdict of
checker_f1 is reported for comparison only.
A piece of a class is a set of restriction lines (RBINS, LEAF_SPEC.md Section 5) together with either
  - a pattern: the piece is closed when the eight statements (4 corners, groups 1 and 2) of that pattern are proved
    under the restriction lines; or
  - nothing: the piece is closed by exclusion when one certificate without containment leaf under the restriction
    lines is accepted by e1check2 (then no family satisfies the restrictions).
A class is closed (RESULTS.md, Part 2, Setup) when its closed pieces cover every family: for every choice of one
angle bin for each restricted tile (a signature), some closed piece keeps all the chosen bins.  A piece without
restriction covers everything.  The restriction lines are those of the records; with forced/grid_fheaders.json
(cert_headers.py) they are compared with the lines read from the header of each certificate file, and a tree counts
as header-checked only if the file hash and the lines agree.
Reads forced/grid_fnodes.jsonl and forced/local_nodes.jsonl (records), forced/specs/info_*.json (patterns).
Writes forced/classes_h1.json and forced/classes_h1.md.
"""
import glob
import hashlib
import re
import itertools
import json
import os

import collect_forced as CF

HERE = os.path.dirname(os.path.abspath(__file__))
SELS = ['%d,%d' % (k, g) for k in range(4) for g in (1, 2)]


def kept(lines):
    d = {}
    for ln in lines:
        w = ln.split()
        assert w[0] == 'RBINS'
        d.setdefault(int(w[1]), set()).update(range(int(w[2]), int(w[3]) + 1))
    return d


def kept_old(r):
    """restriction lines of a record on a refined grid, as sets of bins of the K = 270 grid; None unless every line
    keeps whole bins of the K = 270 grid (the refined grid lists, for every old bin, its first and last new bin)"""
    spec = json.load(open(os.path.join(HERE, 'specs', r['problem'] + '.json')))
    o2n = spec['old2new']
    assert len(o2n) == 270 and o2n[0][0] == 0 and o2n[-1][1] == spec['K'] - 1 and all(o2n[a + 1][0] == o2n[a][1] + 1 for a in range(269))
    d = {}
    for ln in r.get('restriction_lines') or []:
        w = ln.split()
        lo, hi = int(w[2]), int(w[3])
        if lo not in [x[0] for x in o2n] or hi not in [x[1] for x in o2n]:
            return None
        d.setdefault(int(w[1]), set()).update(a for a in range(270) if o2n[a][0] >= lo and o2n[a][1] <= hi)
    return d


_SPECS = {}


def spec_of(problem):
    if problem not in _SPECS:
        _SPECS[problem] = json.load(open(os.path.join(HERE, 'specs', problem + '.json')))
    return _SPECS[problem]


def block_sha(fmt, rows):
    """SHA-256 of a header block (MARKS or GRID) written one row per line, as cert_headers.py hashes it"""
    return hashlib.sha256(chr(10).join(fmt % tuple(x) for x in rows).encode()).hexdigest()


# the marks of the board: those of f1's problem file of class (10,12,13,19)
REF_MARKS = block_sha('%s %s', json.load(open(os.path.join(os.path.dirname(HERE), 'specs', 'c10_12_13_19_family_ext_n6.json')))['marks_exact'])


def cover_sets(ks):
    """ks: list of {tile: set of kept bins}.  True when every signature (one bin for each restricted tile) is kept by
    some member.  The bins of a tile are grouped into cells of bins that the members treat alike, and one bin of
    every cell is tried, which decides all 270^k signatures.  Returns (covered, number of signatures decided)."""
    if any(not k for k in ks):
        return True, 0
    if not ks:
        return False, 0
    tiles = sorted(set(t for k in ks for t in k))
    cells = []
    for t in tiles:
        cl = {}
        for b in range(270):
            cl.setdefault(tuple((b in k[t]) if t in k else True for k in ks), b)
        cells.append(list(cl.values()))
    for sig in itertools.product(*cells):
        b = dict(zip(tiles, sig))
        if not any(all(b[t] in s for t, s in k.items()) for k in ks):
            return False, 270 ** len(tiles)
    return True, 270 ** len(tiles)


def main():
    recs = CF.load()
    lv = os.path.join(HERE, 'e1_leaf_verdicts.json')
    leafv = json.load(open(lv)) if os.path.exists(lv) else {}

    def proved(r):
        """e1check2 accepted, and every containment leaf verified twice on e1check2's node states"""
        e1 = r.get('e1check2') or ''
        if not e1.startswith('ACCEPT') or r.get('engine_result') not in ('EXCLUDED', 'CLOSED'):
            return False
        if (r.get('cont') or 0) == 0:
            return 'hleaves=0' in e1
        v = leafv.get(r['tag'])
        if not (v and v.get('leafcheck_proved') and v.get('leaves') == r.get('cont') == v.get('hleaves_in_e1_line') and v.get('leafcheck_verified') == v['leaves'] and v.get('d1_verified') == v['leaves']):
            return False
        # the node states that were verified are those of the checker run of this record: the final line of the
        # verified copy (forced/chk_e1/<tag>.chk) is the checker line of the record
        cp = os.path.join(HERE, 'chk_e1', r['tag'] + '.chk')
        if not os.path.exists(cp) or os.path.getsize(cp) != v.get('size'):
            return False
        last = [ln for ln in open(cp).read().splitlines() if ln.startswith(('ACCEPT', 'REJECT'))]
        return bool(last) and ' '.join(last[-1].split())[:600] == ' '.join(e1.split())[:600]
    # header facts of the certificate files, by SHA-256 of the file (cluster files and files of local runs)
    headers = {}
    for hp in (os.path.join(HERE, 'grid_fheaders.json'), os.path.join(HERE, 'local_fheaders.json')):
        if os.path.exists(hp):
            for k, v in json.load(open(hp)).items():
                headers[v['sha256']] = v
    out = []
    md = ['| class | piece | restriction lines | pattern (h; marks of the 15 roles) | closed by the engine | accepted by e1check2 | proved (e1check2, leaves verified twice) | checker_f1 accepts (comparison) | nodes | containment leaves | of these verified by leafcheck | verified by the verifier of d1 | exclusion leaves | headers read | piece closed |',
          '|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|']
    cert_md = ['| class | piece | statement (corner, group) | restriction lines | engine | nodes | exclusion leaves | containment leaves | e1check2 | leaves verified by leafcheck | leaves verified by d1 | proved | SHA-256 of the certificate (first 16 digits) |',
               '|---|---|---|---|---|---|---|---|---|---|---|---|---|']

    def lsum(rs, key):
        return sum((leafv.get(r['tag']) or {}).get(key, 0) for r in rs)

    def cert_row(un, label, r):
        v = leafv.get(r['tag']) or {}
        cert_md.append('| (%s) | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |' % (
            ','.join(map(str, un)), label, r['sel'], '; '.join(r.get('restriction_lines') or []) or 'none', r.get('engine_result'), r.get('nodes'), r.get('exc'), r.get('cont'),
            ((r.get('e1check2') or 'not run').split() or ['not run'])[0], v.get('leafcheck_verified', 0 if (r.get('cont') or 0) else '-'), v.get('d1_verified', 0 if (r.get('cont') or 0) else '-'),
            'yes' if proved(r) else 'no', (r.get('cert_sha256') or '')[:16]))
    for f in sorted(glob.glob(os.path.join(HERE, 'specs', 'info_*.json'))):
        info = json.load(open(f))
        un = info['unassigned']
        pat = {p['problem']: p for p in info['patterns']}
        for p in info['patterns']:           # a pattern names fifteen pairwise distinct assigned marks
            assert len(p['role_mark']) == 15 and len(set(p['role_mark'])) == 15 and not set(p['role_mark']) & set(un), ('bad role map', un, p['letter'])
            assert p['h'] == spec_of(p['problem'])['h'] and [spec_of(p['problem'])['role_mark'][str(k)] for k in (0, 1, 3, 4, 6, 7, 9, 10, 12, 14, 15, 16, 18, 22, 24)] == p['role_mark']
        groups = {}
        stp = {}                 # pieces of one statement tree (piece names q...): (problem, sel) -> records
        for t, r in recs.items():
            if (r.get('piece') or '').startswith('q'):
                # a piece of one statement.  It may be run on a refinement of the K = 270 grid (problem name with
                # another suffix than n6); its restriction lines are then translated to the bins of the K = 270 grid
                base = r['problem'] if r['problem'] in pat else re.sub(r'_[a-z0-9]+$', '_n6', r['problem'])
                if base not in pat or (r['K'] == 270) != (base == r['problem']):
                    continue
                # a piece on a banded grid must be a tree of the same pattern: same symmetry and role marks
                assert spec_of(r['problem'])['h'] == spec_of(base)['h'] and spec_of(r['problem'])['role_mark'] == spec_of(base)['role_mark'], ('pattern differs', r['tag'])
                r['_kept'] = kept(r.get('restriction_lines') or []) if r['K'] == 270 else kept_old(r)
                if r['_kept'] is None:
                    continue
                stp.setdefault((base, r['sel']), []).append(r)
                groups.setdefault((base, ''), {})
                continue
            if r['problem'] in pat and r['K'] == 270:
                # several runs of one tree may exist (different engine options); the proved one, then the one of
                # highest rank, is kept
                g = groups.setdefault((r['problem'], r.get('piece') or ''), {})
                o = g.get(r['sel'])
                if o is None or (proved(r), r['_rank']) >= (proved(o), o['_rank']):
                    g[r['sel']] = r
        cls = dict(unassigned=un, pieces=[])
        closed_pieces = []
        for (prob, piece) in sorted(groups):
            trees = groups[(prob, piece)]
            p = pat[prob]
            lines = sorted(set(tuple(r.get('restriction_lines') or []) for r in trees.values()))
            uniform = len(lines) == 1

            def hdr(r):
                # header facts read from the certificate file (cert_headers.py), compared with the board, the class,
                # the grid of the problem file of the run and the restriction lines of the record
                h = headers.get(r.get('cert_sha256'))
                if h is None or h.get('restriction_lines') != (r.get('restriction_lines') or []) or h.get('L') != ['L 28107/5000'] or h.get('RHO') != ['RHO 99999/200000']:
                    return False
                sp = spec_of(r['problem'])
                tl = [m for m in range(30) if m not in un]
                return (sp['tiles'] == tl and h.get('TILES') == ['TILES 26 ' + ' '.join(map(str, tl))] and h.get('ASSIGNED') == ['ASSIGNED 26 ' + ' '.join(map(str, tl))]
                        and h.get('n_marks') == 30 and h.get('marks_sha256') == REF_MARKS == block_sha('%s %s', sp['marks_exact'])
                        and h.get('n_grid') == sp['K'] + 1 and h.get('grid_sha256') == block_sha('%d %d', sp['grid']))
            excl = [r for r in trees.values() if r.get('engine_result') == 'EXCLUDED' and (r.get('cont') or 0) == 0 and proved(r)]
            is_excl_piece = piece in ('pX', 'pN')
            n_closed = sum(1 for r in trees.values() if r.get('engine_result') in ('EXCLUDED', 'CLOSED'))
            n_e1 = sum(1 for r in trees.values() if (r.get('e1check2') or '').startswith('ACCEPT'))
            n_pr = sum(1 for r in trees.values() if proved(r))
            n_f1 = sum(1 for r in trees.values() if (r.get('checker') or '').startswith('ACCEPT'))
            n_lv = sum((leafv.get(r['tag']) or {}).get('leaves', 0) for r in trees.values() if proved(r))
            st_rows = []
            if is_excl_piece:
                ok = uniform and len(excl) >= 1
                used = excl[:1]
            else:
                # a statement is proved by its whole tree, or by pieces of the tree (restriction lines on the angle
                # bins of two or three tiles, LEAF_SPEC.md Section 5) that are all proved and keep every signature
                st_ok = {}
                used = []
                for s in SELS:
                    if s in trees and proved(trees[s]):
                        st_ok[s] = True
                        used.append(trees[s])
                        continue
                    ps = stp.get((prob, s), []) if piece == '' else []
                    pp = [r for r in ps if proved(r)]
                    cov, nsig_s = cover_sets([r['_kept'] for r in pp]) if pp else (False, 0)
                    st_ok[s] = bool(cov)
                    if cov:
                        used += pp
                    elif s in trees:
                        used.append(trees[s])
                    if ps:
                        st_rows.append(dict(sel=s, pieces=len(ps), engine_closed=sum(1 for r in ps if r.get('engine_result') in ('EXCLUDED', 'CLOSED')),
                                            e1_accept=sum(1 for r in ps if (r.get('e1check2') or '').startswith('ACCEPT')), proved=len(pp),
                                            nodes=sum(r.get('nodes') or 0 for r in ps), cont=sum(r.get('cont') or 0 for r in ps), exc=sum(r.get('exc') or 0 for r in ps),
                                            tiles=sorted(set(int(ln.split()[1]) for r in ps for ln in r['restriction_lines'])), signatures=nsig_s, covered=bool(cov),
                                            lc=lsum(ps, 'leafcheck_verified'), d1=lsum(ps, 'd1_verified'),
                                            headers_read=bool(pp) and all(hdr(r) for r in pp), whole_tree=(trees[s].get('engine_result') if s in trees else None),
                                            whole_tree_proved=bool(s in trees and proved(trees[s])),
                                            detail={r['piece']: dict(tag=r['tag'], lines=r['restriction_lines'], engine=r.get('engine_result'), nodes=r.get('nodes'), exc=r.get('exc'),
                                                                     cont=r.get('cont'), engine_time=r.get('engine_time'), e1check2=(r.get('e1check2') or '')[:200],
                                                                     proved=proved(r), leaves=leafv.get(r['tag']), cert_sha256=r.get('cert_sha256')) for r in ps}))
                ok = uniform and all(st_ok[s] for s in SELS)
            hdr_ok = bool(used) and all(hdr(r) for r in used)
            row = dict(problem=prob, piece=piece, kind='exclusion' if is_excl_piece else 'pattern ' + p['letter'], h=p['h'], role_mark=p['role_mark'],
                       restriction_lines=list(lines[0]) if uniform else [list(x) for x in lines], trees=len(trees), engine_closed=n_closed, e1_accept=n_e1, proved=n_pr, checker_f1_accept=n_f1, leaves_verified_twice=n_lv,
                       nodes=sum(r.get('nodes') or 0 for r in trees.values()), cont=sum(r.get('cont') or 0 for r in trees.values()),
                       exc=sum(r.get('exc') or 0 for r in trees.values()), closed=bool(ok), headers_read=hdr_ok,
                       not_closed=[s for s in SELS if s in trees and trees[s].get('engine_result') not in ('EXCLUDED', 'CLOSED')],
                       trees_detail={s: dict(tag=r['tag'], engine=r.get('engine_result'), nodes=r.get('nodes'), exc=r.get('exc'), cont=r.get('cont'), engine_time=r.get('engine_time'),
                                             e1check2=(r.get('e1check2') or '')[:200], checker_f1=(r.get('checker') or '')[:200], proved=proved(r), leaves=leafv.get(r['tag']),
                                             cert_sha256=r.get('cert_sha256'), chk=r.get('chk'), host=r.get('host')) for s, r in sorted(trees.items())})
            if not is_excl_piece:
                row['statements_proved'] = [s for s in SELS if st_ok[s]]
                row['statement_pieces'] = st_rows
            cls['pieces'].append(row)
            if ok:
                closed_pieces.append((kept(lines[0]), hdr_ok, prob, piece))
            for s_ in sorted(trees):
                cert_row(un, piece or 'whole class', trees[s_])
            for (pb, s_), ps_ in sorted(stp.items()):
                if pb == prob and piece == '':
                    for r_ in sorted(ps_, key=lambda r: r['piece']):
                        cert_row(un, 'statement piece ' + r_['piece'], r_)
            row['leaves_verified_leafcheck'] = lsum(trees.values(), 'leafcheck_verified')
            row['leaves_verified_d1'] = lsum(trees.values(), 'd1_verified')
            md.append('| (%s) | %s | %s | %s | %d of %d | %d | %d | %d | %d | %d | %d | %d | %d | %s | %s |' % (
                ','.join(map(str, un)), piece or 'whole class', '; '.join(lines[0]) if (uniform and lines[0]) else ('none' if uniform else 'not uniform'),
                ('exclusion (run with pattern %s)' % p['letter']) if is_excl_piece else '%s: h = (%s); %s' % (p['letter'], ','.join(map(str, p['h'])), ' '.join(map(str, p['role_mark']))),
                n_closed, len(trees), n_e1, n_pr, n_f1, row['nodes'], row['cont'], row['leaves_verified_leafcheck'], row['leaves_verified_d1'], row['exc'], 'yes' if hdr_ok else 'no', 'yes' if ok else 'no'))
            for q in st_rows:
                md.append('| (%s) | statement %s in %d pieces | RBINS on the tiles %s (lines in the certificate table) | %s: same pattern | %d of %d | %d | %d | 0 | %d | %d | %d | %d | %d | %s | %s |' % (
                    ','.join(map(str, un)), q['sel'], q['pieces'], ', '.join(map(str, q['tiles'])), p['letter'], q['engine_closed'], q['pieces'], q['e1_accept'], q['proved'],
                    q['nodes'], q['cont'], q['lc'], q['d1'], q['exc'], 'yes' if q['headers_read'] else 'no', ('yes (%d signatures)' % q['signatures']) if q['covered'] else 'no'))

        def covered(pieces):
            tiles = sorted(set(t for k, _, _, _ in pieces for t in k))
            if any(not k for k, _, _, _ in pieces):
                return True, 0
            if not pieces:
                return False, 0
            miss = 0
            n = 0
            for sig in itertools.product(range(270), repeat=len(tiles)):
                n += 1
                b = dict(zip(tiles, sig))
                if not any(all(b[t] in s for t, s in k.items()) for k, _, _, _ in pieces):
                    miss += 1
            return miss == 0, n
        ok_all, nsig = covered(closed_pieces)
        ok_hdr, _ = covered([p for p in closed_pieces if p[1]])
        cls.update(closed=bool(ok_all), closed_with_headers_read=bool(ok_hdr), signatures=nsig, closed_pieces=[[p[2], p[3]] for p in closed_pieces])
        out.append(cls)
        print(un, 'closed', cls['closed'], 'with headers', cls['closed_with_headers_read'], 'signatures', nsig,
              [(x['piece'] or 'whole', x['kind'], '%d/%d' % (x['engine_closed'], x['trees']), x['e1_accept'], x['proved'], 'closed' if x['closed'] else '', x['not_closed']) for x in cls['pieces']])
    json.dump(out, open(os.path.join(HERE, 'classes_h1.json'), 'w'), indent=1)
    cm = ['| class | class closed | closed pieces | statements proved without restriction of the class (whole tree or pieces of the statement) | cover: signatures decided, all kept by a closed piece | certificates accepted by e1check2 in the closed pieces | containment leaves in them | verified by leafcheck | verified by d1 | restriction lines read from the certificate headers |',
          '|---|---|---|---|---|---|---|---|---|---|']
    for c in out:
        cp = set((p[0], p[1]) for p in c['closed_pieces'])
        wh = [x for x in c['pieces'] if x['piece'] == '']
        sp = wh[0].get('statements_proved', []) if wh else None
        inp = [q['sel'] for q in (wh[0].get('statement_pieces') or []) if q['covered'] and not q['whole_tree_proved']] if wh else []
        sp_txt = 'not run (the class is closed by its pieces)' if sp is None else '%d of 8%s%s' % (
            len(sp), (': ' + ' '.join(sp)) if 0 < len(sp) < 8 else '', ('; in pieces: ' + ' '.join(inp)) if inp else '')
        nc = nl = n1 = n2 = 0
        for x in c['pieces']:
            if (x['problem'], x['piece']) not in cp:
                continue
            for s, v in x['trees_detail'].items():
                if v['proved'] and (x['kind'] == 'exclusion' or s in x.get('statements_proved', [])):
                    nc += 1
                    nl += (v['leaves'] or {}).get('leaves', 0)
                    n1 += (v['leaves'] or {}).get('leafcheck_verified', 0)
                    n2 += (v['leaves'] or {}).get('d1_verified', 0)
            for q in x.get('statement_pieces') or []:
                if q['covered'] and not q['whole_tree_proved']:
                    for v in q['detail'].values():
                        if v['proved']:
                            nc += 1
                            nl += (v['leaves'] or {}).get('leaves', 0)
                            n1 += (v['leaves'] or {}).get('leafcheck_verified', 0)
                            n2 += (v['leaves'] or {}).get('d1_verified', 0)
        c['summary'] = dict(certificates=nc, leaves=nl, leafcheck_verified=n1, d1_verified=n2)
        cm.append('| (%s) | %s | %s | %s | %s | %d | %d | %d | %d | %s |' % (
            ','.join(map(str, c['unassigned'])), 'yes' if c['closed'] else 'no', ', '.join((p[1] or 'whole class') for p in c['closed_pieces']) or 'none', sp_txt,
            ('%d, yes' % c['signatures']) if (c['closed'] and c['signatures']) else ('one piece without restriction' if c['closed'] else 'no'),
            nc, nl, n1, n2, 'yes' if c['closed_with_headers_read'] else 'no'))
    json.dump(out, open(os.path.join(HERE, 'classes_h1.json'), 'w'), indent=1)
    import time
    head = ['# Status of the classes at U + 2.504e-4 handled by agent h1',
            '',
            'Written by `forced/class_report.py` at %s (clock of this PC) from the records `forced/grid_fnodes.jsonl` and `forced/local_nodes.jsonl`.' % time.strftime('%H:%M:%S'),
            '',
            'Rules. The checker of record is `e1check2`. A certificate (one tree) is proved when `e1check2` accepts it and every containment leaf is verified, on the node states that `e1check2` wrote, by f1\'s `leafcheck.py` and by d1\'s verifier `d2_chk.py`. A piece with a pattern is closed when the eight statements (4 corners, groups 1 and 2) of the pattern are proved under the restriction lines of the piece; a statement is proved by its whole tree or by pieces of the tree that are all proved and keep every signature. An exclusion piece is closed when one certificate without containment leaf is proved under its restriction lines. A class is closed when every signature (one angle bin for each restricted tile) is kept by a closed piece. The statement names are corner,group with corners 0 = south-west, 1 = south-east, 2 = north-west, 3 = north-east. The column of `checker_f1` is a comparison and decides nothing.',
            '',
            '## Classes',
            '']
    short = head + cm + ['', '## Pieces', ''] + md
    full = short + ['', '## Certificates', ''] + cert_md
    open(os.path.join(HERE, 'classes_h1.md'), 'w').write('\n'.join(full) + '\n')
    open(os.path.join(HERE, 'classes_h1_short.md'), 'w').write('\n'.join(cm + [''] + md) + '\n')


if __name__ == '__main__':
    main()
