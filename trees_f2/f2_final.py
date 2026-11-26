"""f2_final.py -- one row per class: floating-point closure (f1's class_table or f2's runs), f1's exact check (trees proved of 8,
containment leaves verified), d1's leaf verifier (from d2_leaf_review/leaf_table.md), c5's status.  Writes f2_class_table.md."""
import csv
import json
import os
import re
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
SQ = os.path.dirname(HERE)
s = json.load(open(os.path.join(HERE, 'f2_summary.json')))

# d1: per class, direct trees only (empty piece column), leaves and verified
d1 = defaultdict(lambda: dict(files=set(), leaves=0, ver=0, notver=0))
for ln in open(os.path.join(SQ, 'd2_leaf_review', 'leaf_table.md')):
    c = [x.strip() for x in ln.split('|')]
    if len(c) < 9 or not c[1].startswith('(') or c[2] != '270':
        continue
    if c[4]:
        continue
    d = d1[c[1][1:-1]]
    d['files'].add(c[3]); d['leaves'] += int(c[5]); d['ver'] += int(c[6]); d['notver'] += int(c[7])

# floating point: f1's class table
fl = {}
for ln in open(os.path.join(SQ, 'f1_endgame', 'class_table.md')):
    c = [x.strip() for x in ln.split('|')]
    if len(c) > 9 and c[1].startswith('('):
        fl[c[1][1:-1]] = dict(closed=int(c[4]), nodes=int(c[5].replace(',', '')), cont=int(c[6]), exc=int(c[7]), cpu=int(c[8].replace(',', '')), src='f1')
for grp in ('t3', 'c5'):
    for k, v in s[grp].items():
        fl.setdefault(k, dict(closed=v['closed'], trees=v['trees'], nodes=v['nodes'], cont=v['cont'], exc=v['exc'], cpu=v['cpu'], src='f2 ' + grp,
                              notclosed=v['notclosed']))
# long runs override the 300 s verdict tree by tree
longd = {}
import glob
for f in glob.glob(os.path.join(HERE, 'grid', 'long', '*.jsonl')):
    r = [json.loads(x) for x in open(f) if x.strip()]
    if r:
        r = r[-1]
        longd[(','.join(map(str, r['unassigned'])), r['sel'])] = r['result']
for k, v in fl.items():
    if 'notclosed' in v:
        still = [t for t in v['notclosed'] if longd.get((k, t)) not in ('CLOSED', 'EXCLUDED')]
        v['closed_long'] = v.get('trees', 8) - len(still)
        v['still'] = still
        v['long_pending'] = [t for t in still if (k, t) not in longd]

st, side = {}, {}
for x in csv.DictReader(open(os.path.join(SQ, 'c5_competitors', 'class_list.csv'))):
    k = x['u'].replace(' ', ',')
    st[k] = x['status']; side[k] = float(x['class_side'])
for x in csv.DictReader(open(os.path.join(SQ, 'g1_class_search', 'class_table.csv'))):
    if x['smallest_side']:
        side.setdefault(','.join(x[c] for c in ('u1', 'u2', 'u3', 'u4')), float(x['smallest_side']))

rows = []
for k in sorted(fl, key=lambda k: (side.get(k, 9), k)):
    v = fl[k]
    ex = s['exact'].get(k, {})
    proved = sum(1 for t in ex.values() if t['verdict'] == 'PROVED')
    exl = sum(t['verified'] or 0 for t in ex.values())
    d = d1.get(k)
    closed = v.get('closed_long', v['closed'])
    rows.append(dict(cls=k, side=side.get(k), src=v['src'], closed=closed, trees=v.get('trees', 8), nodes=v['nodes'], cont=v['cont'], exc=v['exc'], cpu=v['cpu'],
                     proved=proved, ex_trees=len(ex), ex_leaves=exl, d1_files=len(d['files']) if d else 0, d1_leaves=d['leaves'] if d else 0,
                     d1_ver=d['ver'] if d else 0, d1_not=d['notver'] if d else 0, still=v.get('still', []), pending=v.get('long_pending', []),
                     c5=('excluded (accepted)' if st.get(k, '').startswith('excluded') else '')))
L = ['| class | class side | source | trees closed, floating point (of 8) | nodes (300 s runs) | containment leaves | exclusion leaves | CPU s | f1 exact check: trees proved (records) | leaves verified by f1 | d1 verifier: trees, leaves verified / leaves | c5 | trees not closed |',
     '|---|---|---|---|---|---|---|---|---|---|---|---|---|']
