"""make_manifest.py -- recheck_manifest.csv and grids/ for the independent checker (agent c5).

One line per class with an accepted certificate of agent c5 on the board L0: the sound closures of records/closed_c5.jsonl
and the split certificates of records/pending_split_c5.json, which only checker_fast accepted (column evidence).  Everything needed to
regenerate the certificate is in the line and in the grid file it names; recheck_manifest.md describes the engine input.
cluster files: grids/<name>.txt, first line "K+1", then K+1 lines "p q" (breakpoints t = p/q of tan(theta/2)), exactly the
GRID block of the certificate header.  Shared grids have one file (u128, u270, b3, ...); a grid refined on the stuck node
of one class has the file class_<idx>_K<bins>.txt."""
import os, json, csv, hashlib
import c5lib
HERE = os.path.dirname(os.path.abspath(__file__))
GRID_HOME = '<HOME>/<USER>/sq26/c5'
os.makedirs(os.path.join(HERE, 'grids'), exist_ok=True)
rows = []; shared = {}
allrecs = [json.loads(ln) for ln in open(os.path.join(HERE, 'records', 'closed_c5.jsonl'))] + json.load(open(os.path.join(HERE, 'records', 'pending_split_c5.json')))
for r in allrecs:
    t = r['tries'][0]; spec = t['spec']; ei = r['engine_input']
    Q = r['grid_denominator']; ps = r['grid_breakpoints']; K = len(ps) - 1
    g = spec['grid']
    if g[0] == 'uniform':
        name = 'u%d' % g[1]
    elif g[0] == 'bands':
        name = {284: 'b3', 316: 'b1', 428: 'b2'}.get(K, 'bands%d' % K)
    else:
        name = 'class_%d_K%d' % (r['idx'], K)
    text = '%d\n' % (K + 1) + ''.join('%d %d\n' % (p, Q) for p in ps)
    path = os.path.join(HERE, 'grids', name + '.txt')
    if name in shared:
        assert shared[name] == text, name
    else:
        shared[name] = text
        with open(path, 'w', newline='\n') as f:
            f.write(text)
    cb = t.get('certbytes')
    import re
    m = re.search(r'splits=(\d+)', t.get('checker') or '')
    nspl = int(m.group(1)) if m else ((t['nodes'] or 1) - 1) // 2
    rows.append(dict(class_id=r['idx'], u1=r['U'][0], u2=r['U'][1], u3=r['U'][2], u4=r['U'][3], level=r['setting'],
                     engine=r['engine'], engine_binary_on_grid='%s/%s' % (GRID_HOME, r['engine']), engine_source='%s/%s.cpp' % (GRID_HOME, r['engine']), engine_source_sha256=r['engine_source_sha256'],
                     grid_file='grids/%s.txt' % name, grid_file_on_grid='%s/recheck/grids/%s.txt' % (GRID_HOME, name), bins=K,
                     maxnodes=ei['maxnodes'], mindepth='%.6g' % ei['mindepth'], wtheta='%.6g' % ei['wtheta'], maxsweeps=ei['maxsweeps'], pairmode=ei['pairmode'],
                     probe=ei['probe'], maxdepth=ei['maxdepth'] if ei['probe'] else '', probesweeps=ei['probesweeps'] if ei['probe'] else '',
                     expected_sha256=t['sha256'], certificate_bytes=cb if cb else '', cuts=t['steps'], nodes=t['nodes'], leaves=t['leaves'],
                     engine_seconds=t['etime'], checker_seconds=t['ctime'], record_file=r['source_file'], splits=nspl, source='c5', evidence=r.get('sound_by', '')))
rows.sort(key=lambda x: x['class_id'])
with open(os.path.join(HERE, 'recheck_manifest.csv'), 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
missing = sum(1 for x in rows if x['certificate_bytes'] == '')
print('manifest lines', len(rows), 'grid files', len(shared), 'lines without certificate size', missing, 'with a split', sum(1 for x in rows if x['splits'] > 0))
