# Best known packings of 26 unit squares: exact reconstruction and local optimality

## Question and answer

The question is whether the best known packings of 26 unit squares, both of side U = (7 + 3 sqrt 2)/2 = 5.62132034355964257320253308631, can be improved by a small change, and what holds the side at U.

The answer is that they cannot be improved locally. I rebuilt the nine-tilt and the seven-tilt arrangement with coordinates in Q(sqrt 2) and verified both exactly. The linear program that looks for a first-order decrease of the side has optimum 0 for both, and I verified a dual certificate exactly over Q(sqrt 2). The side is held at U by 15 of the 26 squares through 22 contacts. For these 15 squares the first-order test is sufficient and not only necessary: every first-order motion that does not increase the side is a pure translation of some squares along contact lines, and the side is exactly constant along such translations. Thus every packing in a neighbourhood of either arrangement has side at least U. No packing with side below U was found by any computation reported here.

The two arrangements belong to one connected family of packings of side U. Near the catalogue arrangements this family has dimension 25 at the generic points I sampled.

## Setup

**Sources.** I read Friedman's survey (section 3), the three catalogue files square-26.svg, square-26b.svg and square-26c.svg, the tracker record n-026.md and the tracker file packing/cases/gobel_offcentre/packing.py as text. I wrote all code myself.

**Coordinates.** The container is [0, U]^2. I use the coordinates of the catalogue files. Squares are numbered 0 to 25, and the same index denotes the same square in both arrangements (files `coords_*.txt`).

**The nine-tilt arrangement.** The construction rule with (a, b) = (2, 3) gives a rectangle of width W = U - 1 and height U. Each corner of the rectangle holds a staircase of three axis-aligned squares. A 3 x 3 block of squares at 45 degrees is centred at (W/2, U/2). A column of five axis-aligned squares fills the strip [U-1, U] x [0, U], which leaves 0.62132 of free length. The rule does not fix the heights of the column squares. I use three variants: heights 0, 1, (U-1)/2, U-2, U-1 (file square-26b.svg, called `nine_tilt_sym`), heights 0, 1, U-3, U-2, U-1 (file square-26.svg, `nine_tilt_split`) and heights 0, 1, 2, 3, 4 (tracker rule, `nine_tilt_stack`).

**The seven-tilt arrangement.** In file square-26c.svg the two side corner squares of the tilted block are replaced by the axis-aligned squares [0,1] x [(U-1)/2, (U+1)/2] and [U-2, U-1] x [(U-1)/2, (U+1)/2], and the column is the one of `nine_tilt_sym`. I call these two squares, in either arrangement, the pocket squares (indices 19 and 20). The other 24 squares are identical in `nine_tilt_sym` and `seven_tilt`.

**First-order test.** The unknowns are a velocity (vx, vy, omega) for each square and the rate sigma of the side, 79 in total. Each contact with zero gap gives linear rows of the form row . d >= 0. A vertex on a wall gives one row. A vertex of one square on an edge of another gives one row. Two squares that share a segment of positive length give two rows, one at each end of the shared segment; counted per vertex involved these are four vertex-against-edge conditions, which coincide in pairs at first order. Two squares that touch only vertex to vertex give a disjunction of rows; I leave these contacts out, which enlarges the set of allowed motions and so makes a negative result stronger. A stress certificate is a set of nonnegative multipliers on the rows whose weighted sum equals the row that reads off sigma. If it exists, every first-order motion has sigma >= 0.

**Tools.** Exact arithmetic uses numbers a + b sqrt 2 with rational a, b (`sq26lib.py`). Linear and mixed-integer programs were solved with scipy (HiGHS) and cross-checked with Gurobi 12.0.3; the nonconvex global solves used Gurobi. The last section states which solver produced which number.

## Findings

**1. Both arrangements are valid packings, verified exactly.** For each of the four coordinate sets I checked the 104 wall conditions and the 325 pairs with an exact separating-axis test in Q(sqrt 2). No condition is violated; the smallest slack and the smallest separation are exactly 0. A second checker with a different method (exact area of the clipped intersection of each pair, `check_independent.py`) gives the same verdict for all four sets, and it rejects a control in which one square is shifted by 1/1000. The centres and orientations agree exactly with my transcription of the three catalogue files. Thus the upper bound s(26) <= U is confirmed for nine tilted and for seven tilted squares.

**2. Contacts.** `nine_tilt_sym` has 38 vertices on walls and 50 pairs with zero gap: 26 share a segment, 8 are a vertex on an edge, and 16 touch vertex to vertex. `seven_tilt` has 40 vertices on walls and 45 pairs with zero gap (23, 8 and 14). The full lists are in `out_02_contacts_lp.txt`. This gives 98 first-order rows for `nine_tilt_sym` and 94 for `seven_tilt`.

