# Class-by-class search for a packing of 26 unit squares with side below U

Agent g1, 26 November 2026, final version of 11:55. All numbers are measured by the code in this folder. Sides are floating point unless a sentence says exact.

## Question and answer

The question is whether a search that treats every class of the marks partition separately finds a packing of 26 unit squares in a square of side below U = (7 + 3√2)/2 = 5.62132034355964.

The answer is no. I ran 316,213 starts in the 13,755 classes of the master mark set, of which 85,381 are chains, and 107,090 propagation steps. No converged result has a side below U − 10⁻⁹. Among 75,974 stored configurations, 24 have a reported side below U − 10⁻⁹, all with a residual violation above 10⁻⁹; the exact rational check of the 40 smallest reported sides gives exactly valid sides between U + 3.3·10⁻¹⁰ and U + 1.2·10⁻⁶.

42 classes contain a packing of side U. They include all 39 classes of the coordinator's census, and the best configuration of each lies in the known side-U family with a deviation below 10⁻⁹. Every one of the 216 classes with a best side between U and 5.66 has an active class condition, so none of these sides comes from a free local optimum. The remaining 13,497 classes have best sides above 5.66.

The null result is strong for the 126 classes below 5.64 and weak for a generic class. A chain from the marks reaches U in 14.7 per cent of the chains in classes that contain it, and a generic class has received three such chains, which miss an optimum of that accessibility with probability 0.62.

## Setup

**Classes.** The master mark set has 30 marks in six staggered rows of five (`c1_exclusion/cfg_n26master_56214_10000.json`, board side L0 = 5.6214, marks indexed in increasing (y, x)). For a board of side S the marks are shifted by (S − L0)/2 in both coordinates. The own norm of a square is the maximum norm in its own frame. In a packing every square is assigned the mark nearest to its centre in its own norm; four marks stay unassigned, and the class of the packing is this set of four marks up to the half turn of the board. There are 13,755 classes.

**Class-constrained minimiser.** `clsearch.cpp` minimises the side S over the centres and angles of the 26 squares subject to non-overlap, containment in [0, S]², and two class conditions for each square: its own mark lies within own-norm distance 1/2 of its centre, and no unassigned mark is nearer to its centre than its own mark. For a packing these conditions are equivalent to "the nearest mark of every square is its own mark", with ties allowed as in the definition of the classes. The class side is the smallest side reached under these conditions; it is an upper bound on the true minimum over the class. The engine is derived from `a2_search/sqpack.cpp` (penalty continuation, then an augmented-Lagrangian polish). A result is converged if the largest overlap or wall violation and the largest class violation are below 10⁻⁹; otherwise it is a penalty result with an accuracy of about 10⁻³.

**Runs.** A single descent starts every square at its mark with a jitter of 0.1 and one of eight angle patterns. A chain is a start followed by 150 rounds or more; each round perturbs the configuration, descends again under the class conditions and accepts the result if its side is not more than 2·10⁻³ above the current one. A chain from the marks starts with a single descent. A chain from the library starts from the best configuration stored for the class. A propagation step starts a class from the best configuration of a neighbouring class (one unassigned mark moved to an adjacent mark), with the squares re-matched to the marks by a minimum-cost assignment.

**Stages.** (1) 16 single descents per class (220,080). (2) Four propagations, after stages 1, 3, 5 and 9 (10,297, 44,268, 28,306 and 24,219 steps). (3) One chain from the library in each of the 11,869 classes that had a configuration. (4) Chains from the marks until every class has three (41,265 chains). (5) Halving level 1: the 3,000 classes of smallest side, two chains of 300 rounds from the library and two chains from the marks each. (6) Level 2: the 600 classes of smallest side, four chains of 600 rounds from the library and eight from the marks. (7) Level 3: the 200 classes of smallest side, four chains of 1,000 rounds from the library and sixteen from the marks. (8) 32 more chains from the marks in each of the 126 classes below 5.64. (9) Runs for the coordinator's lists: c1's three near-packings, the 53 classes open at L0, the three row-set classes. (10) A polish of the stored configuration of every class that was still a penalty result (two passes, 17,789 polishes).

