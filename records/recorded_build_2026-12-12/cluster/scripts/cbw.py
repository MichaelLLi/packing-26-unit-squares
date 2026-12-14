"""cbw.py -- worker of the clean build.  Runs on the build host only, inside an LSF job of one slot.

  python3 cbw.py                 loop: claim the ready task of highest priority, run it, record it
  python3 cbw.py --single TASK   run one named task now (the Lake build and the final file, in their own jobs)

Every step of every attempt is recorded: the exact command (argv), its folder, the variables set for it, the exit
code, wall seconds, user and system CPU seconds and peak memory of the process and its children (os.wait4), and its
standard output and error (one file per step on the host, gzip-compressed after the step; non-empty outputs up to
256 KB are also appended to $H/raw).  One JSON line per attempt goes to $H/records/att.<worker>.jsonl and one per
step to $H/records/steps.<worker>.jsonl, written as soon as the attempt ends.
"""
import os, sys, json, time, shlex, socket, hashlib, shutil, subprocess, fcntl, gzip, re, glob, signal

R = os.environ['R']; H = os.environ['H']; S = os.environ['S']; T = os.environ['T']
REPO = os.path.join(R, 'repo')
LEAN = os.path.join(T, 'bin', 'lean')
HOST = os.environ['CB_HOST']
sys.path.insert(0, S)
import cbq

WID = os.environ.get('LSB_JOBID', 'local%d' % os.getpid())
LIMIT = float(os.environ.get('CB_LIMIT_S', 72 * 3600 - 1200))
T0 = time.time()
HOSTTAG = 'host-' + hashlib.sha256(socket.gethostname().encode()).hexdigest()[:8]
PY = sys.executable
L3 = os.path.join(R, 'l3facts', '.lake', 'build', 'lib')
L5 = os.path.join(R, 'l5tree', '.lake', 'build', 'lib')
PLUG3 = ['--plugin=%s/libl3facts_%s.so' % (L3, m) for m in ('SqCheck', 'SqCli', 'SqClass')]
PLUG5 = ['--plugin=%s/libl5tree_%s.so' % (L5, m) for m in ('SqCheck', 'SqTreeCli', 'SqClassTree')]
PKGS = ['Cli', 'batteries', 'Qq', 'aesop', 'proofwidgets', 'importGraph', 'LeanSearchClient', 'plausible', 'mathlib']


def utc(t=None):
    return time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime(t or time.time()))


def sha_file(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 20), b''):
            h.update(b)
    return h.hexdigest()


def safe(tid):
    return re.sub(r'[^A-Za-z0-9_.-]', '_', tid)


def append(path, line):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'a') as f:
        f.write(line + '\n')
        f.flush(); os.fsync(f.fileno())


class Attempt:
    def __init__(self, task):
        self.task = task; self.tid = task['id']; self.n = task['n']
        self.dir = os.path.join(R, 'attempts', safe(self.tid), str(self.n))
        os.makedirs(self.dir, exist_ok=True)
        self.steps = []; self.start = time.time()

    def run(self, name, argv, cwd, env_extra=None, timeout=None):
        env = dict(os.environ); env.update(env_extra or {})
        out = os.path.join(self.dir, name + '.out')
        t0 = time.time()
        with open(out, 'wb') as fo:
            p = subprocess.Popen(argv, cwd=cwd, env=env, stdout=fo, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL)
            _, status, ru = os.wait4(p.pid, 0)
        wall = time.time() - t0
        code = os.waitstatus_to_exitcode(status)
        size = os.path.getsize(out)
        st = dict(task=self.tid, attempt=self.n, step=name, cmd=shlex.join(argv), cwd=cwd, env=env_extra or {}, exit=code,
                  signal=(-code if code < 0 else None), wall_s=round(wall, 2), user_s=round(ru.ru_utime, 2), sys_s=round(ru.ru_stime, 2),
                  maxrss_kb=ru.ru_maxrss, out_bytes=size, start=utc(t0), end=utc(), worker=WID, host=HOSTTAG)
        if size:
            with open(out, 'rb') as f:
                data = f.read(262144)
            st['out_sha256'] = sha_file(out)
            raw = os.path.join(H, 'raw', 'raw.%s.txt' % WID)
            with open(raw, 'ab') as f:
                f.write(('=== %s attempt %d step %s exit %d bytes %d (first 256 KB) ===\n' % (self.tid, self.n, name, code, size)).encode())
                f.write(data + b'\n=== end ===\n')
        with open(out, 'rb') as fi, gzip.open(out + '.gz', 'wb') as fz:
            shutil.copyfileobj(fi, fz)
        st['out_head'] = open(out, 'rb').read(600).decode('utf-8', 'replace')
        os.remove(out)
        self.steps.append(st)
        append(os.path.join(H, 'records', 'steps.%s.jsonl' % WID), json.dumps(st))
        return st


