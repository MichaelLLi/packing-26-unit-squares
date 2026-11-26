# f1_endgame: pilot of the containment step for the classes that contain a side-U packing

Written on 26 November 2026, 09:05. The numbers are those of `tables.md`, `class_table.md` and `summary.json`, which `collect.py` regenerates from the per-run records. `LEAF_SPEC.md` specifies the certificates so that a second checker can be written.

## Question and answer

The question is whether, on the board of side L0 = 28107/5000, every node of a class that contains a side-U packing can be closed either by exclusion or by containment in the domain of the Core Lemma, at what cost, and what the nodes that stay open look like. U = (7 + 3 sqrt 2)/2 is the side of the best known packing and is not assumed optimal. An open node may hold a neighbour of the known family or a configuration of a different kind, so I minimised the side from every kind of open node.

The answer depends on the containment leaf. With the leaf of the brief, in which every core tile lies inside one verified product region of the lemma, the step does not close: for the most frequent class (7,10,13,17), 59 of the 83 region constraints are proven at tolerance 0.035, and 300,000 further nodes per open constraint prove none of the other 24. With a leaf that verifies the hypotheses of Theorem 1 directly on the node, one corner and one group of hypotheses at a time, the same class closes with 212 nodes and 266 CPU-seconds, and its eight trees pass an exact check. In this second design 38 of the 39 classes close at the floating-point level (304 trees), and 5 of them are closed at the exact level so far. Class (10,12,13,19) is not closed: seven of its eight statements are closed at the floating-point level (six trees directly, one by 34 sub-problems), and the eighth is closed except for the sub-domain in which the inner square of the south-west corner is rotated by 0.54 to 0.63 rad (angle bins 92 to 107 of 270). From 3,361 starts in open nodes of all kinds and in the root domain of that class, the local minimisation reached side U in the known family or packings with side at least U + 0.011. No start gave a side below U.

## Setup

The board is [0, L0]^2 with L0 = 5.6214, and the 30 marks are those of c1's file `cfg_n26master_56214_10000.json`. A class is the set of four unassigned marks up to the half turn. The 39 classes that contain a side-U packing come from the 11,710 side-U configurations of the search in their 8 images (93,680 images). My census on the board L0 gives the same 39 classes with the same counts as the coordinator's engine-order file. The coordinator's first file uses the mark order of c2's set, in which rows 2, 4 and 6 run from large x to small x; after reversing these rows it gives the same classes, and as written it does not.

The core is the set of 15 squares of the lemma, and a role is one of its 15 named positions. A pattern of a class is a board symmetry together with a map from roles to marks. All runs use my copy of c1's engine (`engine_f1.cpp`, generated from the unmodified copy by `patch_engine.py`); the propagation rules are c1's. The angle grid is described by its bin width, and K is the number of bins on the quarter turn.

I compare two provers. In the region design, an instance N(T, rho, delta) of Theorem 2 is written in board coordinates as 83 region constraints: one per edge of each core tile's polygon and one angle window per core tile. A region constraint is proven when the engine excludes its closed complement, given the constraints proven before. When all 83 are proven, every family of the class lies in the region. In the hypothesis design, the hypotheses of Theorem 1 are split into eight statements per class: for each of the four corners, group 1 is (H1) and group 2 is (H2), (H3), (G) with common parameters s, s'. Each statement has its own search tree on the whole class. A node is closed by an exclusion leaf when propagation empties a tile, and by a containment leaf when a floating-point interval evaluation shows that the statement holds on the product of the tile domains of the node. The eight closed trees together give all hypotheses of Theorem 1 for every family of the class, and Theorem 1 then bounds the side of the packing's own container by U from below (`LEAF_SPEC.md`, Section 1). In both designs a node at the depth limit is an open node, and a survivor is an open node or the node at which the budget ran out.

