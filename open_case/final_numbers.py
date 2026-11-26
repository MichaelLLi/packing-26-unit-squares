"""final_numbers.py -- the tables of RESULTS.md, regenerated from the records (collect.py, h1_cover.py, search/summary.json).
Writes tables.md.  Usage: python final_numbers.py
"""
import json
import os

import collect as C

HERE = os.path.dirname(os.path.abspath(__file__))
U = (7 + 3 * 2 ** .5) / 2


def main():
    recs = C.load()
    out = []
    out.append('## Pieces (one line per sub-problem; K = number of angle bins of its grid)\n')
    out.append('| piece | statement | grid | K | corner square | inner square, rad | nodes | exclusion leaves | containment leaves | engine s | e1check2 | s | checker_f1 | s |')
    out.append('|---|---|---|---|---|---|---|---|---|---|---|---|---|---|')
    for t in sorted(recs):
        r = recs[t]
        if t.startswith('f1x'):
            continue
        grid = r.get('grid') or ('r%d' % r['M'])
        e1 = (r.get('e1check2') or '').split(' ')[0] or 'not run'
        chk = 'ACCEPT' if r.get('verdict') == 'PROVED' else ('REJECT' if (r.get('checker') or '').startswith('REJECT') else ('not run' if 'not checked' in (r.get('verdict') or '') else 'not finished'))
        if r.get('engine_result') not in ('EXCLUDED', 'CLOSED'):
            chk = 'engine did not close'
        if chk == 'ACCEPT' and (r.get('cont') or 0) > 0:
            chk = 'ACCEPT, %s of %s leaves verified' % (r.get('verified', '?'), r.get('hleaves', r.get('cont')))
        whole = not r['restr']
        out.append('| %s | %s | %s | %d | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |' % (
            t, r.get('sel', '0,2'), grid, r['K'], 'free' if not [x for rr in r['restr'] for x in rr.get('BINS', []) if x[0] == 0] else 'in window',
            'free' if (whole or r['tile5_bins'] == [0, r['K'] - 1]) else '%.4f to %.4f' % (r['theta_interval'][0], r['theta_interval'][1]), r.get('nodes'), r.get('exc'), r.get('cont'),
            ('%.0f' % r['engine_time']) if r.get('engine_time') else '', e1, ('%.0f' % r['e1check2_time']) if r.get('e1check2_time') else '',
            chk, ('%.0f' % r['checker_time']) if r.get('checker_time') else ''))
    out.append('\n## Single-bin runs of agent f1 (array f1x; engine only, K = 270)\n')
    out.append('| bin | inner square, rad | result | nodes | exclusion leaves | engine s |')
    out.append('|---|---|---|---|---|---|')
    for t in sorted(recs):
        r = recs[t]
        if t.startswith('f1x'):
            out.append('| %d | %.4f to %.4f | %s | %s | %s | %.0f |' % (r['tile5_bins'][0], r['theta_interval'][0], r['theta_interval'][1], r['engine_result'], r.get('nodes'), r.get('exc'), r.get('engine_time') or 0))
    try:
        s = json.load(open(os.path.join(HERE, 'search', 'summary.json')))
        out.append('\n## Searches (class-constrained minimiser with angle windows; chains converged with all violations below 1e-9)\n')
        out.append('| run | inside the piece | chains | converged | smallest side minus U | median side minus U | sides below U |')
        out.append('|---|---|---|---|---|---|---|')
        for k in sorted(s['files']):
            f = s['files'][k]
            out.append('| %s | %s | %d | %d | %s | %s | %d |' % (k, 'yes' if f['in_piece'] else 'no', f['chains'], f['converged'],
                                                          ('%+.6f' % f['min_side_minus_U']) if f['min_side_minus_U'] is not None else '',
                                                          ('%+.4f' % f['median_side_minus_U']) if f['median_side_minus_U'] is not None else '', f['below_U']))
        out.append('\ninside the piece: %d chains, %d converged, smallest side U %+.6f' % (s['chains_in_piece'], s['converged_in_piece'], s['best_in_piece']))
    except Exception as e:
        out.append('search summary not available: %r' % e)
    open(os.path.join(HERE, 'tables.md'), 'w').write('\n'.join(out) + '\n')
    print('\n'.join(out))


if __name__ == '__main__':
    main()
