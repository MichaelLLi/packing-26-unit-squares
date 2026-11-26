"""Write SUMMARY.md from tally.json (made by mktable.py) and status.txt (made by fetch.sh).  Usage: python mksummary.py

Run it after `bash fetch.sh`; the text states how many certificates are recorded at that moment, so it is valid as
an interim and as a final summary.
"""
import json, os, re, time
HERE = os.path.dirname(os.path.abspath(__file__))
T = json.load(open(os.path.join(HERE, 'tally.json')))
st = open(os.path.join(HERE, 'status.txt')).read() if os.path.exists(os.path.join(HERE, 'status.txt')) else ''
m = re.search(r'LSF cpu_used over (\d+) of my jobs: ([\d.]+) hours', st); lsf_h = float(m.group(2)) if m else None
states = dict((b, int(a)) for a, b in re.findall(r'^\s*(\d+) (RUN|PEND|DONE|EXIT)\s*$', st, re.M))
A = T['all']; B = T['boards']; order = ['1113/200', '279/50', '28/5']
g = lambda d, k: int(d.get(k, 0))
N = g(A, 'with_splits'); run = g(A, 'run'); left = N - run
rec_h = (A.get('cpu_engine', 0) + A.get('cpu_e1', 0) + A.get('cpu_sq_pool', 0) + A.get('cpu_sq_plain', 0)) / 3600
cuts = g(A, 'cuts'); rate_sq = 1000 * A.get('cpu_sq_pool', 0) / cuts if cuts else 0; rate_e1 = 1000 * A.get('cpu_e1', 0) / cuts if cuts else 0
rate_all = 3600e3 * rec_h / cuts if cuts else 0
proj_h = T['remaining_cuts'] * rate_all / 3600e3
allok = (g(A, 'sha_ok') == run and g(A, 'e1_accept') == run and g(A, 'sq_accept') == run and g(A, 'used_equal') == run and g(A, 'used_complement') == run and not T['findings'])
now = time.strftime('%H:%M on %d %B %Y')
running = states.get('RUN', 0) + states.get('PEND', 0)

def row(name, key, fmt='%d'):
    return '| %s | %s | %s |' % (name, ' | '.join(fmt % g(B.get(b, {}), key) for b in order), fmt % g(A, key))

L = []
L.append('# Lean re-check of the exclusion certificates with splits (helper e2a of agent e2)')
L.append('')
L.append('State of %s. %s' % (now, 'All %d certificates are recorded.' % N if left == 0 else 'This is an interim state: %d of %d certificates are recorded and %d are not yet recorded.' % (run, N, left)))
L.append('')
L.append('## Question and answer')
L.append('')
L.append('The question is whether every exclusion certificate that contains at least one split, on the three finished boards 1113/200, 279/50 and 28/5, is accepted by the Lean checker `sqcheck` as well as by the C++ checker `e1check`, and whether the two checkers report the same USED set. The question arises because the first checker of c1 (`checker_fast`) has a defect that concerns certificates with splits, so that these certificates rested on `e1check` alone.')
L.append('')
if allok and left == 0:
    L.append('**Answer: yes for all %d certificates.** Each of the %d certificates was regenerated with the hash recorded by c1, was accepted by `e1check` and by the Lean checker, and the two USED sets are equal and equal to the complement of the unassigned set.' % (N, N))
elif allok:
    L.append('**Answer so far: yes for the %d certificates recorded, and no finding.** There are %d certificates with splits. For %d of them the check is recorded: each was regenerated with the hash recorded by c1, was accepted by `e1check` and by the Lean checker, and the two USED sets are equal and equal to the complement of the unassigned set. Of the 633 certificates that agent L3 flagged, %d are recorded. The other %d certificates are %s.' % (
        run, N, run, g(A, 'flagged_run'), left, 'in the LSF array job 3324759 (%d tasks running or pending)' % running if running else 'not run'))
else:
    L.append('**Answer: there are findings.** Of %d certificates with splits, %d are recorded; %d have the recorded hash, %d are accepted by `e1check`, %d by the Lean checker, and %d have equal USED sets. The findings are listed below.' % (
        N, run, g(A, 'sha_ok'), g(A, 'e1_accept'), g(A, 'sq_accept'), g(A, 'used_equal')))
