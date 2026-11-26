# Independent verification of the containment leaves and review of the reduction

Agent d1 (second task), 26 November 2026. Throughout, U = (7 + 3√2)/2 and L0 = 28107/5000 is the side of the board.

## Verdict

The question has two parts. The first is whether the eight statements that agent f1 proves for a class imply, by Theorem 1 of LEMMA.md, that every packing of the class has side at least U. The second is whether the containment leaves of f1's exactly checked trees hold, when verified by a program that shares no code with f1's.

The reduction is sound. I found no flaw in the argument of LEAF_SPEC.md Section 1, and each of the five points named in my task holds. The formulas of LEAF_SPEC.md Sections 2 and 3 express the hypotheses of Theorem 1 after the board symmetry: in 144,000 comparisons with my code of the first review, over all eight symmetries and four corners, the largest difference is 2.1 × 10⁻¹⁵. The reduction rests on four things outside it, which I list in finding 7.

Every containment leaf that is on this PC is verified. My verifier proves the statement on all 928 leaves of the 11 leaf-domain files in `f1_endgame\chk`: 106 leaves of class (7,10,13,17) at K = 270 (seven of its eight trees), 821 leaves of the same class at K = 180 (its two largest trees), and one leaf of a piece of class (10,12,13,19). No leaf is unverified, and there is no disagreement with f1's verdicts. For the four trees of group 1 my smallest certified margins agree with f1's to within 5 × 10⁻⁶.

The check is incomplete for a reason outside my control. f1's report of 09:03 counts 351 containment leaves in the 43 exactly checked trees of six classes at K = 270, and 895 in the eight trees of the first class at K = 180. Of these I verified 106 and 821. The other leaf-domain files are kept on the cluster (f1's report, last section), which I was told not to use; they were not on this PC when I handed back.

The controls behave as required. The verifier accepts the box of half-width 0.036 around the catalogue position and rejects the box of half-width 0.037; it rejects every leaf of every tree that uses a wrongly mapped role; and it rejects 741 of 742 leaf tests under a wrong board symmetry. The one accepted case is a true statement (finding 15). In 146,200 points sampled in accepted enlarged boxes no hypothesis fails.

The status of the parts is as follows. The review of the reduction is an argument checked by hand and by one numerical comparison. The verdicts on the 928 leaves are rigorous, given python-flint's ball arithmetic and given that the leaf-domain files contain the node states. The controls and comparisons are floating point.

## Setup

**Versions.** I read f1's `RESULTS.md` in the version of 08:04 and its passages on the exact check again in the version of 09:03, `LEAF_SPEC.md` first at 08:35 and again at 08:52 in the version of 08:40:46 (md5 50de9d5a…; the second version adds one paragraph on where the patterns are listed; I keep a copy as `LEAF_SPEC_as_read_0852.md`), c1's `SPEC.md` of 08:30:19 including its Section 9, and `LEMMA.md` of 01:42:12 (md5 aafa45c7…). The patterns come from `patterns.json` (03:28) and from the problem files `specs\*.json`. The leaf-domain files are dated 07:36 to 08:12. The cover file `cover_10_12_13_19.json` is the version of 08:44:50. All times are those of the file system of this PC, which is about ten minutes behind the time quoted in my task.

**What I did not read.** I did not open `leafcheck.py`, `certify.py` or `checker_f1.cpp`. I read data files of f1 only: the leaf domains, the problem files, the run records and the cover file.

**Terms.** A class is a set of four unassigned marks on the board; its tiles are the 26 other marks, each carrying one square. A pattern is a board symmetry h = (sw, fx, fy) and a map from the 15 roles of the lemma to tiles. A statement (k, g) is, for a corner k, either (H1) (group 1) or the existence of s and s′ with (H2), (H3) and (G) (group 2). A tree is a search tree that proves one statement for every family of the class. A containment leaf is a node of a tree that is closed by the assertion that the statement holds on the whole node. Its leaf domain is, for each tile, the ranges of x, y, x + y and y − x and the runs of angle bins printed by f1's checker. K is the number of angle bins on the quarter turn.

**The set on which I verify.** For each tile of the statement I use the octagon cut out by the eight printed bounds, with exact rational vertices, times the union of the printed runs of bins. This set contains f1's leaf set (the union over bins of polygon times bin) and is contained in the set that f1's own verifier uses (independent ranges of the four coordinates and the hull of the bins).