def lean_ok(st, olean):
    return st['exit'] == 0 and st['out_bytes'] == 0 and os.path.exists(olean) and os.path.getsize(olean) > 0


def signalled(a):
    return any(s['exit'] < 0 or s['exit'] >= 128 for s in a.steps)


# ------------------------------------------------------------------ task kinds
def t_exc(a, args):
    case = args['case']; q = case.split('_')[1:]
    name = case
    cert = os.path.join(R, 'exc', 'certs', 'class_%s.cert' % '_'.join(q))
    os.makedirs(os.path.dirname(cert), exist_ok=True)
    if os.path.exists(cert):
        os.replace(cert, os.path.join(a.dir, 'stale_previous.cert'))
    d = dict(case=case, recorded_cert_sha256=args['cert_sha256'], recorded_olean_sha256=args['olean_sha256'], source=args['source'])
    s1 = a.run('regen', [PY, os.path.join(S, 'cb_regen_exc.py'), case, cert], cwd=os.path.join(R, 'exc'), env_extra=dict(TMPDIR=os.path.join(R, 'tmp')))
    if not os.path.exists(cert) or os.path.getsize(cert) == 0:
        return ('SIGNAL' if signalled(a) else 'GEN_FAILED'), d
    d['cert_sha256'] = sha_file(cert); d['cert_bytes'] = os.path.getsize(cert)
    d['cert_equal'] = d['cert_sha256'] == args['cert_sha256']
    if not d['cert_equal']:
        shutil.copy(cert, os.path.join(a.dir, 'mismatch.cert'))
        return 'SHA_MISMATCH', d
    src = os.path.join(R, 'exc', 'src')
    s2 = a.run('module', [PY, os.path.join(REPO, 'lean', 'tools', 'gen_fact.py'), 'class', 'master'] + q + [cert, src], cwd=os.path.join(R, 'exc'))
    mod = os.path.join(src, 'Classes_master', name + '.lean')
    if s2['exit'] != 0 or not os.path.exists(mod):
        return ('SIGNAL' if signalled(a) else 'MODULE_FAILED'), d
    d['module_sha256'] = sha_file(mod)
    ol = os.path.join(R, 'out', '%s.%d.olean' % (name, a.n)); il = ol[:-6] + '.ilean'
    s3 = a.run('lean', [LEAN, '-j', '1', '-s', '1048576'] + PLUG3 + ['-o', ol, '-i', il, 'Classes_master/%s.lean' % name], cwd=src,
               env_extra=dict(LEAN_PATH=os.path.join(L3, 'lean'), LEAN_NUM_THREADS='1'))
    d.update(lean_exit=s3['exit'], lean_out_bytes=s3['out_bytes'], lean_wall_s=s3['wall_s'], lean_cpu_s=round(s3['user_s'] + s3['sys_s'], 2),
             lean_maxrss_kb=s3['maxrss_kb'])
    if not lean_ok(s3, ol):
        return ('SIGNAL' if signalled(a) else 'LEAN_FAILED'), d
    d['olean_sha256'] = sha_file(ol); d['olean_bytes'] = os.path.getsize(ol)
    d['olean_equal'] = d['olean_sha256'] == args['olean_sha256']
    dst = os.path.join(R, 'facts', 'Classes_master'); os.makedirs(dst, exist_ok=True)
    os.replace(ol, os.path.join(dst, name + '.olean')); os.replace(il, os.path.join(dst, name + '.ilean'))
    os.remove(cert)
    return 'OK', d