L.append('')
L.append('## Setup')
L.append('')
L.append('**Objects.** A board is the square [0, L]^2. A class is named by its unassigned set U, a set of 4 of the 30 marks. A certificate is a text file for one class: a header and a proof tree of cuts (`C`), splits (`S`) and leaves (`E`). A checker that accepts it prints the USED set, the set of marks that the proof uses as tiles; the cover check needs USED to be the complement of U. A flagged certificate is one for which the record of c1 shows splits > 0 and memo > 0, where memo is the counter of the cache in `checker_fast`; agent L3 named these 633 certificates.')
L.append('')
L.append('**Which certificates.** I selected every class whose closed record of c1 (the checker line of the last try) has splits > 0. This gives 6 certificates on board 1113/200, 19 on board 279/50 and 857 on board 28/5 (854 closed with the configuration `n26rows_28_5_deep` and 3 with `n26rows_28_5_last`), 882 in total. The same selection made from the records of e1 (splits > 0 in the `e1check` line) gives the same 882 classes with the same split counts and the same levels. The records of c1 have memo > 0 for 6 of the 19 certificates on board 279/50 and for 627 of the 854 on board 28/5, and for none of the others; these are the 633 flagged certificates.')
L.append('')
L.append('**Procedure for one certificate.** Certificates are not stored. For each class I ran the engine of c1 at the level that c1 recorded, through the copy of `sqlib.py` in `<cluster work folder>/e1/gen`, and joined its proof tree to the exact header (`run_engine`, then `write_bundle`). I computed the SHA-256 of the file with LF line endings and compared it with the hash in the record of c1. Then `<cluster work folder>/e1/e1check` checked the file, given the configuration text file of the board and U, and the Lean checker checked the same file with `--fast`. I parsed both verdict lines and compared the USED sets with each other and with the complement of U. The file was deleted afterwards; it is kept in `<cluster work folder>/e2/t2/keep` only if something is not as expected. The runner is `e2a_run.py` and writes one JSON line per class.')
L.append('')
L.append('**Lean binary.** The production runs use `sqcheck_pool --fast`. According to `k1_lean_grid/RECIPE.md` and the comment in `pool/pool.c` it differs from `sqcheck` only in the allocator for GMP limbs; I did not verify this. In the test job I ran both `sqcheck --fast` and `sqcheck_pool --fast` on two classes. The Lean checker reads only the certificate; it receives neither the board configuration nor U.')
L.append('')
L.append('**Where and in which order.** All runs are LSF jobs on the cluster (`-q short -n 1 -M 4G -W 3:00`), array job 3324759 with 166 tasks and at most 12 running. The worklist `work.json` puts the 633 flagged certificates first (tasks 1 to 117), then the other 13 of board 279/50, the other 227 of the deep list of board 28/5, the 3 last classes of board 28/5, and the 6 of board 1113/200 (tasks 118 to 166).')
L.append('')
L.append('## Findings')
L.append('')
L.append('**1. Counts per board.** %s' % ('Every recorded certificate passes every test. ' if allok else 'Not every recorded certificate passes every test. ') + 'The table gives the counts; each row below "recorded" should equal the row "recorded".')
L.append('')
L.append('| | ' + ' | '.join('board ' + b for b in order) + ' | all |')
L.append('|---|---|---|---|---|')
for name, key in [('certificates with splits', 'with_splits'), ('of which flagged by L3', 'flagged'), ('recorded', 'run'), ('flagged and recorded', 'flagged_run'), ('engine returned EXCLUDED at the recorded level', 'engine_excluded'),
                  ('hash equal to the hash recorded by c1', 'sha_ok'), ('accepted by `e1check`', 'e1_accept'), ('accepted by the Lean checker', 'sq_accept'), ('USED sets of the two checkers equal', 'used_equal'),
                  ('USED equal to the complement of U', 'used_complement'), ('tiles read by the Lean checker equal to the complement of U', 'sq_tiles_complement'),
                  ('cuts, splits and leaves counted equally by the two checkers', 'counters_equal'), ('split count equal to the record of c1', 'splits_equal_c1'), ('findings', 'finding')]:
    L.append(row(name, key))
