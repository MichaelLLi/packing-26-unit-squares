"""certify.py -- exactness check of one tree of the pilot.

Hypothesis tree (--sel k,g):
  1. engine_f1 writes the proof tree (cuts C, splits S, exclusion leaves E, containment leaves H);
  2. checker_f1 (c1's exact checker with the additions of patch_checker.py) re-derives every polygon in exact
     rational arithmetic, verifies every cut and exclusion leaf, and prints the exact tile domains at each H leaf;
     this output is kept in chk/<name>.chk;
  3. leafcheck.py verifies the hypotheses of Theorem 1 for corner k, group g (1: H1; 2: H2, H3, G) on each H leaf with
     rigorous interval arithmetic (exact end points, python-flint arb, 128 bits).
Restricted exclusion (--constraint id --base id,id,...): steps 1 and 2 only, with the restrictions written in the
certificate header (RHALF, RBINS).
--stage2 FILE repeats step 3 on a kept checker output.

What is then established for the class, given the two checkers: every family of squares that satisfies the class
conditions of SPEC.md on board L0 satisfies the selected hypotheses (or the selected constraint).  The engine is not
trusted.  The role map of the pattern (which tile carries which role, which board symmetry) is an input.
"""
import json
import os
import subprocess
import sys
import time

import run_rounds as R
import run_hyp as H

HERE = os.path.dirname(os.path.abspath(__file__))
CHECKER = os.path.join(HERE, 'checker_f1.exe' if os.name == 'nt' else 'checker_f1')


def opt(k, d):
    return type(d)(sys.argv[sys.argv.index(k) + 1]) if k in sys.argv else d


def header(spec, restr):
    out = ['L %s' % spec['L_exact'], 'RHO %s' % spec['rho_exact'], 'MARKS %d' % len(spec['marks_exact'])]
    out += ['%s %s' % (x, y) for x, y in spec['marks_exact']]
    out.append('GRID %d' % len(spec['grid']))
    out += ['%d %d' % (p, q) for p, q in spec['grid']]
    T = spec['tiles']
    out.append('TILES %d %s' % (len(T), ' '.join(map(str, T))))
    out.append('ASSIGNED %d %s' % (len(T), ' '.join(map(str, T))))
    for r in restr:
        for (i, A, B, c) in r.get('HALF', []):
            C = c * 1024
            assert C == int(C) and A == int(A) and B == int(B)
            out.append('RHALF %d %d %d %d' % (i, int(A), int(B), int(C)))
        for (i, lo, hi) in r.get('BINS', []):
            out.append('RBINS %d %d %d' % (i, lo, hi))
    out.append('PROOF')
    return '\n'.join(out) + '\n'


