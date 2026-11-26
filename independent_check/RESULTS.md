# Independent check of the exclusion certificates for n = 26 (agent e1)

Written on 26 November 2026 at 07:28 and updated at 08:40, 09:45 and 10:25. Board 1113/200 was settled at 07:14, board 279/50 at 08:29 and board 28/5 at 09:40. Part 2, added at 10:25, reports my reproduction of the tree checker for certificates with containment leaves. It was last updated at 12:12.

## Question and answer

The question is whether the statement "26 unit squares do not fit in a square of side L" is established by my own check alone, for each board that agent c1 reports as closed. A board is the square [0, L]^2. My check has four parts: a mathematical audit of SPEC.md, a certificate checker written by me, a verifier of the core property written by me, and a re-check of every class of the board followed by my own cover check.

**Board 1113/200 (L = 5.565): established.** Under the assumption that the mathematics of SPEC.md as audited below and my code are correct, 26 unit squares with disjoint interiors do not fit in a square of side 1113/200, so s(26) > 5.565. My verifier proved the core property for this board. My checker accepted a certificate for each of the 13,755 classes, and my cover check on these verdicts alone marks all 27,405 choices of the four unassigned marks.

**Board 279/50 (L = 5.58): established.** Under the same assumption, 26 unit squares with disjoint interiors do not fit in a square of side 279/50, so s(26) > 5.58. My verifier proved the core property for this board. My checker accepted a certificate for each of the 13,755 classes, and my cover check on these verdicts alone marks all 27,405 choices of the four unassigned marks.

**Board 28/5 (L = 5.60): established.** Under the same assumption, 26 unit squares with disjoint interiors do not fit in a square of side 28/5, so s(26) > 5.60. My verifier proved the core property for this board. My checker accepted a certificate for each of the 13,755 classes, including the three classes with about 50 nodes each that c1 closed last, and my cover check on these verdicts alone marks all 27,405 choices of the four unassigned marks.

**Master-set boards (561/100, 281/50, 28107/5000): no board is settled.** I re-checked the 196 closed classes of c1's sample at 561/100 and the 196 closed classes of its sample at 281/50, and my checker accepted all 392. On the top board 28107/5000 the runs of c1 and c4 are in progress. At 12:12 my checker had accepted an exclusion certificate for 10,618 of the 13,755 classes (10,355 closed by c1, 263 by c4), each with the recorded hash, and had rejected none. The core property is proved for all three boards, and I found Section 8 of SPEC.md sound.

**Trees with containment leaves (agent f1, board 28107/5000): reproduced for the trees checked so far.** My tree checker, extended by the three additions of LEAF_SPEC.md, accepted all 381 trees that I regenerated up to 12:12, among them the 8 trees of class (7,10,13,17). It derived the same node state as f1's checker at every containment leaf that can be compared: 1,897 leaves, 49,322 tile domains, all equal as exact rationals. For 38 classes all eight statement trees are accepted. A tree checker does not verify a containment leaf, so these trees prove their statements only together with a leaf verification on my leaf-domain files in `chk_e1`. Details are in Part 2.

I did not open `checker.py`, `checker_fast.cpp`, `coverage.py` or `xcheck.py`. I found no disagreement between my verdicts and c1's recorded verdicts on any certificate of c1's pipeline.

## Setup

**Objects.** A board configuration consists of the side L, a set of 30 marks and the core half-side rho = 99999/200000. The unassigned set of a packing is the set of the 4 marks that no square chooses as its nearest mark. A class is an orbit of unassigned sets under the symmetries of the board that map the mark set onto itself. A certificate is a text file for one class; if a checker accepts it, no packing has an unassigned set in that class. The core property says that every unit square in the board has a mark at own-norm distance at most rho.

**What I audited.** SPEC.md in the version of 03:40 (13,572 bytes), Sections 1, 3, 4, 6, 7 and the addendum, Section 8. I re-derived every claim. After my audit c1 added Section 9 (version of 08:30, 15,595 bytes), which records the repairs listed in finding 1; I read it at 08:35. My notes are in `AUDIT_NOTES.txt`.

**My checker.** `e1check.cpp` (C++17, GMP integers) is written from SPEC.md and from my own derivations. It parses the certificate, requires L, RHO and MARKS to equal the board configuration and TILES = ASSIGNED = the complement of the unassigned set, verifies the angle grid and each inner shape, and checks every step. Every decision is an exact integer comparison. For the overlap reason (r = 4) it first tests a sufficient inequality on integer brackets (each vertex carries floor(x 2^56) and floor(y 2^56), computed exactly) and evaluates the exact rational inequality when the bracket test cannot decide. No floating point is used. The checker does not implement the step types that production does not use (reason 3, forced points, leaf M) and rejects any certificate that contains one.

**My core-property verifier.** `cp\cpverify.cpp` uses a method different from the one SPEC.md Section 7 describes. For an interval of angles it uses one square at the middle angle as the inner shape, and it decides the cover of the wall box from a finite list of points (the intersections of non-parallel edges) instead of a subdivision into rectangles. The two lemmas are proved in `cp\notes.md`. A forked instance of myself wrote this verifier from my derivation; I then read its code and its proofs line by line.