**3. The first-order linear program has optimum 0, with an exact certificate.** For both arrangements the minimum of sigma over all first-order motions is 0, compared with the negative value that an improving direction would give. The certificate has 26 positive multipliers: 1/4 on eight wall contacts, sqrt 2 / 4 on four vertex-on-edge contacts, 1/4 on six ends of shared segments between aligned squares, and (sqrt 2 - 1)/8 and (sqrt 2 + 1)/8 on the two ends of four shared segments between tilted squares. The multipliers on the walls x = U and y = U sum to 1/2 each. I verified the identity "sum of multipliers times rows = sigma" exactly over Q(sqrt 2) (`certificates.json`). Thus no infinitesimal motion of the 26 squares decreases the side.

**4. Fifteen squares and 22 contacts determine U.** The rows that can carry a positive multiplier in some certificate are 40 of the 98, and they involve exactly 15 squares. Removing any one of the 15 leaves no certificate, and the smallest number of squares in a certificate is 15, so this set is the unique minimal one for `nine_tilt_sym` and `seven_tilt`. I call them the core squares:

- the four corner squares [0,1]x[0,1], [U-2,U-1]x[0,1], [0,1]x[U-1,U], [U-2,U-1]x[U-1,U] (indices 0, 3, 6, 9);
- the four aligned squares next to them, [0,1]x[1,2], [U-2,U-1]x[1,2], [0,1]x[U-2,U-1], [U-2,U-1]x[U-2,U-1] (indices 1, 4, 7, 10), each with one vertex on a tilted square, at P1 = (1,2), P2 = (U-2,2), P4 = (1,U-2), P3 = (U-2,U-2);
- five tilted squares in the shape of a plus: the centre square of the block (index 15) and its four edge neighbours (12, 14, 16, 18);
- the two column squares [U-1,U]x[1,2] and [U-1,U]x[U-2,U-1] (indices 22, 24).

The 22 contacts are 8 wall contacts and 14 pair contacts. The four corner squares of the tilted block, the four outer staircase squares and three column squares carry no stress. One way to read the value of U is the following. Across the plus, (P3 - P1) . (1,1)/sqrt 2 = 3 and (P2 - P4) . (1,-1)/sqrt 2 = 3, three tilted unit widths each. Adding the two gives (U - 3) + (U - 4) = 3 sqrt 2, where 3 and 4 are the numbers of aligned unit widths between the walls and the points P horizontally and vertically. Thus 2U - 7 = 3 sqrt 2.

**5. The first-order test is sufficient here: both arrangements are local minima of the side.** A zero optimum alone does not prove local optimality, because the packing is not rigid. The additional fact is the following. Consider only the 40 rows of finding 4 and only the 15 core squares. (a) There is a certificate that is strictly positive on all 40 rows, verified exactly (`retained_certificate_*.json`, smallest multiplier 0.0518). Consequently every first-order motion with sigma <= 0 satisfies all 40 rows with equality and has sigma = 0. (b) The exact rank of these rows together with sigma is 36 out of 46 unknowns, and the rank does not change when the 15 rotation rates are appended. Consequently the motions in (a) form a 10-dimensional linear space of pure translations: each corner square along its wall, each of the four outer squares of the plus along its shared edge with the centre square, and each of the two core column squares along the wall. I call these ten squares the sliding core squares and the other five (indices 1, 4, 7, 10, 15) the rigid core squares.

The argument that turns (a) and (b) into local optimality is short. Every row comes from a signed distance between a vertex and an edge line or a wall, and for fixed angles such a distance is an affine function of the translations. Since the rows vanish on the ten translations, the distances vanish identically on the affine space M spanned by them through the packing. Suppose packings x_k converge to the arrangement with side below U. Let n_k be the difference between x_k and its nearest point on M, restricted to the core. Then n_k is not zero, and a limit d of n_k/|n_k| is orthogonal to M, has sigma <= 0, and satisfies every row (for two squares sharing a segment, either of the two possible separating edge lines yields the two end rows, because the gap rate is linear along the line). By (a) and (b), d lies in M, a contradiction. The same argument gives a linear growth: to first order S - U >= c times the distance of the core from M. With the largest of the 35 transverse coordinates of the core as distance, I computed c = 0.0469 by linear programming (`out_06_rates_loosen.txt`); a rotation of the centre square of the plus costs 0.5 per radian. Thus there is no second-order question inside the core: the only directions in which the side does not grow linearly are exact translations along which it is constant.

