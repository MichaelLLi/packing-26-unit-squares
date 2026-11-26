"""h1_certify.py -- one sub-problem of the south-west group-2 tree of class (10,12,13,19): engine, then exact check.

The sub-problem is the statement (corner SW, group 2) of LEAF_SPEC.md under restrictions:
  --M m          refined grid specs/c10_12_13_19_r<m>.json (m = 1: the K = 270 grid of agent f1)
  --bin a [--sub j]   inner square (tile 5, mark 5): old bin a of the K = 270 grid, or its sub-bin j (0 <= j < m)
  --bins lo:hi   alternatively a range of new bin indices for tile 5
  --awin 1|0     corner square (tile 0, mark 0): 1 = angle within the window (old bins 0-5 and 264-269), 0 = none
  --half "tile A B C;..."   closed half-planes A x + B y <= C/1024 for the centre of a tile (integers)
Steps: (1) engine_f1 with the split rule of the runs of agent f1 (HYPSEL 0 2, LOCALR 1.6, HSPLIT 0.02) writes the
proof tree; (2) unless --nocheck, checker_f1 verifies the certificate exactly (header with RBINS / RHALF lines);
(3) H leaves, if any, are verified by leafcheck.py.  One JSON record is appended to OUT.
Usage: python h1_certify.py OUT.jsonl --tag T --M m --bin a [--sub j] [--half ...] [--maxtime s] [--nocheck] [--keep]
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
CHECKER = os.path.join(HERE, 'checker_f1.exe' if os.name == 'nt' else 'checker_f1')
E1CHECK = os.path.join(HERE, 'e1check2.exe' if os.name == 'nt' else 'e1check2')
E1CFG = os.path.join(HERE, 'e1_n26master_56214_10000.txt')
LO, HI = 92, 107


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
    outp = sys.argv[1]
    tag = opt('--tag', 'piece')
    M = opt('--M', 1)
    gname = opt('--grid', '')        # banded grid specs/c10_12_13_19_<name>.json (mk_spec_bands.py); otherwise the grid r<M>
    specname = 'c10_12_13_19_%s.json' % (gname if gname else 'r%d' % M)
    spec = json.load(open(os.path.join(HERE, 'specs', specname)))
    K = spec['K']
    if gname:
        o2n = spec['old2new']
    else:
        shift = (HI - LO + 1) * (M - 1)
        o2n = [[a, a] if a < LO else ([LO + (a - LO) * M, LO + (a - LO) * M + M - 1] if a <= HI else [a + shift, a + shift]) for a in range(270)]
    restr = []
    awin = opt('--awin', 1)          # 1: whole window (old bins 0-5 and 264-269); 2: old bins 0-5 only; 3: old bins 264-269 only; 0: none
    wlo = [0, o2n[0][0], o2n[5][1]]
    whi = [0, o2n[264][0], o2n[269][1]]
    if awin == 1:
        restr.append(dict(BINS=[wlo, whi]))
    elif awin == 2:
        restr.append(dict(BINS=[wlo]))
    elif awin == 3:
        restr.append(dict(BINS=[whi]))
    if '--bin' in sys.argv:
        a = opt('--bin', 92)
        assert LO <= a <= HI
        lo, hi = o2n[a]
        if '--bin2' in sys.argv:         # run of old bins a .. bin2
            a2 = opt('--bin2', a)
            assert a <= a2 <= HI
            hi = o2n[a2][1]
        if '--sub' in sys.argv:          # one sub-bin of the old bin, or with --nsub n a run of n consecutive sub-bins
            j = opt('--sub', 0)
            n = opt('--nsub', 1)
            assert 0 <= j and lo + j + n - 1 <= hi
            lo, hi = lo + j, lo + j + n - 1
    else:
        lo, hi = [int(x) for x in opt('--bins', '').split(':')]
    restr.append(dict(BINS=[[5, lo, hi]]))
    if '--whole' in sys.argv:            # a whole statement tree: no restriction at all
        restr = []
        lo, hi = 0, K - 1
    if '--dry' in sys.argv:
        print(specname, K, restr, spec['grid_theta'][lo], spec['grid_theta'][hi + 1])
        return
    h = opt('--half', '')
    if h:
        restr.append(dict(HALF=[[int(q.split()[0]), int(q.split()[1]), int(q.split()[2]), int(q.split()[3]) / 1024.0] for q in h.split(';')]))
    maxtime = opt('--maxtime', 3000.0)
    maxdepth = opt('--maxdepth', 110)
    sv = sys.argv[:]
    hsplit = opt('--hsplit', 0.02)
    sel = opt('--sel', '0,2')        # statement: corner,group (default: south-west corner, group 2)
    sys.argv = ['x', '--sel', sel, '--localr', str(opt('--localr', 1.6))]
    extra = H.hyp_lines(spec, maxdepth, hsplit, 2e-4, 0)
    sys.argv = sv
    ex = opt('--extra', '')
    if ex:
        extra += ex.split(';')
    eng = opt('--engine', '')
    if eng:                       # engine_h1: engine_f1 plus the key NOANG (tiles whose angle bins the search never splits)
        R.ENGINE = os.path.join(HERE, eng + ('.exe' if os.name == 'nt' else ''))
    work = opt('--work', os.path.join(HERE, 'certs'))
    os.makedirs(work, exist_ok=True)
    os.makedirs(os.path.join(HERE, 'chk'), exist_ok=True)
    tree = os.path.join(work, tag + '.tree')
    cert = os.path.join(work, tag + ('.e1cert' if '--e1only' in sys.argv else '.cert'))   # --e1only: separate copy, the other checker may be reading .cert
    rec = dict(rec='h1_certify', tag=tag, unassigned=spec['unassigned'], spec=specname, K=K, M=M, grid=gname, sel=sel, restr=restr,
               tile5_bins=[lo, hi], t_interval=['%d/%d' % tuple(spec['grid'][lo]), '%d/%d' % tuple(spec['grid'][hi + 1])],
               theta_interval=[spec['grid_theta'][lo], spec['grid_theta'][hi + 1]], half=h, awin=opt('--awin', 1), maxtime=maxtime,
               localr=opt('--localr', 1.6), hsplit=opt('--hsplit', 0.02), extra=ex,
               host=os.environ.get('HOSTNAME') or os.environ.get('COMPUTERNAME'), when=time.strftime('%Y-%m-%d %H:%M:%S'))
    t0 = time.time()
    if '--checkonly' in sys.argv:
        # second stage: the proof tree of an earlier engine run (kept with --keep) is checked; the engine record is read from --from
        prev = [json.loads(l) for l in open(opt('--from', outp)) if l.strip()]
        prev = [p for p in prev if p.get('tag') == tag and p.get('engine_result') in ('EXCLUDED', 'CLOSED')]
        assert prev, 'no closed engine record for ' + tag
        assert prev[-1]['restr'] == restr and prev[-1]['spec'] == rec['spec'], 'restrictions differ from the engine run'
        r = dict(result=prev[-1]['engine_result'], nodes=prev[-1]['nodes'], exc=prev[-1]['exc'], cont=prev[-1]['cont'], time=prev[-1]['engine_time'],
                 steps=prev[-1].get('steps'), depth=prev[-1].get('depth'))
        rec['stage'] = 'checkonly'
    else:
        r = R.run_engine(dict(spec, controls=[]), restr, opt('--maxnodes', 5000000), maxtime, opt('--wloose', 1.0), opt('--angw', 0.7), cert=tree, extra=extra)
    rec.update(engine_result=r['result'], nodes=r.get('nodes'), exc=r.get('exc'), cont=r.get('cont'), open=r.get('open'), unexp=r.get('unexp'),
               depth=r.get('depth'), steps=r.get('steps'), engine_time=r.get('time'), mexc=r.get('mexc'), munexp=r.get('munexp'),
               last=r.get('last'), surv=r.get('surv'))
    if r['result'] in ('EXCLUDED', 'CLOSED') and '--nocheck' not in sys.argv and '--checkonly' not in sys.argv:
        # preliminary record, so that the engine verdict is on file while the exact check runs
        with open(outp, 'a') as f:
            f.write(json.dumps(dict(rec, verdict='engine closed (floating point), check pending', stage='engine', wall=round(time.time() - t0, 1))) + chr(10))
    if r['result'] not in ('EXCLUDED', 'CLOSED'):
        rec['verdict'] = 'engine did not close'
    elif '--nocheck' in sys.argv:
        rec['verdict'] = 'engine closed (floating point), not checked'
    else:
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
        # second, independent exact checker: e1check2 of agent e1 (copied binary and board file), run first because it is faster
        if os.path.exists(E1CHECK) and '--noe1' not in sys.argv:
            t1 = time.time()
            p = subprocess.run([E1CHECK, E1CFG, cert, ','.join(map(str, spec['unassigned'])), '--leaf', os.path.join(HERE, 'chk', tag + '.e1chk')],
                               capture_output=True, text=True)
            l1 = [ln for ln in p.stdout.splitlines() if ln.startswith(('ACCEPT', 'REJECT'))]
            rec['e1check2_time'] = round(time.time() - t1, 1)
            rec['e1check2'] = (' '.join(l1[-1].split())[:600] if l1 else 'no verdict: ' + p.stderr[:200])
            with open(outp, 'a') as f:
                f.write(json.dumps(dict(rec, verdict='e1check2: ' + rec['e1check2'].split()[0] + '; checker_f1 pending', stage='e1check2',
                                        wall=round(time.time() - t0, 1))) + chr(10))
        if '--e1only' in sys.argv:
            return
        t1 = time.time()
        out = subprocess.run([CHECKER, cert], capture_output=True, text=True).stdout
        rec['checker_time'] = round(time.time() - t1, 1)
        keep = '\n'.join(ln for ln in out.splitlines() if ln.startswith(('HLEAF', 'HT ', 'ACCEPT', 'REJECT'))) + '\n'
        open(os.path.join(HERE, 'chk', tag + '.chk'), 'w').write(keep)
        last = [ln for ln in out.splitlines() if ln.startswith('ACCEPT') or ln.startswith('REJECT')]
        rec['checker'] = (last[-1][:400] if last else 'no verdict')
        acc = bool(last) and last[-1].startswith('ACCEPT')
        if acc and (r.get('cont') or 0) > 0:
            import leafcheck as LC
            v = LC.verify_output(keep, spec, sel)
            rec.update(v)
            rec['verdict'] = 'PROVED' if (v['proved'] and v['hleaves'] == r.get('cont')) else 'leaves not all verified'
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
    print(json.dumps({k: v for k, v in rec.items() if k not in ('last', 'surv', 'restr')})[:900], flush=True)


if __name__ == '__main__':
    main()
