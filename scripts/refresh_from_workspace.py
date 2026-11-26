"""Re-copy the project files from the working folders into this repository, scrub them, pack the records,
and rebuild the generated tables.

Usage: python scripts/refresh_from_workspace.py [WORKSPACE]

WORKSPACE is the folder that holds the agent folders (c1_exclusion, e1_checker, ...). It defaults to the
environment variable SQ26_WORKSPACE. The folders of the Lean project, of the Lean checker's tests and of the
fact production are found next to WORKSPACE (its parent folder), or in SQ26_LEAN (Lean project), SQ26_LEAN_CHECKER
(Lean checker workspace) and SQ26_FACTS (fact production). The script never changes any of these folders.

It overwrites the copied files in this repository, and leaves the files written for the repository itself
(README.md, STATUS.md, SUBMISSION_NOTES.md, RELEASE_CHECKLIST.md, claims.yaml, LICENSE, docs/PROOF_OVERVIEW.md,
docs/ISSUE_FINAL.md, docs/FILING_CHECKLIST.md, docs/AI_ASSISTANCE.md, docs/INDEPENDENCE.md, docs/PREMISES.md, scripts/, tests/*.py) untouched. Rules:
  - only the files named in MANIFEST, LEAN and TESTSET are copied; logs folders, scratch scripts and binaries
    are never copied;
  - a file larger than 5 MB is skipped and reported, except the test certificates, which are gzipped;
  - every copied text file is passed through SCRUB (personal and machine details are replaced);
  - the per-case records of the four boards and the tree records are packed into records/*.zip;
  - REVIEW_GUIDE.md is copied to the top level with every workspace path replaced by the repository path;
  - data/ is rebuilt: mark coordinates of the four boards and one table of cases per board (CSV);
  - lean_facts/ receives the record tables of the Lean fact productions, the interface file with the hashes
    of the frozen Lean sources, and the generators and job scripts that produce a fact (copy_lean_facts);
  - records/STATE_AT_REFRESH.json holds the counts read from the workspace at the time of the refresh;
  - the time of the copy is written to records/COPIED_AT.txt.
After a refresh, run tests/private_strings.py and tests/negative_control.py, then commit.
"""
import os, re, sys, glob, shutil, zipfile, datetime, json, csv, gzip, hashlib, io

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WS = sys.argv[1] if len(sys.argv) > 1 else os.environ.get('SQ26_WORKSPACE')
if not WS or not os.path.isdir(WS):
    sys.exit('give the workspace folder as argument or in SQ26_WORKSPACE')
WS = os.path.abspath(WS)
TOP = os.path.dirname(WS)
LEANDIR = os.environ.get('SQ26_LEAN', os.path.join(TOP, 'lean_final'))
LEANCHK = os.environ.get('SQ26_LEAN_CHECKER', os.path.join(TOP, 'lean_L3b'))
FACTS = os.environ.get('SQ26_FACTS', os.path.join(TOP, 'l0_facts'))
MAXSIZE = 5 * 1024 * 1024
TEXT_EXT = {'.py', '.cpp', '.md', '.txt', '.json', '.jsonl', '.sh', '.csv', '.inc', '.svg', '.out', '.log', '.lean',
            '.toml', '.cert', '.tsv', '.c', '.h', ''}
NEVER = re.compile(r'(\.exe$|\.pyc$|\.pkl$|\.olean$|\.ilean$|(^|[\\/])logs?[\\/]|(^|[\\/])scratch[\\/]|^t\d+\w*\.py$|_fix\.py$|_patch\.py$|^patch_|^patch\d|^job\w*\.sh$|^fetch\w*\.sh$|^sync\w*\.sh$|^grid_\w*\.sh$|^submit\w*\.sh$|\.log$)', re.I)

