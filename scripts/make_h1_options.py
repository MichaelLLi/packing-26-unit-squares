"""make_h1_options.py -- write open_case/h1_options.csv: the driver, engine and options that regenerate each published
tree file of agent h1.

Usage (from the repository's root folder):
  python scripts/make_h1_options.py [--certs DIR] [--no-dry]

Inputs, all in this repository:
  records/h1_tree_certificates_SHA256SUMS.txt    the 177 files of the release h1-trees-2026-12-11 and their SHA-256
  records/trees_L0.zip                            h1's run records: h1/fnodes/<tag>.jsonl (rec h1_tree, written by
                                                  open_case/h1_tree.py) and h1/nodes/<tag>.jsonl (rec h1_certify, written
                                                  by open_case/h1_certify.py); <tag> is the file name without .cert
  recheck/exact_value_tree_tasks.csv              the case of each file (columns cls and stored_file)
  records/h1_regeneration_2026-12-11/results.tsv  the 13 files regenerated on 11 and 12 December 2026, and the commands
                                                  used for the 4 files that have no run record
  open_case/specs/                                the problem files (the grid maps of the refined and banded grids)

Which record gives the options. A driver appends several records per run: one at the end of the engine (stage
"engine", no digest yet), one after e1check2 and one at the end, both with the SHA-256 of the certificate
(cert_sha256). A later run with --checkonly reads a kept tree and appends records that carry the digest but the
options of the check run, not of the engine run: in h1/nodes/b092_m1_na.jsonl the check record of 10:33:07 has no
NOANG, while the engine run of 10:05:03 that wrote the tree had NOANG 1 0. The options are therefore taken from the
engine record (stage "engine") whose node count and engine time equal those of a record carrying the published
digest. A file without such a digest record but with one closed engine record takes the options of that engine
record (no digest recorded). A file with no run record takes the command of its regeneration in results.tsv,
whose options were inferred from the file name and header and are confirmed by the regenerated digest.

Conversion of a record to options.
  h1_tree.py:    SPEC = open_case/specs/<problem>.json; --sel; --piece (if any); --rbins from the BINS restriction;
                 --maxtime; --hsplit and --localr if not the defaults 0.02 and 1.6; --extra; --engine if not
                 engine_f1 (h1_tree records name the engine).
  h1_certify.py: --tag; --grid G (banded grid c10_12_13_19_<G>.json) or --M m (grid c10_12_13_19_r<m>.json); the
                 restriction of tile 5 as --bin a, --bin a --bin2 b, --bin a --sub j [--nsub n] or, if no form of
                 --bin gives it (the old bin must be 92 to 107), --bins lo:hi; --whole for a tree without restriction
                 (it needs a --bins value to parse, which it then discards); --awin; --half; --sel if not 0,2;
                 --hsplit, --localr as above; --extra; --maxtime. h1_certify records do not name the engine: a run
                 with the key NOANG used engine_h1 (engine_f1 stops on that key), so --engine engine_h1 is added; any
                 other run used engine_f1, the default, from which engine_h1 differs only by that key.
  maxnodes, maxdepth, --wloose and --angw are not recorded; the defaults of the drivers are used.

Checks made on every run of this script (it stops with an error if one fails):
  - every file has exactly one source and its problem file exists in open_case/specs/;
  - h1_tree rows: the driver's file name rule (problem + '_sel' + k_g + '_' + piece) gives the file name, and
    --rbins gives the recorded restriction;
  - h1_certify rows: `open_case/h1_certify.py ... --dry` (unless --no-dry) prints the problem file and the
    restriction of the record;
  - the 13 regenerated rows: the arguments equal the command of results.tsv, apart from OUT, --work and --keep.
With --certs DIR (the folder h1_certs/ unpacked from the release assets) the header of every file, up to and
including the line PROOF, is also compared with the header that the drivers' function header() writes for the
problem file and restriction of the row.

Columns of open_case/h1_options.csv:
  file, sha256, case          the published file, its SHA-256 (records/h1_tree_certificates_SHA256SUMS.txt) and the
                              case or cases of the side argument that use it (recheck/exact_value_tree_tasks.csv)
  driver, engine              open_case/h1_tree.py or open_case/h1_certify.py; engine_f1 (built in endgame/) or
                              engine_h1 (built in open_case/)
  problem_file                the problem file the run reads
  arguments                   the arguments after the driver; OUT.jsonl is the record file the driver appends to. Add
                              --work DIR --keep to keep the certificate DIR/<tag>.cert (open_case/REGENERATE_H1.md)
  options_source              the record the options come from (inside records/trees_L0.zip), or the regeneration
  nodes                       the node count of the tree, by that record
  regenerated_2026_12_11      yes if the file was regenerated on 11 or 12 December 2026 with the stored SHA-256 and
                              byte for byte equal to the stored file (records/h1_regeneration_2026-12-11/), else no
The script uses the Python standard library; the --dry check runs open_case/h1_certify.py with endgame/ on
PYTHONPATH.
"""
import ast
import csv
import json
import os
import shlex
import subprocess
import sys
import zipfile

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
J = lambda *p: os.path.join(REPO, *p)
SUMS = J('records', 'h1_tree_certificates_SHA256SUMS.txt')
ZIP = J('records', 'trees_L0.zip')
TASKS = J('recheck', 'exact_value_tree_tasks.csv')
REGEN = J('records', 'h1_regeneration_2026-12-11', 'results.tsv')
SPECS = J('open_case', 'specs')
OUT = J('open_case', 'h1_options.csv')
LO, HI = 92, 107                      # old bins of tile 5 that h1_certify.py accepts with --bin


