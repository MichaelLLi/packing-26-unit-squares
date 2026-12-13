# How to regenerate a tree file of agent h1

Written on 12 December 2026. It describes how one of the 177 published tree files of agent h1 (the assets of the release `h1-trees-2026-12-11`, `docs/REPLAY.md`) is produced again from this repository, and it gives the record of the 13 files that were produced again on 11 and 12 December 2026.

## Question and answer

The question is how a reader can write one of h1's stored tree files again and compare it with the published file. The answer is that each file was written by one of h1's two drivers, `open_case/h1_tree.py` or `open_case/h1_certify.py`, with the options of h1's run record of that file. The table `open_case/h1_options.csv` gives, for each of the 177 files, the driver, the engine, the complete argument list and the SHA-256 that the file must have. On 11 and 12 December 2026, 13 of the 177 files were written again in this way on the Windows 10 PC of the project, from a fresh clone at the tag `h1-trees-2026-12-11`. All 13 have the published SHA-256 and are byte for byte equal to the stored files, `e1check2` and `checker_f1` accepted all 13, and all 55 containment leaves in them were verified. The other 164 files were not written again.

## The table `open_case/h1_options.csv`

The table has one row per published file, with the columns `file`, `sha256`, `case`, `driver`, `engine`, `problem_file`, `arguments`, `options_source`, `nodes` and `regenerated_2026_12_11`. It is written by `scripts/make_h1_options.py` from files of this repository only: the digest list `records/h1_tree_certificates_SHA256SUMS.txt`, h1's run records inside `records/trees_L0.zip` (`h1/fnodes/<tag>.jsonl`, written by `h1_tree.py`, and `h1/nodes/<tag>.jsonl`, written by `h1_certify.py`, where `<tag>` is the file name without `.cert`), the cases of `recheck/exact_value_tree_tasks.csv`, and the regeneration record `records/h1_regeneration_2026-12-11/results.tsv`. The column `gen_options` of `recheck/exact_value_tree_tasks.csv` is empty for all 226 rows of h1, because the replay command reads h1's files and does not write them (`scripts/reproduce_exact_value.py`, function `make_tables`); the options are in the run records alone. The column `piece` of that table holds the piece name for a tree in pieces and the whole tag for a whole tree, so it cannot be used as the value of `--piece`.

The options of a file come from the engine record of the run that wrote it. A driver appends a record after the engine (stage `engine`, without a digest), one after `e1check2` and one at the end, the last two with the SHA-256 of the certificate. A later run with `--checkonly` checks a kept tree and appends records that carry the digest but the options of the check run, not of the engine run. In `h1/nodes/b092_m1_na.jsonl`, for example, the check record of 10:33:07 has no `--extra`, while the engine run of 10:05:03 that wrote the tree had `NOANG 1 0`. The script therefore takes the engine record whose node count and engine time equal those of a record with the published digest. By this rule the sources are the following.

| source of the options | files |
|---|---|
| an engine record of the run whose later records carry the published SHA-256 | 166 |
| an engine record only, without a recorded SHA-256 | 7: `c13_14_15_16_h1B_n6_sel1_2_pB` and the six `c7_15_16_19_h1A_by_sel2_2_*` pieces `qu2a`, `qu2d`, `qu3a`, `qu3d`, `qy2d`, `qz3a` |
| no run record in the repository | 4: `c10_13_16_19_h1B_n6_sel0_1_pB` and `c7_15_16_19_h1A_n6_sel1_2_qHHH`, `_qHHL`, `_qHLH` |

The four files without a run record were written on h1's PC; `open_case/forced/classes_h1.json` gives their digests, node counts and engine times, but not their options. Their options were inferred before they were run again, from three sources. The file name fixes the problem file, `--sel` and `--piece`, by the name rule of `h1_tree.py` (`<problem>_sel<k>_<g>_<piece>`). The `RBINS` lines of the header fix `--rbins`. The remaining options are those of all 190 engine records of `h1_tree.py` in `records/trees_L0.zip`, 150 of which belong to published files: all use the defaults `--hsplit 0.02` and `--localr 1.6`, no `--extra` and the engine `engine_f1`. All four regenerated files have the published SHA-256, so the inferred options are confirmed.

