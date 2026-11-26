"""f2_collect.py -- tables of f2: exact-check verdicts per class (f1's cluster records), the fourth split of class
(10,12,13,19), and the eight trees of the new classes (local and cluster records).  Writes f2_tables.md and f2_summary.json."""
import csv
import glob
import json
import os
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
SQ = os.path.dirname(HERE)
GN = os.path.join(SQ, 'f1_endgame', 'grid_nodes')


def last_records(path):
    out = []
    for ln in open(path):
        try:
            out.append(json.loads(ln))
        except Exception:
            pass
    return out


def exact_table():
    """per class: trees proved of 8 (direct trees, from certall and f1's earlier certify_grid / local records)"""
    per = defaultdict(dict)
    files = glob.glob(os.path.join(GN, 'certall', '*.jsonl')) + glob.glob(os.path.join(GN, 'certify_grid_*.jsonl')) \
        + glob.glob(os.path.join(SQ, 'f1_endgame', 'nodes', 'certify*.jsonl')) + glob.glob(os.path.join(HERE, 'grid', 'cert', '*.jsonl'))
    for f in files:
        for r in last_records(f):
            if r.get('rec') != 'certify' or r.get('K') != 270 or r.get('inside') or r.get('restrict') or r.get('bins'):
                continue
            key = tuple(r['unassigned'])
            prev = per[key].get(r['sel'])
            if prev is None or r['verdict'] == 'PROVED':
                per[key][r['sel']] = dict(verdict=r['verdict'], hleaves=r.get('hleaves', 0), verified=r.get('leaves_verified', 0),
                                          fails=r.get('n_leaf_fails', 0), accept=r.get('accept'), chk=r.get('chk'))
    return per


def hard_table():
    rows = []
    for f in sorted(glob.glob(os.path.join(GN, 'hard4', '*.jsonl'))):
        r = last_records(f)
        if r:
            r = r[-1]
            rows.append(dict(tag=r.get('tag'), bins=r.get('bins'), result=r['result'], nodes=r['nodes'], exc=r['exc'], cont=r['cont'],
                             open=r['open'], unexp=r['unexp'], munexp=r.get('munexp'), time=r['time']))
    cert = []
    for f in sorted(glob.glob(os.path.join(GN, 'certhard', '*.jsonl'))):
        for r in last_records(f)[-1:]:
            cert.append(dict(piece=os.path.basename(f)[:-6], verdict=r.get('verdict'), hleaves=r.get('hleaves'), verified=r.get('leaves_verified'),
                             accept=r.get('accept')))
    return rows, cert


def tree_table(globs):
    per = defaultdict(dict)
    for g in globs:
        for f in glob.glob(g):
            for r in last_records(f):
                if (r.get('rec') != 'hyp' and 'sel' not in r) or 'nodes' not in r or 'result' not in r:
                    continue
                key = tuple(r['unassigned'])
                per[key][r['sel']] = r
    out = {}
    for k, d in per.items():
        out[k] = dict(trees=len(d), closed=sum(1 for r in d.values() if r['result'] in ('CLOSED', 'EXCLUDED')),
                      nodes=sum(r['nodes'] for r in d.values()), cont=sum(r['cont'] for r in d.values()), exc=sum(r['exc'] for r in d.values()),
                      open=sum(r['open'] for r in d.values()), unexp=sum(r['unexp'] for r in d.values()),
                      cpu=round(sum(r['time'] for r in d.values())), ctrl_n=max(r.get('ctrl_n', 0) for r in d.values()),
                      ctrl_lost=sum(r.get('ctrl_viol', 0) for r in d.values()),
                      ctrl_in=min(r.get('ctrl_in', 0) for r in d.values()),
                      notclosed=sorted(s for s, r in d.items() if r['result'] not in ('CLOSED', 'EXCLUDED')))
    return out


