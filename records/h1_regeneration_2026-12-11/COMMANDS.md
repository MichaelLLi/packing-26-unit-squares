# Regeneration of stored h1 trees from a fresh clone (11 and 12 December 2026)

This is the record of the regeneration of 13 of the 177 published tree files of agent h1, copied into the repository on 12 December 2026. The text is that of the working record, with each local path replaced by a placeholder: `<REGEN>` is the working folder of the run, `<REGEN>/src` the fresh clone, `<CERTS>` the folder of the 177 stored files from which the release assets were packed, and `<PYTHON>` the Python interpreter described under Setup. The folder holds `results.tsv` (one row per run) and `scripts/` (the scripts of the run, with the same placeholders). The per-run logs and JSON files (`runs/`) and the regenerated certificates are not included; the certificates are byte for byte the release assets.

All commands were run in Git Bash on the Windows 10 PC of the project, one generation process at a time, single-threaded.
`R=<REGEN>`.

## Setup

```
git clone https://github.com/MichaelLLi/packing-26-unit-squares $R/src
cd $R/src && git checkout h1-trees-2026-12-11        # HEAD 249c2d997b7611b0a71c18b5749911c8e713a864; core.autocrlf=true on this PC

# g++ 13.2.0 of Strawberry Perl for Windows (MinGW-W64 x86_64-ucrt-posix-seh) on the PATH, with a static libgmp.a
g++ -O2 -std=c++17 -static -o endgame/engine_f1.exe   endgame/engine_f1.cpp
g++ -O2 -std=c++17 -static -o open_case/engine_h1.exe  open_case/engine_h1.cpp
g++ -O2 -std=c++17 -static -o open_case/checker_f1.exe open_case/checker_f1.cpp -lgmp
g++ -O2 -std=c++17 -static -o open_case/e1check2.exe   open_case/e1check2.cpp  -lgmp
```

SHA-256 of the binaries: engine_f1.exe `bfd38918...b3ed`, engine_h1.exe `7c645493...1cbc`, checker_f1.exe `de36d28b...7a48`, e1check2.exe `028d34f6...e5e7`.

`open_case/h1_tree.py` and `open_case/h1_certify.py` import `run_rounds` and `run_hyp`, which are not in `open_case/`.
I put f1's copies (byte-equal in `endgame/` and `trees_f2/`) on the module path with `PYTHONPATH=$R/src/endgame`.
`run_rounds.ENGINE` is then `endgame/engine_f1.exe`, the default engine of `h1_tree.py`; `--engine engine_h1` selects `open_case/engine_h1.exe`.
`leafcheck.py` needs python-flint and numpy; I used the project's Python environment `<PYTHON>` (Python 3.9.4, python-flint 0.6.0, numpy 1.26.2), read-only, with `PYTHONDONTWRITEBYTECODE=1`.

The options of each tree come from h1's own run record of that tree, `h1/fnodes/<tag>.jsonl` (rec `h1_tree`) or `h1/nodes/<tag>.jsonl` (rec `h1_certify`) inside `records/trees_L0.zip`, because the column `gen_options` of `recheck/exact_value_tree_tasks.csv` is empty for all 226 h1 rows.
The record fields used are `sel`, `piece`, `restr` (giving `--rbins`, or `--grid`/`--bins`/`--awin` for h1_certify), `maxtime`, `hsplit`, `localr`, `extra`, and `engine` (h1_tree records only).

Every run was wrapped in `work/runjob.py`, which runs the command inside a Windows Job Object and records exact user+kernel CPU time and wall time of every process (engine, e1check2, checker_f1) in `runs/job_NN.json`.
`work/evaluate.py` then computes the SHA-256 of the regenerated `.cert`, compares it with `records/h1_tree_certificates_SHA256SUMS.txt` and byte for byte with the stored file in `<CERTS>`, and appends a row to `results.tsv`.

## Runs