**Re-check.** Certificates are not stored, so I regenerated each one: I ran c1's engine (md5 7dc33ea6..., equal to `engine_v1`) on the class at the level of effort that c1 recorded, and joined its proof tree to the exact header. The engine is a black box in this check; only its output is used. I compared the SHA-256 of each regenerated file (with Unix line endings) with the hash that c1 recorded. Then my checker checked the file. The runs were split between this PC and the cluster. The PC shut down at 04:04 and restarted at 06:50; records written before the shutdown were kept and all missing classes were run again. On board 28/5, c1 closed the classes with three configurations of the engine on the same board: 12,898 classes at the two levels with one node, 854 classes at a level with at most 40 nodes, and 3 classes at a level with at most 300 nodes. I regenerated each class with the configuration that c1 recorded for it, after verifying that the three configurations have the same L, rho and marks.

**Cover check.** `cover.py` enumerates the 27,405 subsets of 4 marks and the board symmetries that preserve the mark set, with my own code. A class counts only if my checker printed ACCEPT and the USED set equals the complement of the unassigned set.

**Exact and numerical statements.** The verdicts of my checker, the cover check, the PROVED verdicts for the core property, and the validity and the classes of the control packings of finding 5 are exact. The sampling of poses for the core property and the value 0.4995 in finding 2 are numerical and are marked as such.

## Findings

### 1. Audit of SPEC.md: no fatal defect

I found no fatal defect in Sections 1, 3, 4, 6, 7 and 8. Every checking rule that production uses is sound. I found three repairable defects and four cosmetic ones; none of them changes a verdict on a production certificate.

**Repairable 1: the invariant of Section 4 is stated too strongly.** The text requires the centre of S_i to lie in P[i][a] "for every bin a that contains the angle". After a split of kind 2 this fails for a square whose angle is exactly the breakpoint, because each child empties one of the two bins that contain the angle. The correct invariant is that the pose (angle, centre) of S_i lies in the union over a of bin_a x P[i][a]. I re-derived every rule for this invariant: a cut removes only poses that violate a condition, both kinds of split cover the union, a leaf E means that the union is empty, and reason 4 needs only one bin of tile j that contains its pose. Thus the rules are sound and only the wording needs repair. Board 1113/200 has 7 splits in 6 certificates and board 279/50 has 38 splits in 19 certificates; all are of kind 0 or 1, for which the invariant holds as written.

**Repairable 2: the tiles must be distinct.** SPEC.md does not say that the marks listed in TILES are distinct. With a repeated mark, reason 4 between the two copies would be accepted against a single square. My checker requires TILES to be exactly the complement of the unassigned set, so it cannot accept such a file.

**Repairable 3: reason 3 and leaf M need two different tiles.** The text does not require j different from i for reason 3 or for leaf M; with j = i both would be accepted trivially. Production does not use these steps (c1 records ban = 0 and gsteps = 0 for every class), and my checker rejects them.

**Cosmetic.** (a) The endpoint rule of reason 0 is given without an argument; the argument for reason 1 does not cover it, because of the constant rho. The rule is sound: a unit vector e(theta) of the bin equals alpha e_a + beta e_b with alpha, beta >= 0 and alpha + beta >= 1, so e(theta).(m - c) > rho follows from the two endpoint inequalities. (b) Reason 4 uses the central symmetry of the inner shape, which the verification rule of Section 3 does not test; the formula has it, and my checker tests it. (c) A degenerate edge of an inner shape would give a zero normal; every strict test then fails, so no wrong acceptance can follow. (d) With ties in the nearest mark, the symmetry statement holds for some assignment of the image packing, which is all the theorem needs.

**The points the brief named.** The reduction of the angle to [0, pi/2] and to t = tan(theta/2) in [0, 1] is correct. The wall box is correct because h(theta) = (sqrt 2 / 2) sin(theta + pi/4) is concave on [0, pi/2]. The inner-shape rule is correct: on an arc shorter than a half turn, e(theta).p is largest at |p| if the direction of p lies in the arc and at an endpoint otherwise. Strict positivity at the two bin endpoints gives positivity on the bin for reasons 0 and 1 because the bin is narrower than a half turn. Every reason is a strict inequality on the closed removed piece, while conditions (C), (N), (A) and (D) are non-strict or concern open interiors; consequently ties and boundary contact never satisfy a reason. The assignment is injective because rho < 1/2 puts the chosen mark in the open interior of its square. USED is bound to the class: it contains the 26 tiles and is disjoint from the 4 unassigned marks. The cover rule of Section 6 and the symmetry argument are correct. The method of Section 7 is sound, because 2 rho I lies in the square of half-side rho at every angle of the interval and a rectangle whose four corners lie in one convex polygon lies in it. The final theorem is correct.

