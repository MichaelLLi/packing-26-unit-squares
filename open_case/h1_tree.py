"""h1_tree.py -- one statement tree of a class for a given pattern, with optional restrictions (agent h1).

Usage: python h1_tree.py SPEC.json OUT.jsonl --sel k,g [--piece NAME] [--rbins "i lo hi;i lo hi;..."] [--maxtime s]
                        [--maxnodes n] [--engine engine_h1] [--extra "KEY v;KEY v"] [--hsplit x] [--localr r]
                        [--nocheck] [--checkonly] [--keep]
SPEC.json is a problem file in f1's format (L_exact, rho_exact, marks_exact, tiles, grid, h, role_mark, ...); the
pattern of the tree is its (h, role_mark).  --rbins restricts tiles (position i in the tile list) to closed ranges of
angle bins; several lines for one tile form a union (header lines RBINS of LEAF_SPEC.md Section 5).
Steps: (1) the engine writes the proof tree; (2) e1check2 (agent e1) and checker_f1 (agent f1) check the certificate
exactly; (3) leafcheck.py (agent f1) verifies the hypotheses of the statement on every containment leaf, on the
node states printed by checker_f1.  The leaf-domain file is chk/<problem>_sel<k>_<g>[_<piece>].chk, the name that
d1's verifier expects.  One JSON record per stage is appended to OUT.jsonl; the last one carries the verdict:
PROVED = checker_f1 accepted and every containment leaf verified.
"""
import hashlib
import json
import os
import subprocess
import sys
import time

import run_rounds as R
import run_hyp as H

HERE = os.path.dirname(os.path.abspath(__file__))
EXE = '.exe' if os.name == 'nt' else ''
CHECKER = os.path.join(HERE, 'checker_f1' + EXE)
E1CHECK = os.path.join(HERE, 'e1check2' + EXE)
E1CFG = os.path.join(HERE, 'e1_n26master_56214_10000.txt')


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
        for (i, lo, hi) in r.get('BINS', []):
            out.append('RBINS %d %d %d' % (i, lo, hi))
    out.append('PROOF')
    return '\n'.join(out) + '\n'