Each command was run from `$R/src/open_case` with

```
export PYTHONPATH="<REGEN>/src/endgame" PYTHONDONTWRITEBYTECODE=1
PY=<PYTHON>
OUT=<REGEN>/runs/h1_tree_out.jsonl      # h1_certify.py: runs/h1_certify_out.jsonl
WORK=<REGEN>/certs
$PY $R/work/runjob.py $R/runs/job_NN.json . -- $PY <command below>
```

| # | case | stored file | command (from `$R/src/open_case`) |
|---|---|---|---|
| 01 | (10,13,14,16) | `c10_13_14_16_h1B_n6_sel0_2_pB2.cert` | `h1_tree.py specs/c10_13_14_16_h1B_n6.json $OUT --sel 0,2 --piece pB2 --rbins "8 68 201;17 0 67;17 202 269" --maxtime 900 --work $WORK --keep` |
| 02 | (10,13,16,19) | `c10_13_16_19_h1A_n6_sel0_2_pA.cert` | `h1_tree.py specs/c10_13_16_19_h1A_n6.json $OUT --sel 0,2 --piece pA --rbins "8 0 67;8 202 269" --maxtime 900 --work $WORK --keep` |
| 03 | (13,14,15,16) | `c13_14_15_16_h1B_n6_sel0_2_pB2.cert` | `h1_tree.py specs/c13_14_15_16_h1B_n6.json $OUT --sel 0,2 --piece pB2 --rbins "8 68 201;17 0 67;17 202 269" --maxtime 900 --work $WORK --keep` |
| 04 | (5,13,14,22) | `c5_13_14_22_h1A_n6_sel3_2_qHLH.cert` | `h1_tree.py specs/c5_13_14_22_h1A_n6.json $OUT --sel 3,2 --piece qHLH --rbins "22 135 269;18 0 134;17 135 269" --maxtime 3000 --work $WORK --keep` |
| 05 | (7,10,16,19) | `c7_10_16_19_h1A_n6_sel1_1.cert` | `h1_tree.py specs/c7_10_16_19_h1A_n6.json $OUT --sel 1,1 --maxtime 3000 --work $WORK --keep` |
| 06 | (7,15,16,19) | `c7_15_16_19_h1A_n6_sel1_1.cert` | `h1_tree.py specs/c7_15_16_19_h1A_n6.json $OUT --sel 1,1 --maxtime 3000 --work $WORK --keep` |
| 07 | (10,12,13,19) | `z3_108_113.cert` | `h1_certify.py $OUTC --tag z3_108_113 --grid z3 --bins 156:173 --awin 1 --extra "NOANG 1 0" --engine engine_h1 --maxtime 3000 --work $WORK --keep` |
| 08 | (7,14,15,16) | `c7_14_15_16_h1A_n6_sel0_2.cert` | `h1_tree.py specs/c7_14_15_16_h1A_n6.json $OUT --sel 0,2 --maxtime 3000 --work $WORK --keep` |

Attempt 01 was run by hand; attempts 02 to 08 by `work/run_rest.sh` (log `runs/run_rest.log`, per-attempt `runs/job_NN.json`, `runs/job_NN.log`, `runs/eval_NN.json`).
The driver records are `runs/h1_tree_out.jsonl` and `runs/h1_certify_out.jsonl`; the regenerated certificates and trees are in `certs/` (kept with `--keep`), and the leaf-domain files that `e1check2` and `checker_f1` wrote are in `src/open_case/chk/`.
The first eight files are the smallest stored file of each of the eight cases that rest on h1's trees (`work/pick_sample.py`).

