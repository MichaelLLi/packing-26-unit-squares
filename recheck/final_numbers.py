"""Print the figures of RESULTS.md from the tables of agent e2 (run after refresh.sh).  Usage: python final_numbers.py"""
import collections, csv, glob, json, os, re
E = r'D:\square_packing\sq26\e2_recheck'
s = json.load(open(os.path.join(E, 'trees_summary.json')))
print('== trees (e1check2)')
for k in ('f1', 'f2', 'h1'):
    print(k, {a: s[k][a] for a in ('certificates', 'verdicts', 'classes', 'H_leaves', 'E_leaves', 'splits', 'cuts', 'with_restriction_lines', 'with_splits', 'sha_in_producer_record')})
print('not accepted:', s['not_accepted'])
print('leaf files:', {k: (v if not isinstance(v, list) else (len(v), v[:5])) for k, v in s['leaf_files'].items()})
rows = list(csv.DictReader(open(os.path.join(E, 'trees_e1check2.csv'))))
print('rows', len(rows), 'distinct files', len(set(r['cert_sha256'] for r in rows)), 'classes', len(set(r['cls'] for r in rows)))
print('rows with a note:', [(r['chk'], r['note'].strip()) for r in rows if r['note'].strip()])
print('chk_e1 files:', len(os.listdir(r'D:\square_packing\sq26\e1_checker\chk_e1')))
print('== cover (cover_bins.py)')
cb = list(csv.DictReader(open(os.path.join(E, 'cover_bins.csv'))))
print(collections.Counter(r['status'] for r in cb))
print('covered by source:', collections.Counter(r['source'] for r in cb if r['status'].startswith('covered')))
for r in cb:
    if not r['status'].startswith('covered') or r['cls'] in ('(5,13,14,22)', '(7,15,16,19)', '(10,12,13,19)'):
        print(' ', r['cls'], '|', r['status'], '| certificates', r['accepted_certificates'], '| tiles', r['restricted_tiles'], '| atoms', r['atoms'], '| not covered', r['atoms_not_covered'], '|', r['first_atom_not_covered'][:300])
for c in ('(5,13,14,22)', '(7,15,16,19)'):
    rs = [r for r in rows if r['cls'] == c]
    st = collections.defaultdict(list)
    for r in rs:
        st[(r['corner'], r['group'])].append((r['piece'] if r['restriction_lines'] else 'whole class') + (' [excl]' if r['H_leaves'] == '0' else ''))
    print(' ', c, 'accepted certificates by statement:', {','.join(k): v for k, v in sorted(st.items())})
print('== board L0')
t = json.load(open(os.path.join(E, 'L0_tally.json')))
print({k: v for k, v in t.items() if k != 'records_not_as_expected'}); print('records not as expected:', t['records_not_as_expected'])
L = list(csv.DictReader(open(os.path.join(E, 'L0_classes.csv'))))
print(collections.Counter(r['group'] for r in L))
print('trees by source:', collections.Counter(r['trees_source'] for r in L if r['group'] == 'trees'))
print('excluded with a split, by source:', collections.Counter(r['exclusion_source'] for r in L if r['group'] == 'excluded' and r['exclusion_splits'] not in ('', '0', 'None')))
print('excluded and also covered by trees:', len([r for r in L if r['group'] == 'excluded' and r['trees_source']]), [r['cls'] for r in L if r['group'] == 'excluded' and r['trees_source']])
print('pieces:', [r['cls'] for r in L if r['group'] == 'pieces'])
nei = [r for r in L if r['group'] == 'neither']
print('neither:', len(nei), 'by holder', collections.Counter(r['held_closed_by'] for r in nei)); print('neither list:', [r['cls'] for r in nei][:60])
c5 = []
for f in glob.glob(os.path.join(E, 'grid', 'e2', 'L0', 'out', 'c5*_p*.jsonl')):
    for ln in open(f):
        try:
            c5.append(json.loads(ln))
        except Exception:
            pass
ids = set(r['class_id'] for r in c5)
print('== c5: records', len(c5), 'classes', len(ids), collections.Counter((r.get('verdict'), r.get('sha_ok'), r.get('used_is_complement_of_U'), 'split' if r['splits_in_manifest'] > 0 else 'no split') for r in c5))
if c5:
    b = max(c5, key=lambda r: r.get('bytes', 0)); print('largest:', {k: b.get(k) for k in ('class_id', 'U', 'K', 'bytes', 'etime', 'ctime', 'max_rss_children_MB', 'verdict', 'sha_ok')})
    print('hours: engine', round(sum(r.get('etime', 0) for r in c5) / 3600, 1), 'e1check', round(sum(r.get('ctime', 0) for r in c5) / 3600, 1), '| largest memory MB', max(r.get('max_rss_children_MB', 0) for r in c5))
    man = list(csv.DictReader(open(r'D:\square_packing\sq26\c5_competitors\recheck_manifest.csv')))
    print('manifest rows', len(man), 'not yet recorded', len([r for r in man if int(r['class_id']) not in ids]))
st = os.path.join(E, 'grid', 'e2', 'state', 'state.txt')
if os.path.exists(st):
    print('== Grid state'); print(open(st).read()[:1800])
