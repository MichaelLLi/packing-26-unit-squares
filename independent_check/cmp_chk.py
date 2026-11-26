"""Compare my leaf-domain files (chk_e1) with f1's (.chk files), leaf by leaf and tile by tile, as exact rationals.

Usage: python cmp_chk.py OUT.json MY_RECORDS_GLOB --f1chk DIR [DIR ...] --f1rec FILE_OR_GLOB [...]

For each of my records (gen_f1.py) the file chk_e1/<chk> is compared with the file of the same name in the first
--f1chk directory that has it:
  - number of HLEAF blocks, and the counts cuts / splits / leaves / hleaves / rhalf / rbins of the two final lines;
  - for every leaf and tile: the mark, the set of non-empty bins and the eight maxima (x, -x, y, -y, x+y, -x-y, -x+y, x-y).
    "equal": same bins and the eight numbers equal as rationals.  "contained": my bins are a subset of f1's and each of
    my maxima is <= f1's (my domain lies in f1's).  Anything else is a difference and is listed.
The engine figures of my record (result, nodes, exc, cont, steps, cert_bytes) are compared with f1's record of the same
spec, sel, inside, restrict and bins, if --f1rec finds one.
"""
import sys, json, glob, os, re, collections
from fractions import Fraction as Fr


def parse_chk(path):
    leaves = []; last = None
    for ln in open(path, errors='replace'):
        w = ln.split()
        if not w:
            continue
        if w[0] == 'HLEAF':
            leaves.append(dict(n=int(w[1]), tiles={}))
        elif w[0] == 'HT':
            i = int(w[1]); mark = int(w[2]); assert w[3] == 'bins'
            k = 4; bins = set()
            while k < len(w) and w[k] != 'r':
                a, b = w[k].split('-'); bins |= set(range(int(a), int(b) + 1)); k += 1
            q = [Fr(x) for x in w[k + 1:k + 9]] if k < len(w) else None
            if q is not None:
                assert len(q) == 8
            leaves[-1]['tiles'][i] = (mark, bins, q)
        elif w[0] in ('ACCEPT', 'REJECT'):
            last = ln.strip()
    return leaves, last


def counts(line):
    d = {'verdict': line.split()[0] if line else None}
    for k in ('cuts', 'splits', 'leaves', 'hleaves', 'rhalf', 'rbins'):
        m = re.search(r'(?<![a-z])' + k + r'=(\d+)', line or '')
        d[k] = int(m.group(1)) if m else None
    return d


