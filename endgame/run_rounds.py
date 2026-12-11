"""run_rounds.py -- the prover of step (ii) for one class and one lemma instance (standard library only).

Design ("complement by rounds").  The region of the Core Lemma, written in board coordinates for the
pattern of the class, is the set where all constraints of the problem file hold (one constraint per edge
of each core tile's polygon and one angle window per core tile).  A constraint c is PROVEN when the
exclusion engine shows that no family of squares satisfies the class conditions, the constraints proven
in earlier rounds, and the closed complement of c.  All constraints still open are attacked in every
round with the same set of earlier constraints, so the proofs of one round do not depend on each other.
When every constraint is proven, every family of the class lies in the region (a containment leaf by
construction), and Theorem 1 applies.  A constraint that stays open is an open root problem.

Usage: python run_rounds.py spec.json out.jsonl --rounds N1:T1,N2:T2,... [--jobs J] [--wloose W]
       [--angw A] [--assume ang|none] [--only id,id,...] [--cert DIR]
"""
import json
import os
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ENGINE = os.path.join(HERE, 'engine_f1.exe' if os.name == 'nt' else 'engine_f1')


def opt(k, d):
    return type(d)(sys.argv[sys.argv.index(k) + 1]) if k in sys.argv else d


def engine_input(spec, restr, maxnodes, maxtime, wloose, angw, cert=None, mindepth=5e-4, extra=None):
    out = ['L %.17g' % spec['L'], 'RHO %.17g' % spec['rho'], 'MARKS %d' % len(spec['marks'])]
    out += ['%.17g %.17g' % (x, y) for x, y in spec['marks']]
    out.append('K %d' % spec['K'])
    out += ['%d %d' % (p, q) for p, q in spec['grid']]
    T = spec['tiles']
    out.append('TILES %d %s' % (len(T), ' '.join(map(str, T))))
    out.append('ASSIGNED %d %s' % (len(T), ' '.join(map(str, T))))
    out.append('MAXNODES %d\nMAXTIME %.6g\nMINDEPTH %.6g\nMAXSWEEPS 400\nDUMP 0\nPAIRMODE 1\nANGW %.6g' % (maxnodes, maxtime, mindepth, angw))
    core = set(spec['core_tiles'])
    out.append('SPLITW %d %s' % (len(T), ' '.join('1' if i in core else '%.6g' % wloose for i in range(len(T)))))
    H = [h for r in restr for h in r.get('HALF', [])]
    B = [b for r in restr for b in r.get('BINS', [])]
    if H:
        out.append('HALF %d' % len(H))
        out += ['%d %.17g %.17g %.17g' % tuple(h) for h in H]
    if B:
        out.append('BINS %d' % len(B))
        out += ['%d %d %d' % tuple(b) for b in B]
    C = spec.get('controls', [])
    if C:
        out.append('CONTROLS %d %d' % (len(C), len(T)))
        for c in C:
            out += ['%.17g %.17g %.17g' % tuple(p) for p in c]
    if cert:
        out.append('CERT %s' % cert.replace('\\', '/'))
    if extra:
        out += list(extra)
    return '\n'.join(out) + '\n'


def run_engine(spec, restr, maxnodes, maxtime, wloose, angw, cert=None, keep_surv=True, extra=None):
    fd, inp = tempfile.mkstemp(suffix='.txt', prefix='f1in_')
    with os.fdopen(fd, 'w') as f:
        f.write(engine_input(spec, restr, maxnodes, maxtime, wloose, angw, cert, extra=extra))
    t0 = time.time()
    try:
        out = subprocess.run([ENGINE, inp], capture_output=True, text=True, timeout=maxtime * 3 + 600).stdout
    except subprocess.TimeoutExpired:
        out = ''
    os.remove(inp)
    res = dict(result='ERROR', wall=round(time.time() - t0, 2), surv=[], last=[])
    for line in out.splitlines():
        w = line.split()
        if not w:
            continue
        if w[0] == 'RESULT':
            res['result'] = w[1]
            for kv in w[2:]:
                k, v = kv.split('=')
                try:
                    res[k] = int(v)
                except ValueError:
                    res[k] = float(v)
        elif w[0] == 'DEPTH':
            res['depth'] = int(w[1])
        elif w[0] == 'CONTROLS':
            for kv in w[1:]:
                if '=' in kv:
                    k, v = kv.split('=')
                    res['ctrl_' + {'n': 'n', 'root_in': 'in', 'violations': 'viol'}.get(k, k)] = int(v)
            res['ctrl_in_list'] = [int(x) for x in w[w.index('in:') + 1:]]
        elif w[0] == 'OPEN':
            res.setdefault('open_nodes', []).append(dict(depth=int(w[1].split('=')[1]), fail=int(w[2].split('=')[1]), tiles=[]))
        elif w[0] == 'OPENT':
            res['open_nodes'][-1]['tiles'].append([int(w[4]), int(w[6]), w[7]] + [float(x) for x in w[9:13]] + [float(w[14])])
        elif w[0] == 'CONTROLS_VIOLATION':
            res.setdefault('violations', []).append(line)
        elif w[0] in ('SURV', 'LAST') and keep_surv:
            res['surv' if w[0] == 'SURV' else 'last'].append([int(w[4]), int(w[6]), w[7]] + [float(x) for x in w[9:13]])
    if res['result'] == 'ERROR':
        res['raw'] = out[-500:]
    return res