**Effort per class.** The table gives the counts for each class. Every class has at least 19 starts and at least three chains from the marks. The 126 classes below 5.64 have at least 61 chains from the marks and 11 from the library; the classes of rank 127 to 200 have 29 and 11; those of rank 201 to 600 have a median of 13 and 7; those of rank 601 to 3,000 a median of 5 and 3; the others have 3 chains from the marks and a median of one from the library (1,745 classes have none from the library). Propagation steps are not counted per class.

**Measures.** A hit is a start or chain whose polished side is within 10⁻⁶ of U with violations below 10⁻⁶. The census classes are the 39 classes in which the coordinator found a side-U packing among 11,710 configurations of the earlier unconstrained search. The family deviation of a configuration is reviewer d1's r_free (`d1_lemma_review/d1_census.py`): the smallest uniform tolerance on centres and angles, over the 8 symmetries and all assignments of the 15 core squares, within which the configuration matches the side-U family with free slides. A configuration is called a perturbation of the family if its deviation is at most 0.035, the radius of the hand-proved lemma, and a different arrangement otherwise.

**Compute.** the cluster, five single-core slots, about 19 CPU-hours; two local threads.

## Findings

**No packing below U.** No converged result has a side below U − 10⁻⁹. `exact_all.py` applies the exact rational check (smallest dilation at which all 325 pair conditions and 104 wall conditions hold, then the exact test (2S − 7)² < 18) to the 40 smallest reported sides, converged or not. The exactly valid sides lie between U + 3.3·10⁻¹⁰ and U + 1.2·10⁻⁶, and the exact test fails for all of them. Thus the reported sides below U are tolerance artifacts.

**The classes at U contain packings of side U to 50 digits.** I polished 19 of the 42 best configurations at U with 50 digits (`polish_mp.py`). In 17 the contact equations converge to a residual below 10⁻⁴⁰ and the side equals U to at least 40 digits; in two the iteration stopped at a residual of 10⁻¹³. All 19 keep their nearest-mark class, with a margin between the nearest and the second nearest mark of 2.7·10⁻⁸ to 10⁻². This includes class (5, 8, 17, 22), which the earlier search had not met. The other 23 configurations were not polished for lack of time.

**Positive control.** All 39 census classes are rediscovered. A single descent rarely reaches U: 13 of 9,984 dedicated descents in census classes (0.13 per cent) and one of 624 in the sweep. A chain from the marks reaches U in 184 of 1,248 dedicated chains (14.7 per cent; class rates between 0 of 32 and 20 of 32, median 3 of 32), and in 377 of the 2,562 chains that the sweep ran in the 42 classes at U (14.7 per cent, every class hit). After the first propagation 37 census classes were at U, and after the first chains from the library all 39 and the three others. The set of classes at U did not grow afterwards: none of the more than 50,000 later chains in other classes ended at U.

**Class landscape.** The counts of classes by smallest side are 0 below U, 42 within 10⁻⁶ of U, 57 in (U, 5.63], 159 in (5.63, 5.66] and 13,497 above 5.66. The smallest side is converged in 11,765 classes; the 1,990 penalty results are all above 5.68. The three classes at U outside the census are (5, 8, 17, 22), (8, 10, 14, 17) and (7, 12, 14, 21). The sides of the 126 classes below 5.64 did not change in the last 4,032 chains from the marks, and level 3 changed one side by 8·10⁻⁵. In contrast, the sides above 5.66 are loose: the second pass of chains from the marks lowered the stored side by more than 10⁻³ in 4,998 classes, with a median gain of 0.056, and level 2 moved two classes below 5.66. Above 5.66 the sides have quartiles 5.733, 5.789 and 5.896.

**Family split of the classes below 5.64.** The table lists the 18 distinct sides. Each side is shared by classes that differ only in the marks of loose squares.

