"""Rebuild Lean exclusion facts of the board of side 28107/5000 from regenerated certificates, and compare them with
the build records.

Usage:
  python scripts/rebuild_lean_facts.py (CASES | --all | --first N) --bin DIR --lean-lib DIR [options]

CASES are cases written as 8-15-18-20, (8,15,18,20) or C_8_15_18_20. --all takes every case of
lean_facts/records/exclusion_L3/facts_master.tsv (13,704); --first N the first N cases of that file in its order.

Options:
  --bin DIR        the engines engine_v1, engine_c5v1 and engine_c5v3 (with .exe on Windows), built as the header of
                   scripts/reproduce_exact_value.py says.
  --lean-lib DIR   the folder .lake/build/lib/lean of a Lake build of the frozen sources with Lean 4.36.0
                   (lean-toolchain); it is put first in LEAN_PATH. Without --plugin, a build of lean/ of this repository
                   serves: a fact imports only SqClass, so `lake build SqClass` in lean/ is enough. With --plugin, give
                   the folder .lake/build/lib/lean of the project in which the plugins were built, as the production
                   did (LEAN_PATH=$PC/lean in lean_facts/tools/exclusion_L3/job_prod_v4.sh).
  --lean FILE      the lean executable of Lean 4.36.0 (default: lean on the PATH).
  --plugin FILE    (repeatable) a shared library of SqCheck, SqCli or SqClass built with precompileModules = true, as
                   the production loaded them (libl3facts_SqCheck.so, libl3facts_SqCli.so, libl3facts_SqClass.so).
                   They are built in a Lake project of their own (docs/LEAN_FACTS.md, addendum of 12 December 2026) by
                   `lake build SqCheck:shared SqCli:shared SqClass:shared`; `lake build SqClass` does not build
                   libl3facts_SqClass.so. Lake needs git 1.8.5 or later. Without the plugins Lean evaluates the checker
                   in its interpreter, which gives the same verdict more slowly.
  --work DIR       working folder (default: a new temporary folder); certificates and modules are deleted after
                   each case unless --keep is given.
  --json FILE      machine-readable result (default: rebuild_lean_facts.json in the working folder).
  --certificates-only  stop after step 2 (regeneration and digest comparison); no module is written or compiled.

What is done for each case, following lean_facts/tools/exclusion_L3/job_prod_v4.sh without its cluster paths:
  1. The certificate the fact was compiled from is regenerated. Its digest is the second column of the last line of
     the case in facts_master.tsv, and its recipe is the column lean_certificate_source of
     data/lean_certificates_28107_5000.csv: "case table, stream S" is the task row of recheck/exact_value_tasks.csv;
     "c5 manifest class_id N" is the row of exclusion_L0/c5/recheck_manifest.csv with that class_id and that digest;
     "re-check job list mL0_full.json idx N (level L)" is level L of exclusion/cfg_n26master_56214_10000.json. The
     engine is run as scripts/reproduce_exact_value.py runs it, and the proof tree is joined to the exact header.
  2. The SHA-256 of the file with Unix line endings is compared with the recorded digest; a difference stops the
     case with status SHA_MISMATCH.
  3. The module is written by lean/tools/gen_fact.py: Classes_master/C_a_b_c_d.lean, which embeds the certificate by
     include_str and proves classOKStr masterBoard (a, b, c, d) <text> = true by native_decide.
  4. lean -j 1 -s 1048576 [plugins] -o C_a_b_c_d.olean -i C_a_b_c_d.ilean Classes_master/C_a_b_c_d.lean is run in
     the module folder. The fact is rebuilt (status OK) when lean exits with 0, writes the .olean and prints nothing.
  5. The SHA-256 of the .olean is compared with the third column of facts_master.tsv and reported as equal or
     different. The records come from Linux builds with the three plugins; a build on another system or without
     the plugins can give a different .olean for the same fact, so a different digest alone does not mean that the
     fact fails (docs/LEAN_FACTS.md).
The script ends with one line per case and a summary line, and writes a JSON file. It uses the Python standard
library only.
"""
import csv
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from fractions import Fraction as Fr

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO, 'scripts'))
import reproduce_exact_value as RX     # noqa: E402  (engine runs and header code shared with the replay)