**6. Loose squares and the family of side-U packings.** With the other 25 squares held fixed, 5 squares of `nine_tilt_sym` can move: the two pocket squares (each can translate 0.18934 away from the block) and the three middle column squares (each can slide 0.31066). This matches the tracker's figures of 5 loose squares and a slide of 0.31066. The same test gives 4 squares for `nine_tilt_split` and `nine_tilt_stack` (column slide 0.62132) and 9 for `seven_tilt`, where the four outer squares of the plus can also slide 0.07322 toward the pockets. Collective motions go further. By finding 5, in any packing of side U near the arrangement the five rigid core squares keep their position, the ten sliding core squares only translate along their lines, and the other eleven squares are restricted only by non-overlap. The linear span of all first-order motions has dimension 43 = 10 + 3 x 11 when vertex-to-vertex contacts are ignored. That figure is not attained: a mixed-integer program shows that the closed contacts outside the 40 rows cannot all be opened at once. One reason is that the top corner square of the block can retreat along only one of its two neighbours, so only one of the two adjacent staircases is released. At the 238 sampled family points where the count is unambiguous the dimension is 25: five squares move freely with three parameters each and ten squares slide. I did not prove that 25 is the maximum over all branches.

**7. The two arrangements are connected through packings of side U.** With the other 25 squares fixed, each pocket square can be moved from its 45-degree position to its axis-aligned position. I computed a path of 601 poses for each. Along the middle part the smallest clearance is 0.0093, and the displacement between consecutive poses is smaller than the clearance by at least 0.0073, so the interpolated motion is free of overlap. The first and last parts are pure translations whose separation I evaluated at all breakpoints. This agrees with the remark in file square-26c.svg that the seven-tilt version is continuously transformable from the main version. The three column variants are connected by sliding column squares.

**8. Exploration of the family and of its neighbourhood.** I sampled 330 packings of side exactly U by a random walk that starts at `nine_tilt_sym` or `seven_tilt`, moves the sliding core squares only along their lines and gives general moves to the eleven other squares. Corner squares slid up to 0.293, outer squares of the plus up to 0.207, column squares up to 0.621, and free squares rotated up to 0.24 rad. At all 330 samples the first-order linear program has optimum 0, sigma is forced to 0, and the core admits only the slides. From every sample I perturbed all 26 squares uniformly in [-p, p] in each centre coordinate and angle and minimised the side by sequential linear programming.

| p | runs | converged | within 1e-9 of U | above U | below U |
|---|---|---|---|---|---|
| 1e-4 | 330 | 330 | 330 | 0 | 0 |
| 1e-3 | 330 | 330 | 330 | 0 | 0 |
| 1e-2 | 330 | 330 | 330 | 0 | 0 |
| 0.05 | 330 | 328 | 328 | 0 | 0 |
| 0.1 | 330 | 322 | 312 | 10 | 0 |
| 0.2 | 330 | 262 | 240 | 22 | 0 |

A run counts as converged when its largest overlap or wall excess is below 1e-10. Of the 1,902 converged runs, 1,870 returned to U, 32 ended above U (by up to 0.105), and none ended below U; the smallest value of S - U is -8.9e-16, which is rounding. Thus the numerical search agrees with finding 5 and extends it along the sampled part of the family.

**9. Global solves over a box with Gurobi (numerical).** I minimised the side with Gurobi's nonconvex solver over the box in which every centre coordinate and every angle of the 15 core squares is within r of its value in the arrangement. The model keeps only the 14 stress-carrying pair contacts and the walls, so it is a relaxation of the 26-square problem in that box and its lower bound applies to it. Because the core is the same, the bound holds for boxes around `nine_tilt_sym` and around `seven_tilt`. Two formulations were compared. With binaries that select the separating edge line, 90 seconds were not enough: the lower bound stayed at U - 3.4e-6 for r = 0.001, U - 5.2e-5 for r = 0.003 and U - 5.0e-3 for r = 0.01. One possible explanation is the weak big-M relaxation of the ten shared-segment contacts. The second formulation has no binaries: points at parameters eps and 1 - eps of each shared edge must lie outside the other square's edge line, which is implied by non-overlap everywhere in the box when eps > L r + 6 r^2 (derivation in `10_gurobi_obbt.py`; valid for r < 0.0259). Preceded by a tightening of the angle ranges with the cut S <= U + 1e-8, it closes the gap.

| r | status | nodes | time (s) | lower bound - U |
|---|---|---|---|---|
| 0.001 | optimal | 1 | 4 | 0.0 |
| 0.003 | optimal | 1 | 4 | -8.2e-10 |
| 0.01 | optimal | 1 | 7 | -2.7e-9 |
| 0.02 | optimal | 1 | 11 | +9.6e-9 |
| 0.025 | optimal (gap 1e-7) | 90,085 | 55 | -1.0e-7 |

Thus, within solver tolerances, no packing whose 15 core squares lie within 0.025 of their positions has side below U - 1e-7. The value +9.6e-9 at r = 0.02 exceeds the true optimum U, which shows that these bounds are accurate to about 1e-8 and not better.

## What this means for a proof of optimality