def fail(msg):
    sys.exit('make_h1_options.py: ' + msg)


def num(x):
    return '%g' % float(x)


def q(s):
    return '"%s"' % s if (' ' in s or ';' in s) else s


def tree_args(r):
    a = ['specs/%s.json' % r['problem'], 'OUT.jsonl', '--sel', r['sel']]
    if r.get('piece'):
        a += ['--piece', r['piece']]
    bins = [b for x in r['restr'] for b in x.get('BINS', [])]
    if bins:
        a += ['--rbins', q(';'.join('%d %d %d' % tuple(b) for b in bins))]
    a += ['--maxtime', num(r['maxtime'])]
    if float(r.get('hsplit', 0.02)) != 0.02:
        a += ['--hsplit', num(r['hsplit'])]
    if float(r.get('localr', 1.6)) != 1.6:
        a += ['--localr', num(r['localr'])]
    if r.get('extra'):
        a += ['--extra', q(r['extra'])]
    eng = r.get('engine') or 'engine_f1'
    if eng != 'engine_f1':
        a += ['--engine', eng]
    return a, eng


def o2n_of(r):
    if r.get('grid'):
        return json.load(open(os.path.join(SPECS, r['spec'])))['old2new']
    M = int(r['M']); shift = (HI - LO + 1) * (M - 1)
    return [[a, a] if a < LO else ([LO + (a - LO) * M, LO + (a - LO) * M + M - 1] if a <= HI else [a + shift, a + shift]) for a in range(270)]


def bin_args(r):
    lo, hi = r['tile5_bins']
    if r['restr'] == []:                                   # --whole: no restriction at all
        return ['--bins', '%d:%d' % (lo, hi), '--whole']
    o2n = o2n_of(r)
    for a in range(LO, HI + 1):
        if o2n[a] == [lo, hi]:
            return ['--bin', str(a)]
    for a in range(LO, HI + 1):
        for b in range(a + 1, HI + 1):
            if o2n[a][0] == lo and o2n[b][1] == hi:
                return ['--bin', str(a), '--bin2', str(b)]
    for a in range(LO, HI + 1):
        if o2n[a][0] <= lo and hi <= o2n[a][1]:
            j, n = lo - o2n[a][0], hi - lo + 1
            return ['--bin', str(a), '--sub', str(j)] + (['--nsub', str(n)] if n > 1 else [])
    return ['--bins', '%d:%d' % (lo, hi)]


def certify_args(r):
    a = ['OUT.jsonl', '--tag', r['tag']]
    a += ['--grid', r['grid']] if r.get('grid') else ['--M', str(r['M'])]
    a += bin_args(r)
    a += ['--awin', str(r['awin'])]
    if r.get('half'):
        a += ['--half', q(r['half'])]
    if r['sel'] != '0,2':
        a += ['--sel', r['sel']]
    if float(r.get('hsplit', 0.02)) != 0.02:
        a += ['--hsplit', num(r['hsplit'])]
    if float(r.get('localr', 1.6)) != 1.6:
        a += ['--localr', num(r['localr'])]
    eng = 'engine_f1'
    if r.get('extra'):
        a += ['--extra', q(r['extra'])]
        if 'NOANG' in r['extra']:
            eng = 'engine_h1'
            a += ['--engine', eng]
    a += ['--maxtime', num(r['maxtime'])]
    return a, eng


def strip_run(cmd):
    """A command of results.tsv without the driver, the output file, --work DIR and --keep."""
    w = shlex.split(cmd)
    drv, w = w[0], w[1:]
    out = []
    k = 0
    while k < len(w):
        if w[k] in ('$OUT', '$OUTC'):
            out.append('OUT.jsonl')
        elif w[k] == '--work':
            k += 1
        elif w[k] != '--keep':
            out.append(q(w[k]))
        k += 1
    return drv, out