def main():
    spec = json.load(open(sys.argv[1]))
    outp = sys.argv[2]
    sel = opt('--sel', '')
    cid = opt('--constraint', -1)
    base = [int(x) for x in opt('--base', '').split(',') if x]
    workdir = opt('--work', os.path.join(HERE, 'certs'))
    chkdir = opt('--chk', os.path.join(HERE, 'chk'))
    name = os.path.basename(sys.argv[1]).replace('.json', '')
    tag = ('sel' + sel.replace(',', '_')) if sel else ('c%d' % cid)
    rec = dict(rec='certify', spec=os.path.basename(sys.argv[1]), unassigned=spec['unassigned'], K=spec['K'], sel=sel, constraint=cid, base=base, arithmetic='interval')
    t0 = time.time()
    stage2 = opt('--stage2', '')
    if stage2:
        import leafcheck as LC
        out = open(stage2).read()
        v = LC.verify_output(out, spec, sel)
        rec.update(v); rec['stage2'] = os.path.basename(stage2)
        rec['verdict'] = 'PROVED' if v['proved'] else 'not proved'
        with open(outp, 'a') as f:
            f.write(json.dumps(rec) + '\n')
        print(json.dumps(rec)[:500], flush=True)
        return
    os.makedirs(workdir, exist_ok=True); os.makedirs(chkdir, exist_ok=True)
    if sel:
        # optional initial restrictions of a sub-problem: region constraints imposed (--inside) or violated (--restrict), angle bins (--bins tile:lo:hi)
        restr = [spec['constraints'][int(i)]['outside'] for i in opt('--restrict', '').split(',') if i] + [spec['constraints'][int(i)]['inside'] for i in opt('--inside', '').split(',') if i]
        if opt('--bins', ''):
            restr.append(dict(BINS=[[int(x) for x in b.split(':')] for b in opt('--bins', '').split(',')]))
        rec.update(inside=opt('--inside', ''), restrict=opt('--restrict', ''), bins=opt('--bins', ''))
        if restr:
            tag += '_' + (opt('--piece', 'piece'))
        extra = H.hyp_lines(spec, opt('--maxdepth', 110), 0.02, 2e-4, 0) + ['HYPSEL %s %s' % tuple(sel.split(',')), 'LOCALR 1.6']
    else:
        restr = [spec['constraints'][i]['inside'] for i in base] + [spec['constraints'][cid]['outside']]
        extra = ['MAXDEPTH %d' % opt('--maxdepth', 100), 'MINSPREAD 1e-6', 'OPENPRINT 0']
    tree = os.path.join(workdir, '%s_%s.tree' % (name, tag))
    cert = os.path.join(workdir, '%s_%s.cert' % (name, tag))
    spec_nc = dict(spec, controls=[])
    r = R.run_engine(spec_nc, restr, opt('--maxnodes', 5000000), opt('--maxtime', 600.0), 1.0, 0.7, cert=tree, extra=extra)
    rec.update(engine_result=r['result'], nodes=r.get('nodes'), exc=r.get('exc'), cont=r.get('cont'), steps=r.get('steps'), engine_time=r.get('time'))
    want = 'CLOSED' if sel else 'EXCLUDED'
    if r['result'] not in (want, 'EXCLUDED'):
        rec['verdict'] = 'engine did not close'
    else:
        with open(cert, 'w') as g:
            g.write(header(spec, restr))
            with open(tree) as f:
                for ln in f:
                    g.write(ln)
        rec['cert_bytes'] = os.path.getsize(cert)
        import hashlib

        def sha(p):
            h = hashlib.sha256()
            with open(p, 'rb') as f:
                for b in iter(lambda: f.read(1 << 20), b''):
                    h.update(b)
            return h.hexdigest()
        # f2: provenance for regeneration by an independent checker
        rec['cert_sha256'] = sha(cert)
        rec['engine_sha256'] = sha(R.ENGINE)
        rec['checker_sha256'] = sha(CHECKER)
        rec['spec_sha256'] = sha(sys.argv[1])
        rec['spec_file'] = os.path.basename(sys.argv[1])
        rec['grid_K'] = spec.get('K')
        rec['restrictions'] = restr
        rec['argv'] = sys.argv[1:]
        t1 = time.time()
        out = subprocess.run([CHECKER, cert], capture_output=True, text=True).stdout
        rec['checker_time'] = round(time.time() - t1, 1)
        keep = '\n'.join(ln for ln in out.splitlines() if ln.startswith(('HLEAF', 'HT ', 'ACCEPT', 'REJECT'))) + '\n'
        chk = os.path.join(chkdir, '%s_%s.chk' % (name, tag))
        with open(chk, 'w') as g:
            g.write(keep)
        rec['chk'] = os.path.basename(chk)
        last = [ln for ln in out.splitlines() if ln.startswith('ACCEPT') or ln.startswith('REJECT')]
        rec['checker'] = (last[-1][:300] if last else 'no verdict')
        acc = bool(last) and last[-1].startswith('ACCEPT')
        if acc and sel:
            try:
                import leafcheck as LC
                t2 = time.time()
                v = LC.verify_output(keep, spec, sel)
                rec.update(v); rec['leaf_time'] = round(time.time() - t2, 1)
                rec['verdict'] = 'PROVED' if (v['proved'] and v['hleaves'] == r.get('cont')) else 'leaves not all verified'
            except ImportError:
                rec['verdict'] = 'checker ACCEPT, leaves not yet verified (no python-flint)'
        elif acc:
            rec['verdict'] = 'PROVED'
        else:
            rec['verdict'] = 'checker did not accept'
        if '--keep' not in sys.argv:
            for p in (tree, cert):
                try:
                    os.remove(p)
                except OSError:
                    pass
    rec['wall'] = round(time.time() - t0, 1)
    with open(outp, 'a') as f:
        f.write(json.dumps(rec) + '\n')
    print(json.dumps({k: v for k, v in rec.items() if k not in ('base',)})[:600], flush=True)


if __name__ == '__main__':
    main()