| side | side minus U | classes | family deviation | best configuration |
|---|---|---|---|---|
| 5.621320 | 0 | 42 | 1.0·10⁻¹¹ to 8.0·10⁻¹⁰ | family, 8 to 10 tilted squares |
| 5.621571 | 2.504·10⁻⁴ | 28 | 5.0·10⁻⁴ to 1.6·10⁻³ | family |
| 5.621578 | 2.58·10⁻⁴ | 1 | 6.1·10⁻⁴ | family |
| 5.624689 | 3.37·10⁻³ | 3 | 0.059 | different, nine squares at 41.6° to 44.6° |
| 5.625986 | 4.67·10⁻³ | 9 | 0.014 | family |
| 5.626630 | 5.31·10⁻³ | 10 | 0.016 | family |
| 5.628987 | 7.67·10⁻³ | 3 | 0.012 | family |
| 5.629325 | 8.00·10⁻³ | 3 | 0.0092 | family |
| 5.630361 | 9.04·10⁻³ | 1 | 0.0090 | family |
| 5.630535 | 9.21·10⁻³ | 6 | 0.026 | family |
| 5.632572 | 1.13·10⁻² | 3 | 0.035 | family (at the tolerance) |
| 5.632640 | 1.13·10⁻² | 3 | 0.036 | different (just above the tolerance) |
| 5.633609 | 1.23·10⁻² | 3 | 0.023 | family |
| 5.634264 | 1.29·10⁻² | 1 | 0.11 | different |
| 5.636808 | 1.55·10⁻² | 1 | 0.029 | family |
| 5.637896 | 1.66·10⁻² | 1 | 0.10 | different |
| 5.639216 | 1.79·10⁻² | 7 | 0.033 | family |
| 5.639292 | 1.80·10⁻² | 1 | 0.10 | different |

In total, below 5.64 there are 42 classes at U, all in the family, 75 classes above U whose best configuration is a perturbation of the family, and 9 whose best configuration is a different arrangement. Between 5.64 and 5.66 there are 43 perturbations of the family and 89 different arrangements. All 216 classes between U and 5.66 have at least one square whose own mark is tied with an unassigned mark; among the 42 classes at U, three have such a tie in the stored configuration and 39 have none. Thus every class side between U and 5.66 is forced by a class condition, and the split describes the best configuration found in a class, not every configuration of the class. `class_table.csv` gives the deviation and the pattern for each class below 5.66 (number of tilted squares, symmetry, slides of the corner, column and arm squares, or the tilt angles of a different arrangement).

**The value U + 2.504·10⁻⁴.** 28 classes have this side, and in all of them the same square is tied. In every side-U packing of the family the tilted square with centre (U/2 − 1/2, U/2) at 45°, or its image under the half turn with centre (U/2 + 1/2, U/2), has own-norm distance 0.497591 to mark 12 and 0.496884 to mark 16 (respectively marks 17 and 13). The difference is 7.07·10⁻⁴ = 0.001/√2, because the two marks are 0.999 apart in x while the square is 1 wide, so that the centre of the square is 5·10⁻⁴ to the left of their midpoint. This square therefore takes mark 16 (or 13), and mark 12 (or 17) is unassigned in the classes at U. The 28 classes are those in which the same square must take mark 12 (or 17) while mark 16 (or 13) is unassigned. For that the quantity x − y of its centre must grow by 5·10⁻⁴ relative to the marks. In the best configurations the square has moved by (+2.55·10⁻⁴, −2.45·10⁻⁴) relative to the marks, the whole tilted block is turned to 45.029°, the packing touches all four walls, and the side is U + 2.5039·10⁻⁴, half of the required change of x − y. One possible explanation is that half of the displacement comes from the slack of the larger container, in which a square that follows the far wall moves by half the increase of the side relative to the marks, and the other half from the turn of the block by 5·10⁻⁴ radians; I measured the factor and did not derive it. Thus these packings are deformed members of the family (deviation 5·10⁻⁴), not translated side-U packings.

