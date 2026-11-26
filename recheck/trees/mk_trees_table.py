"""Table of the statement trees checked with e1check2 (agents e1 and e2): trees_e1check2.csv, and the manifest of the
leaf-domain files.  Run after fetch_e2.sh:   python trees\\mk_trees_table.py [--copy-chk]

Sources of my verdicts (one record per certificate):
  f1  e1_checker\\out\\f1_*.jsonl and e1_checker\\grid_out\\e1_f1\\out_f1\\*.jsonl   (e1's run: regenerated, e1check2 --leaf)
  f2  e2_recheck\\grid\\e2\\f2\\out_f1\\*.jsonl                                      (my run: regenerated, e1check2 --leaf)
  h1  e2_recheck\\grid\\e2\\h1\\out\\*.jsonl                                         (my run: h1's stored file, e1check2 --leaf)
Producer records are read only for: the SHA-256 the producer recorded, and for h1 the statement (corner, group),
piece and pattern that belong to a stored file.  The restriction lines of f2 and h1 rows are those I read from the
header of the checked file; for f1 rows they are the lines of the header that e1's generator call wrote.
With --copy-chk the complete leaf-domain files of f2 and h1 are copied to e1_checker\\chk_e1 (never over a different file).
"""
import csv, glob, hashlib, json, os, re, shutil, sys, collections
ROOT = r'D:\square_packing\sq26'
E2 = os.path.join(ROOT, 'e2_recheck'); E1 = os.path.join(ROOT, 'e1_checker'); G = os.path.join(E2, 'grid')


def jl(pattern):
    for f in sorted(glob.glob(pattern)):
        for ln in open(f, errors='replace'):
            try:
                r = json.loads(ln)
            except Exception:
                continue
            if isinstance(r, dict):
                yield f, r


def counts(line):
    return {k: int(v) for k, v in re.findall(r'(cuts|splits|leaves|hleaves|rhalf|rbins)=(\d+)', line or '')}


pats = {}
pp = os.path.join(G, 'e2', 'state', 'spec_patterns.json')
if os.path.exists(pp):
    pats = json.load(open(pp))
for f in glob.glob(os.path.join(ROOT, 'f1_endgame', 'specs', '*.json')) + glob.glob(os.path.join(ROOT, 'f2_trees', 'specs', '*.json')):
    key = ('f1/' if 'f1_endgame' in f else 'f2/') + os.path.basename(f)
    if key not in pats:
        try:
            d = json.load(open(f)); pats[key] = dict(unassigned=d.get('unassigned'), K=d.get('K'), h=d.get('h'), role_mark=d.get('role_mark'))
        except Exception:
            pass


def pattern(src, spec):
    for k in (src + '/' + spec, 'f1/' + spec, 'f2/' + spec, 'h1f/' + spec, 'h1/' + spec):
        p = pats.get(k)
        if p and p.get('h') is not None:
            rm = p.get('role_mark') or {}
            return 'h=(%s); roles %s' % (','.join(map(str, p['h'])), ' '.join(str(rm[k2]) for k2 in sorted(rm, key=lambda z: int(z))))
    return ''


# producer hashes
prod_sha = {}
for pat in (os.path.join(G, 'f2', 'nodes', 'cert', '*.jsonl'), os.path.join(G, 'h1', 'nodes', '*.jsonl'), os.path.join(G, 'h1', 'fnodes', '*.jsonl'),
            os.path.join(E1, 'grid_out', 'f1', 'nodes', '*', '*.jsonl'), os.path.join(E1, 'grid_out', 'f1', 'nodes', '*.jsonl'),
            os.path.join(ROOT, 'f1_endgame', 'grid_nodes', '*.jsonl'), os.path.join(ROOT, 'f1_endgame', 'nodes', '*.jsonl'),
            os.path.join(ROOT, 'h1_open_piece', 'forced', 'grid_fnodes.jsonl'), os.path.join(ROOT, 'h1_open_piece', 'forced', 'local_nodes.jsonl')):
    for f, r in jl(pat):
        if r.get('cert_sha256'):
            prod_sha.setdefault(r['cert_sha256'], []).append(r)

rows = []
# ---- f1 (e1's run) and f2 (my run): records of gen_f1.py
for src, pat in (('f1', os.path.join(E1, 'out', 'f1_*.jsonl')), ('f1', os.path.join(E1, 'grid_out', 'e1_f1', 'out_f1', '*.jsonl')),
                 ('f2', os.path.join(G, 'e2', 'f2', 'out_f1', '*.jsonl')), ('f2', os.path.join(E2, 'local', 'f2', 'out_f1', '*.jsonl'))):
    for f, r in jl(pat):
        if r.get('rec') != 'e1_gen_f1':
            continue
        c = counts(r.get('e1check2')); k, g = (r['sel'].split(',') + ['', ''])[:2]
        sha = r.get('sha256_lf', '')
        rows.append(dict(source=src, run='e1' if src == 'f1' else 'e2', cls='(%s)' % ','.join(map(str, r['unassigned'])), spec=r['spec'], pattern=pattern(src, r['spec']),
                         restriction_lines='; '.join(r.get('header_restrictions') or []), corner=k, group=g, piece=r.get('piece') or '', K=r.get('K'),
                         e1check2=r.get('verdict'), H_leaves=c.get('hleaves', ''), E_leaves=c.get('leaves', ''), splits=c.get('splits', ''), cuts=c.get('cuts', ''),
                         cert_sha256=sha, sha_in_producer_record=('yes' if sha in prod_sha else ('no' if sha else '')), chk=r.get('chk', ''),
                         engine_result=r.get('engine_result'), note='' if r.get('verdict') in ('ACCEPT', 'REJECT') else str(r.get('verdict'))))