The metrics are the number of region constraints proven, the numbers of exclusion leaves, containment leaves and open nodes, node counts and CPU seconds. A control is a side-U packing of the class given to the engine as a placement: a node that contains it must keep it after propagation and must not be excluded. The local minimisation of the side is the sequential linear programming of agent a2 (a copy of `slp_polish.py`), preceded by a quadratic penalty phase when the start has large overlaps. I report the side S reached, the residual overlap v, and S + 6 v, which is a2's conservative estimate of a feasible side.

## Findings

The hypothesis design closes the most frequent class. For class (7,10,13,17) at bin width 0.0058 rad (K = 270) all eight trees close, with 212 nodes in total, 107 containment leaves, 3 exclusion leaves, no open node and 266 CPU-seconds. The largest tree has 93 nodes. In a run with 500 control packings drawn at random from the 14,451 images of the class, all 500 end in containment leaves in each of the eight trees, and no control is lost in any node. Thus, at the floating-point level, every family of squares that satisfies the class conditions on the board satisfies the hypotheses of Theorem 1, and the lemma gives side at least U for every packing of this class.

The same class passes an exact check at two bin widths. I wrote each tree to a certificate, ran c1's exact checker extended by a containment-leaf line (`checker_f1.cpp`), and verified the statement on the exact tile domains of every containment leaf with rigorous arithmetic (`leafcheck.py`). At K = 270 the checker accepts all 3,847,274 cuts and the 3 exclusion leaves of the eight trees, and all 107 containment leaves are verified. At K = 180 it accepts 4,106,899 cuts and 76 exclusion leaves, and all 895 containment leaves are verified. The certified margins are at least 1e-4, and the checker takes 2,327 to 3,041 seconds per class. Ball arithmetic left 20 of the 821 leaves of the two largest trees undecided, because ball products are wider than interval products; interval arithmetic with exact end points verifies all of them. On 10,300 points sampled in containment leaves, d1's formulas for the hypotheses hold at every point. This establishes that the closure of this class does not depend on rounding in the engine or in the leaf test. The checker extension and the leaf verifier are mine and have not been reviewed.

The region design does not close the same class with the verified tolerances. At tolerance 0.035 (instance family_ext, K = 270) the engine proves 59 of the 83 region constraints by propagation at the root and none of the other 24 with 300,000 nodes each (7.3 million nodes and 3,989 CPU-seconds in total). At tolerance 0.02 (wide_ext, K = 236) it proves 50 and leaves 33 open, and a region of tolerance 0.01 with the same slide ranges gives the same count. No open problem contains a control packing, and no control is lost. The open constraints at 0.035 are 14 of the 15 angle windows and 10 position constraints, among them the four that keep a corner square against its wall.

| tolerance of the region (class (7,10,13,17), bin width about 0.006) | status of the region | proven of 83 | open | open constraints |
|---|---|---|---|---|
| 0.01 | inside wide_ext | 50 | 33 | angles and positions of all role kinds |
| 0.02 | verified (wide_ext) | 50 | 33 | the same |
| 0.035 | verified (family_ext) | 59 | 24 | 14 angle windows, 10 positions |
| 0.06 | hypothetical | 73 | 10 | angle windows only |
| 0.10 | hypothetical | 79 | 4 | angle windows of the four arms |
| 0.15 | hypothetical | 81 | 2 | angle windows of two arms |
| 0.20 | hypothetical | 83 | 0 | none |

A region of tolerance 0.20 would close at this bin width, and the lemma cannot supply it. With hypothetical regions (not verified, slide ranges of wide_ext) all 83 constraints are proven at the root at tolerance 0.20. The verified product regions stop at 0.036, because d1 exhibits a pose at tolerance 0.037 at which a hypothesis fails, and the 15-square statement is false at tolerance 0.098. Thus the region design needs a tolerance about five times larger than any product region of the lemma.