for r in rows:
    if r['cls'] == '10,12,13,19':
        continue
    L.append('| (%s) | %s | %s | %d | %d | %d | %d | %d | %d (%d) | %d | %d, %d / %d%s | %s | %s |' % (
        r['cls'], '%.7f' % r['side'] if r['side'] else '', r['src'], r['closed'], r['nodes'], r['cont'], r['exc'], r['cpu'], r['proved'], r['ex_trees'], r['ex_leaves'],
        r['d1_files'], r['d1_ver'], r['d1_leaves'], (' (%d not verified)' % r['d1_not']) if r['d1_not'] else '', r['c5'],
        ' '.join(r['still']) + ((' (long run pending: %s)' % ' '.join(r['pending'])) if r['pending'] else '')))
open(os.path.join(HERE, 'f2_class_table.md'), 'w').write('\n'.join(L) + '\n')
json.dump(rows, open(os.path.join(HERE, 'f2_class_rows.json'), 'w'), indent=1)
tot = dict(classes=len(rows) - 1, float_closed=sum(1 for r in rows if r['closed'] == 8 and r['cls'] != '10,12,13,19'),
           exact8=sum(1 for r in rows if r['proved'] == 8), d1_8=sum(1 for r in rows if r['d1_files'] == 8 and r['d1_not'] == 0 and r['d1_ver'] == r['d1_leaves']),
           both8=sum(1 for r in rows if r['proved'] == 8 and r['d1_files'] == 8 and r['d1_not'] == 0),
           mismatch=[(r['cls'], r['ex_leaves'], r['d1_leaves']) for r in rows if r['proved'] == 8 and r['d1_files'] == 8 and r['ex_leaves'] != r['d1_leaves']])
print(json.dumps(tot))

# ---- one table of all classes near the known packing (f1's census and c5's list below 5.66) ----
l0 = {}
for x in csv.DictReader(open(os.path.join(SQ, 'c5_competitors', 'L0_status.csv'))):
    l0[x['u'].replace(' ', ',')] = (x['status'], x['checker_accepted'])
verd = {x['u'].replace(' ', ','): x['verdict'] for x in csv.DictReader(open(os.path.join(SQ, 'c5_competitors', 'class_list.csv')))}
byc = {r['cls']: r for r in rows}
allc = set(byc) | set(st)
out = ['| class | class side | kind (c5) | lemma trees closed, floating point | trees proved, exact check | trees with all leaves verified by d1 | exclusion certificate (c5 or c4) | status |',
       '|---|---|---|---|---|---|---|---|']
cnt = defaultdict(int)
for k in sorted(allc, key=lambda k: (side.get(k, 9), k)):
    r = byc.get(k)
    exc = st.get(k, '').startswith('excluded') or (l0.get(k, ('', ''))[1] == 'yes' and l0[k][0].startswith('closed'))
    fl8 = r['closed'] if r else None
    pr = r['proved'] if r else 0
    dv = (r['d1_files'] if r and r['d1_not'] == 0 else 0)
    if k == '10,12,13,19':
        status = 'closed by pieces (6 direct trees and 71 pieces of f1 proved, 16 bins by h1 certificate accepted by two checkers)'
    elif r and pr == 8 and dv == 8:
        status = 'closed: lemma trees, exact, independent leaves'
    elif r and pr == 8:
        status = 'closed: lemma trees, exact'
    elif exc:
        status = 'closed: exclusion certificate'
    elif r and fl8 == 8 and r['trees'] == 8:
        status = 'closed in floating point only'
    elif r:
        status = 'open (%d of 8 trees closed)' % fl8
    else:
        status = 'open (not run by f2)'
    cnt[status.split(' (')[0]] += 1
    out.append('| (%s) | %s | %s | %s | %d | %d | %s | %s |' % (k, '%.7f' % side[k] if k in side else '', verd.get(k, 'family (census)'),
                                                         '' if fl8 is None else '%d of %d' % (fl8, r['trees']), pr, dv, 'yes' if exc else '', status))
open(os.path.join(HERE, 'f2_all_classes.md'), 'w').write('\n'.join(out) + '\n')
print(json.dumps(dict(cnt)))