L.append('')
L.append('The recorded certificates contain {:,} splits and {:,} cuts in total. The two checkers count the same numbers of cuts, splits and leaves in every recorded file, which suggests that they read the same proof tree. Thus each recorded certificate has an acceptance by `e1check` and an acceptance by the Lean checker on the same file, with the same USED set.'.format(g(A, 'splits'), cuts))
L.append('')
if T['findings']:
    L.append('**Findings in detail.** The following certificates are kept in `<cluster work folder>/e2/t2/keep`.')
    L.append('')
    for f in T['findings']:
        L.append('- %s idx %d, U = %s: engine %s, hash equal %s, e1check %s, Lean checker %s, USED equal %s.' % (f['tag'], f['idx'], f['U'], f['engine'], f['sha_ok'], f['e1check'], f['sqcheck'], f['used_equal']))
    L.append('')
t1 = os.path.join(os.path.dirname(HERE), 't1')
t1c = sorted(f for f in os.listdir(t1) if f.endswith('.cert')) if os.path.isdir(t1) else []
ctl_note = ('It was the only `.cert` file in `e2_recheck/t1` when I copied the controls to the cluster (12:30) and it is still the only one at %s, so no analogue for the other split kinds has been tested.' % now) if t1c == ['memo_split.cert'] else (
    'When I copied the controls to the cluster (12:30) it was the only `.cert` file in `e2_recheck/t1`. At %s the folder holds %s; the files other than `memo_split.cert` have NOT been put through `sqcheck`.' % (now, ', '.join('`%s`' % f for f in t1c)))
L.append('**2. Control.** The false certificate `memo_split.cert` (board 1113/200, U = 0,1,13,19; a copy of `lean_L3b/work/tests/memo_split.cert`) is rejected by all three programs in the test job 3324714: `sqcheck --fast` and `sqcheck_pool --fast` print `REJECT ... step 58: core cut` with exit code 1, and `e1check` prints `REJECT ... line 151: reason 0 does not hold on the removed piece (tile 0, bin 0)` with exit code 1. ' + ctl_note)
L.append('')
L.append('**3. Test of the runner.** In the test job the runner handled class 13740 of board 279/50 (183,484 cuts, 1 split) and class 13035 of board 1113/200 (217,115 cuts, 1 split) with both Lean binaries. Both files have the recorded hash, and `e1check`, `sqcheck` and `sqcheck_pool` accept both with equal USED sets. `sqcheck` needed 437 s and 484 s, `sqcheck_pool` 181 s and 207 s, `e1check` 10 s and 12 s. These two records are in `records/test_t1.jsonl` and are not counted in the table; both classes are also in the production list.')
L.append('')
L.append('**4. Cost.** The Lean checker is slower on these certificates than the figure in the brief. The brief assumed 28 s per 90,000 cuts for `sqcheck_pool` (0.31 ms per cut). On the %d recorded certificates I measured %.2f ms per cut for `sqcheck_pool` and %.3f ms per cut for `e1check`; with the engine the total is %.2f ms per cut. One possible explanation is that the two certificates timed for the brief are of a different kind: they were closed at level 0 with the adaptive angle grid and have 19%% and 25%% overlap cuts (reason 4), whereas the certificates with splits use the uniform grid of 128 bins and have about one half overlap cuts. `e1check` is also slower on the certificates of board 28/5 (about 0.10 ms per cut) than on the two test classes (0.054 ms per cut). Consequently the whole list of %d million cuts needs about %.0f CPU-hours, of which %.0f for the Lean checker (about 20 at the rate of the brief), and about %.0f hours of wall time with 12 tasks.' % (
    run, rate_sq, rate_e1, rate_all, round(T['total_cuts'] / 1e6), T['total_cuts'] * rate_all / 3600e3, T['total_cuts'] * rate_sq / 3600e3, T['total_cuts'] * rate_all / 3600e3 / 12))