Finer angle bins help both designs, and they do not close the region design. For the hypothesis design on class (7,10,13,17), two of the eight trees do not close at bin width 0.0117 within 900 seconds each; from 0.0088 on all close, and at 0.0029 every tree closes at its root. For the region design at tolerance 0.035, 44 constraints are proven on my first grid, 59 at K = 270 and 73 at K = 540. At K = 808 I ran the 24 problems open at K = 270: 19 are proven at the root, and the angle windows of the four arms and of one inner square stay open. One possible explanation is that the engine represents a square in an angle bin by the intersection of all its rotations in the bin, which is smaller than the square by about 0.35 times the bin width at each corner. A near-family configuration that is infeasible by less than the sum of these losses along a diagonal chain cannot be excluded at that bin width, whatever the size of the position boxes.

| bin width (rad) | K | hypothesis design: trees closed | nodes | containment leaves | exclusion leaves | CPU s | region design at 0.035: proven of 83 |
|---|---|---|---|---|---|---|---|
| 0.048 away from 0 and pi/4, 0.0117 near them | 60 | not run in this form | | | | | 44 |
| 0.0117 | 136 | 6 of 8 | 3,741,499 | | | 1,861 | |
| 0.0088 | 180 | 8 of 8 | 1,934 | 895 | 76 | 156 | |
| 0.0070 | 226 | 8 of 8 | 672 | 325 | 15 | 151 | |
| 0.0058 | 270 | 8 of 8 | 212 | 107 | 3 | 266 | 59 |
| 0.0044 | 360 | 8 of 8 | 26 | 17 | 0 | 279 | |
| 0.0029 | 540 | 8 of 8 | 8 | 8 | 0 | 697 | 73 |
| 0.0019 | 808 | | | | | | 19 of the 24 open at K = 270 (the other 59 not rerun) |

The survivors of the region design are neighbours of the known family. At the node where the budget ran out (depth 92 to 100), every tile of an open problem lies in a box at most 0.012 wide, 0.002 in the median problem, and in one or two angle bins. In the problem that places a corner square off its wall, the corner square and the inner square above it are displaced by 0.034, the centre of the plus by 0.013 along the diagonal, and the centre and two arms are rotated by 0.012 to 0.023 rad. The configuration of box centres has largest overlap 0.004, so it is not a packing. I started the local minimisation from 1,074 such configurations (three per open problem; six classes at both verified tolerances, the hypothetical tolerances, and the first grid). All of them reach a packing in the slide family with side U to within 1.2e-10 and residual overlap below 4e-9; the smallest value of S + 6 v - U is +3.6e-15. One possible explanation of why the engine keeps them is the one of the previous paragraph: my estimate from the inequality of Theorem 1 at the box centres is that these configurations exceed side U by about 0.01, which is of the order of the losses of the angle bins. Thus these survivors need the lemma or finer bins, and they are not candidates for a better packing.

Survivors with rotated squares occur in class (7,10,13,17) only at the two coarsest bin widths, and none minimises below U. On the first grid the hypothesis design left open nodes in which an inner square is rotated by about 15 degrees next to a column square at the end of its slide, or an inner square is displaced by 0.06 to 0.08 and an arm is rotated by 0.1 rad. From 75 starts in such nodes and in the two trees that did not close at bin width 0.0117, 64 reach the slide family at side U, one reaches a packing with side U + 0.0454 and ten reach packings with side U + 0.1001 or U + 0.1002. At K = 270 propagation removes these nodes.

In 38 of the 39 classes all eight trees close directly. At K = 270 these 304 trees have 3,708 nodes, 1,828 containment leaves and 178 exclusion leaves, and cost 9,480 CPU-seconds; the median class costs 210 seconds and 98 nodes, and eleven classes need at most 20 nodes. All 468 control packings of these classes end in containment leaves in every tree, and none is lost. The table of the next section lists every class. The region design on the five next most frequent classes behaves like the first class: 61 to 66 of 83 constraints are proven at tolerance 0.035 and 50 to 54 at 0.02.

