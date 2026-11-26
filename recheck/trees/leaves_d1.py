"""Run reviewer d1's leaf verifier (d2_leaf_review\\d2_chk.py, unchanged) on my leaf-domain files of one class of h1.

Usage: python trees\\leaves_d1.py 5,13,14,22
This is the coordinator's driver (coordinator\\verify_e2_h1_leaves.py) restricted to one class and writing into my
folder.  For every file of the class in chk_e2_manifest.json the leaf-domain file of e1_checker\\chk_e1 is copied under
d1's naming (problem file, statement, piece) and d1's run_file is called with h1's forced\\specs as problem files.
I did not write or review d1's verifier; this script only runs it.  Output: leaves_<class>.json and one summary line.
"""
import collections, json, os, shutil, sys, time
sys.path.insert(0, r'D:\square_packing\sq26\d2_leaf_review')
import d2_chk as C
H1 = r'D:\square_packing\sq26\h1_open_piece\forced'
C.F1 = H1
E2 = r'D:\square_packing\sq26\e2_recheck'
want = [int(x) for x in sys.argv[1].split(',')]
man = json.load(open(os.path.join(E2, 'chk_e2_manifest.json')))
src = r'D:\square_packing\sq26\e1_checker\chk_e1'
tmp = os.path.join(E2, 'local', 'leaves_tmp_' + '_'.join(map(str, want)))
os.makedirs(tmp, exist_ok=True)
tot = collections.Counter(); out = []; t0 = time.time(); problems = []
for e in man:
    if e['source'] != 'h1' or e['unassigned'] != want:
        continue
    tot['files_in_manifest'] += 1
    if not e['sel'] or ',' not in e['sel'] or not e['spec']:
        problems.append('no statement or problem file: ' + e['file']); continue
    k, g = e['sel'].split(',')
    if not os.path.exists(os.path.join(H1, 'specs', e['spec'])):
        problems.append('problem file missing: %s for %s' % (e['spec'], e['file'])); continue
    dst = os.path.join(tmp, '%s_sel%s_%s_%s.chk' % (e['spec'][:-5], k, g, e['piece'].replace('_sel', '_s')))
    shutil.copyfile(os.path.join(src, e['file']), dst)
    try:
        leaves, final = C.parse_chk(dst)
        summ, rows = C.run_file(dst, {})
    except Exception as ex:
        problems.append('error %s %r' % (e['file'], ex)); continue
    summ['source_file'] = e['file']; summ['statement'] = e['sel']; summ['piece'] = e['piece']; out.append(summ)
    for q in ('leaves', 'verified', 'not_verified'):
        tot[q] += summ[q]
    tot['files_verified_run'] += 1
    if summ['leaves'] != e['hleaf_blocks']:
        problems.append('leaf count differs: %s %s %s' % (e['file'], summ['leaves'], e['hleaf_blocks']))
json.dump(out, open(os.path.join(E2, 'leaves_%s.json' % '_'.join(map(str, want))), 'w'), indent=0, default=str)
print('class', tuple(want), dict(tot), 'problems', problems, 'seconds', round(time.time() - t0))
print('files with leaves not verified:', [(s['source_file'], s['not_verified']) for s in out if s['not_verified']])