How the options were read for attempt 07. The record `h1/nodes/z3_108_113.jsonl` gives spec `c10_12_13_19_z3.json`, grid `z3`, sel `0,2`, awin 1, `tile5_bins` [156, 173], extra `NOANG 1 0`, maxtime 3000.
It does not record the engine; `NOANG` is a key of `engine_h1` only (`engine_f1` stops with "unknown key"), so `--engine engine_h1`.
The tag suggests old bins 108 to 113, but `--bin 108` is refused by the assertion `92 <= a <= 107` of `h1_certify.py`; `--bins 156:173` (new bin indices of the z3 grid) gives the recorded restriction exactly, which `--dry` printed before the run.

## Control (engine only)

```
h1_certify.py runs/control_out.jsonl --tag z3_108_113 --grid z3 --bins 156:173 --awin 1 --maxtime 3000 --work $R/certs_control --nocheck --keep
```

This is attempt 07 without `--extra "NOANG 1 0" --engine engine_h1`, so with `engine_f1`.
The engine closed with the same 3 nodes and 651,297 steps in 70.4 s of CPU; its tree file is byte-identical to that of attempt 07, and the header of attempt 07 plus this tree has the stored digest `b6b098cb...1dcfd`.
For this tree the option `NOANG 1 0` (no split of the angle bins of tile 0) never acts: the tree has one split, `S 0 0 833` (tile 0, coordinate x), and without the option the search makes the same choice. The option may change larger NOANG trees (8 of the 177 stored files have it in their record, among them `b092_m1_na` with 119 nodes); I did not test those.

## Leaf-domain files

The leaf-domain files that `e1check2 --leaf` wrote (`src/open_case/chk/<tag>.e1chk`) differ from the re-check's copies in `records/trees_L0.zip` (`e2/h1/chk_e1/<tag>.chk`) only on the final `ACCEPT` line.
In all eight that line carries the certificate path (anonymised to `<HOME>/<USER>/...` in the release).
In `c7_14_15_16_h1A_n6_sel0_2` the statistics counter also differs, `filt=-40813072` here against `filt=4254154224` in the release copy. The difference is exactly 2^32: `Stats::filt` is a `long` (32 bits on Windows, 64 bits on Linux) that is only incremented and printed (`e1check2.cpp` lines 359, 467, 478, 843), so it does not enter any verdict.

# Second stage: the 4 stored files without a run record, and b092_m1_na

## Options inferred before any run (written 11 December 2026, before the runs below)

The four files have no h1 run record in `records/trees_L0.zip`. `open_case/forced/classes_h1.json` and `classes_h1.md` say they were run on h1's PC on 26 November (file times 11:59 for `pB`, 13:27 to 13:28 for the three `q` pieces), and give their node counts. h1's PC records `forced/local_nodes.jsonl` are not in the repository.

What the file gives. The name has the form `<problem>_sel<k>_<g>_<piece>`, which is the name `h1_tree.py` gives (`name = problem + '_sel' + k_g + '_' + piece`); it fixes the problem file `specs/<problem>.json`, `--sel k,g` and `--piece`. The header lines `RBINS` fix `--rbins`, in their order. Before any run I checked that `h1_tree.header(spec, restr)` with these values is byte-equal to the header of each stored file (up to and including `PROOF`): it is, for all four.

What the file does not give, and the inferred value with its reason.
- `--hsplit 0.02`, `--localr 1.6` (the defaults of `h1_tree.py`), no `--extra`, and the default engine `engine_f1`: every one of the 150 `h1_tree` engine records in `records/trees_L0.zip` has exactly these values, including all records of the sibling pieces named below.
- `--maxtime`: MAXTIME enters the engine only through the budget test at the top of `solve2` (`engine_h1.cpp` line 565, the same in `engine_f1.cpp`); a run that closes within the budget writes the same tree for any MAXTIME. The siblings used 3000 (the `q` pieces) or 900 and 3000 (the `pB` pieces). I use 3000 for all four, so that the shared PC does not reach the budget.
- `--maxnodes`: not recorded anywhere; the default 2,000,000 is far above the recorded node counts (21 to 163).