def t_treg(a, args):
    f1dir = os.path.join(REPO, 'endgame' if args['kind'] == 'f1' else 'trees_f2')
    work = os.path.join(a.dir, 'work'); chk = os.path.join(a.dir, 'chk'); rec = os.path.join(a.dir, 'rec.jsonl')
    os.makedirs(work); os.makedirs(chk)
    d = dict(file=args['file'], recorded_sha256=args['sha256'], source=args['kind'], options=args['gen_options'])
    a.run('regen', [PY, os.path.join(R, 'trees', 'gen', 'gen_f1.py'), f1dir, os.path.join(f1dir, 'specs', args['spec']), rec] +
          args['gen_options'].split() + ['--chk', chk, '--work', work, '--keep'], cwd=f1dir, env_extra=dict(TMPDIR=os.path.join(R, 'tmp')))
    try:
        r = json.loads(open(rec).read().strip().split('\n')[-1])
        d['e1check2'] = r.get('verdict'); d['engine_result'] = r.get('engine_result')
    except Exception:
        d['e1check2'] = None
    cf = os.path.join(work, args['file'])
    if not os.path.exists(cf):
        d['files'] = sorted(os.listdir(work))
        return ('SIGNAL' if signalled(a) else 'GEN_FAILED'), d
    d['sha256'] = sha_file(cf); d['bytes'] = os.path.getsize(cf); d['cert_equal'] = d['sha256'] == args['sha256']
    if not d['cert_equal']:
        return 'SHA_MISMATCH', d
    dst = os.path.join(R, 'trees', 'certs'); os.makedirs(dst, exist_ok=True)
    os.replace(cf, os.path.join(dst, args['file']))
    for f in glob.glob(os.path.join(work, '*.tree')):
        os.remove(f)
    return 'OK', d


def t_h1(a, args):
    base = 'https://github.com/MichaelLLi/packing-26-unit-squares/releases/download/h1-trees-2026-12-11/'
    dl = os.path.join(R, 'h1', 'dl'); os.makedirs(dl, exist_ok=True)
    plan = json.load(open(os.path.join(H, 'plan', 'h1_assets.json')))
    d = dict(assets={})
    for name, want in plan['archives'].items():
        p = os.path.join(dl, name)
        a.run('download_' + name, ['curl', '-sS', '-L', '--retry', '3', '-o', p, base + name], cwd=dl)
        got = sha_file(p) if os.path.exists(p) else None
        d['assets'][name] = dict(sha256=got, documented=want, equal=got == want, bytes=os.path.getsize(p) if got else None)
        if got != want:
            return 'ASSET_DIGEST', d
    rec = os.path.join(REPO, 'records', 'h1_tree_certificates_SHA256SUMS.txt')
    d['sums_asset_equal_to_records'] = open(os.path.join(dl, 'h1_tree_certificates_SHA256SUMS.txt'), 'rb').read() == open(rec, 'rb').read()
    for part in ('h1_tree_certificates_part1.tar.xz', 'h1_tree_certificates_part2.tar.xz'):
        s = a.run('unpack_' + part, ['tar', '-xJf', os.path.join(dl, part)], cwd=os.path.join(R, 'h1'))
        if s['exit'] != 0:
            return 'UNPACK_FAILED', d
    s = a.run('sha256sum_check', ['sha256sum', '-c', rec], cwd=os.path.join(R, 'h1', 'h1_certs'))
    out = gzip.open(os.path.join(a.dir, 'sha256sum_check.out.gz'), 'rt').read()
    d['files_ok'] = out.count(': OK'); d['files_listed'] = sum(1 for l in open(rec) if l.strip())
    d['files_present'] = len(os.listdir(os.path.join(R, 'h1', 'h1_certs')))
    if s['exit'] != 0 or d['files_ok'] != d['files_listed'] or not d['sums_asset_equal_to_records']:
        return 'H1_DIGEST', d
    return 'OK', d


