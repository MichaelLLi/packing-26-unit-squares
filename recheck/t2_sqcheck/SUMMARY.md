# Lean re-check of the exclusion certificates with splits (helper e2a of agent e2)

State of 16:04 on 26 November 2026. This is an interim state: 423 of 882 certificates are recorded and 459 are not yet recorded.

## Question and answer

The question is whether every exclusion certificate that contains at least one split, on the three finished boards 1113/200, 279/50 and 28/5, is accepted by the Lean checker `sqcheck` as well as by the C++ checker `e1check`, and whether the two checkers report the same USED set. The question arises because the first checker of c1 (`checker_fast`) has a defect that concerns certificates with splits, so that these certificates rested on `e1check` alone.

**Answer so far: yes for the 423 certificates recorded, and no finding.** There are 882 certificates with splits. For 423 of them the check is recorded: each was regenerated with the hash recorded by c1, was accepted by `e1check` and by the Lean checker, and the two USED sets are equal and equal to the complement of the unassigned set. Of the 633 certificates that agent L3 flagged, 423 are recorded. The other 459 certificates are in the LSF array job 3324759 (92 tasks running or pending).

## Setup

**Objects.** A board is the square [0, L]^2. A class is named by its unassigned set U, a set of 4 of the 30 marks. A certificate is a text file for one class: a header and a proof tree of cuts (`C`), splits (`S`) and leaves (`E`). A checker that accepts it prints the USED set, the set of marks that the proof uses as tiles; the cover check needs USED to be the complement of U. A flagged certificate is one for which the record of c1 shows splits > 0 and memo > 0, where memo is the counter of the cache in `checker_fast`; agent L3 named these 633 certificates.

**Which certificates.** I selected every class whose closed record of c1 (the checker line of the last try) has splits > 0. This gives 6 certificates on board 1113/200, 19 on board 279/50 and 857 on board 28/5 (854 closed with the configuration `n26rows_28_5_deep` and 3 with `n26rows_28_5_last`), 882 in total. The same selection made from the records of e1 (splits > 0 in the `e1check` line) gives the same 882 classes with the same split counts and the same levels. The records of c1 have memo > 0 for 6 of the 19 certificates on board 279/50 and for 627 of the 854 on board 28/5, and for none of the others; these are the 633 flagged certificates.

**Procedure for one certificate.** Certificates are not stored. For each class I ran the engine of c1 at the level that c1 recorded, through the copy of `sqlib.py` in `<cluster work folder>/e1/gen`, and joined its proof tree to the exact header (`run_engine`, then `write_bundle`). I computed the SHA-256 of the file with LF line endings and compared it with the hash in the record of c1. Then `<cluster work folder>/e1/e1check` checked the file, given the configuration text file of the board and U, and the Lean checker checked the same file with `--fast`. I parsed both verdict lines and compared the USED sets with each other and with the complement of U. The file was deleted afterwards; it is kept in `<cluster work folder>/e2/t2/keep` only if something is not as expected. The runner is `e2a_run.py` and writes one JSON line per class.

**Lean binary.** The production runs use `sqcheck_pool --fast`. According to `k1_lean_grid/RECIPE.md` and the comment in `pool/pool.c` it differs from `sqcheck` only in the allocator for GMP limbs; I did not verify this. In the test job I ran both `sqcheck --fast` and `sqcheck_pool --fast` on two classes. The Lean checker reads only the certificate; it receives neither the board configuration nor U.

**Where and in which order.** All runs are LSF jobs on the cluster (`-q short -n 1 -M 4G -W 3:00`), array job 3324759 with 166 tasks and at most 12 running. The worklist `work.json` puts the 633 flagged certificates first (tasks 1 to 117), then the other 13 of board 279/50, the other 227 of the deep list of board 28/5, the 3 last classes of board 28/5, and the 6 of board 1113/200 (tasks 118 to 166).

## Findings

**1. Counts per board.** Every recorded certificate passes every test. The table gives the counts; each row below "recorded" should equal the row "recorded".

| | board 1113/200 | board 279/50 | board 28/5 | all |
|---|---|---|---|---|
| certificates with splits | 6 | 19 | 857 | 882 |
| of which flagged by L3 | 0 | 6 | 627 | 633 |
| recorded | 0 | 6 | 417 | 423 |
| flagged and recorded | 0 | 6 | 417 | 423 |
| engine returned EXCLUDED at the recorded level | 0 | 6 | 417 | 423 |
| hash equal to the hash recorded by c1 | 0 | 6 | 417 | 423 |
| accepted by `e1check` | 0 | 6 | 417 | 423 |
| accepted by the Lean checker | 0 | 6 | 417 | 423 |
| USED sets of the two checkers equal | 0 | 6 | 417 | 423 |
| USED equal to the complement of U | 0 | 6 | 417 | 423 |
| tiles read by the Lean checker equal to the complement of U | 0 | 6 | 417 | 423 |
| cuts, splits and leaves counted equally by the two checkers | 0 | 6 | 417 | 423 |
| split count equal to the record of c1 | 0 | 6 | 417 | 423 |
| findings | 0 | 0 | 0 | 0 |

The recorded certificates contain 1,361 splits and 106,003,518 cuts in total. The two checkers count the same numbers of cuts, splits and leaves in every recorded file, which suggests that they read the same proof tree. Thus each recorded certificate has an acceptance by `e1check` and an acceptance by the Lean checker on the same file, with the same USED set.