| # | stored file | inferred command (from `$R/src/open_case`) | siblings whose records give the unrecorded options | expected nodes / exc / cont (classes_h1) |
|---|---|---|---|---|
| 09 | `c10_13_16_19_h1B_n6_sel0_1_pB.cert` | `h1_tree.py specs/c10_13_16_19_h1B_n6.json $OUT --sel 0,1 --piece pB --rbins "8 68 201" --maxtime 3000 --work $WORK --keep` | `c10_13_14_16_h1B_n6_sel*_pB` (8 records, same RBINS line, maxtime 900), `c13_14_15_16_h1B_n6_sel*_pB` (3 records, maxtime 3000), `c10_13_16_19_h1B_n6_sel*_pB2` and `_pX` | 21 / 6 / 5 |
| 10 | `c7_15_16_19_h1A_n6_sel1_2_qHHH.cert` | `h1_tree.py specs/c7_15_16_19_h1A_n6.json $OUT --sel 1,2 --piece qHHH --rbins "3 135 269;7 135 269;8 135 269" --maxtime 3000 --work $WORK --keep` | `c7_15_16_19_h1A_n6_sel1_2_qHLL`, `_qLHH`, `_qLHL`, `_qLLH`, `_qLLL` (same statement and split, maxtime 3000), and the same eight-way split of (7,10,16,19) | 147 / 63 / 11 |
| 11 | `c7_15_16_19_h1A_n6_sel1_2_qHHL.cert` | as 10 with `--piece qHHL --rbins "3 135 269;7 135 269;8 0 134"` | as 10 | 163 / 69 / 13 |
| 12 | `c7_15_16_19_h1A_n6_sel1_2_qHLH.cert` | as 10 with `--piece qHLH --rbins "3 135 269;7 0 134;8 135 269"` | as 10 | 159 / 66 / 14 |

If a file does not match, I will look at the first line where the regenerated tree and the stored tree differ and try at most one alternative that this difference points to, recorded as a second attempt.

## b092_m1_na (case (10,12,13,19)): options from its run record

Stored size 39,437,211 bytes; the record `h1/nodes/b092_m1_na.jsonl` gives 119 nodes (60 exclusion leaves, 0 containment leaves), depth 28, 965,266 steps, engine 446.3 s, `e1check2` 134.5 s and `checker_f1` 1,273.1 s on the cluster; spec `c10_12_13_19_r1.json`, M 1, sel 0,2, restriction `[[0,0,5],[0,264,269]]` (awin 1) and `[[5,92,92]]`, extra `NOANG 1 0`, maxtime 3000, hsplit 0.02, localr 1.6. The header built from these is byte-equal to the stored header. The engine is not recorded; `NOANG` is a key of `engine_h1` only.

```
13  h1_certify.py $OUTC --tag b092_m1_na --M 1 --bin 92 --awin 1 --extra "NOANG 1 0" --engine engine_h1 --maxtime 3000 --work $WORK --keep
14  h1_certify.py $R/runs/control_out.jsonl --tag b092_m1_na --M 1 --bin 92 --awin 1 --maxtime 3000 --work $R/certs_control --nocheck --keep    (control: engine_f1, no NOANG, engine only)
```

Estimate on the PC from the first table (engine 1.11 times the cluster time; `e1check2` 3.4 to 4.7 s per MB; `checker_f1` 22 to 36 s per MB): engine about 500 s, `e1check2` about 150 to 185 s, `checker_f1` about 870 to 1,420 s, together about 25 to 35 minutes, so the checkers are run. The engine alone is below 20 minutes, so the control is run.

Estimate for 09 to 12: `pB` about 25 minutes; each `q` piece (56 to 65 MB) about 45 to 50 minutes, mostly `checker_f1`. Order of the runs: 09, 10, 13, 14, 12, 11, so that one `q` piece and the NOANG question are answered first.

Before each run the script `work/run_more.sh` reads the CPU load (`wmic cpu get loadpercentage`, five readings 3 s apart) and waits while their mean is above 75 percent.