**Section 8 (concentric boards).** The lemma is sound. A translation by (d, d) maps the board of side L into the board of side L0 and the shifted mark set onto M0, and the own norm depends only on m - c and on the angle. Hence a packing in the board L has the same assignment, the same unassigned set and the same conditions as its translate in the board L0, and the symmetry groups of the two boards correspond because the boards are concentric. The theorem for a board L <= L0 follows, with CP(L0, M0, rho) as the only core-property hypothesis. I verified exactly that the configurations of c1 at 561/100, 281/50 and 28/5 (master set, including the `_deep` files) equal the configuration at L0 = 28107/5000 shifted by (d, d), mark by mark and in the same order, with the same rho. In contrast, the row sets at 1113/200, 279/50 and 28/5 are not shifts of one another, so Section 8 does not connect those boards and each needs its own complete cover.

**One omission outside the proof.** SPEC.md does not require a checker to compare the header of a certificate with the board configuration. c1's checker binary accepts a certificate whose RHO line I changed to 49999/100000. This is not a wrong acceptance, because the file is then a certificate for the other value of rho, and c1's pipeline writes the header from the configuration. Nevertheless a record of c1 ties a class to a board only through the pipeline. My checker compares the header with the configuration, and the equality of all 13,755 hashes shows that the files c1 checked carry the header of the board.

**Section 9 (repairs by c1).** Section 9 of SPEC.md now states the corrected invariant, requires distinct tiles and distinct marks, requires j different from i in reason 3 and in leaf M, gives the argument for reason 0, asks a checker to verify the central symmetry, and requires the header of a certificate to equal the board. I read the section and found each item correct; it closes the three repairable defects. As a test of item 2, I repeated one tile in the TILES line of an accepted certificate: my checker rejects the file, and so does c1's checker binary, run as a black box.

### 2. Core property: proved for the six configurations

My verifier returned PROVED for the row set at 1113/200, 279/50 and 28/5 and for the master set at 561/100, 281/50 and 28107/5000, all with rho = 99999/200000. These are exact statements. The verifier needed 107 to 188 angle intervals per configuration and less than 0.1 s each.

The controls behaved as expected. A second implementation with rationals agrees with the verifier on all 2,217 intervals tested. Deleting one mark, or lowering rho to 9/20, gives NOT PROVED. The verifier returns PROVED at rho = 49951/100000 and NOT PROVED at 49949/100000 for all six configurations; the largest value of the smallest own-norm distance found numerically is 0.4995, half of the spacing 0.999 inside a row. Numerical sampling of 1.6e7 poses per configuration found no pose that violates the core property (floating point, not a proof). Thus the hypothesis CP of the theorem holds on every board considered here, with a margin of 4.95e-4 below rho.

### 3. Boards 1113/200, 279/50 and 28/5: every class re-checked and accepted, cover complete

On each of the three boards all 13,755 classes were regenerated, and my checker accepted all of them. The engine returned EXCLUDED on every class at the recorded level. The regenerated file has the hash recorded by c1 for every class, so I checked the same files as c1.

| | board 1113/200 | board 279/50 | board 28/5 |
|---|---|---|---|
| classes in c1's records (all closed) | 13,755 | 13,755 | 13,755 |
| classes by my own enumeration (orbits of 27,405 subsets under 2 symmetries) | 13,755 | 13,755 | 13,755 |
| regenerated (engine returned EXCLUDED) | 13,755 | 13,755 | 13,755 |
| not regenerated | 0 | 0 | 0 |
| hash equal to the one recorded by c1 | 13,755 | 13,755 | 13,755 |
| accepted by my checker | 13,755 | 13,755 | 13,755 |
| of which with one node (two levels) | 13,709 and 40 | 13,610 and 126 | 11,728 and 1,170 |
| of which with at most 40 nodes | 6 | 19 | 854 |
| of which with at most 300 nodes | 0 | 0 | 3 |
| rejected by my checker | 0 | 0 | 0 |
| subsets marked by my cover check | 27,405 of 27,405 | 27,405 of 27,405 | 27,405 of 27,405 |
| cuts verified | 1,229,685,242 | 1,336,943,268 | 1,687,183,812 |
| splits and leaves verified | 7 and 13,762 | 38 and 13,793 | 2,908 and 16,663 |
| overlap inequalities decided | 3.29e11 | 4.00e11 | 9.74e11 |
| recorded engine and checker time (CPU-hours) | 3.4 and 12.3 | 3.4 and 11.4 | 13.8 and 25.8 |
| wall time in c1's records (hours) | 37.3 | 45.7 | 111.9 |

Every overlap inequality was decided by the integer bracket test; the exact fallback was never needed in production. Thus the statements for boards 1113/200, 279/50 and 28/5 rest on my checker, my cover check and my core-property verifier alone.

Board 28/5 is the first board on which splits matter: 857 certificates contain 2,908 splits, against 6 certificates on board 1113/200 and 19 on board 279/50. The three classes that c1 closed last, (0,9,19,20), (0,9,19,28) and (0,9,19,29), have 53, 51 and 51 nodes and 763,405, 621,888 and 706,030 cuts; my checker accepted all three, with the recorded hashes. Their 76 splits are of kind 0. The 38 splits of board 279/50 are 34 of kind 0 and 4 of kind 1, and the 7 splits of board 1113/200 are of kind 0 or 1. For 510 of the 854 classes with at most 40 nodes I counted the kinds from regenerated trees: 1,552 splits of kind 0, 138 of kind 1 and none of kind 2. I ended that count early to free cluster slots, so the kinds of the splits of the other 344 classes are not counted. The count is not needed for the verdicts: my checker treats every kind as SPEC.md Section 9 requires.