The exact check has been run on 43 trees of 6 classes at K = 270: all eight trees of (7,10,13,17), (10,14,16,17), (12,13,14,15), (5,14,16,17), (7,10,13,18), and 3 trees of (8,10,13,17). In total the checker accepts 21,141,277 cuts and 6 exclusion leaves, and 351 containment leaves are verified; with the eight trees of the first class at K = 180 this is 51 trees, 25,248,176 cuts and 1,246 containment leaves. All trees checked so far are proved; none was rejected. The check of the remaining classes is queued on the cluster (last section).

Three classes are not located by root propagation, and one of them does not close directly. After root propagation at K = 270, in 36 classes the core tiles keep a median of 14 to 26 of the 270 angle bins and the centre of the plus lies in a box at most 0.021 wide. In classes (10,12,13,19), (5,16,17,19) and (7,12,14,15) the core tiles keep nearly all bins, and the centre of the plus keeps 93 to 270 bins and a box 0.45 to 0.76 wide. The last two classes close with 42 and 60 exclusion leaves and 564 and 1,265 CPU-seconds. In class (10,12,13,19) six trees close directly (306 nodes, 109 exclusion leaves, 47 containment leaves, 1,414 CPU-seconds, about 4.5 seconds per node), and the two trees of group 2 at the south-west and south-east corners do not: the first stopped at 600 seconds with 98 per cent of the measure not reached.

A split into sub-problems closes the south-east tree of that class and most of the south-west tree, and one sub-domain of that tree stays open. I split each of the two trees into 12 sub-problems by the region constraints of the corner square (angle window) and of the inner square (angle window and four edges). Ten sub-problems of each tree close, most of them at their root. The two in which the inner square is rotated out of its window were split again into 12 ranges of angle bins each. For the south-east tree all 24 close; with the first split this is 34 sub-problems, 1,230 nodes, 625 exclusion leaves, 7 containment leaves and 3,406 CPU-seconds. For the south-west tree 22 of the 24 close, and the two with the corner square in its window and the inner square rotated by 0.41 to 0.66 rad stop at 1,500 seconds each with about 400 nodes, 99.9 per cent of the measure not reached and no containment leaf. I split each of these two into 4 ranges of 5 or 6 bins. 5 of the eight close by exclusion (1,175 nodes, 590 exclusion leaves, 2,777 CPU-seconds; the range of bins 86 to 91 alone needs 449 nodes and 1,092 seconds); the 3 ranges not closed (bins 92 to 97, bins 98 to 102, bins 103 to 107) stopped at 1,500 seconds each with 584 to 929 nodes and no open leaf. A fourth split of the bins 92 to 113 into single bins is running on the cluster: the one sub-problem finished at the time of writing, bin 92, closes by exclusion with 199 nodes in 590 CPU-seconds. In the nodes where the unfinished runs stopped, the inner square is rotated by 28 to 34 degrees, displaced by 0.18 to 0.21 in both coordinates, touches the left wall and rests on the corner square, which sits in the corner; almost all other tiles keep nearly all angle bins. No control packing lies in any of these sub-problems except the one that imposes all constraints, which contains all 15 controls and closes at its root.

The open part of class (10,12,13,19) shows no packing below U. From 60 starts drawn in the boxes of the node where the first budget ran out, one reaches the slide family at side U, 57 reach packings with sides between U + 0.034 and U + 0.38, and two do not reach a packing. From 474 starts drawn in the 4 nodes with the rotated inner square where unfinished runs stopped, 452 reach a packing, none of them in the slide family, and the smallest side is U +0.030. From 1,678 starts drawn in the root domain of the class, 1,601 reach a packing: ten in the slide family at side U, and the others with side at least U + 0.011. This class is the place where a configuration of a different kind would show, and the search from its domain finds none below U.

