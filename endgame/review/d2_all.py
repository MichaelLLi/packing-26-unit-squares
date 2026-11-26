"""d2_all.py -- verify every leaf-domain file in f1_endgame/chk that has not been verified yet
(or has changed), and rewrite the table leaf_table.md and chk_summary_all.json.
Run again whenever new files arrive:   python d2_all.py
A file is skipped while it has no final ACCEPT or REJECT line (f1's checker is still writing)."""
import os, sys, glob, json, time, re
import d2_chk as C

CACHE = 'chk_summary_all.json'
F1 = C.F1


def f1_records():
    """f1's own verdicts per leaf-domain file, from its run records (data only)"""
    rec = {}
    pats = [os.path.join(F1, 'nodes', 'certify*.jsonl'), os.path.join(F1, 'grid_nodes', 'certify*.jsonl'),
            os.path.join(F1, 'grid_nodes', 'certhard', '*.jsonl'), os.path.join(F1, 'nodes', '*', '*.jsonl')]
    for pat in pats:
        for f in glob.glob(pat):
            try:
                lines = open(f).read().split('\n')
            except Exception:
                continue
            for l in lines:
                try:
                    r = json.loads(l)
                except Exception:
                    continue
                if isinstance(r, dict) and r.get('rec') == 'certify' and r.get('chk'):
                    rec[r['chk']] = dict(hleaves=r.get('hleaves'), verified=r.get('leaves_verified'),
                                         smallest_margin=r.get('smallest_margin'), verdict=r.get('verdict'),
                                         arithmetic=r.get('arithmetic'))
    return rec


def main():
    cache = {}
    if os.path.exists(CACHE):
        for s in json.load(open(CACHE)):
            cache[s['file']] = s
    files = sorted(glob.glob(os.path.join(F1, 'chk', '*.chk')))
    new = 0
    for f in files:
        base = os.path.basename(f)
        st = os.stat(f)
        sig = [st.st_size, int(st.st_mtime)]
        if base in cache and cache[base].get('sig') == sig:
            continue
        leaves, final = C.parse_chk(f)
        if not final:
            print('skipped (no final line yet):', base)
            continue
        try:
            summ, rows = C.run_file(f, {})
        except Exception as e:
            print('error on', base, repr(e)[:200])
            continue
        summ['sig'] = sig
        summ['verified_at'] = time.strftime('%H:%M:%S')
        cache[base] = summ
        new += 1
        with open('leaves_%s_final.json' % base[:-4], 'w') as fh:
            json.dump(rows, fh)
        print('%s: leaves %d, verified %d, not verified %d, smallest margin %s' % (
            base, summ['leaves'], summ['verified'], summ['not_verified'], summ['smallest_margin']), flush=True)
    rec = f1_records()
    allsum = [cache[k] for k in sorted(cache)]
    json.dump(allsum, open(CACHE, 'w'), indent=1)
    lines = ['| class | K | corner, group | piece | H leaves | verified by d1 | not verified | smallest certified margin (binding) | f1: verified | f1: smallest margin |',
             '|---|---|---|---|---|---|---|---|---|---|']
    tot = [0, 0, 0]
    for s in allsum:
        r = rec.get(s['file'], {})
        lines.append('| (%s) | %d | %s, %d | %s | %d | %d | %d | %s | %s | %s |' % (
            ','.join(str(u) for u in s['unassigned']), s['K'], s['corner'], s['group'], s['piece'] or '', s['leaves'],
            s['verified'], s['not_verified'],
            ('%.5g (%s)' % (s['smallest_margin'], s['binding'])) if s['smallest_margin'] is not None else 'no leaf',
            r.get('verified', ''), ('%.5g' % r['smallest_margin']) if r.get('smallest_margin') is not None else ''))
        tot[0] += s['leaves']; tot[1] += s['verified']; tot[2] += s['not_verified']
    lines.append('| total | | | | %d | %d | %d | | | |' % tuple(tot))
    open('leaf_table.md', 'w').write('\n'.join(lines) + '\n')
    print('files in table: %d (new this run: %d); leaves %d, verified %d, not verified %d' % (len(allsum), new, tot[0], tot[1], tot[2]))


if __name__ == '__main__':
    main()
