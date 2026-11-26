"""Regenerate and re-check every certificate of one board with both checkers.

Usage: python scripts/reproduce_board.py BOARD [--classes N] [--threads T] [--only-first | --only-independent]

BOARD is s565 (side 1113/200), s558 (side 279/50) or s560 (side 28/5). The compiled programs must already be
in build/bin (reproduce_board.sh or reproduce_board.ps1 compiles them and then calls this script).

Two pipelines run, each from the files of this repository only:
  1. First checker (folder exclusion/). prove.py runs the engine on each class at increasing levels of effort,
     joins the proof tree to the exact board data, and checks the certificate with checker_fast. The class
     counts as closed only on ACCEPT. summarize.py then runs the cover check. On the board s560 the classes left
     open by the first configuration are run with the _deep configuration and then with the _last one, as in
     the original run.
  2. Independent checker (folder independent_check/). mklist.py reads, from records/, the level at which each
     class was closed and the SHA-256 of its certificate. e1_run.py regenerates the certificate at that level
     with the engine, compares its hash (with Unix line endings) with the recorded one, and checks it with
     e1check. tally.py counts the verdicts and cover.py runs the cover check on these verdicts alone.
With --classes N only the classes with index below N are processed, and the cover checks then report an
incomplete cover, as they must. Every output is written below build/<BOARD>/.
"""
import os, sys, json, glob, shutil, subprocess, zipfile, time

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXE = '.exe' if os.name == 'nt' else ''
NCLASS = 13755
BOARDS = {
    's565': dict(side='1113/200', txt='n26rows_1113_200.txt', cfgs=[('cfg_n26rows_1113_200.json', 's565')]),
    's558': dict(side='279/50', txt='n26rows_279_50.txt', cfgs=[('cfg_n26rows_279_50.json', 's558')]),
    's560': dict(side='28/5', txt='n26rows_28_5.txt', cfgs=[('cfg_n26rows_28_5.json', 's560'), ('cfg_n26rows_28_5_deep.json', 's560deep'),
                                                          ('cfg_n26rows_28_5_last.json', 's560last')]),
}


def opt(name, default=None):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default


def run_parts(cmds, cwd):
    """Run the commands in parallel (one per thread) and wait for all of them."""
    procs = [subprocess.Popen(c, cwd=cwd) for c in cmds]
    codes = [p.wait() for p in procs]
    if any(codes):
        sys.exit('a subprocess failed: %s' % codes)


def py(script, *args):
    return [sys.executable, script] + [str(a) for a in args]


def setup(work):
    """Copy the sources and the compiled programs into the work folder (the sources themselves are not changed)."""
    c1 = os.path.join(work, 'c1'); e1 = os.path.join(work, 'e1'); gen = os.path.join(e1, 'gen')
    for d in (c1, e1, gen):
        os.makedirs(d, exist_ok=True)
    for f in glob.glob(os.path.join(REPO, 'exclusion', '*.py')) + glob.glob(os.path.join(REPO, 'exclusion', '*.json')):
        shutil.copy(f, c1)
    for f in glob.glob(os.path.join(REPO, 'independent_check', '*.py')):
        shutil.copy(f, e1)
    shutil.copy(os.path.join(REPO, 'exclusion', 'sqlib.py'), gen)
    shutil.copy(os.path.join(REPO, 'exclusion', 'R30master_L5.637.json'), gen)
    binp = os.path.join(REPO, 'build', 'bin')
    for name, dests in (('engine', (c1, gen)), ('checker_fast', (c1,)), ('e1check', (e1,))):
        src = os.path.join(binp, name + EXE)
        if not os.path.exists(src):
            sys.exit('missing %s: compile first with reproduce_board.sh or reproduce_board.ps1' % src)
        for d in dests:
            shutil.copy(src, d)
    return c1, e1


def extract_records(board, work):
    """Unpack the recorded first-checker records of the board into work/records/<run name>/."""
    out = os.path.join(work, 'records')
    with zipfile.ZipFile(os.path.join(REPO, 'records', 'first_checker_%s.zip' % board)) as z:
        for n in z.namelist():
            sub = n.split('/')[0] if '/' in n else board
            d = os.path.join(out, sub); os.makedirs(d, exist_ok=True)
            open(os.path.join(d, os.path.basename(n)), 'wb').write(z.read(n))
    return out


def first_pipeline(B, c1, work, ncls, threads):
    outd = os.path.join(work, 'first'); os.makedirs(outd, exist_ok=True)
    only = None
    for k, (cfg, name) in enumerate(B['cfgs']):
        if k > 0:
            onlyf = os.path.join(outd, 'open_before_%s.json' % name)
            subprocess.run(py('open_list.py', onlyf, os.path.join(outd, '*.jsonl')), cwd=c1, check=True)
            if not json.load(open(onlyf)):
                break
            only = onlyf
        cmds = []
        for j in range(1, threads + 1):
            c = py('prove.py', cfg, 0, ncls, os.path.join(outd, '%s_part%d.jsonl' % (name, j)), '--part', '%d/%d' % (j, threads))
            if only:
                c += ['--only', only]
            cmds.append(c)
        run_parts(cmds, c1)
    res = subprocess.run(py('summarize.py', B['cfgs'][0][0], outd), cwd=c1, capture_output=True, text=True)
    open(os.path.join(work, 'first_summary.txt'), 'w').write(res.stdout + res.stderr)
    return outd


