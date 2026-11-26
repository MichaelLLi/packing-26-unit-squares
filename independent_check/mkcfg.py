"""Write the plain-text configuration read by e1check from a board json of c1 (L, rho, n, marks only)."""
import sys, json
from fractions import Fraction as Fr

def main(src, dst):
    d = json.load(open(src))
    out = ['L %s' % d['L'], 'RHO %s' % d['rho'], 'N %d' % d['n'], 'MARKS %d' % len(d['marks'])]
    for x, y in d['marks']:
        Fr(x); Fr(y)
        out.append('%s %s' % (x, y))
    open(dst, 'w', newline='\n').write('\n'.join(out) + '\n')

if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
