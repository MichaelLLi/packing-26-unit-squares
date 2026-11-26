# Classes just above the best known side: what closes them (agent c5)

Version of 14:26 on 26 November 2026. Every number is measured in this folder or on the cluster. A class is called closed only if a sound exact checker accepted its certificate and the USED set is disjoint from the unassigned set. At 12:24 the coordinator found that c1's `checker_fast` can accept a false certificate after a split (a defect of its cache, not of the rules of `SPEC.md`). Therefore a certificate without a split counts when `checker_fast` accepted it, and a certificate with at least one split counts only when e1's independent checker `e1check` accepted it; from 12:27 `e1check` is the checker of record for everything. Every other statement is floating point. U = (7 + 3√2)/2 = 5.62132034 is the best known side and is not assumed optimal. L0 = 28107/5000 = 5.6214 is the board.

## To pick up this work

All work of agent c5 is in `c5_competitors` and on the cluster in `<cluster work folder>/c5`; `bjobs -A | grep c5` lists the arrays of agent c5 that still run. At 14:25 no array of agent c5 is left on the cluster: the last far classes (array `c5g60`), the exact check of (7,10,14,16) (array `c5lp3`) and the seven classes closed again for the manifest (array `c5x7`) have ended, and their records are in `runs/grid_g60.jsonl`, `runs/grid_lp3.jsonl` and `runs/grid_x7.jsonl`. The loop `farloop2.sh` on the login node <CLUSTER>, which submitted the classes that c1's sweep left open, is stopped (log `<cluster work folder>/c5/logs/farloop.log`); nothing of agent c5 runs on a login node. To refresh every status file, run in this folder, with `python` as `python`: `bash sync.sh`, `bash fetch_rstatus.sh`, `python update_status.py`, `python make_manifest.py`, `python l0_status.py`, `python write_text.py HH:MM`, `python write_text2.py HH:MM`, `python fill_results.py`. They rewrite `class_list.csv`, `records/closed_c5.jsonl`, `recheck_manifest.csv`, `L0_status.csv` and this file. A class counts as closed only if its certificate has no split or e1check accepted it; `README.md` has the details.

## Recipe for a near-feasible configuration (for agents h1 and f2)

The slack of a class is its smallest known side minus L0. Two grids close what uniform grids of 270 to 808 bins leave open, and both have accepted certificates.

**cluster 1, fixed bands (`b3`).** Bins of 1/9 degree on [0, 3], [40, 50] and [87, 90] degrees, 1/3 degree on [3, 8], [35, 40], [50, 55] and [82, 87], 2/3 degree elsewhere; 284 bins; `c5lib.make_grid(["bands", 65536, ...])`, the full specification is in `ladder_GL.json`. It needs no trial run and suits a family arrangement, whose squares sit near 0 and 45 degrees. It closes classes that keep nearly every angle bin of every tile at 270 uniform bins: seven with one node (26 to 44 seconds for the engine, 360 to 442 seconds for the checker) and ten with trees of 3 to 9 nodes. A similar grid with 316 bins (`b1`) closes the tightest class of the list, slack 0.0033, with one node (38 and 460 seconds). The grid does not cover a square at another angle, such as the inner square of h1's piece at 31 to 36 degrees; for that, add a band of 1/9 degree at those angles, or use grid 2.

**cluster 2, refined on the stuck node.** It closes located classes at slacks from 0.0033 to 0.0091 with 342 to 480 bins.