Each class has one pattern. In the census every image of a class is matched to the catalogue by exactly one pattern, up to the reflection that maps the catalogue core to itself. The 39 classes use three board symmetries (11, 10 and 18 classes) and 12 distinct maps from roles to marks; the maps differ in the marks of one or two arms and of one column square. The eleven loose squares own the other assigned marks (18 distinct sets over the classes). The largest slides in the census are 0.319 for corner squares, 0.621 for column squares and 0.226 for arms.

The controls behave as required. The interval evaluation of the hypotheses holds on the box of the reference instance at tolerance 0.036 and fails at 0.037, holds on all slide pieces of family_ext, wide_ext and wide_isotropic, fails at b2's two exact counterexamples, and holds at 1,673 of 1,673 sampled packings (`hyptest.py`). The map from board tiles to roles agrees with an evaluation in the catalogue frame, which uses the symmetry code of the census, on 611 test configurations for the three symmetries; 307 of them violate a hypothesis (`hypmap_test.py`). With the marks of two arms exchanged, the two trees that use those arms do not close and have no containment leaf, and the other six close as before; with a wrong board symmetry none of the eight trees closes. In the region design with a hypothetical region whose slide ranges are too short, the eight constraints whose complements contain a control packing all stay open after 20,000 nodes, with no control lost.

Most classes that c1 left open after its cheap levels at L0 are excluded by root propagation alone at a finer bin width. c1 sent a partial list of 53 such classes, none of them in the census. I ran one node of my engine copy on 53 of them at bin width 0.0058 (K = 270; the cheap levels of c1 use 128 bins). 49 are excluded at the root (floating point). For (0,7,10,28) and (0,12,13,22) I wrote the root exclusion as a certificate in the format of c1 (270 bins, no split) and ran the exact checker, which accepts both (480,725 and 425,585 cuts, 489 and 504 seconds of checking). The other 4, (0,7,13,22), (0,17,22,24), (1,4,10,20), (0,5,9,19), keep a root domain in which every tile keeps nearly all angle bins (median 270 of 270), so they are not located. From 120 starts drawn in these root domains, 112 reach a packing, none in the slide family, and the smallest side is U +0.073; no start gives a side below U. One possible explanation of the exclusions is the one given above for the region design: the loss of an angle bin at a corner is proportional to the bin width. Thus a root run at a finer bin width is a cheap first step for the classes that c1 reports as open, and the classes that keep a root domain are the ones to examine.

## The 39 classes

Hypothesis design at K = 270 (floating point), and the state of the exact check at the time of writing. "Queued" means that the trees are in the cluster job named in the last section.

