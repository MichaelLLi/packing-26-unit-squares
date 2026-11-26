"""Count private strings in the working tree and in the whole git history.

Usage: python tests/private_strings.py
The patterns are the ones of the release brief, written here in split form so that this file does not match itself.
Each count must be zero. scripts/scrub_terms.local.txt is ignored by git and is not searched.
"""
import os, re, subprocess, sys, zipfile, gzip
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PATS = ['sh' + 'azn', 'mi' + 'li', 'hbs' + 'grid', 'hbs' + r'\.edu', 'hot' + 'mail', 'id_' + 'ed25519', 'Users' + chr(92) * 2,'/ho' + 'me/']
RX = [(p, re.compile(p if p != 'mi' + 'li' else r'\bmi' + r'li\b', re.I)) for p in PATS]
SKIP = {os.path.join(REPO, 'scripts', 'scrub_terms.local.txt')}

def texts():
    for root, dirs, files in os.walk(REPO):
        dirs[:] = [d for d in dirs if d not in ('.git', 'build', '__pycache__')]
        for fn in files:
            p = os.path.join(root, fn)
            if p in SKIP:
                continue
            b = open(p, 'rb').read()
            if fn.endswith('.zip'):
                with zipfile.ZipFile(p) as z:
                    for n in z.namelist():
                        yield p + ':' + n, n.encode() + b'\n' + z.read(n)
            elif fn.endswith('.gz'):
                yield p, gzip.decompress(b)
            else:
                yield p, b

def main():
    counts = {p: 0 for p in PATS}; where = {p: set() for p in PATS}
    for name, b in texts():
        s = b.decode('utf-8', errors='replace')
        for p, rx in RX:
            k = len(rx.findall(s))
            if k:
                counts[p] += k; where[p].add(os.path.relpath(name, REPO))
    log = subprocess.run(['git', '-C', REPO, 'log', '-p', '--all', '--format=%an %ae %cn %ce%n%B'], capture_output=True).stdout.decode('utf-8', errors='replace')
    print('pattern | working tree (incl. inside zip and gz) | git log -p --all')
    bad = 0
    for p, rx in RX:
        g = len(rx.findall(log))
        bad += counts[p] + g
        print('%s | %d | %d %s' % (p, counts[p], g, sorted(where[p])[:5] if counts[p] else ''))
    # note: git log -p does not expand zip or gz members; the working-tree count does
    sys.exit(1 if bad else 0)

if __name__ == '__main__':
    main()
