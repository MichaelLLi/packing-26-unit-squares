"""Re-copy the project files from the working folders into this repository, scrub them, and pack the records.

Usage: python scripts/refresh_from_workspace.py [WORKSPACE]

WORKSPACE is the folder that holds the agent folders (c1_exclusion, e1_checker, ...). It defaults to the
environment variable SQ26_WORKSPACE. The script never changes the workspace. It overwrites the copied files
in this repository, and leaves the files written for the repository itself (README.md, STATUS.md,
SUBMISSION_NOTES.md, scripts/) untouched. Rules:
  - only the files named in MANIFEST are copied; logs folders, scratch scripts and binaries are never copied;
  - a file larger than 5 MB is skipped and reported;
  - every copied text file is passed through SCRUB (personal and machine details are replaced);
  - the per-class records of the three boards are packed into records/*.zip;
  - the time of the copy is written to records/COPIED_AT.txt.
After a refresh, run the search for personal details again (see STATUS.md) and update STATUS.md.
"""
import os, re, sys, glob, shutil, zipfile, datetime

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WS = sys.argv[1] if len(sys.argv) > 1 else os.environ.get('SQ26_WORKSPACE')
if not WS or not os.path.isdir(WS):
    sys.exit('give the workspace folder as argument or in SQ26_WORKSPACE')
MAXSIZE = 5 * 1024 * 1024
TEXT_EXT = {'.py', '.cpp', '.md', '.txt', '.json', '.jsonl', '.sh', '.csv', '.inc', '.svg', '.out', '.log'}
NEVER = re.compile(r'(\.exe$|\.pyc$|\.pkl$|(^|[\\/])logs?[\\/]|(^|[\\/])scratch[\\/]|^t\d+\w*\.py$|_fix\.py$|_patch\.py$|^patch_)', re.I)

# (destination folder, source folder relative to the workspace, list of glob patterns)
MANIFEST = [
    ('docs', 'coordinator', ['REPORT_2026-11-26.md']),
    ('docs', 'c1_exclusion', ['SPEC.md']),
    ('docs', 'f1_endgame', ['LEAF_SPEC.md']),
    ('docs', 'b2_core_lemma', ['LEMMA.md']),
    ('exclusion', 'c1_exclusion', ['README.md', 'RESULTS.md', 'SPEC.md', 'engine_v1.cpp', 'engine.cpp', 'engine_v2.cpp',
                                   'checker_fast.cpp', 'checker.py', 'coverage.py', 'sqlib.py', 'prove.py', 'summarize.py',
                                   'recheck.py', 'open_list.py', 'mkconfig.py', 'controls.py', 'xcheck.py', 'candidate.py',
                                   'cfg_*.json', 'R30master_L5.637.json']),
    ('exclusion/certs_sample', 'c1_exclusion/certs/s565', ['*.cert.gz']),
    ('independent_check', 'e1_checker', ['RESULTS.md', 'AUDIT_NOTES.txt', 'e1check.cpp', 'e1check_ctl.cpp', 'e1_run.py',
                                         'mkcfg.py', 'mklist.py', 'cover.py', 'tally.py', 'gen_one.py', 'controls_neg.py',
                                         'posctl.py', 'sens.py', 'facts.py', 'facts28.py']),
    ('independent_check/cfg', 'e1_checker/cfg', ['*.json', '*.txt']),
    ('independent_check/cp', 'e1_checker/cp', ['*.cpp', '*.py', '*.md', '*.sh']),
    ('independent_check/cp/inputs', 'e1_checker/cp/inputs', ['*']),
    ('lemma', 'b2_core_lemma', ['RESULTS.md', 'LEMMA.md', 'verify_lemma.py', 'verify_lemma_log.txt', 'region_certificate.json',
                                'core_geom.py', 'counterexamples.json', 'make_counterexamples.py', 'verify_counterexample.py',
                                'verify_counterexample_log.txt', 'find_region.py', 'slp.py', 'test_chords.py']),
    ('lemma/review', 'd1_lemma_review', ['RESULTS.md', 'd1_*.py', 'verify_arb_summary_*.txt', 'verify_arb_extra_summary.txt',
                                         'tables_verifier.md.txt', 'census_summary.txt', 'exact_check_*.txt', 'exact_check_*.json']),
    ('endgame', 'f1_endgame', ['RESULTS.md', 'LEAF_SPEC.md', 'class_table.md', 'engine_f1.cpp', 'checker_f1.cpp', 'leafcheck.py',
                               'test_leafcheck.py', 'f1lib.py', 'make_spec.py', 'certify.py', 'cover_10_12_13_19.json',
                               'cfg_n26master_56214_10000.json', 'R30master_L5.637.json', 'tables.md']),
    ('endgame/review', 'd2_leaf_review', ['RESULTS.md', 'd2_*.py', 'leaf_table.md', '*.json']),
    ('search/a1_local', 'a1_local', ['RESULTS.md', 'coords_*.json', 'coords_*.txt', 'certificates.json', 'check_independent.py',
                                     'out_check_independent.txt', '01_build_verify.py', 'out_01_build_verify.txt', 'numlib.py', 'sq26lib.py']),
    ('search/a2_search', 'a2_search', ['RESULTS.md', 'sqpack.cpp', 'exact_check.py', 'run26.py', 'slp_polish.py', 'analyze.py']),
    ('search/g1_class_search', 'g1_class_search', ['RESULTS.md', 'clsearch.cpp', 'class_table.csv', 'verify_exact.py', 'g1lib.py',
                                                   'make_class_table.py', 'final_table.py']),
    ('search/g2_search_upper', 'g2_search_upper', ['RESULTS.md', 'sqpack_g2.cpp', 'results_tables.txt', 'cal_report.py', 'tally.py']),
]