My checker also accepted the eight sample certificates stored in `certs\s565`. c1's log reports ACCEPT from both of its checkers for the same eight classes.

### 4. Negative controls: every damaged certificate was rejected

I damaged two accepted certificates in 44 ways, and my checker rejected every damaged file that is not a valid certificate. The base files were one level-0 certificate (75,723 steps) and one level-2 certificate with two splits (264,138 steps). Of 225 mutants, 217 were rejected and 8 were accepted; the 8 are the mutants in which one cut is written twice, which remain valid certificates and serve as a control against over-rejection.

The rejected mutants include every change of the header (L, RHO, a mark, the tiles, the assigned set, a grid breakpoint, the class), every structural change of the tree (deleted leaf, truncated tree, text after the tree, deleted split line, dropped or exchanged children), and every change of a step that I tried (one cut deleted, reason code, axis, mark, partner tile, tile, bin, reversed half-plane, cut constant lowered by 2^26, 2^16 or 2^10 units, coefficient changed). The messages name the step at which the check fails. Removing 1e-6 more than the recorded cut is already rejected, which suggests that the engine's cuts leave little slack.

Board 28/5 relies on trees with nested splits, so I added a control on such a tree: a certificate of that board with 4 splits at depths 0, 1, 2, 2 and 5 leaves. For every split I dropped either child, exchanged the children, deleted the split line, moved the split value by 1/16 in both directions, changed the axis and changed the tile; for every leaf I deleted it or named another tile. Of these 42 mutants, 38 were rejected. The 4 accepted mutants are shifts of the value of the two deepest splits by 1/16. They are valid certificates: the two children of a split cover the node for any value, and every later step still verified exactly. A follow-up confirms this reading. My checker accepts shifts of these two values up to +1/4 and -1/8 and rejects -1/4, +1/2, -1/2 and 1 in both directions, and it rejects either child taken alone. c1's checker binary gives the same verdict on the 12 of these mutants on which I ran it (logs `controls_split_2649.log`, `controls_splitval_e1.log`, `controls_splitval_c1.log`).

For comparison I ran c1's checker binary as a black box on the 152 mutants of the level-0 file. The two checkers give the same verdict on 149. The 3 differences are header mutants that only my checker can detect: a changed RHO, an unassigned mark added to ASSIGNED, and a class different from the header.

### 5. Positive controls: no accepted step removes a real packing

I took 115 packings of 26 squares found by the search agent a2 (side 5.6213203, from 21 files) and placed each in the board 28107/5000 with the master mark set, where packings exist. Scaling the centres by L/s opens gaps between touching squares. I then verified exactly, with rational arithmetic, that each scaled family is a packing in the board (smallest clearance 1.42e-5) and computed exactly its nearest marks (largest own-norm distance 0.49688, no ties). The 115 packings have 29 different unassigned sets in 19 classes.

No class that contains one of these packings was excluded. The engine returned UNDECIDED in all 122 runs on these classes (115 at level 0, 7 at level 1), and my checker rejected each of the 122 files because the tree does not end in a leaf. The engine still writes the cuts it found. My checker in trace mode followed the exact poses of the packing through these trees: it accepted 13,952,886 cuts, and none of them removed the traced packing.

No reason holds on a removed piece that contains a real pose. In a second control the checker restricts every tile to a box around its real pose (no box, and half-sides 2^-8, 2^-16, 2^-24, 2^-40), draws random half-planes whose removed piece contains the real pose, and evaluates every reason with every parameter: the four axes, every other mark, every assigned mark and every other tile. Of 10,965,000 reason evaluations, none held. Any one that held would be a step that my checker accepts and that removes a configuration that exists.

This control is able to fail. On three spoiled copies of one packing the same procedure reports reasons that hold: reason 4 when one square is pushed 0.05 into its neighbour (23 to 37 of 68,000 evaluations per run), reason 0 when a square is moved until its mark is at own-norm distance 0.503 (10 to 24 per run, together with reasons 1, 2 and 4), and reasons 1 and 2 when a square is moved until another assigned mark lies 0.02 inside it (12 to 20 each per run). On the unspoiled packing the count is 0 of 204,000. Thus each of the four reasons that production uses can fire, and none fires on a real packing (log `logs\sens.log`).

### 6. Exact evaluation against the bracket test

The bracket test and the exact rational evaluation agree on the two certificates on which I ran both. With the bracket test switched off, the checker evaluated 16,276,392 and 23,766,120 overlap inequalities exactly on two level-0 certificates and accepted both, with the same step counts as with the bracket test. In the negative controls and in the reason control every rejection of reason 4 is decided by the exact evaluation, because the bracket test can only accept.

### 7. Master-set samples

At 561/100 my checker accepted all 196 classes that c1's sample of 200 records as closed (172 at level 0, 21 at level 1, 3 at level 2). At 281/50 it accepted all 196 closed classes of the sample of 200 (149 at level 0, 39 at level 1, 8 at level 2, with 16 splits). All 392 regenerated files have the hash recorded by c1. These samples do not settle either board; they show only that my checker agrees with c1's on the master set as well.

