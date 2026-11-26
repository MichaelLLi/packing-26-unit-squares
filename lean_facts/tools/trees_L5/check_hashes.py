"""check_hashes.py -- compare the SHA-256 of the certificates of a class with the table of agent e2.
usage: python3 check_hashes.py GENOUT E2TSV
GENOUT is the output of gen_class_facts.py: lines
    TREE <group module> t<i> k=<k> g=<g> common <n> rest <m> sha256 <sha> <file name>
    EXCL <module> sha256 <sha> <file name>
E2TSV lines: <certificate file name> TAB <sha256>.
Exit code 0 only if there is at least one tree and every tree and every exclusion tree has the hash of the table."""
import sys
gen, tsv = sys.argv[1:3]
want = {}
for ln in open(tsv):
    w = ln.rstrip('\n').split('\t')
    if len(w) == 2:
        want[w[0]] = w[1]
ok = 0; n = 0; bad = []
for ln in open(gen):
    w = ln.split()
    if w and w[0] in ('TREE', 'EXCL') and 'sha256' in w:
        i = w.index('sha256'); sha = w[i + 1]; name = w[i + 2]
        n += 1
        if want.get(name) == sha:
            ok += 1
        else:
            bad.append('%s got %s want %s' % (name, sha[:16], (want.get(name) or 'none')[:16]))
for b in bad:
    print('MISMATCH', b)
print('hashes=%d/%d' % (ok, n))
sys.exit(0 if not bad and n else 1)