| class (unassigned marks) | images in census | pattern | trees closed (of 8) | nodes | containment leaves | exclusion leaves | CPU s | exact check at K = 270 |
|---|---|---|---|---|---|---|---|---|
| (7,10,13,17) | 28902 | P1 | 8 | 212 | 107 | 3 | 266 | 8 of 8 trees proved |
| (12,13,14,15) | 21752 | P2 | 8 | 100 | 53 | 1 | 396 | 8 of 8 trees proved |
| (5,14,16,17) | 6196 | P3 | 8 | 138 | 72 | 1 | 300 | 8 of 8 trees proved |
| (10,14,16,17) | 5868 | P4 | 8 | 20 | 14 | 0 | 277 | 8 of 8 trees proved |
| (7,10,13,18) | 5648 | P5 | 8 | 182 | 94 | 1 | 347 | 8 of 8 trees proved |
| (8,10,13,17) | 4812 | P6 | 8 | 236 | 116 | 6 | 301 | 3 of 8 trees proved |
| (11,14,15,17) | 4324 | P4 | 8 | 100 | 51 | 3 | 303 | queued |
| (8,10,13,18) | 2836 | P7 | 8 | 156 | 73 | 9 | 185 | queued |
| (7,13,15,17) | 1990 | P1 | 8 | 146 | 76 | 1 | 167 | queued |
| (10,12,13,14) | 1790 | P2 | 8 | 118 | 61 | 2 | 223 | queued |
| (10,12,14,18) | 1412 | P2 | 8 | 96 | 49 | 3 | 193 | queued |
| (8,10,14,18) | 1288 | P7 | 8 | 158 | 76 | 7 | 198 | queued |
| (10,11,14,17) | 1030 | P4 | 8 | 14 | 11 | 0 | 185 | queued |
| (5,11,14,17) | 1008 | P3 | 8 | 92 | 49 | 1 | 219 | queued |
| (10,13,14,17) | 682 | P6 | 8 | 154 | 77 | 4 | 206 | queued |
| (10,12,13,19) | 634 | P2 | 7 (one by sub-problems); one open in part | 3,047 | 74 | 1488 | 18,618 | 48 of its certificates proved (direct trees none yet), rest queued |
| (5,16,17,19) | 614 | P3 | 8 | 142 | 33 | 42 | 564 | queued |
| (7,12,14,15) | 572 | P8 | 8 | 260 | 74 | 60 | 1265 | queued |
| (11,14,16,17) | 464 | P4 | 8 | 14 | 11 | 0 | 224 | queued |
| (8,15,16,17) | 400 | P9 | 8 | 66 | 36 | 1 | 122 | queued |
| (10,13,14,18) | 294 | P7 | 8 | 78 | 43 | 0 | 156 | queued |
| (7,10,14,18) | 252 | P5 | 8 | 174 | 88 | 3 | 215 | queued |
| (8,11,15,17) | 170 | P9 | 8 | 68 | 37 | 1 | 152 | queued |
| (7,12,15,19) | 152 | P8 | 8 | 14 | 11 | 0 | 262 | queued |
| (7,13,15,18) | 126 | P5 | 8 | 148 | 76 | 2 | 213 | queued |
| (5,14,17,22) | 78 | P10 | 8 | 124 | 60 | 6 | 246 | queued |
| (7,10,12,14) | 70 | P8 | 8 | 52 | 29 | 1 | 189 | queued |
| (8,10,16,17) | 58 | P9 | 8 | 14 | 11 | 0 | 131 | queued |
| (5,8,16,17) | 58 | P11 | 8 | 106 | 55 | 2 | 156 | queued |
| (8,11,16,17) | 42 | P9 | 8 | 12 | 10 | 0 | 161 | queued |
| (8,10,11,17) | 38 | P9 | 8 | 12 | 10 | 0 | 139 | queued |
| (5,8,11,17) | 36 | P11 | 8 | 78 | 39 | 4 | 214 | queued |
| (10,11,17,19) | 28 | P4 | 8 | 10 | 9 | 0 | 152 | queued |
| (7,10,12,19) | 22 | P8 | 8 | 14 | 11 | 0 | 236 | queued |
| (10,12,13,18) | 12 | P2 | 8 | 8 | 8 | 0 | 186 | queued |
| (7,14,15,18) | 10 | P5 | 8 | 166 | 80 | 7 | 229 | queued |
| (5,11,17,19) | 6 | P3 | 8 | 88 | 47 | 1 | 181 | queued |
| (5,17,19,22) | 4 | P10 | 8 | 126 | 61 | 6 | 198 | queued |
| (7,12,19,21) | 2 | P12 | 8 | 12 | 10 | 0 | 121 | queued |