By mistake I first ran the 281/50 sample list on the board 28107/5000. That run is not a re-check of c1's records, but it is informative: on that board, where packings exist, the engine excluded 188 of the 196 classes and left 8 undecided, my checker accepted the 188, and none of the 188 is the class of one of the real packings of finding 5.

## Part 2. Tree checker for certificates with containment leaves (agent f1)

### Question and answer

The question is whether a tree checker written independently of f1's, extended by the three additions of LEAF_SPEC.md Section 5, accepts the statement trees that f1's checker accepted and derives the same node state at every containment leaf. A containment leaf is a line H that closes a node of the tree; the tree checker does not verify it and writes the node state, which a leaf verifier must then check.

The answer is yes for every tree compared so far (state of 12:12). I regenerated 381 trees of 39 classes with f1's engine. The engine returned the result, node count, step count and file size that f1 recorded for each of them. My checker accepted all 381. They contain 1,902 containment leaves. For 1,897 of these leaves f1 kept a leaf-domain file, and on them my node state equals f1's in all 49,322 tile domains, as exact rationals. No tile domain of mine differs from f1's, so the weaker relation "contained in" never had to be used.

For class (7,10,13,17), the first class asked for, all 8 trees are accepted, with 107 containment leaves and 3 exclusion leaves, the numbers in f1's table. f1 kept no leaf-domain file for the tree of corner 0, group 2; its certificate is identical, byte for byte, to that of corner 2, group 2, and my file for it is in `chk_e1`.

My leaf-domain files are in `chk_e1` (381 files), in the format of LEAF_SPEC.md Section 6 and under f1's file names, and `chk_e1_manifest.json` lists them. My check establishes the trees and the node states; the statements need a leaf verification on these files. The coordinator ran d1's verifier on my files; its result file of 10:24 lists 130 files with 606 leaves, 606 verified and 0 not verified. I did not run or review that verifier.

### Setup

**Checker.** `e1check2.cpp` is `e1check.cpp` with seven replacements, made by `mk_e1check2.py`. With the option `--leaf FILE` it accepts the header lines RHALF and RBINS, which restrict the initial polygons of one tile to a closed half-plane or to a union of ranges of bins, and the leaf line H, at which it closes the node without any check and writes the tile domains. Everything else is checked as before, with the same code. Without `--leaf` it rejects such a file, as `e1check` does.

**Regeneration.** f1's certificates are not stored. `gen_f1.py` calls f1's engine and the header function of f1's driver with the arguments of f1's recorded command, as a generator. I read `certify.py`, `run_rounds.py` and `run_hyp.py` for this purpose. I did not open `checker_f1.cpp` or `leafcheck.py` and did not run f1's checker.

**Comparison.** `cmp_chk.py` compares my leaf-domain file with f1's file of the same name: the counts of cuts, splits, leaves, containment leaves and restriction lines, and for every leaf and tile the mark, the set of non-empty bins and the eight maxima, as rationals.

**Trees covered.** A tree is taken up when f1's records on the cluster show the verdict PROVED for it. My scheduler `cycle.sh` looks for new ones every minute and submits them within my slot limit. The 381 trees are those whose re-check had ended at 12:12.

### Findings

**8. Audit of LEAF_SPEC.md, Sections 1, 4, 5 and 7: no fatal defect.** The lemma for one tree and the theorem for a class are sound, given four inputs that I checked: the core property on the board 28107/5000 (finding 2), the fact that the half turn preserves the master mark set (it has exactly the identity and the half turn), the fact that the 15 roles sit on 15 distinct assigned marks in every problem file with 270 bins (182 files at 11:23, whose board, marks and tiles also equal my configuration and the complement of the unassigned set), and the fact that the hypotheses of Theorem 1 of LEMMA.md contain only differences of positions and angles. I did not audit Sections 2 and 3 (the frames and the eight statements), which are the subject of d1's review. Two points of wording need repair. First, Section 1 says that every square container of a packing of the class has side at least U, while the argument covers containers that are axis-parallel in board coordinates; a container in another orientation is covered only after the configuration is rotated, and the rotated packing may lie in another class. The global conclusion is unaffected, because every class of the board is treated. Second, an axis-parallel square has the two angle representatives 0 and pi/2, and Section 5 does not say that a family satisfies an RBINS restriction if either representative lies in a kept bin; the rules are sound for either one.

**9. The remark on c1's cut cache is right, and the cache was not used.** A result cached from an unrestricted polygon is a superset of the result for a restricted one, so reusing it for a restricted tile would only enlarge the state; the reverse reuse would shrink the state and would be unsound. Hence a restricted tile must not share the cache. My checker has no cache: every cut is applied to the current polygon. In the 156 checker lines of f1 that I read at 09:55 the cache counter is 0, including the 69 lines of restricted certificates. The equality of my node states with f1's on the 71 restricted pieces that I reproduced tests the point directly.

**10. Trees and node states.** The table gives the reproduction by class at 12:12. Every row agrees with f1 in every comparison made.