L.append('')
L.append('**CPU-hours.** The records sum to %.1f CPU-hours (engine, `e1check` and Lean checker of the %d recorded certificates). %sThe test job used 0.4 CPU-hours. The %d certificates not yet recorded need about %.0f further CPU-hours at the measured rate, against a budget of 150.' % (
    rec_h, run, ('LSF reports %.1f CPU-hours for all my jobs, including the classes in progress. ' % lsf_h) if lsf_h is not None else '', left, proj_h))
L.append('')
L.append('## Limitations')
L.append('')
if left:
    L.append('The state is interim. Nothing is established for the %d certificates that are not recorded; among them are %d flagged certificates.' % (left, g(A, 'flagged') - g(A, 'flagged_run')))
    L.append('')
L.append('The Lean checker does not compare the header of a certificate with the board, and it does not know U. That a file belongs to the board and the class rests on two other facts: its hash equals the hash recorded by c1, and `e1check` compares the header with the configuration of the board. I verified in addition that the tiles the Lean checker reads from the header are the complement of U.')
L.append('')
L.append('The production runs use `sqcheck_pool`, not `sqcheck`. The two binaries were compared on two production certificates and on the control only. The engine of c1 is used as a generator and is not examined. I did not open `checker.py`, `checker_fast.cpp`, `coverage.py`, `xcheck.py`, `checker_f1.cpp` or `leafcheck.py`.')
L.append('')
L.append('The projected cost of the whole list is close to the budget of 150 CPU-hours. The projection uses the average rate of the recorded certificates; the rate of the Lean checker varies between %.1f and %.1f ms per cut from one certificate to another. At the average rate the records of the whole list would sum to about %.0f CPU-hours%s. For this reason the runner has a guard since 13:17: before each class it sums the CPU-hours in the records and starts no further class once the sum reaches the number in `<cluster work folder>/e2/t2/cpu_cap_hours.txt` (now 143). If the guard stops the run, the last certificates of the list (not flagged) remain unrecorded until the cap is raised and the tasks are submitted again.' % (T.get('lean_ms_per_cut_min') or 0, T.get('lean_ms_per_cut_max') or 0, rec_h + proj_h, (', which is above the cap of 143 set in the guard described next; at this rate the guard stops the run before the end of the list, and the certificates that would be left out are the last in the order of the worklist (the end of the unflagged part of the deep list of board 28/5, the 3 last classes of board 28/5 and the 6 certificates of board 1113/200)' if (left and rec_h + proj_h > 143) else '')))
L.append('')
L.append('## Next steps')
L.append('')
if left:
    L.append('The array job 3324759 (name `e2a`, 166 tasks, slot limit 12) continues on the cluster without supervision. `bash fetch.sh` in this folder fetches the records with one ssh connection, rebuilds `split_certs.csv` and `tally.json`, and prints any finding; `python mksummary.py` then rewrites this file. A task that fails or is killed can be submitted again with `bash <cluster work folder>/e2/t2/submit.sh FIRST-LAST SLOTS` on the login node; the runner skips the classes that are already recorded. The last tasks (118 to 166) hold the certificates that are not flagged; whether they all run depends on the cap of the CPU guard.')
else:
    L.append('No step is open for this task. If analogues of the control for the other split kinds are constructed, they can be put through `sqcheck` with `job_test.sh` (it checks every file in `<cluster work folder>/e2/t2/ctl`).')
L.append('')
L.append('## Files')
L.append('')
L.append('`mkwork.py` (worklist from the records of c1, cross-checked with the records of e1), `work.json`, `e2a_run.py` (runner; `e2a_run_v1.py` is the version without the CPU guard that the tasks started before 13:17 use), `cpu_cap_hours.txt`, `job.sh`, `job_test.sh`, `submit.sh`, `fetch.sh`, `mktable.py`, `mksummary.py`, `records/*.jsonl` (one JSON line per class), `split_certs.csv` (one row per certificate), `tally.json`, `grid_logs/` (LSF logs; the control verdicts are in `test_3324714.out`), `c1_records/` (the records of c1 and the lists of e1 that I used). On the cluster everything is in `<cluster work folder>/e2/t2`.')
open(os.path.join(HERE, 'SUMMARY.md'), 'w', newline='\n').write('\n'.join(L) + '\n')
print('written; recorded', run, 'of', N, '; all ok:', allok, '; projected further CPU-hours', round(proj_h, 1))
