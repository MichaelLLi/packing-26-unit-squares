"""Final count for L0 with the split rule of 12:05 (agent c4).  Every class of R (open in c1's records) counted once."""
import json, glob, csv, collections
c1 = {}
for f in glob.glob('../c1_records/*.jsonl'):
    for ln in open(f):
        r = json.loads(ln); c1[r['idx']] = r
R = sorted(i for i, r in c1.items() if not r['closed'])
c4 = {}
for f in glob.glob('../runs/*.jsonl'):
    for ln in open(f):
        r = json.loads(ln)
        if r['idx'] not in c4 or (r['closed'] and not c4[r['idx']]['closed']): c4[r['idx']] = r
e1ok = set()
for f in glob.glob('../runs_e1test/*.jsonl'):
    for ln in open(f):
        r = json.loads(ln)
        t = r['tries'][-1]
        if r['closed'] and t.get('e1check', '').startswith('ACCEPT') and t['sha256'] == c4[r['idx']]['tries'][-1]['sha256']: e1ok.add(r['idx'])
st = {int(r['class_id']): r for r in csv.DictReader(open('../../c5_competitors/L0_status.csv'))}
hand = set(json.load(open('handed_all.json')))
c5own = set(int(r['class_id']) for r in csv.DictReader(open('../../c5_competitors/class_list.csv'))
            if r['verdict'] in ('forced family', 'competitor', 'family (side U)')) - hand
def ok(t):  # summarize.py's rule
    used = set()
    for tok in t.get('checker', '').split():
        if tok.startswith('used='): used = set(int(x) for x in tok[5:].split(',') if x)
    return t.get('check') == 'ACCEPT' and used
cat = collections.OrderedDict((k, []) for k in ['c4 no split', 'c4 split, e1check accepted', 'c4 split, checker_fast only',
      'c5 accepted (no split or e1check)', 'c5 checker_fast only', 'handed lemma', 'c5/f2 from start', 'open after c4 levels', 'not yet run'])
for i in R:
    r = c4.get(i); s = st.get(i, {})
    s5 = s.get('status', ''); a5 = s.get('checker_accepted', '')
    if r and r['closed'] and ok(r['tries'][-1]):
        if r['level'] == 0: cat['c4 no split'].append(i)
        elif i in e1ok or ('c5' in s5 and a5.startswith('yes')): cat['c4 split, e1check accepted'].append(i)
        else: cat['c4 split, checker_fast only'].append(i)
    elif s5.startswith('closed') and a5.startswith('yes'): cat['c5 accepted (no split or e1check)'].append(i)
    elif s5.startswith('closed') or 'checker_fast only' in a5: cat['c5 checker_fast only'].append(i)
    elif i in hand: cat['handed lemma'].append(i)
    elif i in c5own or 'f2' in s5: cat['c5/f2 from start'].append(i)
    elif r: cat['open after c4 levels'].append(i)
    else: cat['not yet run'].append(i)
nyr = collections.Counter(st.get(i, {}).get('status', 'not in c5 file') for i in cat['not yet run'])
print('c1 records', len(c1), 'of 13755; c1 closed', len(c1) - len(R), '; R', len(R))
print({k: len(v) for k, v in cat.items()}); print('not yet run, c5 status:', dict(nyr))
print('c4 records', len(c4), 'closed', sum(r['closed'] for r in c4.values()), 'wall h', round(sum(r.get('wall', 0) for r in c4.values()) / 3600, 1),
      'rejects', sum(1 for r in c4.values() for t in r['tries'] if t.get('check') not in (None, 'ACCEPT')))
nodes = collections.Counter(c4[i]['tries'][-1]['nodes'] for i in cat['c4 split, e1check accepted'] + cat['c4 split, checker_fast only'])
print('split closures nodes', sorted(nodes.items()))
json.dump(cat, open('../final_categories.json', 'w'))
