# c5_competitors: files of agent c5

Results are in `RESULTS.md`. This file lists the files and says how to refresh the status files after jobs of agent c5 have ended on the cluster.

## Which certificates count

c1's `checker_fast` can accept a false certificate after a split (found by the coordinator at 12:24 on 26 November). In every file of this folder a class counts as closed only if its certificate has no split and `checker_fast` accepted it, or e1's exact checker `e1check` accepted it. From 12:27 `e1check` is the checker of record in `c5lib.run_one` (cluster copy `<cluster work folder>/c5/e1check`, SHA-256 21d4624089371a91edb54c89f8279b6d6c4fd703be336e4d7f7916afeb5402ee, configuration `<cluster work folder>/c5/e1cfg_n26master_56214_10000.txt`). The split certificates of before were regenerated and re-checked with `e1check` (`recheck.py`, records `runs/rc_*.jsonl`).

## Refresh

Run in this folder, with `python` as `python`:

1. `bash sync.sh` copies the records of `<cluster work folder>/c5/out/*.jsonl` into `runs/grid_<tag>.jsonl` and the re-check records of `<cluster work folder>/c5/out_rc/*.jsonl` into `runs/rc_<tag>.jsonl` (one ssh connection), and prints the queue of the c5 arrays.
2. `bash fetch_rstatus.sh` fetches the state of the classes that c1's cheap levels left open (records of c1 and c4, read only) into `runs/rstatus.json`.
3. `python update_status.py` rewrites `class_list.csv`, `records/closed_c5.jsonl` and `records/pending_split_c5.json`.
4. `python make_manifest.py` rewrites `recheck_manifest.csv` and `grids/`.
5. `python l0_status.py` rewrites `L0_status.csv`.
6. `python write_text.py HH:MM`, `python write_text2.py HH:MM`, `python fill_results.py` rewrite `RESULTS.md` from `RESULTS_template.md` (`set_pickup.py` holds the paragraph on running jobs).

`bash poll.sh SECONDS` does steps 1 to 5 after a wait and prints a summary.

## Result files

- `RESULTS.md`: results.
- `class_list.csv`: the 258 classes with smallest known side below 5.66: verdict of the release test (family at side U, forced family, competitor), status, and for a closed class bins, nodes, cuts, engine and checker seconds, certificate size, task memory, SHA-256.
- `L0_status.csv`: one line per class that c1's cheap levels left open on the board L0 (the set R): closed by c4, closed by c5, handed to f2, or open, with the level and the evidence.
- `recheck_manifest.csv`, `recheck_manifest.md`, `grids/`, `recheck_example.py`: one line per class with a certificate of agent c5, with engine, explicit grid file, engine input, expected SHA-256, size, number of splits and evidence; the format; a script that regenerates a certificate from the manifest alone. Copies on the cluster: `<cluster work folder>/c5/recheck/`.
- `records/closed_c5.jsonl`, `records/pending_split_c5.json`, `records/README.md`: one record per class closed by c5 (explicit grid, engine input, SHA-256), and the classes whose only certificate is a tree that `checker_fast` alone accepted (empty when every re-check is done).
- `pictures/`: the tightest class and eleven competitor classes, each next to its released configuration.
- `runs/`: raw records (`grid_*.jsonl` from the cluster, `rc_*.jsonl` re-checks with e1check, `classify.json` release test, `a2classes.json` classes of a2's local optima, `memscan.json` memory and CPU time per finished task, `rstatus.json` state of R).

## Programs

- `c5lib.py`: angle grids (`uniform`, `bands`, `explicit`), `refine_grid`, one engine run with exact check (`run_one`).
- `c5run.py`: one class at one level. `c5ladder.py`: one class through a ladder of levels, with grids refined on the stuck node; options `--nocheck`, `--control`, `--keep DIR`, `--board p/q`.
- `engine_c5v1.cpp`, `engine_c5v2.cpp`, `engine_c5v3.cpp`: c1's `engine_v2.cpp` plus diagnostic output lines (`LIVE`, `SWEEPS`, `CLIVE`); written by `mkengine.py`, `mkengine2.py`, `mkengine3.py`. `engine_v1.cpp`, `engine_v2.cpp`, `checker_fast.cpp`, `sqlib.py`, `prove.py`, `summarize.py`: unchanged copies from c1.
- `recheck.py`, `rcjob.sh`, `mk_c4_manifest.py`, `mk_rc_wave.py`, `mk_rc_nosplit.py`, `rcstat.py`: re-check with e1check (regenerate from a manifest line, compare the SHA-256, run e1check), for my certificates and for c4's records with a split.
- `classify.py`, `famdev.py`, `a2classes.py`, `draw.py`: release test, role-by-role comparison with the family, classes of a2's optima, pictures.
- `update_status.py`, `make_manifest.py`, `l0_status.py`, `tables.py`, `summary.py`, `nonloc.py`, `farstat.py`, `nums2.py`, `listcost.py`: status files and tables. `write_text.py`, `write_text2.py`, `set_pickup.py`, `set_detail.py`, `fill_results.py`: the report. `final_regen.sh HH:MM ended|running` runs refresh steps 3 to 6 in one call, after `sync.sh` and `fetch_rstatus.sh`.
- `corrupt_check.py` (copied from c3), `regen_hash.py`: checker control with corrupted certificates; regeneration of certificates on this PC and comparison of the SHA-256.
- `survseed.py`: seeds for g1's class-constrained minimiser from surviving nodes.
- Ladders: `ladder_GL.json` (general ladder of the production), `ladder_GLF.json` (far classes), `ladder_QL2.json` (competitor classes), `ladder_LOWP.json`, `ladder_LOWP2.json`, `ladder_LOWL.json`, `ladder_LOWW.json` (classes at U + 2.504e-4), `ladder_slack.json` (raised-board experiment).
- cluster scripts: `c5job.sh`, `c5lad.sh`, `c5corrupt.sh`, `c5board.sh`, `rcjob.sh` (job scripts); `tasks*.txt` (one class and ladder per array task); `sync_remote.sh`, `rstatus_remote.py`, `memscan.py`, `mkfar.py`, `farmore.sh`, `farloop.sh`, `farloop2.sh`, `skipcheck.py`, `balance3.py` (run on the cluster in `<cluster work folder>/c5`); `sync.sh`, `fetch_rstatus.sh`, `submit_when.sh`, `poll.sh` (run here).

## Far classes after the handback

Each far-class task skips a class that c4 or c5 has closed meanwhile (`skipcheck.py`). On the cluster, `bash <cluster work folder>/c5/farmore.sh` submits every class that c1's sweep has left open since the last call and that is in no batch of c4 (it writes `tasksF<k>.txt` and remembers the classes in `far_taken.json`); new arrays start with a slot limit of 1, and `python3 <cluster work folder>/c5/balance3.py CAP` shares CAP slots among the far arrays. `farloop2.sh` did both every three minutes (log `<cluster work folder>/c5/logs/farloop.log`, on the login node <CLUSTER>). It is written to end by itself when c1's sweep has recorded all 13,755 classes, no task of c1 runs, no far task of c5 runs and `farmore.sh` finds no new class, and it did so at 14:06:31 on 26 November; it removes its file `<cluster work folder>/c5/farloop.pid` when it ends. No loop of agent c5 runs any more. `farloop.sh` is the earlier version, which I stopped at 13:28.