# ---- h1 (my run on the stored files)
def h1_records():
    # my records of h1's stored files: those on the Grid, and those that h1 keeps only on this PC (forced\certs)
    for pat in (os.path.join(G, 'e2', 'h1', 'out', '*.jsonl'), os.path.join(E2, 'local', 'h1', 'out', '*.jsonl')):
        for f, r in jl(pat):
            yield f, r


for f, r in h1_records():
    if r.get('rec') != 'e2_chk_stored':
        continue
    c = counts(r.get('e1check2')); pr = prod_sha.get(r['sha256']) or prod_sha.get(r['sha256_lf']) or []
    # several statements can have byte-identical certificates, so the producer record is taken by the name of the
    # stored file (tag) among the records with this hash
    tagname = r['stem'].replace('__e1cert', '')
    same = [q for q in pr if q.get('tag') == tagname]
    p0 = same[-1] if same else (pr[-1] if pr else {})
    tagnote = '' if (same or not pr) else ' hash recorded by the producer under another file name only'
    k, g = ((p0.get('sel') or ',').split(',') + ['', ''])[:2]
    spec = p0.get('spec') or (p0.get('problem', '') + '.json' if p0.get('problem') else '')
    piece0 = p0.get('piece') or r['stem']
    if not pr:
        # no producer record carries this hash: statement, piece and pattern file are read from the file name
        mm = re.match(r'(c\d+_\d+_\d+_\d+_h1[A-Za-z0-9]+_[A-Za-z0-9]+)_sel(\d)_(\d)(?:_(\w+))?$', tagname)
        if mm:
            spec = mm.group(1) + '.json'; k, g = mm.group(2), mm.group(3); piece0 = mm.group(4) or r['stem']
            tagnote += ' statement, piece and pattern file read from the file name'
    pat = ''
    if p0.get('h') is not None and p0.get('role_mark'):
        pat = 'h=(%s); roles %s' % (','.join(map(str, p0['h'])), ' '.join(re.findall(r":\s*(\d+)", str(p0['role_mark']))))
    else:
        pat = pattern('h1', spec)
    rows.append(dict(source='h1', run='e2', cls='(%s)' % ','.join(map(str, r['unassigned'])), spec=spec, pattern=pat,
                     restriction_lines='; '.join(r.get('header_restrictions') or []), corner=k, group=g, piece=piece0, K=r.get('K'),
                     e1check2=r.get('verdict'), H_leaves=c.get('hleaves', ''), E_leaves=c.get('leaves', ''), splits=c.get('splits', ''), cuts=c.get('cuts', ''),
                     cert_sha256=r['sha256'], sha_in_producer_record='yes' if pr else 'no', chk=r.get('chk', ''), engine_result=p0.get('engine_result', ''),
                     note=('' if r.get('verdict') in ('ACCEPT', 'REJECT') else str(r.get('e1check2'))[:120]) + ('' if pr else ' file has no producer record with this hash') + tagnote))
# one row per (source, chk): keep the last record, prefer ACCEPT
best = {}; shas = collections.defaultdict(set)
for r in rows:
    key = (r['source'], r['chk'] or (r['spec'], r['corner'], r['group'], r['piece']))
    if r['cert_sha256']:
        shas[key].add(r['cert_sha256'])
    if key not in best or (r['e1check2'] == 'ACCEPT' and best[key]['e1check2'] != 'ACCEPT'):
        best[key] = r
for key, r in best.items():
    r['runs_of_mine'] = sum(1 for q in rows if (q['source'], q['chk'] or (q['spec'], q['corner'], q['group'], q['piece'])) == key)
    if len(shas[key]) > 1:
        r['note'] = (r['note'] + ' my runs gave %d different hashes' % len(shas[key])).strip()
rows = sorted(best.values(), key=lambda r: (r['source'], [int(x) for x in re.findall(r'\d+', r['cls'])], r['piece'], r['corner'], r['group']))
cols = ['source', 'run', 'cls', 'spec', 'pattern', 'restriction_lines', 'corner', 'group', 'piece', 'K', 'e1check2', 'H_leaves', 'E_leaves', 'splits', 'cuts',
        'cert_sha256', 'sha_in_producer_record', 'chk', 'engine_result', 'runs_of_mine', 'note']
with open(os.path.join(E2, 'trees_e1check2.csv'), 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=cols); w.writeheader()
    for r in rows:
        w.writerow(r)