The script checks every row when it runs. For the 154 rows of `h1_tree.py` it checks that the name rule gives the file name and that `--rbins` gives the recorded restriction; for the 23 rows of `h1_certify.py` it runs the driver with `--dry` and compares the printed problem file and restriction with the record; for the 13 regenerated rows it compares the arguments with the commands that were run. With `--certs DIR` it also compares the header of every stored file, up to and including the line `PROOF`, with the header that the drivers' function `header()` writes for the row. I ran it with `--certs` on 12 December 2026, on the 177 files from which the release assets were packed, and all 177 headers are equal.

## What to build

The drivers call four programs, which are compiled from this repository. `engine_f1` must be in `endgame/`, because the drivers import `run_rounds.py` from there and take the engine next to it; `engine_h1`, `checker_f1` and `e1check2` must be in `open_case/`, next to the drivers. The two checkers need the GMP library. The header of `scripts/reproduce_exact_value.py` gives `-lgmp` for `e1check2`; for `checker_f1` only its source comment does, which it keeps from `exclusion/checker_fast.cpp`.

```
g++ -O2 -std=c++17 -o endgame/engine_f1 endgame/engine_f1.cpp
g++ -O2 -std=c++17 -o open_case/engine_h1 open_case/engine_h1.cpp
g++ -O2 -std=c++17 -o open_case/checker_f1 open_case/checker_f1.cpp -lgmp
g++ -O2 -std=c++17 -o open_case/e1check2 open_case/e1check2.cpp -lgmp
```

On Windows the programs have the suffix `.exe`. The regeneration of 11 and 12 December used g++ 13.2.0 of MinGW-w64 with `-static` and a static GMP library, so that the programs do not need the MinGW runtime libraries on the path. `engine_h1.cpp` differs from `endgame/engine_f1.cpp` only by the key `NOANG` (three lines), and `open_case/engine_f1.cpp` and `open_case/e1check2.cpp` are byte for byte equal to `endgame/engine_f1.cpp` and `independent_check/e1check2.cpp`.

## Python

The drivers need Python 3 and the package python-flint, which the leaf verifier `open_case/leafcheck.py` imports; no module that the drivers import uses numpy. The regeneration used Python 3.9.4 with python-flint 0.6.0. The drivers import `run_rounds` and `run_hyp`, which are in `endgame/` and not in `open_case/`, so `endgame/` must be on `PYTHONPATH`. The copies in `endgame/` and `trees_f2/` are byte for byte equal.

## How one file is written

The drivers are run in `open_case/`, because the arguments of `h1_tree.py` in the table name the problem file relative to that folder; `h1_certify.py` finds its problem file in `open_case/specs/` itself. Both drivers write the leaf-domain files to `open_case/chk/`. The driver appends its records to the file given as `OUT.jsonl`. With `--work DIR --keep` it keeps the tree `DIR/<tag>.tree` and the certificate `DIR/<tag>.cert`; without `--keep` it deletes both after the checks. For example, for the 22,336,802 bytes of `c7_10_16_19_h1A_n6_sel1_1.cert`, a row of the table with the driver `open_case/h1_tree.py` and the engine `engine_f1`:

```
cd open_case
export PYTHONPATH="$(cd .. && pwd)/endgame"
python h1_tree.py specs/c7_10_16_19_h1A_n6.json OUT.jsonl --sel 1,1 --maxtime 3000 --work DIR --keep
sha256sum DIR/c7_10_16_19_h1A_n6_sel1_1.cert       # 1e97988802636592fec853c5b32f540e39599b0ee81218faeafb8ef5ec5ef466
```