def t_py(a, args, name, script, extra):
    s = a.run(name, [PY, os.path.join(S, script)] + extra, cwd=os.path.join(R, 'trees'), env_extra=dict(TMPDIR=os.path.join(R, 'tmp')))
    res = os.path.join(a.dir, name + '.json')
    d = json.load(open(res)) if os.path.exists(res) else {}
    if s['exit'] != 0:
        return ('SIGNAL' if signalled(a) else 'FAILED'), d
    return 'OK', d


def t_tlean(a, args, which):
    cls = args['cls']; m = args['module']
    src = os.path.join(R, 'trees', 'cls', cls, 'src')
    rel = '%s/%s.lean' % (which, m)
    ol = os.path.join(R, 'out', '%s.%s.%d.olean' % (which, m, a.n)); il = ol[:-6] + '.ilean'
    plug = [] if (which == 'TreeFacts' and m.endswith('_d')) else PLUG5       # data modules without plugins, as job_gen_t.sh
    d = dict(module='%s.%s' % (which, m), recorded_olean_sha256=args['olean_sha256'], source_sha256=sha_file(os.path.join(src, rel)))
    s = a.run('lean', [LEAN, '-j', '1', '-s', '1048576'] + plug + ['-o', ol, '-i', il, rel], cwd=src,
              env_extra=dict(LEAN_PATH='%s:%s' % (os.path.join(L5, 'lean'), os.path.join(R, 'tfacts')), LEAN_NUM_THREADS='1'))
    d.update(lean_exit=s['exit'], lean_out_bytes=s['out_bytes'], lean_wall_s=s['wall_s'], lean_cpu_s=round(s['user_s'] + s['sys_s'], 2),
             lean_maxrss_kb=s['maxrss_kb'], plugins=bool(plug))
    if not lean_ok(s, ol):
        return ('SIGNAL' if signalled(a) else 'LEAN_FAILED'), d
    d['olean_sha256'] = sha_file(ol); d['olean_bytes'] = os.path.getsize(ol); d['olean_equal'] = d['olean_sha256'] == args['olean_sha256']
    dst = os.path.join(R, 'tfacts', which); os.makedirs(dst, exist_ok=True)
    os.replace(ol, os.path.join(dst, m + '.olean')); os.replace(il, os.path.join(dst, m + '.ilean'))
    return 'OK', d


def final_lean_path():
    lf = os.path.join(R, 'lean_final')
    return ':'.join([os.path.join(R, 'facts'), os.path.join(R, 'tfacts'), os.path.join(R, 'final'), os.path.join(lf, '.lake', 'build', 'lib', 'lean')] +
                    [os.path.join(lf, '.lake', 'packages', p, '.lake', 'build', 'lib', 'lean') for p in PKGS])


def t_idx(a, args):
    m = args['module']; lf = os.path.join(R, 'lean_final')
    ol = os.path.join(R, 'out', 'L0Index.%s.%d.olean' % (m, a.n))
    d = dict(module='L0Index.' + m, source_sha256=sha_file(os.path.join(lf, 'L0Index', m + '.lean')))
    s = a.run('lean', [LEAN, '-j', '1', '-DrelaxedAutoImplicit=false', '-DmaxSynthPendingDepth=3', '-o', ol, 'L0Index/%s.lean' % m], cwd=lf,
              env_extra=dict(LEAN_PATH=final_lean_path(), LEAN_NUM_THREADS='1'))
    d.update(lean_exit=s['exit'], lean_out_bytes=s['out_bytes'], lean_wall_s=s['wall_s'], lean_cpu_s=round(s['user_s'] + s['sys_s'], 2), lean_maxrss_kb=s['maxrss_kb'])
    if not lean_ok(s, ol):
        return ('SIGNAL' if signalled(a) else 'LEAN_FAILED'), d
    d['olean_sha256'] = sha_file(ol); d['olean_bytes'] = os.path.getsize(ol)
    dst = os.path.join(R, 'final', 'L0Index'); os.makedirs(dst, exist_ok=True)
    os.replace(ol, os.path.join(dst, m + '.olean'))
    return 'OK', d