# (destination folder, source folder relative to the workspace, list of glob patterns)
MANIFEST = [
    ('docs', 'coordinator', ['REPORT_2026-11-26.md']),
    ('docs', 'c1_exclusion', ['SPEC.md']),
    ('docs', 'f1_endgame', ['LEAF_SPEC.md']),
    ('docs', 'h1_open_piece', ['PIECES_SPEC.md']),
    ('recheck', 'coordinator', ['count_L0_final.py']),
    ('docs', 'b2_core_lemma', ['LEMMA.md']),
    ('exclusion', 'c1_exclusion', ['README.md', 'RESULTS.md', 'SPEC.md', 'engine_v1.cpp', 'engine.cpp', 'engine_v2.cpp',
                                   'checker_fast.cpp', 'checker.py', 'coverage.py', 'sqlib.py', 'prove.py', 'summarize.py',
                                   'recheck.py', 'open_list.py', 'mkconfig.py', 'controls.py', 'xcheck.py', 'candidate.py',
                                   'cfg_*.json', 'R30master_L5.637.json']),
    ('exclusion/certs_sample', 'c1_exclusion/certs/s565', ['*.cert.gz']),
    ('independent_check', 'e1_checker', ['RESULTS.md', 'AUDIT_NOTES.txt', 'e1check.cpp', 'e1check_ctl.cpp', 'e1_run.py',
                                         'e1check2.cpp', 'e1check2_ctl.cpp', 'mk_e1check2.py', 'mk_e1check2_ctl.py',
                                         'controls_split.py', 'controls_splitval.py', 'controls_leaf.py', 'cover_split.py',
                                         'cover_top.py', 'gen_f1.py', 'f1_table.py', 'mk_f1_tasks.py', 'cmp_chk.py',
                                         'mkcfg.py', 'mklist.py', 'cover.py', 'tally.py', 'gen_one.py', 'controls_neg.py',
                                         'posctl.py', 'sens.py', 'facts.py', 'facts28.py']),
    ('independent_check/cfg', 'e1_checker/cfg', ['*.json', '*.txt']),
    ('independent_check/cp', 'e1_checker/cp', ['*.cpp', '*.py', '*.md', '*.sh']),
    ('independent_check/cp/inputs', 'e1_checker/cp/inputs', ['*']),
    ('recheck', 'e2_recheck', ['RESULTS.md', 'L0_classes.csv', 'L0_tally.json', 'trees_e1check2.csv', 'trees_summary.json',
                               'cover_bins.csv', 'cover_bins.json', 'chk_e2_manifest.json', 'final_numbers.py']),
    ('recheck/L0', 'e2_recheck/L0', ['*.py', '*.csv']),
    ('recheck/trees', 'e2_recheck/trees', ['*.py']),
    ('recheck/t1', 'e2_recheck/t1', ['*.py', '*.tsv']),
    ('recheck/t1/restricted', 'e2_recheck/t1/restricted', ['*.tsv', '*.cert']),
    ('recheck/t2_sqcheck', 'e2_recheck/t2_sqcheck', ['SUMMARY.md', 'split_certs.csv', '*.py']),
    ('exclusion_L0/c4', 'c4_L0', ['RESULTS.md', 'final_categories.json', 'open_after_b.json', 'records_with_splits.json']),
    ('exclusion_L0/c4', 'c4_L0/local', ['final_count.py', 'final_count2.py', 'cfg_c4_L0*.json']),
    ('exclusion_L0/c5', 'c5_competitors', ['README.md', 'RESULTS.md', 'recheck_manifest.csv', 'recheck_manifest.md',
                                           'L0_status.csv', 'class_list.csv', 'engine_c5v1.cpp', 'engine_c5v2.cpp',
                                           'engine_c5v3.cpp', 'c5lib.py', 'c5run.py', 'c5ladder.py', 'classify.py',
                                           'corrupt_check.py', 'regen_hash.py', 'recheck.py', 'recheck_example.py',
                                           'make_manifest.py', 'mk_c4_manifest.py', 'cfg_n26master_56214_10000.json']),
    ('exclusion_L0/c5/grids', 'c5_competitors/grids', ['*.txt']),
    ('lemma', 'b2_core_lemma', ['RESULTS.md', 'LEMMA.md', 'verify_lemma.py', 'verify_lemma_log.txt', 'region_certificate.json',
                                'core_geom.py', 'counterexamples.json', 'make_counterexamples.py', 'verify_counterexample.py',
                                'verify_counterexample_log.txt', 'find_region.py', 'slp.py', 'test_chords.py']),
    ('lemma/review', 'd1_lemma_review', ['RESULTS.md', 'd1_*.py', 'verify_arb_summary_*.txt', 'verify_arb_extra_summary.txt',
                                         'tables_verifier.md.txt', 'census_summary.txt', 'exact_check_*.txt', 'exact_check_*.json']),
    ('endgame', 'f1_endgame', ['RESULTS.md', 'LEAF_SPEC.md', 'class_table.md', 'engine_f1.cpp', 'checker_f1.cpp', 'leafcheck.py',
                               'test_leafcheck.py', 'f1lib.py', 'make_spec.py', 'certify.py', 'cover_10_12_13_19.json',
                               'cfg_n26master_56214_10000.json', 'R30master_L5.637.json', 'tables.md']),
    ('endgame/review', 'd2_leaf_review', ['RESULTS.md', 'd2_*.py', 'd1_*.py', 'leaf_table.md', 'cert_header_check.json',
                                          'chk_summary_all.json', 'controls_*.json', 'cover_check.json', 'domain_cover.json',
                                          'LEAF_SPEC_as_read_0852.md']),
    ('trees_f2', 'f2_trees', ['RESULTS.md', 'FINAL_TABLE.md', 'f2_all_classes.md', 'f2_class_table.md', 'f2_tables.md',
                              'f2_class_rows.json', 'f2_summary.json', 'f2_summary_long.json', 'all_match.json',
                              'patterns.json', 'patterns_c5.json', 'patterns_t3.json', 'patterns.py', 'certify.py',
                              'leafcheck.py', 'test_leafcheck.py', 'f1lib.py', 'make_spec.py', 'run_hyp.py', 'run_rounds.py',
                              'f2_collect.py', 'f2_final.py', 'f3_final_table.py', 'crosscheck_d1.py', 'more_controls.py',
                              'cfg_n26master_56214_10000.json']),
    ('open_case', 'h1_open_piece', ['RESULTS.md', 'engine_h1.cpp', 'engine_f1.cpp', 'checker_f1.cpp', 'e1check2.cpp',
                                    'h1_clsearch.cpp', 'h1_certify.py', 'h1_cover.py', 'h1_tree.py', 'certify.py', 'assemble.py',
                                    'collect.py', 'cert_headers.py', 'control_x3.py', 'leafcheck.py', 'f1lib.py',
                                    'final_numbers.py', 'mk_spec_bands.py', 'cover_10_12_13_19.json',
                                    'cover_10_12_13_19_h1.json', 'e1_n26master_56214_10000.txt']),
    ('open_case/forced', 'h1_open_piece/forced', ['classes_h1.md', 'classes_h1.json', 'class_report.py']),
    ('search/a1_local', 'a1_local', ['RESULTS.md', 'coords_*.json', 'coords_*.txt', 'certificates.json', 'check_independent.py',
                                     'out_check_independent.txt', '01_build_verify.py', 'out_01_build_verify.txt', 'numlib.py', 'sq26lib.py']),
    ('search/a2_search', 'a2_search', ['RESULTS.md', 'sqpack.cpp', 'exact_check.py', 'run26.py', 'slp_polish.py', 'analyze.py']),
    ('search/g1_class_search', 'g1_class_search', ['RESULTS.md', 'clsearch.cpp', 'class_table.csv', 'verify_exact.py', 'g1lib.py',
                                                   'make_class_table.py', 'final_table.py']),
    ('search/g2_search_upper', 'g2_search_upper', ['RESULTS.md', 'sqpack_g2.cpp', 'results_tables.txt', 'cal_report.py', 'tally.py']),
]

# Lean project: source files, lakefile, toolchain file and manifest only (no .lake, no compiled facts).
LEAN_TOP = ['lakefile.toml', 'lean-toolchain', 'lake-manifest.json', 'LEAN_README.md', 'README.md', 'STATUS_*.md', '*.lean']
LEAN_TREES = ['Sq26Lean', 'SqCheck', 'Final', 'L0Index', 'Classes_rows565']
LEAN_TOOLS = ['*.py', '*.sh', '*.txt']
# Notes of the Lean checker's author and the status of the fact production.
LEAN_EXTRA = [('lean/checker_author_NOTES.md', os.path.join(LEANCHK, 'NOTES.md')),
              ('lean/FACTS_STATUS.md', os.path.join(FACTS, 'STATUS.md'))]