The driver runs the engine and writes the certificate (the exact header followed by the engine's tree). It then runs `e1check2 --leaf`, which writes the leaf-domain file `chk/<tag>.e1chk`, and `checker_f1`, whose leaf lines it writes to `chk/<tag>.chk`, and it verifies every containment leaf with `leafcheck.py`: `h1_tree.py` on the files of both checkers, `h1_certify.py` on that of `checker_f1`. The last record in `OUT.jsonl` has the verdict `PROVED` when `checker_f1` accepted and every containment leaf was verified; in records of `h1_tree.py` the field `verdict_e1` gives the same for `e1check2`. The SHA-256 of the certificate is the field `cert_sha256` of that record, and it must equal the column `sha256` of the table.

The usage lines of the two drivers do not list all the options that the table uses. `h1_tree.py` also takes `--work DIR` (default `open_case/certs`) and `--nof1` (stop after `e1check2`). `h1_certify.py` also takes the following options, read from its code:

| option | meaning |
|---|---|
| `--grid G` | the banded grid `specs/c10_12_13_19_<G>.json` instead of the grid `r<m>` of `--M m` |
| `--bins lo:hi` | the angle bins of tile 5 as new bin numbers of the grid |
| `--bin2 b` | with `--bin a`, the run of old bins a to b |
| `--nsub n` | with `--sub j`, n consecutive sub-bins from j |
| `--whole` | no restriction at all (a whole statement tree); a value of `--bin` or `--bins` must still be given, and is discarded |
| `--sel k,g` | the statement (corner k, group g); default `0,2` |
| `--engine engine_h1` | the engine `open_case/engine_h1`; default `engine_f1` in `endgame/` |
| `--extra "KEY v;KEY v"` | further engine input lines, here only `NOANG 1 0` |
| `--work DIR` | folder of the tree and the certificate (default `open_case/certs`) |
| `--hsplit`, `--localr`, `--maxdepth`, `--maxnodes`, `--wloose`, `--angw` | engine parameters, with the defaults 0.02, 1.6, 110, 5,000,000, 1.0 and 0.7 |
| `--dry` | print the problem file and the restriction and stop |

`--bin a` accepts only the old bins 92 to 107. The tag `z3_108_113` names the old bins 108 to 113, which `--bin` refuses; `--bins 156:173` gives the same bins of the grid `z3`, and the table uses it. For the other files the table writes the restriction of tile 5 with `--bin`, `--bin2`, `--sub` and `--nsub` where these give it exactly, which is how h1 named the files (for example `b095_m2_s1` is `--M 2 --bin 95 --sub 1`).

The option `--maxnodes` is not recorded; the defaults of the drivers, 2,000,000 nodes for `h1_tree.py` and 5,000,000 for `h1_certify.py`, are far above the largest node count of the 177 files, 509. The option `--maxtime` enters the engine only through its budget test, so a run that closes within the budget writes the same tree for any value; a run that reaches the limit on a slow or loaded machine ends with the verdict "engine did not close" and is to be run again with a larger value.

## The key NOANG

Eight files were written with `--extra "NOANG 1 0"`, which stops the search from splitting the angle bins of tile 0: `b092_m1_na`, `b102_m2_s0_nah`, `x3_092_095`, `x3_092_107`, `x3_096_099`, `x3_100_103`, `x3_104_107` and `z3_108_113`, all of case (10,12,13,19) and all written by `h1_certify.py`. Records of `h1_certify.py` do not name the engine, but `engine_f1` stops with "unknown key" on `NOANG`, so these runs used `engine_h1`, and the table gives `--engine engine_h1` for them. For `b092_m1_na` the key is needed: without it, and with `engine_f1`, the same command closes the piece with another tree of 199 nodes, 99 splits and 1,295,850 steps, instead of the stored tree of 119 nodes, 59 splits and 965,266 steps, and the certificate has another digest. For `z3_108_113` the key does not act, and the run without it gives the same tree. The other six were not run again.

## Line endings

The digests of the table are those of the files with Unix line endings. The drivers write the certificate with `newline='\n'`, so they write Unix line endings on Windows too, and the digest of the written file is compared directly. The tree file `<tag>.tree` that the engine writes has Windows line endings on Windows; the driver reads it as text when it writes the certificate. The repository's `.gitattributes` turns off line-ending conversion, so a clone holds the same bytes on every system; the problem files are read as JSON in any case.

## Leaf-domain files on Windows and Linux

The leaf-domain file that `e1check2 --leaf` writes on Windows is not byte for byte the one written on Linux. For all 13 regenerated files I compared it with the re-check's copy (`e2/h1/chk_e1/<tag>.chk` in `records/trees_L0.zip`, or `h1/chk_e1/<tag>.chk` in `records/trees_L0_local.zip` for the four files of h1's PC). The files have the same number of lines and differ only in their last line, the `ACCEPT` line. That line carries the path of the certificate, which differs in all 13. In two files it also carries a different value of the statistics counter `filt`: `c7_14_15_16_h1A_n6_sel0_2` (44,523,670 bytes) has `filt=-40813072` on Windows and `filt=4254154224` in the copy, and `b092_m1_na` (39,437,211 bytes) has `filt=-1109048272` and `filt=3185919024`. Each pair differs by exactly 2^32. `Stats::filt` in `e1check2.cpp` is a C `long`, which has 32 bits on Windows and 64 bits on Linux, and it is only incremented and printed (lines 359, 467, 478 and 843). No verdict depends on it, since neither checker reads it and the leaf verifiers read the leaf blocks, not the counter.