| pattern | board symmetry (sw, fx, fy) | marks of the roles 0, 1, 3, 4, 6, 7, 9, 10, 12, 14, 15, 16, 18, 22, 24 |
|---|---|---|
| P1 | (1, 0, 0) | 0, 1, 20, 21, 4, 3, 24, 23, 6, 8, 12, 16, 18, 26, 28 |
| P2 | (0, 0, 0) | 0, 5, 3, 8, 25, 20, 28, 23, 11, 21, 16, 7, 17, 9, 24 |
| P3 | (0, 1, 0) | 4, 9, 1, 6, 29, 24, 26, 21, 8, 18, 13, 12, 22, 10, 20 |
| P4 | (0, 1, 0) | 4, 9, 1, 6, 29, 24, 26, 21, 8, 18, 13, 12, 22, 5, 20 |
| P5 | (1, 0, 0) | 0, 1, 20, 21, 4, 3, 24, 23, 6, 8, 12, 16, 17, 26, 28 |
| P6 | (1, 0, 0) | 0, 1, 20, 21, 4, 3, 24, 23, 6, 7, 12, 16, 18, 26, 28 |
| P7 | (1, 0, 0) | 0, 1, 20, 21, 4, 3, 24, 23, 6, 7, 12, 16, 17, 26, 28 |
| P8 | (0, 0, 0) | 0, 5, 3, 8, 25, 20, 28, 23, 11, 21, 16, 13, 17, 9, 24 |
| P9 | (0, 1, 0) | 4, 9, 1, 6, 29, 24, 26, 21, 14, 18, 13, 12, 22, 5, 20 |
| P10 | (0, 1, 0) | 4, 9, 1, 6, 29, 24, 26, 21, 8, 18, 13, 12, 16, 10, 20 |
| P11 | (0, 1, 0) | 4, 9, 1, 6, 29, 24, 26, 21, 14, 18, 13, 12, 22, 10, 20 |
| P12 | (0, 0, 0) | 0, 5, 3, 8, 25, 20, 28, 23, 11, 15, 16, 13, 17, 9, 24 |

## Exact and floating-point parts

The exact parts are the trees marked as proved in the table, the eight trees of class (7,10,13,17) at K = 180, and the sub-problems of class (10,12,13,19) counted above. For these, every cut and exclusion leaf is verified in rational arithmetic by `checker_f1`, and every containment leaf by rigorous interval or ball arithmetic. The pattern is part of the certificate and needs no justification, because Theorem 1 applies to any 15 squares of a packing that satisfy its hypotheses. The cover of a split tree by its sub-problems is not checked by a program (`cover_10_12_13_19.json` lists the pieces).

Everything else is floating point: the engine's verdicts on all other trees and sub-problems and on all region constraints (outward-rounded doubles, no certificate was checked), the containment leaves of the other trees (double-precision intervals with a slop of 1e-12 per operation and a required margin of 1e-7), the region constraints themselves (rounded into the region with floating-point values of sqrt 2 and tan and a margin of 1e-6), the census and the patterns, and the local minimisation. The verified instances of Theorem 2 are exact results of b2 and d1; the regions marked hypothetical are not verified by anyone.

## Projection

The hypothesis design at K = 270 costs 9,480 CPU-seconds for 38 classes and 18,618 CPU-seconds so far for class (10,12,13,19), hence about 6 CPU-hours for the engine. The exact check costs 2,800 to 3,550 seconds per class at K = 270 for the classes checked, hence 30 to 40 CPU-hours for 39 classes; the leaf verification takes under one second per tree. The evidence supports feasibility of the containment step in the hypothesis design for 38 classes, at the floating-point level for all of them and at the exact level for the classes checked. For class (10,12,13,19) the evidence is not conclusive: every sub-problem that finished is closed by exclusion, the cost per sub-problem grows towards a rotation of about 0.55 rad, and one sub-domain is not finished.

For the region design the evidence supports infeasibility with the verified tolerances. At K = 808 a root problem costs about 260 CPU-seconds, hence about 6 CPU-hours per class for the engine alone, and angle windows stay open.

## Limitations

The hypothesis design is not the containment leaf of the brief. It does not use the verified instances of Theorem 2. It needs Theorem 1 and a separate verification of the hypotheses on every containment leaf, which exists only in my two programs.

The result concerns the 39 classes of the census, which is a floating-point lower bound on the set of classes that contain a side-U packing. A class outside this list that c1 cannot exclude may be a class with a side-U packing that the census missed, a hard class, or a class with a better packing, and this pilot does not decide it. Within a class the trees cover every family of squares that satisfies the class conditions, so a closed class does not depend on the census.