def main():
    ex = exact_table()
    hard, cert = hard_table()
    t3 = tree_table([os.path.join(HERE, 'nodes', 't3', '*.jsonl'), os.path.join(HERE, 'grid', 't3', '*.jsonl')])
    c5 = tree_table([os.path.join(HERE, 'grid', 'c5a', '*.jsonl'), os.path.join(HERE, 'grid', 'c5b', '*.jsonl')])
    side = {}
    for x in csv.DictReader(open(os.path.join(SQ, 'g1_class_search', 'class_table.csv'))):
        if x['smallest_side']:
            side[tuple(int(x[c]) for c in ('u1', 'u2', 'u3', 'u4'))] = float(x['smallest_side'])
    for x in csv.DictReader(open(os.path.join(SQ, 'c5_competitors', 'class_list.csv'))):
        side.setdefault(tuple(int(v) for v in x['u'].split()), float(x['class_side']))
    L = ['## Exact check of the direct trees at K = 270 (f1 checker and leaf verifier)', '',
         '| class | trees proved (of 8) | trees with a record | containment leaves verified | leaf failures | not proved |', '|---|---|---|---|---|---|']
    for k in sorted(ex):
        d = ex[k]
        L.append('| (%s) | %d | %d | %d | %d | %s |' % (','.join(map(str, k)), sum(1 for v in d.values() if v['verdict'] == 'PROVED'), len(d),
                                                       sum(v['verified'] or 0 for v in d.values()), sum(v['fails'] or 0 for v in d.values()),
                                                       ' '.join('%s:%s' % (s, v['verdict']) for s, v in sorted(d.items()) if v['verdict'] != 'PROVED')))
    L += ['', '## Fourth split of class (10,12,13,19), south-west group 2, one angle bin of the inner square per run', '',
          '| run | result | nodes | exclusion leaves | containment leaves | open | unexplored | unexplored measure | CPU s |', '|---|---|---|---|---|---|---|---|---|']
    for r in hard:
        L.append('| %s | %s | %d | %d | %d | %d | %d | %s | %.0f |' % (r['tag'], r['result'], r['nodes'], r['exc'], r['cont'], r['open'], r['unexp'], r['munexp'], r['time']))
    L += ['', '## Exact check of the pieces of class (10,12,13,19)', '', '| piece | verdict | containment leaves | verified |', '|---|---|---|---|']
    for c in cert:
        L.append('| %s | %s | %s | %s |' % (c['piece'], c['verdict'], c['hleaves'], c['verified']))
    for title, T in (('Classes below 5.63 (g1 table), eight trees at K = 270, 300 s per tree', t3),
                     ('Forced-family classes of c5 (5.63 to 5.66), pattern of a neighbouring side-U class, eight trees at K = 270, 300 s per tree', c5)):
        L += ['', '## ' + title, '', '| class | class side | trees closed | nodes | containment leaves | exclusion leaves | open | unexplored | CPU s | controls (in root) | trees not closed |',
              '|---|---|---|---|---|---|---|---|---|---|---|']
        for k in sorted(T, key=lambda k: (side.get(k, 9), k)):
            d = T[k]
            L.append('| (%s) | %.7f | %d of %d | %d | %d | %d | %d | %d | %d | %d (%d) | %s |' % (','.join(map(str, k)), side.get(k, float('nan')), d['closed'], d['trees'], d['nodes'],
                                                                                         d['cont'], d['exc'], d['open'], d['unexp'], d['cpu'], d['ctrl_n'], d['ctrl_in'], ' '.join(d['notclosed'])))
    open(os.path.join(HERE, 'f2_tables.md'), 'w').write('\n'.join(L) + '\n')
    json.dump(dict(exact={','.join(map(str, k)): v for k, v in ex.items()}, hard=hard, cert=cert,
                   t3={','.join(map(str, k)): v for k, v in t3.items()}, c5={','.join(map(str, k)): v for k, v in c5.items()}),
              open(os.path.join(HERE, 'f2_summary.json'), 'w'), indent=1)
    print('\n'.join(L))


if __name__ == '__main__':
    main()