The binding structure is small and explicit: 15 squares, 8 wall contacts and 14 pair contacts, with 2S - 7 >= 3 sqrt 2 as the inequality to be proved. Locally the proof is complete in the sense of finding 5, and it needs only linear algebra over Q(sqrt 2). The optimal set is not a point. Near the catalogue arrangements it consists of packings in which five squares are fixed, ten squares slide along fixed lines and eleven squares are free; its dimension is 25 at the sampled generic points, and the nine-tilt and seven-tilt arrangements lie in the same connected component. Consequently a proof of global optimality cannot aim at uniqueness. It has to show that every packing of 26 squares contains a configuration that forces 2S - 7 >= 3 sqrt 2, or exclude all other configurations by a separate bound. For a rigid plus of five squares turned by an angle phi and held by four axis-aligned squares, a short hand calculation gives 2S - 7 >= (3 sqrt 2 + |sin phi|)/cos phi; its slope 1/2 at phi = 0 agrees with the rate computed in finding 5, but I did not verify the formula beyond first order.

## Which solver produced which result

All linear programs of findings 3 to 6 and 8, the two mixed-integer programs for the smallest certificate, and the steps of the sequential linear programming were solved with scipy 1.13 (HiGHS). I then cross-checked the first-order linear program and its dual with Gurobi 12.0.3 (Threads = 2, FeasibilityTol = OptimalityTol = IntFeasTol = 1e-9). Gurobi returns min sigma = 0, the same as scipy. Its dual solution has the same sum of multipliers, 7/2 + 2 sqrt 2 = 6.328427124746, and the same 15 squares, but it is a different vertex: the certificate is not unique in which end of a shared segment carries the force. I solved Gurobi's multipliers exactly on their support and verified that they are positive and satisfy the identity exactly. Gurobi also confirms 15 as the smallest number of squares and 26 as the smallest number of rows in a certificate. Finding 9 was obtained with Gurobi only (NonConvex = 2, MIPGapAbs = 1e-7). The statements of record are the exact checks over Q(sqrt 2); every Gurobi and scipy number is floating point.

## Limitations

The local optimality argument of finding 5 is my own derivation. Its two hypotheses were verified in exact arithmetic, but the argument itself was not checked by a second party or a proof assistant, and it gives no explicit size for the neighbourhood. Finding 9 supplies a size of 0.025 only numerically, and only for boxes centred at the catalogue position of the core.

The family was explored by sampling. The 330 samples cover slides up to the figures quoted, but they do not cover every branch, so the dimension 25 is the largest found and the statement that the first-order optimum is 0 along the family is verified only at the samples.

The minimisation of finding 8 is a local method started near the family. It says nothing about packings far from it, and the 32 runs that ended above U were not examined further.

The path of finding 7 was verified in floating point with a margin of 0.0073, not exactly. The centres read from the catalogue files and the construction were both written by me, so their agreement is a consistency check and not an independent one. The tracker's own witness coordinates were not available; I compared only its two published figures.

## Next steps

A direct extension is an exact version of finding 9: interval or rational arithmetic on the binary-free model would turn the numerical radius into a proved one. A second step is to repeat finding 9 with boxes centred at other points of the family and with larger radii, which requires a formulation that remains valid beyond r = 0.0259. A third step is to classify the branches of the family and settle whether 25 is its dimension.

## Files (all in a1_local)

- Coordinates, exact and 30 digits: `coords_nine_tilt_sym.json/.txt`, `coords_nine_tilt_split.json/.txt`, `coords_nine_tilt_stack.json/.txt`, `coords_seven_tilt.json/.txt`.
- Libraries: `sq26lib.py` (exact arithmetic, constructions, checker, contacts, rows), `numlib.py` (floating-point geometry, sequential linear programming).
- Scripts and their outputs: `01_build_verify.py` (`out_01_build_verify.txt`), `check_independent.py` (`out_check_independent.txt`), `02_contacts_lp.py` (`out_02_contacts_lp.txt`, `certificates.json`), `03_flex.py` (`out_03_flex.txt`, `retained_certificate_*.json`), `04_explore.py` (`explore_*.json`, `log_explore_*.txt`), `05_connect.py` (`out_05_connect.txt`, `connect_paths.json`), `06_rates_loosen.py` (`out_06_rates_loosen.txt`), `07_family_stats.py` (`out_07_family_stats_*.txt`), `08_gurobi_crosscheck.py` (`out_08_gurobi_crosscheck.txt`), `09_gurobi_global.py` (`out_09_gurobi_global.txt`, `gurobi_global_core.json`, `gurobi_core_r*.log`), `10_gurobi_obbt.py` (`out_10_gurobi_obbt.txt`, `gurobi_obbt.json`, `gurobi_obbt_edgepoint_r*.log`).