The local minimisation is a floating-point local search from sampled points. It shows that the sampled survivors and the sampled points of the root domain of class (10,12,13,19) lead to side U or above. It does not show that a node contains no packing below U; only a closed tree shows that.

Closure depends on the bin width and on the split. At 0.0117 two trees of the first class do not close, the split of class (10,12,13,19) was chosen by hand, and I have run the 39 classes at one bin width only.

## Next steps

1. Collect the exact check of all classes from the cluster jobs below.
2. Finish class (10,12,13,19): collect the fourth split of the open sub-domain (one sub-problem per angle bin, queued on the cluster), then the exact check of the sub-problems, and have the cover of the split trees checked from `cover_10_12_13_19.json`.
3. Have `checker_f1` and `leafcheck.py` reviewed against `LEAF_SPEC.md`, so that every containment leaf is verified by two independent programs, and add a program that checks the cover of a split tree.
4. Make the split of a slow tree automatic, and examine why three classes are not located by root propagation.
5. Run the hypothesis design on every class that c1 leaves open at L0 and that survives a root run at K = 270, with a pattern taken from the search where one exists. A class in which the trees do not close and the survivors do not minimise to U is a candidate for a packing below U.

## cluster jobs left running

Four job arrays of mine remain on the cluster at hand-back, at the request of the coordinator, with slot limits 7, 3, 2 and 3 (15 in total). Job 3324434 (`f1z`, limit 3): the exact check of 273 trees of the 35 classes that were not fully checked when it was submitted, one tree per task; verdicts in `<cluster work folder>/f1/nodes/certall/c<class>__<corner>_<group>.jsonl` (field `verdict`, "PROVED" when the checker accepts and every containment leaf is verified), logs in `<cluster work folder>/f1/logs/f1z_3324434_<index>.out`. Job 3324427 (`f1h`, limit 7) and job 3324437 (`f1y`, limit 2): the exact check of the direct trees and of the closed sub-problems of class (10,12,13,19); verdicts in `<cluster work folder>/f1/nodes/certhard/<piece>.jsonl`. Job 3324438 (`f1x`, limit 3): a fourth split of the open sub-domain of class (10,12,13,19), one task per angle bin 92 to 113 of the inner square, 3,000 seconds each (engine only, floating point); records in `<cluster work folder>/f1/nodes/hard4/x02_a0_bin<bin>.jsonl` (field `result`: EXCLUDED or CLOSED closes the bin). Leaf domains are kept in `<cluster work folder>/f1/chk/`. At about 8 minutes per tree the 273 trees need about 36 CPU-hours; `f1h` and `f1y` end within about half an hour, and then `bmod -J "%12" 3324434` gives `f1z` their slots. Copies of the records fetched so far are in `grid_nodes/`.

## Files

`LEAF_SPEC.md` (specification of the certificates); `patterns.py`, `patterns.json`, `patterns_summary.txt` (patterns); `patch_engine.py`, `solve2.inc`, `engine_f1.cpp` (engine); `make_spec.py`, `run_rounds.py` (region design); `run_hyp.py`, `run_all_hyp.py` (hypothesis design); `patch_checker.py`, `checker_f1.cpp`, `certify.py`, `leafcheck.py` (exact check); `cover_10_12_13_19.json` (pieces of the split trees); `hyptest.py`, `hypmap_test.py`, `test_leafcheck.py`, `crosscheck_d1.py`, `more_controls.py` (controls); `survivor_min.py`, `slp_polish_a2.py`, `open_classes_probe.py` (local minimisation and probe of open classes); `collect.py`, `final_numbers.py`, `tables.md`, `class_table.md`, `summary.json` (tables); `nodes/` and `grid_nodes/` (per-run records), `chk/` (exact leaf domains), `logs/`, `specs/` (problem files).
