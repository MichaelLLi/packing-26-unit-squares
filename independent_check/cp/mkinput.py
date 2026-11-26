"""Write the plain-text input of cpverify from a configuration file of c1 (fields L, rho, marks).

Usage: python mkinput.py cfg.json out.txt [--drop i] [--rho p/q]
"""
import sys, json

if __name__ == '__main__':
    cfgp, outp = sys.argv[1], sys.argv[2]
    def opt(name, default=None):
        return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default
    cfg = json.load(open(cfgp))
    marks = [(x, y) for x, y in cfg['marks']]
    drop = opt('--drop')
    if drop is not None:
        del marks[int(drop)]
    rho = opt('--rho', cfg['rho'])
    with open(outp, 'w') as f:
        f.write('L %s\nRHO %s\nMARKS %d\n' % (cfg['L'], rho, len(marks)))
        for x, y in marks:
            f.write('%s %s\n' % (x, y))
    print(outp, 'L', cfg['L'], 'rho', rho, 'marks', len(marks))
