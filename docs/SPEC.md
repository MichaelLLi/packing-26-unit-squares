# Specification of the exclusion certificates

This file states what a certificate proves and how it is checked, in enough detail to write a checker without reading my code. Two checkers written from it exist in this folder: `checker_fast.cpp` (used for every class) and `checker.py` (reference).

## 1. Statement proved

**Data.** A board side L (rational), a finite set M of marks in the board (rational coordinates, indexed from 0 in the order of the file), a core half-side rho (rational, 0 < rho < 1/2), and a number n of squares.

**Squares.** A unit square S is closed. It has a centre c and a side angle theta, which can be taken in [0, pi/2] because S is invariant under quarter turns of its frame. Its axes are u = (cos theta, sin theta) and v = (-sin theta, cos theta). The own norm of S is N_S(p) = max(|u.p|, |v.p|), so S = {p : N_S(p - c) <= 1/2}. S lies in the board [0, L]^2 exactly when both coordinates of c lie in [h(theta), L - h(theta)] with h(theta) = (cos theta + sin theta)/2.

**Core property CP(L, M, rho).** For every unit square S in the board some mark m has N_S(m - c) <= rho. This is a hypothesis of the method. It is verified separately by `coverage.py` (Section 7).

**Assignment.** Let S_1, ..., S_n be unit squares in the board with pairwise disjoint interiors (boundary contact allowed). For each k choose a mark m(k) that minimises N_{S_k}(m - c_k) over M; ties are broken arbitrarily. By CP, N_{S_k}(m(k) - c_k) <= rho < 1/2, so m(k) is an interior point of S_k. Interiors are disjoint, so k -> m(k) is injective. The set U of the |M| - n marks that are not chosen is the unassigned set of the packing, and A = M \ U is the assigned set. I write S_m for the square that chose m.

