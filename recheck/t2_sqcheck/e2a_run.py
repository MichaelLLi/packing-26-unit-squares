"""Helper e2a: regenerate each certificate with splits, check it with e1check (C++) and with the Lean checker sqcheck.

Usage: python3 e2a_run.py WORK.json OUT.jsonl --task T [--bins pool|plain|both] [--only idx,idx,..]

WORK.json comes from mkwork.py.  The classes with field task == T are handled, one at a time, in list order;
classes already recorded in OUT.jsonl are skipped (so a task can be rerun).  For each class:
  1. the engine of c1 (black box, through e1's copy of sqlib.py) is run at the recorded level; if it prints EXCLUDED
     the proof tree is joined to the exact header (sqlib.write_bundle);
  2. the SHA-256 of the file (LF line endings) is compared with the hash recorded by c1;
  3. e1check CONFIG.txt @list  (the board's configuration and the unassigned set U);
  4. sqcheck --fast file  and/or  sqcheck_pool --fast file  (Lean; reads only the certificate).
One JSON line per class is appended to OUT.jsonl.  The certificate is deleted unless something is not as expected
(engine result, hash, a verdict other than ACCEPT, USED sets that differ, USED not the complement of U); then it is
copied to keep/.

CPU guard (added 13:20, runner version 2): before each class the runner sums the CPU seconds in all records
out/prod_t*.jsonl (engine + e1check + Lean checker) and starts no further class once the sum reaches the cap, which
is the number in cpu_cap_hours.txt next to this script (143 if the file is missing).  The budget of the task is 150
CPU-hours.  An error inside the guard is printed and ignored, so the guard cannot stop a task by a fault of its own.
"""
import os, sys, json, time, hashlib, subprocess, tempfile, shutil, resource, glob
HERE = os.path.dirname(os.path.abspath(__file__))
E1 = os.path.expanduser('<cluster work folder>/e1')
sys.path.insert(0, os.path.join(E1, 'gen'))
import sqlib
from fractions import Fraction as Fr

E1CHECK = os.path.join(E1, 'e1check')
LEAN = os.path.expanduser('<cluster work folder>/leancheck/.lake/build/bin')
BINS = {'plain': os.path.join(LEAN, 'sqcheck'), 'pool': os.path.join(LEAN, 'sqcheck_pool')}
KEEP = os.path.join(HERE, 'keep')


def make_grid(spec):
    if spec[0] == 'uniform':
        return sqlib.angle_grid(spec[1])
    if spec[0] == 'adaptive':
        return sqlib.angle_grid_adaptive(spec[1], spec[2], spec[3])
    raise ValueError(spec)


def sha_lf(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        h.update(f.read().replace(b'\r\n', b'\n'))
    return h.hexdigest()


def cfg_txt_facts(path):
    """L, RHO and the marks of e1's configuration text file, as strings (for a comparison with the json)."""
    w = open(path).read().split('\n')
    d = {}; marks = []; i = 0
    while i < len(w):
        t = w[i].split()
        if t[:1] == ['L']:
            d['L'] = t[1]
        if t[:1] == ['RHO']:
            d['rho'] = t[1]
        if t[:1] == ['MARKS']:
            n = int(t[1]); marks = [tuple(w[i + 1 + k].split()[:2]) for k in range(n)]; i += n
        i += 1
    return d.get('L'), d.get('rho'), marks


def cpu_children():
    r = resource.getrusage(resource.RUSAGE_CHILDREN)
    return r.ru_utime + r.ru_stime


def run_timed(cmd, timeout, env=None):
    t0 = time.time(); c0 = cpu_children()
    try:
        res = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, env=env)
        out, err, rc = res.stdout, res.stderr, res.returncode
    except subprocess.TimeoutExpired:
        out, err, rc = '', 'TIMEOUT', -9
    return out, err, rc, round(time.time() - t0, 2), round(cpu_children() - c0, 2)


def verdict_line(out, path):
    for ln in out.splitlines():
        w = ln.split()
        if len(w) >= 2 and w[0] in ('ACCEPT', 'REJECT') and w[1] == path:
            return w
    return None


def tok(w, key):
    for x in w:
        if x.startswith(key + '='):
            return x[len(key) + 1:]
    return None


def ints(s):
    return [int(x) for x in s.split(',') if x] if s is not None else None


