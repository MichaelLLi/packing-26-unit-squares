"""cb_tgen.py CLASS ATTEMPTDIR -- write the Lean sources of one tree class with the clone's generators.

1. description: mk_desc.py SPEC CERTDIR desc.txt (CERTDIR holds links to the certificates of the class regenerated
   in this run), or the description that mk_stage.py wrote ($R/trees/stage/CLASS.desc);
2. modules: gen_class_facts.py desc.txt src, or GEN_SPLIT=n gen_class_facts_split.py desc.txt src;
3. the TREE and EXCL lines of the generator output are compared with the generator manifest of the records
   (lean_facts/records/trees_L5/manifest/CLASS.txt): module, tree, corner, group, common cuts, rest, SHA-256, name;
4. trees checked in pieces: split_tree.py src MODULE OUT MAXSTEPS, then bundle_tree.py OUT MODULE SMALL BUNDLE KEEP
   TreeFacts CAP when the tree has bundles; the modules and texts of OUT are put into src;
5. every module of the class in lean_facts/sources/trees_L5 is compared byte for byte with the module written here.
The class passes when every step exits with 0, the lines of 3 are equal and every module of 5 is equal.
Writes ATTEMPTDIR/tgen.json.  The work folder is $R/trees/cls/CLASS (an older one is renamed, not deleted).
"""
import os, sys, json, re, shutil, subprocess, hashlib, filecmp

R = os.environ['R']; H = os.environ['H']; REPO = os.path.join(R, 'repo')
cls, ad = sys.argv[1], sys.argv[2]
info = json.load(open(os.path.join(H, 'plan', 'tree_classes.json')))[cls]
plan = json.load(open(os.path.join(H, 'plan', 'tree_plan.json')))[cls]
T5 = os.path.join(REPO, 'lean_facts', 'tools', 'trees_L5'); LT = os.path.join(REPO, 'lean', 'tools')
STORED = os.path.join(REPO, 'lean_facts', 'sources', 'trees_L5')
W = os.path.join(R, 'trees', 'cls', cls)
res = dict(cls=cls, desc=info['desc'], generator=info['generator'], steps=[])
if os.path.exists(W):
    k = 1
    while os.path.exists('%s.old%d' % (W, k)):
        k += 1
    os.rename(W, '%s.old%d' % (W, k)); res['renamed_old_folder'] = '%s.old%d' % (cls, k)
os.makedirs(W)


def run(name, argv, env=None, cwd=W):
    e = dict(os.environ); e.update(env or {})
    p = subprocess.run(argv, cwd=cwd, env=e, capture_output=True, text=True)
    open(os.path.join(ad, 'tgen_%s.out' % name), 'w').write(p.stdout + p.stderr)
    res['steps'].append(dict(step=name, cmd=' '.join(argv), env=env or {}, exit=p.returncode))
    print('STEP', name, 'exit', p.returncode, ' '.join(argv), flush=True)
    if p.returncode != 0:
        print((p.stdout + p.stderr)[-3000:])
    return p


def done(ok):
    res['ok'] = ok
    json.dump(res, open(os.path.join(ad, 'tgen.json'), 'w'), indent=1)
    print('TGEN', cls, 'ok' if ok else 'FAILED', json.dumps({k: v for k, v in res.items() if k not in ('steps', 'source_compare_detail')})[:2000])
    sys.exit(0 if ok else 1)


desc = os.path.join(W, 'desc.txt')
if info['desc'] == 'mk_desc':
    cd = os.path.join(W, 'certs'); os.makedirs(cd)
    for e in plan:
        assert e['kind'] in ('f1', 'f2'), e
        os.symlink(os.path.join(R, 'trees', 'certs', e['file']), os.path.join(cd, e['file']))
    spec = os.path.join(REPO, 'endgame' if info['spec_kind'] == 'f1' else 'trees_f2', 'specs', info['spec'])
    if run('mk_desc', [sys.executable, os.path.join(T5, 'mk_desc.py'), spec, cd, desc]).returncode != 0:
        done(False)
else:
    shutil.copy(os.path.join(R, 'trees', 'stage', cls + '.desc'), desc)
