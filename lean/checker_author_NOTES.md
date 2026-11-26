# sqcheck: an executable exact checker for exclusion certificates in Lean 4

Helper L3b, 26 Nov 2026. Folder: `<local path>`. All numbers below were measured on this PC on 26 Nov between 10:30 and 12:30, while the PC was fully loaded by other agents (the processor reported a load of 100 percent on its 20 logical cores). Every time is a wall time of one process.

## 1. Question and answer

The question is whether the checking rules of `SPEC.md` (Sections 1 to 4 and 9) can be run as a pure Lean 4 program with exact integer arithmetic, with the same verdicts as the existing checkers, and how long one real certificate takes.

The answer is yes. The program `sqcheck` accepts the 8 sample certificates of `certs\s565` with the same USED sets as `checker_fast.exe`, and on the damaged and constructed files it gives the same verdicts as `checker_fast.exe`, `e1check.exe` and `checker.py` wherever these were run, apart from the false certificate of Section 2.1 and the deviations on malformed input of Section 6. With the allocator for GMP limbs linked in (`sqcheck_pool`), one certificate takes 27 to 70 s for the six samples with 55 bins and 197 s and 397 s for the two samples with 128 bins. This is 2.4 to 3.5 times the time of `checker_fast.exe` on the same file. The pure Lean binary `sqcheck` needs 86 to 134 s on the three samples on which I timed it, which is 3.2 to 4.2 times the time of `sqcheck_pool` and 9 to 12 times the time of `checker_fast.exe`. Reason 4 accounts for about 90 percent of the check time, as L3 expected.

## 2. Findings that need attention before anything else

**2.1 `checker_fast.exe` accepts a certificate in which nothing is verified.** The file `work\tests\memo_split.cert` has the header of the sample `class_0_1_13_19` and a proof of 113 lines: the line `S 0 2 0`, then for each of the two children the 55 lines `C 0 a 1 0 0 0 0 0` (a = 0 to 54) and the leaf `E 0`. `checker_fast.exe` prints `ACCEPT ... cuts=110 memo=55 ... splits=1`. `checker.py`, `e1check.exe` and both Lean checkers reject it; `e1check.exe` and the Lean checkers name step 58, the first cut of the second child, where reason 0 does not hold. The certificate is false: it claims that tile 0 has no admissible pose at all, without one valid cut.

The cause is the cache of static runs in `checker_fast.cpp` (the map `staticMemo` and the flag `fresh`, lines 315 to 333). A run of cuts with reasons 0, 1, 2 on a polygon that has not been cut before is verified once and stored under a key made of the mark, the bin and the text of the run; a later run with the same key takes the stored polygon without any verification. The comment states that the polygon is then still equal to its wall box, but a split changes the polygons of a tile and leaves `fresh` set. In the example the first child of `S 0 2 0` keeps no bin of tile 0, so all its polygons are empty, every cut on them is vacuous, and the cache stores the empty result. The second child keeps all bins, its 55 cuts have the same text, and the cache replaces the 55 wall boxes by the empty polygon. The same mechanism works after a split of kind 0 or 1, where the stored polygon is the result for the other side of the split line.

This does not affect the 8 samples: they contain no split, and `checker_fast.exe` reports `memo=0` for each of them. A verdict of `checker_fast.exe` is not reliable for a certificate that contains a split and whose checker line shows `memo` greater than 0. The cache is also kept between files with the same header when several files are checked in one process, so a stored run of an earlier file can replace a polygon that a split of a later file has changed. In my two valid test files with one split (`d14`, `d15`) `checker_fast.exe` reports `memo=51684`: it accepted them, as the other checkers do, but for the second child it checked the state of the first child. I did not look at the production records; a search for checker lines with `splits` and `memo` both positive would show whether any recorded verdict depends on the cache.

**2.2 `checker_fast.exe` and `checker.py` differ on three kinds of header or leaf.** These are small and none concerns the samples.

- Seed rule: `checker.py` and `SPEC.md` Section 4 require `rho + 2^-22 <= 1/2`; `checker_fast.exe` requires the strict inequality. The file `t05_rho_edge` (RHO = 1/2 - 2^-22, empty wall boxes, one leaf) is accepted by `checker.py` and rejected by `checker_fast.exe`.
- cluster denominators: `checker_fast.exe` requires positive denominators; `checker.py` accepts `-p -q` for `p q` (file `t07`).
- Leaf index: `checker.py` accepts `E -1` as the leaf of the last tile; `checker_fast.exe` rejects it (file `t02`).

**2.3 `SPEC.md` Section 9 item 5 and the two existing checkers.** The SPEC says that a checker should verify the central symmetry of the inner shapes. Neither `checker.py` nor `checker_fast.cpp` contains this test. The property holds by construction, so no verdict changes; `sqcheck` verifies it.

**2.4 Two of the 8 samples have 128 angle bins, not 55.** The files `class_3_7_15_22` and `class_7_10_14_20` have `GRID 129`. The other six have `GRID 56`.

**2.5 The line number in a rejection of `checker_fast.exe` can precede the failing line.** When the failing cut lies inside a run of static cuts, `checker_fast.exe` reports the first line of the run (for example line 182 for a damaged cut at step 195 in `d02`). The verdict is not affected.