FACTS = os.path.join(REPO, 'lean_facts', 'records', 'exclusion_L3', 'facts_master.tsv')
LEANCERTS = os.path.join(REPO, 'data', 'lean_certificates_28107_5000.csv')
GEN_FACT = os.path.join(REPO, 'lean', 'tools', 'gen_fact.py')
NL = chr(10)


def opt(name, default=None):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default


def opts(name):
    return [sys.argv[i + 1] for i, x in enumerate(sys.argv) if x == name]


def key(s):
    return tuple(int(x) for x in re.findall(r'\d+', s))


def recipe(case, lean_row, tasks, manifest_rows):
    """The task (in the format of recheck/exact_value_tasks.csv) that regenerates the certificate of the fact."""
    src = lean_row['lean_certificate_source']
    want = lean_row['lean_certificate_sha256']
    if src.startswith('case table'):
        t = dict(tasks[case])
    elif src.startswith('c5 manifest class_id'):
        cid = int(re.search(r'class_id (\d+)', src).group(1))
        rows = [r for r in manifest_rows if int(r['class_id']) == cid and r['expected_sha256'] == want]
        if not rows:
            raise ValueError('no manifest row with class_id %d and digest %s' % (cid, want))
        t = dict(stream='c5manifest', engine=rows[0]['engine'], level=json.dumps(dict(manifest_class_id=cid)), _row=rows[0])
    elif src.startswith('re-check job list mL0_full.json'):
        lev = int(re.search(r'\(level (\d+)\)', src).group(1))
        t = dict(stream='c1', engine='engine (engine_v1 source)', level=json.dumps(dict(index=lev)))
    else:
        raise ValueError('unknown source: ' + src)
    t.update(u1=case[0], u2=case[1], u3=case[2], u4=case[3], expected_sha256=want)
    return t


def regenerate(task, bindir, wd, cfg, cfg4, man, cert):
    """Run the engine of the task and write the certificate; the steps of replay_excluded in reproduce_exact_value.py,
    with the certificate kept. Returns the engine result."""
    sys.path.insert(0, os.path.join(os.path.dirname(wd), 'gen'))
    import sqlib
    U = [int(task[k]) for k in ('u1', 'u2', 'u3', 'u4')]
    L = Fr(cfg['L']); rho = Fr(cfg['rho']); marks = [(Fr(x), Fr(y)) for x, y in cfg['marks']]
    A = [i for i in range(len(marks)) if i not in U]
    proof = os.path.join(wd, 'proof.txt')
    lev = json.loads(task['level'])
    if task['stream'] == 'c5manifest':
        row = task.get('_row') or man[lev['manifest_class_id']]
        g = open(os.path.join(RX.C5GRIDS, row['grid_file'])).read().split(NL); n = int(g[0])
        grid = [tuple(int(x) for x in l.split()) for l in g[1:1 + n]]
        inp = os.path.join(wd, 'in.txt')
        lines = ['L %.17g' % float(L), 'RHO %.17g' % float(rho), 'MARKS %d' % len(marks)]
        lines += ['%.17g %.17g' % (float(x), float(y)) for x, y in marks]
        lines += ['K %d' % (n - 1)] + ['%d %d' % pq for pq in grid]
        lines += ['TILES %d %s' % (len(A), ' '.join(map(str, A))), 'ASSIGNED %d %s' % (len(A), ' '.join(map(str, A)))]
        lines += ['MAXNODES %s' % row['maxnodes'], 'MINDEPTH %s' % row['mindepth'], 'WTHETA %s' % row['wtheta'],
                  'MAXSWEEPS %s' % row['maxsweeps'], 'DUMP 0', 'PAIRMODE %s' % row['pairmode']]
        if int(row['probe'] or 0) > 0:
            lines += ['PROBE %s' % row['probe'], 'MAXDEPTH %s' % row['maxdepth'], 'PROBESWEEPS %s' % row['probesweeps']]
        lines += ['CERT %s' % proof.replace('\\', '/')]
        with open(inp, 'w') as f:
            f.write(NL.join(lines) + NL)
        o = subprocess.run([os.path.join(bindir, row['engine'] + RX.EXE), inp], capture_output=True, text=True).stdout
        rl = [l for l in o.splitlines() if l.startswith('RESULT')]
        result = rl[0].split()[1] if rl else 'NO RESULT LINE'
    else:
        if 'lev' in lev:
            lv = lev['lev']
        else:
            lv = (cfg4 if task['stream'] == 'c4' else cfg)['levels'][int(lev['index'])]
        if lv['grid'][0] == 'uniform':
            grid = sqlib.angle_grid(lv['grid'][1])
        elif lv['grid'][0] == 'adaptive':
            grid = sqlib.angle_grid_adaptive(lv['grid'][1], lv['grid'][2], lv['grid'][3])
        else:
            import c5lib
            grid = c5lib.make_grid(lv['grid'])
        kw = {}
        if any(k in lv for k in ('engine', 'probe', 'maxdepth', 'probesweeps')):
            kw = dict(engine=lv.get('engine'), probe=lv.get('probe', 0), maxdepth=lv.get('maxdepth', 80), probesweeps=lv.get('probesweeps', 40))
        if 'maxsweeps' in lv:
            kw['maxsweeps'] = lv['maxsweeps']
        r = sqlib.run_engine(L, rho, marks, A, A, K=len(grid) - 1, grid=grid, maxnodes=lv.get('maxnodes', 1), mindepth=lv.get('mindepth', 5e-4),
                             wtheta=lv.get('wtheta', 0.6), pairmode=lv.get('pairmode', 1), cert=proof, workdir=wd, timeout=lv.get('timeout', 3600), **kw)
        result = r['result']
    if result == 'EXCLUDED' and os.path.exists(proof):
        sqlib.write_bundle(cert, L, rho, marks, A, A, grid, proof)
        # the recorded digests are of files with Unix line endings: write the certificate that way on every system
        b = open(cert, 'rb').read().replace(b'\r\n', b'\n')
        open(cert, 'wb').write(b)
    return result


