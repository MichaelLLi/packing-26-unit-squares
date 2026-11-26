"""Regenerate one statement tree of agent f1 and check it with e1check2 (my tree checker with H leaves).

Usage: python gen_f1.py F1DIR SPEC.json OUT.jsonl --sel k,g [--inside ids] [--restrict ids] [--bins t:lo:hi,...]
                        [--piece NAME] [--maxdepth D] [--maxnodes N] [--maxtime T] [--work DIR] [--chk DIR] [--keep]

Generator side (f1's code, used as a black box that writes a file): run_rounds.run_engine (engine_f1), run_hyp.hyp_lines
and certify.header, called with the arguments of certify.py.  checker_f1 and leafcheck are neither run nor read.
Checker side (mine): e1check2 --leaf writes the leaf-domain file chk_e1/<name>_<tag>.chk, computed from its own state.
One record is appended to OUT.jsonl.
"""
import hashlib
import json
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
F1DIR = os.path.abspath(sys.argv[1])
sys.path.insert(0, F1DIR)
MYARGS = sys.argv[:]


def opt(k, d):
    return type(d)(MYARGS[MYARGS.index(k) + 1]) if k in MYARGS else d


def main():
    specp, outp = MYARGS[2], MYARGS[3]
    sel = opt('--sel', ''); inside = opt('--inside', ''); restrict = opt('--restrict', ''); bins = opt('--bins', ''); piece = opt('--piece', 'piece')
    work = opt('--work', os.path.join(HERE, 'work', 'f1')); chkdir = opt('--chk', os.path.join(HERE, 'chk_e1'))
    cfgt = opt('--cfg', os.path.join(HERE, 'cfg', 'n26master_56214_10000.txt'))
    os.makedirs(work, exist_ok=True); os.makedirs(chkdir, exist_ok=True)
    # f1's modules read their options from sys.argv: give them the command line that certify.py had
    argv = ['certify.py', specp, outp, '--sel', sel]
    for k in ('--inside', '--restrict', '--bins', '--piece', '--maxdepth', '--maxnodes', '--maxtime'):
        if k in MYARGS:
            argv += [k, MYARGS[MYARGS.index(k) + 1]]
    sys.argv = argv
    import run_rounds as R
    import run_hyp as H
    import certify as C
    spec = json.load(open(specp))
    name = os.path.basename(specp).replace('.json', '')
    tag = 'sel' + sel.replace(',', '_')
    restr = [spec['constraints'][int(i)]['outside'] for i in restrict.split(',') if i] + [spec['constraints'][int(i)]['inside'] for i in inside.split(',') if i]
    if bins:
        restr.append(dict(BINS=[[int(x) for x in b.split(':')] for b in bins.split(',')]))
    if restr:
        tag += '_' + piece
    extra = H.hyp_lines(spec, C.opt('--maxdepth', 110), 0.02, 2e-4, 0) + ['HYPSEL %s %s' % tuple(sel.split(',')), 'LOCALR 1.6']
    tree = os.path.join(work, '%s_%s.tree' % (name, tag)); cert = os.path.join(work, '%s_%s.cert' % (name, tag))
    rec = dict(rec='e1_gen_f1', spec=os.path.basename(specp), unassigned=spec['unassigned'], K=spec['K'], sel=sel, inside=inside, restrict=restrict, bins=bins, piece=piece if restr else '')
    t0 = time.time()
    r = R.run_engine(dict(spec, controls=[]), restr, C.opt('--maxnodes', 5000000), C.opt('--maxtime', 600.0), 1.0, 0.7, cert=tree, extra=extra)
    rec.update(engine_result=r['result'], nodes=r.get('nodes'), exc=r.get('exc'), cont=r.get('cont'), steps=r.get('steps'), engine_time=round(time.time() - t0, 1))
    if r['result'] not in ('CLOSED', 'EXCLUDED'):
        rec['verdict'] = 'engine did not close'
    else:
        with open(cert, 'w') as g:
            g.write(C.header(spec, restr))
            with open(tree) as f:
                for ln in f:
                    g.write(ln)
        rec['cert_bytes'] = os.path.getsize(cert)
        h = hashlib.sha256()
        with open(cert, 'rb') as f:
            h.update(f.read().replace(b'\r\n', b'\n'))
        rec['sha256_lf'] = h.hexdigest()
        rec['header_restrictions'] = [ln.strip() for ln in C.header(spec, restr).splitlines() if ln.startswith(('RHALF', 'RBINS'))]
        chk = os.path.join(chkdir, '%s_%s.chk' % (name, tag))
        t1 = time.time()
        us = ','.join(map(str, spec['unassigned']))
        p = subprocess.run([os.path.join(HERE, 'e1check2.exe' if os.name == 'nt' else 'e1check2'), cfgt, cert, us, '--leaf', chk], capture_output=True, text=True)
        rec['checker_time'] = round(time.time() - t1, 1)
        last = [ln for ln in p.stdout.splitlines() if ln.startswith(('ACCEPT', 'REJECT'))]
        rec['e1check2'] = (' '.join(last[-1].split()[:1] + last[-1].split()[2:])[:500] if last else 'no verdict: ' + p.stderr[:200])
        rec['verdict'] = last[-1].split()[0] if last else 'ERROR'
        rec['chk'] = os.path.basename(chk)
        if '--keep' not in MYARGS:
            for q in (tree, cert):
                try:
                    os.remove(q)
                except OSError:
                    pass
    rec['wall'] = round(time.time() - t0, 1)
    with open(outp, 'a') as f:
        f.write(json.dumps(rec) + '\n')
    print(json.dumps(rec)[:700], flush=True)


if __name__ == '__main__':
    main()
