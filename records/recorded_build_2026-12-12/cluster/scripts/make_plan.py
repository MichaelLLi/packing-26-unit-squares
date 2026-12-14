"""make_plan.py -- the plan of the clean build, read from the repository only.

usage: python3 make_plan.py REPO OUTDIR

Writes to OUTDIR:
  tree_plan.json    class -> certificates named in its generator manifest (records/trees_L5/manifest/<class>.txt):
                    file, recorded SHA-256, kind f1/f2 (regenerated: spec and gen_f1.py options from
                    recheck/exact_value_tree_tasks.csv) or h1 (stored release file; a name that is not a stored
                    file is an alias of the stored file with the same digest, the link given by the column
                    stored_file of the tree task table or, failing that, by the digest)
  tree_classes.json class -> how its sources are written: description (mk_desc.py from one problem file, or
                    mk_stage.py), generator (gen_class_facts.py, or gen_class_facts_split.py with GEN_SPLIT=n when
                    the stored modules have _p modules), trees checked in pieces (split_tree.py MAXSTEPS, read from
                    the stored data module) and bundles (bundle_tree.py SMALL BUNDLE KEEP CAP: the arguments whose
                    partition rule gives the stored bundles, searched over the values the job scripts used)
  pilot_exc.json    the 50 exclusion facts of the pilot (seeded sample, random.Random(1114), by kind of record)
  pilot_tree.json   the tree class of the pilot
  h1_assets.json    the release assets and the digests documented in docs/REPLAY.md
"""
import csv, json, os, re, sys, random, collections

REPO, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
J = lambda *p: os.path.join(REPO, *p)
MAN = J('lean_facts', 'records', 'trees_L5', 'manifest')
SRC = J('lean_facts', 'sources', 'trees_L5')

# ---------------------------------------------------------------- certificates of the tree classes
tasks = list(csv.DictReader(open(J('recheck', 'exact_value_tree_tasks.csv'), encoding='utf-8')))
bychk = collections.defaultdict(list)
for t in tasks:
    bychk[t['chk'][:-4] + '.cert'].append(t)
h1sums = collections.OrderedDict()
for ln in open(J('records', 'h1_tree_certificates_SHA256SUMS.txt')):
    w = ln.split()
    if len(w) == 2:
        h1sums[w[1].lstrip('*')] = w[0]
bysha = collections.defaultdict(list)
for n, s in h1sums.items():
    bysha[s].append(n)
plan = collections.OrderedDict(); problems = []
classes = sorted(f[:-4] for f in os.listdir(MAN) if f.endswith('.txt') and not f.endswith('.pieces.txt'))
for cls in classes:
    files = collections.OrderedDict()
    for ln in open(os.path.join(MAN, cls + '.txt')):
        w = ln.split()
        if w and w[0] in ('TREE', 'EXCL') and 'sha256' in w:
            i = w.index('sha256'); files[w[i + 2]] = w[i + 1]
    ent = []
    for name, sha in files.items():
        e = dict(file=name, sha256=sha)
        if name in h1sums:
            e.update(kind='h1', stored=name, h1_digest_equal=h1sums[name] == sha)
            if h1sums[name] != sha:
                problems.append((cls, name, 'stored digest differs'))
        else:
            ts = bychk.get(name, [])
            cand = [t for t in ts if t['source'] in ('f1', 'f2') and t['cert_sha256'] == sha]
            if cand:
                t = cand[0]
                e.update(kind=t['source'], spec=t['spec'], gen_options=t['gen_options'], recorded_checker_s=t['recorded_checker_s'])
                if not t['gen_options']:
                    problems.append((cls, name, 'no gen_options'))
            else:
                st = sorted(set(t['stored_file'] for t in ts if t.get('stored_file')))
                st = [s for s in st if s in h1sums and h1sums[s] == sha] or sorted(bysha.get(sha, []))
                if st:
                    e.update(kind='h1', stored=st[0], alias=True, h1_digest_equal=True)
                else:
                    e['kind'] = 'MISSING'; problems.append((cls, name, 'no source'))
        ent.append(e)
    plan[cls] = ent
json.dump(plan, open(os.path.join(OUT, 'tree_plan.json'), 'w'), indent=1)

