# Exact verifier of the core property CP(L, M, rho) (agent e1, task D)

## Statement

CP(L, M, rho): for every theta in [0, pi/2] and every centre c with both coordinates in [h(theta), L - h(theta)], h(theta) = (cos theta + sin theta)/2, some mark m of M has N_theta(m - c) <= rho, where N_theta(p) = max(|u.p|, |v.p|), u = (cos theta, sin theta), v = (-sin theta, cos theta).

The verifier `cpverify.cpp` was written from this statement only. I did not open `coverage.py`, `checker.py`, `checker_fast.cpp` or `xcheck.py` of c1. The method differs from the one SPEC.md Section 7 describes for `coverage.py`: the inner shape is one square at the middle angle instead of the twelve-vertex polygon, and the cover of the box is decided by a finite list of points instead of a subdivision into rectangles.

## Method

The parameter t = tan(theta/2) runs over [0, 1]. For rational t = p/q, U = (q^2 - p^2, 2pq) and R = q^2 + p^2 give the unit vector u = U/R. The interval [0, 1] of t is split into dyadic intervals [a/2^k, (a+1)/2^k]. One interval is tested as follows, and bisected if the test fails. The run stops with NOT PROVED if a test fails at depth k = 34.

Notation for one interval: theta_lo < theta_mid < theta_hi are the angles of t_lo = a/2^k, t_mid = (2a+1)/2^(k+1), t_hi = (a+1)/2^k.