# Record files packed into zips: (zip name, source folder relative to the workspace, glob patterns)
RECORDS = [
    ('records/first_checker_s565.zip', 'c1_exclusion/runs/s565', ['*.jsonl']),
    ('records/first_checker_s558.zip', 'c1_exclusion/runs/s558', ['*.jsonl']),
    ('records/first_checker_s560.zip', 'c1_exclusion/runs', ['s560/*.jsonl', 's560deep/*.jsonl', 's560last/*.jsonl']),
    ('records/independent_checker_s565.zip', 'e1_checker', ['out/s565*.jsonl', 'grid_out/out/s565*.jsonl']),
    ('records/independent_checker_s558.zip', 'e1_checker', ['out/s558*.jsonl', 'grid_out/out/s558*.jsonl']),
    ('records/independent_checker_s560.zip', 'e1_checker', ['out/s560*.jsonl', 'out/sk_s560last*.jsonl',
                                                            'grid_out/out/s560*.jsonl', 'grid_out/c1_s560last/*.jsonl']),
]

# Replacements applied to every copied text file. Order matters.
SCRUB = [
    (re.compile(r'[A-Za-z]:[\\/]+Users[\\/]+[^\\/\s"\']+', re.I), '<HOME>'),
    (re.compile(r'/(?:home|export/home|n/home\d*|users)/[A-Za-z0-9_.-]+'), '<HOME>'),
    (re.compile(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'), '<EMAIL>'),
    (re.compile(r'id_(?:rsa|ed25519|ecdsa)[A-Za-z0-9_.-]*'), '<SSH_KEY>'),
    (re.compile(r'[A-Za-z]:\\+square_packing\\+venv\\+Scripts\\+python\.exe', re.I), 'python'),
    (re.compile(r'[A-Za-z]:[\\/]+square_packing[\\/]+sq26[\\/]+', re.I), ''),
    (re.compile(r'[A-Za-z]:\\+large_data\\+AlphaOpt\\+sq26\\+', re.I), ''),
    (re.compile(r'\(C:\\Strawberry\\c\\bin\\g\+\+\)'), '(the g++ of Strawberry Perl for Windows)'),
    (re.compile(r'\b[A-Za-z]:[\\/][^\s`\'"),;]*'), '<local path>'),
]
# Personal, institutional and host names are not written in this published file. They are read, one regular
# expression per line in the form PATTERN<TAB>REPLACEMENT, from scripts/scrub_terms.local.txt, which .gitignore
# keeps out of the repository. Keep that file next to this script when refreshing.
_local = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'scrub_terms.local.txt')
if os.path.exists(_local):
    _terms = []
    for _ln in open(_local, encoding='utf-8'):
        if _ln.strip() and not _ln.startswith('#'):
            _pat, _rep = _ln.rstrip('\n').split('\t')
            _terms.append((re.compile(_pat, re.I), _rep))
    SCRUB[:0] = _terms
else:
    print('warning: scripts/scrub_terms.local.txt not found; personal names are not scrubbed')


def scrub_text(s):
    for pat, rep in SCRUB:
        s = pat.sub(rep, s)
    return s


def main():
    copied, skipped = 0, []
    for dst, src, pats in MANIFEST:
        sdir = os.path.join(WS, src); ddir = os.path.join(REPO, dst)
        for pat in pats:
            for f in sorted(glob.glob(os.path.join(sdir, pat))):
                name = os.path.basename(f)
                if not os.path.isfile(f) or NEVER.search(name):
                    continue
                if os.path.getsize(f) > MAXSIZE:
                    skipped.append((f, 'larger than 5 MB')); continue
                os.makedirs(ddir, exist_ok=True)
                out = os.path.join(ddir, name)
                if os.path.splitext(name)[1].lower() in TEXT_EXT:
                    data = open(f, 'rb').read().decode('utf-8', errors='surrogateescape')
                    with open(out, 'wb') as g:
                        g.write(scrub_text(data).encode('utf-8', errors='surrogateescape'))
                else:
                    shutil.copyfile(f, out)
                copied += 1
    os.makedirs(os.path.join(REPO, 'records'), exist_ok=True)
    for zname, src, pats in RECORDS:
        files = []
        for pat in pats:
            files += sorted(glob.glob(os.path.join(WS, src, pat)))
        zp = os.path.join(REPO, zname)
        with zipfile.ZipFile(zp, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
            for f in files:
                arc = os.path.relpath(f, os.path.join(WS, src)).replace('\\', '/')
                z.writestr(arc, scrub_text(open(f, 'rb').read().decode('utf-8', errors='surrogateescape')).encode('utf-8', errors='surrogateescape'))
        print('%s: %d record files, %d bytes' % (zname, len(files), os.path.getsize(zp)))
    stamp = datetime.datetime.now().astimezone().strftime('%Y-%m-%d %H:%M %Z')
    open(os.path.join(REPO, 'records', 'COPIED_AT.txt'), 'w', newline='\n').write('Files copied from the working folders at %s (local time of the copying machine).\n' % stamp)
    print('copied %d files at %s' % (copied, stamp))
    for f, why in skipped:
        print('skipped %s: %s' % (os.path.relpath(f, WS), why))


if __name__ == '__main__':
    main()
