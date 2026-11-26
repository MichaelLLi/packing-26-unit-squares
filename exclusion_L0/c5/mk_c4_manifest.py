"""mk_c4_manifest.py (runs on the cluster) -- manifest of c4's accepted certificates that contain a split, for the re-check with
e1check (agent c5, at the coordinator's request).  Reads <cluster work folder>/c4/out/*.jsonl and <cluster work folder>/c4/cfg_c4_L0.json (read only) and
writes recheck/c4_manifest.csv in the format of recheck_manifest.csv.  c4 uses c1's prove.py: the level of a record is the
index into the levels of the configuration; engine input defaults are those of prove.py (MINDEPTH 5e-4, WTHETA 0.6,
MAXSWEEPS 400, PAIRMODE 1, no probing)."""
import json, glob, os, csv, re, math
HOME = os.path.expanduser('<cluster work folder>')
cfg = json.load(open(HOME + '/c4/cfg_c4_L0.json'))
levels = cfg['levels']
rows = []; seen = set(); nosplit = 0
for f in sorted(glob.glob(HOME + '/c4/out/*.jsonl')):
    for l in open(f):
        try: r = json.loads(l)
        except Exception: continue
        if not r.get('closed') or r['idx'] in seen:
            continue
        t = r['tries'][-1]
        m = re.search(r'splits=(\d+)', t.get('checker') or '')
        spl = int(m.group(1)) if m else (((t.get('nodes') or 1) - 1) // 2)
        if spl == 0:
            nosplit += 1; continue
        seen.add(r['idx'])
        lev = levels[r['level']]; g = lev['grid']
        assert g[0] == 'uniform', g
        name = 'u%d' % g[1]
        gp = HOME + '/c5/recheck/grids/%s.txt' % name
        if not os.path.exists(gp):                      # c1's angle_grid(K, Q=4096)
            K = g[1]; Q = 4096
            ps = [round(math.tan(k * math.pi / (4 * K)) * Q) for k in range(K + 1)]; ps[0] = 0; ps[K] = Q
            open(gp, 'w').write('%d\n' % (K + 1) + ''.join('%d %d\n' % (p, Q) for p in ps))
        eng = lev.get('engine') or 'engine'
        rows.append(dict(class_id=r['idx'], u1=r['U'][0], u2=r['U'][1], u3=r['U'][2], u4=r['U'][3], level='c4 level %d: %s n%d' % (r['level'], name, lev.get('maxnodes', 1)),
                         engine=eng, engine_binary_on_grid=HOME + '/c4/' + eng, engine_source='', engine_source_sha256='',
                         grid_file='grids/%s.txt' % name, grid_file_on_grid=gp, bins=g[1], maxnodes=lev.get('maxnodes', 1), mindepth='%.6g' % lev.get('mindepth', 5e-4),
                         wtheta='%.6g' % lev.get('wtheta', 0.6), maxsweeps=400, pairmode=lev.get('pairmode', 1), probe=lev.get('probe', 0), maxdepth='', probesweeps='',
                         expected_sha256=t.get('sha256', ''), certificate_bytes='', cuts=t.get('steps'), nodes=t.get('nodes'), leaves=t.get('leaves'),
                         engine_seconds=t.get('etime'), checker_seconds=t.get('ctime'), record_file=os.path.basename(f), splits=spl, source='c4'))
rows.sort(key=lambda x: x['class_id'])
with open(HOME + '/c5/recheck/c4_manifest.csv', 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys()) if rows else ['class_id']); w.writeheader(); w.writerows(rows)
print('c4 closed records without a split: %d; with a split: %d' % (nosplit, len(rows)))
