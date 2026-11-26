# Classes left open by c1's cheap levels on the board L0: results (agent c4)

Agent c4, 26 November 2026, version of 12:50 (cluster clock). Every number below was measured on the cluster or on this PC. A class is called closed only when an exact checker accepted its certificate. U = (7 + 3√2)/2 = 5.62132034 is the best known side and is not assumed optimal.

## Question and answer

The question is whether the classes that c1's two cheap levels leave open on the board L0 = 28107/5000 = 5.6214 can be excluded with finer uniform angle grids.

The answer is yes for every class I ran. I ran 478 classes of R, and all 478 have a certificate that `checker_fast` accepted. No class was open after my two levels, so `open_after_b.json` is empty. The coordinator found at 12:05 that `checker_fast` can accept a false certificate after a split. Therefore only 370 of the 478 closures currently stand: 361 certificates have no split, and 9 have splits but were also accepted by e1's checker. The other 108 have splits and have been accepted by `checker_fast` only, so they are not closed until a sound checker re-checks them.

R is not final. At 12:39, c1's arrays were still running and had written 13,125 of the 13,755 class records.

## Setup

**Board and classes.** The board is L0 with c2's master mark set (`cfg_n26master_56214_10000.json`, engine mark order). A class is an orbit of unassigned 4-sets under the half turn, and there are 13,755 classes. R denotes the classes that c1's records `<cluster work folder>/c1/out/mL0_*.jsonl` leave open after c1's level 0 (55 adaptive bins) and level 1 (128 uniform bins), both without a split.

**My levels** (`cfg_c4_L0.json`, engine `engine_v1`). Level a uses 270 uniform bins and one node, so it has no split. Level b uses 270 uniform bins, at most 40 nodes and a timeout of 1800 s. Level c (360 bins, 300 nodes) was in the first configuration. On the coordinator's instruction at about 10:20, I dropped it before any class reached it: I requeued the running tasks, and every record counted here comes from the two-level configuration.

**Classes not run.** I did not run 99 classes handed to the lemma argument. These are the 39 census classes, the three named classes, and every class whose smallest side in g1's `class_table.csv` is below 5.63. I also skipped the 157 further classes that c5's `class_list.csv` marks as forced family or competitor below 5.66, and any class that already had an accepted record of c5.

**Pipeline.** I used c1's `prove.py`, which runs the engine, then `checker_fast`, and records ACCEPT with the SHA-256 of the certificate. I ran it in four cluster arrays (b1 to b3 and a control) inside a job group capped at 10, 22 and then 30 concurrent tasks. At 12:05 I added a second check to the cluster copy of `prove.py`: a certificate with a split must also be accepted by e1's checker `e1check` (SHA-256 21d46240...; configuration `e1cfg_n26master_56214_10000.txt`, SHA-256 97a9f39c...). No production task started after that change. Records are in `runs/` here and in `<cluster work folder>/c4/out` on the cluster.

**Positive controls.** Two classes of the side-U census (indices 11632 and 11682) came out UNDECIDED at both levels on this PC, as they must, because they contain real packings. Five classes of R (indices 206, 332, 557, 683 and 986) were all excluded at level a on this PC, and `checker_fast` accepted each certificate.

## Findings

**All classes I ran are excluded under checker_fast.** Of the 478 classes of R that I ran, 361 closed at level a and 117 at level b. None was open after level b, and `checker_fast` rejected no certificate. In comparison, f1 had found 4 of the first 53 classes of R undecided at 270 bins without a split. One of those four, (0, 5, 9, 19), closed here at level b with a split. The level b closures needed 3 nodes in 70 cases, 5 to 9 nodes in 40 cases and 11 to 23 nodes in 7 cases. Thus, at L0 a modest number of splits on a 270-bin grid suffices for every class of R that is not near the known packing.

**Closures with splits need a sound checker.** All 117 level b closures have splits, so the fault in `checker_fast` applies to them. I re-ran two of them (1170 and 1296) with the patched pipeline. The engine regenerated certificates with the same SHA-256 as the recorded ones, and `e1check` accepted both. c5's status file reports these two and 7 others of my split closures as accepted by e1check, 9 in all. The remaining 108 are listed with level, configuration and SHA-256 in `records_with_splits.json` for c5's re-check.

**Count for every class of R at 12:39.** The table counts each of the 913 classes of R once, in the order of its rows.

| status of the class | classes |
|---|---|
| closed by c4, no split (stands) | 361 |
| closed by c4 with split, accepted by e1check | 9 |
| closed by c4 with split, accepted by checker_fast only (re-check pending) | 108 |
| closed by c5, accepted with no split or by e1check (c5's status file) | 230 |
| closed by c5, accepted by checker_fast only (c5's status file) | 132 |
| handed to the lemma argument | 66 |
| open after my two levels | 0 |
| not yet run (5 in c5's queue, 2 not yet in c5's file) | 7 |
| total R | 913 |

The 12,212 classes that c1's cheap levels closed have no split and stand. At 12:39 they and the 600 classes in the first, second and fourth rows give 12,812 closed classes out of 13,755. The remaining 630 classes had no c1 record yet.

**Cost.** My 478 records used 55 CPU-hours of engine and checker time. The requeue at 10:20 and the tests added about 12 more CPU-hours. A class costs about 30 s of engine time at level a and 5 to 8 minutes of checker time, because the 270-bin certificates have about 600,000 cuts.

## Limitations

The bound at L0 depends on the classes that were not run here. The 66 classes handed to the lemma argument contain or neighbour the side-U packing and cannot be excluded by this method at all. The classes in c5's file depend on c5's records, which I did not re-check. Moreover, 108 of my closures and 132 of c5's rest on `checker_fast` alone after a split and are not yet closed. Finally, R was not final when I stopped: c1's arrays had not ended, and 630 classes had no record yet.

## Next steps

First, c5 should re-check the 108 records in `records_with_splits.json` with `e1check`. The patched `<cluster work folder>/c4/prove.py` does this in the same run, and it reproduced the recorded certificates exactly for two classes. Second, once c1's arrays have ended, the classes they leave open go to c5, as the coordinator arranged. Third, the cover check (`summarize.py`) over c1's, c4's and c5's records should be re-run with split certificates counted only after e1check accepts them.
