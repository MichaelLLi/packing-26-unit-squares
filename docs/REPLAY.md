# Replay of each claim and its cost

This note gives one replay command per claim, the cost of a complete replay, and the policy for certificates. The sections marked 11 December 2026 were added in answer to the review of the Squares Project tracker of 2 December 2026 (`docs/RESPONSE_TRACKER_REVIEW_2026-12-02.md`).

## Certificates are regenerated, not shipped, except the stored trees of agent h1

The exclusion certificates and the trees of agents f1 and f2 are not stored in this repository. The engine is deterministic: running it at the recorded level regenerates the certificate of a case, and the replay compares the SHA-256 of the regenerated file (with Unix line endings) with the hash in the records before a checker reads it. Soundness does not depend on this comparison, because any accepted certificate proves its case; reproducibility does. Shipping the certificates would take about 50 GB per board (`README.md` of 26 November 09:46 and `REVIEW_GUIDE.md`); the tracker's re-review of 11 December 2026, which regenerated all certificates of board 1113/200 (section "Cost of one replay of a lower board"), counts 50,043,756,363 bytes for that board. The hashes are in `data/cases_<board>.csv` and in the packed records under `records/`.

The trees of agent h1 are the exception, because every check of them read the stored files. On 11 and 12 December 2026 I regenerated 13 of them from a fresh clone, all with the stored SHA-256 (section "Regeneration of 13 trees of agent h1" below); the other 164 have not been regenerated. The 177 stored files that eight cases of the side argument use are published as assets of the release `h1-trees-2026-12-11` of this repository (section "The stored trees of agent h1" below).

## Commands and cost

Two measures of cost occur below. Hours of summed wall time are the sum, over the processes of a run, of the wall-clock time of each single-threaded process, as the records of this project time them (paragraph after the table). CPU-hours are measured processor time.

| claim | command | cost of a complete replay |
|---|---|---|
| s(26) > 1113/200 | `scripts/reproduce_board.sh s565 --threads 8` | 37.1 hours of summed wall time for the first pipeline; 28.0 in the independent records; 8.7 CPU-hours for the independent pipeline, measured by the tracker |
| s(26) > 279/50 | `scripts/reproduce_board.sh s558 --threads 8` | 45.6 and 29.7 hours of summed wall time |
| s(26) > 28/5 | `scripts/reproduce_board.sh s560 --threads 8` | 111.8 and 69.1 hours of summed wall time |
| s(26) = (7 + 3 sqrt(2))/2 | `python scripts/reproduce_exact_value.py --all --bin DIR --jobs 8 --f1-dir "$PWD/endgame" --f2-dir "$PWD/trees_f2" --h1-dir "$PWD/open_case" --certs "$PWD/h1_certs"` | about 82 hours of summed wall time for the board of side 28107/5000, summed from the re-check's records (section below); for the Lean facts, 1,470.5 hours of summed wall time for the exclusion facts (`lean/FACTS_STATUS.md`) and 833.4 CPU-hours for the 445 tree-fact modules (`lean_facts/records/trees_L5/fact_records.tsv`) |

The costs of the three lower boards are sums of the engine and checker times in the record zips (`records/first_checker_<board>.zip` and `records/independent_checker_<board>.zip`), which I computed on 26 November at 15:22. These times are wall-clock times of single-threaded processes, not CPU times. The first pipeline records the engine's own wall time and the wall time of each `checker_fast` batch divided by the number of certificates in it (`exclusion/prove.py`, fields `etime` and `ctime`). The independent pipeline records the wall time of the engine call and of each `e1check` batch divided by its size, both measured with Python's `time.time()` (`independent_check/e1_run.py`, the same fields). The processes often ran several at a time beside other work, and the records hold no CPU time. Their sum was labelled CPU-hours here before 12 December 2026. The same holds for every cost below that is summed from the records of this project, including the 82 hours of the exact value and the 1,470.5 hours of the exclusion facts (`docs/LEAN_FACTS.md`, addendum of 12 December 2026); the CPU-hours of the tree facts and of the tracker's replay are measured CPU time. The independent records repeat some cases that ran on two machines, so their sums overstate a single replay; the section "Cost of one replay of a lower board" gives the cost of one record per case. On Windows the same scripts are `scripts\reproduce_board.ps1`. The scripts were tested on five cases of board 1113/200 on 26 November (`STATUS.md`) and on a sample of 20 cases of the same board on 11 December (below).