res['desc_sha256'] = hashlib.sha256(open(desc, 'rb').read()).hexdigest()
src = os.path.join(W, 'src')
if info['generator'] == 'split':
    p = run('generator', [sys.executable, os.path.join(T5, 'gen_class_facts_split.py'), desc, src], env=dict(GEN_SPLIT=str(info['split_n'])))
else:
    p = run('generator', [sys.executable, os.path.join(T5, 'gen_class_facts.py'), desc, src])
open(os.path.join(W, 'gen.out'), 'w').write(p.stdout)
if p.returncode != 0:
    done(False)


def tree_lines(text):
    out = []
    for ln in text.splitlines():
        w = ln.split()
        if w and w[0] in ('TREE', 'EXCL'):
            out.append(' '.join(w))
    return out


got = tree_lines(p.stdout)
want = tree_lines(open(os.path.join(REPO, 'lean_facts', 'records', 'trees_L5', 'manifest', cls + '.txt'), encoding='utf-8').read())
res['tree_lines'] = len(got); res['tree_lines_recorded'] = len(want); res['tree_lines_equal'] = got == want
if got != want:
    res['tree_lines_first_difference'] = [x for x in zip(got, want) if x[0] != x[1]][:3] or [got[len(want):][:2], want[len(got):][:2]]
for pc in info['pieces']:
    m = pc['module']; out = os.path.join(W, 't_' + m)
    os.makedirs(os.path.join(out, 'TreeFacts')); os.makedirs(os.path.join(out, 'split'))
    if run('split_' + m, [sys.executable, os.path.join(LT, 'split_tree.py'), src, m, out, str(pc['max'])]).returncode != 0:
        done(False)
    ba = pc.get('bundle_args')
    if ba:
        keep = ','.join(map(str, ba['keep'])) or '-'
        if run('bundle_' + m, [sys.executable, os.path.join(LT, 'bundle_tree.py'), out, m, str(ba['small']), str(ba['bundle']), keep, 'TreeFacts', str(ba['cap'])]).returncode != 0:
            done(False)
    for sub in ('TreeFacts', 'split'):
        for f in os.listdir(os.path.join(out, sub)):
            shutil.copy(os.path.join(out, sub, f), os.path.join(src, sub, f))
# 5. byte comparison with the stored sources
stored_tf = sorted(f for f in os.listdir(os.path.join(STORED, 'TreeFacts')) if f.startswith(cls + '_'))
mine_tf = sorted(os.listdir(os.path.join(src, 'TreeFacts')))
cmp = dict(equal=[], different=[], missing=[], extra=sorted(set(mine_tf) - set(stored_tf)))
for f in stored_tf:
    a = os.path.join(src, 'TreeFacts', f)
    if not os.path.exists(a):
        cmp['missing'].append(f)
    elif filecmp.cmp(a, os.path.join(STORED, 'TreeFacts', f), shallow=False):
        cmp['equal'].append(f)
    else:
        cmp['different'].append(f)
a = os.path.join(src, 'TreeClass', cls + '.lean')
cls_equal = os.path.exists(a) and filecmp.cmp(a, os.path.join(STORED, 'TreeClass', cls + '.lean'), shallow=False)
res['source_compare'] = dict(stored_modules=len(stored_tf) + 1, equal=len(cmp['equal']) + int(cls_equal), different=cmp['different'] + ([] if cls_equal else ['TreeClass/' + cls + '.lean']),
                             missing=cmp['missing'], extra_written=cmp['extra'])
# texts that the modules include must exist
inc = []
for f in stored_tf:
    t = open(os.path.join(src, 'TreeFacts', f), encoding='utf-8').read() if os.path.exists(os.path.join(src, 'TreeFacts', f)) else ''
    for x in re.findall(r'include_str "\.\./split/([^"]+)"', t):
        if not os.path.exists(os.path.join(src, 'split', x)):
            inc.append(x)
res['missing_texts'] = inc[:20]; res['n_missing_texts'] = len(inc)
res['split_bytes'] = sum(os.path.getsize(os.path.join(src, 'split', f)) for f in os.listdir(os.path.join(src, 'split')))
ok = res['tree_lines_equal'] and not res['source_compare']['different'] and not res['source_compare']['missing'] and not inc
done(ok)