def lean_check(binname, path):
    env = dict(os.environ); env['LEAN_NUM_THREADS'] = '1'
    out, err, rc, wall, cpu = run_timed([BINS[binname], '--fast', path], 7200, env)
    w = verdict_line(out, path)
    d = dict(rc=rc, wall=wall, cpu=cpu)
    if w is None:
        d['verdict'] = 'ERROR'; d['line'] = ('no verdict line; ' + out[-300:] + ' | ' + err[-300:])
    else:
        d['verdict'] = w[0]; d['line'] = ' '.join(w[2:])[:600]
        if w[0] == 'ACCEPT':
            d['used'] = ints(tok(w, 'used')); d['tiles'] = ints(tok(w, 'tiles'))
            for k in ('steps', 'cuts', 'pair', 'leaves', 'splits'):
                v = tok(w, k); d[k] = int(v) if v is not None else None
    if (d['verdict'] == 'ACCEPT') != (rc == 0):
        d['rc_inconsistent'] = True
    return d


def cpu_recorded_hours(outdir):
    s = 0.0
    for f in glob.glob(os.path.join(outdir, 'prod_t*.jsonl')):
        for ln in open(f, errors='replace'):
            try:
                r = json.loads(ln)
            except Exception:
                continue
            s += (r.get('etime') or 0) + ((r.get('e1') or {}).get('cpu') or 0) + ((r.get('sq_pool') or {}).get('cpu') or 0) + ((r.get('sq_plain') or {}).get('cpu') or 0)
    return s / 3600.0


def over_budget(outdir):
    """True if the recorded CPU-hours have reached the cap.  Never raises."""
    try:
        cap = 143.0
        cp = os.path.join(HERE, 'cpu_cap_hours.txt')
        if os.path.exists(cp):
            cap = float(open(cp).read().split()[0])
        used = cpu_recorded_hours(outdir)
        print('cpu guard: %.2f CPU-hours recorded, cap %.1f' % (used, cap), flush=True)
        return used >= cap
    except Exception as e:
        print('cpu guard failed and is ignored: %r' % (e,), flush=True)
        return False


