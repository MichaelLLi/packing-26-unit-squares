# Specification of class certificates with containment leaves

This file states what a class certificate of the hypothesis design proves and how it is checked, in enough detail to write a second leaf verifier and to extend a tree checker without reading my code. It builds on two documents: `c1_exclusion/SPEC.md` (conditions (W), (C), (N), (A), (D), the state, cuts, splits and leaves of an exclusion certificate) and `b2_core_lemma/LEMMA.md` (Theorem 1 and its hypotheses (H1), (H2), (H3), (G)). My implementations are `checker_f1.cpp` (tree), `leafcheck.py` (leaves) and `certify.py` (driver).

## 1. Statement proved

**Data.** The board side L0 = 28107/5000, the 30 marks M and the core half-side rho of `cfg_n26master_56214_10000.json`, a class given by its unassigned set U (4 marks; A = M \ U is the assigned set, and the tiles are the 26 marks of A in increasing order), and a pattern: a board symmetry h = (sw, fx, fy) in {0,1}^3 and an injective map from the 15 roles of LEMMA.md Section 1 (squares 0, 1, 3, 4, 6, 7, 9, 10, 12, 14, 15, 16, 18, 22, 24) to marks of A. The symmetry h acts on a square with centre (x, y) and angle theta as follows: if sw = 1, (x, y, theta) becomes (y, x, pi/2 - theta); then, if fx = 1, x becomes L0 - x and theta becomes -theta; then, if fy = 1, y becomes L0 - y and theta becomes -theta.

**Lemma proved by one statement tree.** For a corner k and a group g (Section 3), an accepted tree proves: for every family of unit squares {S_m : m in A} that satisfies (W), (C), (N), (A), (D) of SPEC.md Section 1 on the board [0, L0]^2, the squares h(S_m) carried by the roles of corner k satisfy the statement (k, g).

**Theorem for a class.** If the eight statements (4 corners, 2 groups) are proved for the class, then every packing of 26 unit squares whose squares lie in the board and whose unassigned set is U has all hypotheses (H1), (H2), (H3), (G) of Theorem 1 at all four corners, for the 15 squares named by the pattern, after the symmetry h. Consequently every square container of such a packing has side at least U = (7 + 3 sqrt 2)/2.

**Argument.** Let Q be a square of side s <= L0 that contains a packing P of 26 unit squares. Place Q inside the board. By the core property of the mark set (SPEC.md Section 1) every square of P chooses a nearest mark, the choice is injective, and the family indexed by its assigned set satisfies (W), (C), (N), (A), (D) on the board. If the unassigned set is the half-turn image of U, apply the half turn of the board to P and Q first; it preserves the marks and the side. The eight lemmas give the hypotheses of Theorem 1 for the 15 role squares of h(P). These hypotheses involve only relative positions and angles of the 15 squares: they are invariant under translation and do not contain the side of any container. Conditions (D) of the lemma hold because P is a packing, and conditions (W) of the lemma hold for the container h(Q), because all squares lie in it. Theorem 1, applied with the container h(Q) translated so that one corner is the origin, gives s >= U. The board of side L0 serves only to define the class and the conditions; the conclusion concerns the side s of Q. No contradiction with L0 > U arises and none is needed.

**Where the patterns are.** The patterns of the 39 classes are listed in `class_table.md` and in RESULTS.md (ids P1 to P12, each with h and the marks of the 15 roles), and in every problem file `specs/c<class>_family_ext_n6.json` (fields `h`, `role_mark`, `tiles`).

**Free choice of the pattern.** The pattern needs no justification. Theorem 1 applies to any 15 squares of a packing that satisfy its hypotheses in some orientation; a wrong pattern makes the trees fail to close, it cannot make a false statement accepted.

## 2. Frames

All quantities below are computed from board coordinates. For the corner k with signs (sx, sy) = SW (+1, +1), SE (-1, +1), NW (+1, -1), NE (-1, -1) (index k = 0, 1, 2, 3 in this order) and the pattern symmetry h, put

 sigma_x = sx (-1)^fx, sigma_y = sy (-1)^fy, eps = sx sy (-1)^(sw + fx + fy),
 (a, b) = (y, x) if sw = 1, (x, y) if sw = 0,
 X = sigma_x a, Y = sigma_y b, U = (X + Y)/sqrt 2, V = (-X + Y)/sqrt 2.