def main():
    args = sys.argv[1:]; outp = args[0]
    k1 = args.index('--f1chk'); k2 = args.index('--f1rec') if '--f1rec' in args else len(args)
    mine_globs = args[1:k1]; f1dirs = args[k1 + 1:k2]; f1recs = args[k2 + 1:]
    here = os.path.dirname(os.path.abspath(__file__))
    frec = {}
    for g in f1recs:
        for f in sorted(glob.glob(g)):
            for ln in open(f, errors='replace'):
                try:
                    r = json.loads(ln)
                except Exception:
                    continue
                if r.get('rec') != 'certify' or not r.get('sel'):
                    continue
                key = (r['spec'], r['sel'], r.get('inside') or '', r.get('restrict') or '', r.get('bins') or '')
                if key not in frec or (r.get('chk') and not frec[key].get('chk')) or (r.get('verdict') == 'PROVED' and frec[key].get('verdict') != 'PROVED'):
                    frec[key] = dict(r, _file=os.path.basename(f))
    res = []; tot = collections.Counter()
    for g in mine_globs:
        for f in sorted(glob.glob(g)):
            for ln in open(f):
                try:
                    r = json.loads(ln)
                except Exception:
                    continue
                if r.get('rec') != 'e1_gen_f1':
                    continue
                out = dict(spec=r['spec'], sel=r['sel'], inside=r['inside'], restrict=r['restrict'], bins=r['bins'], chk=r.get('chk'), e1_verdict=r.get('verdict'))
                tot['trees'] += 1; tot['e1_' + str(r.get('verdict'))] += 1
                fr = frec.get((r['spec'], r['sel'], r['inside'], r['restrict'], r['bins']))
                if fr:
                    eng = {k: (r.get(k), fr.get(k)) for k in ('engine_result', 'nodes', 'exc', 'cont', 'steps', 'cert_bytes')}
                    out['engine_same'] = all(a == b for a, b in eng.values()); out['engine'] = {k: v for k, v in eng.items() if v[0] != v[1]}
                    out['f1_verdict'] = fr.get('verdict'); out['f1_record'] = fr['_file']
                    tot['engine_same'] += out['engine_same']; tot['f1_record_found'] += 1
                if not r.get('chk'):
                    res.append(out); continue
                mine_path = os.path.join(here, 'chk_e1', r['chk'])
                f1_path = next((os.path.join(d, r['chk']) for d in f1dirs if os.path.exists(os.path.join(d, r['chk']))), None)
                ml, mlast = parse_chk(mine_path); mc = counts(mlast)
                out['e1_counts'] = mc; out['e1_blocks'] = len(ml)
                if f1_path is None:
                    out['f1_chk'] = None; tot['no_f1_chk'] += 1; res.append(out); continue
                fl, flast = parse_chk(f1_path); fc = counts(flast)
                out['f1_chk'] = f1_path.replace(os.sep, '/'); out['f1_counts'] = fc; out['f1_blocks'] = len(fl)
                out['counts_same'] = (mc == fc and len(ml) == len(fl)); tot['counts_same'] += out['counts_same']; tot['compared_trees'] += 1
                diffs = []; c = collections.Counter()
                for a, b in zip(ml, fl):
                    c['leaves'] += 1; leaf_equal = True
                    for i in sorted(set(a['tiles']) | set(b['tiles'])):
                        c['tiles'] += 1
                        if i not in a['tiles'] or i not in b['tiles']:
                            diffs.append((a['n'], i, 'tile missing in one file')); leaf_equal = False; continue
                        (m1, b1, q1), (m2, b2, q2) = a['tiles'][i], b['tiles'][i]
                        if m1 != m2:
                            diffs.append((a['n'], i, 'mark %d / %d' % (m1, m2))); leaf_equal = False; continue
                        if b1 == b2 and q1 == q2:
                            c['tiles_equal'] += 1; continue
                        leaf_equal = False
                        sub = b1 <= b2 and (q1 is None or (q2 is not None and all(x <= y for x, y in zip(q1, q2))))
                        if sub:
                            c['tiles_contained'] += 1
                        else:
                            c['tiles_not_contained'] += 1
                        if len(diffs) < 40:
                            dq = [float(x - y) for x, y in zip(q1, q2)] if (q1 and q2) else None
                            diffs.append((a['n'], i, 'contained' if sub else 'NOT contained', 'bins only in mine %s, only in f1 %s' % (sorted(b1 - b2)[:6], sorted(b2 - b1)[:6]), dq))
                    c['leaves_equal'] += leaf_equal
                out['leaf_compare'] = dict(c); out['differences'] = diffs
                for k, v in c.items():
                    tot[k] += v
                res.append(out)
    json.dump(dict(total=dict(tot), trees=res), open(outp, 'w'), indent=1)
    print(json.dumps(dict(tot)))
    for o in res:
        print(o['spec'].replace('_family_ext', ''), 'sel', o['sel'], o.get('inside') or '-', o.get('restrict') or '-', o.get('bins') or '-', '| e1', o['e1_verdict'], '| f1', o.get('f1_verdict'), '| engine same', o.get('engine_same'), o.get('engine') or '',
              '| counts same', o.get('counts_same'), '| leaves', (o.get('leaf_compare') or {}).get('leaves'), 'equal', (o.get('leaf_compare') or {}).get('leaves_equal'),
              '| tiles not contained', (o.get('leaf_compare') or {}).get('tiles_not_contained', 0), '| f1 chk', 'found' if o.get('f1_chk') else 'none')
        for d in (o.get('differences') or [])[:5]:
            print('     ', d)


if __name__ == '__main__':
    main()