def main():
    spec = json.load(open(sys.argv[1]))
    outp = sys.argv[2]
    rounds = [(int(a), float(b)) for a, b in (r.split(':') for r in opt('--rounds', '1:60').split(','))]
    jobs = opt('--jobs', 1)
    wloose = opt('--wloose', 1.0)
    angw = opt('--angw', 0.7)
    assume = opt('--assume', 'none')
    only = opt('--only', '')
    certdir = opt('--cert', '')
    extra = ['MAXDEPTH %d' % opt('--maxdepth', 80), 'MINSPREAD 1e-6', 'OPENPRINT 0']
    cons = spec['constraints']
    proven = {}                                  # id -> round
    assumed = set(c['id'] for c in cons if (assume == 'ang' and c['type'] == 'ang'))
    # resume
    if os.path.exists(outp):
        for ln in open(outp):
            try:
                r = json.loads(ln)
            except Exception:
                continue
            if r.get('rec') == 'run' and r['result'] == 'EXCLUDED':
                proven[r['cid']] = r['round']
    todo = [c['id'] for c in cons if c['id'] not in proven and c['id'] not in assumed]
    if only:
        sel = set(int(x) for x in only.split(','))
        todo = [i for i in todo if i in sel]
    log = open(outp, 'a')

    def emit(d):
        log.write(json.dumps(d) + '\n'); log.flush()
    emit(dict(rec='start', spec=os.path.basename(sys.argv[1]), unassigned=spec['unassigned'], instance=spec['instance'], status=spec['inst'][4],
              K=spec['K'], rounds=rounds, wloose=wloose, angw=angw, assume=assume, n_constraints=len(cons), resumed_proven=len(proven), time=time.strftime('%Y-%m-%d %H:%M:%S')))
    cpu = 0.0
    rnd = 1 + max([0] + list(proven.values()))
    for (mn, mt) in rounds:
        while todo:                              # repeat the budget level while it makes progress
            base_ids = sorted(set(proven) | assumed)
            base = [cons[i]['inside'] for i in base_ids]

            def work(cid, rnd=rnd, base=base, base_ids=base_ids):
                cert = os.path.join(certdir, 'c%d_r%d.tree' % (cid, rnd)) if certdir else None
                r = run_engine(spec, base + [cons[cid]['outside']], mn, mt, wloose, angw, cert, extra=extra)
                r.update(rec='run', round=rnd, cid=cid, desc=cons[cid]['desc'], maxnodes=mn, maxtime=mt, base=len(base_ids), base_ids=base_ids)
                if r['result'] == 'EXCLUDED':
                    r.pop('surv', None); r.pop('last', None)
                return r
            newly = []
            with ThreadPoolExecutor(max_workers=jobs) as ex:
                for r in ex.map(work, list(todo)):
                    cpu += r.get('time', 0.0)
                    emit(r)
                    if r['result'] == 'EXCLUDED':
                        newly.append(r['cid'])
            for cid in newly:
                proven[cid] = rnd
            todo = [i for i in todo if i not in proven]
            emit(dict(rec='round', round=rnd, maxnodes=mn, maxtime=mt, newly=len(newly), proven=len(proven), assumed=len(assumed), open=len(todo), cpu=round(cpu, 1)))
            print('round %d (%d nodes, %gs): newly proven %d, proven %d, open %d, cpu %.0fs' % (rnd, mn, mt, len(newly), len(proven), len(todo), cpu), flush=True)
            rnd += 1
            if not newly:
                break
    # remainder: all proven and assumed constraints imposed; counts the controls inside (1 node)
    base = [cons[i]['inside'] for i in sorted(set(proven) | assumed)]
    r = run_engine(spec, base, 1, 600, wloose, angw, extra=extra)
    r.update(rec='remainder', proven=len(proven), assumed=len(assumed), open=todo, open_desc=[cons[i]['desc'] for i in todo])
    emit(r)
    print('remainder: %s, controls inside %s of %s, violations %s; open constraints %d' % (r['result'], r.get('ctrl_in'), r.get('ctrl_n'), r.get('ctrl_viol'), len(todo)), flush=True)


if __name__ == '__main__':
    main()
