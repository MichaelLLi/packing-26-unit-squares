# Copy for the repository: the paths of the PC are replaced by placeholders; nothing else is changed.
"""Last stage of the recorded build on a Windows PC: see PC_STAGE_RULES.md.
Usage: python -I pc_stage.py STAGE, with STAGE one of clone, project, inputs, index, final."""
import csv, ctypes, hashlib, gzip, json, os, re, subprocess, sys, time
from ctypes import wintypes
csv.field_size_limit(10**8)
ROOT = '<PC_FOLDER>'
CL = ROOT + '/repo'; LF = CL + '/lean'; REC = ROOT + '/records'
COMMIT = '249c2d997b7611b0a71c18b5749911c8e713a864'
TAG = 'h1-trees-2026-12-11'
SCR = '<RECORDS_FOLDER>'
ATT = SCR + '/cb/rep2/attempts.tsv'; MATCH = SCR + '/fin/match_facts.tsv'; G0 = SCR + '/fin/g0_run.olean'
TB = os.path.expanduser('~').replace('\\', '/') + '/.elan/toolchains/leanprover--lean4---v4.36.0/bin'
PK = ['Cli', 'batteries', 'Qq', 'aesop', 'proofwidgets', 'importGraph', 'LeanSearchClient', 'plausible', 'mathlib']
TARGETS = ('+Sq26Lean.Class2.Assemble +Sq26Lean.Rules.Discharge +SqCheck +SqCli +SqClass +SqTreeCli +SqClassTree '
           '+SqCheck.ClassFacts +SqCheck.TreeShareSound +SqCheck.TreeSplitSound +SqCheck.TreeSplitMany').split()
os.makedirs(REC, exist_ok=True)


def sha(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 22), b''): h.update(b)
    return h.hexdigest()


def utc(): return time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())


class PMC(ctypes.Structure):
    _fields_ = [('cb', wintypes.DWORD), ('faults', wintypes.DWORD)] + [(n, ctypes.c_size_t) for n in
                ('peak_ws', 'ws', 'qpp', 'qp', 'qpnp', 'qnp', 'pagefile', 'peak_pagefile')]


def run(task, cmd, cwd, env_extra, out):
    n = 1 + sum(1 for l in (open(REC + '/attempts.jsonl', encoding='utf-8') if os.path.exists(REC + '/attempts.jsonl') else [])
                if json.loads(l)['task'] == task)
    env = dict(os.environ); env.update(env_extra)
    log = '%s/%s_attempt%d.log' % (REC, out, n)
    s = utc(); t = time.time()
    with open(log, 'wb') as f:
        p = subprocess.Popen(cmd, cwd=cwd, env=env, stdout=f, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL)
        rc = p.wait()
        h = wintypes.HANDLE(int(p._handle)); m = PMC(); m.cb = ctypes.sizeof(m)
        ctypes.WinDLL('psapi').GetProcessMemoryInfo(h, ctypes.byref(m), m.cb)
        ft = [wintypes.FILETIME() for _ in range(4)]
        ctypes.WinDLL('kernel32').GetProcessTimes(h, *[ctypes.byref(x) for x in ft])
        cpu = sum(((x.dwHighDateTime << 32) + x.dwLowDateTime) / 1e7 for x in ft[2:])
    r = dict(task=task, attempt=n, start=s, end=utc(), wall_s=round(time.time() - t, 1), cpu_s_of_process=round(cpu, 1), exit=rc,
             peak_working_set_mb=m.peak_ws >> 20, peak_commit_mb=m.peak_pagefile >> 20, command=cmd, cwd=cwd, env=env_extra,
             output_file=os.path.basename(log), output_bytes=os.path.getsize(log), output_sha256=sha(log))
    return r, log


def record(r):
    with open(REC + '/attempts.jsonl', 'a', encoding='utf-8', newline='\n') as f: f.write(json.dumps(r, ensure_ascii=False) + '\n')
    print(json.dumps({k: v for k, v in r.items() if k not in ('env',)}, ensure_ascii=True)[:1500], flush=True)


def git(*a, cwd=CL): return subprocess.run(['git'] + list(a), cwd=cwd, capture_output=True, text=True)


def clone():
    assert not os.path.exists(CL)
    r = subprocess.run(['git', '-c', 'core.autocrlf=false', 'clone', '-q', '--no-checkout', '<REPOSITORY>', CL], capture_output=True, text=True)
    print(r.returncode, r.stderr[:300])
    git('config', 'core.autocrlf', 'false'); git('config', 'core.longpaths', 'true')
    r = git('-c', 'advice.detachedHead=false', 'checkout', '-q', TAG); print(r.returncode, r.stderr[:300])
    head = git('rev-parse', 'HEAD').stdout.strip(); por = git('status', '--porcelain').stdout
    src = json.load(open(LF + '/verification/build-receipt.json', encoding='utf-8'))['source_sha256']
    cmpd = {f: sha(CL + '/' + f) == d for f, d in src.items() if f != 'note'}
    os.makedirs(LF + '/.lake', exist_ok=True); os.rename(ROOT + '/packages_copy', LF + '/.lake/packages')
    man = json.load(open(LF + '/lake-manifest.json'))
    pk = {p['name']: git('rev-parse', 'HEAD', cwd=LF + '/.lake/packages/' + p['name']).stdout.strip() == p['rev'] for p in man['packages']}
    d = dict(time=utc(), head=head, head_is_tag_commit=head == COMMIT, porcelain=por, receipt_sources_equal=cmpd, packages_at_manifest_revision=pk,
             lean_version=subprocess.run([TB + '/lean.exe', '--version'], capture_output=True, text=True).stdout.strip(), lean_exe_sha256=sha(TB + '/lean.exe'))
    json.dump(d, open(REC + '/clone.json', 'w'), indent=1); print(json.dumps(d, indent=1))
    assert head == COMMIT and not por and all(cmpd.values()) and all(pk.values())


