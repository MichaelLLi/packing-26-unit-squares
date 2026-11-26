"""Final count for the board L0 = 28107/5000 (agent c4).
Sources: c1's records (cheap levels, copied to ../c1_records), c4's records (../runs), and c5's combined status
file (c5_competitors/L0_status.csv) for classes that c5 closed.  Each class is counted once, in this order:
closed by an accepted record of c1 or c4 (checked by summarize.py's rule), closed by c5 (status file, checker_accepted=yes),
handed to the lemma argument (handed_all.json: 42 named classes and g1's smallest side below 5.63),
c5's or f2's from the start (c5 class_list verdict forced family or competitor), open after c4's levels, not yet run."""
import json, csv, collections, sys
sys.path.insert(0, '.')
from summarize import summarize
res, recs, openc = summarize('cfg_c4_L0.json', ['../c1_records', '../runs'], verbose=False)
c1 = {}
import glob
for f in glob.glob('../c1_records/*.jsonl'):
    for ln in open(f):
        r = json.loads(ln); c1[r['idx']] = r
R = sorted(i for i, r in c1.items() if not r['closed'])
c4 = {}
for f in glob.glob('../runs/*.jsonl'):
    for ln in open(f):
        r = json.loads(ln)
        if r['idx'] not in c4 or (r['closed'] and not c4[r['idx']]['closed']): c4[r['idx']] = r
st = {int(r['class_id']): r for r in csv.DictReader(open('../../c5_competitors/L0_status.csv'))}
hand = set(json.load(open('handed_all.json')))
c5own = set(int(r['class_id']) for r in csv.DictReader(open('../../c5_competitors/class_list.csv'))
            if r['verdict'] in ('forced family', 'competitor', 'family (side U)')) - hand
side = {int(r['class_id']): float(r['smallest_side']) for r in csv.DictReader(open('../../g1_class_search/class_table.csv'))}
openset = set(openc)
cat = collections.OrderedDict((k, []) for k in ['closed c4', 'closed c5', 'handed lemma', 'c5/f2 from start', 'open after c4 levels', 'not yet run'])
for i in R:
    if i not in openset and i in c4: cat['closed c4'].append(i)
    elif i not in openset: cat['closed c4'].append(i)
    elif i in st and st[i]['checker_accepted'] == 'yes' and 'closed' in st[i]['status']: cat['closed c5'].append(i)
    elif i in hand: cat['handed lemma'].append(i)
    elif i in c5own: cat['c5/f2 from start'].append(i)
    elif i in c4: cat['open after c4 levels'].append(i)
    else: cat['not yet run'].append(i)
lv = collections.Counter(c4[i]['level'] for i in cat['closed c4'] if i in c4 and c4[i]['closed'])
print(json.dumps({k: v for k, v in res.items() if k in ('records', 'closed', 'bylevel', 'open', 'missing', 'subsets_covered', 'subsets_total', 'cpu_hours', 'engine_hours', 'checker_hours')}))
print('c1 records', len(c1), 'R', len(R), {k: len(v) for k, v in cat.items()}, 'c4 levels of closures', dict(lv))
c4cpu = sum(r.get('wall', 0) for r in c4.values()) / 3600
print('c4 records', len(c4), 'c4 wall hours (CPU)', round(c4cpu, 1))
print('rejected checks in c4 records', sum(1 for r in c4.values() for t in r['tries'] if t.get('check') not in (None, 'ACCEPT')))
for k in ('open after c4 levels', 'not yet run'):
    for i in cat[k]:
        r = c4.get(i)
        print(k, i, c1[i]['U'], 'side', side.get(i), 'tries', [(t['level'], t['result'], t.get('nodes')) for t in r['tries']] if r else None, 'c5 status', st.get(i, {}).get('status'))
json.dump({k: v for k, v in cat.items()}, open('../final_categories.json', 'w'))