def t_final(a, args):
    lf = os.path.join(R, 'lean_final')
    ol = os.path.join(R, 'out', 'Final.S26.%d.olean' % a.n)
    d = dict(module='Final.S26', source_sha256=sha_file(os.path.join(lf, 'Final', 'S26.lean')))
    s = a.run('lean', [LEAN, '-j', '1', '-DrelaxedAutoImplicit=false', '-DmaxSynthPendingDepth=3', '-o', ol, 'Final/S26.lean'], cwd=lf,
              env_extra=dict(LEAN_PATH=final_lean_path(), LEAN_NUM_THREADS='1'))
    log = gzip.open(os.path.join(a.dir, 'lean.out.gz'), 'rt', encoding='utf-8', errors='replace').read()
    os.makedirs(os.path.join(H, 'final'), exist_ok=True)
    shutil.copy(os.path.join(a.dir, 'lean.out.gz'), os.path.join(H, 'final', 'final_s26_attempt%d.log.gz' % a.n))
    d.update(lean_exit=s['exit'], lean_out_bytes=s['out_bytes'], lean_wall_s=s['wall_s'], lean_cpu_s=round(s['user_s'] + s['sys_s'], 2),
             lean_maxrss_kb=s['maxrss_kb'], log_lines=log.count('\n'), log_sha256=hashlib.sha256(log.encode()).hexdigest(),
             has_error=bool(re.search(r'\berror\b', log)), has_warning='warning' in log, has_sorry='sorryAx' in log or 'sorry' in log)
    ok = s['exit'] == 0 and os.path.exists(ol) and not d['has_error'] and not d['has_warning'] and not d['has_sorry']
    if not ok:
        return ('SIGNAL' if signalled(a) else 'LEAN_FAILED'), d
    d['olean_sha256'] = sha_file(ol); d['olean_bytes'] = os.path.getsize(ol)
    dst = os.path.join(R, 'final', 'Final'); os.makedirs(dst, exist_ok=True)
    os.replace(ol, os.path.join(dst, 'S26.olean'))
    return 'OK', d


def t_lake(a, args):
    s = a.run('lake_job', ['bash', os.path.join(S, 'cb_lake.sh'), a.dir], cwd=R)
    res = os.path.join(a.dir, 'lake.json')
    d = json.load(open(res)) if os.path.exists(res) else {}
    return ('OK' if s['exit'] == 0 else ('SIGNAL' if signalled(a) else 'FAILED')), d


def run_task(task):
    a = Attempt(task); args = task['args']; k = task['kind']
    try:
        if k == 'exc':
            st, d = t_exc(a, args)
        elif k == 'treg':
            st, d = t_treg(a, args)
        elif k == 'h1':
            st, d = t_h1(a, args)
        elif k == 'tstage':
            st, d = t_py(a, args, 'mk_stage', 'cb_mkstage.py', [a.dir])
        elif k == 'tgen':
            st, d = t_py(a, args, 'tgen', 'cb_tgen.py', [args['cls'], a.dir])
        elif k == 'tmod':
            st, d = t_tlean(a, args, 'TreeFacts')
        elif k == 'tcls':
            st, d = t_tlean(a, args, 'TreeClass')
        elif k in ('idx', 'idxall'):
            st, d = t_idx(a, args)
        elif k == 'final':
            st, d = t_final(a, args)
        elif k == 'lake':
            st, d = t_lake(a, args)
        else:
            st, d = 'UNKNOWN_KIND', {}
    except Exception as ex:
        import traceback
        st, d = 'WORKER_ERROR', dict(error=traceback.format_exc()[-3000:])
    rec = dict(task=task['id'], kind=k, attempt=task['n'], status=st, worker=WID, host=HOSTTAG, start=utc(a.start), end=utc(),
               wall_s=round(time.time() - a.start, 1), cpu_s=round(sum(s['user_s'] + s['sys_s'] for s in a.steps), 2),
               steps=[(s['step'], s['exit'], s['wall_s']) for s in a.steps], detail=d)
    append(os.path.join(H, 'records', 'att.%s.jsonl' % WID), json.dumps(rec))
    return st, rec