**Conditions.** For every m in A the square S_m satisfies:
- (W) S_m lies in the board;
- (C) N_{S_m}(m - c_m) <= rho;
- (N) N_{S_m}(m' - c_m) >= N_{S_m}(m - c_m) for every mark m' in M;
- (A) no mark m' in A other than m lies in the open interior of S_m, because m' is an interior point of S_{m'};
- (D) the interiors of S_m and S_{m'} are disjoint for m' in A, m' different from m.

**Lemma proved by one certificate.** A certificate names a list T of tiles (marks) and a set ASSIGNED containing T. If the checker accepts it, then there is no family of unit squares {S_m : m in T} that satisfies (W), (C), (N) for all marks of M, (A) for the marks m' in the set USED that the checker prints (a subset of ASSIGNED that contains T), and (D) among the tiles. Consequently no packing exists whose unassigned set is disjoint from USED. In all production runs T = ASSIGNED = A, so USED is a subset of A and the certificate excludes the class U = M \ A.

**Symmetry.** If g is one of the eight symmetries of the board and g(M) = M, then g maps a packing with unassigned set U to a packing with unassigned set g(U), because N is preserved by isometries. Hence one excluded representative per orbit of unassigned sets suffices.

**Theorem for a board.** If CP(L, M, rho) holds and every (|M| - n)-subset of M lies in the orbit of a set U for which an accepted certificate has USED disjoint from U, then n unit squares with disjoint interiors do not fit in a square of side L. Because the minimum s(n) is attained and a packing in a smaller square also lies in the larger one, s(n) > L.

## 2. Certificate file

A text file. Header lines, then the line `PROOF`, then the proof tree, one step per line.

```
L p/q
RHO p/q
MARKS k            followed by k lines "x y" with x, y written as p/q
GRID K+1           followed by K+1 lines "p q": breakpoints t_j = p/q of t = tan(theta/2), t_0 = 0 < t_1 < ... < t_K = 1
TILES r i_1 ... i_r        mark indices of the tiles; tile number = position in this list, from 0
ASSIGNED s i_1 ... i_s     mark indices assumed assigned; must contain the tiles
PROOF
```

## 3. Exact geometry of the angle grid

For the breakpoint t_j = p/q put U_j = (q^2 - p^2, 2pq) and R_j = q^2 + p^2, so the unit vector at angle theta_j = 2 arctan t_j is u_j = U_j / R_j. Bin a (0 <= a < K) is the closed interval [theta_a, theta_{a+1}]; the checker requires its width to be below a quarter turn. Every angle in [0, pi/2] lies in at least one bin.

**Wall box of bin a.** h_a = min((U_a.x + U_a.y)/(2 R_a), (U_{a+1}.x + U_{a+1}.y)/(2 R_{a+1})). Because h is concave on [0, pi/2], h(theta) >= h_a on the bin, so every centre of a square in the board with angle in the bin lies in the box [h_a, L - h_a]^2 (empty if L - h_a < h_a).

**Inner shape I_a.** A convex polygon contained in the unit square centred at the origin with side angle theta, for every theta of the bin. With s = u_a x u_{a+1} (cross product) and c = u_a . u_{a+1}, its twelve vertices are the four quarter-turn rotations of A = u_a / 2, B = u_{a+1} / 2 and K = u_{a+1}/2 + ((1 - s)/(2c)) J u_{a+1}, where J is the quarter turn (x, y) -> (-y, x), in the order A, B, K, JA, JB, JK, ... A checker must not trust this formula. It verifies (i) each vertex p satisfies max over theta in the bin of e(theta).p <= 1/2 for each of the four signed axes e = u, Ju, -u, -Ju: if p lies in the closed cone spanned by e(theta_a) and e(theta_{a+1}) the requirement is |p|^2 <= 1/4, otherwise it is e(theta_a).p <= 1/2 and e(theta_{a+1}).p <= 1/2; (ii) the cycle is convex and counter-clockwise: for each edge from p to q the outward normal is nu = (q.y - p.y, p.x - q.x) and every vertex w has nu.w <= nu.p. The facets (nu, h = nu.p) are then the facets of I_a. I_a is centrally symmetric. The support of I_a in a direction nu is the maximum of nu.w over its vertices.

## 4. State and steps

The state holds, for every tile i and bin a, a closed convex polygon P[i][a] with exact rational vertices (possibly a segment, a point or empty), initially the wall box of bin a. It also holds for every tile a finite set G[i] of lattice points (integers in units of 2^-22), initially the single lattice point nearest to the mark; this needs rho + 2^-22 <= 1/2. G is used only by step types that the production runs do not use (they are described for completeness).

**Invariant.** For every family of squares that satisfies the conditions of Section 1 and lies in the region of the current node, and for every tile i and every bin a that contains the angle of S_i, the centre of S_i lies in P[i][a]. Every point of the convex hull of G[i] lies in S_i.

**Cut** `C i a A B C r x y` (integers). Let c = C/1024. The removed piece is X = P[i][a] intersected with {A x + B y >= c} and the new polygon is P[i][a] intersected with {A x + B y <= c}; both are closed. If A = B = 0 then C must be negative, X is the whole polygon and the new polygon is empty. If X is not empty the checker verifies the reason r on every vertex w of X. Below m is the mark of tile i, E_k = J^e U_k for the stated e, and k ranges over the two endpoints a and a+1 of the bin.
- r = 0 (core, e = x): E_k.(m - w) > rho R_k for both k. Then e(theta).(m - c) > rho on the whole bin and piece, which violates (C).
- r = 1 (nearer mark m' = mark x, different from m, e = y): for both k and for each g in {E_k, J E_k, J^2 E_k, J^3 E_k}: E_k.(m - w) > g.(m' - w). Then N(m' - c) < N(m - c) on the bin and piece, which violates (N). The expression is linear in (cos theta, sin theta), so strict positivity at both endpoints gives it on the bin.
- r = 2 (assigned mark m' = mark x in the open square): x must be in ASSIGNED and different from the mark of the tile; for every facet (nu, h) of I_a: nu.(m' - w) < h. Then m' lies in the open interior of S_i, which violates (A). The checker adds x to USED.
- r = 4 (overlap with every pose of tile j = x, j different from i): for every bin b with P[j][b] not empty and every facet normal nu of I_a and of I_b: max over the vertices p of P[j][b] of nu.p, minus min over the vertices w of X of nu.w, is less than (support of I_a in nu) + (support of I_b in nu). Then c_j - c_i lies in the open interior of I_a + I_b for all remaining poses of tile j, so the interiors overlap, which violates (D).
- r = 3 (ban by forced points of tile j = x): G[j] must have at least two points; for every facet normal nu of I_a and every edge normal nu of the hull of G[j]: nu.w < (support of the hull of G[j]) + (support of I_a). Then the open inner shape at c_i meets a point of S_j.

**Forced points** `G j k x1 y1 ... xk yk`: each new point g must satisfy nu.g - min over the vertices p of P[j][b] of nu.p <= h for every non-empty bin b and every facet (nu, h) of I_b; then G[j] becomes the hull of the old and new points.

**Split** `S i kind v`, followed by the proof of the first child and then of the second. kind 0: x <= v/1024 and x >= v/1024 applied to all polygons of tile i; kind 1: the same for y; kind 2: the first child keeps the bins a < v of tile i, the second keeps the bins a >= v (the others become empty). Both sides are closed, so the children cover the parent.

**Leaf** `E i`: all polygons of tile i must be empty. **Leaf** `M i j x y`: the lattice point (x, y) must be strictly inside the hulls of G[i] and G[j], which must be proper polygons.

The certificate is accepted when the tree is consumed exactly and every check holds. All comparisons are exact; no floating point is involved.

## 5. Production pipeline and records

`prove.py` runs the engine on a class, joins the proof tree to the exact header, runs `checker_fast` on the file and records the class as closed only if the checker prints `ACCEPT`. The record keeps the unassigned set, the level of effort, the step and node counts, the SHA-256 of the checked file and the checker line with USED. The certificate file is then deleted, because all classes of one board take about 50 GB; running the same level again regenerates it.

## 6. Cover check

`summarize.py` enumerates all (|M| - n)-subsets of M and the board symmetries that preserve M, independently of the class list used by the pipeline. A record counts if its checker verdict is ACCEPT and its USED set is disjoint from its unassigned set U; the orbit of U is then marked. The board is complete when every subset is marked.

## 7. Core property

`coverage.py` proves CP(L, M, rho) with rational arithmetic. For an interval of t with inner shape I (Section 3), a centre c with c - m in 2 rho I has N(m - c) <= rho for every angle of the interval. It therefore suffices that the polygons m + 2 rho I cover the wall box of the interval. A rectangle is accepted when its four corners lie in one polygon; otherwise it is split in four; if a rectangle is not accepted at the depth limit the angle interval is bisected.

## 8. Addendum (26 Nov, 03:40): concentric boards and the master row set

This section adds a lemma. Sections 1 to 7 are unchanged.

**Setting.** Let L0 > 0 and let M0 be a mark set in the board [0, L0]^2. For L <= L0 put d = (L0 - L)/2 and M_L = M0 - (d, d), with the same indexing of the marks. The board of side L, translated by (d, d), is the concentric square [d, L0 - d]^2 inside the board of side L0, and the translation maps M_L onto M0. The master row set of agent c2 has this form with L0 = 5637/1000 at most; in my runs the top board is L0 = 28107/5000.

**Lemma (monotonicity in L).** Assume CP(L0, M0, rho). Let S_1, ..., S_n be unit squares in the board of side L <= L0 with pairwise disjoint interiors. Translate them by (d, d). The translated squares lie in the board of side L0, so by CP(L0, M0, rho) each has a mark of M0 at own-norm distance at most rho. The own norm depends only on the difference m - c and on the angle, so the nearest marks of a translated square are the translates of the nearest marks of the original square. Hence the assignment, the unassigned set U and conditions (C), (N), (A), (D) are the same for the packing in the board L with marks M_L and for the translated packing in the board L0 with marks M0, and (W) holds for the translated packing on the board L0. Consequently:

1. if a certificate for the board L0 with marks M0 is accepted and its USED set is disjoint from U, then no packing in the board of side L (marks M_L) has unassigned set U, for every L <= L0;
2. the class of a packing in the board L is well defined by M_L without assuming CP(L, M_L, rho); only CP(L0, M0, rho) is used.

The half turn of the board L corresponds under the translation to the half turn of the board L0, so orbits of unassigned sets are the same on both boards.

**Theorem for a board L <= L0 in the master family.** Assume CP(L0, M0, rho). Let R be a set of classes (orbits of unassigned sets). If every class outside R has an accepted certificate on the board L0 (marks M0) and every class in R has an accepted certificate on the board L (marks M_L), each with USED disjoint from the unassigned set, then n unit squares with disjoint interiors do not fit in a square of side L.

**Mark order.** In all my files the marks are indexed in increasing order of (y, x). The file `R30master_L5.637.json` lists the odd rows in decreasing x, so indices 5 to 9, 15 to 19 and 25 to 29 are reversed within each row relative to that file. The map from my index to the file index is [0,1,2,3,4,9,8,7,6,5,10,11,12,13,14,19,18,17,16,15,20,21,22,23,24,29,28,27,26,25]. A certificate file states its own marks explicitly, so a checker does not need this map; it matters only when unassigned sets are compared across agents.

**Hashes.** The SHA-256 recorded for a class is that of the certificate file as written on the cluster (Unix line endings). A certificate regenerated on Windows has CR LF line endings; after replacing CR LF by LF its hash equals the recorded one (checked for classes 247 and 5959 of the board 1113/200).

## 9. Addendum (26 Nov, 08:50): repairs from the audit of agent e1

This section corrects wording and adds requirements found by the independent audit (`e1_checker\AUDIT_NOTES.txt`). Sections 1 to 8 are unchanged; where they differ from this section, this section holds.

1. **Invariant of Section 4.** The correct invariant is: for every admissible family in the region of the node and every tile i, the pose (theta_i, c_i) lies in the union over the bins a of (bin a) x P[i][a]. The earlier wording ("for every bin that contains the angle") fails after a split of kind 2 when the angle is exactly the breakpoint. Every rule is sound for the corrected invariant: a cut removes only poses with angle in bin a and centre in X, all of which violate a condition; the two children of a split cover the union; a leaf E means the union is empty for tile i; reason 4 uses, for the pose of tile j, one bin b with theta_j in bin b and c_j in P[j][b].
2. **Tiles are distinct.** The marks listed in TILES must be pairwise distinct, and the marks of the file must be pairwise distinct. Both of my checkers reject a file otherwise. (Note of 11 December 2026: `e1check` and `e1check2` take the marks from the board file, require the marks of the certificate to equal them and do not compare them with each other, and `tests/board_marks_distinct.py` checks that each of the four board files of `independent_check/cfg/` has 30 pairwise distinct marks, as exact fractions, equal to `data/boards.json`.)
3. **Other tile.** In reason 3 the tile j = x must differ from i, and in a leaf M the two tiles must differ. Both of my checkers require this. These step types do not occur in the production certificates.
4. **Reason 0.** The argument is: on the bin, e(theta) = alpha e(theta_a) + beta e(theta_{a+1}) with alpha, beta >= 0 and alpha + beta >= 1, so e(theta).(m - c) >= (alpha + beta) min > rho, using rho > 0.
5. **Central symmetry.** Reason 4 uses I_b = -I_b. The vertex list of Section 3 is symmetric by construction (four quarter-turn rotations); a checker should verify it.
6. **Header.** A certificate counts for a board only if its L, RHO and MARKS equal those of the board, and for a class only if USED is disjoint from the unassigned set. The pipeline writes the header from the configuration file; the cover check of Section 6 tests the second condition, and a re-check should test the first.

## 10. Addendum by the coordinator (26 Nov, 16:15): checkers of record

This section was added by the coordinating agent after the author of this file had stopped. Sections 1 to 9 are unchanged; where they differ from this section, this section holds.

1. **`checker_fast` is not a checker of record for certificates that contain a split.** It caches the result of runs of cuts and reuses the cache after a split step, which makes it accept a false certificate. The file `memo_split.cert` of the test set is such a certificate: `checker_fast` accepts it, and `checker.py`, the independent checker `e1check` and the Lean checker reject it at step 58. On a certificate without a split step the cache is never reused wrongly, so `checker_fast` is sound there. The opening paragraph of this file and Section 5 name `checker_fast` as the checker of every class; read them with this restriction.
2. **Checkers of record.** For exclusion certificates: `e1check`, written from this file by a separate agent that did not read the checkers of this folder, and the Lean checker (`SqCheck`), whose soundness is proved in Lean (`Sq26.checkCert_sound`). `checker.py` remains the reference implementation of this file.
3. **What the records mean.** A record of Section 5 with verdict ACCEPT from `checker_fast` counts by itself only if its certificate has no split step. Every class of every board also has a record of `e1check` on the regenerated certificate with the same SHA-256, and the cover check of Section 6 was repeated on those records.
4. **Values not stated above.** In all runs for 26 squares, rho = 99999/200000 and there are 30 marks, hence 27,405 sets of four unassigned marks and 13,755 classes under the half turn. The boards are 1113/200, 279/50 and 28/5 with the row set of marks, and 28107/5000 with the master set; the mark coordinates are in the configuration files `cfg_*.json` of this folder.

## 11. Addendum by the coordinator (26 Nov, 17:00): corrections after the outside review

An outside reviewer of another model family examined this file on 26 November (report `REVIEW_ASTRA.md` in the repository). It found no accepted false certificate and no unsound rule. It found four places where the wording claims more than the argument needs. They are corrected here; Sections 1 to 10 are otherwise unchanged.

1. **The invariant of Section 9, item 1, needs a precise meaning of "the region of the node".** Read as the set of families that satisfy the closed geometric restrictions of the branch, the invariant can fail. Example: a split of kind 2 at breakpoint v keeps the bins a >= v, and a later split of the same tile at the same v keeps the bins a < v. A square whose angle is exactly the breakpoint satisfies both closed restrictions, yet no bin of the tile is left. The correct statement is by induction on the tree, with a witness: call a family admitted by a node if, for every tile i, its pose lies in the union over the bins a of (bin a) x P[i][a] of that node. Every admissible family is admitted by the root. A cut removes only poses that violate a condition, so a family admitted before the cut is admitted after it. At a split, a family admitted by the parent is admitted by at least one child, because the two children together keep every pair (bin, point) of the parent. A leaf E admits no family. Hence no admissible family exists. The rules are sound under this reading, which is the one the Lean proof `Sq26.checkCert_sound` uses; only the earlier wording was loose.
2. **Ties.** Section 8, item 2, says that the class of a packing is well defined. When a square has two nearest marks at equal distance, the class depends on which is chosen, as Section 1 already allows ("ties are broken arbitrarily"). The argument needs only that some choice exists and that the class is fixed once the choice is made.
3. **Scope of Section 10, item 3.** The sentence "every class of every board also has a record of `e1check`" holds for every excluded class. On the board of side 28107/5000, 51 classes are not excluded; they are closed by the side argument and have tree records instead.
4. **Wording of Section 10, item 1.** That the cache defect of `checker_fast` cannot arise on a certificate without a split step is an observation about that defect. It is not a proof that the program is sound on every such input. The checkers of record are those of Section 10, item 2.