**Tools.** python-flint 0.6.0 (arb balls, 128 bits), Python fractions, and my `d1_geom.py` of the first review for the formulas of the hypotheses. One thread; the 928 leaves take 13 seconds.

## Findings

### A. Review of the reduction

**1. The implication holds.** Let P be a packing in a square Q of side s ≤ L0, placed in the board, and let its unassigned set be that of the class (after the half turn of the board if necessary; I checked with exact fractions that the 30 marks are invariant under it). Its squares form a family that satisfies the class conditions of c1's SPEC.md, so each of the eight trees applies to it. The eight statements are the hypotheses (H1), (H2), (H3), (G) at the four corners for the 15 squares named by the pattern. Conditions (D) of the lemma hold because P is a packing, and conditions (W) of the lemma hold for the container h(Q) because every square lies in it. Theorem 1 then gives s ≥ U. The role maps of all 39 patterns are injective and use assigned marks only, so the 15 squares are distinct.

**2. The corner frames are right.** I derived the signs of LEAF_SPEC.md Section 2 from the definition of h and of the corner reflections: X = σ_x a and Y = σ_y b up to a constant, and the deviation in the frame is eps times the deviation on the board. The formulas of Section 3 are those of LEMMA.md: pV − zV is a, |pV − tV| is the distance in (H1b), q_T = r_T cos ψ, q_Z = r_Z cos φ, and d, d′, w, w′ are the quantities of (H2a) and (H3a). As a test I coded Sections 2 and 3 from the text and compared them with my first-review checker applied to the catalogue poses h(pose), at 4,000 random configurations, all eight symmetries and four corners. The largest of 144,000 differences is 2.1 × 10⁻¹⁵. In addition, the 499 side-U control packings stored in 40 problem files satisfy all eight statements under their patterns (3,992 evaluations, none failing). Thus the specification evaluates the hypotheses in the frames of the lemma.

**3. Theorem 1 may be applied to the packing's own container.** The hypotheses contain only differences of centres and angles; they are invariant under translation and contain no side. The board enters only through the class conditions, and the walls of Theorem 1 are those of h(Q). In my first review the certified margins were the same with L = 5 and with L = U in the frames (largest difference 1.4 × 10⁻⁹). Thus the side L0 > U of the board causes no conflict.

**4. The parameters s and s′ may depend on the leaf.** Theorem 1 asks, for each configuration, for one pair (s, s′) that serves (H2a), (H2b), (H3a), (H3b) and (G) at that corner. Any rule that supplies such a pair is admissible. f1's rule uses one pair for the configurations of a leaf with β ≥ 0 and another for β ≤ 0, and checks (H2) and (H3) for each pair on the whole leaf; my verifier uses one pair on each angle sub-box where β has one sign. Both rules give every configuration a single pair. The ranges 0 < s < 1, 0 < s′ < 1 at an east corner and 0 ≤ s′ ≤ 1 at a west corner, which Steps 2 and 3 of the proof need, are part of the statement and are checked.

**5. The proof of Theorem 1 uses nothing that a leaf box lacks.** Section 4 of LEMMA.md uses (W), (D) and the hypotheses, and no property of the regions N(T, ρ, δ). The angle representatives are those of the lemma: the leaf rule gives deviations strictly inside (−π/4, π/4), and a bin that contains π/4 for an axis-parallel square, or ±π/4 for a tilted one, is not admitted; my verifier rejects such a leaf as well. The conditions of order, a > 0 in (H1a), (H1c), (H2b) and (H3b), are verified on the leaf and not inherited. The sign rule of Section 6 of the lemma is one choice among many; what the proof needs is (G), and for β of one sign (G) is equivalent to the inequality with tan(|β|/2) that both verifiers check. cos β > 0, which Step 2 uses, follows from the representative and also from (G) itself.

**6. The eight trees may be combined, and the split trees cover the class.** Each tree proves a statement for every family of the class, so the eight statements hold together for every family; the hypotheses of different corners share no parameter. For class (10,12,13,19) two trees are replaced by pieces with restrictions, and f1 states that the cover condition is not checked by any program. I checked it from `cover_10_12_13_19.json` (version of 08:44:50). For each of the two trees, every one of 1,166,400 signatures (one bin for each of the two restricted tiles and one side for each of four half-planes) is admitted by at least one piece that has not been replaced, and the inside and outside forms of all 12 constraints are complementary. Thus the listed pieces cover every family. Of the final pieces, 22 of 58 and 8 of 34 have a record with the verdict PROVED on this PC, and f1's report of 09:03 states that one sub-domain of the south-west tree is still open. The cover check therefore shows that the list of pieces is complete; it does not show that the class is closed.