def main():
    specp, outp = sys.argv[1], sys.argv[2]
    spec = json.load(open(specp))
    problem = os.path.basename(specp)[:-5]
    sel = opt('--sel', '0,1')
    piece = opt('--piece', '')
    name = '%s_sel%s%s' % (problem, sel.replace(',', '_'), ('_' + piece) if piece else '')
    restr = []
    rb = opt('--rbins', '')
    if rb:
        restr.append(dict(BINS=[[int(v) for v in q.split()] for q in rb.split(';') if q.strip()]))
    maxtime = opt('--maxtime', 600.0)
    hsplit = opt('--hsplit', 0.02)
    localr = opt('--localr', 1.6)
    ex = opt('--extra', '')
    eng = opt('--engine', '')
    sv = sys.argv[:]
    sys.argv = ['x', '--sel', sel, '--localr', str(localr)]
    extra = H.hyp_lines(spec, 110, hsplit, 2e-4, 0)
    sys.argv = sv
    if ex:
        extra += ex.split(';')
    if eng:
        R.ENGINE = os.path.join(HERE, eng + EXE)
    work = opt('--work', os.path.join(HERE, 'certs'))
    os.makedirs(work, exist_ok=True)
    os.makedirs(os.path.join(HERE, 'chk'), exist_ok=True)
    tree = os.path.join(work, name + '.tree')
    cert = os.path.join(work, name + '.cert')
    rec = dict(rec='h1_tree', tag=name, problem=problem, unassigned=spec['unassigned'], K=spec['K'], h=spec['h'], role_mark=spec['role_mark'], sel=sel, piece=piece,
               restr=restr, restriction_lines=[ln for ln in header(spec, restr).splitlines() if ln.startswith('RBINS')], maxtime=maxtime, hsplit=hsplit,
               localr=localr, extra=ex, engine=eng or 'engine_f1', host=os.environ.get('HOSTNAME') or os.environ.get('COMPUTERNAME'),
               when=time.strftime('%Y-%m-%d %H:%M:%S'))
    t0 = time.time()

    def emit(d):
        with open(outp, 'a') as f:
            f.write(json.dumps(d) + chr(10))
    if '--checkonly' in sys.argv:
        prev = [json.loads(l) for l in open(outp) if l.strip()]
        prev = [p for p in prev if p.get('tag') == name and p.get('engine_result') in ('EXCLUDED', 'CLOSED')]
        assert prev and prev[-1]['restr'] == restr, 'no matching engine record for ' + name
        r = dict(result=prev[-1]['engine_result'], nodes=prev[-1]['nodes'], exc=prev[-1]['exc'], cont=prev[-1]['cont'], time=prev[-1]['engine_time'])
    else:
        r = R.run_engine(dict(spec, controls=[]), restr, opt('--maxnodes', 2000000), maxtime, 1.0, 0.7, cert=tree, extra=extra)
    rec.update(engine_result=r['result'], nodes=r.get('nodes'), exc=r.get('exc'), cont=r.get('cont'), open=r.get('open'), unexp=r.get('unexp'),
               depth=r.get('depth'), engine_time=r.get('time'), mexc=r.get('mexc'), mcont=r.get('mcont'), mopen=r.get('mopen'), munexp=r.get('munexp'),
               hf=[r.get('hf%d' % i) for i in range(1, 8)], last=r.get('last'))
    if r['result'] not in ('EXCLUDED', 'CLOSED'):
        rec['verdict'] = 'engine did not close'
        if '--keep' not in sys.argv:
            try:
                os.remove(tree)
            except OSError:
                pass
        emit(rec)
        print(json.dumps({k: v for k, v in rec.items() if k not in ('last', 'role_mark')})[:700], flush=True)
        return
    emit(dict(rec, verdict='engine closed (floating point), check pending', stage='engine', wall=round(time.time() - t0, 1)))
    if '--nocheck' in sys.argv:
        return
    with open(cert, 'w', newline='\n') as g:
        g.write(header(spec, restr))
        with open(tree) as f:
            for ln in f:
                g.write(ln)
    rec['cert_bytes'] = os.path.getsize(cert)
    hsh = hashlib.sha256()
    with open(cert, 'rb') as f:
        for blk in iter(lambda: f.read(1 << 20), b''):
            hsh.update(blk)
    rec['cert_sha256'] = hsh.hexdigest()
    if os.path.exists(E1CHECK):
        t1 = time.time()
        p = subprocess.run([E1CHECK, E1CFG, cert, ','.join(map(str, spec['unassigned'])), '--leaf', os.path.join(HERE, 'chk', name + '.e1chk')],
                           capture_output=True, text=True)
        l1 = [ln for ln in p.stdout.splitlines() if ln.startswith(('ACCEPT', 'REJECT'))]
        rec['e1check2_time'] = round(time.time() - t1, 1)
        rec['e1check2'] = (' '.join(l1[-1].split())[:600] if l1 else 'no verdict: ' + p.stderr[:200])
        # e1check2 is the checker of record (coordinator, 12:25: checker_f1 has the cache defect of checker_fast).  The
        # containment leaves are verified on the node states that e1check2 wrote itself (file .e1chk).
        e1acc = rec['e1check2'].startswith('ACCEPT')
        if e1acc and (r.get('cont') or 0) > 0:
            import leafcheck as LC
            txt = open(os.path.join(HERE, 'chk', name + '.e1chk')).read() + chr(10) + rec['e1check2'] + chr(10)
            v1 = LC.verify_output(txt, spec, sel)
            rec['e1_leaves'] = dict(hleaves=v1['hleaves'], hleaves_checker=v1['hleaves_checker'], leaves_verified=v1['leaves_verified'], n_leaf_fails=v1['n_leaf_fails'],
                                    smallest_margin=v1['smallest_margin'], proved=v1['proved'])
            rec['verdict_e1'] = 'PROVED' if (v1['proved'] and v1['hleaves'] == r.get('cont')) else 'leaves not all verified'
        elif e1acc:
            rec['verdict_e1'] = 'PROVED' if 'hleaves=0' in rec['e1check2'] else 'unexpected containment leaves'
        else:
            rec['verdict_e1'] = 'e1check2 did not accept'
        emit(dict(rec, verdict='e1check2: ' + rec['e1check2'].split()[0] + '; checker_f1 ' + ('not run' if '--nof1' in sys.argv else 'pending'), stage='e1check2', wall=round(time.time() - t0, 1)))
        if '--nof1' in sys.argv:
            if '--keep' not in sys.argv:
                for p in (tree, cert):
                    try:
                        os.remove(p)
                    except OSError:
                        pass
            print(json.dumps({k: v for k, v in rec.items() if k not in ('last', 'role_mark', 'restr')})[:900], flush=True)
            return
    t1 = time.time()
    out = subprocess.run([CHECKER, cert], capture_output=True, text=True).stdout
    rec['checker_time'] = round(time.time() - t1, 1)
    keep = '\n'.join(ln for ln in out.splitlines() if ln.startswith(('HLEAF', 'HT ', 'ACCEPT', 'REJECT'))) + '\n'
    open(os.path.join(HERE, 'chk', name + '.chk'), 'w', newline='\n').write(keep)
    rec['chk'] = name + '.chk'
    last = [ln for ln in out.splitlines() if ln.startswith('ACCEPT') or ln.startswith('REJECT')]
    rec['checker'] = (last[-1][:500] if last else 'no verdict')
    acc = bool(last) and last[-1].startswith('ACCEPT')
    if acc:
        if (r.get('cont') or 0) > 0:
            import leafcheck as LC
            t2 = time.time()
            v = LC.verify_output(keep, spec, sel)
            rec.update(v)
            rec['leaf_time'] = round(time.time() - t2, 1)
            rec['verdict'] = 'PROVED' if (v['proved'] and v['hleaves'] == r.get('cont')) else 'leaves not all verified'
        else:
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
    emit(rec)
    print(json.dumps({k: v for k, v in rec.items() if k not in ('last', 'role_mark', 'restr')})[:900], flush=True)


if __name__ == '__main__':
    main()