# ------------------------------------------------------------------ loop
def home_free_kb():
    """Free space of the home quota in KB (quota -w: filesystem, blocks, quota, limit, ...), or None."""
    try:
        out = subprocess.run(['quota', '-w'], capture_output=True, text=True, timeout=60).stdout.split('\n')
        for l in out:
            w = l.split()
            if len(w) >= 4 and ':' in w[0] and w[1].rstrip('*').isdigit():
                used = int(w[1].rstrip('*')); lim = int(w[2]) or int(w[3])
                return lim - used
    except Exception:
        pass
    return None


def alert(msg):
    append(os.path.join(H, 'state', 'ALERTS.txt'), '%s worker=%s %s' % (utc(), WID, msg))


def space_ok():
    free_tmp = shutil.disk_usage(R).free
    if free_tmp < 100 * 2 ** 30:
        alert('local disk free %.0f GB < 100 GB: pausing' % (free_tmp / 2 ** 30)); return False
    hf = home_free_kb()
    if hf is not None and hf < 1024 * 1024:
        alert('home free %d KB < 1 GB: pausing' % hf); return False
    return True


def stamp_due(name, every):
    p = os.path.join(R, 'state', name)
    try:
        fd = os.open(p, os.O_RDWR | os.O_CREAT, 0o600)
        fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        return False
    try:
        if time.time() - os.path.getmtime(p) >= every:
            os.utime(p, None); return True
        return False
    finally:
        fcntl.flock(fd, fcntl.LOCK_UN); os.close(fd)


def live_workers():
    d = os.path.join(R, 'state', 'workers')
    return sum(1 for f in os.listdir(d) if time.time() - os.path.getmtime(os.path.join(d, f)) < 600)


def submit_replacement():
    if os.path.exists(os.path.join(H, 'control', 'NO_REPLACE')):
        return
    r = subprocess.run(['bash', os.path.join(S, 'submit_workers.sh'), '1'], capture_output=True, text=True)
    alert('replacement submitted: ' + (r.stdout + r.stderr).strip()[-200:])


def maybe_submit_final(c):
    row = c.execute("SELECT state FROM tasks WHERE id='final:s26'").fetchone()
    n1 = c.execute("SELECT COUNT(*) FROM deps d JOIN tasks u ON u.id=d.dep WHERE d.task='final:s26' AND u.id!='idx:L0ex' AND u.state!='ok'").fetchone()[0]
    n2 = c.execute("SELECT COUNT(*) FROM deps d JOIN tasks u ON u.id=d.dep WHERE d.task='idx:L0ex' AND u.state!='ok'").fetchone()[0]
    ready = n1 == 0 and n2 == 0
    if row and row[0] == 'pending' and ready and not os.path.exists(os.path.join(H, 'control', 'NO_AUTO_FINAL')):
        c.execute('BEGIN IMMEDIATE')
        done = c.execute("SELECT v FROM meta WHERE k='final_submitted'").fetchone()
        if not done:
            c.execute("INSERT INTO meta VALUES('final_submitted', ?)", (utc(),))
            c.execute('COMMIT')
            r = subprocess.run(['bash', os.path.join(S, 'submit_final.sh')], capture_output=True, text=True)
            alert('final job submitted: ' + (r.stdout + r.stderr).strip()[-200:])
        else:
            c.execute('COMMIT')