**The same classes with the marks held at their L0 positions.** I repeated the minimisation of the 28 classes with marks that do not shift with the side (`clsearch_sh.cpp`), for the four corners of the L0 board at which the square [0, S]² can be anchored. With the anchoring at the lower left or upper right corner the sides are U + 2.5035·10⁻⁴ to U + 2.5043·10⁻⁴. With the other two corners they are U + 1.934·10⁻⁴ in the favourable orientation and U + 4.2·10⁻⁴ to U + 4.5·10⁻⁴ in the other. No class reaches U, and the smallest side, 5.621514, exceeds L0 by 1.1·10⁻⁴. Thus these 28 classes are not classes at U under either convention, and the search finds no packing of theirs inside the L0 board.

**Comparison with c1 (boards 561/100 and 281/50).** The four classes that c1's sample left open are the four sampled classes with the smallest class side: (8, 10, 16, 17), (10, 13, 14, 17) and (5, 8, 17, 22) contain a side-U packing, and (5, 13, 14, 16) is one of the 28 classes at U + 2.504·10⁻⁴. Every sampled class that c1 closed has a class side of at least 5.649. Thus the open classes are open because they are within 0.0016 of feasibility at these boards.

**c1's near-packings.** From each of the three configurations in `c1_exclusion/runs/candidates` I ran 256 descents and 64 chains under the class conditions. For (5, 8, 17, 22), 306 of the 320 runs ended at U and none below; for (10, 13, 14, 17), 295 ended at U and none below; for (5, 13, 14, 16), none ended at U and 274 ended at U + 2.504·10⁻⁴. With all runs, the three classes have 408, 740 and 408 starts and the same smallest sides. Thus the near-packings are the side-U packing, or its tie variant, compressed to the board 5.61.

**Classes open at L0 (list of 08:30, 53 classes).** Their smallest sides lie between 5.7131, in class (0, 9, 11, 15), and 6.0000; 49 of the 53 are converged, none is at U and none is at or below L0 = 5.6214. 52 of the classes have at least 51 starts, of which at least 35 are chains from the marks, and 34 have in addition 8 chains of 600 rounds from the library; one class has 31 starts. Thus the search places every class of this list at least 0.09 above L0, with the reservation that sides above 5.66 are loose upper bounds.

**The three row-set classes at board 5.60.** Before c1 closed them, the smallest converged sides under the class conditions of the row mark set were 5.7852, 5.8363 and 5.8261 for (0, 9, 19, 20), (0, 9, 19, 28) and (0, 9, 19, 29), at least 0.185 above 5.60.

**Second control.** I imposed the class conditions on agent a2's best configuration in each of the 37 classes that a2 met above U. Only 11 of these configurations satisfy the class conditions unchanged, because the covering property of the marks ends at side 5.637. In 32 classes my class side is smaller than the side reached from a2's configuration, in three it is equal within 10⁻⁶, and in two it is larger (by 2.6·10⁻⁴ against an unconverged reference, and by 1.6·10⁻²). Thus, in the five classes in which a2's arrangement is at least as good as anything else I found, the sweep reached it in three. The table includes the a2-derived configurations where they are the best.

**Calibration of the null result.** The measured rate of a chain from the marks is 14.7 per cent per chain, both in the dedicated run and in the sweep. With n such chains in a class, the probability that all miss an optimum of that accessibility is 0.853ⁿ: 0.62 for the three chains of a generic class, 0.45 for five, 0.13 for thirteen, 0.010 for 29 and below 10⁻⁴ for 61. The class rates are unequal, so the pooled rate is optimistic for the less accessible classes. The table gives the same probability for the median class rate (3 of 32), for the smallest non-zero class rate (1 of 32), and averaged over the 39 measured class rates, three of which are zero.

| chains from the marks in the class | classes with at least this many | pooled rate 14.7% | median class 9.4% | least accessible 3.1% | average over the 39 class rates |
|---|---|---|---|---|---|
| 3 | 13,755 | 0.62 | 0.74 | 0.91 | 0.68 |
| 5 | 3,048 | 0.45 | 0.61 | 0.85 | 0.56 |
| 13 | 651 | 0.13 | 0.28 | 0.66 | 0.33 |
| 29 | 252 | 0.010 | 0.058 | 0.40 | 0.17 |
| 61 | 126 | below 10⁻⁴ | 0.002 | 0.14 | 0.10 |