| class | trees | accepted by my checker | with restrictions | exclusion leaves | containment leaves | leaves compared with f1 | leaves with all 26 tile domains equal |
|---|---|---|---|---|---|---|---|
| (5,8,11,17) | 8 | 8 | 0 | 4 | 39 | 39 | 39 |
| (5,8,16,17) | 8 | 8 | 0 | 2 | 55 | 55 | 55 |
| (5,11,14,17) | 8 | 8 | 0 | 1 | 49 | 49 | 49 |
| (5,11,17,19) | 8 | 8 | 0 | 1 | 47 | 47 | 47 |
| (5,14,16,17) | 8 | 8 | 0 | 1 | 72 | 72 | 72 |
| (5,14,17,22) | 8 | 8 | 0 | 6 | 60 | 60 | 60 |
| (5,16,17,19) | 8 | 8 | 0 | 42 | 33 | 33 | 33 |
| (5,17,19,22) | 8 | 8 | 0 | 6 | 61 | 61 | 61 |
| (7,10,12,14) | 8 | 8 | 0 | 1 | 29 | 29 | 29 |
| (7,10,12,19) | 8 | 8 | 0 | 0 | 11 | 11 | 11 |
| (7,10,13,17) | 8 | 8 | 0 | 3 | 107 | 106 | 106 |
| (7,10,13,18) | 8 | 8 | 0 | 1 | 94 | 94 | 94 |
| (7,10,14,18) | 8 | 8 | 0 | 3 | 88 | 88 | 88 |
| (7,12,14,15) | 8 | 8 | 0 | 60 | 74 | 74 | 74 |
| (7,12,15,19) | 8 | 8 | 0 | 0 | 11 | 11 | 11 |
| (7,12,19,21) | 8 | 8 | 0 | 0 | 10 | 10 | 10 |
| (7,13,15,17) | 8 | 8 | 0 | 1 | 76 | 76 | 76 |
| (7,13,15,18) | 8 | 8 | 0 | 2 | 76 | 76 | 76 |
| (7,14,15,18) | 8 | 8 | 0 | 7 | 80 | 80 | 80 |
| (8,10,11,17) | 8 | 8 | 0 | 0 | 10 | 10 | 10 |
| (8,10,13,17) | 8 | 8 | 0 | 6 | 116 | 116 | 116 |
| (8,10,13,18) | 8 | 8 | 0 | 9 | 73 | 73 | 73 |
| (8,10,14,18) | 8 | 8 | 0 | 7 | 76 | 76 | 76 |
| (8,10,16,17) | 8 | 8 | 0 | 0 | 11 | 11 | 11 |
| (8,11,15,17) | 8 | 8 | 0 | 1 | 37 | 37 | 37 |
| (8,11,16,17) | 8 | 8 | 0 | 0 | 10 | 10 | 10 |
| (8,15,16,17) | 8 | 8 | 0 | 1 | 36 | 36 | 36 |
| (10,11,14,17) | 8 | 8 | 0 | 0 | 11 | 11 | 11 |
| (10,11,17,19) | 8 | 8 | 0 | 0 | 9 | 9 | 9 |
| (10,12,13,14) | 8 | 8 | 0 | 2 | 61 | 61 | 61 |
| (10,12,13,18) | 8 | 8 | 0 | 0 | 8 | 8 | 8 |
| (10,12,13,19) | 77 | 77 | 71 | 1488 | 74 | 74 | 74 |
| (10,12,14,18) | 8 | 8 | 0 | 3 | 49 | 49 | 49 |
| (10,13,14,17) | 8 | 8 | 0 | 4 | 77 | 77 | 77 |
| (10,13,14,18) | 8 | 8 | 0 | 0 | 43 | 43 | 43 |
| (10,14,16,17) | 8 | 8 | 0 | 0 | 14 | 14 | 14 |
| (11,14,15,17) | 8 | 8 | 0 | 3 | 51 | 51 | 51 |
| (11,14,16,17) | 8 | 8 | 0 | 0 | 11 | 11 | 11 |
| (12,13,14,15) | 8 | 8 | 0 | 1 | 53 | 49 | 49 |
| total | 381 | 381 | 71 | 1666 | 1902 | 1897 | 1897 |

The 381 trees contain 195,221,620 cuts and 3,187 splits. The counts of cuts, splits, leaves, containment leaves and restriction lines in my final line equal those of f1's checker for all 378 trees for which f1 kept a file. For the 38 classes with eight unrestricted trees that are listed in f1's class table, my numbers of containment and exclusion leaves equal f1's. The checks took 5.4 CPU-hours for the engine and 6.6 for my checker. Of the leaf-domain files, 14 were produced twice (8 on this PC and on the cluster, 6 twice on this PC); the leaf blocks are identical.

**11. Controls of the additions.**

On a restricted exclusion piece of class (10,12,13,19), with one RHALF line and four RBINS lines, I changed the restriction lines in 28 ways. Every mutant that weakens a restriction was rejected: all lines deleted, the RHALF line deleted, its constant raised, its half-plane reversed, its tile changed, and each range of bins widened. Every malformed line was rejected. The 11 accepted mutants all keep or strengthen the restrictions, for example a deleted RBINS line of a tile that has two (the union becomes smaller) or a lowered RHALF constant. They are valid certificates of a statement about fewer families. Thus an accepted piece proves its statement only for the restrictions in its own header, and the cover condition must be checked against the headers (finding 12).