# ---------------------------------------------------------------- how the sources of each class are written
blocks = {}
for f in os.listdir(MAN):
    if f.endswith('.pieces.txt'):
        bl = []; cur = None
        for ln in open(os.path.join(MAN, f)):
            w = ln.rstrip('\n').split('\t')
            if w[0] == 'piece':
                cur = []; bl.append(cur); continue
            cur.append((int(w[0]), int(w[2]), int(w[3])))
        blocks[f[:-len('.pieces.txt')]] = bl


def partition(sizes, keep, small, bund, cap):
    bundles = []; cur = []; tot = 0
    for k in range(len(sizes)):
        if k in keep or sizes[k] >= small:
            continue
        if cap > 0:
            if cur and tot + sizes[k] > cap:
                bundles.append(cur); cur = []; tot = 0
            cur.append(k); tot += sizes[k]
            continue
        cur.append(k); tot += sizes[k]
        if tot >= bund:
            bundles.append(cur); cur = []; tot = 0
    if len(cur) >= 2 or (cap > 0 and cur):
        bundles.append(cur)
    return bundles


tf_all = sorted(f[:-5] for f in os.listdir(os.path.join(SRC, 'TreeFacts')))
info = collections.OrderedDict()
for cls in classes:
    mods = [m for m in tf_all if m.startswith(cls + '_')]
    kinds = collections.Counter(e['kind'] for e in plan[cls])
    specs = sorted(set((e['kind'], e['spec']) for e in plan[cls] if e['kind'] in ('f1', 'f2')))
    d = dict(modules=mods)
    if kinds.get('h1') or cls == 'C_10_12_13_19':
        d['desc'] = 'mk_stage'
    else:
        assert len(specs) == 1, (cls, specs)
        d['desc'] = 'mk_desc'; d['spec_kind'], d['spec'] = specs[0]
    pm = [m for m in mods if re.search(r'_g\d+_p\d+$', m)]
    if pm:
        n = max(open(os.path.join(SRC, 'TreeFacts', m + '.lean'), encoding='utf-8').read().count('\ndef r') for m in pm)
        d['generator'] = 'split'; d['split_n'] = n
    else:
        d['generator'] = 'joint'
    pieces = []
    for m in [x[:-2] for x in mods if x.endswith('_d')]:
        txt = open(os.path.join(SRC, 'TreeFacts', m + '_d.lean'), encoding='utf-8').read()
        mm = re.search(r'into\s+(\d+) pieces of at most (\d+) steps', txt)
        npieces, mx = int(mm.group(1)), int(mm.group(2))
        bmods = sorted((x for x in mods if re.match(re.escape(m) + r'_b\d+$', x)), key=lambda x: int(x.rsplit('_b', 1)[1]))
        bundles = []
        for x in bmods:
            t = open(os.path.join(SRC, 'TreeFacts', x + '.lean'), encoding='utf-8').read()
            bundles.append([int(y) for y in re.search(r'the pieces ([\d, ]+) of the tree', t).group(1).split(',')])
        p = dict(module=m, max=mx, pieces=npieces, bundles=bundles)
        if bundles:
            keep = sorted(set(range(npieces)) - set(k for b in bundles for k in b))
            cand = [b for b in blocks.get(cls, []) if len(b) == npieces]
            found = None
            for b in cand:
                sizes = [s + w for _, s, w in b]
                for cap in (0, 220000, 330000, 250000, 300000, 200000):
                    if partition(sizes, set(keep), 300000, 450000, cap) == bundles:
                        found = dict(small=300000, bundle=450000, keep=keep, cap=cap); break
                if found:
                    break
            if not found:
                problems.append((cls, m, 'no bundle arguments found'))
            p['bundle_args'] = found
        # a tree whose stored assembly was rewritten by bundle_tree.py with no bundle (every piece kept): run it with
        # KEEP = all pieces, which writes that text
        p['bundle_tool'] = 'bundle_tree.py' in open(os.path.join(SRC, 'TreeFacts', m + '.lean'), encoding='utf-8').read()
        if p['bundle_tool'] and not bundles:
            p['bundle_args'] = dict(small=300000, bundle=450000, keep=list(range(npieces)), cap=0)
        pieces.append(p)
    d['pieces'] = pieces
    info[cls] = d
json.dump(info, open(os.path.join(OUT, 'tree_classes.json'), 'w'), indent=1)

