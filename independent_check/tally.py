"""Tally of my re-check records for one board.  Usage: python tally.py LIST.json my_records_glob ..."""
import sys, json, glob, collections

lst = json.load(open(sys.argv[1])); want = {c['idx']: c for c in lst}
recs = {}; bad = 0; dup = 0
for g in sys.argv[2:]:
    for f in sorted(glob.glob(g)):
        for ln in open(f, errors='replace'):
            try:
                r = json.loads(ln)
            except Exception:
                bad += 1; continue
            if r.get('verdict') is None:
                continue
            if r['idx'] in recs:
                dup += 1
                if recs[r['idx']].get('verdict') == 'ACCEPT':
                    continue
            recs[r['idx']] = r
v = collections.Counter(r['verdict'] for r in recs.values())
eng = collections.Counter(r['engine'] for r in recs.values())
sha = collections.Counter(str(r.get('sha_ok')) for r in recs.values() if r['verdict'] in ('ACCEPT', 'REJECT'))
lev = collections.Counter((r['level'], r['verdict']) for r in recs.values())
et = sum(r.get('etime', 0) for r in recs.values()); ct = sum(r.get('ctime', 0) for r in recs.values())
mism = [i for i, r in recs.items() if list(r['U']) != list(want[i]['U'])] if all(i in want for i in recs) else ['records outside the list']
steps = [i for i, r in recs.items() if r.get('steps') != want[i].get('steps')] if not mism else []
fb = 0; filt = 0; cuts = 0; splits = 0
for r in recs.values():
    for tok in r.get('line', '').split():
        if tok.startswith('exact='): fb += int(tok[6:])
        if tok.startswith('filt='): filt += int(tok[5:])
        if tok.startswith('cuts='): cuts += int(tok[5:])
        if tok.startswith('splits='): splits += int(tok[7:])
print(json.dumps(dict(classes_in_list=len(lst), records=len(recs), missing=len(set(want) - set(recs)), unreadable_lines=bad, repeated=dup,
                      engine=dict(eng), verdicts=dict(v), sha_equal_to_c1=dict(sha), by_level_and_verdict=dict((str(k), n) for k, n in sorted(lev.items())),
                      U_differs_from_list=len(mism), steps_differ_from_c1=len(steps), engine_hours=round(et / 3600, 2), checker_hours=round(ct / 3600, 2),
                      cuts=cuts, splits=splits, overlap_inequalities_by_filter=filt, overlap_inequalities_exact=fb)))
for i, r in recs.items():
    if r['verdict'] != 'ACCEPT':
        print('NOT ACCEPTED', i, r['U'], r['level'], r['verdict'], r.get('line', '')[:200])