**2. Control.** The false certificate `memo_split.cert` (board 1113/200, U = 0,1,13,19; a copy of `lean_L3b/work/tests/memo_split.cert`) is rejected by all three programs in the test job 3324714: `sqcheck --fast` and `sqcheck_pool --fast` print `REJECT ... step 58: core cut` with exit code 1, and `e1check` prints `REJECT ... line 151: reason 0 does not hold on the removed piece (tile 0, bin 0)` with exit code 1. It was the only `.cert` file in `e2_recheck/t1` when I copied the controls to the cluster (12:30) and it is still the only one at 16:04 on 26 November 2026, so no analogue for the other split kinds has been tested.

**3. Test of the runner.** In the test job the runner handled class 13740 of board 279/50 (183,484 cuts, 1 split) and class 13035 of board 1113/200 (217,115 cuts, 1 split) with both Lean binaries. Both files have the recorded hash, and `e1check`, `sqcheck` and `sqcheck_pool` accept both with equal USED sets. `sqcheck` needed 437 s and 484 s, `sqcheck_pool` 181 s and 207 s, `e1check` 10 s and 12 s. These two records are in `records/test_t1.jsonl` and are not counted in the table; both classes are also in the production list.

**4. Cost.** The Lean checker is slower on these certificates than the figure in the brief. The brief assumed 28 s per 90,000 cuts for `sqcheck_pool` (0.31 ms per cut). On the 423 recorded certificates I measured 1.80 ms per cut for `sqcheck_pool` and 0.089 ms per cut for `e1check`; with the engine the total is 2.01 ms per cut. One possible explanation is that the two certificates timed for the brief are of a different kind: they were closed at level 0 with the adaptive angle grid and have 19% and 25% overlap cuts (reason 4), whereas the certificates with splits use the uniform grid of 128 bins and have about one half overlap cuts. `e1check` is also slower on the certificates of board 28/5 (about 0.10 ms per cut) than on the two test classes (0.054 ms per cut). Consequently the whole list of 229 million cuts needs about 127 CPU-hours, of which 114 for the Lean checker (about 20 at the rate of the brief), and about 11 hours of wall time with 12 tasks.

**CPU-hours.** The records sum to 59.0 CPU-hours (engine, `e1check` and Lean checker of the 423 recorded certificates). LSF reports 34.3 CPU-hours for all my jobs, including the classes in progress. The test job used 0.4 CPU-hours. The 459 certificates not yet recorded need about 68 further CPU-hours at the measured rate, against a budget of 150.

## Limitations

The state is interim. Nothing is established for the 459 certificates that are not recorded; among them are 210 flagged certificates.

The Lean checker does not compare the header of a certificate with the board, and it does not know U. That a file belongs to the board and the class rests on two other facts: its hash equals the hash recorded by c1, and `e1check` compares the header with the configuration of the board. I verified in addition that the tiles the Lean checker reads from the header are the complement of U.

The production runs use `sqcheck_pool`, not `sqcheck`. The two binaries were compared on two production certificates and on the control only. The engine of c1 is used as a generator and is not examined. I did not open `checker.py`, `checker_fast.cpp`, `coverage.py`, `xcheck.py`, `checker_f1.cpp` or `leafcheck.py`.

The projected cost of the whole list is close to the budget of 150 CPU-hours. The projection uses the average rate of the recorded certificates; the rate of the Lean checker varies between 1.2 and 3.1 ms per cut from one certificate to another. At the average rate the records of the whole list would sum to about 127 CPU-hours. For this reason the runner has a guard since 13:17: before each class it sums the CPU-hours in the records and starts no further class once the sum reaches the number in `<cluster work folder>/e2/t2/cpu_cap_hours.txt` (now 143). If the guard stops the run, the last certificates of the list (not flagged) remain unrecorded until the cap is raised and the tasks are submitted again.

## Next steps

The array job 3324759 (name `e2a`, 166 tasks, slot limit 12) continues on the cluster without supervision. `bash fetch.sh` in this folder fetches the records with one ssh connection, rebuilds `split_certs.csv` and `tally.json`, and prints any finding; `python mksummary.py` then rewrites this file. A task that fails or is killed can be submitted again with `bash <cluster work folder>/e2/t2/submit.sh FIRST-LAST SLOTS` on the login node; the runner skips the classes that are already recorded. The last tasks (118 to 166) hold the certificates that are not flagged; whether they all run depends on the cap of the CPU guard.

## Files

`mkwork.py` (worklist from the records of c1, cross-checked with the records of e1), `work.json`, `e2a_run.py` (runner; `e2a_run_v1.py` is the version without the CPU guard that the tasks started before 13:17 use), `cpu_cap_hours.txt`, `job.sh`, `job_test.sh`, `submit.sh`, `fetch.sh`, `mktable.py`, `mksummary.py`, `records/*.jsonl` (one JSON line per class), `split_certs.csv` (one row per certificate), `tally.json`, `grid_logs/` (LSF logs; the control verdicts are in `test_3324714.out`), `c1_records/` (the records of c1 and the lists of e1 that I used). On the cluster everything is in `<cluster work folder>/e2/t2`.
