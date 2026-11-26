"""gen_class_desc.py -- write the class description read by `sqclasstree` (SqClassTree.lean) and compare the
SHA-256 of every certificate file with the recorded one (helper H23).

usage: python gen_class_desc.py h1 a b c d out.txt     class (a,b,c,d) of classes_h1.json, closed pieces only
       python gen_class_desc.py f1 out.txt             class (7,10,13,17) from the spec and the f1keep files

Description format (one item per line):
  CLASS a b c d
  PATTERN sw fx fy m0 ... m14       marks of the roles A SW, A SE, A NW, A NE, B SW, B SE, B NW, B NE,
                                    T SW, T SE, T NW, T NE, CSE, CNE, Z  (order of PatTrees.marks)
  TREE k g muNum muDen <path>       belongs to the last PATTERN
  EXCL <path>
Lines starting with # are comments; a `# MISSING` comment names a tree whose file is not on this PC.

`role_mark` lists the marks of the catalogue squares 0,1,3,4,6,7,9,10,12,14,15,16,18,22,24, which are the roles
A_SW,B_SW,A_SE,B_SE,A_NW,B_NW,A_NE,B_NE,T_SW,T_NW,Z,T_SE,T_NE,C_SE,C_NE.  The positions of the roles of
PatTrees.marks in that list are PERM.

A tree whose file <tag>.cert is not on this PC is replaced by another local file with the recorded SHA-256
when there is one (the engine wrote byte-identical files for several statements); the description says so.
"""
import sys, os, json, hashlib

H1 = 'D:/square_packing/sq26/h1_open_piece/forced/classes_h1.json'
CERTS = 'D:/square_packing/sq26/h1_open_piece/forced/certs'
F1SPEC = 'D:/square_packing/sq26/f1_endgame/specs/c7_10_13_17_family_ext_n6.json'
F1KEEP = 'D:/square_packing/sq26/e1_checker/work/f1keep'
SQUARES = [0, 1, 3, 4, 6, 7, 9, 10, 12, 14, 15, 16, 18, 22, 24]
PERM = [0, 2, 4, 6, 1, 3, 5, 7, 8, 11, 9, 12, 13, 14, 10]
MU = (1, 10000)

_sha = {}
def sha(path):
    if path not in _sha:
        h = hashlib.sha256()
        with open(path, 'rb') as f:
            for blk in iter(lambda: f.read(1 << 22), b''):
                h.update(blk)
        _sha[path] = h.hexdigest()
    return _sha[path]

def sha_lf(path):
    """SHA-256 of the file with every CR LF replaced by LF (the records of f1keep hold this hash; the files on
    this PC have CR LF line ends)."""
    return hashlib.sha256(open(path, 'rb').read().replace(bytes([13, 10]), bytes([10]))).hexdigest()

def gen_h1(q, out):
    classes = json.load(open(H1))
    cl = [c for c in classes if list(c['unassigned']) == list(q)]
    if len(cl) != 1:
        sys.exit('class %s: %d entries in classes_h1.json' % (q, len(cl)))
    cl = cl[0]
    closed = [tuple(x) for x in cl['closed_pieces']]
    local = {}       # sha -> path, all local .cert files
    for fn in sorted(os.listdir(CERTS)):
        if fn.endswith('.cert'):
            local[sha(CERTS + '/' + fn)] = CERTS + '/' + fn
    L = ['# class (%s) from classes_h1.json, closed pieces %s' % (','.join(map(str, q)), closed),
         'CLASS %d %d %d %d' % tuple(q)]
    rep = []
    n = 0
    for p in cl['pieces']:
        if (p['problem'], p['piece']) not in closed:
            continue
        excl = p['kind'] == 'exclusion'
        L.append('# piece %s %s (%s), restriction lines %s' % (p['problem'], p['piece'], p['kind'], p['restriction_lines']))
        if not excl:
            marks = [p['role_mark'][i] for i in PERM]
            L.append('PATTERN %d %d %d %s' % (p['h'][0], p['h'][1], p['h'][2], ' '.join(map(str, marks))))
        for key in sorted(p['trees_detail']):
            t = p['trees_detail'][key]
            k, g = [int(x) for x in key.split(',')]
            path = CERTS + '/' + t['tag'] + '.cert'
            want = t['cert_sha256']
            if os.path.exists(path):
                got = sha(path)
                st = 'MATCH' if got == want else 'DIFFER'
                use = path
            elif want in local:
                got = want
                st = 'ABSENT, SAME HASH IN ' + os.path.basename(local[want])
                use = local[want]
                L.append('# %s.cert is not on this PC; %s has the recorded SHA-256' % (t['tag'], os.path.basename(use)))
            else:
                got = None
                st = 'MISSING'
                use = None
            rep.append((n if use else '-', t['tag'], want, got, st))
            if use is None:
                L.append('# MISSING %s %s.cert sha256 %s' % ('EXCL' if excl else 'TREE %d %d' % (k, g), t['tag'], want))
                continue
            n += 1
            L.append('EXCL %s' % use if excl else 'TREE %d %d %d %d %s' % (k, g, MU[0], MU[1], use))
    open(out, 'w', newline='\n').write('\n'.join(L) + '\n')
    return rep

