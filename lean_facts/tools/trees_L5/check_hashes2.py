"""check_hashes2.py -- compare the SHA-256 of the certificates of a class with the recorded ones.
usage: python3 check_hashes2.py GENOUT TABLE
GENOUT is the output of gen_class_facts.py: lines
    TREE <group module> t<i> k=<k> g=<g> common <n> rest <m> sha256 <sha> <file name>
    EXCL <module> sha256 <sha> <file name>
TABLE lines: <certificate file name> TAB <sha256> [TAB <who recorded it: e2, h1, e2+h1>].
Prints `hashes=<equal>/<all> e2=<how many of the equal ones are in e2's table>`.
Exit code 0 only if there is at least one tree and every tree and exclusion tree has the recorded hash."""
import sys
gen, tsv = sys.argv[1:3]
want = {}
for ln in open(tsv):
    w = ln.rstrip('\n').split('\t')
    if len(w) >= 2:
        want[w[0]] = (w[1], w[2] if len(w) > 2 else 'e2')
ok = 0; n = 0; e2 = 0; bad = []
for ln in open(gen):
    w = ln.split()
    if w and w[0] in ('TREE', 'EXCL') and 'sha256' in w:
        i = w.index('sha256'); sha = w[i + 1]; name = w[i + 2]
        n += 1
        rec = want.get(name)
        if rec and rec[0] == sha:
            ok += 1
            if 'e2' in rec[1]:
                e2 += 1
        else:
            bad.append('%s got %s want %s' % (name, sha[:16], (rec[0] if rec else 'none')[:16]))
for b in bad:
    print('MISMATCH', b)
print('hashes=%d/%d e2=%d' % (ok, n, e2))
sys.exit(0 if not bad and n else 1)
