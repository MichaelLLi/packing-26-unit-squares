"""Per-class table of my reproduction of f1's trees.  Usage: python f1_table.py CMP.json [CMP.json ...] RECORD_GLOB ..."""
import sys, json, glob, re, collections
MD = '--md' in sys.argv
cmpf = [a for a in sys.argv[1:] if a.endswith('.json') and 'cmp' in a]; globs = [a for a in sys.argv[1:] if a not in cmpf and a != '--md']
cmpd = {}
for f in cmpf:
    for t in json.load(open(f))['trees']:
        cmpd[t['chk']] = t
recs = {}
for g in globs:
    for f in sorted(glob.glob(g)):
        for ln in open(f):
            try: r = json.loads(ln)
            except Exception: continue
            if r.get('rec') == 'e1_gen_f1': recs[r.get('chk') or f] = r
T = collections.OrderedDict()
for chk, r in sorted(recs.items(), key=lambda x: (x[1]['unassigned'], x[0])):
    c = T.setdefault(tuple(r['unassigned']), collections.Counter())
    c['trees'] += 1; c['accept'] += r.get('verdict') == 'ACCEPT'; c['restricted'] += bool(r.get('header_restrictions'))
    m = {k: int(v) for k, v in re.findall(r'(cuts|splits|leaves|hleaves|rhalf|rbins)=(\d+)', r.get('e1check2', ''))}
    for k in ('cuts', 'splits', 'leaves', 'hleaves'): c[k] += m.get(k, 0)
    c['sels'] |= 0
    t = cmpd.get(chk)
    if t and t.get('leaf_compare') is not None:
        lc = t['leaf_compare']; c['cmp_trees'] += 1; c['cmp_leaves'] += lc.get('leaves', 0); c['cmp_equal'] += lc.get('leaves_equal', 0); c['tiles'] += lc.get('tiles', 0); c['tiles_equal'] += lc.get('tiles_equal', 0); c['notcont'] += lc.get('tiles_not_contained', 0)
        c['counts_same'] += bool(t.get('counts_same')); c['engine_same'] += bool(t.get('engine_same'))
    elif t:
        c['no_f1_chk'] += 1; c['engine_same'] += bool(t.get('engine_same'))
    c['etime'] += r.get('engine_time', 0); c['ctime'] += r.get('checker_time', 0)
if MD:
    print('| class | trees | accepted by my checker | with restrictions | exclusion leaves | containment leaves | leaves compared with f1 | leaves with all 26 tile domains equal |')
    print('|---|---|---|---|---|---|---|---|')
    tot = collections.Counter()
    for U, c in T.items():
        print('| (%s) | %d | %d | %d | %d | %d | %d | %d |' % (','.join(map(str, U)), c['trees'], c['accept'], c['restricted'], c['leaves'], c['hleaves'], c['cmp_leaves'], c['cmp_equal']))
        tot.update(c)
    print('| total | %d | %d | %d | %d | %d | %d | %d |' % (tot['trees'], tot['accept'], tot['restricted'], tot['leaves'], tot['hleaves'], tot['cmp_leaves'], tot['cmp_equal']))
    print('classes', len(T), 'classes with 8 or more trees', sum(1 for c in T.values() if c['trees'] >= 8), 'cuts', tot['cuts'], 'splits', tot['splits'], 'trees with f1 file', tot['cmp_trees'], 'counts same', tot['counts_same'], 'tile domains compared', tot['tiles'], 'equal', tot['tiles_equal'], 'not contained', tot['notcont'], 'engine same', tot['engine_same'], 'engine h %.1f checker h %.1f' % (tot['etime'] / 3600, tot['ctime'] / 3600))
    sys.exit(0)
print('| class | trees | accepted by e1check2 | with restrictions | cuts | splits | E leaves | H leaves | trees with an f1 leaf file | counts equal to f1 | H leaves compared | leaves with all 26 tile domains equal | tile domains not contained in f1 |')
print('|---|---|---|---|---|---|---|---|---|---|---|---|---|')
tot = collections.Counter()
for U, c in T.items():
    print('| (%s) | %d | %d | %d | %d | %d | %d | %d | %d | %d | %d | %d | %d |' % (','.join(map(str, U)), c['trees'], c['accept'], c['restricted'], c['cuts'], c['splits'], c['leaves'], c['hleaves'], c['cmp_trees'], c['counts_same'], c['cmp_leaves'], c['cmp_equal'], c['notcont']))
    tot.update(c)
print('| total | %d | %d | %d | %d | %d | %d | %d | %d | %d | %d | %d | %d |' % (tot['trees'], tot['accept'], tot['restricted'], tot['cuts'], tot['splits'], tot['leaves'], tot['hleaves'], tot['cmp_trees'], tot['counts_same'], tot['cmp_leaves'], tot['cmp_equal'], tot['notcont']))
print('tile domains compared', tot['tiles'], 'equal', tot['tiles_equal'], '| engine figures equal to f1 records', tot['engine_same'], '| engine h', round(tot['etime'] / 3600, 2), 'checker h', round(tot['ctime'] / 3600, 2))