## Results of the second stage (runs 11 December 23:25 to 12 December 01:24)

The runs were made by `work/run_more.sh` (log `runs/run_more.log`), with the commands written above before any run. The mean CPU load before each run was 5 to 17 percent, so no run waited. The control rows were added to `results.tsv` by `work/add_control_rows.py`.

| # | stored file | nodes | SHA-256 | e1check2 | checker_f1 and leafcheck | engine / e1check2 / checker_f1 CPU s | wall s |
|---|---|---|---|---|---|---|---|
| 09 | c10_13_16_19_h1B_n6_sel0_1_pB | 21 | stored, byte-identical | ACCEPT, 5 of 5 leaves verified | ACCEPT, 5 of 5, PROVED | 104.2 / 77.4 / 516.2 | 702.7 |
| 10 | c7_15_16_19_h1A_n6_sel1_2_qHHH | 147 | stored, byte-identical | ACCEPT, 11 of 11 | ACCEPT, 11 of 11, PROVED | 352.1 / 141.9 / 1021.5 | 1522.0 |
| 12 | c7_15_16_19_h1A_n6_sel1_2_qHLH | 159 | stored, byte-identical | ACCEPT, 14 of 14 | ACCEPT, 14 of 14, PROVED | 326.0 / 149.8 / 1073.2 | 1550.5 |
| 11 | c7_15_16_19_h1A_n6_sel1_2_qHHL | 163 | stored, byte-identical | ACCEPT, 13 of 13 | ACCEPT, 13 of 13, PROVED | 312.0 / 165.3 / 1196.8 | 1677.1 |
| 13 | b092_m1_na | 119 | stored, byte-identical | ACCEPT (no containment leaf) | ACCEPT, PROVED | 285.5 / 100.5 / 707.7 | 1095.4 |
| 14 | b092_m1_na, control without NOANG | 199 | `448dcb2b...4135`, not the stored `43f295e2...ae8f` | not run | not run | 424.8 / - / - | 425.2 |

The node counts of 09 to 12 equal those of `open_case/forced/classes_h1.md` (21, 147, 163, 159), and their leaf counts equal the recorded ones. No second attempt was needed.

The control 14 differs from run 13 from tree line 485,138 on (`S 0 0 533` in run 13, `S 0 2 264` in the control): without NOANG the search splits the angle bins of tile 0 three times, and it needs 199 nodes, 99 splits and 1,295,850 steps instead of 119, 59 and 965,266. Thus `NOANG 1 0` and `engine_h1`, which only h1's run record carries, are needed to reproduce this file, while for `z3_108_113` they make no difference.

## Notes added when the record was copied (12 December 2026)

- The script paths `work/...` above are `scripts/...` in this folder.
- In `results.tsv` the column `engine_time_recorded_cluster_s` of run 09 holds only `PC`, the first word of the value `PC 204.37` that `run_more.sh` passed to `evaluate.py` without quotes. The engine time of that file on h1's PC is 204.37 s in `open_case/forced/classes_h1.json`. The column is empty for runs 10 to 12; the same file gives their engine times on h1's PC as 584.62 s (`qHHH`), 518.53 s (`qHHL`) and 542.68 s (`qHLH`).
- `open_case/h1_options.csv` gives the options of all 177 published files of h1, and `open_case/REGENERATE_H1.md` describes how to regenerate one.
- The leaf-domain files of the second stage were compared in the same way on 12 December 2026. Those of runs 09 to 12 differ from the copies in `records/trees_L0_local.zip` (`h1/chk_e1/<tag>.chk`, written on h1's PC under Windows) only by the certificate path on the `ACCEPT` line. That of run 13, `b092_m1_na`, differs from the copy in `records/trees_L0.zip` by the path and by the counter `filt`, `-1109048272` here against `3185919024` in the copy, again a difference of exactly 2^32.