**2.6 A permanent test set for splits (`work\tests\splitset`).** L3 asked for this set after finding 2.1. The folder holds 10 certificates, the file `EXPECTED.txt` and the script `run_splitset.py`. `EXPECTED.txt` gives for each file the verdict of a correct checker with the step of the rejection, a description, and the last line that each of five programs printed. `python run_splitset.py CHECKER [ARG ...]` runs a checker command on the set and exits with 0 only if every verdict equals the expected one; the placeholders `{file}` and `{U}` serve `e1check.exe`, and `--skip-large` leaves out the three files of 6 MB.

Six files are false certificates. Each consists of a split, a first child that is closed correctly, and later children that repeat a run of the first child with identical text and end in a leaf. In `memo_split`, `k0_vacuous_false` and `k1_vacuous_false` the first side of the split is empty (kinds 2, 0 and 1), so the 55 cuts are vacuous there. In `k0_false` and `k1_false` the cuts are not vacuous: tile 25 (mark 29, the top right mark) is split at x = 3/4 or at y = 3/4, and on the first side reason 0 holds on the whole polygon of every bin for a suitable axis, so the 55 cuts of the first child remove non-empty polygons and are verified by every checker. In `nested_false` the outer split is at x = 3/2 and the inner split of its first child at x = 3/4; both inner children are closed by valid cuts with different texts, and the outer second child repeats the run of the innermost first child. Four files are controls. `ctl_other_tile_reject` and `ctl_other_tile_accept` repeat runs only for tiles other than the split tile, whose polygons are wall boxes in both children, so that the repetition is harmless; the first is small and fails at its last leaf, the second is a complete valid proof. `ctl_valid_split_kind0` and `ctl_valid_split_kind2` are the valid files `d14` and `d15`.

| file | correct verdict | checker_fast | checker.py | e1check | sqcheck --ref | sqcheck |
|---|---|---|---|---|---|---|
| memo_split | REJECT at step 58 | ACCEPT (memo=55) | REJECT | REJECT (line 151) | REJECT (step 58) | REJECT (step 58) |
| k0_vacuous_false | REJECT at step 58 | ACCEPT (memo=55) | REJECT | REJECT (line 151) | REJECT (step 58) | REJECT (step 58) |
| k1_vacuous_false | REJECT at step 58 | ACCEPT (memo=55) | REJECT | REJECT (line 151) | REJECT (step 58) | REJECT (step 58) |
| k0_false | REJECT at step 58 | ACCEPT (memo=55) | REJECT | REJECT (line 151) | REJECT (step 58) | REJECT (step 58) |
| k1_false | REJECT at step 58 | ACCEPT (memo=55) | REJECT | REJECT (line 151) | REJECT (step 58) | REJECT (step 58) |
| nested_false | REJECT at step 115 | ACCEPT (memo=55) | REJECT | REJECT (line 208) | REJECT (step 115) | REJECT (step 115) |
| ctl_other_tile_reject | REJECT at step 113 | REJECT (line 113) | REJECT | REJECT (line 206) | REJECT (step 113) | REJECT (step 113) |
| ctl_other_tile_accept | ACCEPT | ACCEPT (memo=48230) | not run | ACCEPT | ACCEPT | ACCEPT |
| ctl_valid_split_kind0 | ACCEPT | ACCEPT (memo=51684) | not run | ACCEPT | ACCEPT | ACCEPT |
| ctl_valid_split_kind2 | ACCEPT | ACCEPT (memo=51684) | not run | ACCEPT | ACCEPT | ACCEPT |

The line numbers of `e1check.exe` count the 93 header lines. `checker_fast.exe` accepts all six false certificates, each with `memo=55`, and the other four programs reject each of them; the three that name a step name the expected one (`checker.py` names none). All five programs agree on the four controls. With `--skip-large`, `run_splitset.py` therefore ends with exit code 0 for `sqcheck`, `sqcheck --ref`, `e1check.exe` and `checker.py`, and with exit code 1 (6 differing verdicts) for `checker_fast.exe`. `checker.py` was not run on the three large files, because each takes more than two minutes.

The two controls with the same split (`S 5 2 20`) show the stale cache at work inside an accepted file. On `ctl_valid_split_kind2` `checker_fast.exe` reports `memo=51684` and `pair=36734`, whereas `e1check.exe` counts 36,989 reason-4 cuts with a non-empty removed piece. On `ctl_other_tile_accept`, in which the runs of tile 5 cannot be taken from the cache, `checker_fast.exe` reports `memo=48230` and `pair=36989`, the count of `e1check.exe`. Thus in the first file `checker_fast.exe` verified 255 reason-4 cuts fewer than the state of the second child requires.

## 3. What is in the folder

The Lake project has no dependencies and uses the toolchain `leanprover/lean4:v4.36.0`. `lake build` (with `LEAN_NUM_THREADS=1`) builds two executables from the same Lean code.