On a tree with 3 containment leaves and 2 splits I made 9 changes. The 7 mutants that cannot be complete trees were rejected (the first or the last H line deleted, an argument added to an H line, an H line after the tree, a split line deleted, the tree cut off, and the file checked without `--leaf`), and so was a mutant with a lowered cut constant. The mutant that replaces the first split and everything below it by one H line was accepted, as the format prescribes; its final line then shows 1 containment leaf instead of 3, and its leaf-domain file holds the larger node state that the leaf verifier would have to verify.

Real packings end in a containment leaf of every tree of their class. With a control build of the checker I followed real packings, verified exactly as in finding 5, through regenerated trees of 19 classes: 245 runs on 151 trees with 31 packings. In all 245 runs the tree was complete, no accepted cut and no exclusion leaf removed the packing, and the packing was still in the region of exactly one containment leaf. The runs covered 123,271,060 cuts. The control can fail: two spoiled copies of a packing (one square pushed 0.05 into its neighbour, one square moved until its mark is at own-norm distance 0.503) are removed by an accepted cut of the same tree (log `logs\trace_sens.log`).

At 10:20 f1 had 39 problem files, for 39 different classes, and the 19 classes in which the real packings of finding 5 lie were all among them. This is as it must be, because a class that contains a packing cannot be excluded on the board 28107/5000.

**12. Cover condition for the split trees of class (10,12,13,19).** The cover argument of Section 7 is sound. `cover_split.py` checks it in two steps. On f1's cover file every constraint has the required form (inside and outside bins together are all 270 bins; the outside half-plane is the exact negation of the inside one), and for each of the two split trees every one of the 1,166,400 atoms satisfies a listed piece that has not been replaced. An atom is a choice of one bin for each of the two restricted tiles and of one side for each of the four half-planes; every family realises an atom. The check follows the semantics of the header: several RBINS lines of one tile give the union of their ranges. In the second step a piece counts only if I hold an accepted certificate whose restriction lines equal my own translation of the piece. At 12:12 this holds for 36 of the 58 pieces of the tree of corner 0 and for 34 of the 34 pieces of the tree of corner 1, with no piece whose header differs from the cover file. The cover by my accepted pieces is complete for the tree of corner 1 and not for the tree of corner 0, where 22 pieces are missing (the single-bin pieces that f1 had queued) and 4,224 atoms are not covered. Thus class (10,12,13,19) is not reproduced at this point.

**13. State of the top board 28107/5000 on my records.** This is a tally and not yet a theorem. Of the 13,755 classes, 10,618 have an exclusion certificate accepted by my checker, 38 further classes have all eight statement trees accepted by my tree checker, 1 class, (10,12,13,19), has some statements only as restricted pieces, and 3,098 have neither yet (for 105 of these f1 has a problem file). The accepted exclusion certificates are 10,355 of c1's closed classes and 263 of c4's. All have the recorded hash; none was rejected, and the engine returned EXCLUDED on every class that I ran. c5's closed classes are not re-checked yet (0 records). The board is settled on my side when every class is in the first group, or in the second group with its leaves verified on my node states.

## Limitations

The statements for boards 1113/200, 279/50 and 28/5 depend on my audit and on my code; nobody has reviewed either. The audit is my own derivation of each rule. The positive controls address the soundness of the code on real configurations, but only on one board and with packings from one search agent.

My checker exists in one implementation. I compiled it with GCC 13 on Windows and on the cluster. Of the 13,755 classes of board 1113/200, 1,993 were checked on this PC only, 11,137 on the cluster only and 625 on both; the 625 have identical verdicts and step counts. On board 28/5, 416 classes were checked on both machines, with identical verdicts and step counts. The correctness of GMP, of the compiler and of the hardware is assumed.

The exact fallback of the overlap reason was not exercised by production, because the bracket test decided every inequality. Its agreement with the bracket test is shown only on the samples of finding 6 and in the positive controls.

The cover criterion of my core-property verifier (Lemma 2 of `cp\notes.md`) is supported by its proof, by a second implementation of the same criterion and by numerical sampling. An error in the lemma itself would escape the second implementation.

The engine and c1's records were used only to learn which level regenerates a certificate. A class on which the engine no longer returned EXCLUDED would count as not regenerated; there was none on the three boards.

For the comparison of finding 4 I executed c1's `checker_fast.exe` without reading its source. My checker was complete before that comparison and was not changed afterwards.

Part 2 establishes less than Part 1. The trees with containment leaves prove their statements only if every leaf is verified on my node states, and I have not run a leaf verifier. I audited Sections 1, 4, 5 and 7 of LEAF_SPEC.md and not the frames and statements of Sections 2 and 3, nor LEMMA.md beyond reading its hypotheses. The equality of my node states with f1's shows that two tree checkers agree; it does not show that a node state is small enough for its leaf to hold. The trace control covers only the classes in which I have real packings. The patterns are inputs that I did not examine. The tally of finding 13 shows how far the top board is covered by my records; it is not complete, and the classes of c5 are not re-checked.