X and Y are the coordinates of LEMMA.md Section 1 in the frame of the corner k, up to an additive constant that is the same for all squares. Only differences of positions of two squares, and sums of such a difference with a vector that depends on angles, enter the hypotheses, so the constant is irrelevant.

The angle of a square is given by an angle bin a of the grid, theta in [theta_a, theta_(a+1)] with theta_j = 2 arctan t_j (SPEC.md Section 3). The deviation from the catalogue angle, in board coordinates, is

- for an axis-parallel role (kinds A, B, C): dev in [theta_a, theta_(a+1)] if theta_(a+1) < pi/4, and dev in [theta_a - pi/2, theta_(a+1) - pi/2] if theta_a > pi/4; a bin with theta_a <= pi/4 <= theta_(a+1) is not admitted in a containment leaf;
- for a tilted role (the arms T and the centre Z): dev in [theta_a - pi/4, theta_(a+1) - pi/4].

The deviation in the frame of the corner is eps times this deviation. A containment leaf requires |deviation| < pi/4 for every square it uses, so that the deviations are the representatives beta, beta_A, beta_C, phi_k, psi of LEMMA.md Section 1. The roles of corner k are A_k, B_k, T_k and C_k (east corners only) of the table in LEMMA.md Section 1, and Z = 15.

## 3. The eight statements

Write (bX, bY, bU, bV, beta) for the inner square B_k, (aX, aY, beta_A) for A_k, (cX, cY, beta_C) for C_k, (tU, tV, psi) for T_k and (zU, zV, phi) for Z, all in the frame of corner k. Put m = 1 at a west corner and m = 2 at an east corner.

**Statement (k, 1): hypothesis (H1).** With pU = bU + (cos beta)/sqrt 2 and pV = bV + (sin beta)/sqrt 2 (the apex p = b + (e(beta) + f(beta))/2),

- (H1a) 0 < pV - zV < (cos phi - |sin phi|)/2;
- (H1b) |pV - tV| < (cos psi - |sin psi|)/2;
- (H1c) q_T > 0 and q_Z cos psi - q_T cos phi > 0, where q_T = (tU - pU) cos psi + (tV - pV) sin psi and q_Z = (zU - pU) cos phi + (zV - pV) sin phi.

(H1c) is the inequality of LEMMA.md multiplied by cos psi cos phi > 0; this is the form in which b2's verifier checks it.

**Statement (k, 2): hypotheses (H2), (H3), (G) with common parameters.** Put gamma = beta - beta_A, d = (bX - aX) cos beta + (bY - aY) sin beta, w = (cos gamma - |sin gamma|)/2, and at an east corner gamma' = beta - beta_C, d' = -(bX - cX) sin beta + (bY - cY) cos beta, w' = (cos gamma' - |sin gamma'|)/2. The statement is: there are s in (0, 1) and s' (in (0, 1) at an east corner, in [0, 1] at a west corner) with

