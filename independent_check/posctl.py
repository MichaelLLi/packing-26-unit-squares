"""Positive controls with real packings (soundness against a configuration that exists).

Usage: python posctl.py CFG.json CFG.txt OUT.jsonl PACKFILE[:block] ... [--max N] [--fuzz NCUTS] [--levels 0,2]

For each packing (block format "id side violation" + 26 lines "x y theta") found at side s <= L:
 1. scale the centres about the board centre by L/s (this opens gaps between touching squares) and convert
    every pose to exact rationals (centre, t = tan(theta/2) with theta reduced to [0, pi/2));
 2. verify EXACTLY (rational arithmetic, separating axes) that the 26 squares lie in the board of side L and
    have pairwise disjoint interiors, with a positive clearance;
 3. compute EXACTLY the nearest mark of every square in its own norm, check N <= rho, uniqueness and
    injectivity; this gives the class U of the packing;
 4. run c1's engine on that class.  If it prints EXCLUDED, e1check must REJECT the certificate (otherwise the
    method would exclude a class that contains a packing).  Whatever tree the engine wrote is followed by
    e1check --trace: no accepted step may remove the traced family;
 5. e1check --trace --fuzz: every reason with every parameter is tried on removed pieces that contain the
    traced pose, with the polygons restricted to boxes of half-side 2^-d around the traced poses; none may hold.
"""
import os, sys, json, math, subprocess, tempfile, shutil
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, 'gen'))
import sqlib
CHECK = os.path.join(HERE, 'e1check.exe' if os.name == 'nt' else 'e1check')


def read_blocks(path):
    out = []; lines = [l.split() for l in open(path) if l.strip()]
    if len(lines) % 27 != 0 or any(len(l) != 3 for l in lines):
        return out
    for k in range(0, len(lines), 27):
        hdr = lines[k]; body = lines[k + 1:k + 27]
        out.append((hdr[0], float(hdr[1]), float(hdr[2]), [(float(a), float(b), float(c)) for a, b, c in body]))
    return out


def exact_pose(x, y, th, s, L):
    """Scale about the centre of the board and return exact rationals (cx, cy, t)."""
    f = Fr(L) / Fr(s)
    cx = Fr(L) / 2 + (Fr(x) - Fr(s) / 2) * f
    cy = Fr(L) / 2 + (Fr(y) - Fr(s) / 2) * f
    th = th % (math.pi / 2)
    t = Fr(math.tan(th / 2)).limit_denominator(10 ** 9)
    if t < 0: t = Fr(0)
    if t > 1: t = Fr(1)
    # keep centre coordinates as dyadic rationals of moderate size
    q = 2 ** 60
    cx = Fr(round(cx * q), q); cy = Fr(round(cy * q), q)
    return cx, cy, t


def axes(t):
    R = 1 + t * t
    u = ((1 - t * t) / R, 2 * t / R)
    return u, (-u[1], u[0])


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1]


def in_board(c, t, L):
    u, v = axes(t)
    for e in ((Fr(1), Fr(0)), (Fr(0), Fr(1))):
        half = (abs(dot(e, u)) + abs(dot(e, v))) / 2
        p = dot(e, c)
        if p - half < 0 or p + half > L:
            return False
    return True


def clearance(c1, t1, c2, t2):
    """Largest separation over the four edge directions (exact); > 0 means disjoint closed squares."""
    u1, v1 = axes(t1); u2, v2 = axes(t2); d = (c2[0] - c1[0], c2[1] - c1[1]); best = None
    for a, (p, q) in ((u1, (u2, v2)), (v1, (u2, v2)), (u2, (u1, v1)), (v2, (u1, v1))):
        gap = abs(dot(a, d)) - Fr(1, 2) - (abs(dot(a, p)) + abs(dot(a, q))) / 2
        best = gap if best is None or gap > best else best
    return best


def own_norm(c, t, m):
    u, v = axes(t); d = (m[0] - c[0], m[1] - c[1])
    return max(abs(dot(u, d)), abs(dot(v, d)))