def independent_pipeline(B, e1, work, recd, ncls, threads):
    outd = os.path.join(work, 'independent'); os.makedirs(outd, exist_ok=True)
    cfgtxt = os.path.join(REPO, 'independent_check', 'cfg', B['txt'])
    tallies = []
    for cfg, name in B['cfgs']:
        lst = os.path.join(outd, 'list_%s.json' % name)
        subprocess.run(py('mklist.py', lst, os.path.join(recd, name)), cwd=e1, check=True)
        L = [c for c in json.load(open(lst)) if c['idx'] < ncls]
        json.dump(L, open(lst, 'w'))
        if not L:
            continue
        cfgj = os.path.join(REPO, 'independent_check', 'cfg', cfg)
        run_parts([py('e1_run.py', cfgj, cfgtxt, lst, os.path.join(outd, '%s_part%d.jsonl' % (name, j)), '--part', '%d/%d' % (j, threads))
                   for j in range(threads)], e1)
        t = subprocess.run(py('tally.py', lst, os.path.join(outd, '%s_part*.jsonl' % name)), cwd=e1, capture_output=True, text=True)
        tallies.append('== %s\n%s%s' % (name, t.stdout, t.stderr))
    cfg0 = os.path.join(REPO, 'independent_check', 'cfg', B['cfgs'][0][0])
    cv = subprocess.run(py('cover.py', cfg0, os.path.join(outd, '*_part*.jsonl')), cwd=e1, capture_output=True, text=True)
    open(os.path.join(work, 'independent_summary.txt'), 'w').write('\n'.join(tallies) + '\n== cover\n' + cv.stdout + cv.stderr)
    return outd


def compare(work, recd, firstd, indd, ncls):
    """Per class: level and verdict of the new runs against the records; hash agreement from the independent run."""
    def load(pattern):
        R = {}
        for f in glob.glob(pattern, recursive=True):
            for ln in open(f):
                try:
                    r = json.loads(ln)
                except Exception:
                    continue
                if r['idx'] < ncls and (r['idx'] not in R or r.get('closed') or r.get('verdict') == 'ACCEPT'):
                    R[r['idx']] = r
        return R
    rec = load(os.path.join(recd, '**', '*.jsonl'))
    new1 = load(os.path.join(firstd, '*.jsonl')) if firstd else {}
    new2 = load(os.path.join(indd, '*_part*.jsonl')) if indd else {}
    rows = []
    for idx in sorted(rec):
        r = rec[idx]; a = new1.get(idx); b = new2.get(idx)
        rows.append(dict(idx=idx, U=r['U'], recorded_level=r.get('level'),
                         first_closed=a and a['closed'], first_level=a and a.get('level'),
                         first_check=a and a['tries'][-1].get('check'),
                         first_cpu_s=a and round(sum((t.get('etime') or 0) + (t.get('ctime') or 0) for t in a['tries']), 1),
                         independent_verdict=b and b.get('verdict'), hash_equal_to_record=b and b.get('sha_ok'),
                         independent_cpu_s=b and round((b.get('etime') or 0) + (b.get('ctime') or 0), 1)))
    json.dump(rows, open(os.path.join(work, 'comparison.json'), 'w'), indent=1)
    return rows


def main():
    board = sys.argv[1]
    B = BOARDS[board]
    ncls = int(opt('--classes', NCLASS)); threads = int(opt('--threads', 2))
    work = os.path.join(REPO, 'build', board); os.makedirs(work, exist_ok=True)
    c1, e1 = setup(work)
    recd = extract_records(board, work)
    t0 = time.time()
    firstd = None if '--only-independent' in sys.argv else first_pipeline(B, c1, work, ncls, threads)
    t1 = time.time()
    indd = None if '--only-first' in sys.argv else independent_pipeline(B, e1, work, recd, ncls, threads)
    t2 = time.time()
    rows = compare(work, recd, firstd, indd, ncls)
    print('board %s (side %s), classes with index below %d, %d threads' % (board, B['side'], ncls, threads))
    print('wall time: first pipeline %.0f s, independent pipeline %.0f s' % (t1 - t0, t2 - t1))
    for r in rows:
        print(json.dumps(r))
    for f in ('first_summary.txt', 'independent_summary.txt'):
        p = os.path.join(work, f)
        if os.path.exists(p):
            print('---- %s' % f); print(open(p).read())


if __name__ == '__main__':
    main()