def gen_f1(out):
    s = json.load(open(F1SPEC))
    q = s['unassigned']
    rm = [s['role_mark'][str(c)] for c in SQUARES]
    marks = [rm[i] for i in PERM]
    rec = {}
    for fn in os.listdir(F1KEEP):
        if fn.startswith('rec_') and fn.endswith('.jsonl'):
            for ln in open(F1KEEP + '/' + fn):
                if ln.strip():
                    r = json.loads(ln)
                    rec[r['sel']] = r.get('sha256_lf')
    L = ['# class (%s) from %s and %s' % (','.join(map(str, q)), F1SPEC, F1KEEP),
         'CLASS %d %d %d %d' % tuple(q),
         'PATTERN %d %d %d %s' % (s['h'][0], s['h'][1], s['h'][2], ' '.join(map(str, marks)))]
    rep = []
    n = 0
    for k in range(4):
        for g in (1, 2):
            fk, fg = (2, 2) if (k, g) == (0, 2) else (k, g)   # statement (0,2) uses the file sel2_2
            path = '%s/c7_10_13_17_family_ext_n6_sel%d_%d.cert' % (F1KEEP, fk, fg)
            want = rec.get('%d,%d' % (fk, fg))
            if (k, g) == (0, 2):
                L.append('# statement (0,2) uses the file of statement (2,2)')
            if not os.path.exists(path):
                rep.append(('-', 'sel%d_%d' % (k, g), want, None, 'MISSING'))
                L.append('# MISSING TREE %d %d %s' % (k, g, path))
                continue
            got = sha_lf(path)
            st = ('NO RECORD' if want is None else ('MATCH (sha256 after CRLF->LF)' if got == want else 'DIFFER')) + ', raw sha256 ' + sha(path)[:8]
            rep.append((n, 'sel%d_%d (file sel%d_%d)' % (k, g, fk, fg), want, got, st))
            n += 1
            L.append('TREE %d %d %d %d %s' % (k, g, MU[0], MU[1], path))
    open(out, 'w', newline='\n').write('\n'.join(L) + '\n')
    return rep

if __name__ == '__main__':
    if len(sys.argv) >= 7 and sys.argv[1] == 'h1':
        rep = gen_h1([int(x) for x in sys.argv[2:6]], sys.argv[6])
        out = sys.argv[6]
    elif len(sys.argv) >= 3 and sys.argv[1] == 'f1':
        rep = gen_f1(sys.argv[2])
        out = sys.argv[2]
    else:
        sys.exit(__doc__)
    print('wrote', out)
    print('%-3s %-40s %-9s %-9s %s' % ('N', 'tree', 'recorded', 'file', 'status'))
    for n, tag, want, got, st in rep:
        print('%-3s %-40s %-9s %-9s %s' % (n, tag, (want or '-')[:8], (got or '-')[:8], st))
