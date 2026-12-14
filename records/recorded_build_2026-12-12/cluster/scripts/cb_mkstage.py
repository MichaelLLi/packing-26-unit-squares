"""cb_mkstage.py ATTEMPTDIR -- descriptions of the tree classes written by mk_stage.py (classes of agent h1 and
class (10,12,13,19)), from the clone's lean_facts/tools/trees_L5/mk_stage.py.

mk_stage.py is a script of the PC with its paths written in: the four paths (e2's table, h1's records, the list
of classes, the cluster folder) are replaced by the clone's files and this run's folders, and its last section
(the plan of the 50 classes, which reads a task list that is not in the repository and writes only
classes_plan.tsv) is cut.  Every replacement must match exactly once.  The certificate folders that the script
names are made of links:  $R/trees/gh/h1/certs/<name> -> the stored file of the release (the 177 files, and the
24 names that are aliases of a stored file with the same digest), $R/trees/gh/l5_prod/certs/C_7_15_16_19/<name>
for the three files the script takes from there, and $R/trees/gh/l5_prod/certs/C_10_12_13_19/<name> -> the
certificates regenerated in this run.  Writes $R/trees/stage/<class>.desc and cert_hashes.tsv.
"""
import os, sys, json, shutil, subprocess, hashlib

R = os.environ['R']; H = os.environ['H']; REPO = os.path.join(R, 'repo')
ad = sys.argv[1]
plan = json.load(open(os.path.join(H, 'plan', 'tree_plan.json')))
GH = os.path.join(R, 'trees', 'gh')
h1c = os.path.join(GH, 'h1', 'certs'); l5a = os.path.join(GH, 'l5_prod', 'certs', 'C_7_15_16_19'); l5b = os.path.join(GH, 'l5_prod', 'certs', 'C_10_12_13_19')
for d in (h1c, l5a, l5b):
    os.makedirs(d, exist_ok=True)
stored = os.path.join(R, 'h1', 'h1_certs')
res = dict(links=0, alias_links=0)
for f in sorted(os.listdir(stored)):
    p = os.path.join(h1c, f)
    if not os.path.lexists(p):
        os.symlink(os.path.join(stored, f), p); res['links'] += 1
for cls, ents in plan.items():
    for e in ents:
        if e['kind'] == 'h1' and e.get('alias'):
            p = os.path.join(h1c, e['file'])
            if not os.path.lexists(p):
                os.symlink(os.path.join(stored, e['stored']), p); res['alias_links'] += 1
        if cls == 'C_10_12_13_19' and e['kind'] in ('f1', 'f2'):
            p = os.path.join(l5b, e['file'])
            if not os.path.lexists(p):
                os.symlink(os.path.join(R, 'trees', 'certs', e['file']), p)
for n in ('c7_15_16_19_h1A_n6_sel1_2_qHHH', 'c7_15_16_19_h1A_n6_sel1_2_qHHL', 'c7_15_16_19_h1A_n6_sel1_2_qHLH'):
    p = os.path.join(l5a, n + '.cert')
    if not os.path.lexists(p):
        os.symlink(os.path.join(stored, n + '.cert'), p)
orig = os.path.join(REPO, 'lean_facts', 'tools', 'trees_L5', 'mk_stage.py')
txt = open(orig, encoding='utf-8').read()
subs = [("E2 = r'D:\\square_packing\\sq26\\e2_recheck\\trees_e1check2.csv'", "E2 = %r" % os.path.join(REPO, 'recheck', 'trees_e1check2.csv')),
        ("H1 = r'D:\\square_packing\\sq26\\h1_open_piece\\forced\\classes_h1.json'", "H1 = %r" % os.path.join(REPO, 'open_case', 'forced', 'classes_h1.json')),
        ("NIE = r'D:\\square_packing\\l0_facts\\not_in_ex.txt'", "NIE = %r" % os.path.join(REPO, 'lean_facts', 'records', 'exclusion_L3', 'not_in_ex.txt')),
        ("GH = '<HOME>/<USER>/sq26'", "GH = %r" % GH)]
for a, b in subs:
    if txt.count(a) != 1:
        print('REPLACEMENT NOT FOUND EXACTLY ONCE:', a); sys.exit(2)
    txt = txt.replace(a, b)
cut = '# the plan of the 50 classes'
if txt.count(cut) != 1:
    print('CUT LINE NOT FOUND'); sys.exit(2)
txt = txt[:txt.index(cut)]
wd = os.path.join(R, 'trees', 'mkstage')
if os.path.exists(wd):
    os.rename(wd, wd + '.old%d' % len([x for x in os.listdir(os.path.dirname(wd)) if x.startswith('mkstage.old')]))
os.makedirs(wd)
open(os.path.join(wd, 'mk_stage.py'), 'w', encoding='utf-8', newline='\n').write(txt)
res['original_sha256'] = hashlib.sha256(open(orig, 'rb').read()).hexdigest()
res['edited_sha256'] = hashlib.sha256(open(os.path.join(wd, 'mk_stage.py'), 'rb').read()).hexdigest()
res['replacements'] = [a for a, b in subs] + ['cut from: ' + cut]
p = subprocess.run([sys.executable, os.path.join(wd, 'mk_stage.py')], cwd=wd, capture_output=True, text=True)
res['exit'] = p.returncode; res['output'] = (p.stdout + p.stderr)[-4000:]
print(p.stdout + p.stderr)
st = os.path.join(R, 'trees', 'stage'); os.makedirs(st, exist_ok=True)
descs = sorted(f for f in os.listdir(os.path.join(wd, 'stage')) if f.endswith('.desc')) if p.returncode == 0 else []
for f in descs:
    shutil.copy(os.path.join(wd, 'stage', f), os.path.join(st, f))
if p.returncode == 0:
    shutil.copy(os.path.join(wd, 'cert_hashes.tsv'), os.path.join(st, 'cert_hashes.tsv'))
res['descs'] = descs
res['conflicts_line'] = [l for l in p.stdout.splitlines() if l.startswith('CONFLICTS')]
json.dump(res, open(os.path.join(ad, 'mk_stage.json'), 'w'), indent=1)
sys.exit(0 if p.returncode == 0 and descs and res['conflicts_line'] == ['CONFLICTS []'] else 1)