# Test certificates for a reviewer: (destination folder, source folder, patterns). Files above 1 MB are gzipped.
TESTSET = [
    ('tests/certificates/splitset', os.path.join(LEANCHK, 'work', 'tests', 'splitset'), ['*.cert', 'EXPECTED.txt', 'files.tsv']),
    ('tests/certificates/mutants', os.path.join(LEANCHK, 'work', 'tests'),
     ['d01_*.cert', 'd04_*.cert', 'd05_*.cert', 'd10_*.cert', 'd13_*.cert', 'd17_*.cert', 'd23_*.cert', 'damaged.txt']),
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
    ('records/producers_L0.zip', '.', ['c4_L0/c1_records/*.jsonl', 'c4_L0/runs/*.jsonl', 'c5_competitors/records/*.jsonl',
                                       'c5_competitors/records/*/*.jsonl']),
    ('records/independent_checker_L0.zip', 'e2_recheck/grid', ['e1/out/*.jsonl', 'e2/L0/out/*.jsonl', 'e2/L0/lists/*']),
    ('records/trees_L0.zip', 'e2_recheck/grid', ['e2/f2/*', 'e2/f2/*/*', 'e2/h1/*', 'e2/h1/*/*', 'f2/*', 'f2/*/*', 'h1/*', 'h1/*/*']),
    # Four tree certificates exist only on the PC of the project, not on the cluster; the independent re-check
    # ran on them locally. Their records were missing from the release reviewed on 26 November (three of them
    # are necessary for the cover of case (7,15,16,19)).
    ('records/trees_L0_local.zip', 'e2_recheck/local', ['h1/*', 'h1/*/*']),
    ('records/split_certificates_lean.zip', 'e2_recheck/t2_sqcheck', ['records/*', 'records/*/*']),
]