- `SqCheck\Core.lean` (no imports): points, polygons, the cut of a vertex set by a line, the angle grid, the inner shapes with their tests, the reasons 0, 1 and 2, the certificate types and the header checks.
- `SqCheck\Ref.lean` (imports `Core`): the reference checker `SqCheck.checkCert : Cert -> Except (Nat × String) (List Nat)`. It is a direct transcription of the rules and keeps no cache.
- `SqCheck\Fast.lean` (imports `Ref`): the checker `SqCheck.checkCertFast` with the same type. It tests the same inequalities with cheaper arithmetic for reason 4 (Section 8).
- `SqCli.lean`: the file reader, the parser and the command line. This is the only file with IO; it may use loops that Lean compiles as `partial`.
- `Main.lean`: the executable `sqcheck` (pure Lean, no C code).
- `MainPool.lean` and `pool\pool.c`: the executable `sqcheck_pool`. It is the same Lean code linked with a 60-line C allocator for the limb blocks of GMP (memory management only, no arithmetic; Section 8). The lakefile links the object file `pool\pool.o`, which is in the folder; it is rebuilt with `leanc -c pool/pool.c -O2 -o pool/pool.o`.
- `work\`: copies of the certificates, the test files, the scripts and the logs (Section 7). `work\bin` holds copies of the two binaries as they were tested (identical to the build output) and the three profiling binaries of Section 8, which are not checkers.
- `work\tests\splitset\`: the permanent test set for splits (Section 2.6), made by `work\mk_splitset.py` and `work\mk_expected.py`.
- `work\sanity\Sanity.lean`: three small lemmas about the pure definitions, proved with the core tactics `grind` and `omega` and checked with `lean` against the built library (the crossing point of `crossPt` lies on the cut line, it has a positive denominator, and a quarter turn of a facet and of a point preserves the value of the linear form). They are illustrations and are not part of the Lake targets.

The three files under `SqCheck\` contain no `partial`, no `unsafe`, no `Float`, no `extern` and no `sorry`. The proof tree is consumed by structural recursion on a fuel counter that starts at the number of steps plus one. A Mathlib file can import `SqCheck.Core` and `SqCheck.Ref` (or `SqCheck.Fast`) directly; every name lives in the namespace `SqCheck`. Mathlib has its own top-level `Poly`, so a file that opens both should write `SqCheck.Poly`.

Usage: `sqcheck [--ref | --fast | --both] [--noseed] file.cert [...]`. The default is `--fast`. `--both` runs both checkers and prints `DISAGREE` if their verdict lines differ. The program prints `ACCEPT file steps=.. tiles=.. used=..` or `REJECT file step N: reason`, and its exit code is 0 only if every file is accepted. The input must be decompressed; Lean has no gzip.

## 4. Data representation

A point is a triple of integers `Pt x y d` with `d > 0` and denotes `(x/d, y/d)`. A new point is divided by the gcd of its three entries when it is created (`Pt.norm`). Equality and order of points are always decided by cross multiplication (`Pt.same`, `Pt.lexLt`), so no proof needs the triples to be in lowest terms.

A polygon is a `List Pt` and denotes the convex hull of the listed points. The order of the list carries no meaning, and `[]` is the empty set. The state of the reference checker is an `Array (Array Poly)` indexed by tile and bin.

A fraction is `Frac n d` with `d > 0`. A facet is an integer triple `Facet nx ny h` and denotes the closed half-plane `nx x + ny y <= h` in real coordinates.

The cut of a polygon is the set operation that L3 asked for (`cutPoly A B C P`). With `F(p) = 1024 (A p.x + B p.y) - C p.d`, which has the sign of `A x + B y - C/1024` at `p`, the removed piece X keeps the vertices with `F >= 0` and the new polygon R keeps the vertices with `F <= 0`. For every pair of a vertex `p` with `F(p) < 0` and a vertex `q` with `F(q) > 0` the crossing point is `F(q) p - F(p) q` in homogeneous coordinates (`crossPt`); `F` is linear in homogeneous coordinates, so `F` vanishes there, and both weights are positive. Of all crossing points only the lexicographically smallest and the largest are kept, they are normalised, and each is added to X and to R unless the same point is already present (`addPt`). No convexity and no order of the vertices is used. A cut with `A = B = 0` needs `C < 0`; then `F > 0` at every vertex, so the same formula gives X = P and R = `[]`.

The certificate is parsed into `Cert` (fields `L`, `rho`, `marks`, `grid`, `tiles`, `assigned`, `steps`). A step is `Step.cut i a A B C r`, `Step.split i kind v` or `Step.leaf i`, and the reason `r` is one of `Reason.core e`, `Reason.near mark e`, `Reason.avoid mark`, `Reason.pair tile`. Indices are kept as `Int` and are range-checked by the pure checker, not by the parser. The pure checker also checks that every denominator of the header is positive, so its result does not depend on any property of the parser.

## 5. The rules as implemented

**Header (`mkCtx`, `mkGeo`).** The checks are `0 < rho < 1/2`, positive denominators, tiles pairwise distinct and in range, tiles contained in ASSIGNED, marks pairwise distinct, at least two grid lines, `t_0 = 0`, `t_K = 1` (numerator equal to denominator), and `t` strictly increasing. For a grid line `p q` the direction is `U = (q^2 - p^2, 2 p q)` with `R = q^2 + p^2`.

**Inner shape (`mkInner`).** The bin needs `U_a x U_b > 0` and `U_a . U_b > 0`. The twelve vertices are built by the formula of SPEC Section 3 in the order A, B, K, JA, JB, JK and so on (`innerVerts`). The checker then verifies test (i) on every vertex (`innerVertOk`), derives one facet per edge of the cycle (`edgeFacet`), verifies test (ii) on every facet and every vertex (`facetHolds`), and applies the two extra tests: every facet offset is strictly positive, and for every vertex `v` the list contains `-v` (`centrallySymmetric`).

**Scaling of the facet normals.** For the edge from `p` to `q` the normal of the SPEC is `nu = (q.y - p.y, p.x - q.x)` in real coordinates and the offset is `h = nu . p`. The checker stores the integer triple `(p.d^2 q.d / g) (nu_x, nu_y, h)`, where `g > 0` is the gcd of the three integers `(q.y p.d - p.y q.d) p.d`, `(p.x q.d - q.x p.d) p.d` and `(q.y p.d - p.y q.d) p.x + (p.x q.d - q.x p.d) p.y`. The triple is therefore a positive multiple of `(nu, h)` and is primitive. For reason 4 the reference checker tabulates, for every pair of bins, the 24 triples `(s.d / g') (nu, h + s)` where `s = s.n / s.d` is the support of the other inner shape in `nu` (the maximum of `nu . v` over its vertices) and `g'` is again the gcd of the three entries (`addSupp`, `pairFacets`).

**Wall box (`wallBox`).** `h = min((U_a.x + U_a.y)/(2 R_a), (U_b.x + U_b.y)/(2 R_b))` and the box is `[h, L - h]^2`, or empty if `L - h < h`.

**Cut (`stepCut`).** The indices must satisfy `0 <= i < number of tiles` and `0 <= a < K`. If the removed piece X is empty nothing else is verified. Otherwise the reason is verified on every vertex `w` of X, with `m` the mark of the tile:

- reason 0 (`coreOk`): for both ends `k` of the bin, `E_k . (m - w) > rho R_k` with `E_k = J^e U_k`;
- reason 1 (`nearOk`): the other mark index is in range and differs from the mark of the tile; for both ends and the four quarter turns `g` of `E_k`, `E_k . (m - w) > g . (m' - w)`;
- reason 2 (`avoidOk`): the mark index is in range, is in ASSIGNED and differs from the mark of the tile; for every facet, `nu . (m' - w) < h`; the mark is added to USED;
- reason 4 (`pairBinOk`): the other tile index is in range and differs from `i`; for every bin `b` whose polygon of the other tile is not empty and each of the 24 tabulated triples `(nu, H)`, `max over P[j][b] of nu . p - min over X of nu . w < H`.

**Split and leaf (`run`, `splitPoly`).** A split needs a tile in range and kind 0, 1 or 2; the two children are checked one after the other on the same list of steps. A leaf needs a tile in range whose polygons are all empty. The certificate is accepted when the root subtree consumes the list exactly.

## 6. Deviations from SPEC.md and checker.py

Items 1, 2 and 4 were requested by L3. Items 5 to 9 concern malformed input only. No item makes `sqcheck` accept a file that `checker.py` rejects: items 1 to 3 do not change any verdict that I observed, and items 4 to 8 make `sqcheck` stricter.

1. **Cut as a set operation.** `checker.py` clips an ordered vertex cycle (Sutherland-Hodgman). `sqcheck` uses `cutPoly`. The two results have the same convex hull when the input is a convex cycle, and every test of the rules depends only on the hull (a maximum or minimum of a linear function over the vertices, a strict linear inequality at every vertex, or emptiness). The vertex lists themselves can differ: `cutPoly` can keep a crossing point that lies between two other vertices when the cut line passes exactly through a vertex.
2. **Two extra tests on each inner shape.** Positive facet offsets and central symmetry are verified. Both hold for every grid that passes the other tests, because the vertex list is built from four quarter turns; I did not observe a file that is rejected by these tests alone.
3. **Seed rule.** `checker.py` also requires `rho + 2^-22 <= 1/2`. This rule serves only the step types G, M and reason 3. The pure checker does not contain it; the command line applies it by default (`seedRuleOk`) so that verdicts agree with `checker.py`, and `--noseed` switches it off.
4. **Step types.** A `G` line, an `M` line and a cut with a reason code other than 0, 1, 2, 4 are rejected by the parser, whether or not the removed piece is empty. `checker.py` and `checker_fast.exe` look at the reason code only when the removed piece is not empty, so they accept a cut with reason code 3 or 7 on an empty piece (files `t08`, `t09`).
5. **Leaf index.** `sqcheck` requires `0 <= i < number of tiles`. `checker.py` does not test the index of a leaf, and Python reads a negative index from the end of the list, so `E -1` is the leaf of the last tile there (file `t02`).
6. **Mark index of reason 2.** `sqcheck` requires `0 <= x < number of marks` in addition to membership in ASSIGNED. `checker.py` does not range-check the entries of ASSIGNED and would read a negative entry from the end of the mark list.
7. **Number syntax.** An integer is an optional sign followed by decimal digits, and a fraction is `p` or `p/q` with unsigned `q > 0`. `checker.py` also accepts what Python accepts, for example `0_0` for an integer and `0.5` for a fraction (files `t13`, `t15`).
8. **File structure.** A missing header key, a list line of MARKS or GRID that does not have exactly two entries, and a proof line that contains only blanks are rejected. `checker.py` ends with a Python exception on these inputs, which is also not an acceptance. A negative count after TILES or ASSIGNED is rejected as well; `checker.py` then reads a shortened list.
9. **Step number in a rejection.** `sqcheck` parses the whole file before it checks anything, so a syntax error in a late line is reported before a geometric failure in an earlier line. The verdict is the same.

Three places where `SPEC.md`, `checker.py` and `checker_fast.exe` differ from each other are listed in Section 2.

## 7. Verdict comparison

The comparison uses five programs: `checker_fast.exe` and `checker.py` of agent c1, `e1check.exe` of agent e1, and the two Lean checkers (`sqcheck --ref` and `sqcheck`, which is `--fast`). All test files, the scripts that made them and the raw logs are in `work\` (`mk_damaged.py`, `mk_tiny.py`, `mk_perturbed.py`, `bisect_threshold.py`, `runner.py`, `logs\*.tsv`). The Lean runs of this section used the binary `sqcheck_pool`.

**7.1 The 8 samples.** `checker_fast.exe`, `e1check.exe` and `sqcheck` accept all 8 files, and the three USED sets are equal for each file (each equals the tile set). The table is in Section 8. The two slow programs were run on one complete file, `class_6_8_16_22`: `sqcheck --ref` accepts it in 176.6 s and `checker.py` (with gmpy2) accepts it in 410.2 s, both with the same USED set as the other three programs.

**7.2 Damaged copies of `class_6_8_16_22` (25 files).** `checker_fast.exe`, `e1check.exe` and `sqcheck` give the same verdict on all 25 files: 5 are accepted and 20 are rejected. The 5 accepted files are the two valid files with a split (`d14`, `d15`), a valid file with one additional cut (`d23`), and two files in which the constant of one cut was lowered by one unit (`d04`, `d05`); the engine leaves a margin of about 108 units (Section 7.4), so these two are still valid. The failing steps agree as well, up to the convention of each program: `e1check.exe` counts file lines, which adds the 93 header lines, and `checker_fast.exe` names the first line of a static run (Section 2.5) and, for trailing lines, the last line it consumed. `checker.py` and `sqcheck --ref` were run on the 14 files that are rejected before the end of the proof, and they agree with the others on each. `sqcheck --both` was run in addition on the two valid files with a split: both Lean checkers accept `d14` and `d15` (reference checker 272.5 s and 243.2 s, fast checker 83.1 s and 69.6 s).

| file | change | checker_fast | e1check | checker.py | sqcheck --ref | sqcheck | step and reason given by sqcheck |
|---|---|---|---|---|---|---|---|
| d01 | step 445 (reason 0): C lowered by 1024 | REJECT | REJECT | REJECT | REJECT | REJECT | step 445: core cut |
| d02 | step 195 (reason 2): C lowered by 1024 | REJECT | REJECT | REJECT | REJECT | REJECT | step 195: avoid cut |
| d03 | step 60026 (reason 4): C lowered by 1024 | REJECT | REJECT | REJECT | REJECT | REJECT | step 60026: pair cut |
| d04 | step 60026 (reason 4): C lowered by 1 | ACCEPT | ACCEPT | not run | not run | ACCEPT |  |
| d05 | step 732 (reason 1): C lowered by 1 | ACCEPT | ACCEPT | not run | not run | ACCEPT |  |
| d06 | step 195: reason 2 changed to 0 | REJECT | REJECT | REJECT | REJECT | REJECT | step 195: core cut |
| d07 | step 60026: reason 4 changed to 2 | REJECT | REJECT | REJECT | REJECT | REJECT | step 60026: avoid cut |
| d08 | step 10 (a static cut) deleted | REJECT | REJECT | REJECT | REJECT | REJECT | step 10: avoid cut |
| d09 | step 64026 (a reason-4 cut) deleted | REJECT | REJECT | REJECT | REJECT | REJECT | step 64178: pair cut |
| d10 | final leaf deleted | REJECT | REJECT | not run | not run | REJECT | step 75722: unexpected end of proof |
| d11 | leaf tile 19 changed to 20 | REJECT | REJECT | not run | not run | REJECT | step 75723: tile not empty at E |
| d12 | one extra leaf line appended | REJECT | REJECT | not run | not run | REJECT | step 75724: trailing lines |
| d13 | step 60026 (reason 4): partner tile changed | REJECT | REJECT | REJECT | REJECT | REJECT | step 60026: pair cut |
| d14 | valid: split of tile 0 at x = 2000/1024, the whole proof for each child | ACCEPT | ACCEPT | not run | ACCEPT | ACCEPT |  |
| d15 | valid: split of tile 5 at bin 20, the whole proof for each child | ACCEPT | ACCEPT | not run | ACCEPT | ACCEPT |  |
| d16 | split with the proof of one child only | REJECT | REJECT | not run | not run | REJECT | step 75724: unexpected end of proof |
| d17 | header: RHO 1/2 | REJECT | REJECT | REJECT | REJECT | REJECT | header: seed rule rho + 2^-22 <= 1/2 |
| d18 | header: RHO = 1/2 - 2^-23 (violates rho + 2^-22 <= 1/2) | REJECT | REJECT | REJECT | REJECT | REJECT | header: seed rule rho + 2^-22 <= 1/2 |
| d19 | header: mark 1 made equal to mark 0 | REJECT | REJECT | REJECT | REJECT | REJECT | header: marks not distinct |
| d20 | header: two grid lines swapped | REJECT | REJECT | REJECT | REJECT | REJECT | header: grid not increasing |
| d21 | extra first cut with reason code 7 (step 1 with C raised by 102400; its removed piece is not empty) | REJECT | REJECT | REJECT | REJECT | REJECT | step 1: unknown reason (parse) |
| d22 | extra first cut with reason code 3 (step 1 with C raised by 102400; its removed piece is not empty) | REJECT | REJECT | REJECT | REJECT | REJECT | step 1: reason 3 is not a production step type (parse) |
| d23 | valid: extra first cut (step 1 with C raised by 102400, reason 0), which removes a smaller piece first | ACCEPT | ACCEPT | not run | not run | ACCEPT |  |
| d24 | cut with A = B = 0 and C = 0 before the leaf | REJECT | REJECT | not run | not run | REJECT | step 75723: bad empty cut |
| d25 | cut with A = B = 0 and C = -1 on tile 0, bin 0 before the leaf (that polygon is not empty, so reason 0 would have to hold on all of it) | REJECT | REJECT | not run | not run | REJECT | step 75723: core cut |

**7.3 Small files (26 files).** These have `L = 1/2`, so that every wall box is empty and the proof `E 0` is valid without a cut. They probe header rules, index rules and syntax. The two Lean checkers agree with each other on all 26 files. They agree with `checker.py` on 20 files. The 6 differences are the deviations 4, 5 and 7 of Section 6: `sqcheck` rejects `t02` (leaf index -1), `t08` and `t09` (reason code 7 or 3 on an empty piece), `t13` (decimal `L`), `t15` (`0_0`) and `t20` (a `G` line), and `checker.py` accepts them. On `t03` (leaf index 26) `checker.py` ends with a Python exception, which is not an acceptance. `checker_fast.exe` differs from `checker.py` on `t02`, `t05`, `t07` and `t13` (Section 2.2).

| file | content | checker_fast | checker.py | sqcheck --ref | sqcheck | step and reason given by sqcheck |
|---|---|---|---|---|---|---|
| t01 | valid: all wall boxes empty, one leaf | ACCEPT | ACCEPT | ACCEPT | ACCEPT |  |
| t02 | leaf with tile index -1 (Python reads it as the last tile) | REJECT | ACCEPT | REJECT | REJECT | step 1: E index |
| t03 | leaf with tile index 26 | REJECT | exception | REJECT | REJECT | step 1: E index |
| t04 | two leaves | REJECT | REJECT | REJECT | REJECT | step 2: trailing lines |
| t05 | RHO = 1/2 - 2^-22, the boundary of the seed rule | REJECT | ACCEPT | ACCEPT | ACCEPT |  |
| t06 | RHO = 1/2 - 2^-23 | REJECT | REJECT | REJECT | REJECT | header: seed rule rho + 2^-22 <= 1/2 |
| t07 | every grid line p q replaced by -p -q (same t) | REJECT | ACCEPT | ACCEPT | ACCEPT |  |
| t08 | cut with reason code 7 on an empty polygon | ACCEPT | ACCEPT | REJECT | REJECT | step 1: unknown reason (parse) |
| t09 | cut with reason code 3 on an empty polygon | ACCEPT | ACCEPT | REJECT | REJECT | step 1: reason 3 is not a production step type (parse) |
| t10 | valid: split kind 2 and two leaves | ACCEPT | ACCEPT | ACCEPT | ACCEPT |  |
| t11 | split with kind 3 | REJECT | REJECT | REJECT | REJECT | step 1: split |
| t12 | valid: split kind 0 and two leaves | ACCEPT | ACCEPT | ACCEPT | ACCEPT |  |
| t13 | L written as a decimal | REJECT | ACCEPT | REJECT | REJECT | step 0: header fraction (parse) |
| t14 | leaf index written +0 | ACCEPT | ACCEPT | ACCEPT | ACCEPT |  |
| t15 | leaf index written 0_0 (a Python integer literal) | ACCEPT | ACCEPT | REJECT | REJECT | step 1: E line (parse) |
| t16 | cut with A = B = 0 and C = 0 | REJECT | REJECT | REJECT | REJECT | step 1: bad empty cut |
| t17 | valid: cut with A = B = 0 and C = -1 on an empty polygon | ACCEPT | ACCEPT | ACCEPT | ACCEPT |  |
| t18 | cut with tile index 26 | REJECT | REJECT | REJECT | REJECT | step 1: cut index |
| t19 | cut with bin index 55 | REJECT | REJECT | REJECT | REJECT | step 1: cut index |
| t20 | a G line with no points | ACCEPT | ACCEPT | REJECT | REJECT | step 1: G and M lines are not production step types (parse) |
| t21 | an M leaf | REJECT | REJECT | REJECT | REJECT | step 1: G and M lines are not production step types (parse) |
| t22 | no leaf | REJECT | REJECT | REJECT | REJECT | step 1: unexpected end of proof |
| t23 | reason 4 with partner = own tile, on an empty polygon | ACCEPT | ACCEPT | ACCEPT | ACCEPT |  |
| t24 | header: the second tile equals the first | REJECT | REJECT | REJECT | REJECT | header: tiles not distinct |
| t25 | header: the first tile is missing from ASSIGNED | REJECT | REJECT | REJECT | REJECT | header: tiles must be assigned marks |
| t26 | valid: empty lines in the proof | ACCEPT | ACCEPT | ACCEPT | ACCEPT |  |

**7.4 Near-threshold files.** To test the inequalities near the point where they switch, I lowered the constant `C` of one cut by a small amount `d` and truncated the file shortly after that cut. A checker then either rejects at the changed cut or rejects at the end with "unexpected end of proof", and exact checkers of the same rule must make the same choice. For 23 cuts (6 of each of the reasons 0, 1, 2 with `d` in {1, 3, 10, 40, 200}, and 5 of reason 4 with `d` in {1, 4, 20, 150}) this gives 110 files. `checker_fast.exe`, `checker.py` and `sqcheck --both` (which runs both Lean checkers and compares their verdict lines) agree on all 110: 23 are rejected at the changed cut and 87 at the end.

For 7 cuts I then located the switch exactly by bisection on `d`, separately for each of the four programs (`logs\bisect.txt`). The largest accepted `d` is the same for all four programs in each case: 108 for steps 455, 1530 and 176, and 109 for steps 1343, 259, 2860 and 51788 (two cuts of each of the reasons 0, 1, 2 and one of reason 4).

**7.5 The false certificate of Section 2.1.** `checker_fast.exe` accepts `memo_split.cert`; `checker.py`, `e1check.exe`, `sqcheck --ref` and `sqcheck` reject it at step 58.

## 8. Timing

**Setup.** Each time is the wall time of one process that reads one decompressed certificate, measured by `work\runner.py` with one process running at a time and `LEAN_NUM_THREADS=1`. The processor was at full load from other agents during all runs, so the times of one program at different hours differ by up to a third (compare the two rounds below). `sqcheck_pool` and `sqcheck` are the same Lean code; `sqcheck_pool` is linked with `pool\pool.o`. `e1check.exe` is listed for information; it uses an exact integer bracket filter for reason 4, which L3 excluded here.

**Round 1 (10:36 to 10:56, `e1check.exe` at 11:20), all samples, one run each.**

| file | bins | steps | reason-4 cuts | checker_fast (s) | sqcheck_pool (s) | ratio | e1check (s) |
|---|---|---|---|---|---|---|---|
| class_1_8_15_26 | 55 | 82,289 | 12,714 | 13.5 | 32.5 | 2.41 | 5.7 |
| class_1_15_16_21 | 55 | 83,606 | 13,084 | 11.9 | 33.0 | 2.77 | 6.4 |
| class_0_1_13_19 | 55 | 94,638 | 18,144 | 15.6 | 36.7 | 2.35 | 6.9 |
| class_6_8_16_22 | 55 | 75,723 | 18,914 | 17.8 | 43.2 | 2.43 | 5.0 |
| class_6_17_18_20 | 55 | 93,887 | 27,871 | 21.7 | 60.0 | 2.76 | 6.1 |
| class_2_9_15_22 | 55 | 102,190 | 30,469 | 23.7 | 69.6 | 2.94 | 7.7 |
| class_3_7_15_22 | 128 | 176,043 | 37,820 | 80.8 | 196.8 | 2.44 | 23.4 |
| class_7_10_14_20 | 128 | 239,815 | 82,267 | 150.1 | 396.5 | 2.64 | 27.5 |

The time of `sqcheck_pool` splits into parsing and checking. Parsing takes 0.41 to 0.56 s for the six smaller files (3.2 to 4.2 MB) and 1.4 to 1.5 s for the two larger ones (7.4 and 10.1 MB); the rest is the check. `checker_fast.exe` took about 4 s per certificate according to L3; here it took 9 to 24 s on the 55-bin files, which is consistent with a slowdown of the whole PC by the load.

**Round 2 (11:55 to 12:02), three samples, with the pure Lean binary.**

| file | checker_fast (s) | sqcheck_pool (s) | sqcheck, pure Lean (s) | pure / pool | pure / checker_fast |
|---|---|---|---|---|---|
| class_1_8_15_26 | 9.6 | 26.6 | 85.5 | 3.2 | 8.9 |
| class_1_15_16_21 | 9.1 | 32.0 | 112.7 | 3.5 | 12.4 |
| class_6_8_16_22 | 12.5 | 31.6 | 134.0 | 4.2 | 10.7 |

**The other two programs on `class_6_8_16_22` (11:45 to 11:55).** The reference checker `sqcheck_pool --ref` took 176.6 s and `checker.py` with gmpy2 took 410.2 s.

**Where the time goes.** I measured this on `class_6_8_16_22` with `sqcheck_pool` at 12:03, when the complete check took 31.8 s and 34.6 s in two runs. Three profiling builds that leave out parts of the reason-4 test (they are not checkers; `work\prof`) took 20.2 s without the test on the facet normals of I_a, 16.4 s without the test on the facet normals of the bins of the other tile, and 3.3 s without both. Thus the reason-4 tests take about 30 of 33 s, which is 90 percent: about 17 s (51 percent) for the normals of the other tile's bins and about 13 s (39 percent) for the normals of I_a. The remaining 3.3 s contain everything else: 0.35 s of parsing, 0.43 s for the tables of the grid (the 55 inner shapes and their mutual supports), and the 56,808 cuts with reasons 0, 1, 2 together with the clipping for all cuts. The first 51,684 steps of this file, which are all cuts with reasons 0, 1, 2, take 2.9 s.

One possible explanation for the size of the reason-4 share is the count of operations. A reason-4 cut on tile i, bin a tests 24 facet normals for each of the 55 bins of the other tile. For the 12 normals of each bin b the checker needs the extent of the removed piece X (3 base normals times the vertices of X, 6 integer operations each) and 12 comparisons of fractions with three denominators (6 operations each). For the 12 normals of I_a it needs the maxima over all 55 polygons of the other tile; these are cached per state of that tile, but the engine cuts every bin of a tile once per sweep, so the cache is hit only about four times in ten (11,054 distinct pairs of tile state and bin for 18,914 cuts, counted by `work\count_keys.py`). This gives of the order of 15,000 big-integer operations per reason-4 cut, and the measured 30 s per 18,914 cuts is 1.6 ms per cut.

**The cost of one big-integer operation.** Lean's `Int` is unboxed only below 2^31 in absolute value; every larger result is a GMP number in a heap object. A separate benchmark (`work\bench`, 10:27) gave 12 to 16 ns per loop iteration for small integers, 512 to 643 ns for an iteration with one 44-bit by 24-bit product, and 1.9 to 2.3 microseconds for a dot product of two 2-vectors with a comparison. With `pool.o` linked the last two numbers are 128 ns and 480 ns. Consequently about three quarters of the time of a big operation in the pure Lean binary is spent in the general allocator (malloc and free of the limb blocks), and the allocator of `pool.c` removes most of it. `checker_fast.cpp` installs the same kind of allocator for the same reason.

**Optimisations tried, in order.** All keep the arithmetic exact and add no prefilter.

1. Tables per pair of bins of the integer facet normals with the summed supports (`pairTab` in the reference checker; `supA` and `hsum` in the fast one). Without them the reference checker would recompute 24 supports over 12 vertices for every cut and bin.
2. Cached maxima over unchanged polygons (`Cell.own`, `Tile.phi`), stored as `Thunk`s so that the code stays pure. With these alone the fast checker took 78.1 s on `class_6_8_16_22` (10:28), against 176.6 s for the reference checker (11:46); the two times were taken at different hours.
3. One denominator per vertex list, so that a maximum over vertices is a maximum of integers, and the four quarter turns of a base normal from two dot products (`toCommon`, `extOf`, `max12`, `min12`). This brought the fast checker from 78.1 s to 44.2 s (10:31).
4. The allocator for GMP limbs (`pool.c`), which is outside the Lean code: a factor of 3.2 to 4.2 on whole certificates.
5. Arrays are used for the state (tile by bin) and for the tables; polygons and facet lists stay lists, because they have at most about ten entries and lists are easier to reason about.

I did not try the two further reductions described in Section 10.

## 9. Limitations

All times were measured while other agents kept the processor at full load, and most files were timed once. On an idle PC every program would be faster; the ratios between programs are more reliable than the absolute values, because the programs were run one after the other on each file.

No property of the checkers is proved. The agreement of the Lean checkers with `checker.py` and `checker_fast.exe`, and of `checkCertFast` with `checkCert`, rests on the files of Section 7. In particular the equality of the two Lean checkers was tested on one complete certificate, on the two files with a split, on 110 near-threshold files, on 7 bisections and on the small files, not on all samples, because the reference checker needs several minutes per certificate.

The samples contain no split. Splits were tested only on small constructed files and on two valid files that I built by putting one split in front of two copies of a split-free proof.

The parser is not part of the pure checker and is not written for proofs. A statement about a file therefore has the form "if the parser returns the certificate `c` and `checkCert c` is `ok`, then the lemma of SPEC Section 1 holds for the data of `c`".

The arithmetic of Lean's `Int` is done by GMP inside the Lean runtime. A run of the binary trusts the Lean compiler, the runtime and GMP; `sqcheck_pool` trusts in addition the 60 lines of `pool.c`, which touch only memory management and assume a single thread.

`cutPoly` can keep a redundant vertex when a cut line passes exactly through an existing vertex. The denoted polygon is unchanged, and I saw no growth of the run time from this, but I did not measure the lengths of the vertex lists.

## 10. Next steps

For agent c1: the cache of static runs in `checker_fast.cpp` should be removed or restricted to polygons that are provably wall boxes (for example by clearing `fresh` for every polygon of a tile when the tile is split), and the recorded checker lines should be searched for `splits` and `memo` both positive.

For L3, the facts that a soundness proof of `checkCert` needs from this code are local. (a) `Pt.norm`, `toCommon` and the division by a gcd in `edgeFacet` and `addSupp` preserve the denoted object. (b) The hull of the first component of `cutPoly A B C P` is the hull of `P` intersected with `A x + B y >= C/1024`, and the same with `<=` for the second component. (c) `maxDot` and `minDot` return the maximum and the minimum of a linear function over the list. (d) `mkInner` returns a vertex list and facets for which tests (i), (ii) and the two extra tests hold; this is immediate, because the function returns `ok` only after evaluating them. (e) `run` preserves the invariant of SPEC Section 9 item 1 for the state `Array (Array Poly)`. The fuel plays no role in soundness, because running out of fuel is a rejection.

A soundness proof of `checkCertFast` can follow the same lines without an equivalence proof. It needs three more invariants, all of which hold by construction because cells and tiles are built only by `mkCell` and `mkTile`: `cell.cp.get = toCommon cell.poly`, `cell.own.get = max12 base cell.cp.get`, and `tile.phi.get[a].get = phiList tile.cells base[a] supA[a]`. For reason 4 it is enough that every entry of `max12` is at least `nu . p` for every vertex `p`, and every entry of `min12` at most `nu . w`, for the matching one of the twelve facet normals; this uses `rotOk`.

For speed, the remaining cost is the number of big-integer operations per reason-4 cut (Section 8). Two further reductions keep the arithmetic exact and need no prefilter: sharing the end directions `u_k` between the two bins that meet at breakpoint `k` (110 instead of 165 base directions per removed piece), and testing a normal and its opposite with one multiplication by the common right side. I estimate, from operation counts and not from a measurement, that together they would remove about a quarter of the run time. `e1check.exe` took between a half and a fifth of the time of `checker_fast.exe` on the samples (Section 8, measured at different hours); its source header attributes this to an integer bracket filter for reason 4, and L3 excluded prefilters from this task.
