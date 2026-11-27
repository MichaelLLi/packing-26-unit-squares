# Tree facts for the board L0 = 28107/5000: status of the cluster production (agent L5)

Written by `<local path>` on 27 November 2026 at 03:18 (clock of this PC). Grid folder: `<cluster work folder>/l5_prod`.

## Question and answer

The question is how many of the 51 classes closed by lemma trees have their compiled class module on this PC. A class module is `TreeClass\C_a_b_c_d.olean`; it proves `classTreesFastOK masterBoard (a, b, c, d) D = true` from the facts of its group modules `TreeFacts\C_a_b_c_d_g<j>.olean`, each of which proves `treesCheckFast tc0 items = true` by `native_decide` (the checker run as native code) for a group of statement trees with a common beginning. The certificates are regenerated on the cluster with f1's engine, or taken from agent h1's store, and their SHA-256 are compared with the table of agent e2 before a fact is compiled.

51 of 51 classes are delivered, and 0 classes have a failure.

## Numbers

| item | value |
|---|---|
| classes in the scope | 51 |
| classes delivered (class module on this PC, hashes of all .olean files equal to the cluster's) | 51 |
| classes with a failure (files kept on the cluster in `<cluster work folder>/l5_prod/work`) | 0 |
| classes copied to this PC in this run | 0 |
| seconds of wall time per finished class: smallest, largest | 2191, 1208558 |
| processor hours of the finished classes | 833.4 |
| Grid tasks of this production by state | none listed |

## Classes

| class | stage | status | groups | trees | hashes equal to e2 | seconds: regeneration, group facts, class module | peak MB | delivered |
|---|---|---|---|---|---|---|---|---|
| C_5_8_11_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 617, 2447, 6.84 | 609 | yes |
| C_5_8_16_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 592, 2373, 6.97 | 619 | yes |
| C_5_8_17_22 | one group, regenerated | OK | 1 | 8 | 8/8 | 577, 2192, 7.83 | 605 | yes |
| C_5_11_14_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 785, 3094, 8.53 | 659 | yes |
| C_5_11_17_19 | one group, regenerated | OK | 1 | 8 | 8/8 | 705, 2704, 7.80 | 648 | yes |
| C_5_13_14_22 | several groups | OK | 104 | 29 | 29/29 | 0, 872056, 200.12 | 6922 | yes |
| C_5_14_16_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 713, 2941, 9.12 | 661 | yes |
| C_5_14_17_22 | one group, regenerated | OK | 1 | 8 | 8/8 | 799, 3439, 7.97 | 660 | yes |
| C_5_16_17_19 | one group, regenerated | OK | 1 | 8 | 8/8 | 1158, 12372, 12.24 | 851 | yes |
| C_5_17_19_22 | one group, regenerated | OK | 1 | 8 | 8/8 | 717, 2953, 8.53 | 655 | yes |
| C_7_10_12_14 | one group, regenerated | OK | 1 | 8 | 8/8 | 690, 2960, 7.21 | 643 | yes |
| C_7_10_12_19 | one group, regenerated | OK | 1 | 8 | 8/8 | 582, 2328, 6.48 | 644 | yes |
| C_7_10_13_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 563, 2710, 8.16 | 675 | yes |
| C_7_10_13_18 | one group, regenerated | OK | 1 | 8 | 8/8 | 780, 3282, 8.68 | 669 | yes |
| C_7_10_14_18 | one group, regenerated | OK | 1 | 8 | 8/8 | 777, 3198, 9.06 | 668 | yes |
| C_7_10_16_19 | several groups | OK | 18 | 18 | 18/18 | 0, 158573, 105.55 | 3619 | yes |
| C_7_12_14_15 | one group, regenerated | OK | 8 | 8 | 8/8 | 0, 53827, 41.56 | 1410 | yes |
| C_7_12_14_21 | one group, regenerated | OK | 1 | 8 | 8/8 | 433, 1749, 6.19 | 634 | yes |
| C_7_12_15_19 | one group, regenerated | OK | 1 | 8 | 8/8 | 686, 2877, 8.46 | 644 | yes |
| C_7_12_19_21 | one group, regenerated | OK | 1 | 8 | 8/8 | 453, 1813, 6.02 | 639 | yes |
| C_7_13_15_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 554, 2337, 7.70 | 648 | yes |
| C_7_13_15_18 | one group, regenerated | OK | 1 | 8 | 8/8 | 685, 2869, 7.75 | 653 | yes |
| C_7_14_15_16 | several groups | OK | 49 | 8 | 8/8 | 0, 280057, 99.92 | 3438 | yes |
| C_7_14_15_18 | one group, regenerated | OK | 1 | 8 | 8/8 | 700, 2896, 7.94 | 662 | yes |
| C_7_15_16_19 | several groups | OK | 115 | 50 | 50/50 | 0, 1208216, 342.00 | 11054 | yes |
| C_8_10_11_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 491, 1939, 6.16 | 638 | yes |
| C_8_10_13_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 0, 3034, 8.22 | 696 | yes |
| C_8_10_13_18 | one group, regenerated | OK | 1 | 8 | 8/8 | 677, 3329, 10.19 | 669 | yes |
| C_8_10_14_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 763, 3663, 11.33 | 675 | yes |
| C_8_10_14_18 | one group, regenerated | OK | 1 | 8 | 8/8 | 667, 3128, 7.91 | 682 | yes |
| C_8_10_16_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 485, 1992, 6.44 | 634 | yes |
| C_8_11_15_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 524, 2236, 6.81 | 636 | yes |
| C_8_11_16_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 549, 2297, 6.66 | 630 | yes |
| C_8_15_16_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 574, 2375, 8.39 | 638 | yes |
| C_10_11_14_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 683, 2632, 6.93 | 641 | yes |
| C_10_11_17_19 | one group, regenerated | OK | 1 | 8 | 8/8 | 531, 2095, 7.38 | 634 | yes |
| C_10_12_13_14 | one group, regenerated | OK | 1 | 8 | 8/8 | 718, 3128, 9.41 | 662 | yes |
| C_10_12_13_18 | one group, regenerated | OK | 1 | 8 | 8/8 | 680, 3190, 9.85 | 634 | yes |
| C_10_12_13_19 | several groups | OK | 49 | 41 | 41/41 | 0, 259092, 153.15 | 5170 | yes |
| C_10_12_14_18 | one group, regenerated | OK | 1 | 8 | 8/8 | 633, 2624, 8.71 | 644 | yes |
| C_10_13_14_16 | several groups | OK | 3 | 17 | 17/17 | 0, 14850, 22.49 | 721 | yes |
| C_10_13_14_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 687, 2940, 9.63 | 668 | yes |
| C_10_13_14_18 | one group, regenerated | OK | 1 | 8 | 8/8 | 539, 2115, 7.52 | 641 | yes |
| C_10_13_16_19 | several groups | OK | 3 | 17 | 17/17 | 0, 10773, 18.54 | 700 | yes |
| C_10_14_16_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 581, 2309, 7.40 | 642 | yes |
| C_10_14_16_18 | one group, regenerated | OK | 1 | 8 | 8/8 | 648, 2615, 7.27 | 642 | yes |
| C_11_13_14_15 | one group, regenerated | OK | 1 | 8 | 8/8 | 1008, 3676, 8.62 | 656 | yes |
| C_11_14_15_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 628, 2611, 8.61 | 654 | yes |
| C_11_14_16_17 | one group, regenerated | OK | 1 | 8 | 8/8 | 645, 2556, 7.46 | 636 | yes |
| C_12_13_14_15 | one group, regenerated | OK | 1 | 8 | 8/8 | 999, 4236, 10.76 | 665 | yes |
| C_13_14_15_16 | several groups | OK | 3 | 17 | 17/17 | 0, 18599, 18.36 | 750 | yes |

## Failures

None.

## The table of facts and how to run one fact again

`fact_records.tsv` has one line per fact of every delivered class (445 lines now): the class, the module, its kind (group, exclusion or class), the certificates of the module with corner, group, file name and SHA-256, the SHA-256 and size of the .olean, the cluster job, the host, wall seconds, CPU seconds, peak memory in KB, the first 16 digits of the SHA-256 of the 14 frozen Lean sources as they were on the cluster, and those of the generator `gen_class_facts.py`.

A fact is run again in three steps. (1) Obtain the certificates of its line: a certificate named `c<a>_<b>_<c>_<d>_family_ext_n6_sel<k>_<g>[_<piece>].cert` is regenerated with f1's engine by the command of `regen_tasks.txt` in `<cluster work folder>/l5_prod/keep/<class>/` (for a class in one group) or of `<cluster work folder>/l5_prod/regen_tasks_C_10_12_13_19.txt`; every other certificate is a stored file of agent h1 in `<cluster work folder>/h1/certs`. Compare the SHA-256 with the line. (2) Write a class description (`CLASS`, `PATTERN`, `TREE`, `EXCL` lines; the one used is `<cluster work folder>/l5_prod/keep/<class>/class.desc` for a class with several groups, and `mk_desc.py` writes it for a class in one group) and run `python3 gen_class_facts.py DESC OUT`, which writes `OUT/TreeFacts/<module>.lean`, `OUT/TreeClass/<class>.lean` and the texts `OUT/split/`. The same files are kept in `<cluster work folder>/l5_prod/keep/<class>/`. (3) In `OUT`, with the Lean 4.36.0 build of the frozen sources (`<cluster work folder>/l5_tree_pc2`, libraries `L=.lake/build/lib`), run `LEAN_PATH=$L/lean lean -j 1 -s 1048576 --plugin=$L/libl5tree_SqCheck.so --plugin=$L/libl5tree_SqTreeCli.so --plugin=$L/libl5tree_SqClassTree.so -o X.olean TreeFacts/<module>.lean`; for the class module add the folder of the group .olean files to `LEAN_PATH`. Without the three `--plugin` options the fact is the same and is evaluated by the interpreter, which is much slower. The job scripts are `<local path>` (a class in one group) and `job_gen.sh`, `job_mod.sh`, `job_classmod.sh` (a class with several groups).

`C_10_12_13_19_trees_of_e2.tsv` lists the 109 accepted trees of class (10,12,13,19) in e2's table and says which 41 are used; the other 68 are unused duplicates: a second cover of statement (0,2) by pieces (53), whole trees on the grid of 542 bins (6), and copies in another file format (9). `trees_used.tsv` does the same for every class of the scope: one line for each accepted tree of e2's table, with `used` yes or no, and one line for each used tree that only agent h1 recorded.

## Conversion of the classes with pieces (PIECES_SPEC.md of agent h1, Section 4)

**Roles.** A pattern line of a description lists the marks in the order of `PatTrees.marks`: A SW, A SE, A NW, A NE, B SW, B SE, B NW, B NE, T SW, T SE, T NW, T NE, CSE, CNE, Z. In the keys of h1 and f1 (`role_mark`) this is 0, 3, 6, 9, 1, 4, 7, 10, 12, 16, 14, 18, 22, 24, 15 (`mk_stage.py`, list `PERM` applied to the key order; `mk_desc.py`, list `order`).

**Pieces.** The closed pieces of a class with the same pattern symmetry and role marks become one pattern, whose eight lists hold the whole tree of a statement or its proved pieces; an exclusion piece becomes an exclusion tree. A piece of a statement without containment leaf is put in the list of its statement. Every class module uses `classShapeOK2` and `classTreesFastOK` (own header and own grid per tree).

**Margin.** Every statement tree is checked with the margin `mu = 1/10000`, for both groups; this is f1's margin of LEAF_SPEC.md Section 4, and h1's records hold none. The margin is an input of the leaf test of group 2 only (`SqCheck\TreeCheck.lean`, lines 117, 140 and 145) and does not occur in the statement that a tree proves (`Sel.Stmt`, `Sq26Lean\Tree\Sound.lean`, line 202). An unsuitable margin can therefore only make a fact fail.

**Hashes.** With e2's table of 15:57 on 26 November, every used certificate is listed in the table (541 certificates in 51 classes). The SHA-256 of the file on the cluster is compared with the table before any fact of the class is compiled; the column "hashes equal to e2" above gives the count per class, and for the eight classes with several groups all 197 files were equal. Three certificates of class (7,15,16,19) (statement 1,2, pieces qHHH, qHHL, qHLH) were produced by h1 on this PC and have Windows line ends; they were copied unchanged to `<cluster work folder>/l5_prod/certs/C_7_15_16_19`, and their SHA-256 with these line ends is the one of h1's record and of e2's table.

**The three points that PIECES_SPEC.md marks as not sure.** (1) `InBin` is the closed cone: `lean_final\Sq26Lean\Checker\Defs.lean`, lines 37 to 40, requires `0 ≤ α`, `0 ≤ β` and `1 ≤ α + β` for the direction `α·ua/ra + β·ub/rb`, so an end direction is in the bin and a breakpoint lies in both neighbouring bins. That a direction of the quarter turn lies in a cell, and that a cell inside a range of a tree lies in a bin of that range, are proved in `Sq26Lean\Class2\Cover.lean` (`coverOK2_spec`, line 118) and `Sq26Lean\Class2\Admit.lean` (`viewAdmit_sound`, line 279). (2) `LeafStmt1`, `LeafStmt2W`, `LeafStmt2E` are in `Sq26Lean\LeafInterface.lean`, lines 91, 98 and 107, and their inequalities are `HypH1`, `HypH2`, `HypH3`, `HypG` in `Sq26Lean\CoreLemma\Defs.lean`, lines 98 to 120. I compared them with LEAF_SPEC.md Section 3 line by line on 26 November: (H1a), (H1b), (H1c), (H2a), (H2b), (H3a), (H3b), (G) and the ranges of `s` and `s'` (open interval for both at an east corner, `s'` in the closed interval at a west corner, `m = 1` west and `m = 2` east) are the same. This is a reading, not a machine check, and the Lean proof does not depend on it: `FamEight.side_ge` (`Sq26Lean\Class\SideGE.lean`, line 65) derives the bound from the Lean statements with the Core Lemma proved in Lean, so a difference could only make a tree fact fail. (3) `masterBoard` (`SqCheck\Boards.lean`, line 60) holds the 30 marks as exact fractions; `headerOK` (line 38) compares L, RHO and every mark of a header with it, and `classShapeOK2` (`SqCheck\ClassTrees.lean`, line 301, through `treeHeadOK`, line 274) applies it to every tree of a class. `masterBoard_marks` (`Sq26Lean\Rules\ClassCert.lean`, line 197) proves that these are the marks `masterMarks` of the framework. Thus the equality of the header marks with the master board is part of the `shape` fact of every class module; it is not a comparison of hashes. The test on the headers returned `true` for all eight classes with several groups, which includes `headerOK` for each of their 197 certificates.

## Split variant of five classes

A group module walks its trees in one process. For the groups of whole trees of (5,13,14,22), (7,10,16,19), (7,14,15,16), (7,15,16,19) and (10,12,13,19) a second variant was started at 17:11 on 26 November, in which each of these trees has its own module `TreeFacts.C_a_b_c_d_g0_p<i>`. It is written by `lean_L5d\prod\gen_class_facts_split.py` (SHA-256 4a26c2678e9d4d68), which is L1's generator with the option `GEN_SPLIT`; the frozen Lean sources are unchanged, and every other module of these classes is byte for byte the same in both variants. Both variants run, and the first complete one is delivered: a class is here either with `C_a_b_c_d_g0.olean` or with `C_a_b_c_d_g0_p<i>.olean`, and its class module imports the modules that are here. The column `generator_sha256_16` of `fact_records.tsv` tells which generator wrote each module. The description, the tests and the rule for choosing the variant are in `lean_shared\FinalInterface.md` (section of 17:20).

## Trees checked in pieces

Five single trees have 2.7 to 5.5 million steps after their root cuts: in class (5,13,14,22) the modules g15, g17 and g5, in class (7,14,15,16) the modules g0_p5 and g0_p3. Each of them is also checked in pieces of at most 1,000,000 steps, by separate processes, without changing its certificate. `SqCheck\TreeSplit.lean` (SHA-256 5a33bab23680a174) defines the check of one piece, `pieceCheckFast`, which replays the root cuts and the cuts on the way of the piece with the step function of the walk, takes the children of the splits on the way, and walks the subtree of the piece. `SqCheck\TreeSplitSound.lean` (df406f0fcf61f24e) proves `treeSplit_imp`: a tree all of whose pieces pass this check passes `treeCheckFast`; its axioms are `propext`, `Classical.choice`, `Quot.sound`. For such a tree with module M this folder then holds a data module `M_d`, one fact `M_q<k>` per piece, and the assembly module `M` under the old name, and `manifest\C_a_b_c_d.pieces.txt` lists every piece with its way, its steps and the SHA-256 of its text. The one-process walk of each of these trees runs as well, and the class is delivered in the first variant that is complete. A both-ways test on a tree of 366,619 steps (one walk, and five pieces with assembly) gave the same steps, header, restriction lines and statement; it is in `lean_L5d\prod\split_test\RESULT.txt`. The record is in `lean_shared\FinalInterface.md` (section of 17:45).

Small pieces are checked several at a time: a module `M_b<j>` proves `piecesCheckFast tc0 s0 [p<k>, ...] = true` with one replay of the root cuts, and `piecesCheckFast_imp` (`SqCheck\TreeSplitMany.lean`, SHA-256 6f8a966733e14651, same three axioms) gives the check of each piece of the list. The assembly module takes a piece either from its own module `M_q<k>` or from its bundle. The record is in `lean_shared\FinalInterface.md` (section of 18:30); the test is in `lean_L5d\prod\split_test2\RESULT.txt`.

## Use

`lean_final\tools\mk_ext.sh` has `<local path>` in `LEAN_PATH`, and `lean_final\tools\gen_s26.py` counts a tree class as done when `TreeClass\C_a_b_c_d.olean` exists here. `manifest\C_a_b_c_d.txt` is the output of `gen_class_facts.py` for the class: one line per tree with its group module, its number in the group, corner, group, the number of common cuts, and the SHA-256 and name of the original certificate. `src\` holds the .lean sources of the modules; the certificate texts they include stay on the cluster (`<cluster work folder>/l5_prod/out/src` has the modules, `<cluster work folder>/l5_prod/keep/<class>/split` the texts). `tree_facts.tsv` lists every module with the SHA-256 of its .olean.