1. Run one node at 270 uniform bins (or on `b3`) with `engine_c5v1` or later (c1's `engine_v2` plus diagnostic output: the `LIVE` lines give, per tile, the runs of live angle bins of the stuck root node, the `CLIVE` lines of `engine_c5v3` those of the smallest stuck node of a tree).
2. Call a tile located when its live bins cover at most 15 degrees in total. Cut into three equal parts every bin that is live for a located tile, and the bin on each side of such a run. Leave all other bins as they are. This is `c5lib.refine_grid(grid, live, factor=3, located_deg=15, pad=1)`; the result is an explicit list of breakpoints with denominator 2^20 that contains the old breakpoints.
3. Run the node again on the refined grid. Repeat step 2 if it is still stuck, with a smaller threshold for "located" (6, 2.5, 1, 0.5 degrees), so that only the tiles that are really pinned get the finer bins.

The grid is then fine only at the angles that the squares of this node can still take. With one refinement the engine needs 29 to 93 seconds for one node, against 228 seconds at 810 uniform bins, and the checker 400 to 960 seconds.

**How far down it reaches.** The needed bin width shrinks about in proportion to the slack, and the bin count grows slowly. I raised the board toward the side of class (8,13,15,18), 5.624689, with the marks shifted with the board, and ran the ladder `b3`, then step 2 with thresholds 6, 2.5, 1 and 0.5 degrees. The table gives the first level at which one node excludes the class (floating point, cut depth 5·10⁻⁵, no exact check, boards without a verified core property).

| slack to the board | bin width where located tiles live | bins | engine s for that node |
|---|---|---|---|
| 0.0033 (the board L0) | 1/9 degree | 284 to 458 | 27 to 67 |
| 0.0024 | 1/27 degree | 438 | 54 |
| 0.0016 | 1/27 degree | 500 | 74 |
| 0.0008 | 1/81 degree | 674 | 166 |
| 0.0004 | 1/81 degree | 710 | 196 |
| 0.0002 | 1/243 degree | 956 | 351 |
| 0.0001 | 1/729 degree | 1,220 | 654 |
| 0.00005 | 1/729 degree | 1,396 | 913 |

**Limits.** First, more nodes at 270 uniform bins do not replace finer bins: on the class of slack 0.0033, 300 nodes with probing end at a node whose domains are all below 0.0065, and 40 nodes without probing exclude no leaf. Second, the class of slack 0.0033 is at the edge of what bins of 1/9 degree can do: one node excludes it at 810 uniform bins, on `b1`, `b2` and on grid 2, and leaves it undecided at 808 uniform bins; the propagation stops by itself after 11 to 17 sweeps in these runs, and a smaller cut depth does not change the verdict at 360 or 540 bins. If a node stays stuck, cut the bins once more. Third, a class with no located tile at the root gives grid 2 nothing to refine; use grid 1 there, with splits. Fourth, probing (16 trial slices per node) is slow when the domains are wide: on the three loose classes of the 27.6-degree pattern, 270 bins with probing ran for more than nine minutes without a verdict, and 270 bins without probing excluded them with 5 to 11 nodes in 94 to 120 seconds. Split without probing first. Fifth, a class far from feasibility does not need 270 bins: 128 uniform bins with up to 60 nodes close far classes with a checker time of 115 seconds at the median, against 272 seconds at 270 bins with one node.

## Question and answer

The question is which classes just above U hold an arrangement different from the known packing, and what angle grid excludes them on the board L0.

The answer has four parts. First, almost none of them holds a different arrangement. Of the 216 classes with smallest known side between U and 5.66, 203 are the known family with one to four squares forced by a class condition, and 13 hold a different arrangement; all 13 are at least 0.030 above L0. Second, exclusion closes the list: all 187 classes with smallest known side between 5.62469 and 5.66 187 are closed with sound evidence at 14:25: 166 by a certificate without a split and 21 by a tree that e1check accepted. No class of the list is left in the re-check. The three classes at slack 0.0033 are closed by one-node certificates, and 13 of the 13 competitor classes are closed. No certificate was rejected by either checker, and no ladder on the list ended undecided. Third, I found no class whose smallest side lies between U and L0. Below the list, the 29 forced-family classes at U + 2.504·10⁻⁴ lie 1.7·10⁻⁴ above L0, and exclusion with one node reaches most of them: 20 are closed by one-node certificates, 0 more are excluded by the engine with the exact check running, and 9 keep every bin at the root, were undecided and stay with the lemma trees. Fourth, at the coordinator's request from 11:25, I also ran the far classes that c1's cheap levels left open and c4 had not reached: 562 far-class ladders have finished at 14:25 and each ended with an accepted certificate (488 at `u128` with up to 60 nodes, 55 at `u270` with one node, 15 at `u270` with splits, 4 on `b3`). R has 967 classes at 14:25 (c1's sweep has seen 13,755 of 13,755): 916 closed with sound evidence (250 by c4, 443 by c5, 223 by both), 51 handed to f2 and not closed, 0 open in a queue.

## Setup

**Classes.** The 13,755 classes of the master mark set on the board L0 (`cfg_n26master_56214_10000.json`). The smallest known side of a class is the column `smallest_side` of g1's table (`g1_class_search/class_table.csv`). It is an upper bound on the true minimum over the class. In the version of 11:31, 258 classes have a smallest known side below 5.66: 42 at U, 29 at U + 2.504·10⁻⁴ (one of them at U + 2.57·10⁻⁴), and 187 between 5.62469 and 5.66. The 187 are my list; the version of 09:46 had 185 of them.

**Release test.** For each of the 216 classes above U, I dropped the class conditions and minimised the side from g1's configuration with the unconstrained sequential-LP minimiser of a2 (f1's copy), and compared the result with the family role by role (d1's census routine). A class is called forced family if the released configuration returns to side U within 10⁻⁶, and competitor if it stays more than 10⁻⁴ above U (`classify.py`, `runs/classify.json`).

**Exclusion.** c1's engine; c1's exact checker `checker_fast` until 12:27 and e1's exact checker `e1check` (SHA-256 21d46240...) from then on, for the reason given at the top. `engine_c5v1.cpp`, `engine_c5v2.cpp` and `engine_c5v3.cpp` are c1's `engine_v2.cpp` plus diagnostic output lines; they change no cut, no split and nothing in the certificate format. A level is an engine, an angle grid and a node limit. The grids are: `u270` and `u128`, 270 and 128 uniform bins on the quarter turn; `b3` and `b1`, the fixed bands of the recipe; `u270+x3`, grid 2 of the recipe. A ladder is a list of levels that stops at the first accepted certificate. All timings are for one core of the cluster, engine and checker in the same task.

**Located and loose.** After the propagation of the root node at 270 uniform bins, the classes fall into two groups with nothing between them: located classes keep 8 to 31 per cent of the 26 × 270 tile bins, and loose classes keep 83 to 100 per cent.

**Far classes.** R is the set of classes that c1's cheap levels (55 and 128 bins, one node) leave open on L0. c4 runs R from the front of its batches; from 11:25 I ran the classes of R in no batch of c4, the tail of c4's pending lists, and every class that c1's sweep left open afterwards, with the ladder `ladder_GLF.json`: `u128` with up to 60 nodes (first level from 11:43), `u270` with one node, `u270` with up to 150 nodes, `b3` with up to 150 nodes, `b3` with up to 600 nodes and probing. `L0_status.csv` has one line per class of R.

**Compute.** 20 single-core cluster slots from 10:00, 35 from 11:04, 45 from 11:25; two local threads for small tests.

## Findings

**Of the 98 classes that g1 labels "different" below 5.66, 86 are the known family.** In these 86 classes the released configuration returns to side U with family deviation 0.000. In the class of smallest side, (8,13,15,18) at 5.62469 = U + 0.0034, all 15 core squares match the family within 0.013 in the centre, and one arm square is rotated by 0.059 rad because its own mark is tied with an unassigned mark (`pictures/class_8_13_15_18.png`). One possible explanation for g1's label is its threshold of 0.035 on the deviation, which a single forced rotation exceeds. The 118 classes that g1 labels "family" above U give 117 forced family and one competitor. Thus the tightest classes are family classes with a forced square, and their sides are set by the class condition.

**Thirteen classes hold a different arrangement, all are at least 0.030 above L0, and all thirteen are closed.** Seven hold the pattern with 12 to 18 squares tilted by 27.6 degrees. Four hold local optima of a2, pushed up to 5.658 by the class conditions. (5,17,18,19) releases to a local optimum at 5.6335852 that lies within 0.023 of the family and is not in a2's list, and (7,13,16,22) to one at 5.6545108. The table gives the cheapest level that closed each. The nine one-node certificates are accepted by `checker_fast` and the four trees by e1check; the checker seconds in the table are those of the first check, with `checker_fast`. Pictures of the first eleven are in `pictures/`.

| competitor class | class side | released side | level that closes it | bins | nodes | engine s | checker s |
|---|---|---|---|---|---|---|---|
| (9,10,19,20) | 5.6513 | 5.6506972 | `u270`, splits without probing | 270 | 7 | 97 | 1,098 |
| (8,10,19,20) | 5.6515 | 5.6506292 | `u270`, splits without probing | 270 | 5 | 120 | 1,088 |
| (8,10,19,21) | 5.6515 | 5.6506292 | `u270`, splits without probing | 270 | 11 | 94 | 964 |
| (12,14,15,17) | 5.6518 | 5.6506292 | `u270`, one node | 270 | 1 | 27 | 314 |
| (10,12,14,17) | 5.6518 | 5.6506292 | `u270`, one node | 270 | 1 | 21 | 289 |
| (7,13,16,21) | 5.6538 | 5.6506292 | `u270`, one node | 270 | 1 | 20 | 282 |
| (8,13,16,21) | 5.6538 | 5.6506292 | `u270`, one node | 270 | 1 | 15 | 226 |
| (12,14,15,16) | 5.6580 | 5.6352307 | `u270`, one node | 270 | 1 | 20 | 254 |
| (11,14,15,16) | 5.6587 | 5.6326762 | `u270`, one node | 270 | 1 | 19 | 288 |
| (11,12,14,15) | 5.6587 | 5.6326762 | `u270`, one node | 270 | 1 | 25 | 300 |
| (5,17,18,19) | 5.6589 | 5.6335853 | `u270`, one node | 270 | 1 | 20 | 276 |
| (10,12,16,19) | 5.6589 | 5.6468645 | `u270`, one node | 270 | 1 | 25 | 319 |
| (7,13,16,22) | 5.6595 | 5.6545108 | `u128`, splits without probing | 128 | 3 | 10 | 94 |

**The competitor optima of the unconstrained search lie inside family classes.** The seven local optima of a2 between 5.6287673 and 5.6398151 fall, in each of their symmetric images, into classes whose smallest known side is U or U + 2.504·10⁻⁴ (`runs/a2classes.json`); for example 5.6287673 lies in (8,10,13,18), (7,13,15,17), (13,14,15,16) and (5,16,17,19). Thus the class split does not separate these arrangements from the family, and the lemma trees of those classes have to remove them by exclusion leaves.

**270 uniform bins with one node close the located classes with slack above about 0.009.** Of the 187 classes, 128 have `u270` with one node as their cheapest accepted level. Every located class with slack of 0.0112 or more closed there, one of the seven located classes with slack 0.0090 to 0.0091 closed, and no class with a smaller slack closed. The engine takes 13 to 80 seconds and the checker 210 to 620 seconds per class.

**Twenty-five classes of the list are loose, and the banded grid or a small tree closes all of them.** Their slacks are 0.0052 to 0.038, so the slack does not explain them. Seven close on `b3` with one node, ten on `b3` with trees of 3 to 9 nodes, seven at `u128` with trees of 3 to 13 nodes and one at `u270` with a tree. One possible explanation for the seven is that at bins of 1/3 degree the first cuts of the corner and wall squares are too weak to start the chain of pushes, while bins of 1/9 degree near 0 and 45 degrees start it.

**The refined grid and the banded grids close the located classes down to a slack of 0.0033.** All three classes at 5.62469 are closed: (8,13,15,18) with 458 bins (67 seconds, checker 747 seconds) and also on `b1` with 316 bins (38 and 460 seconds), (8,14,15,18) with 480 bins, (8,13,15,17) with 460 bins. All 19 classes with slack 0.0046 to 0.0052 and all 13 with slack 0.0076 to 0.0091 are closed, with 270 to 434 bins. In contrast, (8,13,15,18) is undecided with one node at 270, 360, 540 and 808 uniform bins (23, 50, 122 and 268 seconds), and one node excludes it at 810 uniform bins (228 seconds). Thus the class sits at the limit of bins of 1/9 degree, and the gain of the banded and refined grids is cost, not strength: the same verdict for one fifth of the engine time.

**Exclusion with one node reaches the classes at U + 2.504·10⁻⁴.** The ladder is `b3`, then three refinements on the stuck root node with located thresholds 6, 2.5 and 1 degrees, at cut depth 5·10⁻⁵; it ends with bins of 1/243 degree where the located tiles live. 20 of the 29 classes are closed by one-node certificates (no split; the control of this level on three side-U classes passed), with 764 to 1052 bins. (7,14,16,21) was undecided at 662 bins with the thresholds 6, 2.5 and 1 and closed at 1,052 bins when the threshold stayed at 2.5 degrees. Nine classes keep every bin at the root on `b3` and were undecided with one node: (10,13,14,16), (7,15,16,19), (7,10,16,19), (10,13,16,19), (5,13,14,22), (11,13,14,15), (7,14,15,16), (10,14,16,18), (13,14,15,16). These nine stay with the lemma trees. The table lists the closed classes; the checker is `checker_fast` (42 to 106 minutes per certificate) for the tasks that started before 12:27 and e1check for the later ones. This agrees with the raised-board table of the recipe, in which one node excludes a class down to a slack of 5·10⁻⁵. I scanned the root node of 29 of the 29 classes on `b3` and on `b3` refined once (`runs/grid_ls.jsonl`); the width of the tenth smallest tile box of the stuck root does not predict the outcome: (10,13,16,18), which closed, has 0.082. For the loose classes I tried trees with refinement on the smallest stuck node (`ladder_LOWL.json`, six classes, two to four rounds, up to 976 bins); all rounds were undecided and I stopped them. A second tree ladder with a higher split weight on the angle (`ladder_LOWW.json`, up to 200 nodes, refinement on the smallest stuck node) ran on three loose classes until I stopped it at 13:37: (13,14,15,16) and (7,15,16,19) were undecided at 284 bins with 82 and 85 nodes and at 322 bins with 200 nodes, and (10,14,16,18) was undecided in six rounds from 284 to 798 bins with 74 to 91 nodes (engine lines in `logs/lw_final.txt`). h1 reports that three of the loose classes hold two mirror arrangements, which explains why their root node is not located. Thus the lemma trees are needed at this side only for the nine classes that keep every bin at the root.

| class | bins | cuts | certificate MB | engine s | checker s |
|---|---|---|---|---|---|
| (10,13,16,18) | 764 | 2,135,099 | 88.2 | 268 | 3,325 |
| (11,13,14,16) | 774 | 2,250,077 | 93.4 | 422 | 3,667 |
| (10,11,13,19) | 776 | 2,373,942 | 98.7 | 236 | 2,512 |
| (10,11,13,14) | 782 | 2,439,750 | 101.4 | 240 | 2,602 |
| (5,11,13,14) | 818 | 2,668,446 | 110.9 | 307 | 3,288 |
| (5,11,13,19) | 820 | 2,618,823 | 108.8 | 300 | 3,121 |
| (5,13,16,19) | 834 | 2,514,429 | 104.3 | 281 | 3,203 |
| (5,13,14,16) | 836 | 2,652,485 | 110.0 | 378 | 3,510 |
| (8,10,13,16) | 932 | 2,572,758 | 106.9 | 226 | 2,861 |
| (5,13,19,22) | 938 | 2,883,135 | 119.7 | 477 | 4,730 |
| (7,16,19,21) | 940 | 2,662,318 | 110.5 | 324 | 4,151 |
| (5,8,13,16) | 940 | 2,626,003 | 109.1 | 297 | 3,476 |
| (5,8,13,22) | 948 | 2,565,494 | 106.6 | 330 | 3,489 |
| (8,11,13,15) | 960 | 2,744,860 | 114.5 | 244 | 2,885 |
| (8,10,11,13) | 960 | 2,718,261 | 113.1 | 253 | 2,932 |
| (8,11,13,16) | 966 | 2,493,340 | 103.5 | 307 | 3,556 |
| (7,10,14,16) | 972 | 3,284,399 | 136.6 | 806 | 6,378 |
| (8,13,15,16) | 986 | 2,819,118 | 117.1 | 306 | 3,648 |
| (5,8,11,13) | 992 | 2,895,545 | 120.3 | 293 | 3,624 |
| (7,14,16,21) | 1052 | 3,274,114 | 136.7 | 628 | 993 |

**Far classes close at 128 bins with a few nodes.** Of the 562 far-class ladders that have finished, 488 closed at `u128` with 1 to 35 nodes (engine 19 seconds at the median; checker 120 seconds with `checker_fast`, 22 seconds with e1check), 55 at `u270` with one node (19 and 272 seconds; these started before the 128-bin level was put first), 15 at `u270` with up to 15 nodes and 4 on `b3`. None ended undecided. Most of the 128-bin certificates are trees, so they count only through e1check (the re-check below, or e1check as checker of record from 12:27). Three side-U control classes stay undecided at `u128` with 60 nodes. Thus the classes that c1's 128 bins leave open with one node close at the same 128 bins with a few splits, at less than half the cost of 270 bins.

**Cost per level.** The table lists the accepted certificates of all my runs by level; the checker time is that of the checker that ran in the task, `checker_fast` before 12:27 and e1check after, so the rows of the levels with splits mix the two. The checker is the main cost: 19.2 of the 21.8 CPU-hours behind the closure of the 187 classes (median 332 seconds per class, largest 1,398 seconds). The largest certificate on the list has 44.1 MB (480 bins, 1.06 million cuts); the certificate of (10,13,16,18) at U + 2.504·10⁻⁴ has 88.2 MB (764 bins, 2.14 million cuts). The largest memory of a task that closed a class of the list is 1.3 GB; the largest of any finished task is 3.9 GB (a control run at 1,496 bins).

| level | accepted certificates | bins | nodes | engine s, median (max) | checker s, median (max) | certificate MB, median (max) |
|---|---|---|---|---|---|---|
| `u128`, up to 60 nodes | 488 | 128 | 3 to 35 | 19 (133) | 112 (629) | 10 (30) |
| `u270`, one node | 193 | 270 | 1 | 20 (73) | 279 (525) | 18 (25) |
| `u270`, up to 150 nodes, no probing | 18 | 270 | 3 to 15 | 68 (304) | 474 (1,098) | 21 (39) |
| `u270+x3`, one node | 28 | 342 to 480 | 1 | 60 (93) | 693 (961) | 36 (44) |
| `b3`, one node | 6 | 284 | 1 | 34 (44) | 390 (442) | 28 (29) |
| `b3`, up to 80 nodes, no probing | 1 | 284 | 3 | 46 (46) | 417 (417) | 24 (24) |
| `b3`, up to 150 nodes, no probing | 4 | 284 | 1 | 32 (47) | 396 (491) | 29 (29) |
| `b3`, up to 600 nodes with probing | 19 | 284 | 1 to 15 | 92 (308) | 489 (711) | 29 (33) |
| `b1`, one node | 2 | 316 | 1 | 35 (38) | 435 (460) | 31 (32) |
| `b2` (bands of 1/18 degree), one node | 1 | 428 | 1 | 67 (67) | 759 (759) | 43 (43) |
| `b3` refined three times, one node, cut depth 5e-5 | 20 | 764 to 1052 | 1 | 303 (806) | 3,400 (6,378) | 110 (137) |
| 360 uniform bins, one node | 2 | 360 | 1 | 53 (55) | 580 (607) | 26 (27) |
| 540 uniform bins, one node | 1 | 540 | 1 | 141 (141) | 1,280 (1,280) | 41 (41) |

**The certificates with a split were regenerated and re-checked with e1check, and all were accepted.** `checker_fast` can accept a false certificate after a split, so its verdict on a tree is not evidence. I regenerated every such certificate from the manifest (recorded engine, grid and level), compared its SHA-256 with the record and ran e1check on it (`recheck.py`, records `runs/rc_*.jsonl`). At 14:25, 438 of my split certificates are re-checked: 438 have the recorded hash and are accepted by e1check. Of c4's closed records, 342 have no split and 108 have one; 108 of the 108 are re-checked, and 108 have the recorded hash and are accepted. The trees have 1 to 17 splits; e1check needs 22 seconds at the median for a 128-bin tree, against about 115 seconds for `checker_fast`. Thus, in these runs, the defect of `checker_fast` let no false certificate through as far as e1check can tell. From 12:27 every ladder of mine uses e1check as the checker of record. No split certificate of mine is left without a re-check. As a second, independent check I also sent my certificates without a split through e1check: 226 of 246 are done at 14:25, and 226 have the recorded hash and are accepted.

**Controls.** Classes that contain a real side-U packing must stay undecided. (7,10,13,17), (12,13,14,15), (5,14,16,17) and (10,14,16,17) stay undecided at all four levels of the ladder `u270`, `+x3`, `+x3`, `+x2` (270 to 1,496 bins). (7,10,13,17), (12,13,14,15) and (5,14,16,17) stay undecided on `b3` with one node, on `b3` refined, on `b3` and `u270` with 600 nodes and probing, on `b1`, on 540 uniform bins with and without probing, on `u128` with 60 nodes, and on `u270` and `b3` with 80 to 150 nodes without probing. The checker rejects all four corrupted copies of the certificate of (6,12,15,19) at 362 bins (a cut moved deeper, a cut reversed, a cut replaced by "empty", wrong reason data) and accepts the unmodified file; the same holds for the certificate of (7,9,12,15) at 270 bins. The control of the lower-end level, `b3` refined three times with cut depth 5·10⁻⁵, passed: the same three side-U classes are undecided at all four levels, up to 1,066, 950 and 948 bins (records `runs/grid_ctl5.jsonl`). Three certificates regenerated on this PC have the SHA-256 recorded on the cluster after CR LF is replaced by LF, one of them made with `engine_c5v3` against a record made with `engine_c5v1`. c1's `summarize.py` reads `records/closed_c5.jsonl` and counts every record as closed.

## Limitations

The smallest known sides are upper bounds from a heuristic search, so the slack of a class can be smaller than stated. The release test is a local minimisation in floating point; it shows which optimum a configuration belongs to and proves nothing about the class. The refined grids are specific to a class, because they are built from its stuck node; the record of each closed class therefore carries its explicit breakpoints. The certificates are not stored; each record keeps the SHA-256 of the checked file and everything needed to regenerate it (`records/README.md`). Two checkers are behind the closures: `checker_fast` for the certificates without a split and e1check for those with a split. The Lean checker has not seen any of them, and e1check has seen the certificates without a split only as far as the re-check above has run. The raised-board experiment is floating point, and those boards have no verified core property; it measures the reach of the method and proves nothing. No class of the list stayed open, so the search from surviving nodes (Task C) was not needed for the list; `survseed.py` was tested on two stuck nodes of classes that closed later.

## Incidents

At 09:57 a bare `python3` on the cluster login node, which is a wrapper there, submitted job 3324467 to the queue `long`; it ended within seconds. At 10:39 I cancelled my own production array 3324473 by mistake while moving its pending tasks to a longer ladder, because a pattern matched every element; five running tasks were lost and rerun. Three times I had more tasks running than my limit: 28 against 20 for about three minutes after 10:00, 36 or 37 against 35 for about two minutes after 11:12, and up to 63 against 45 between 11:43 and 11:47. The cause of the third was my balancing script, which gave one array the slots that later arrays already used; I replaced it. I was again above my limit for one to two minutes at 12:09 (55 of 45) and at 12:28 (67 of 60), each time when a new array started before the limits of the others had come down. At 13:28 I replaced the loop on the login node, which would have ended at 13:50, by one that ends by itself when c1's sweep is complete and the far queue is empty (`farloop2.sh`); the first attempt to stop the old loop failed because the connection had reached the other login node, and I stopped it by its process id from the right node. That loop ended by itself at 14:06:31, after the last far task had ended. At 13:57 the account was at its limit of 150 running tasks with about 4,160 pending, and my last two arrays did not start; I moved them to the head of the pending queue with `btop` (the six far classes, for which the coordinator had given priority, and behind them the seven classes that the coordinator asked me to close again for agent L3), and they ran between 14:00 and 14:04. Some far classes were closed by c4 and by me; the coordinator had accepted such duplicates. Until 12:27 my pipeline trusted `checker_fast` on trees; the re-check with e1check repaired this, and it found no certificate that had to be withdrawn.

## Status at handback, cost estimate and open classes

**Status at 14:25.** List (187 classes between 5.62469 and 5.66): 187 closed with sound evidence, 0 with a tree in the e1check re-check, none undecided. Classes at U + 2.504·10⁻⁴: 20 closed, 0 excluded by the engine with the exact check running, 9 left to the lemma trees. Far classes: R has 967 classes at 14:25 (c1's sweep has seen 13,755 of 13,755): 916 closed with sound evidence (250 by c4, 443 by c5, 223 by both), 51 handed to f2 and not closed, 0 open in a queue. In all, `records/closed_c5.jsonl` has 757 classes closed by agent c5 with sound evidence, and `records/pending_split_c5.json` has 0 with a tree that only `checker_fast` accepted.

**Cost estimate.** Closing the 187 classes of the list took 21.8 CPU-hours for the records that closed them (engine 2.6, checker 19.2), median 332 seconds per class. With the levels in their final order (128 bins with splits first, then 270 bins, then the banded and refined grids) and e1check as checker I estimate a second pass at 10 to 15 CPU-hours; this is an estimate, not a measurement. All finished tasks of agent c5 together, including tests, controls, the far classes, the re-checks and the runs that have ended at U + 2.504·10⁻⁴, sum to 112.9 CPU-hours at 14:25, of an allowance of 1,200. A class at U + 2.504·10⁻⁴ costs about 1.2 CPU-hours with `checker_fast`. A far class costs about 30 CPU-seconds at 128 bins with e1check.

**Classes that I could not close.** None on the list. Outside the list: the 42 classes at side U cannot be excluded on this board, because they contain a packing of side U; nine classes at U + 2.504·10⁻⁴ keep every bin at the root and were undecided.