**7. What the reduction rests on.** These are not flaws; they are the inputs that must hold for the class theorem.

- The core property CP(L0, M, ρ) of the mark set and the injective assignment (c1's SPEC.md, Sections 1 and 8).
- The node states. A leaf is verified on the domain that f1's checker prints; the tree checker and its extension are f1's and unreviewed. LEAF_SPEC.md states the invariant in the union form, which is the form that c1's SPEC.md Section 9 now requires.
- Theorem 1 itself, which is a hand proof audited in my first review and not machine-checked.
- For a determination of s(26), the exclusion of every class outside the 39, which is not part of this step.

### B. The verifier

**8. Method.** The margins are those of `d1_geom.corner_quantities`, evaluated with a number type that keeps every quantity as an affine form in the centre coordinates with arb-ball coefficients that depend on the angles. For fixed angles every margin is affine in the centres, so its minimum over a product of convex polygons is attained at vertices; the lower bound is the lower end of the constant part plus, for each tile, the smallest lower end over the vertices. A branch and bound over the angle intervals makes the bound positive. Sine and cosine of an angle interval are enclosed from the end points. For group 2 the program computes on each sub-box the intervals of constant s and s′ that (H2a) and (H3a) allow, chooses rational values that leave equal room in (H2a), (H3a) and (G), and then verifies all inequalities with these values. The certified margin of a leaf is the smallest lower bound over its sub-boxes.

**9. The verifier reproduces the known thresholds.** On the box of half-width 0.036 around the catalogue position all eight statements are verified; the certified margin of group 1 is 8.46 × 10⁻⁴, compared with the bracket [8.510, 8.528] × 10⁻⁴ of my first review. On the box of half-width 0.037 group 1 is not verified at any corner, and the lower bound of (H1a) on a sub-box is −0.0032, the value at the explicit pose of my first review. Group 2 is verified at 0.037 with margins 0.23 to 0.37. This agrees with my first review: there the failure of (H2a) and (H3a) at 0.037 came from the fixed rule for s and s′ and not from the hypotheses. A box of half-width 0.035 around a point of the slide family with slides at the ends of their ranges is verified in all eight statements.

**10. The parts of the program pass separate tests.** At 468 points of f1's leaf domains (one vertex per octagon, one end of a bin run per angle, random s and s′) the value of every affine form equals a direct ball evaluation of `d1_geom.corner_quantities` at the catalogue pose; the largest of 1,916 differences is 5.3 × 10⁻³⁸. Each of the 24,128 octagons built from the files attains all eight printed bounds exactly and exceeds none, so my polygons are the sets cut out by the bounds and not smaller sets. Thus the forms and the domains on which the bounds are taken are the intended ones.

**11. Differences from f1's verifier.** The three differences are the set (octagon times bin runs, against independent ranges times bin hull), the arithmetic (affine forms with ball coefficients and subdivision of the angles, against intervals with exact end points) and the choice of s and s′ (balanced on each sub-box, against the ends of the admissible intervals moved by μ = 10⁻⁴). Consequently the two programs can be compared on verdicts and, for group 1, on margins; for group 2 f1's margin is 10⁻⁴ by construction and mine is larger.

### C. The leaves

**12. All 928 leaves on this PC are verified, and the verdicts agree with f1's.** The table lists every leaf-domain file. The count of leaves in each file equals the count `hleaves` in the final line of f1's checker.

| class | K | corner, group | piece | H leaves | verified by me | not verified | my smallest certified margin (binding inequality) | f1: verified | f1: smallest margin |
|---|---|---|---|---|---|---|---|---|---|
| (7,10,13,17) | 270 | SW, 1 | | 6 | 6 | 0 | 0.025583 (H1b) | 6 | 0.025585 |
| (7,10,13,17) | 270 | SE, 1 | | 4 | 4 | 0 | 0.0016016 (H1b) | 4 | 0.0016061 |
| (7,10,13,17) | 270 | SE, 2 | | 46 | 46 | 0 | 0.026888 (G) | 46 | 0.0001 |
| (7,10,13,17) | 270 | NW, 1 | | 2 | 2 | 0 | 0.0080724 (H1b) | 2 | 0.0080770 |
| (7,10,13,17) | 270 | NW, 2 | | 1 | 1 | 0 | 0.32881 (H2a) | 1 | 0.0001 |
| (7,10,13,17) | 270 | NE, 1 | | 3 | 3 | 0 | 0.0073200 (H1b) | 3 | 0.0073234 |
| (7,10,13,17) | 270 | NE, 2 | | 44 | 44 | 0 | 0.026107 (G) | 44 | 0.0001 |
| (7,10,13,17) | 180 | SE, 2 | | 486 | 486 | 0 | 0.0010544 (G) | 486 | 0.0001 |
| (7,10,13,17) | 180 | NE, 2 | | 335 | 335 | 0 | 0.00082274 (G) | 335 | 0.0001 |
| (10,12,13,19) | 270 | SW, 2 | a0_b0 | 1 | 1 | 0 | 0.11175 (H2a) | 1 | 0.0001 |
| (10,12,13,19) | 270 | SW, 2 | q02_a0_r06 | 0 | 0 | 0 | no containment leaf | 0 | |
| total | | | | 928 | 928 | 0 | | 928 | |

For the four trees of group 1 my margins are below f1's by 2 × 10⁻⁶ to 5 × 10⁻⁶. One possible explanation is that my bound is the result of a finite subdivision and has not fully converged; the smallest margin at 80 sampled points of the tree (SE, 1) is 0.001606, which is f1's value. The 20 leaves of the two K = 180 trees that f1's ball arithmetic left undecided are among the 821 that my program verifies.

**13. Leaves that I could not verify because the files are absent.** f1's report and run records list exact checks of further trees: eight trees each of (10,14,16,17), (12,13,14,15), (5,14,16,17) and (7,10,13,18), three trees of (8,10,13,17), the tree (SW, 2) of (7,10,13,17) at K = 270, six further trees of (7,10,13,17) at K = 180, and about 30 pieces of (10,12,13,19). Their leaf-domain files are not in `chk\`; according to f1's report they are kept on the cluster. The program `d2_all.py` verifies every file that appears there and rewrites the table; it takes under a second per tree.

**14. The leaf domains contain every known packing of the class.** This is a necessary condition on f1's leaf-domain files that can be tested from data: a side-U packing of the class cannot lie in an exclusion leaf, so in every tree it must lie in the domain of a containment leaf, with all 26 tiles. I assigned marks to the side-U configurations of the search in their 8 images by the rule of c1's SPEC.md, which gives 28,902 images in class (7,10,13,17) and 634 in class (10,12,13,19), the counts of f1's census. In each of the nine trees of class (7,10,13,17) on this PC every one of the 28,902 packings lies in exactly one leaf domain and none lies outside; all 634 packings of class (10,12,13,19) lie in the single leaf of the piece a0_b0. Thus the files pass this test; it does not replace an independent derivation of the node states.

**15. Controls.** Each control has a stated expected outcome.

- Sampling. At 16,840 points drawn in the domains of 842 leaves (interior points and vertices), evaluated in floating point after the symmetry with s and s′ decided per point, every hypothesis of the group holds. Expected: none fails.
- Enlarged boxes. I enlarged every octagon by E in all eight directions (E from 0.001 to 0.1) or every run of bins by N bins at both ends (N from 1 to 30) for the 106 leaves at K = 270. Of 954 enlarged tests 731 are accepted and 223 rejected. For group 1 the rejections begin at E = 0.001 (1 of 15 leaves) and reach 15 of 15 at E = 0.03 and at N = 10; for group 2 they begin at E = 0.1 (67 of 91) and at N = 30 (80 of 91). For 215 of the 223 rejected tests a random search finds a pose of the enlarged domain at which a hypothesis fails; for the other 8 it finds none in 600 points, so these rejections may be conservative. At 146,200 points sampled in the accepted enlarged domains no hypothesis fails. Expected: rejection once a hypothesis fails and no false acceptance.
- Wrong role map. With the tiles of two roles exchanged (seven exchanges, among them two arms, two inner squares, two column squares, the centre and an arm), every tree that uses an exchanged role has all its leaves rejected (313 leaf tests, none verified), and every other tree is unchanged (429 leaf tests, all verified).
- Wrong symmetry. With each of the seven other board symmetries in place of the pattern's, 741 of 742 leaf tests are rejected. The accepted one is the tree (NW, 2) under the symmetry (1,1,0), which differs from the pattern by a reflection in x. This acceptance is correct: at a west corner the statement of group 2 involves only the corner square and the inner square, and it is invariant under the reflection of the frame in X together with s → 1 − s and s′ → 1 − s′. It is therefore the same statement about the same two squares.
- Data. The header of the one certificate on this PC (tree (SW, 2) of class (7,10,13,17), K = 270) has the same L, RHO, 30 marks, 271 grid points and tile list as the problem file from which I take the grid.

## Limitations

The verdicts hold for the leaf domains as printed by f1's checker. I did not derive the node states, so an error in the tree checker would not be seen here.

I verified the files that are on this PC: 106 of the 351 containment leaves that f1 reports as exactly checked at K = 270 and 821 of the 895 at K = 180, and one leaf of a piece of class (10,12,13,19). The verdict "no disagreement" covers these only.

My program is rigorous if python-flint's ball arithmetic is correct and if `d1_geom.corner_quantities` states the hypotheses of the lemma; the second point was tested in my first review against the author's verifier. The program takes the angle grid and the pattern from f1's problem files; I compared them with a certificate header in one case.

The certified margins are lower bounds after a finite subdivision. For group 2 they depend on my choice of s and s′ and are not comparable with f1's.

The cover check uses the list of pieces in the cover file. It does not show that each piece was run with exactly these restrictions, and most pieces have no PROVED record on this PC.

The review of the reduction assumes Theorem 1. A failure of a containment leaf in a class outside the 39 would be information about that class, as the task says; none of the 928 leaves examined here fails.

## Next steps

The first step is to copy the leaf-domain files of the cluster runs (`<cluster work folder>/f1/chk/` according to f1's report) into `f1_endgame\chk` and to run `python d2_all.py` in this folder with the project's Python; it verifies new or changed files and rewrites `leaf_table.md` and `chk_summary_all.json`. The test of finding 14 is `python d2_domain_cover.py`.

The second step is an independent derivation of the node states at the H leaves, by c1's or e1's checker extended with the H leaf and the two header lines of LEAF_SPEC.md Section 5, with the states written in the format of Section 6 so that this verifier can read them.

The third step is to let a certificate carry the four numbers s+, s′+, s−, s′− of each leaf of group 2, as LEAF_SPEC.md suggests; two verifiers could then be compared on the same inequalities.

The fourth step is to complete and record the pieces of class (10,12,13,19); the cover check `d2_cover.py` can be run again on the final cover file.

## Files written (all in d2_leaf_review)

- `RESULTS.md`: this report.
- `d2_leaf.py`: the leaf verifier (affine forms with arb coefficients, branch and bound, choice of s and s′); `d1_geom.py`, `d1_thm1_check.py`: copies of my modules of the first review.
- `d2_chk.py`, `d2_all.py`, `leaf_table.md`, `chk_summary_all.json`, `leaves_*_final.json`: reader of f1's leaf-domain files, incremental runner, table and per-leaf results.
- `d2_test_regions.py`, `test_regions.json`, `test_regions_margins.json`, `run_test_regions.out`: tests on boxes with known answers.
- `d2_controls.py`, `controls_sample.json`, `controls_packings.json`, `controls_inflate.json`, `controls_wrong.json`, `run_controls_*.out`: the controls.
- `d2_spec_check.py`, `spec_check.json`: comparison of LEAF_SPEC.md Sections 2 and 3 with the hypotheses of the lemma.
- `d2_cover.py`, `cover_check.json`: cover condition of the split trees.
- `d2_selftest.py`, `selftest.json`, `octagon_check.json`: tests of the affine forms and of the octagons.
- `d2_domain_cover.py`, `d1_census.py` (copy), `domain_cover.json`, `run_domain_cover.out`: test that the leaf domains contain the side-U packings of the class.
- `patterns_check.json`, `cert_header_check.json`, `marks_symmetry_check.json`: checks of the patterns, of one certificate header and of the half-turn symmetry of the marks.
- `LEAF_SPEC_as_read_0852.md`: the version of f1's specification that this report refers to.