def main():
    workp, outp = sys.argv[1:3]

    def opt(name, default=None):
        return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default
    task = int(opt('--task')); bins = opt('--bins', 'pool'); bins = ['plain', 'pool'] if bins == 'both' else [bins]
    only = opt('--only'); only = set(map(int, only.split(','))) if only else None
    work = [c for c in json.load(open(workp)) if c['task'] == task and (only is None or c['idx'] in only)]
    done = set()
    if os.path.exists(outp):
        for ln in open(outp):
            try:
                r = json.loads(ln); done.add((r['tag'], r['idx']))
            except Exception:
                pass
    tmp = tempfile.mkdtemp(prefix='e2a_', dir=os.environ.get('TMPDIR') or None)
    os.makedirs(KEEP, exist_ok=True)
    cfgs = {}; grids = {}
    host = os.uname()[1]
    with open(outp, 'a') as out:
        for c in work:
            if (c['tag'], c['idx']) in done:
                continue
            if over_budget(os.path.dirname(os.path.abspath(outp))):
                print('BUDGET STOP before %s idx %d; the remaining classes of this task are not run' % (c['tag'], c['idx']), flush=True)
                break
            if c['cfg'] not in cfgs:
                p = os.path.join(E1, 'cfg', 'cfg_%s.json' % c['cfg'])
                if not os.path.exists(p):
                    p = os.path.join(HERE, 'cfg', 'cfg_%s.json' % c['cfg'])     # the "last" configuration of board 28/5 (copied from the PC)
                cfg = json.load(open(p))
                tL, trho, tmarks = cfg_txt_facts(os.path.join(E1, 'cfg', c['cfgtxt'] + '.txt'))
                same = (Fr(tL) == Fr(cfg['L']) and Fr(trho) == Fr(cfg['rho']) and len(tmarks) == len(cfg['marks'])
                        and all(Fr(a) == Fr(x) and Fr(b) == Fr(y) for (a, b), (x, y) in zip(tmarks, cfg['marks'])))
                cfgs[c['cfg']] = (cfg, same)
            cfg, cfg_same = cfgs[c['cfg']]
            L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
            cfgt = os.path.join(E1, 'cfg', c['cfgtxt'] + '.txt')
            lev = cfg['levels'][c['level']]
            gk = json.dumps(lev['grid'])
            if gk not in grids:
                grids[gk] = make_grid(lev['grid'])
            grid = grids[gk]
            U = list(c['U']); A = [i for i in range(len(marks)) if i not in U]
            cf = os.path.join(tmp, 'proof_%d.txt' % c['idx'])
            kw = {}
            if any(k in lev for k in ('engine', 'probe', 'maxdepth', 'probesweeps')):
                kw = dict(engine=lev.get('engine'), probe=lev.get('probe', 0), maxdepth=lev.get('maxdepth', 80), probesweeps=lev.get('probesweeps', 40))
            if 'maxsweeps' in lev:
                kw['maxsweeps'] = lev['maxsweeps']
            t0 = time.time()
            r = sqlib.run_engine(L, rho, marks, A, A, K=len(grid) - 1, grid=grid, maxnodes=lev.get('maxnodes', 1), mindepth=lev.get('mindepth', 5e-4),
                                 wtheta=lev.get('wtheta', 0.6), pairmode=lev.get('pairmode', 1), cert=cf, workdir=tmp, timeout=lev.get('timeout', 3600), **kw)
            rec = dict(tag=c['tag'], board=c['board'], idx=c['idx'], U=U, level=c['level'], flagged=c.get('flagged'), task=task, host=host,
                       cfg_json_equals_txt=cfg_same, engine=r['result'], nodes=r.get('nodes'), steps=r.get('steps'),
                       steps_equal_c1=(r.get('steps') == c.get('steps')), etime=round(time.time() - t0, 2))
            bad = False
            if r['result'] == 'EXCLUDED' and os.path.exists(cf):
                b = os.path.join(tmp, 'class_%s.cert' % '_'.join(map(str, U)))
                sqlib.write_bundle(b, L, rho, marks, A, A, grid, cf)
                os.remove(cf)
                rec['bytes'] = os.path.getsize(b)
                rec['sha256'] = sha_lf(b); rec['sha_ok'] = (rec['sha256'] == c.get('sha256'))
                # e1check
                lf = os.path.join(tmp, 'list.txt')
                with open(lf, 'w') as f:
                    f.write('%s %s\n' % (b, ','.join(map(str, U))))
                o, e, rc, wall, cpu = run_timed([E1CHECK, cfgt, '@' + lf], 7200)
                w = verdict_line(o, b)
                e1 = dict(rc=rc, wall=wall, cpu=cpu)
                if w is None:
                    e1['verdict'] = 'ERROR'; e1['line'] = ('no verdict line; ' + o[-300:] + ' | ' + e[-300:])
                else:
                    e1['verdict'] = w[0]; e1['line'] = ' '.join(w[2:])[:600]
                    if w[0] == 'ACCEPT':
                        e1['used'] = ints(tok(w, 'used'))
                        for k in ('cuts', 'splits', 'leaves'):
                            v = tok(w, k); e1[k] = int(v) if v is not None else None
                rec['e1'] = e1
                # Lean
                for bn in bins:
                    rec['sq_' + bn] = lean_check(bn, b)
                sq = [rec['sq_' + bn] for bn in bins]
                rec['e1_verdict'] = e1['verdict']
                rec['sq_verdict'] = sq[0]['verdict'] if all(s['verdict'] == sq[0]['verdict'] for s in sq) else 'MIXED'
                useds = [e1.get('used')] + [s.get('used') for s in sq]
                rec['used_equal'] = all(u is not None and u == useds[0] for u in useds)
                rec['used_is_complement_of_U'] = (useds[0] == A)
                rec['sq_tiles_is_complement_of_U'] = all(s.get('tiles') == A for s in sq)
                rec['counters_equal'] = all(s.get('cuts') == e1.get('cuts') and s.get('splits') == e1.get('splits') and s.get('leaves') == e1.get('leaves') for s in sq)
                bad = not (rec['sha_ok'] and rec['e1_verdict'] == 'ACCEPT' and rec['sq_verdict'] == 'ACCEPT' and rec['used_equal'] and rec['used_is_complement_of_U'])
                if bad:
                    kp = os.path.join(KEEP, '%s_%s' % (c['tag'], os.path.basename(b)))
                    shutil.copy(b, kp)
                    rec['kept'] = kp
                os.remove(b)
            else:
                rec['e1_verdict'] = rec['sq_verdict'] = 'NOTREGEN'
                if os.path.exists(cf):
                    os.remove(cf)
            rec['finding'] = bad or rec['engine'] != 'EXCLUDED'
            out.write(json.dumps(rec) + '\n'); out.flush()
    shutil.rmtree(tmp, ignore_errors=True)


if __name__ == '__main__':
    main()
