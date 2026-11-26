# Replay of each claim and its cost

This note gives one replay command per claim, the cost of a complete replay, and the policy for certificates.

## Certificates are regenerated, not shipped

The certificates are not stored in this repository. The engine is deterministic: running it at the recorded level regenerates the certificate of a case, and the replay compares the SHA-256 of the regenerated file (with Unix line endings) with the hash in the records before a checker reads it. Soundness does not depend on this comparison, because any accepted certificate proves its case; reproducibility does. Shipping the certificates would take about 50 GB per board (`README.md` of 26 November 09:46 and `REVIEW_GUIDE.md`; I did not measure this for the present release). The hashes are in `data/cases_<board>.csv` and in the packed records under `records/`.

## Commands and cost

| claim | command | cost of a complete replay |
|---|---|---|
| s(26) > 1113/200 | `scripts/reproduce_board.sh s565 --threads 8` | 37.1 CPU-hours for the first pipeline; 28.0 CPU-hours in the independent records |
| s(26) > 279/50 | `scripts/reproduce_board.sh s558 --threads 8` | 45.6 and 29.7 CPU-hours |
| s(26) > 28/5 | `scripts/reproduce_board.sh s560 --threads 8` | 111.8 and 69.6 CPU-hours |
| s(26) = (7 + 3 sqrt(2))/2 | `python scripts/reproduce_exact_value.py --all --bin DIR --jobs 8 --f1-dir F1 --f2-dir F2 --h1-dir H1 --certs CERTS` | about 82 CPU-hours for the board of side 28107/5000, summed from the re-check's records (section below); about 1,500 CPU-hours for the Lean facts (`lean/FACTS_STATUS.md`) |

The CPU-hours of the three lower boards are sums of the engine and checker times in the record zips (`records/first_checker_<board>.zip` and `records/independent_checker_<board>.zip`), which I computed on 26 November at 15:22. The independent records repeat some cases that ran on two machines, so their sums overstate a single replay. On Windows the same scripts are `scripts\reproduce_board.ps1`. The scripts were tested on five cases of board 1113/200 only (`STATUS.md`).

The commands that are cheap and need no build of the Lean project are the following.

- `python data/recount.py` recounts the sets, the cases and the cover from the plain data in seconds.
- `python tests/negative_control.py --sqcheck <built sqcheck>` runs the checkers of record on one accepted certificate, one accepted variant and six false certificates (four single-change mutants and two false certificates with a split); its measured output is `tests/negative_control_output.txt`.
- `python tests/private_strings.py` counts private strings in the tree and the history.

## The replay of the board of side 28107/5000

The command `scripts/reproduce_exact_value.py` replays the cases of the board of side 28107/5000, which carries the lower half of the exact value, by the procedure of the independent re-check (agent e2). It takes a list of cases, a seeded sample (`--sample N --seed S`, with `--max-checker-seconds` to keep to cheap cases and `--per-stream K` to draw K cases of every producer stream first), or `--all`. It ends with a verdict line, the counts of cases replayed, accepted, with equal digest, failed and skipped, the wall time, and a JSON summary. It uses the Python standard library and calls the binaries in `--bin`; only the leaf verifier of the trees (`endgame/review/d2_chk.py`, the leaf reviewer's code) needs the package python-flint.

For an excluded case (13,704 cases), the script regenerates the certificate with the engine, level and grid of the record whose digest is the one in `data/cases_28107_5000.csv`, compares the SHA-256 of the file with Unix line endings with that digest, runs `e1check` with the board file `independent_check/cfg/n26master_56214_10000.txt` and the unowned set, and requires ACCEPT and marks used that are disjoint from the unowned set. The record of each case is in `recheck/exact_value_tasks.csv`, which `--make-tables WORKSPACE` builds from the re-check's job lists (`mL0_full.json`, `c4_full.json`, `c5_full.json`), the c5 manifest `exclusion_L0/c5/recheck_manifest.csv` and the accepted re-check records, which also give the recorded engine and checker seconds of each case. Streams c1, c4 and c5list run the engine through `exclusion/sqlib.py` exactly as `independent_check/e1_run.py` does; stream c5manifest writes the engine input from the manifest row exactly as the re-check's `e2c5_run.py` does.

For a case of the side argument (51 classes), the script replays every tree of the class listed in `recheck/trees_e1check2.csv`, with the options in `recheck/exact_value_tree_tasks.csv`. Trees of agents f1 and f2 are regenerated with `independent_check/gen_f1.py`, which calls the producer's engine and header code from the producer's folder (`--f1-dir`, `--f2-dir`; these folders are not in this repository) and then `e1check2 --leaf`. The options are those of the re-check's task list: for f1 the list that ran on the cluster (122 trees) and the list that the re-check's own `independent_check/mk_f1_tasks.py` writes from f1's command files (373 trees); for f2 the arguments recorded in f2's run records. Trees of agent h1 exist only as stored files of several GB; the script reads them from `--certs`, compares the whole-file SHA-256, and runs `e1check2 --leaf`. For every tree the leaf verifier must verify every containment leaf of the leaf-domain file that `e1check2` wrote. The cover of the class is then computed from the RBINS lines of the accepted certificates by the rule of the re-check's `cover_bins.py`. A class with a tree whose stored file is absent is reported as not replayed, by name.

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

### Cost of `--all`

The cost of a complete replay, summed from the re-check's records, is about 82 CPU-hours of single cores. The excluded cases take 52.8 hours: 27.3 for the c1 sweep (7.6 engine, 19.7 checker), 12.4 for c4 and 13.1 for the c5 manifest, summed over `recheck/exact_value_tasks.csv`, whose times come from the records `e2_recheck/grid/e1/out/*.jsonl` and `e2_recheck/grid/e2/L0/out/*.jsonl`. The trees take about 29.4 hours: 11.7 for f1 (5.3 engine, 6.4 checker; records `e1_checker/grid_out/e1_f1/out_f1/`), 4.7 for f2 (`e2_recheck/grid/e2/f2/out_f1/`) and 13.1 of checker time for h1 (`e2_recheck/grid/e2/h1/out/` and `local/h1/out/`). The leaf verifier is not included: it took 0.03 hours for the h1 leaves (`e2_recheck/leaves_*.json`), and its time for f1 and f2 is not recorded. On the PC the measured time of the 43 sampled excluded cases was 1.5 percent above their recorded time (1,110 against 1,094 seconds), so I expect a similar total there. The earlier figure of 600 to 1,500 CPU-hours (`REVIEW_GUIDE.md`) is the cost of the production runs, with their failed attempts, and not of a replay.

### What the script does not do

A complete replay needs the folders of agents f1, f2 and h1, which are not in this repository: the producer's tree engine and spec files for f1 and f2, and about 1.4 GB of stored certificates on this PC for h1, which hold 17 + 9 + 8 + 3 of the 226 h1 trees (the others are on the cluster). The 8 trees of class (7,10,13,17) of agent f1 have no task line in either task list, so the script reports that class as not replayed. The binaries of the test were the existing Windows builds; I did not compile the engines from the sources of this repository for this test. The script was tested on 43 excluded cases and two classes, not on `--all`.