def main():
    cfgp, cfgt, outp = sys.argv[1:4]
    def opt(name, default=None):
        return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default
    maxn = int(opt('--max', 10 ** 9)); nfuzz = int(opt('--fuzz', 200)); levels = [int(x) for x in opt('--levels', '0').split(',')]
    files = [a for a in sys.argv[4:] if not a.startswith('--') and (os.path.exists(a.split('::')[0]))]
    cfg = json.load(open(cfgp)); L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
    work = tempfile.mkdtemp(prefix='pos_'); seen = set(); done = 0
    out = open(outp, 'a')
    for f in files:
        for (pid, s, viol, poses) in read_blocks(f):
            if done >= maxn: break
            if s > float(L) or viol > 1e-8 or len(poses) != cfg['n']:
                continue
            ex = [exact_pose(x, y, th, s, L) for x, y, th in poses]
            rec = dict(file=os.path.basename(f), id=pid, side=s)
            ok = all(in_board((cx, cy), t, L) for cx, cy, t in ex)
            cl = min(clearance(ex[i][:2], ex[i][2], ex[j][:2], ex[j][2]) for i in range(len(ex)) for j in range(i))
            rec['exact_in_board'] = ok; rec['exact_min_clearance'] = float(cl)
            if not ok or cl <= 0:
                rec['status'] = 'packing not valid exactly'; out.write(json.dumps(rec) + '\n'); out.flush(); continue
            assign = []; worst = Fr(0); unique = True
            for cx, cy, t in ex:
                ns = sorted((own_norm((cx, cy), t, m), k) for k, m in enumerate(marks))
                assign.append(ns[0][1]); worst = max(worst, ns[0][0]); unique = unique and ns[0][0] < ns[1][0]
            rec['max_own_norm'] = float(worst); rec['unique'] = unique
            if worst > rho or len(set(assign)) != len(assign) or not unique:
                rec['status'] = 'assignment not clean'; out.write(json.dumps(rec) + '\n'); out.flush(); continue
            U = sorted(set(range(len(marks))) - set(assign)); A = [i for i in range(len(marks)) if i not in U]
            rec['U'] = U
            key = (tuple(U), tuple(sorted((a, round(float(e[0]), 6), round(float(e[1]), 6)) for a, e in zip(assign, ex))))
            if key in seen:
                continue
            seen.add(key); done += 1
            tf = os.path.join(work, 'poses.txt')
            with open(tf, 'w', newline='\n') as g:
                for a, (cx, cy, t) in zip(assign, ex):
                    g.write('%d %d/%d %d/%d %d/%d\n' % (a, cx.numerator, cx.denominator, cy.numerator, cy.denominator, t.numerator, t.denominator))
            us = ','.join(map(str, U)); rec['runs'] = []
            for li in levels:
                lev = cfg['levels'][li]
                grid = sqlib.angle_grid(lev['grid'][1]) if lev['grid'][0] == 'uniform' else sqlib.angle_grid_adaptive(*lev['grid'][1:])
                cf = os.path.join(work, 'proof.txt'); b = os.path.join(work, 'c.cert')
                if os.path.exists(cf): os.remove(cf)
                r = sqlib.run_engine(L, rho, marks, A, A, K=len(grid) - 1, grid=grid, maxnodes=lev.get('maxnodes', 1), cert=cf, workdir=work, timeout=lev.get('timeout', 3600))
                run = dict(level=li, engine=r['result'], steps=r.get('steps'), nodes=r.get('nodes'))
                if not os.path.exists(cf):
                    open(cf, 'w').close()
                sqlib.write_bundle(b, L, rho, marks, A, A, grid, cf)
                run['tree_lines'] = sum(1 for _ in open(cf))
                p = subprocess.run([CHECK, cfgt, b, us], capture_output=True, text=True); run['check'] = p.stdout.strip()[:160]
                p = subprocess.run([CHECK, cfgt, b, us, '--trace', tf], capture_output=True, text=True); run['trace'] = p.stdout.strip()[:400]
                if li == levels[0]:
                    run['fuzz'] = []
                    for d in (0, 8, 16, 24, 40):
                        p = subprocess.run([CHECK, cfgt, b, us, '--trace', tf, '--fuzz', str(done), str(nfuzz), str(d)], capture_output=True, text=True)
                        run['fuzz'].append(p.stdout.strip()[:300].replace(b, 'c.cert'))
                run['check'] = run['check'].replace(b, 'c.cert'); run['trace'] = run['trace'].replace(b, 'c.cert')
                rec['runs'].append(run)
            rec['status'] = 'done'
            out.write(json.dumps(rec) + '\n'); out.flush()
            print(json.dumps(rec)[:1500], flush=True)
    shutil.rmtree(work, ignore_errors=True)


if __name__ == '__main__':
    main()