# ---------------------------------------------------------------- pilot
last = collections.OrderedDict()
for ln in open(J('lean_facts', 'records', 'exclusion_L3', 'facts_master.tsv')):
    w = ln.rstrip('\n').split('\t')
    if len(w) >= 7:
        last[w[0]] = w
lc = {'C_%s_%s_%s_%s' % (r['u1'], r['u2'], r['u3'], r['u4']): r for r in csv.DictReader(open(J('data', 'lean_certificates_28107_5000.csv')))}
tk = {'C_%s_%s_%s_%s' % (r['u1'], r['u2'], r['u3'], r['u4']): r for r in csv.DictReader(open(J('recheck', 'exact_value_tasks.csv')))}
strata = collections.defaultdict(list)
for case, w in last.items():
    src = lc[case]['lean_certificate_source']
    if src.startswith('c5 manifest'):
        s = 'other certificate: c5 manifest'
    elif src.startswith('re-check job list'):
        s = 'other certificate: mL0_full'
    else:
        s = 'case table, stream ' + tk[case]['stream']
    lean_s = float(w[5] or 1e9)
    strata[s].append((case, lean_s))
want = {'other certificate: c5 manifest': 5, 'other certificate: mL0_full': 3, 'case table, stream c4': 5,
        'case table, stream c5manifest': 5, 'case table, stream c1': 32}
rnd = random.Random(1114); pilot = []; pinfo = {}
for s in sorted(want):
    pool = sorted(c for c, l in strata[s] if l <= 1200) or sorted(c for c, l in strata[s])
    pick = rnd.sample(pool, min(want[s], len(pool)))
    pilot += pick; pinfo[s] = dict(n_cases=len(strata[s]), n_pool=len(pool), picked=pick)
json.dump(pilot, open(os.path.join(OUT, 'pilot_exc.json'), 'w'), indent=1)
json.dump(pinfo, open(os.path.join(OUT, 'pilot_exc_strata.json'), 'w'), indent=1)
# tree class of the pilot: a class of one problem file of f1 without pieces, the smallest recorded wall time
recs = list(csv.DictReader(open(J('lean_facts', 'records', 'trees_L5', 'fact_records.tsv'), encoding='utf-8'), delimiter='\t'))
wall = collections.Counter()
for r in recs:
    wall[r['class']] += float(r['wall_seconds'])
cands = [c for c in classes if info[c]['desc'] == 'mk_desc' and info[c]['spec_kind'] == 'f1' and info[c]['generator'] == 'joint' and not info[c]['pieces']]
pc = min(cands, key=lambda c: (wall[c], c))
json.dump([pc], open(os.path.join(OUT, 'pilot_tree.json'), 'w'))
json.dump(dict(archives={'h1_tree_certificates_part1.tar.xz': 'a593f7692f4571f2870807cebf1629b5df0b67889fa2aff85e782dcd34f7e329',
                         'h1_tree_certificates_part2.tar.xz': 'f376b9f503fde6c5ae78f76a0a059aa827c549c5c27213816fdd1f643ebc78ab',
                         'h1_tree_certificates_SHA256SUMS.txt': 'a955129a09015cdfd1aacbb07ed1ccbf3ef0453ca0d8d4c7485afe9054ae488e'},
               source='docs/REPLAY.md table of the release h1-trees-2026-12-11'),
          open(os.path.join(OUT, 'h1_assets.json'), 'w'), indent=1)
cnt = collections.Counter(e['kind'] for v in plan.values() for e in v)
print('classes', len(plan), 'certificate entries', sum(len(v) for v in plan.values()), dict(cnt),
      'aliases', sum(1 for v in plan.values() for e in v if e.get('alias')))
print('distinct regenerated files', len(set(e['file'] for v in plan.values() for e in v if e['kind'] in ('f1', 'f2'))))
print('desc', dict(collections.Counter(d['desc'] for d in info.values())), 'generator', dict(collections.Counter(d['generator'] for d in info.values())),
      'trees in pieces', sum(len(d['pieces']) for d in info.values()), 'bundled', sum(1 for d in info.values() for p in d['pieces'] if p['bundles']))
print('pilot exclusion', len(pilot), {s: len(v['picked']) for s, v in pinfo.items()}, 'pilot tree class', pc, 'recorded wall s', wall[pc])
print('modules', sum(len(d['modules']) for d in info.values()))
for p in problems:
    print('PROBLEM', p)
print('problems', len(problems))