def project():
    r, log = run('project', [TB + '/lake.exe', 'build'] + TARGETS, LF, dict(LEAN_NUM_THREADS='8', MATHLIB_NO_CACHE_ON_UPDATE='1'), 'lake_build')
    t = open(log, encoding='utf-8', errors='replace').read()
    r['mathlib_modules_built'] = len(re.findall(r'Built (?:Mathlib|Batteries|Aesop|Qq|ProofWidgets)\b', t))
    B = LF + '/.lake/build/lib/lean'; ol = []
    for a, _, fs in os.walk(B): ol += [os.path.join(a, f).replace('\\', '/') for f in fs if f.endswith('.olean')]
    with open(REC + '/project_oleans.sha256', 'w', newline='\n') as f:
        for p in sorted(ol): f.write('%s  ./%s\n' % (sha(p), p[len(B) + 1:]))
    r['project_oleans'] = len(ol); r['status'] = 'OK' if r['exit'] == 0 else 'FAILED'; record(r); print(t[-1500:])
    sys.exit(r['exit'])


def inputs():
    want = {r['task']: (r['kind'], r['olean_sha256']) for r in csv.DictReader(open(ATT, encoding='utf-8'), delimiter='\t')
            if r['status'] == 'OK' and r['olean_sha256'] and r['kind'] in ('exc', 'tmod', 'tcls', 'idx')}
    hashed = {l.split('\t')[0]: l.rstrip('\n').split('\t')[2] for l in open(MATCH, encoding='utf-8')}; tm = os.path.getmtime(MATCH)
    S = {'exc': ('<L0_FACTS>/Classes_master/', 'facts/Classes_master/'), 'tmod': ('<TREE_FACTS>/TreeFacts/', 'tfacts/TreeFacts/'),
         'tcls': ('<TREE_FACTS>/TreeClass/', 'tfacts/TreeClass/'), 'idx': ('<LEAN_PROJECT>/tfacts/L0Index/', 'final/L0Index/')}
    c = {}
    with open(REC + '/inputs.tsv', 'w', encoding='utf-8', newline='\n') as w:
        w.write('module\tsha256\thow\n')
        for t, (k, h) in sorted(want.items()):
            nm = t.split(':', 1)[1]; s, d = S[k]; s += nm + '.olean'; d = ROOT + '/' + d; os.makedirs(d, exist_ok=True); how = 'equal to the run'
            if k == 'idx': assert sha(s) == h, t
            elif hashed[t] != 'EQUAL':
                assert nm == 'C_8_10_13_17_g0' and sha(G0) == h, t; s = G0; how = 'addresses moved, then equal to the run'
            else: assert os.path.getmtime(s) < tm - 3600, t
            if s == G0:
                import shutil; shutil.copyfile(s, d + nm + '.olean'); assert sha(d + nm + '.olean') == h
            else: os.link(s, d + nm + '.olean')
            w.write('%s\t%s\t%s\n' % (d[len(ROOT) + 1:].split('/', 1)[1].replace('/', '.') + nm, h, how)); c[(k, how)] = c.get((k, how), 0) + 1
    print(sum(c.values()), c)


def lp():
    return ';'.join([ROOT + '/facts', ROOT + '/tfacts', ROOT + '/final', LF + '/.lake/build/lib/lean'] + [LF + '/.lake/packages/%s/.lake/build/lib/lean' % p for p in PK])


def comp(mod, task):
    src = mod.replace('.', '/') + '.lean'; os.makedirs(ROOT + '/out', exist_ok=True); ol = '%s/out/%s.olean' % (ROOT, mod)
    if os.path.exists(ol): os.remove(ol)
    r, log = run(task, [TB + '/lean.exe', '-j', '1', '-DrelaxedAutoImplicit=false', '-DmaxSynthPendingDepth=3', '-o', ol, src], LF, dict(LEAN_PATH=lp(), LEAN_NUM_THREADS='1'), mod)
    r['module'] = mod; r['source_sha256'] = sha(LF + '/' + src); t = open(log, encoding='utf-8', errors='replace').read()
    ok = r['exit'] == 0 and os.path.exists(ol)
    if task == 'index': ok = ok and not t
    else:
        r.update(log_lines=t.count('\n'), has_error=bool(re.search(r'\berror\b', t)), has_warning='warning' in t, has_sorry='sorry' in t)
        ok = ok and not (r['has_error'] or r['has_warning'] or r['has_sorry'])
        gzip.open(log + '.gz', 'wb').write(open(log, 'rb').read())
    if ok:
        r['olean_sha256'] = sha(ol); r['olean_bytes'] = os.path.getsize(ol); d = ROOT + '/final/' + src[:-5] + '.olean'; os.makedirs(os.path.dirname(d), exist_ok=True); os.replace(ol, d)
    r['status'] = 'OK' if ok else 'FAILED'; record(r)
    if not ok: print(t[:1500]); sys.exit(1)


{'clone': clone, 'project': project, 'inputs': inputs, 'index': lambda: comp('L0Index.L0ex', 'index'), 'final': lambda: comp('Final.S26', 'final')}[sys.argv[1]]()