- (H2a) |d + 1/2 - s| < w;
- (H2b) -(bX - aX) sin beta_A + (bY - aY) cos beta_A + (1/2 - s) sin gamma > 0;
- (H3a) |d' + 1/2 - s'| < w' (east corners only);
- (H3b) (bX - cX) cos beta_C + (bY - cY) sin beta_C - (1/2 - s') sin gamma' > 0 (east corners only);
- (G) sin beta (s - s') >= (m + 2)(1 - cos beta).

The parameters may depend on the configuration. Theorem 1 needs (H2), (H3), (G) with the same s, s' at one corner, which is why they form one statement; (H1) does not involve them.

## 4. Containment leaf

**The set.** At a node, the state holds a polygon P[i][a] for every tile i and bin a (SPEC.md Section 4). By the invariant of SPEC.md, for every family in the region of the node and every tile i, the pose of S_i is a pair (c, theta) with theta in some bin a and c in P[i][a]. The leaf asserts the statement on the product, over the tiles of the statement, of the sets D_i = union over the non-empty bins a of P[i][a] x [theta_a, theta_(a+1)]. The tiles are those of B_k, T_k, Z for group 1 and of A_k, B_k and (east) C_k for group 2. A verifier may replace D_i by a larger set. Mine uses, for each tile, the exact ranges of x, y, x + y and y - x over all vertices of all non-empty polygons (hence ranges of X, Y, U, V, treated as independent intervals) and the hull of the deviation intervals of all non-empty bins.

**Group 1.** The leaf is verified when (H1a), (H1b), (H1c) hold for all values in these intervals.

**Group 2.** Let [beta_lo, beta_hi] be the interval of beta. The verifier uses two parameter pairs, constant on the leaf: (s+, s'+) for configurations with beta >= 0 and (s-, s'-) for configurations with beta <= 0; at a west corner s'+ = 0 and s'- = 1. It checks:

- if beta_hi > 0, or if beta_lo >= 0: 0 < s+ < 1, (H2a) and (H2b) with s = s+ on the whole leaf; at an east corner 0 < s'+ < 1, (H3a) and (H3b) with s' = s'+ on the whole leaf; and, if beta_hi > 0, s+ - s'+ > (m + 2) tan(beta_hi/2);
- if beta_lo < 0: the same with s-, s'- and s'- - s- > (m + 2) tan(-beta_lo/2).

For 0 < beta < pi/4, (G) is equivalent to s - s' >= (m + 2) tan(beta/2), and tan is increasing, so the pair (s+, s'+) satisfies (G) at every configuration of the leaf with beta > 0; symmetrically for beta < 0; at beta = 0, (G) reads 0 >= 0. My verifier takes s+ = min(1, d_lo + 1/2 + w_lo) - mu, s- = max(0, d_hi + 1/2 - w_lo) + mu, s'+ = max(0, d'_hi + 1/2 - w'_lo) + mu, s'- = min(1, d'_lo + 1/2 + w'_lo) - mu with mu = 1e-4, rounded to multiples of 2^-40, where lo and hi denote the ends of the intervals of d, d', w, w' on the leaf. Any other choice that passes the checks is equally valid; a certificate could carry the four numbers.

**Arithmetic of my verifier.** Intervals with exact end points (arb numbers of zero radius, 128 bits); every operation rounds outward; sin and cos are evaluated at end points of intervals contained in [-3/2, 3/2]; an inequality is accepted only if the lower end of the quantity that must be positive is positive. The numbers theta_j are enclosed as 2 arctan(p/q) in ball arithmetic.

## 5. Extensions of c1's certificate format

The file is that of SPEC.md Section 2 with three additions.

**Leaf line `H`.** A line consisting of the letter H closes the current node as a containment leaf. `checker_f1` does not verify it. It prints the leaf domain (Section 6), counts the leaf in `hleaves`, and continues. A certificate with H leaves proves its statement only if every H leaf is verified on the state that the tree checker itself derived for that node.

**Header line `RHALF i A B C`** (after ASSIGNED, before PROOF; i is a tile number, that is, a position in the TILES list; A, B, C integers, (A, B) not (0, 0)). Every polygon P[i][a] of the initial state is replaced by its intersection with the closed half-plane A x + B y <= C/1024.

**Header line `RBINS i lo hi`.** Tile i keeps only the bins lo, ..., hi (inclusive) in the initial state; several RBINS lines for one tile give the union of their ranges; all other polygons of that tile are emptied.

With restrictions, an accepted certificate proves its statement for the families that satisfy, in addition to the conditions of SPEC.md: for each RHALF line, the centre of S_i lies in the half-plane; for each tile with RBINS lines, the angle of S_i, reduced to [0, pi/2], lies in one of the kept closed bins. A square whose angle is a breakpoint between a kept and a removed bin satisfies the restriction, so two restrictions whose kept bins together are all bins cover every family. An implementation note: c1's checker caches the result of runs of static cuts on polygons that still equal their wall box; a restricted tile must not use this cache.

The final line of the checker reads `ACCEPT path cuts=.. memo=.. pair=.. ban=.. gsteps=.. leaves=.. splits=.. hleaves=.. rhalf=.. rbins=.. tiles=.. used=..`, where `leaves` counts the E and M leaves of SPEC.md and `rhalf`, `rbins` count the header lines.

## 6. Leaf-domain file (`chk/*.chk`)

Text printed by `checker_f1`, one block per H leaf in the order of the proof, followed by the ACCEPT or REJECT line.

```
HLEAF n
HT i mark bins a0-a1 a2-a3 ... r q0 q1 q2 q3 q4 q5 q6 q7      (one line per tile i = 0 .. 25)
```

n is the index of the leaf from 0. `mark` is the mark index of tile i. After `bins` come the maximal runs of non-empty bins, each as first-last (inclusive). After `r` come eight rationals num/den: the maxima, over all vertices of all non-empty polygons of the tile, of x, -x, y, -y, x + y, -x - y, -x + y, x - y in board coordinates. Thus x lies in [-q1, q0], y in [-q3, q2], x + y in [-q5, q4] and y - x in [-q7, q6]. A tile without a non-empty polygon has no `r` part. The file name is `<problem file>_sel<k>_<g>[_<piece>].chk`.

These files are produced by my checker. An independent tree checker should derive the node states itself; an independent leaf verifier can use the files as they are.

## 7. Split trees

A statement tree may be replaced by several certificates of the same statement with different restrictions. The class statement then needs, besides the acceptance of every piece, the cover condition: every family that satisfies the conditions of SPEC.md satisfies the restrictions of at least one piece. In my runs the pieces are built from constraints c that have a closed inside set In(c) and a closed outside set Out(c) with In(c) union Out(c) = everything: for a half-plane A x + B y <= C/1024 of a tile, Out is A x + B y >= C/1024, written `RHALF i -A -B -C`; for an angle window of a tile, In and Out are complementary sets of bins. For an ordered list c_1, ..., c_r the pieces In(c_1) ∩ ... ∩ In(c_r) and In(c_1) ∩ ... ∩ In(c_(j-1)) ∩ Out(c_j), j = 1, ..., r, cover everything; products of two such lists cover everything; and a piece with a set S of bins of a tile may be replaced by pieces with sets of bins whose union is S. The file `cover_10_12_13_19.json` lists the pieces of the two split trees of class (10,12,13,19) with their restrictions. The cover condition is not checked by any program of mine; it has to be checked from that file.

## 8. What a second checker has to do

1. Tree: everything of SPEC.md, plus the RHALF and RBINS header lines and the H leaf; at each H leaf, hand the node state to the leaf verifier (or write it in the format of Section 6).
2. Leaf: for the corner k and group g of the tree and the pattern of the class, compute the intervals of Section 2 from the node state and verify the inequalities of Section 3 as described in Section 4, with any rigorous arithmetic.
3. Class: the eight statements, each by one accepted tree with all H leaves verified, or by accepted pieces with verified leaves and a verified cover (Section 7).
4. The corner k, the group g, the pattern and the restrictions are inputs of the check; they are recorded in the per-tree records (`sel` = "k,g", `inside`, `restrict`, `bins`) and in the problem files `specs/*.json` (`h`, `role_mark`, `tiles`, `grid`, exact marks).

## 9. Status

The tree checker extension and the leaf verifier are mine and unreviewed. Controls: the floating-point version of the leaf test reproduces the thresholds of Theorem 2 (holds at tolerance 0.036, fails at 0.037) and rejects b2's exact counterexamples (`hyptest.py`); the frame conventions of Section 2 agree with an evaluation in the catalogue frame on 611 configurations (`hypmap_test.py`); `leafcheck.py` agrees with the engine on 2,002 corner-group comparisons (`test_leafcheck.py`); d1's formulas (`d1_geom.py`) hold at 10,300 points sampled in verified leaves (`crosscheck_d1.py`).

## 10. Addendum by the coordinator (26 Nov, 16:15): checkers of record and the cover of pieces

This section was added by the coordinating agent after the author of this file had stopped. Sections 1 to 9 are unchanged; where they differ from this section, this section holds.

1. **The tree checker of this folder is not a checker of record.** `checker_f1` was generated from c1's `checker_fast` and has the same defect: it reuses a cache of cut results after a split step and can accept a false certificate. The defect is not limited to restricted tiles, as the implementation note of Section 5 suggests. The tree checker of record is `e1check2` (folder `e1_checker`), which has no cache, together with a leaf verifier; the Lean tree checker is the second check where its facts are compiled.
2. **The cover of pieces is checked by programs.** Section 7 says that no program checks the cover condition. That was true when it was written. The cover is now computed by `cover_split.py` of agent e1 for half-plane pieces, by `forced/class_report.py` and `forced/recheck_cover.py` of agent h1 for angle pieces, and by `cover_bins.py` of agent e2 with exact intervals of t; in Lean it is the shape test of the class module.
3. **Pieces, several patterns, banded grids.** The rule by which a class is closed from several certificates, with restrictions on angle bins, more than one pattern, and grids in which chosen bins are cut in three, is specified in `h1_open_piece/PIECES_SPEC.md`. That file extends Sections 5 and 7 of this one.

## 11. Addendum by the coordinator (26 Nov, 17:00): correction after the outside review

Section 1 speaks of "every square container" of a family. The argument for one class gives the bound only for containers whose sides are parallel to the axes of the board, which is what the Lean statement `SideGE` says. This suffices for the problem: a container in general position is first turned so that its sides are parallel to the axes, and the class of the packing is chosen afterwards.