The Lean facts are rebuilt by the steps of `docs/LEAN_FACTS.md`. A build from a fresh clone also needs three steps that its addendum of 12 December 2026 gives: the shared libraries of the checker are built with the Lake facet `:shared` (`lake build SqCheck:shared SqCli:shared SqClass:shared`, and `SqCheck:shared SqTreeCli:shared SqClassTree:shared` for the tree facts), since `lake build SqClass` does not build `libl3facts_SqClass.so`; the modules of the trees checked in pieces need the arguments of `split_tree.py` and `bundle_tree.py` given there, including `bundle_tree.py` with no bundle for `C_7_14_15_16_g0_p3`; and Lake needs git 1.8.5 or later.

### Cost of one replay of a lower board (11 December 2026)

`scripts/reproduce_board.sh` runs two pipelines on every case, and only the first of them climbs a ladder of attempts. The first pipeline (`exclusion/prove.py` with `checker_fast`) tries the levels of the board's configuration in increasing order until one closes the case, as the production did, and then runs the further configurations of the board on the cases still open. The independent pipeline (`independent_check/mklist.py` and `e1_run.py` with `e1check`) runs the engine once per case, at the level at which the case closed in the records, and checks that one certificate. On board 1113/200 the records of the first pipeline close 13,709 of the 13,755 cases at level 0 on the first attempt, 40 at level 1 and 6 at level 2, so the ladder adds little there.

The cost of one replay of each lower board, in hours of summed wall time, from the records with one accepted record per case, is the following. The independent records hold more than one accepted record for many cases, because some cases ran on two machines; the table takes the first accepted record of each case, and taking another changes the sum by at most 0.6 hours. The sum of all independent records of board 28/5 is 69.1 hours when recomputed on 11 December from `records/independent_checker_s560.zip`; the figure of 69.6 given here before was computed on 26 November, and I did not find which records made the difference.

| board | independent pipeline, one accepted record per case (engine + checker) | first pipeline, all recorded attempts | sum of all independent records |
|---|---|---|---|
| 1113/200 | 15.1 (3.3 + 11.8) | 37.1 | 28.0 |
| 279/50 | 14.9 (3.4 + 11.4) | 45.6 | 29.7 |
| 28/5 | 39.1 (13.7 + 25.4) | 111.8 | 69.1 |

A complete run of `scripts/reproduce_board.sh` on one board therefore costs the sum of the first two columns by the records, for example 52 hours of summed wall time for board 1113/200 (37.1 + 15.1). A reader who wants only the independent check can run `scripts/reproduce_board.sh s565 --only-independent`, which costs the first column.