# Replacements applied to every copied text file. Order matters.
SCRUB = [
    (re.compile(r'[A-Za-z]:[\\/]+Users[\\/]+[^\\/\s"\']+', re.I), '<HOME>'),
    (re.compile(r'/export/ho[m]e/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+'), '<cluster work folder>'),
    (re.compile(r'/(?:home|export/home|n/home\d*|users)/[A-Za-z0-9_.-]+'), '<HOME>'),
    (re.compile(r'~/sq26\b'), '<cluster work folder>'),
    (re.compile(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'), '<EMAIL>'),
    (re.compile(r'id_(?:rsa|ed25519|ecdsa)[A-Za-z0-9_.-]*'), '<SSH_KEY>'),
    (re.compile(r'[A-Za-z]:\\+square_packing\\+venv\\+Scripts\\+python\.exe', re.I), 'python'),
    (re.compile(r'[A-Za-z]:[\\/]+square_packing[\\/]+sq26[\\/]+', re.I), ''),
    (re.compile(r'[A-Za-z]:\\+large_data\\+AlphaOpt\\+sq26\\+', re.I), ''),
    (re.compile(r'\(C:\\Strawberry\\c\\bin\\g\+\+\)'), '(the g++ of Strawberry Perl for Windows)'),
    (re.compile(r'\b[A-Za-z]:[\\/][^\s`\'"),;]*'), '<local path>'),
    (re.compile(r'\bthe Grid\b'), 'the cluster'),
]
# A rule that replaced every word "Grid" was removed on 26 November: it also hit the angle grid and the Lean
# module name Sq26Lean.Checker.Grid.
_GENERIC_PRIVATE = [r for r in SCRUB if r[1] in ('<HOME>', '<SSH_KEY>') or '/export/ho[m]e/' in r[0].pattern]
# Personal, institutional and host names are not written in this published file. They are read, one regular
# expression per line in the form PATTERN<TAB>REPLACEMENT, from scripts/scrub_terms.local.txt, which .gitignore
# keeps out of the repository. Keep that file next to this script when refreshing.
_local = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'scrub_terms.local.txt')
if os.path.exists(_local):
    _terms = []
    for _ln in open(_local, encoding='utf-8'):
        if _ln.strip() and not _ln.startswith('#'):
            _pat, _rep = _ln.rstrip('\n').split('\t')
            # An acronym is matched with its exact case: matched without regard to case, a three-letter
            # acronym also hits identifiers of the same letters in source code.
            _terms.append((re.compile(_pat, 0 if _rep == '<INSTITUTION>' else re.I), _rep))
    SCRUB[:0] = _terms
else:
    _terms = []
    print('warning: scripts/scrub_terms.local.txt not found; personal names are not scrubbed')

# Source code is copied without cosmetic changes: the compiled Lean facts record the hashes of the checker
# sources, and a changed comment changes a hash. Only the rules that remove private strings apply to it
# (personal and host names, home folders, key names); local project paths without a user name stay.
CODE_EXT = {'.lean', '.cpp', '.h', '.hpp', '.c', '.py', '.sh', '.ps1', '.toml'}
SCRUB_CODE = _terms + _GENERIC_PRIVATE


def scrub_text(s, rules=None):
    for pat, rep in (SCRUB if rules is None else rules):
        s = pat.sub(rep, s)
    return s


def write_text(src, out):
    data = open(src, 'rb').read().decode('utf-8', errors='surrogateescape')
    data = data.replace('\r\n', '\n')
    rules = SCRUB_CODE if os.path.splitext(src)[1].lower() in CODE_EXT else SCRUB
    with open(out, 'wb') as g:
        g.write(scrub_text(data, rules).encode('utf-8', errors='surrogateescape'))


def copy_one(f, out, skipped):
    name = os.path.basename(f)
    if not os.path.isfile(f) or NEVER.search(name):
        return 0
    if os.path.getsize(f) > MAXSIZE:
        skipped.append((f, 'larger than 5 MB')); return 0
    os.makedirs(os.path.dirname(out), exist_ok=True)
    if os.path.splitext(name)[1].lower() in TEXT_EXT:
        write_text(f, out)
    else:
        shutil.copyfile(f, out)
    return 1


def copy_manifest(skipped):
    n = 0
    for dst, src, pats in MANIFEST:
        for pat in pats:
            for f in sorted(glob.glob(os.path.join(WS, src, pat))):
                n += copy_one(f, os.path.join(REPO, dst, os.path.basename(f)), skipped)
    return n


def copy_lean(skipped):
    n = 0
    if not os.path.isdir(LEANDIR):
        print('warning: Lean project not found at', LEANDIR); return 0
    for pat in LEAN_TOP:
        for f in sorted(glob.glob(os.path.join(LEANDIR, pat))):
            n += copy_one(f, os.path.join(REPO, 'lean', os.path.basename(f)), skipped)
    for tree in LEAN_TREES:
        for root, dirs, files in os.walk(os.path.join(LEANDIR, tree)):
            dirs[:] = [d for d in dirs if not d.startswith('.') and d not in ('scratch', 'logs', 'obsolete')]
            for fn in sorted(files):
                if fn.endswith(('.lean', '.md')):
                    f = os.path.join(root, fn)
                    n += copy_one(f, os.path.join(REPO, 'lean', os.path.relpath(f, LEANDIR)), skipped)
    for pat in LEAN_TOOLS:
        for f in sorted(glob.glob(os.path.join(LEANDIR, 'tools', pat))):
            n += copy_one(f, os.path.join(REPO, 'lean', 'tools', os.path.basename(f)), skipped)
    for dst, src in LEAN_EXTRA:
        if os.path.isfile(src):
            n += copy_one(src, os.path.join(REPO, dst), skipped)
    return n


# ---------------------------------------------------------------- lean_facts/: how a Lean fact is produced
# The compiled fact modules (about 84 GB) are not released. Released instead: the record tables of the two fact
# productions, the agreed interface with the hashes of the frozen sources, and the generators and job scripts
# that write and compile a fact. Job scripts (job_*.sh) are named here one by one although NEVER excludes them
# elsewhere: they hold the exact commands that produce a fact. They pass through SCRUB_CODE like other code.
# Scripts that only copy from the cluster (sync_*), submit or balance jobs, read status over the network
# (l0_status.py, refresh_c45.py) or name hosts are not copied.
L5FACTS = os.environ.get('SQ26_TREE_FACTS', os.path.join(TOP, 'l5_facts'))
LEAN_L3 = os.environ.get('SQ26_LEAN_L3', os.path.join(TOP, 'lean_L3'))
LEAN_L5D = os.environ.get('SQ26_LEAN_L5D', os.path.join(TOP, 'lean_L5d'))
LEAN_SHARED = os.environ.get('SQ26_LEAN_SHARED', os.path.join(TOP, 'lean_shared'))
LEAN_FACTS = [
    # (destination folder in the repository, source folder, file names or glob patterns)
    ('lean_facts', LEAN_SHARED, ['FinalInterface.md']),
    ('lean_facts/records/exclusion_L3', FACTS, ['STATUS.md', 'facts_master.tsv', 'not_in_ex.txt']),
    ('lean_facts/records/trees_L5', L5FACTS, ['STATUS.md', 'fact_records.tsv', 'tree_facts.tsv', 'trees_used.tsv',
                                              'C_10_12_13_19_trees_of_e2.tsv']),
    ('lean_facts/records/trees_L5/manifest', os.path.join(L5FACTS, 'manifest'), ['*.txt']),
    ('lean_facts/tools/exclusion_L3', LEAN_L3, ['gen_fact.py', 'gen_agg.py', 'build_index.py', 'mk2.sh']),
    ('lean_facts/tools/exclusion_L3', os.path.join(LEAN_L3, 'grid', 'l3_pilot'),
     ['job_prod_v4.sh', 'job_prod_v3.sh', 'regen.py', 'regen_manifest.py', 'mk_l0_list.py', 'mk_l0_tasks.py']),
    ('lean_facts/tools/trees_L5', os.path.join(LEAN_L5D, 'prod'),
     ['job_class.sh', 'job_regen.sh', 'job_gen.sh', 'job_mod.sh', 'job_classmod.sh', 'job_gen_s.sh', 'job_mod_s.sh',
      'job_classmod_s.sh', 'job_gen_t.sh', 'job_mod_t.sh', 'job_classmod_t.sh', 'gen_class_facts.py',
      'gen_class_facts_split.py', 'split_tree.py', 'mk_desc.py', 'mk_stage.py', 'mk_used.py', 'check_hashes.py',
      'check_hashes2.py', 'test_split_gen.py', 'refresh_final.sh']),
    ('lean_facts/tools/trees_L5/split_test', os.path.join(LEAN_L5D, 'prod', 'split_test'), ['RESULT.txt']),
]
LEAN_FACTS_GZ = 50 * 1024 * 1024     # a table above this size is released as a gzip copy


def copy_lean_facts(skipped):
    """Copy the record tables, the interface and the fact generators into lean_facts/ (scrubbed)."""
    n = 0
    for dst, src, pats in LEAN_FACTS:
        if not os.path.isdir(src):
            skipped.append((src, 'folder not found')); continue
        for pat in pats:
            files = sorted(glob.glob(os.path.join(src, pat)))
            if not files:
                skipped.append((os.path.join(src, pat), 'not found'))
            for f in files:
                name = os.path.basename(f)
                if not os.path.isfile(f) or re.search(r'\.(exe|olean|ilean|pyc|log)$', name, re.I):
                    continue
                os.makedirs(os.path.join(REPO, dst), exist_ok=True)
                out = os.path.join(REPO, dst, name)
                if os.path.getsize(f) > LEAN_FACTS_GZ:
                    data = open(f, 'rb').read().decode('utf-8', errors='surrogateescape').replace('\r\n', '\n')
                    rules = SCRUB_CODE if os.path.splitext(name)[1].lower() in CODE_EXT else SCRUB
                    write_gz_if_changed(out + '.gz', scrub_text(data, rules).encode('utf-8', errors='surrogateescape'))
                else:
                    write_text(f, out)
                n += 1
    return n


def sha256_bytes(b):
    return hashlib.sha256(b).hexdigest()


def write_gz_if_changed(out, b):
    """Write b gzipped to out unless out already holds the same bytes (keeps files stable for running tests)."""
    if os.path.exists(out):
        try:
            if gzip.open(out).read() == b:
                return
        except OSError:
            pass
    with gzip.GzipFile(out, 'wb', mtime=0) as g:
        g.write(b)


def write_if_changed(out, b):
    if os.path.exists(out) and open(out, 'rb').read() == b:
        return
    open(out, 'wb').write(b)


def copy_testset():
    """Copy the test certificates with LF line endings, unchanged otherwise; gzip files above 1 MB.
    Certificates are not scrubbed: they hold numbers only, and scrubbing would change their hashes."""
    rows = []
    for dst, src, pats in TESTSET:
        ddir = os.path.join(REPO, dst); os.makedirs(ddir, exist_ok=True)
        for pat in pats:
            for f in sorted(glob.glob(os.path.join(src, pat))):
                b = open(f, 'rb').read().replace(b'\r\n', b'\n')
                name = os.path.basename(f)
                if name.endswith('.cert'):
                    if re.search(rb'[A-Za-z]:\\|Users|@', b):
                        raise SystemExit('unexpected text in certificate ' + f)
                    if len(b) > 1024 * 1024:
                        write_gz_if_changed(os.path.join(ddir, name + '.gz'), b)
                        stored = name + '.gz'
                    else:
                        write_if_changed(os.path.join(ddir, name), b); stored = name
                    rows.append((dst + '/' + stored, name, len(b), sha256_bytes(b)))
                else:
                    write_text(f, os.path.join(ddir, name))
    return rows


def pack_records():
    os.makedirs(os.path.join(REPO, 'records'), exist_ok=True)
    out = []
    chk_rows = []
    for zname, src, pats in RECORDS:
        files = []
        for pat in pats:
            files += [f for f in sorted(glob.glob(os.path.join(WS, src, pat))) if os.path.isfile(f)
                      and not NEVER.search(os.path.basename(f)) and os.path.getsize(f) <= 50 * 1024 * 1024]
        zp = os.path.join(REPO, zname)
        with zipfile.ZipFile(zp, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
            for f in files:
                arc = os.path.relpath(f, os.path.join(WS, src)).replace('\\', '/')
                arc = scrub_text(arc)
                zi = zipfile.ZipInfo(arc, date_time=(2026, 11, 26, 0, 0, 0)); zi.compress_type = zipfile.ZIP_DEFLATED
                raw = open(f, 'rb').read()
                data = scrub_text(raw.decode('utf-8', errors='surrogateescape')).encode('utf-8', errors='surrogateescape')
                z.writestr(zi, data)
                if arc.endswith('.chk'):
                    chk_rows.append((zname, arc, sha256_bytes(data), sha256_bytes(raw), 'yes' if data == raw else 'no'))
        print('%s: %d record files, %d bytes' % (zname, len(files), os.path.getsize(zp)))
        out.append((zname, len(files)))
    # The leaf-domain files (.chk) end with a line that names the path of the certificate. That path is made
    # anonymous in the released copy, so the digest of a released file differs from the digest of the original
    # that recheck/chk_e2_manifest.json lists. This table gives both.
    with open(os.path.join(REPO, 'records', 'chk_released_digests.csv'), 'w', newline='') as g:
        w = csv.writer(g, lineterminator='\n')
        w.writerow(['zip', 'file', 'sha256_released_copy', 'sha256_original', 'identical'])
        w.writerows(chk_rows)
    return out


# ---------------------------------------------------------------- data/: marks and cases
BOARDS = [('1113_200', 'c1_exclusion/cfg_n26rows_1113_200.json', ['c1_exclusion/runs/s565/*.jsonl'], ['e1_checker/out/s565*.jsonl', 'e1_checker/grid_out/out/s565*.jsonl']),
          ('279_50', 'c1_exclusion/cfg_n26rows_279_50.json', ['c1_exclusion/runs/s558/*.jsonl'], ['e1_checker/out/s558*.jsonl', 'e1_checker/grid_out/out/s558*.jsonl']),
          ('28_5', 'c1_exclusion/cfg_n26rows_28_5.json', ['c1_exclusion/runs/s560/*.jsonl', 'c1_exclusion/runs/s560deep/*.jsonl', 'c1_exclusion/runs/s560last/*.jsonl'],
           ['e1_checker/out/s560*.jsonl', 'e1_checker/out/sk_s560last*.jsonl', 'e1_checker/grid_out/out/s560*.jsonl', 'e1_checker/grid_out/c1_s560last/*.jsonl']),
          ('28107_5000', 'c1_exclusion/cfg_n26master_56214_10000.json', ['c4_L0/c1_records/*.jsonl', 'c4_L0/runs/*.jsonl'],
           ['e2_recheck/grid/e1/out/*.jsonl', 'e2_recheck/grid/e2/L0/out/*.jsonl'])]


def jsonl(pats):
    for pat in pats:
        for f in sorted(glob.glob(os.path.join(WS, pat))):
            for ln in open(f, encoding='utf-8', errors='replace'):
                ln = ln.strip()
                if ln.startswith('{'):
                    try:
                        yield json.loads(ln)
                    except ValueError:
                        pass


def producer_fill_28107(first):
    """Producer fields of the board of side 28107/5000 from the records that build_data does not read.

    Returns (firstsrc, alt). firstsrc maps a case to the file of its record among the files `first` that
    build_data reads. alt maps a case to a list of (fields, source, setting), where fields are the six values
    first_record_idx, orbit_size, level, certificate_sha256, first_checker_verdict, splits ('' when the record
    does not give the value). The sources are, in this order:
      - the closed records of agent c5 (c5_competitors/records/closed_c5.jsonl): index, verdict of the checker
        named in the record (field sound_by) and splits; no orbit size; the level of agent c5 is a setting of its
        own engine and grid, written in the column producer_setting from c5_competitors/recheck_manifest.csv and
        not in the column level, which counts the levels of cfg_n26master_56214_10000.json;
      - the job lists of the independent re-check (e2_recheck/grid/e1/lists/mL0_full.json and c4_full.json),
        which copy from the producer records of the c1 sweep and of agent c4 the index, the level, the digest and
        the verdict of the first checker (field c1check); they give no orbit size and no number of splits.
    A row is filled from a source only when the source's digest equals the digest written in the row, so that
    every value of a row describes the same certificate."""
    firstsrc = {}
    for pat in first:
        for f in sorted(glob.glob(os.path.join(WS, pat))):
            rel = os.path.relpath(f, WS).replace('\\', '/')
            for ln in open(f, encoding='utf-8', errors='replace'):
                ln = ln.strip()
                if ln.startswith('{'):
                    try:
                        r = json.loads(ln)
                    except ValueError:
                        continue
                    if 'U' in r and r.get('closed') and r.get('tries'):
                        firstsrc[tuple(r['U'])] = rel
    alt = {}
    setting = {}
    p = os.path.join(WS, 'c5_competitors', 'recheck_manifest.csv')
    if os.path.exists(p):
        for r in csv.DictReader(open(p, newline='')):
            setting[int(r['class_id'])] = '%s, %s' % (r['engine'], r['level'])
    p = os.path.join(WS, 'c5_competitors', 'records', 'closed_c5.jsonl')
    if os.path.exists(p):
        for r in jsonl(['c5_competitors/records/closed_c5.jsonl']):
            if 'U' in r and r.get('closed') and r.get('tries'):
                t = r['tries'][-1]
                m = re.search(r'splits=(\d+)', t.get('checker', '') or '')
                src = 'c5 record, c5_competitors/records/closed_c5.jsonl (verdict of %s)' % r.get('sound_by', 'the checker named in the record')
                alt.setdefault(tuple(r['U']), []).append(((r.get('idx'), '', '', t.get('sha256'), t.get('check'), m.group(1) if m else ''),
                                                          src, setting.get(r.get('idx'), '')))
    for lf, who in (('mL0_full.json', 'c1 sweep'), ('c4_full.json', 'c4')):
        p = os.path.join(WS, 'e2_recheck', 'grid', 'e1', 'lists', lf)
        if os.path.exists(p):
            for r in json.load(open(p)):
                if 'U' in r and r.get('sha256'):
                    src = 'job list of the independent re-check, e2_recheck/grid/e1/lists/%s (copied from the %s records)' % (lf, who)
                    alt.setdefault(tuple(r['U']), []).append(((r.get('idx'), '', r.get('level', ''), r['sha256'], r.get('c1check', ''), ''), src, ''))
    return firstsrc, alt


def build_data():
    ddir = os.path.join(REPO, 'data'); os.makedirs(ddir, exist_ok=True)
    boards = {}
    for name, cfg, first, indep in BOARDS:
        d = json.load(open(os.path.join(WS, cfg)))
        marks = d['marks'] if isinstance(d['marks'], list) else json.loads(d['marks'].replace("'", '"'))
        boards[name] = dict(side=d['L'], rho=d['rho'], n=int(d['n']), marks=marks,
                            symmetries=['identity', 'half turn about the centre of the board'], source=cfg)
        # first producer record: last closed try per case
        firstrec = {}
        for r in jsonl(first):
            if 'U' in r and r.get('closed') and r.get('tries'):
                t = r['tries'][-1]
                firstrec[tuple(r['U'])] = (r.get('idx'), r.get('orbit'), t.get('level'), t.get('sha256'), t.get('check'),
                                           re.search(r'splits=(\d+)', t.get('checker', '') or '') and re.search(r'splits=(\d+)', t['checker']).group(1))
        indeprec = {}
        for r in jsonl(indep):
            if 'U' in r and r.get('verdict', r.get('e1check')) in ('ACCEPT',) and r.get('sha_ok', True):
                indeprec[tuple(r['U'])] = r.get('sha256', '')
        # Expected hashes that the independent re-check compared against, from its job lists. They fill the
        # cases whose producer record is not among the files read above and whose re-check record states only
        # that the hash was equal. Without them 570 cases of the board of side 28107/5000 had no digest.
        expected = {}
        if name == '28107_5000':
            for lf in ('mL0_full.json', 'c4_full.json', 'c5_full.json'):
                p = os.path.join(WS, 'e2_recheck', 'grid', 'e1', 'lists', lf)
                if os.path.exists(p):
                    for r in json.load(open(p)):
                        if r.get('sha256') and 'U' in r:
                            expected.setdefault(tuple(r['U']), (r['sha256'], lf))
        # On the board of side 28107/5000 the records of agents c4 and c5 that build_data reads above do not
        # cover 1,014 cases; producer_fill_28107 fills from the other records what they give, with the source.
        fill = name == '28107_5000'
        if fill:
            firstsrc, alt = producer_fill_28107(first)
        with open(os.path.join(ddir, 'cases_%s.csv' % name), 'w', newline='') as g:
            w = csv.writer(g, lineterminator='\n')
            w.writerow(['u1', 'u2', 'u3', 'u4', 'first_record_idx', 'orbit_size', 'level', 'certificate_sha256',
                        'first_checker_verdict', 'splits', 'independent_check_accepted', 'certificate_sha256_source']
                       + (['first_record_source', 'producer_setting'] if fill else []))
            keys = sorted(set(firstrec) | set(indeprec))
            for k in keys:
                fr = list(firstrec.get(k, ('', '', '', '', '', '')))
                src = 'producer record' if fr[3] else ''
                if not fr[3] and indeprec.get(k):
                    fr[3] = indeprec[k]     # hash from the independent re-check record
                    src = 'independent re-check record'
                if not fr[3] and k in expected:
                    fr[3] = expected[k][0]
                    src = 'job list of the independent re-check (expected hash), ' + expected[k][1]
                extra = []
                if fill:
                    extra = ['producer record, ' + firstsrc[k] if k in firstrec and k in firstsrc else '', '']
                    if k not in firstrec:
                        for vals, asrc, aset in alt.get(k, []):
                            if vals[3] == fr[3]:
                                fr = ['' if v is None else v for v in vals]
                                extra = [asrc, aset]
                                break
                w.writerow(list(k) + fr + ['yes' if k in indeprec else '', src] + extra)
        boards[name]['cases_file'] = 'data/cases_%s.csv' % name
        boards[name]['cases_with_first_record'] = len(firstrec)
        boards[name]['cases_with_independent_accept'] = len(indeprec)
    for p in ('e2_recheck/L0_classes.csv',):
        if os.path.exists(os.path.join(WS, p)):
            write_text(os.path.join(WS, p), os.path.join(ddir, 'cases_28107_5000_status.csv'))
    with open(os.path.join(ddir, 'boards.json'), 'w', newline='\n') as g:
        json.dump(boards, g, indent=1)
    return boards


# ---------------------------------------------------------------- REVIEW_GUIDE.md with repository paths
GUIDE_MAP = [
    ('sq26\\c1_exclusion\\SPEC.md', 'docs/SPEC.md'), ('c1_exclusion\\SPEC.md', 'docs/SPEC.md'), ('SPEC.md', 'docs/SPEC.md'),
    ('sq26\\b2_core_lemma\\LEMMA.md', 'docs/LEMMA.md'), ('LEMMA.md', 'docs/LEMMA.md'),
    ('sq26\\f1_endgame\\LEAF_SPEC.md', 'docs/LEAF_SPEC.md'), ('LEAF_SPEC.md', 'docs/LEAF_SPEC.md'),
    ('sq26\\c1_exclusion\\', 'exclusion/'), ('sq26\\e1_checker\\', 'independent_check/'),
    ('e1_checker\\RESULTS.md', 'independent_check/RESULTS.md'), ('sq26\\e2_recheck\\', 'recheck/'),
    ('sq26\\d1_lemma_review\\', 'lemma/review/'), ('sq26\\d2_leaf_review\\', 'endgame/review/'),
    ('sq26\\h1_open_piece\\', 'open_case/'), ('lean_final\\', 'lean/'), ('lean_final', 'lean/'),
    ('lean_L3b\\work\\tests\\splitset\\', 'tests/certificates/splitset/'),
    ('sq26\\coordinator\\REPORT_2026-11-26.md', 'docs/REPORT_2026-11-26.md'),
    ('Final\\S26.lean', 'lean/Final/S26.lean'), ('Sq26Lean\\Defs.lean', 'lean/Sq26Lean/Defs.lean'),
    ('Defs.lean', 'lean/Sq26Lean/Defs.lean'), ('Sq26Lean\\Framework\\', 'lean/Sq26Lean/Framework/'),
    ('Framework\\Basic.lean', 'lean/Sq26Lean/Framework/Basic.lean'),
    ('LEAN_README.md', 'lean/LEAN_README.md'), ('PIECES_SPEC.md', 'docs/PIECES_SPEC.md'),
    ('sq26\h1_open_piece\PIECES_SPEC.md', 'docs/PIECES_SPEC.md'), ('sq26\coordinator\count_L0_final.py', 'recheck/count_L0_final.py'),
    ('count_L0_final.py', 'recheck/count_L0_final.py'), ('leafcheck.py', 'endgame/leafcheck.py'), ('d2_chk.py', 'endgame/review/d2_chk.py'),
    ('memo_split.cert', 'tests/certificates/splitset/memo_split.cert'), ('checker.py', 'exclusion/checker.py'),
]
GUIDE_EXTRA = """
## Working on this PC

The reviewer reads this repository on the PC where the project runs. Three folders outside the repository are needed only for heavy checks: the built Lean project `D:\\square_packing\\lean_final` (Mathlib built in its `.lake` folder), the compiled exclusion facts `D:\\square_packing\\l0_facts`, and the tree facts `D:\\square_packing\\l5_facts`. The folders under `D:\\square_packing` other than this repository belong to running jobs and must be read only: a reviewer should not write, move or delete anything in them, and should work in a folder of its own. Heavy computation on this PC slows the production of the Lean facts, which is expected to run until about 03:00 on 27 November 2026.

## Plain data for recounting

The mark coordinates, the side and the distance bound of each of the four boards are in `data/boards.json`. The cases of each board, one row per set of four unowned marks with the hash of its certificate and the verdicts of the checkers, are in `data/cases_<board>.csv`; `data/cases_28107_5000_status.csv` gives the state of every case of the board of side 28107/5000 at the time of the refresh. These files allow the count of 27,405 sets and 13,755 cases, and the cover, to be recomputed without any program of the project; `data/recount.py` is a short program that does so with the Python standard library only. The test certificates with their hashes and expected verdicts are listed in `tests/certificates/TABLE.md`.
"""


def build_guide():
    src = os.path.join(WS, 'coordinator', 'REVIEW_GUIDE.md')
    if not os.path.exists(src):
        print('warning: REVIEW_GUIDE.md not found'); return
    text = open(src, encoding='utf-8').read().replace('\r\n', '\n')
    def fix(m):
        s = m.group(1)
        for a, b in GUIDE_MAP:
            if s == a:
                return '`%s`' % b
        for a, b in GUIDE_MAP:
            if a.endswith('\\') and s.startswith(a):
                return '`%s`' % (b + s[len(a):].replace('\\', '/'))
        return m.group(0)
    text = re.sub(r'`([^`\n]+)`', fix, text)
    text = text.replace('| item | workspace location |', '| item | repository location |')
    text = text.replace('the project `lean/`', 'the Lean project in `lean/`')
    text = scrub_text(text)
    text = text.rstrip('\n') + '\n| mark coordinates of the four boards | `data/boards.json` |\n' \
        '| cases of each board with hashes and verdicts | `data/cases_<board>.csv` |\n' \
        '| packed per-case records of every checker | `records/` |\n' \
        '| test certificates, mutants, hashes and expected verdicts | `tests/certificates/TABLE.md` |\n' + GUIDE_EXTRA
    head = ('<!-- Copied by scripts/refresh_from_workspace.py from the coordinator\'s guide; workspace paths are replaced by '
            'repository paths. Counts and times are those of the guide at the time of the refresh. -->\n')
    open(os.path.join(REPO, 'REVIEW_GUIDE.md'), 'w', encoding='utf-8', newline='\n').write(head + text)


def write_testtable(rows):
    exp = {}
    p = os.path.join(REPO, 'tests/certificates/splitset/EXPECTED.txt')
    if os.path.exists(p):
        for ln in open(p):
            w = ln.split()
            if len(w) >= 5 and w[0] == 'EXPECT':
                exp[w[1]] = (w[2], w[4])
    dmg = {}
    p = os.path.join(REPO, 'tests/certificates/mutants/damaged.txt')
    if os.path.exists(p):
        for ln in open(p):
            if '\t' in ln:
                a, b = ln.rstrip('\n').split('\t', 1); dmg[a + '.cert'] = b
    L = ['# Test certificates', '',
         'Written by `scripts/refresh_from_workspace.py`. The SHA-256 is that of the certificate bytes with Unix line endings, '
         'which are the stored bytes (after `gzip -d` for a `.gz` file); `.gitattributes` turns off line-ending conversion. '
         'The expected verdicts of the split test set are those of its `EXPECTED.txt`; the mutants are single changes of the '
         'accepted certificate `base_class_6_8_16_22.cert.gz` of board 1113/200 (case (6,8,16,22)), described in `mutants/damaged.txt`. '
         'Check every file with the configuration of board 1113/200 (`independent_check/cfg/n26rows_1113_200.txt`) and the unowned set in the table. '
         'The column for `checker_fast` gives the verdict it is known to return (split test set: `EXPECTED.txt`, Part 3; mutants: `lean/checker_author_NOTES.md`, Section 7.2); it is not a checker of record for certificates with a split.', '',
         '| file | bytes | SHA-256 | unowned set | correct verdict | checker_fast | what it is |', '|---|---|---|---|---|---|---|']
    for stored, name, n, h in rows:
        if name in exp:
            v, u = exp[name]
            fast = 'ACCEPT (defect)' if (v == 'REJECT' and 'false' in name or name == 'memo_split.cert') else v
            what = 'split test set'
        elif name.startswith('base_'):
            v, u, fast, what = 'ACCEPT', '6,8,16,22', 'ACCEPT', 'accepted certificate of case (6,8,16,22), board 1113/200'
        else:
            # d04 and d05 lower one cut constant by one unit; the engine leaves a margin of about 108 units, so they
            # remain valid (lean/checker_author_NOTES.md, Section 7.2, where all checkers accept them)
            valid = 'valid' in dmg.get(name, '') or name.startswith(('d04_', 'd05_'))
            v, u, what = ('ACCEPT' if valid else 'REJECT'), '6,8,16,22', dmg.get(name, '')
            fast = v + ' (NOTES 7.2)'   # checker_fast, e1check and sqcheck agree on all 25 damaged copies
        L.append('| `%s` | %d | `%s` | %s | %s | %s | %s |' % (stored, n, h, u, v, fast, what))
    open(os.path.join(REPO, 'tests/certificates/TABLE.md'), 'w', newline='\n').write('\n'.join(L) + '\n')


def base_certificate(rows):
    src = os.path.join(WS, 'c1_exclusion', 'certs', 's565', 'class_6_8_16_22.cert.gz')
    if not os.path.exists(src):
        return
    b = gzip.open(src).read().replace(b'\r\n', b'\n')
    out = os.path.join(REPO, 'tests/certificates/mutants/base_class_6_8_16_22.cert.gz')
    write_gz_if_changed(out, b)
    rows.insert(0, ('tests/certificates/mutants/base_class_6_8_16_22.cert.gz', 'base_class_6_8_16_22.cert', len(b), sha256_bytes(b)))


def write_state(recs):
    st = {'refreshed_at': datetime.datetime.now().astimezone().strftime('%Y-%m-%d %H:%M %Z'),
          'note': 'counts read from the workspace at the time of the refresh; they are still moving'}
    p = os.path.join(WS, 'e2_recheck', 'L0_tally.json')
    if os.path.exists(p):
        st['independent_recheck_board_28107_5000'] = json.load(open(p))
    p = os.path.join(FACTS, 'STATUS.md')
    if os.path.exists(p):
        m = re.search(r'(\d+) of (\d+) submitted classes have a compiled fact, and (\d+) classes have a failure', open(p, encoding='utf-8').read())
        if m:
            st['lean_exclusion_facts'] = dict(compiled=int(m.group(1)), submitted=int(m.group(2)), failed=int(m.group(3)), source='FACTS_STATUS.md')
    p = os.path.join(LEANDIR, 'L0Index')
    if os.path.isdir(p):
        st['lean_final_L0Index_chunks'] = len(glob.glob(os.path.join(p, '*.lean')))
    # The status file is rewritten by a running production and can show zeros for a moment. A zero next to a
    # non-empty index is reported as such instead of being published as the count.
    lf = st.get('lean_exclusion_facts')
    if lf and lf.get('submitted') == 0 and st.get('lean_final_L0Index_chunks'):
        lf['warning'] = ('the status file showed zero at the time of the refresh while the index of the final file '
                         'imports chunks of 100 facts; the status file was being rewritten, and this entry is not a count')
    p = os.path.join(TOP, 'l5_facts', 'TreeClass')
    if os.path.isdir(p):
        st['lean_tree_facts_on_this_pc'] = len(glob.glob(os.path.join(p, '*.olean')))
    p = os.path.join(LEANDIR, 'Final', 'S26.lean')
    if os.path.exists(p):
        s = open(p, encoding='utf-8').read()
        m = re.search(r'def treeDone : List Quad :=(.*?)theorem treeDone_run', s, re.S)
        if m:
            st['lean_final_file_tree_cases_done'] = len(re.findall(r'\(\d+, \d+, \d+, \d+\)', m.group(1)))
    st['record_zips'] = {z: n for z, n in recs}
    digests = {}
    for z, n in recs:
        digests[z] = sha256_bytes(open(os.path.join(REPO, z), 'rb').read())
    for f in sorted(glob.glob(os.path.join(REPO, 'data', '*'))):
        digests['data/' + os.path.basename(f)] = sha256_bytes(open(f, 'rb').read())
    st['sha256'] = digests
    open(os.path.join(REPO, 'records', 'STATE_AT_REFRESH.json'), 'w', newline='\n').write(json.dumps(st, indent=1) + '\n')


def run_count():
    """Run the coordinator's count of the final table of board 28107/5000 (read-only) and keep its output."""
    import subprocess
    src = os.path.join(WS, 'coordinator', 'count_L0_final.py')
    if not os.path.exists(src):
        return
    r = subprocess.run([sys.executable, src], capture_output=True, text=True, cwd=os.path.dirname(src))
    stamp = datetime.datetime.now().astimezone().strftime('%Y-%m-%d %H:%M %Z')
    out = '# output of count_L0_final.py, run by the refresh at %s (exit code %d)\n' % (stamp, r.returncode) + r.stdout + r.stderr
    open(os.path.join(REPO, 'recheck', 'count_L0_final_output.txt'), 'w', newline='\n').write(scrub_text(out))


def main():
    skipped = []
    copied = copy_manifest(skipped)
    copied += copy_lean(skipped)
    copied += copy_lean_facts(skipped)
    rows = copy_testset()
    base_certificate(rows)
    write_testtable(rows)
    recs = pack_records()
    boards = build_data()
    build_guide()
    run_count()
    write_state(recs)
    stamp = datetime.datetime.now().astimezone().strftime('%Y-%m-%d %H:%M %Z')
    open(os.path.join(REPO, 'records', 'COPIED_AT.txt'), 'w', newline='\n').write('Files copied from the working folders at %s (local time of the copying machine).\n' % stamp)
    print('copied %d files, %d test certificates at %s' % (copied, len(rows), stamp))
    for b, d in boards.items():
        print('board %s: %d cases with a first record, %d with an independent ACCEPT' % (b, d['cases_with_first_record'], d['cases_with_independent_accept']))
    for f, why in skipped:
        print('skipped %s: %s' % (os.path.relpath(f, TOP), why))


if __name__ == '__main__':
    main()