def single(tid):
    c = cbq.connect()
    c.execute('BEGIN IMMEDIATE')
    row = c.execute('SELECT id, kind, args, est, attempts, state FROM tasks WHERE id=?', (tid,)).fetchone()
    deps = c.execute("SELECT d.dep, u.state FROM deps d JOIN tasks u ON u.id=d.dep WHERE d.task=? AND u.state!='ok'", (tid,)).fetchall()
    if not row or row[5] not in ('pending',) or deps:
        c.execute('COMMIT'); print('NOT READY', row, deps[:5]); sys.exit(2)
    n = row[4] + 1
    c.execute("UPDATE tasks SET state='running', attempts=?, worker=?, started=? WHERE id=?", (n, WID, time.time(), tid))
    c.execute("INSERT INTO attempts VALUES(?,?,?,?,NULL,'running',NULL)", (tid, n, WID, time.time()))
    c.execute('COMMIT')
    task = dict(id=row[0], kind=row[1], args=json.loads(row[2]), est=row[3], n=n)
    fd = os.open(cbq.lockpath(tid), os.O_RDWR | os.O_CREAT, 0o600); fcntl.flock(fd, fcntl.LOCK_EX)
    st, rec = run_task(task)
    cbq.finish(c, tid, n, st, rec['detail'])
    print('SINGLE', tid, n, st)
    cbq.summary(c)
    sys.exit(0 if st == 'OK' else 1)


def loop():
    os.makedirs(os.path.join(R, 'state', 'workers'), exist_ok=True)
    os.makedirs(os.path.join(R, 'locks'), exist_ok=True); os.makedirs(os.path.join(R, 'out'), exist_ok=True)
    os.makedirs(os.path.join(R, 'tmp'), exist_ok=True)
    hb = os.path.join(R, 'state', 'workers', WID)
    c = cbq.connect()
    idle_since = None; n_done = 0
    print('WORKER %s start %s host %s limit_s %d' % (WID, utc(), HOSTTAG, LIMIT), flush=True)
    while True:
        open(hb, 'w').write(utc())
        ctl = os.path.join(H, 'control')
        if os.path.exists(os.path.join(ctl, 'STOP_ALL')) or os.path.exists(os.path.join(ctl, 'stop_' + WID)):
            print('STOP requested', flush=True); break
        if not space_ok():
            time.sleep(300); continue
        if stamp_due('reap.stamp', 120):
            for x in cbq.reap(c):
                alert('reaped %s attempt %d -> %s' % x)
        if stamp_due('summary.stamp', 600):
            try:
                cbq.summary(c)
            except Exception as ex:
                alert('summary failed: %r' % ex)
        maybe_submit_final(c)
        remaining = LIMIT - (time.time() - T0)
        task = cbq.claim(c, WID, remaining)
        if task is None:
            ph = cbq.phase(c)
            pend = c.execute("SELECT COUNT(*) FROM tasks WHERE state IN ('pending','running') AND kind IN (%s) %s" % (
                ','.join("'%s'" % k for k in cbq.WORKER_KINDS), 'AND pilot=1' if ph == 'pilot' else '')).fetchone()[0]
            if pend == 0 or ph == 'stop':
                print('no work left in phase %s' % ph, flush=True); break
            if remaining < 3 * 3600:
                print('time limit near; replacing', flush=True); submit_replacement(); break
            idle_since = idle_since or time.time()
            if time.time() - idle_since > 1200 and live_workers() > 3 and cbq.phase(c) == 'main':
                print('idle 20 minutes with other workers alive; leaving', flush=True); break
            time.sleep(60); continue
        idle_since = None
        fd = os.open(cbq.lockpath(task['id']), os.O_RDWR | os.O_CREAT, 0o600)
        fcntl.flock(fd, fcntl.LOCK_EX)
        st, rec = run_task(task)
        new = cbq.finish(c, task['id'], task['n'], st, rec['detail'])
        fcntl.flock(fd, fcntl.LOCK_UN); os.close(fd)
        n_done += 1
        print('%s %s attempt=%d status=%s state=%s wall=%.0f' % (utc(), task['id'], task['n'], st, new, rec['wall_s']), flush=True)
        if st != 'OK':
            alert('%s attempt %d status %s -> %s' % (task['id'], task['n'], st, new))
    try:
        os.remove(hb)
    except OSError:
        pass
    print('WORKER %s end %s tasks %d' % (WID, utc(), n_done), flush=True)


if __name__ == '__main__':
    if socket.gethostname().split('.')[0] != HOST:
        print('wrong host', socket.gethostname()); sys.exit(3)
    if '--single' in sys.argv:
        single(sys.argv[sys.argv.index('--single') + 1])
    else:
        loop()