I measured both pipelines on a seeded sample of 20 of the 13,755 cases of board 1113/200 (`random.Random(1114)`), with 3 processes, on 11 December 2026, on the Windows PC of the project, from a fresh clone of commit 23f8aac with `engine`, `checker_fast` and `e1check` compiled from this repository by g++ 13.2.0 (`-O2 -std=c++17 -static`). All 20 cases closed in the first pipeline at their recorded level, and in the independent pipeline all 20 certificates were regenerated with the recorded SHA-256 and accepted by `e1check`. The first pipeline took 336 seconds of summed wall time against 194 in the records of these cases, and the independent pipeline took 137 seconds against 73, measured as the records measure them (the pipelines' fields `etime` and `ctime`). The sample thus ran 1.7 and 1.9 times slower than the records. The load of the PC was between 65 and 85 percent during the run, most of it from other work, which may explain part of the difference; the test of five cases on 26 November measured 12.7 and 7.0 seconds per case in the same measure, against 16.8 and 6.9 now. The sampled cases all closed at level 0, so the sample does not test the ladder. By these ratios one replay of board 1113/200 on this PC would take about 28 hours of summed wall time for the independent pipeline and about 64 for the first.

An outside measurement gives the CPU time of one complete replay of the independent pipeline on board 1113/200. The re-review of the Squares Project tracker of 11 December 2026 (file `reviews/review-2026-12-11-li-1114-response.md` of the repository jlevy/squares) regenerated all 13,755 certificates of the board with this repository's `engine_v1` at the level of each case's record (level 0, 1 and 2 for 13,709, 40 and 6 cases), compared their SHA-256 with the case table and checked them with this repository's `e1check`. Its tally reads `BOARD_COMPLETE orbits=13755 counted=13755 digest_equal=13755 digest_differs=0 rejects=0 twice=0 missing=0`, with five of the cases taken from a second pass (its amendment 3). It reports 8.7 CPU-hours, as user plus system seconds of the child processes: 1.94 for the engine, 6.74 for `e1check` and 8.67 for both. The main run used three cores of a host with four, from 17:06Z to 20:16Z. The records of this project give 15.1 hours of summed wall time for the same work.

The commands that are cheap and need no build of the Lean project are the following.

- `python data/recount.py` recounts the sets, the cases and the cover from the plain data in seconds.
- `python tests/negative_control.py --sqcheck <built sqcheck>` runs the checkers of record on one accepted certificate, one accepted variant and six false certificates (four single-change mutants and two false certificates with a split); its measured output is `tests/negative_control_output.txt`.
- `python tests/private_strings.py` counts private strings in the tree and the history.
- `python tests/board_marks_distinct.py` checks that the four board files that `e1check` reads have 30 pairwise distinct marks equal to `data/boards.json`; its output is `tests/board_marks_distinct_output.txt`.

## The replay of the board of side 28107/5000

The command `scripts/reproduce_exact_value.py` replays the cases of the board of side 28107/5000, which carries the lower half of the exact value, by the procedure of the independent re-check (agent e2). It takes a list of cases, a seeded sample (`--sample N --seed S`, with `--max-checker-seconds` to keep to cheap cases and `--per-stream K` to draw K cases of every producer stream first), or `--all`. It ends with a verdict line, the counts of cases replayed, accepted, with equal digest, failed and skipped, the wall time, and a JSON summary. It uses the Python standard library and calls the binaries in `--bin`; only the leaf verifier of the trees (`endgame/review/d2_chk.py`, the leaf reviewer's code) needs the package python-flint.

For an excluded case (13,704 cases), the script regenerates the certificate with the engine, level and grid of the record whose digest is the one in `data/cases_28107_5000.csv`, compares the SHA-256 of the file with Unix line endings with that digest, runs `e1check` with the board file `independent_check/cfg/n26master_56214_10000.txt` and the unowned set, and requires ACCEPT and marks used that are disjoint from the unowned set. The record of each case is in `recheck/exact_value_tasks.csv`, which `--make-tables WORKSPACE` builds from the re-check's job lists (`mL0_full.json`, `c4_full.json`, `c5_full.json`), the c5 manifest `exclusion_L0/c5/recheck_manifest.csv` and the accepted re-check records, which also give the recorded engine and checker seconds of each case. Streams c1, c4 and c5list run the engine through `exclusion/sqlib.py` exactly as `independent_check/e1_run.py` does; stream c5manifest writes the engine input from the manifest row exactly as the re-check's `e2c5_run.py` does.

For a case of the side argument (51 classes), the script replays every tree of the class listed in `recheck/trees_e1check2.csv`, with the options in `recheck/exact_value_tree_tasks.csv`. Trees of agents f1 and f2 are regenerated with `independent_check/gen_f1.py`, which calls the producer's engine and header code from the producer's folder (`--f1-dir`, `--f2-dir`; the folders `endgame/` and `trees_f2/` of this repository, section "Folders and problem files of the trees" below) and then `e1check2 --leaf`. The options are those of the re-check's task list: for f1 the list that ran on the cluster (122 trees) and the list that the re-check's own `independent_check/mk_f1_tasks.py` writes from f1's command files (373 trees); for f2 the arguments recorded in f2's run records. Trees of agent h1 exist only as stored files of several GB (published as release assets, section "The stored trees of agent h1" below); the script reads them from `--certs`, compares the whole-file SHA-256, and runs `e1check2 --leaf`. For every tree the leaf verifier must verify every containment leaf of the leaf-domain file that `e1check2` wrote. The cover of the class is then computed from the headers of the accepted certificates. Angle ranges (lines `RBINS`) follow the rule of the re-check's `cover_bins.py`. Half-plane restrictions (lines `RHALF i A B C`) follow the model of `independent_check/cover_split.py`: a line and the line with the opposite signs are the two closed sides of one line in the plane, and a region of the cover test has one side for every such line. A class with a tree whose stored file is absent is reported as not replayed, by name.

The folder given as `--h1-dir` must hold, in its subfolder `specs/`, the problem files of agent h1 from both of h1's folders, `forced/specs` and `specs`. h1's folder `forced` alone lacks the four problem files `c10_12_13_19_r1`, `_r2`, `_x3` and `_z3`, which 25 trees of class (10,12,13,19) need. Since 11 December 2026 the folder `open_case/specs/` of this repository holds all 19 problem files of h1, so `open_case/` serves as `--h1-dir`.

For 550 of the 807 trees the task table carries the option `--maxtime 3000`, a limit of 3,000 seconds of wall-clock time for the tree engine. A tree that exceeds the limit is reported as FAILED with the note "engine did not close". This happened once in the replay of 27 November: tree `c10_12_13_19_family_ext_n6_sel0_2_w02_a0_r03_3` reached the limit on the checking PC while the PC ran more processes than it has cores, and the same tree was regenerated with the recorded digest on the cluster. A tree that reaches the limit is to be rerun on a machine with free cores.

### Folders and problem files of the trees (11 December 2026)

The trees of agents f1 and f2 regenerate from this repository. A tree needs the producer's driver scripts, its engine and its problem file (`specs/<name>.json`: the board, the marks, the angle grid and the pattern of the case), and since 11 December 2026 all of them are in the folders below, which serve as the three folder options of `scripts/reproduce_exact_value.py`.

| option | folder | contents used by the replay |
|---|---|---|
| `--f1-dir` | `endgame/` | f1's `run_rounds.py`, `run_hyp.py`, `certify.py`, `f1lib.py`, `make_spec.py`, `run_all_hyp.py`, the engine source `engine_f1.cpp`, and `specs/` with f1's 39 problem files |
| `--f2-dir` | `trees_f2/` | f2's `run_rounds.py`, `run_hyp.py`, `certify.py`, `f1lib.py`, `make_spec.py`, and `specs/` with f2's 25 problem files |
| `--h1-dir` | `open_case/` | `specs/` with h1's 19 problem files, for the leaf verifier of h1's trees |

The script runs the drivers of f1 and f2 with their folder as the working folder, so the folders are given as absolute paths, as in the command at the top of this note (run from the repository's root folder). The drivers call the engine binary `engine_f1` (`engine_f1.exe` on Windows) in their own folder, so it is compiled into both folders before a replay, from the one source that f1 and f2 used:

```
g++ -O2 -std=c++17 -o endgame/engine_f1 endgame/engine_f1.cpp
g++ -O2 -std=c++17 -o trees_f2/engine_f1 endgame/engine_f1.cpp
```

f2 ran f1's engine, and `endgame/engine_f1.cpp` and `open_case/engine_f1.cpp` are byte for byte equal to the source in f1's folder (apart from its Windows line endings). f1's `run_rounds.py` and `run_hyp.py` are byte for byte equal to f2's in `trees_f2/` and were added to `endgame/` so that it serves as `--f1-dir`; `certify.py` differs between f1 and f2, and each folder keeps its producer's. The 83 problem files take 3,286,869 bytes, and each is byte for byte the copy on the checking PC that the replays of 26 and 27 November read.

**The base grid.** Every problem file with 270 angle bins (76 of the 83) has the grid `build_grid(0.035, 6, 0.10, 0.005833)` of `endgame/make_spec.py`. f1's driver `endgame/run_all_hyp.py` writes the problem file of a case with the call

```
python make_spec.py <u1,u2,u3,u4> family_ext specs/c<u1>_<u2>_<u3>_<u4>_family_ext_n6.json --nwin 6 --band 0.10 --coarse 0.005833
```

where the last value is `'%.6f' % (0.035 / 6)`; the call `build_grid(0.035, 6, 0.10, (0.035 - 1e-6) / 6)` gives the same grid. The problem files of h1 for the patterns of a case (`c<case>_h1<letter>_n6.json`) were written by `open_case/forced/mk_forced_spec.py`, which copies the grid of f1's problem file of case (10,12,13,19).

**The refined grids.** Seven problem files of h1 refine the base grid by cutting bins into parts of equal width in t = tan(theta/2), with exact fractions, so that the parts of a bin cover it exactly. Each records its rule in its field `refined`, and on 11 December 2026 I checked that the rule applied to the base grid gives the grid of the file exactly, for all seven. A rule `lo-hi:f` cuts each of the bins lo to hi of the base grid into f bins; M = m with bins lo to hi cuts each of those bins into m.

| problem file (`open_case/specs/`) | bins | rule recorded in the field `refined` | script |
|---|---|---|---|
| `c10_12_13_19_r1.json` | 270 | M = 1, bins 92 to 107 (no bin is cut) | `open_case/mk_spec_refined.py` |
| `c10_12_13_19_r2.json` | 286 | M = 2, bins 92 to 107 | `open_case/mk_spec_refined.py` |
| `c10_12_13_19_z3.json` | 346 | `91-114:3,0-6:3,263-269:3` | `open_case/mk_spec_bands.py` |
| `c10_12_13_19_x3.json` | 482 | `91-108:3,0-6:3,263-269:3,201-236:3,154-191:3` | `open_case/mk_spec_bands.py` |
| `c10_12_13_19_x4.json` | 542 | the rule of x3 and `120-149:3` | `open_case/mk_spec_bands.py` |
| `c5_13_14_22_h1A_bw.json` | 522 | `0-20:3,64-105:3,164-205:3,249-269:3` | `open_case/forced/mk_banded.py` |
| `c7_15_16_19_h1A_by.json` | 526 | `0-20:3,140-225:3,249-269:3` | `open_case/forced/mk_banded.py` |

`mk_spec_refined.py` and `mk_spec_bands.py` read f1's problem file `specs/c10_12_13_19_family_ext_n6.json` from the folder they run in, which is `endgame/specs/` in this repository; `mk_forced_spec.py` reads the same file from `open_case/specs/` and h1's pattern files `patterns_<case>.json`, which are not in this repository. The replay needs none of these scripts, because it reads the problem files themselves.

### Replay of three cases from a fresh clone (11 December 2026)

I replayed one case of the side argument of each producer of trees from a fresh clone of commit `3a926a9`, which adds the folders above, with the repository's folders only: case (5,8,11,17) of agent f1, case (10,14,16,18) of agent f2 and case (10,13,16,19) of agent h1. The run was on the Windows 10 PC of the project with 3 processes. The binaries of `--bin` were compiled from the clone into a scratch folder, and `engine_f1` into the clone's `endgame/` and `trees_f2/`, by g++ 13.2.0 with `-O2 -std=c++17 -static`; on Windows the option `-static` keeps the binaries from needing the MinGW runtime libraries on the path. The folders `endgame/`, `trees_f2/` and `open_case/` of the clone were `--f1-dir`, `--f2-dir` and `--h1-dir`, and `--certs` was the folder of the 177 stored files of h1 from which the release assets were packed, whose digests are those of `records/h1_tree_certificates_SHA256SUMS.txt`.

All three cases passed. The 8 trees of f1 and the 8 trees of f2 were regenerated with the recorded SHA-256, the 18 trees of h1 had the recorded SHA-256, `e1check2` accepted all 34, the leaf verifier verified all 82 containment leaves (39, 12 and 31), and the cover holds for each case (1, 1 and 9 regions). The run took 1,121 seconds of wall-clock time, and the sum over the trees was 531 seconds of engine time and 2,597 seconds of checker time. After the run the clone had no changed file apart from the two compiled engines. The summary is `tests/replay_fresh_clone_2026-12-11.json`.

### The stored trees of agent h1 (11 December 2026)

The 177 stored tree certificates of agent h1 (8,494,243,939 bytes) are published as assets of the release `h1-trees-2026-12-11` of this repository. They hold the 210 trees of h1 that eight cases of the side argument use: all trees of (5,13,14,22), (7,10,16,19), (7,14,15,16), (7,15,16,19), (10,13,14,16), (10,13,16,19) and (13,14,15,16), which rest on h1's trees alone, and 32 of the 109 trees of (10,12,13,19). The assets are two tar archives compressed with xz (1,369,004,892 bytes together), each of which unpacks to the folder `h1_certs/`, and the digest list, whose lines read `<SHA-256> *<name>.cert`:

| asset | bytes | files | SHA-256 |
|---|---|---|---|
| `h1_tree_certificates_part1.tar.xz` | 692,791,500 | 89 | `a593f7692f4571f2870807cebf1629b5df0b67889fa2aff85e782dcd34f7e329` |
| `h1_tree_certificates_part2.tar.xz` | 676,213,392 | 88 | `f376b9f503fde6c5ae78f76a0a059aa827c549c5c27213816fdd1f643ebc78ab` |
| `h1_tree_certificates_SHA256SUMS.txt` | 17,440 | list of the 177 files | `a955129a09015cdfd1aacbb07ed1ccbf3ef0453ca0d8d4c7485afe9054ae488e` |

The digest list is also `records/h1_tree_certificates_SHA256SUMS.txt`, and its 177 digests equal those of `recheck/trees_e1check2.csv` and `recheck/exact_value_tree_tasks.csv`. On 11 December 2026 the two archives were unpacked into an empty folder, and the 177 files had the digests of the list. To download the files, unpack them, check them and replay one case from the repository's root folder:

```
R=https://github.com/MichaelLLi/packing-26-unit-squares/releases/download/h1-trees-2026-12-11
curl -LO $R/h1_tree_certificates_part1.tar.xz
curl -LO $R/h1_tree_certificates_part2.tar.xz
tar -xJf h1_tree_certificates_part1.tar.xz
tar -xJf h1_tree_certificates_part2.tar.xz
(cd h1_certs && sha256sum -c ../records/h1_tree_certificates_SHA256SUMS.txt)
python scripts/reproduce_exact_value.py 10-13-16-19 --bin DIR --h1-dir "$PWD/open_case" --certs "$PWD/h1_certs"
```

The archives do not include the 11 stored files of h1 for the cases (7,14,16,21) and (8,13,15,16) (252,576,835 bytes by the records). Those two cases are excluded by certificates of agent c5 and are not among the 51 cases of the side argument, so no claim rests on these files.

### Regeneration of 13 trees of agent h1 (12 December 2026)

On 11 and 12 December 2026 I regenerated 13 of the 177 published files of h1 on the Windows 10 PC of the project, from a fresh clone at the tag `h1-trees-2026-12-11`, with h1's drivers and the options of h1's run records. All 13 have the SHA-256 of `records/h1_tree_certificates_SHA256SUMS.txt` and are byte for byte equal to the stored files; `e1check2` and `checker_f1` accepted all 13, and `leafcheck.py` verified all 55 of their containment leaves. The first eight are the smallest stored file of each of the eight cases that rest on h1's trees; the other five are the four files that have no run record in the repository, whose options were inferred from their name and header before the run, and `b092_m1_na`, one of the eight files whose run used the engine key `NOANG`.

| file | case | bytes | nodes |
|---|---|---|---|
| `c10_13_14_16_h1B_n6_sel0_2_pB2.cert` | (10,13,14,16) | 19,130,674 | 1 |
| `c10_13_16_19_h1A_n6_sel0_2_pA.cert` | (10,13,16,19) | 19,264,644 | 1 |
| `c13_14_15_16_h1B_n6_sel0_2_pB2.cert` | (13,14,15,16) | 19,324,104 | 1 |
| `c5_13_14_22_h1A_n6_sel3_2_qHLH.cert` | (5,13,14,22) | 19,385,199 | 3 |
| `c7_10_16_19_h1A_n6_sel1_1.cert` | (7,10,16,19) | 22,336,802 | 7 |
| `c7_15_16_19_h1A_n6_sel1_1.cert` | (7,15,16,19) | 23,363,733 | 7 |
| `z3_108_113.cert` | (10,12,13,19) | 27,054,584 | 3 |
| `c7_14_15_16_h1A_n6_sel0_2.cert` | (7,14,15,16) | 44,523,670 | 15 |
| `c10_13_16_19_h1B_n6_sel0_1_pB.cert` | (10,13,16,19) | 32,266,961 | 21 |
| `c7_15_16_19_h1A_n6_sel1_2_qHHH.cert` | (7,15,16,19) | 56,121,088 | 147 |
| `c7_15_16_19_h1A_n6_sel1_2_qHHL.cert` | (7,15,16,19) | 65,065,216 | 163 |
| `c7_15_16_19_h1A_n6_sel1_2_qHLH.cert` | (7,15,16,19) | 59,250,797 | 159 |
| `b092_m1_na.cert` | (10,12,13,19) | 39,437,211 | 119 |

The other 164 files have not been regenerated. `open_case/h1_options.csv` gives the driver, engine and options of all 177 files, built by `scripts/make_h1_options.py` from h1's run records in `records/trees_L0.zip`, and `open_case/REGENERATE_H1.md` describes how to regenerate a file and what the run showed. The record of the run, with its commands, one row per run and its scripts, is `records/h1_regeneration_2026-12-11/`; the regenerated files are not stored again, because they equal the release assets. The 13 runs took 3.70 CPU-hours, measured as the processor time of all processes of each run, with both checkers.

### Engine and level families

Four engines and three level families occur on this board, by the record of each case.

| stream | cases | engine | levels and grids |
|---|---|---|---|
| c1 sweep (`mL0_full.json`) | 12,782 | `engine` (source `exclusion/engine.cpp`, equal to `engine_v1.cpp` apart from line endings) | level 0 (adaptive grid 128, 10, 4) for 10,378 cases and level 1 (uniform grid 128) for 2,404 of the configuration `exclusion/cfg_n26master_56214_10000.json`, one node |
| c4 (`c4_full.json`) | 478 | `engine_v1` | level 0 (uniform grid 270, one node) for 361 cases or level 1 (uniform grid 270, 40 nodes) for 117 of `exclusion_L0/c4/cfg_c4_L0.json` |
| c5 manifest | 444 | `engine_c5v3` (398 cases), `engine_c5v1` (41), `engine_v1` (5) | grid files of `exclusion_L0/c5/grids/` named in the manifest row: u128, u270, b1, b3 and refined grids `class_<id>_K<k>.txt`, with the node limit, probing and sweep options of the row |

The 444 cases of the c5 manifest include ten cases that the status table assigns to c4 and six that it assigns to c1: for these sixteen the case table carries the digest of the c5 certificate (`docs/REVIEW_ASTRA_RESPONSE.md`). The five cases of `c5_full.json` are replayed through the manifest, because the re-check accepted them there. `engine_v2` is named by no record of this board.

### Measured test

I ran the script on the PC of the project on 26 November between 18:28 and 18:38 with five processes, using the Windows builds that already exist in the agents' folders. The output is `tests/replay_sample_output.txt`, and the JSON summaries are `tests/replay_sample_summary.json` and `tests/replay_sample_summary_2.json`.

The seeded sample (`--sample 36 --seed 26 --per-stream 3 --max-checker-seconds 60`) drew 29 cases of the c1 sweep, 4 of c4 and 3 of the c5 manifest. All 36 were regenerated with equal digest and accepted by `e1check` with marks used disjoint from the unowned set. A second run replayed one case of each engine and grid family that the sample did not draw (`engine_c5v1`, `engine_v1` in the manifest, a refined grid, grid b3, level 1 of c1 and of c4) and case (6,8,13,16), one of the sixteen; all 7 were accepted with equal digest. The 43 excluded cases took 1,110 seconds of engine and checker time; their recorded times on the cluster sum to 1,094 seconds.

Of the side argument, class (5,8,11,17) of agent f1 was replayed completely: its 8 trees were regenerated with equal digest, accepted by `e1check2`, all 39 containment leaves were verified, and the cover holds. Class (10,13,16,19) of agent h1 has 17 of its 18 stored files on this PC; all 17 had equal digest, were accepted by `e1check2`, and all 31 of their containment leaves were verified. The class is reported as not replayed, because the file of the eighteenth tree (`c10_13_16_19_h1B_n6_sel0_1_pX`) is absent here. No h1 class has all its stored files on this PC: the largest share is 17 of 18 for this class.

### Complete replay of 26 and 27 November 2026

The replay of all 13,755 cases consists of one complete run and of separate runs for nine cases of the side argument. The complete run, `--all` on the checking PC from 19:24 on 26 November, took 8.5 hours on 12 processes (`records/replay_summary_2026-11-27.json`). It regenerated all 13,704 exclusion certificates with the recorded SHA-256, and `e1check` accepted each. It replayed the 450 trees of 42 cases of the side argument, and all 42 cases passed. It skipped the other nine cases: the stored certificates of eight of them were not on the checking PC, and the task table lacked the options of case (7,10,13,17).

The nine cases were replayed on 27 November in separate runs of the same command, four cases on the checking PC and five on the cluster. They need 177 stored certificate files of agent h1 (8.49 GB). All nine passed: all 295 trees were accepted by `e1check2` with the recorded SHA-256, all 1,235 containment leaves were verified, and the cover holds for each case (`records/replay_side_cases_2026-11-27.json`, with the summary of every run in `records/replay_side_cases_2026-11-27/`).

| case | machine | trees accepted with the recorded SHA-256 | containment leaves verified | cover test |
|---|---|---|---|---|
| (10,13,16,19) | checking PC | 18 of 18 | 31 of 31 | holds, 9 regions |
| (13,14,15,16) | checking PC | 20 of 20 | 59 of 59 | holds, 9 regions |
| (10,13,14,16) | checking PC | 24 of 24 | 90 of 90 | holds, 9 regions |
| (7,10,13,17) | checking PC | 8 of 8 | 107 of 107 | holds, 1 region; run with the 8 option cells filled |
| (7,10,16,19) | cluster | 18 of 18 | 256 of 256 | holds, 32 regions |
| (7,14,15,16) | cluster | 12 of 12 | 70 of 70 | holds, 4 regions |
| (5,13,14,22) | cluster | 29 of 29 | 148 of 148 | holds, 1,024 regions |
| (7,15,16,19) | cluster | 57 of 57 | 360 of 360 | holds, 720 regions |
| (10,12,13,19) | cluster | 109 of 109 | 114 of 114 | holds, 967,680 regions with the corrected cover test; the released script accepts the same 109 trees and reports the cover as not checked |

This replay found three defects of the replay command, none of them in a certificate or in a checker, and all three are corrected in the commit that adds this section. First, the cover test of the script left out the certificates with a half-plane restriction, so that it could not confirm the cover of case (10,12,13,19), the only case with such certificates; the corrected test treats the two sides of every half-plane as described above. Second, the text named h1's folder `forced` for `--h1-dir`, which lacks four problem files of case (10,12,13,19). Third, the task table had no options for the 8 trees of case (7,10,13,17); they are `--sel k,g` alone, by f1's script `certify_class.sh`, and the 8 trees regenerated with them have the recorded digests.

Two limits of this replay remain. No single run of `--all` with the corrected script has been made, so the statement for all 51 cases of the side argument combines the runs of the table with the complete run. Five of the nine cases were replayed on the cluster and not on the checking PC, with the Linux builds of the cluster.

### Cost of `--all`

The cost of a complete replay, summed from the re-check's records, is about 82 hours of summed wall time of single-threaded processes: the re-check's drivers time the engine and the checkers with Python's `time.time()`, and its records hold no CPU time. The excluded cases take 52.8 hours: 27.3 for the c1 sweep (7.6 engine, 19.7 checker), 12.4 for c4 and 13.1 for the c5 manifest, summed over `recheck/exact_value_tasks.csv`, whose times come from the records `e2_recheck/grid/e1/out/*.jsonl` and `e2_recheck/grid/e2/L0/out/*.jsonl`. The trees take about 29.4 hours: 11.7 for f1 (5.3 engine, 6.4 checker; records `e1_checker/grid_out/e1_f1/out_f1/`), 4.7 for f2 (`e2_recheck/grid/e2/f2/out_f1/`) and 13.1 of checker time for h1 (`e2_recheck/grid/e2/h1/out/` and `local/h1/out/`). The leaf verifier is not included: it took 0.03 hours for the h1 leaves (`e2_recheck/leaves_*.json`), and its time for f1 and f2 is not recorded. On the PC the measured time of the 43 sampled excluded cases was 1.5 percent above their recorded time (1,110 against 1,094 seconds), so I expect a similar total there. The earlier figure of 600 to 1,500 hours (`REVIEW_GUIDE.md`) is the cost of the production runs, with their failed attempts, and not of a replay.

### What the script does not do

The replays of 26 and 27 November used the folders of agents f1, f2 and h1 on the checking PC and on the cluster, with the existing Windows builds on the PC and Linux builds on the cluster; I did not compile the engines from the sources of this repository for them. Since 11 December 2026 the folders, problem files and scripts that a replay of the trees needs are in this repository, and the stored trees of h1 that the side argument uses are release assets (the two sections marked 11 December above). The script does not regenerate the trees of h1: it checks the stored files. They were written by h1's drivers `open_case/h1_tree.py` (154 files) and `open_case/h1_certify.py` (23 files, all of case (10,12,13,19)), with the engine `engine_f1` and, for the 8 files whose run used the key `NOANG`, `open_case/engine_h1.cpp`. `open_case/h1_options.csv` gives the options of each file and `open_case/REGENERATE_H1.md` how to regenerate one; 13 files were regenerated with the stored SHA-256 (section "Regeneration of 13 trees of agent h1").