## Compute and incidents

cluster use at 12:12 is 108 CPU-hours of the 1,500 allowed. At 03:55 a `python3` call in a login shell started an interactive job (3324377) by accident; it ended by itself within a minute. From about 07:09, when my slot limit was lowered from 35 to 30, I had 35 tasks running, and from 07:15 I had 47, because I submitted two short arrays of 7 tasks before a 20-task array had ended. That array ended by itself before 07:20, after which I had at most 23 tasks. No task was killed then. Every array I submit now carries a slot limit. On this PC I stayed within the thread limit.

The later incidents concern the slot limit of 30 and my scheduling. At 09:48 I submitted the array for f1's trees with a slot limit of 30 while 30 other tasks of mine were running, because a counting expression in my scheduling script failed and returned 0; up to 30 tasks too many ran for about 20 seconds, until I ended that array with bkill, discarded its 7 partial records, corrected the script, tested its count and submitted the array again within the limit. I also ended two arrays of my own early with bkill to free slots for work of higher priority: the array that duplicated the local share of board 28/5 (job 3324447, at 09:32) and the count of split kinds (job 3324449, at 09:54). At 10:15 a run of my new scheduler script that I meant as a dry run submitted the array for the later classes of the top board (job 3324479, slot limit 12); the submission was within the limit and is the one the script was written to make. Between 11:02 and 11:48 the scheduler gave the lists of c4 precedence over the list of c1, so the re-check of c1's classes made no progress in that time; I changed it so that the two run side by side (12 slots for f1's trees, up to 12 for c1's classes, 6 for c4, c5 and the trace control). Between 10:17 and 10:20 the cluster login node refused three of my connections, after I had several polling loops open at once; I reduced them to one loop with one connection per minute. After 11:45 fewer of my tasks ran than my limits allow, because the account as a whole was at its cap.

## Next steps

1. Leaf verification: run d1's verifier on every file of `chk_e1` (the files added after the coordinator's run of 10:24 are not verified yet). This is the step that turns the reproduced trees into reproduced statements.
2. Trees with containment leaves: reproduce the trees that f1 checks from now on (`cycle.sh` submits them as f1's records appear; it has to be restarted when I am resumed), and repeat the cover check of class (10,12,13,19) when f1 has checked the single-bin pieces.
3. Top board 28107/5000: finish the re-check of the classes closed by c1 and c4, re-check those of c5 (the runner and the list builder for c5's record format are tested on two classes and installed), and then run `cover_top.py` until no class is left outside the two settled groups. A statement for all sides below U would need every class of that board either excluded by a certificate that my checker accepted, or covered by eight statements whose trees my checker accepted and whose leaves are verified on my node states. Whether this can be reached is open: at 12:12, 3,098 classes had neither, and c1's run had not ended.
4. LEAF_SPEC.md: state the container claim of Section 1 for axis-parallel containers, and say in Section 5 that either angle representative of an axis-parallel square may satisfy an RBINS restriction.

## Files

- `e1check.cpp`, `e1check.exe`: my checker. `e1check_ctl.cpp`: the same source with one extra line of control output, used only by `sens.py`.
- `mk_e1check2.py`, `e1check2.cpp`: the checker with RHALF, RBINS and H. `mk_e1check2_ctl.py`, `e1check2_ctl.cpp`: control build that can trace a packing through a tree with H leaves.
- `chk_e1\`: my leaf-domain files; `chk_e1_manifest.json` lists them. `gen_f1.py`, `mk_f1_tasks.py`, `job_f1.sh`, `cycle.sh`, `sync_f1.sh`: regeneration of f1's trees and scheduling on the cluster. `cmp_chk.py`, `f1_table.py`: comparison with f1's files. `cover_split.py`: cover condition of split trees. `cover_top.py`: tally of the top board. `spec_checks.py`: checks on f1's problem files. `controls_leaf.py`, `controls_split.py`, `controls_splitval.py`: negative controls. `trace_f1.py`, `trace_class.sh`, `trace_task.sh`, `trace_tally.py`, `trace_sens.py`, `mk_packs.py`: trace control with real packings. `mklist2.py`: class list from c5's record format. `gen_part2.py`, `apply_part2.py`: write the figures of Part 2 into this file.
- `out\s558_*.jsonl`, `out\s560*.jsonl`, `out\mL0*.jsonl`: records of boards 279/50 and 28/5 and of the top board. `out\f1_*.jsonl`, `grid_out\e1_f1\`: records of f1's trees.
- `cp\`: core-property verifier, proofs, logs.
- `mkcfg.py`, `mklist.py`, `mkrest.py`, `e1_run.py`, `gen_one.py`, `job.sh`, `fetch_grid.sh`: re-check pipeline. `gen\`: copies of c1's `sqlib.py` and engine.
- `cover.py`, `tally.py`: cover check and tally.
- `controls_neg.py`, `posctl.py`, `sens.py`, `run_posctl.sh`: controls. `logs\`: their logs.
- `out\s565_*.jsonl`: one record per class of board 1113/200. `grid_out\`: records fetched from the cluster.
- `AUDIT_NOTES.txt`: notes of the audit.
