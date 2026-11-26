"""Worklist of the certificates with splits > 0 on boards 1113/200, 279/50 and 28/5 (helper e2a of agent e2).

Usage: python mkwork.py C1OUT E1DIR OUT.json [seconds_per_task]

A certificate enters the worklist if c1's record of the class (last try of the closed record) has splits > 0 in its
checker line.  From c1's record I take generator-side facts only: idx, U, level, sha256, steps, nodes, and the two
counters splits and memo.  As a cross-check the same selection is made from e1's records (splits > 0 in the e1check
line); the two selections must be equal.  Priority: the classes with memo > 0 first (279/50, then 28/5), then the
rest of 279/50, the rest of 28/5 (deep), the 3 last classes of 28/5, and board 1113/200.  Classes are packed into
tasks of about `seconds_per_task` estimated seconds; field `task` is the 1-based array index.
"""
import sys, json, glob, os, re
C1, E1, OUT = sys.argv[1:4]
PER = float(sys.argv[4]) if len(sys.argv) > 4 else 1500.0
BOARDS = [  # tag, board, cfg json name, cfg txt name, c1 glob, e1 globs
    ('s558', '279/50', 'n26rows_279_50', 'n26rows_279_50', 's558_*.jsonl', ['s558_p*.jsonl']),
    ('s560deep', '28/5', 'n26rows_28_5_deep', 'n26rows_28_5_deep', 's560deep_*.jsonl', ['s560deep_p*.jsonl']),
    ('s560last', '28/5', 'n26rows_28_5_last', 'n26rows_28_5_deep', 's560last_*.jsonl', ['s560last_p*.jsonl']),
    ('s565', '1113/200', 'n26rows_1113_200', 'n26rows_1113_200', 's565_*.jsonl', ['s565_p*.jsonl', 's565_q*.jsonl', 's565_r*.jsonl', 's565r_p*.jsonl']),
]

def cnt(s, key):
    m = re.search(r'(?:^| )%s=(\d+)' % key, s or '')
    return int(m.group(1)) if m else None

work = {}; summ = {}
for tag, board, cfg, cfgtxt, c1g, e1g in BOARDS:
    recs = {}
    for f in sorted(glob.glob(os.path.join(C1, c1g))):
        for ln in open(f, errors='replace'):
            try:
                r = json.loads(ln)
            except Exception:
                continue
            if r['idx'] not in recs or (r['closed'] and not recs[r['idx']]['closed']):
                recs[r['idx']] = r
    sel = []
    for idx in sorted(recs):
        r = recs[idx]
        if not r['closed']:
            continue
        t = r['tries'][-1]
        sp = cnt(t.get('checker'), 'splits')
        if sp is None or sp == 0:
            continue
        sel.append(dict(tag=tag, board=board, cfg=cfg, cfgtxt=cfgtxt, idx=idx, U=r['U'], level=r['level'], sha256=t.get('sha256'), steps=t.get('steps'),
                        c1_nodes=t.get('nodes'), c1_splits=sp, c1_memo=cnt(t['checker'], 'memo'), c1_etime=t.get('etime')))
    # cross-check with e1's records
    e1 = {}
    for d in ('out', 'grid_out/out'):
        for g in e1g:
            for f in sorted(glob.glob(os.path.join(E1, d, g))):
                for ln in open(f, errors='replace'):
                    try:
                        r = json.loads(ln)
                    except Exception:
                        continue
                    if r.get('verdict') == 'ACCEPT' or r['idx'] not in e1:
                        e1[r['idx']] = r
    e1sel = {i: cnt(r.get('line'), 'splits') for i, r in e1.items() if (cnt(r.get('line'), 'splits') or 0) > 0}
    c1sel = {c['idx']: c['c1_splits'] for c in sel}
    for c in sel:
        r = e1.get(c['idx'], {})
        c['e1prev_splits'] = cnt(r.get('line'), 'splits'); c['e1prev_level'] = r.get('level'); c['e1prev_etime'] = r.get('etime')
    summ[tag] = dict(c1_closed=sum(1 for r in recs.values() if r['closed']), c1_with_splits=len(sel), c1_with_splits_and_memo=sum(1 for c in sel if c['c1_memo']),
                     e1_records=len(e1), e1_with_splits=len(e1sel), same_selection=(set(e1sel) == set(c1sel)), same_split_counts=(e1sel == c1sel),
                     same_level=all(c['e1prev_level'] == c['level'] for c in sel), steps=sum(c['steps'] for c in sel))
    work[tag] = sel
order = ([c for c in work['s558'] if c['c1_memo']] + [c for c in work['s560deep'] if c['c1_memo']] + [c for c in work['s558'] if not c['c1_memo']]
         + [c for c in work['s560deep'] if not c['c1_memo']] + work['s560last'] + work['s565'])
# estimated seconds per class: engine + e1check (0.054 ms per cut) + sqcheck_pool (0.99 ms per cut), both measured in the test job on class 13740 of board 279/50
task = 1; acc = 0.0
for pos, c in enumerate(order):
    est = (c.get('c1_etime') or 30) * 1.2 + c["steps"] * (0.99e-3 + 0.054e-3) + 3
    c['est'] = round(est, 1); c['flagged'] = bool(c['c1_memo']); c['pos'] = pos
    if acc > 0 and acc + est > PER:
        task += 1; acc = 0.0
    c['task'] = task; acc += est
json.dump(order, open(OUT, 'w'))
print(json.dumps(summ, indent=1))
print('total', len(order), 'flagged', sum(c['flagged'] for c in order), 'tasks', task, 'estimated hours', round(sum(c['est'] for c in order) / 3600, 1))
import collections
tt = collections.defaultdict(float)
for c in order: tt[c['task']] += c['est']
print('task minutes min/max', round(min(tt.values()) / 60, 1), round(max(tt.values()) / 60, 1), 'last flagged task', max(c['task'] for c in order if c['flagged']))