def main():
    sums = []
    for ln in open(SUMS):
        w = ln.split()
        if len(w) == 2:
            sums.append((w[1].lstrip('*'), w[0]))
    if len(sums) != 177:
        fail('expected 177 files in %s, found %d' % (SUMS, len(sums)))
    cases = {}
    for t in csv.DictReader(open(TASKS, encoding='utf-8')):
        if t['source'] == 'h1' and t['stored_file']:
            cases.setdefault(t['stored_file'], set()).add(t['cls'])
    regen = {}
    for r in csv.DictReader(open(REGEN, encoding='utf-8'), delimiter='\t'):
        if 'CONTROL' not in r['script']:
            regen[r['stored_file']] = r
    z = zipfile.ZipFile(ZIP)
    names = set(z.namelist())
    rows = []
    for fn, sha in sums:
        tag = fn[:-5]
        recs = []
        for p in ('h1/fnodes/%s.jsonl' % tag, 'h1/nodes/%s.jsonl' % tag):
            if p in names:
                recs += [(p, json.loads(l)) for l in z.read(p).decode('utf-8').splitlines() if l.strip()]
        withd = [(p, r) for p, r in recs if r.get('cert_sha256') == sha]
        eng_recs = [(p, r) for p, r in recs if r.get('stage') == 'engine' and r.get('engine_result') in ('EXCLUDED', 'CLOSED')]
        src = None
        if withd:
            match = [(p, e) for p, e in eng_recs if any(e.get('nodes') == d.get('nodes') and e.get('engine_time') == d.get('engine_time') for _, d in withd)]
            if not match:
                fail('%s: no engine record for the records with the published digest' % fn)
            p, e = min(match, key=lambda x: x[1]['when'])
            dwhen = sorted(set(d['when'] for _, d in withd))
            src = 'run record %s: engine record of %s; SHA-256 recorded%s' % (
                p, e['when'], '' if e['when'] in dwhen else ' by the check of %s' % dwhen[0])
            rec = e; kind = 'run record'
        elif eng_recs:
            if len(eng_recs) != 1:
                fail('%s: %d engine records and no digest' % (fn, len(eng_recs)))
            p, rec = eng_recs[0]
            src = 'engine-stage record %s of %s; no SHA-256 recorded' % (p, rec['when'])
            kind = 'engine-stage record'
        else:
            rec = None; kind = 'none'
        row = dict(file=fn, sha256=sha, case=';'.join(sorted(cases.get(fn, []))))
        if not row['case']:
            fail('%s: no case in %s' % (fn, TASKS))
        if rec is not None:
            if rec['rec'] == 'h1_tree':
                args, eng = tree_args(rec)
                row.update(driver='open_case/h1_tree.py', problem_file='open_case/specs/%s.json' % rec['problem'])
                name = '%s_sel%s%s' % (rec['problem'], rec['sel'].replace(',', '_'), ('_' + rec['piece']) if rec.get('piece') else '')
                if name != tag:
                    fail('%s: the file name rule of h1_tree.py gives %s' % (fn, name))
                if len(rec['restr']) > 1 or any(set(x) - {'BINS'} for x in rec['restr']):
                    fail('%s: restriction not of the form --rbins' % fn)
            else:
                args, eng = certify_args(rec)
                row.update(driver='open_case/h1_certify.py', problem_file='open_case/specs/%s' % rec['spec'])
            row.update(engine=eng, arguments=' '.join(args), options_source=src, nodes=rec.get('nodes'), _rec=rec, _kind=kind)
        else:
            if fn not in regen:
                fail('%s: no run record and no regeneration' % fn)
            g = regen[fn]
            drv, args = strip_run(g['command'])
            if drv != 'h1_tree.py':
                fail('%s: unexpected driver %s' % (fn, drv))
            row.update(driver='open_case/' + drv, engine=g['engine_binary'].replace('.exe', ''), problem_file='open_case/' + args[0],
                       arguments=' '.join(args), nodes=g['nodes'], _rec=None, _kind=kind,
                       options_source='no run record; options inferred from the file name and header, confirmed by regeneration '
                                      '(records/h1_regeneration_2026-12-11/results.tsv)')
        if not os.path.exists(J(*row['problem_file'].split('/'))):
            fail('%s: problem file %s missing' % (fn, row['problem_file']))
        g = regen.get(fn)
        row['regenerated_2026_12_11'] = 'yes' if (g and g['digest_equal'] == 'True' and g['bytes_identical'] == 'True'
                                                 and g['regen_sha256_lf'] == sha) else 'no'
        rows.append(row)

    # check: --rbins of h1_tree rows gives the recorded restriction (the parse of h1_tree.py)
    for row in rows:
        r = row['_rec']
        if r is not None and r['rec'] == 'h1_tree':
            a = shlex.split(row['arguments'])
            rb = a[a.index('--rbins') + 1] if '--rbins' in a else ''
            restr = [dict(BINS=[[int(v) for v in x.split()] for x in rb.split(';') if x.strip()])] if rb else []
            if restr != r['restr']:
                fail('%s: --rbins gives %s, the record %s' % (row['file'], restr, r['restr']))
    # check: h1_certify.py --dry prints the recorded problem file and restriction
    n_dry = 0
    if '--no-dry' not in sys.argv:
        env = dict(os.environ, PYTHONPATH=J('endgame') + os.pathsep + os.environ.get('PYTHONPATH', ''), PYTHONDONTWRITEBYTECODE='1')
        for row in rows:
            r = row['_rec']
            if r is None or r['rec'] != 'h1_certify':
                continue
            a = shlex.split(row['arguments'])
            p = subprocess.run([sys.executable, J('open_case', 'h1_certify.py')] + a + ['--dry'], capture_output=True, text=True, env=env, cwd=REPO)
            w = p.stdout.strip().split(' ', 2)
            if p.returncode != 0 or len(w) < 3:
                fail('%s: --dry failed: %s' % (row['file'], (p.stdout + p.stderr)[-500:]))
            restr = ast.literal_eval(w[2].rsplit(' ', 2)[0])
            if w[0] != r['spec'] or restr != r['restr']:
                fail('%s: --dry gives %s %s, the record %s %s' % (row['file'], w[0], restr, r['spec'], r['restr']))
            n_dry += 1
    # check: the regenerated rows use the arguments of the regeneration
    for row in rows:
        g = regen.get(row['file'])
        if g:
            drv, args = strip_run(g['command'])
            if 'open_case/' + drv != row['driver'] or ' '.join(args) != row['arguments']:
                fail('%s: arguments differ from the regeneration:\n  %s\n  %s' % (row['file'], row['arguments'], ' '.join(args)))
    # optional check: the headers of the stored files
    n_hdr = None
    if '--certs' in sys.argv:
        d = sys.argv[sys.argv.index('--certs') + 1]
        sys.path[:0] = [J('endgame'), J('open_case')]
        sys.dont_write_bytecode = True
        import h1_certify as HC
        n_hdr = 0
        for row in rows:
            r = row['_rec']
            a = shlex.split(row['arguments'])
            if row['driver'].endswith('h1_tree.py'):
                rb = a[a.index('--rbins') + 1] if '--rbins' in a else ''
                restr = [dict(BINS=[[int(v) for v in x.split()] for x in rb.split(';') if x.strip()])] if rb else []
            else:
                restr = r['restr']
            spec = json.load(open(J(*row['problem_file'].split('/'))))
            want = HC.header(spec, restr).encode()
            with open(os.path.join(d, row['file']), 'rb') as f:
                got = f.read(len(want))
            if got != want:
                fail('%s: the header of the stored file differs from the header of the options' % row['file'])
            n_hdr += 1
    cols = ['file', 'sha256', 'case', 'driver', 'engine', 'problem_file', 'arguments', 'options_source', 'nodes', 'regenerated_2026_12_11']
    with open(OUT, 'w', newline='', encoding='utf-8') as f:
        w = csv.DictWriter(f, cols, lineterminator='\n', extrasaction='ignore')
        w.writeheader()
        w.writerows(rows)
    import collections
    print('files', len(rows), dict(collections.Counter(r['_kind'] for r in rows)))
    print('drivers', dict(collections.Counter(r['driver'] for r in rows)), 'engines', dict(collections.Counter(r['engine'] for r in rows)))
    print('NOANG', sum(1 for r in rows if 'NOANG' in r['arguments']), 'regenerated', sum(1 for r in rows if r['regenerated_2026_12_11'] == 'yes'))
    print('checked: --rbins of %d h1_tree rows; --dry of %s h1_certify rows; arguments of %d regenerated rows; headers %s' % (
        sum(1 for r in rows if r['driver'].endswith('h1_tree.py') and r['_rec'] is not None), n_dry if '--no-dry' not in sys.argv else 'no',
        sum(1 for r in rows if r['file'] in regen), n_hdr if n_hdr is not None else 'not checked (no --certs)'))
    print('largest node count in the records', max(int(r['nodes']) for r in rows))
    print('written', os.path.relpath(OUT, REPO))


if __name__ == '__main__':
    main()