**Step 1, inner square.** For e in {lo, hi}, cos d_e = u_mid . u_e and sin d_e = |u_mid x u_e| are rational. The test requires 0 <= sin d_e <= cos d_e, so d_e = |theta_e - theta_mid| lies in [0, pi/4]; otherwise the interval is bisected. Put kappa = max_e (cos d_e + sin d_e) and rho' = floor(2^40 rho / kappa) / 2^40, so 0 < rho' <= rho / kappa. Q_m is the closed square {c : N_{theta_mid}(c - m) <= rho'}.

*Lemma 1.* If c lies in Q_m, then N_theta(m - c) <= rho for every theta in [theta_lo, theta_hi].

*Proof.* Let p = m - c and theta = theta_mid + d. Then u(theta) = cos d u_mid + sin d v_mid and v(theta) = -sin d u_mid + cos d v_mid. Hence |u(theta).p| and |v(theta).p| are at most (cos|d| + sin|d|) N_{theta_mid}(p). The angle theta lies between theta_lo and theta_hi, so |d| <= d_lo if d < 0 and |d| <= d_hi if d > 0. The function cos x + sin x is increasing on [0, pi/4] and d_lo, d_hi lie in that interval, so cos|d| + sin|d| <= kappa. Thus N_theta(p) <= kappa rho' <= rho.

**Step 2, box.** h(theta) = (sqrt 2 / 2) sin(theta + pi/4) is concave on [0, pi/2]. Hence h(theta) >= min(h(theta_lo), h(theta_hi)) >= h0 on the interval, where h0 = floor(S h_min)/S and S = Dm 2^40 (Dm is the common denominator of the marks and of L). Every centre of a square in the board whose angle lies in the interval therefore lies in B = [h0, L - h0]^2. If L - h0 < h0 there is no such square and the interval passes. If L - h0 = h0 the box is enlarged by 1/S on each side, so that B always has interior.

**Step 3, cover test.** A real edge is one of the four closed edges of B or one of the four closed edges of a square Q_m. A candidate is a point z of B that lies on two real edges whose lines are not parallel. The test passes if every candidate lies strictly inside some Q_k (both axis inequalities strict).

*Lemma 2.* If every candidate lies strictly inside some Q_k, then B is contained in the union of the Q_m.

*Proof.* Let W = B minus the union of the Q_m and suppose W is not empty. W is relatively open in B, because the Q_m are closed. Consider the arrangement of the lines that carry the real edges. Membership in B and in each Q_m is constant on every face of the arrangement (open cell, open edge or vertex), so W is a union of faces. The closure cl(W) is compact; let z be its lexicographically smallest point (smallest x, then smallest y). Take a disc D around z so small that it meets only the arrangement lines through z. Inside D the faces other than {z} are open sectors and open rays with apex z, in cyclic order sector, ray, sector, ray.

Some sector lies in W. Indeed some face F inside D meets W, hence lies in W. If F is a ray or {z}, a point of F has a neighbourhood N with N ∩ B contained in W; B is convex with interior, so N ∩ B contains an open set, which meets a sector adjacent to F, and that sector lies in W.

Let A be a maximal run of cyclically consecutive faces (sectors and rays) that lie in W and that contains this sector. The closure of A is contained in cl(W), so every point of it is lexicographically at least z. A closed angular region with apex z all of whose points are lexicographically at least z has opening smaller than pi: its directions (dx, dy) satisfy dx > 0, or dx = 0 and dy > 0, and it is closed. In particular A is not the whole punctured disc, and its two extreme rays r1 and r2 are distinct and not collinear.

Each extreme ray lies on a real edge that contains z. There are two cases at each end of A. (i) The last face of A is a sector s, and the next ray r is not in W. Then r lies in cl(s), hence in B, hence r lies in some Q_k (the same k for all of r, because r is part of one face). The sector s is disjoint from Q_k, so r lies in the boundary of Q_k. A straight segment in the boundary of a square lies in one closed edge, and z is an end point of r, so z lies on that closed edge. (ii) The last face of A is a ray r in W, and the next sector t is not in W. A point of r has a neighbourhood N with N ∩ B in W; N meets t, and the points of t are not in W, so they are not in B. Hence r lies in the boundary of B, and as before z lies on the closed edge of B that contains r.

So z lies in B, on two real edges with different lines through z, hence non-parallel: z is a candidate. By hypothesis z lies strictly inside some Q_k. Then a neighbourhood of z lies in Q_k and is disjoint from W, which contradicts z in cl(W). Thus W is empty.

**Conclusion.** The final intervals tile [0, 1] by construction (an interval is either accepted or replaced by its two halves). For a pose (theta, c) of a square in the board, theta lies in a final interval, c lies in its box B (Step 2), B is covered by the Q_m (Lemma 2), and Lemma 1 gives a mark with N_theta(m - c) <= rho. Thus a PROVED verdict establishes CP(L, M, rho).

The test is sufficient, not necessary. It cannot succeed when CP holds only with equality at a candidate (see the hand-made instance below).

## Implementation of Step 3 in `cpverify.cpp`

All squares Q_m have the same orientation, so the code works in the frame of theta_mid. With E1 = U_mid = (ux, uy), E2 = (-uy, ux) and R = |E1| = |E2|, a point z gets the coordinates xi = S E1.z and eta = S E2.z. Then Q_m = [xi_m - r, xi_m + r] x [eta_m - r, eta_m + r] with xi_m = 2^40 E1.(Dm m), eta_m = 2^40 E2.(Dm m) and r = Dm (2^40 rho') R, all integers. The box is b0 <= xi ux - eta uy <= b1 and b0 <= xi uy + eta ux <= b1 with b0 = S h0 R^2 and b1 = S (L - h0) R^2, because x S R^2 = xi ux - eta uy and y S R^2 = xi uy + eta ux.

The candidates are enumerated in three groups. (1) A vertical edge of Q_i (xi = xi_i ± r) with a horizontal edge of Q_j (eta = eta_j ± r), for all ordered pairs (i, j) including i = j, which gives the vertices; the point is on both closed edges when eta lies in the eta-range of Q_i and xi in the xi-range of Q_j. (2) Each of the four lines of B with each edge of each square; the intersection has one rational coordinate with denominator ux or uy, both positive; the point is on the edge of the square when the rational coordinate lies in the range of the square, and on the edge of B when it lies in B. (3) The four corners of B. Edges of two squares in the same direction are parallel, and so are opposite edges of B, so these three groups are all pairs of non-parallel real edges. A point is kept as a candidate when it lies in B (closed inequalities), and it must then lie strictly inside some square. Every comparison is between GMP integers. Doubles appear only in printed witnesses and statistics.

## Files

- `cpverify.cpp`: the verifier. Build: `g++ -O2 -std=c++17 -o cpverify.exe cpverify.cpp -lgmp` (the g++ of Strawberry Perl for Windows).
- `mkinput.py`: writes the plain-text input from a configuration file of c1 (options `--drop i`, `--rho p/q`).
- `cpref.py`: reference implementation of the single-interval test, written separately in the original coordinates with rationals and generic segment intersection; also checks that the final intervals tile [0, 1]. `compare_lists.py` compares it with `cpverify --list`.
- `edge_sample.py`, `sample.py`, `witness_check.py`: numerical controls (floating point).
- `run_all.sh`: reproduces every log. `inputs/`: input files. `logs/`: logs.

## Results (26 November 2026)

Exact statements. For each configuration `cpverify` returned PROVED, so CP(L, M, 99999/200000) holds, under the assumption that Lemmas 1 and 2 and the code are correct.

| configuration | L | final t-intervals | depth k (min to max) | smallest angular width (rad) | interval tests | wall time (s) |
|---|---|---|---|---|---|---|
| n26rows_1113_200 | 1113/200 | 141 | 4 to 10 | 1.95e-3 | 281 | 0.05 |
| n26rows_279_50 | 279/50 | 112 | 4 to 10 | 1.95e-3 | 223 | 0.04 |
| n26rows_28_5 | 28/5 | 107 | 4 to 10 | 1.95e-3 | 213 | 0.04 |
| n26master_561_100 | 561/100 | 188 | 4 to 10 | 1.95e-3 | 375 | 0.07 |
| n26master_281_50 | 281/50 | 188 | 4 to 10 | 1.95e-3 | 375 | 0.06 |
| n26master_56214_10000 | 28107/5000 | 188 | 4 to 10 | 1.95e-3 | 375 | 0.06 |
| n26master_28_5 (extra, not requested) | 28/5 | 188 | 4 to 10 | 1.95e-3 | 375 | 0.06 |

The smallest t-width is 2^-10 in every configuration. One possible explanation is the spacing 0.999 inside a row against the core side 0.99999: near theta = 0 the inner squares of two neighbours in a row overlap only if 2 rho / kappa > 0.999, which needs a half-width of the angle interval below about 0.00099, and the dyadic depth k = 10 is the first that gives it.

The files `cfg_*_deep.json` of c1 carry the same L, rho and marks as the files without the suffix, so the same verdicts apply to them.

Exact controls.
- Reference implementation: status, number of candidates in B and number of failing candidates agree between `cpverify` and `cpref.py` on all 2,217 intervals that `cpverify` tested in the seven runs (logs `*.xcheck.log`). The final intervals tile [0, 1] exactly in each run.
- Rounding: with 2^64 in place of 2^40 the verdicts and the numbers of final intervals are the same (logs `*.sbits64.log`).
- Deleted mark (row set at 1113/200, marks 0, 12 and 29 in turn): NOT PROVED in each case.
- rho = 9/20 (row set at 1113/200): NOT PROVED.
- Threshold: the largest value of min_m N found numerically is 0.4995, half of the spacing inside a row. With rho = 49951/100000 the verifier returns PROVED for all six requested configurations (732 to 872 final intervals); with rho = 49949/100000 it returns NOT PROVED for all six.
- Hand-made instance (L = 6/5, one mark at the centre; CP holds exactly when rho >= 1/10, with equality at theta = 0 in the corner of the box): PROVED for rho = 2/5 and 101/1000; NOT PROVED for 99/1000 and 1/20; NOT PROVED for 1/10, where the property holds with equality and the strict test cannot succeed.

Numerical controls (floating point; these are not proofs).
- Every NOT PROVED witness region of the deleted-mark, rho = 9/20 and threshold controls contains a pose with min_m N > rho (logs `neg_*.log`, `thr_rho_49949_*.log`). For the hand-made instance the witness region contains such a pose for rho = 99/1000 and 1/20, and none for rho = 1/10, where the largest value found equals rho (logs `tiny_rho_*.log`).
- Sampling: 1.6e7 poses per configuration (1e7 uniform, 3e6 near theta = 0, pi/4, pi/2, 3e6 on or near the walls) and a local search from the 400 best poses. No pose with min_m N > rho. The largest value found is 0.499500 in every configuration, so rho minus the largest value is 4.95e-4 (logs `*.sample.log`).
- Edge sampling on the final intervals (a cover criterion different from Lemma 2): 3.9e7 to 6.7e7 points per configuration placed just outside the edges of the inner squares, none uncovered (logs `*.edges.log`). The same control finds uncovered points on all 139 intervals of the row set at 1113/200 on which the exact test fails (log `edge_sample_sensitivity.log`).
- A 300 x 300 grid over B finds no uncovered point on any final interval (last column of `*.list_ref6.txt`). This grid is coarse (spacing 0.017) and would miss a thin gap; the edge sampling is the stronger control.

## Limitations

The reference `cpref.py` implements the same criterion (Lemma 2) as `cpverify`, with different code. An error in Lemma 2 itself would not be detected by their agreement; the edge sampling and the pose sampling address that, numerically only. The verifier and the reference share the definitions of rho' and of the box and the input files written by `mkinput.py`. The verdict concerns the marks, L and rho of the configuration files; whether a certificate header carries the same data is checked by the certificate checker, not here.