## The regeneration of 11 and 12 December 2026

The record is `records/h1_regeneration_2026-12-11/`: the commands and notes (`COMMANDS.md`), one row per run (`results.tsv`) and the scripts of the run, with every local path replaced by a placeholder. The files were chosen in two stages: first the smallest stored file of each of the eight cases that rest on h1's trees, then the four files without a run record and `b092_m1_na`, one of the eight files with the key `NOANG`. Each run used one process at a time on the PC.

| file | case | bytes | nodes | containment leaves |
|---|---|---|---|---|
| `c10_13_14_16_h1B_n6_sel0_2_pB2.cert` | (10,13,14,16) | 19,130,674 | 1 | 1 |
| `c10_13_16_19_h1A_n6_sel0_2_pA.cert` | (10,13,16,19) | 19,264,644 | 1 | 1 |
| `c13_14_15_16_h1B_n6_sel0_2_pB2.cert` | (13,14,15,16) | 19,324,104 | 1 | 1 |
| `c5_13_14_22_h1A_n6_sel3_2_qHLH.cert` | (5,13,14,22) | 19,385,199 | 3 | 1 |
| `c7_10_16_19_h1A_n6_sel1_1.cert` | (7,10,16,19) | 22,336,802 | 7 | 2 |
| `c7_15_16_19_h1A_n6_sel1_1.cert` | (7,15,16,19) | 23,363,733 | 7 | 2 |
| `z3_108_113.cert` | (10,12,13,19) | 27,054,584 | 3 | 0 |
| `c7_14_15_16_h1A_n6_sel0_2.cert` | (7,14,15,16) | 44,523,670 | 15 | 4 |
| `c10_13_16_19_h1B_n6_sel0_1_pB.cert` | (10,13,16,19) | 32,266,961 | 21 | 5 |
| `c7_15_16_19_h1A_n6_sel1_2_qHHH.cert` | (7,15,16,19) | 56,121,088 | 147 | 11 |
| `c7_15_16_19_h1A_n6_sel1_2_qHHL.cert` | (7,15,16,19) | 65,065,216 | 163 | 13 |
| `c7_15_16_19_h1A_n6_sel1_2_qHLH.cert` | (7,15,16,19) | 59,250,797 | 159 | 14 |
| `b092_m1_na.cert` | (10,12,13,19) | 39,437,211 | 119 | 0 |

All 13 files have the SHA-256 of `records/h1_tree_certificates_SHA256SUMS.txt` and are byte for byte equal to the stored files (446,524,683 bytes in all). `e1check2` and `checker_f1` accepted all 13, and `leafcheck.py` verified all 55 containment leaves on the leaf-domain files of both checkers; two files have no containment leaf. The 13 runs, with both checkers, took 3.70 CPU-hours, measured as the processor time of all processes of each run (`results.tsv`, column `total_cpu_s`), and 3.72 hours of wall-clock time. Two controls ran the engine alone without `NOANG` (section "The key NOANG").

## Limits

Thirteen of the 177 files have been written again, and 164 have not; for those the table gives the options of the records, which the header check confirms only for the header. Seven files have options from an engine record without a recorded digest, and four have options inferred from their name and header; the four were confirmed by regeneration, and the seven were not run again. Six of the eight files with `NOANG` were not run again. The regeneration ran on one Windows PC; the published files were written on a Linux cluster, apart from the four files of h1's PC.

## Records that `open_case/RESULTS.md` names and that are not in the repository

`open_case/RESULTS.md` (section "Files of Part 2") and `open_case/forced/classes_h1.md` name h1's record files `forced/grid_fnodes.jsonl` (runs on the cluster) and `forced/local_nodes.jsonl` (runs on h1's PC), and several of h1's scripts in `forced/`. These are not in the repository; `open_case/RESULTS.md` is kept as h1 wrote it. The run records of the published files that ran on the cluster are in `records/trees_L0.zip`, one file per tree (`h1/fnodes/<tag>.jsonl` and `h1/nodes/<tag>.jsonl`), as the independent re-check copied them. The records of the runs on h1's PC are not in the repository, which is why four files have no run record.