A packing without symmetry lies in four classes, its images under the reflections of the board, so the search has four such sets of chains; with three chains in each of four classes the pooled miss probability is 0.15 and the average over the class rates is 0.35. These figures use only the chains from the marks. The chains from the library and the propagation add chances that I can calibrate only through the second control, where three of five known arrangements were reached. For comparison, agent a2's unconstrained engine reaches U in 62 per cent of its chains, and agent g2 measured 0.147 and 0.212 per cent per chain for the records of n = 28 and n = 29; thus the class conditions do not make a given optimum easier to find per chain, and what they add is that every class is visited.

## Limitations

The search is heuristic, and a class side above U does not prove that the class has no packing below U. The calibration is measured on the side-U family; a better optimum may have a smaller basin inside its class than the least accessible census class, and nothing here bounds that from below. For a class outside the 3,000 of smallest side the miss probability of the chains from the marks is 0.62 at the pooled rate, so the sweep does not exclude a small-basin optimum in a generic class.

The sides above 5.66 are loose upper bounds: a further chain still lowers one side in three by more than 10⁻³. The counts below 5.66 can therefore grow, as they did by two classes in the last stages. The 1,990 penalty results are not verified packings.

The family split uses a tolerance of 0.035 on a deviation that varies continuously above U. Six classes below 5.64 lie within 0.002 of the threshold (deviations 0.0348 and 0.0365), and between 5.64 and 5.66 the median deviation is 0.038; the table gives the deviation so that another threshold can be applied. The split refers to the best configuration found, and a class at U can contain other configurations outside the family that the search did not find.

The factor one half in U + 2.504·10⁻⁴ is measured and not derived. The 50-digit polish covers 19 of the 42 classes at U. The row mark set is valid only for boards up to 5.60, so I did not repeat the sweep with it. Propagation steps are not counted in the per-class effort.

## Next steps

The lower-bound side can treat the 42 classes at U and the 75 classes above U with a family perturbation as the domain of the lemma, and the 9 classes below 5.64 with a different arrangement, together with the 89 between 5.64 and 5.66, as the classes to exclude at fine angle grids; all of the latter are forced by ties, which suggests that their exclusion can use the tie condition directly.

A stronger test of the generic classes needs about ten times the present effort: 13 chains from the marks per class bring the pooled miss probability to 0.13, at about 25 cluster CPU-hours. A cheaper polish (a Newton step on the active set) would let every chain be polished and remove the penalty results.

The final list of classes open at L0 can be sorted with `class_table.csv` as it stands; classes of that list with fewer than about 60 starts deserve the treatment that the 53 classes received.

## Files

- `class_table.csv`: one row per class. Columns: class_id, u1 to u4 (unassigned marks, engine order), starts, chains, smallest_side, converged, side_U_family, source, single_descents, chains_from_marks, chains_from_library, chain_rounds, polish_only_starts, smallest_converged_side, family_deviation, arrangement. Regenerate with `make_class_table.py`.
- `classes_below_5.64.csv`: the 126 classes below 5.64 sorted by side, same columns. `best/`: one file per such class (line 1 the side, then 26 lines "x y theta").
- `final_library.pkl`, `final_library_converged.pkl`: the best configuration of every class (all results, converged only).
- `clsearch.cpp` (engine), `clsearch_sh.cpp` (variant with marks at fixed positions), `propagate.py`, `prop_worker.sh`, `finish_worker.sh`, `job_sweep.sh`, `job_seed.sh`, `job_level.sh` (cluster jobs), `mklib.py`, `mkseeds.py`, `mkfail.py`, `g1lib.py`.
- `family.py` (family split), `verify_exact.py` and `exact_all.py` (exact check; output `runs/exact_all.txt`), `polish_mp.py` (50-digit polish; output `runs/atU_mp.txt`), `ctrlstat.py`, `compare_a2.py`, `inject_a2.py`.
- `runs/` (local run files), `grid/` (run files and libraries copied from `<cluster work folder>/g1` on the cluster). No cluster job of mine is running.