# ---- leaf-domain files of f2 and h1: copy and manifest
copied = 0; clash = []
man = []
for src, d in (('f2', os.path.join(G, 'e2', 'f2', 'chk_e1')), ('f2', os.path.join(E2, 'local', 'f2', 'chk_e1')), ('h1', os.path.join(G, 'e2', 'h1', 'chk_e1')), ('h1', os.path.join(E2, 'local', 'h1', 'chk_e1'))):
    byname = {r['chk']: r for r in rows if r['source'] == src}
    for f in sorted(glob.glob(os.path.join(d, '*.chk'))):
        b = os.path.basename(f); txt = open(f, newline='').read(); lines = txt.replace('\r\n', '\n').strip().split('\n'); last = lines[-1] if lines else ''
        if not last.startswith(('ACCEPT', 'REJECT')):
            continue
        leafsha = hashlib.sha256('\n'.join(lines[:-1]).encode()).hexdigest()      # the leaf blocks; the last line holds the path of the certificate
        nleaf = sum(1 for l in lines if l.startswith('HLEAF')); r = byname.get(b); m = counts(last)
        man.append(dict(file=b, source=src, unassigned=[int(x) for x in re.findall(r'\d+', r['cls'])] if r else None, sel=(r['corner'] + ',' + r['group']) if r else None,
                        piece=r['piece'] if r else None, spec=r['spec'] if r else None, verdict=last.split()[0], hleaf_blocks=nleaf, counts=m,
                        restrictions=r['restriction_lines'].split('; ') if r and r['restriction_lines'] else [], certificate_sha256=r['cert_sha256'] if r else None,
                        chk_sha256=hashlib.sha256(txt.encode()).hexdigest(), leaf_blocks_sha256=leafsha, consistent=bool(r) and last.startswith('ACCEPT') and m.get('hleaves') == nleaf))
        if '--copy-chk' in sys.argv and last.startswith('ACCEPT'):
            dst = os.path.join(E1, 'chk_e1', b)
            if os.path.exists(dst):
                if open(dst, newline='').read().replace('\r\n', '\n').strip().split('\n')[:-1] != lines[:-1]:
                    clash.append(b)
                continue
            shutil.copy(f, dst); copied += 1
seen = {}; man2 = []
for m in man:
    if m['file'] in seen:
        if seen[m['file']]['leaf_blocks_sha256'] != m['leaf_blocks_sha256']:
            seen[m['file']]['second_copy_differs'] = True
        else:
            seen[m['file']]['second_copy_identical'] = True
        continue
    seen[m['file']] = m; man2.append(m)
man = man2
json.dump(man, open(os.path.join(E2, 'chk_e2_manifest.json'), 'w'), indent=0)

# ---- summary
summ = collections.OrderedDict()
for src in ('f1', 'f2', 'h1'):
    rs = [r for r in rows if r['source'] == src]
    v = collections.Counter(r['e1check2'] for r in rs)
    acc = [r for r in rs if r['e1check2'] == 'ACCEPT']
    summ[src] = dict(certificates=len(rs), verdicts=dict(v), classes=len(set(r['cls'] for r in rs)), H_leaves=sum(int(r['H_leaves'] or 0) for r in acc),
                     E_leaves=sum(int(r['E_leaves'] or 0) for r in acc), splits=sum(int(r['splits'] or 0) for r in acc), cuts=sum(int(r['cuts'] or 0) for r in acc),
                     with_restriction_lines=sum(1 for r in acc if r['restriction_lines']), with_splits=sum(1 for r in acc if int(r['splits'] or 0) > 0),
                     sha_in_producer_record=dict(collections.Counter(r['sha_in_producer_record'] for r in rs)))
    # classes with the eight statements accepted without restriction lines
    st = collections.defaultdict(set)
    for r in acc:
        if not r['restriction_lines'] and r['corner'] != '' and r['group'] != '':
            st[r['cls']].add((r['corner'], r['group']))
    summ[src]['classes_with_8_unrestricted_statement_trees_accepted'] = sorted(c for c, s in st.items() if len(s) == 8)
    summ[src]['n_classes_with_8_unrestricted_statement_trees_accepted'] = len(summ[src]['classes_with_8_unrestricted_statement_trees_accepted'])
summ['not_accepted'] = [dict(source=r['source'], cls=r['cls'], piece=r['piece'], sel=r['corner'] + ',' + r['group'], verdict=r['e1check2'], note=r['note']) for r in rows if r['e1check2'] != 'ACCEPT']
summ['leaf_files'] = dict(f2_h1_complete=len(man), copied_now=copied, name_clash_with_different_content=clash, not_consistent=[m['file'] for m in man if not m['consistent']],
                          produced_twice_identical=sum(1 for m in man if m.get('second_copy_identical')), produced_twice_different=[m['file'] for m in man if m.get('second_copy_differs')])
json.dump(summ, open(os.path.join(E2, 'trees_summary.json'), 'w'), indent=1)
print(json.dumps({k: ({kk: vv for kk, vv in v.items() if kk != 'classes_with_8_unrestricted_statement_trees_accepted'} if isinstance(v, dict) else v) for k, v in summ.items()}, indent=1)[:3000])