def sha_file(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for blk in iter(lambda: f.read(1 << 20), b''):
            h.update(blk)
    return h.hexdigest()


def rebuild(case, rec, lean_row, a, tasks, manifest_rows, cfg, cfg4, man):
    name = 'C_%d_%d_%d_%d' % case
    res = dict(case=name, cert_sha256_recorded=rec[1], olean_sha256_recorded=rec[2], lean_seconds_recorded=rec[5] or None,
               source=lean_row['lean_certificate_source'])
    wd = tempfile.mkdtemp(prefix=name + '_', dir=a['work'])
    cdir = os.path.join(wd, 'certs'); src = os.path.join(wd, 'src'); out = os.path.join(wd, 'out')
    for d in (cdir, src, out):
        os.makedirs(d)
    cert = os.path.join(cdir, 'class_%d_%d_%d_%d.cert' % case)
    t0 = time.time()
    task = recipe(case, lean_row, tasks, manifest_rows)
    res['engine_result'] = regenerate(task, a['bin'], wd, cfg, cfg4, man, cert)
    res['regen_seconds'] = round(time.time() - t0, 1)
    if not os.path.exists(cert):
        res['status'] = 'GEN_FAILED'
        return res, wd
    res['cert_sha256'] = sha_file(cert)
    if res['cert_sha256'] != rec[1]:
        res['status'] = 'SHA_MISMATCH'
        return res, wd
    if '--certificates-only' in sys.argv:
        res['status'] = 'CERT_OK'
        return res, wd
    subprocess.run([sys.executable, GEN_FACT, 'class', 'master'] + [str(x) for x in case] + [cert, src], check=True, capture_output=True)
    env = dict(os.environ, LEAN_PATH=a['lean_lib'], LEAN_NUM_THREADS='1')
    olean = os.path.join(out, name + '.olean')
    cmd = [a['lean'], '-j', '1', '-s', '1048576'] + ['--plugin=' + p for p in a['plugins']] + \
          ['-o', olean, '-i', os.path.join(out, name + '.ilean'), 'Classes_master/%s.lean' % name]
    t1 = time.time()
    p = subprocess.run(cmd, cwd=src, env=env, capture_output=True, text=True)
    res['lean_seconds'] = round(time.time() - t1, 1)
    res['lean_exit_code'] = p.returncode
    res['lean_output'] = (p.stdout + p.stderr)[:2000]
    if p.returncode == 0 and os.path.exists(olean) and not res['lean_output'].strip():
        res['status'] = 'OK'
        res['olean_sha256'] = sha_file(olean)
        res['olean_bytes'] = os.path.getsize(olean)
        res['olean_digest_equal_to_record'] = res['olean_sha256'] == rec[2]
    else:
        res['status'] = 'LEAN_FAILED'
    return res, wd


def main():
    if not opt('--bin') or not opt('--lean-lib'):
        sys.exit(__doc__)
    a = dict(bin=os.path.abspath(opt('--bin')), lean_lib=os.path.abspath(opt('--lean-lib')), lean=opt('--lean', 'lean'),
             plugins=[os.path.abspath(p) for p in opts('--plugin')])
    a['work'] = os.path.abspath(opt('--work') or tempfile.mkdtemp(prefix='sq26facts_'))
    os.makedirs(a['work'], exist_ok=True)
    recs = {}
    order = []
    for ln in open(FACTS):
        w = ln.rstrip(NL).split('\t')
        k = key(w[0])
        if k not in recs:
            order.append(k)
        recs[k] = w                      # the last line of a case is the record of its fact
    lean_rows = {(int(r['u1']), int(r['u2']), int(r['u3']), int(r['u4'])): r for r in csv.DictReader(open(LEANCERTS))}
    tasks = {(int(t['u1']), int(t['u2']), int(t['u3']), int(t['u4'])): t for t in csv.DictReader(open(RX.TASKS))}
    manifest_rows = list(csv.DictReader(open(RX.MANIFEST)))
    man = {int(r['class_id']): r for r in manifest_rows}
    cfg = json.load(open(RX.CFGJ)); cfg4 = json.load(open(RX.CFGJ_C4))
    if '--all' in sys.argv:
        sel = order
    elif opt('--first'):
        sel = order[:int(opt('--first'))]
    else:
        sel = [key(x) for x in sys.argv[1:] if re.match(r'^(C_|\()?\d+[-_,]\d+[-_,]\d+[-_,]\d+\)?$', x)]
    missing = [k for k in sel if k not in recs]
    if missing:
        sys.exit('no fact record for %s' % missing)
    RX.setup_gen(a['work'], a['bin'])
    print('rebuild of %d exclusion facts; lean %s; %s' % (len(sel), a['lean'], 'plugins: %s' % ', '.join(os.path.basename(p) for p in a['plugins'])
                                                         if a['plugins'] else 'no plugins (interpreter)'), flush=True)
    results = []
    for k in sel:
        r, wd = rebuild(k, recs[k], lean_rows[k], a, tasks, manifest_rows, cfg, cfg4, man)
        results.append(r)
        print('%-12s %-16s cert_digest_equal=%s lean_exit=%s lean_s=%s olean_digest_equal_to_record=%s (recorded lean_s %s)' % (
            r['status'], r['case'], r.get('cert_sha256') == r['cert_sha256_recorded'] if r.get('cert_sha256') else None,
            r.get('lean_exit_code'), r.get('lean_seconds'), r.get('olean_digest_equal_to_record'), r['lean_seconds_recorded']), flush=True)
        if r['status'] == 'LEAN_FAILED':
            print(r['lean_output'][:500])
        if '--keep' not in sys.argv:
            shutil.rmtree(wd, ignore_errors=True)
    n_ok = sum(r['status'] in ('OK', 'CERT_OK') for r in results)
    n_eq = sum(bool(r.get('olean_digest_equal_to_record')) for r in results)
    if '--certificates-only' in sys.argv:
        print('SUMMARY: %d cases, %d certificates regenerated with the recorded digest, %d failed' % (len(results), n_ok, len(results) - n_ok))
    else:
        print('SUMMARY: %d cases, %d rebuilt (lean exit 0, no output), %d with the recorded .olean digest, %d failed' % (
            len(results), n_ok, n_eq, len(results) - n_ok))
    jf = opt('--json') or os.path.join(a['work'], 'rebuild_lean_facts.json')
    json.dump(dict(lean=a['lean'], plugins=a['plugins'], results=results), open(jf, 'w'), indent=1)
    sys.exit(0 if n_ok == len(results) else 1)


if __name__ == '__main__':
    main()
