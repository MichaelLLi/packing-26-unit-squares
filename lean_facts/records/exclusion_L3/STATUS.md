# Facts for the board L0 = 28107/5000: status of the cluster production (agent L3)

Written by `<local path>` on 27 November 2026 at 09:18. Grid folder: `<cluster work folder>/l3_facts/master`. Facts on this PC: `<local path>` (copied and verified by `lean_L3\sync_facts.py`).

## Question and answer

The question is how many of the per-class facts of board L0 exist. A fact is the Lean module `Classes_master.C_a_b_c_d`, which proves `classOKStr masterBoard (a, b, c, d) text = true` by `native_decide` (checker run as native code) for the regenerated certificate of the class, after its SHA-256 was found equal to the recorded one.

13704 of 13704 submitted classes have a compiled fact, and 0 classes have a failure.

## Numbers

| item | value |
|---|---|
| classes submitted (12,788 of c1 sweep: arrays 3324842, 3324879, 3324891 and, in short batches, 3324906 to 3324909; 896 of c4 and c5: arrays 3324855, 3324894, 3324897, 3324942; 20 very large classes of c5: 3324882 and, on the long queue, 3324943 to 3324945) | 13704 |
| facts compiled (`status=OK fmt=2`) | 13704 |
| failures (files kept on the cluster) | 0 |
| CPU-hours used by the compiled facts (regeneration and lean) | 1470.5 |
| seconds per fact: median, 90 percent, maximum | 129, 719, 52311 |
| compressed .olean files on the cluster | 33.6 GB |
| array tasks of this production running, pending | 0, 0 |
| facts per hour, from the result files of the last 30 and of the last 10 minutes | 2, 0 |
| first one-hour batch of array 3324842 ended at (of 0 ended so far) | none yet |
| expected end (estimate of 1500 CPU-hours for all submitted classes, less the hours used, at the tasks now running) | no task running |

## Batches and restarts

A task that is killed or times out can be restarted: every class whose result line says `status=OK fmt=2` and whose compressed fact exists is skipped, so only the class that was being compiled is lost. The first 100 batches of the sweep (array 3324842) are about one hour long and were already running when shorter batches were asked for; the 793 pending batches of that array were removed at 14:00 and their classes resubmitted as 3,302 batches of about 17 minutes (arrays 3324906 to 3324909, job group `/l3sweep` with a limit of 40 running tasks, changed by `bgmod -L N /l3sweep`). The arrays of c4 and c5 keep batches of up to one hour, most of them single classes. When all arrays have ended, the classes without `status=OK fmt=2` are collected into one more task file.

## Failures

None.

## Not yet submitted

Board 28/5 (task files in short batches are ready in `<cluster work folder>/l3_facts/rows560`). The 51 classes of L0 without an exclusion fact task are listed in `not_in_ex.txt` in this folder (all handed to the tree agents); the tree facts belong to agents L5 and L1.

## Completion (agent L3, 27 November, 09:20)

All 13,704 facts of board L0 are compiled, with no failed fact and no hash mismatch. The last one ended on the cluster at about 09:13; the production used 1,470 CPU-hours of regeneration and compilation.

All 13,704 facts are on this PC in `<local path>` (83.8 GB), each verified against the SHA-256 of its result line; `facts_master.tsv` lists them with the SHA-256 of the certificate and of the .olean, and `classes_master.txt` lists the classes. The copy loop is stopped (`STOP_SYNC` exists).

The complete index is compiled in `<local path>` (sources `Sq26Lean\Facts\L0ex_0.lean` to `L0ex_137.lean`, `L0ex.lean`, `L0exCover.lean`; compiled modules in `obuild2`): `Sq26.Facts.L0ex.all` has 13,704 classes (`all_length`), `Sq26.Facts.L0ex.run : ExternalRun masterBoard all`, and `Sq26.Facts.L0ex.excluded`. Compiling `L0ex.lean` took 13.0 s with a peak working set of 3.9 GB and a commit charge of 88.6 GB. `#print axioms Sq26.Facts.L0ex.run` shows propext, Classical.choice, Quot.sound and 13,704 axioms `SqCheck.Classes_master.C_a_b_c_d._native.native_decide.ax_1_1`.

The cover test passed: `Sq26.Facts.L0ex.cover_ex_pc : coverOK (all ++ pc51) = true` by `decide +kernel`, where `pc51` is the list of the 51 classes of `not_in_ex.txt`; the file compiled in 69 s and the theorem depends on propext only. The 13,704 classes and the 51 are disjoint and together are the 13,755 classes.
