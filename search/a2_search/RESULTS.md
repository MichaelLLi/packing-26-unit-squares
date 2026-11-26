# Numerical search for a packing of 26 unit squares with side below U = (7 + 3√2)/2

Agent a2 (search), 25 to 26 November 2026. All numbers below are measured by the code in this folder.

## Question and answer

The question is whether a calibrated numerical search finds a packing of 26 unit squares in a square of side smaller than the record U = (7 + 3√2)/2 = 5.6213203435596 (Friedman, 1997).

The answer is no. I ran 123,000 direct minimisations of the side and 14,480 fixed-side runs at the four sides U − 10⁻², U − 3·10⁻³, U − 10⁻³ and U − 10⁻⁴. No run produced a side below U beyond the solver tolerance, and no fixed-side run reached zero overlap. The smallest side that the engine reported with a converged polish is U − 2.2·10⁻¹⁰, with a residual overlap of the same order. The exact rational checker shows that this configuration becomes a valid packing only at side U + 2.8·10⁻¹⁰. Thus the search gives no improvement of the upper bound, and s(26) ≤ U stands.

The null result carries moderate weight. The same engine, from random starts, reproduces every known optimum on which I tested it, including Bidwell's packing for n = 17 (37% of chains), Cantrell's packing for n = 37 (8% of chains) and the December 2025 records for n = 28 and n = 29 (0.5% and 0.2% of chains). In contrast, it reaches the side U for n = 26 in 56% of chains of the same length. A packing better than U whose basin is as accessible as the 2025 records would therefore very probably have been found; a packing with a much smaller basin could have been missed.

## Setup

**Model.** A configuration is the list of centres and rotation angles (x_i, y_i, θ_i) of the n squares together with the side S of the container. Two squares do not overlap if and only if, for one of the four edge directions of the two squares, all four corners of one square lie beyond the corresponding edge line of the other. The container condition is that all corners lie in [0, S]². I use these corner conditions, and not the closed-form separating-axis gap, because the closed form has a V-shaped kink at aligned face contact on which a quasi-Newton method stalls (my first version failed on n = 5 for this reason).

**Engine.** The engine is `sqpack.cpp` (C++, OpenMP, analytic gradients, own L-BFGS). A descent is a quadratic-penalty continuation on S + (μ/2)·Σ(violation)² with μ from 10 to 10⁴ in factors of 3, followed by an augmented-Lagrangian polish that stops at a residual violation near 10⁻¹¹. A start is one random configuration followed by one descent. A chain is a start followed by a fixed number of rounds; in each round the current configuration is perturbed (a Gaussian shake of all squares with standard deviation 0.15 in position and 0.225 rad in angle, or, with probability 0.3, a re-draw of the position or angle of one to three squares), descended again, and accepted if its side is not more than 2·10⁻³ above the current side. The best configuration of the chain is polished. A fixed-side run holds S at a target value and minimises the overlap energy E = ½·Σ(violation)² with the same rounds; a zero-energy run (E < 10⁻²⁰) is a packing at that side.

**Measures.** A hit is a start or chain whose polished configuration has maximal violation below 10⁻⁹ and side within 10⁻⁶ of the known optimum. The window is the set of sides up to 1.01·U = 5.67753. Speeds on 10 threads for n = 26 were 420 starts per second and 2.5 chains of 200 rounds per second.

**Seeds.** The structured seeds are built by `make_seeds.py`. The nine-tilt record is Friedman's packing from the catalogue file square-26b.svg. The seven-tilt arrangement is my own construction from it (the two side tips of the 3×3 diamond replaced by axis-aligned squares); the exact checker confirms that it is a valid packing at side U(1 + 10⁻⁹). Bidwell's 17 packing and Cantrell's 37 packing are transcribed from the parameters in square-17.svg and square-37.svg; the engine returns 4.675530094 and 6.598619609 from these transcriptions, which matches the published sides. I could not obtain Stromquist's 1984 coordinates. Instead I used two configurations of side 5.650629191 that the engine found from random starts; this side equals the real root of s³ − 14s² + 67s − 112 to 10⁻⁹, and the arrangement has twelve squares tilted by 27.58° (whether it is Stromquist's own arrangement is not verified).

**Compute.** The search and calibration used about 2.3 hours of wall time on at most 10 threads.

## Calibration

The engine finds every known optimum that I tested from random starts, at rates between 100% and 0.2% per chain of 200 rounds. The table gives hits per start for single descents, hits per chain for chains of 200 rounds, and the number of fixed-side chains that reached zero energy at the known side plus 10⁻⁴. No calibration run ended more than 10⁻⁶ below a known side.

| n | known side | single descent: hits / starts | chain of 200 rounds: hits / chains | fixed side (known + 10⁻⁴): zero-energy chains / chains |
|---|---|---|---|---|
| 5 | 2.70710678 | 2,114 / 20,000 | 200 / 200 | 200 / 200 |
| 10 | 3.70710678 | 2,836 / 20,000 | 200 / 200 | 200 / 200 |
| 11 | 3.87708359 | 14 / 20,000 | 199 / 200 | 199 / 200 |
| 17 | 4.67553009 | 2 / 20,000 | 74 / 200 | 72 / 200 |
| 18 | 4.82287566 | 279 / 20,000 | 192 / 200 | 185 / 200 |
| 19 | 4.88561808 | 12 / 20,000 | 108 / 200 | 114 / 200 |
| 27 | 5.70710678 | not run | 71 / 200 (19 more not converged) | 111 / 200 |
| 28 | 5.82444462 | not run | 5 / 1,000 (5 more not converged) | 1 / 200 |
| 29 | 5.93383346 | not run | 2 / 1,000 | 1 / 200 |
| 37 | 6.59861961 | not run | 16 / 200 | 13 / 200 |

"Not converged" counts chains that ended within 10⁻⁴ of the known side but whose polish kept a residual violation above 10⁻⁹ even after 800 augmented-Lagrangian iterations; they are not counted as hits. For n = 28 these five chains are within 6·10⁻⁸ of the record side with residual violations up to 1.3·10⁻⁷, and the five hits reproduce the published side 5.82444461667405 to 2·10⁻¹¹.

Bidwell's packing is hard for a single descent (2 hits in 20,000 starts) and easy for a chain (74 hits in 200). One possible explanation is that its basin is small but adjacent to the frequent 4.7071 and 4.6776 arrangements, so that local perturbations reach it. The two December 2025 records are the hardest cases: the engine reproduced the n = 28 side 5.82444462 in 5 of 1,000 chains and the n = 29 side 5.93383346 in 2 of 1,000 chains. Thus a hit rate of 0.2% to 0.5% per chain is the relevant yardstick for a hidden optimum of recent-record difficulty.

## Findings for n = 26

**Random starts reach U and nothing below it.** Of 100,000 single descents, 285 ended at U (0.29%), and of 3,100 chains from random starts, 1,926 ended at U (62%); none ended below U − 10⁻⁹ with a converged polish. The table lists every family. The rate of 62% per chain is far above the 0.5% and 0.2% measured for the 2025 records at n = 28 and n = 29. Thus the record basin is by a wide margin the most accessible low-side basin at n = 26. A competing basin with the n = 28 rate would be missed by all 3,100 chains with probability about 2·10⁻⁷, and one with the n = 29 rate with probability about 2·10⁻³; both rates are estimated from few hits (5 and 2) and are uncertain by a factor of about three.

| family | starts or chains | rounds per chain | ended at U (within 10⁻⁶) | below U − 10⁻⁹ | smallest reported side − U | polish not converged |
|---|---|---|---|---|---|---|
| random starts, single descent | 100,000 | 0 | 285 | 0 | −1.2·10⁻¹⁰ | 5 |
| random starts, chains (mixed moves) | 2,000 | 200 | 1,108 | 0 | −1.9·10⁻¹⁰ | 17 |
| random starts, chains (shake only) | 500 | 200 | 296 | 0 | −1.3·10⁻¹⁰ | 6 |
| random starts, chains with acceptance tolerance 0.02 | 400 | 400 | 330 | 0 | −1.2·10⁻¹⁰ | 5 |
| random starts, long chains | 200 | 1,500 | 192 | 0 | −1.5·10⁻¹⁰ | 4 |
| seed: nine-tilt record, three perturbation sizes | 1,800 | 30 | 1,486 | 0 | −2.2·10⁻¹⁰ | 9 |
| seed: seven-tilt arrangement, three perturbation sizes | 1,800 | 30 | 1,452 | 0 | −2.1·10⁻¹⁰ | 10 |
| seed: arrangement with Stromquist's side 5.650629 | 1,800 | 30 | 203 | 0 | −1.2·10⁻¹⁰ | 9 |
| seed: Cantrell 37 with the four staircases shrunk (3 variants) | 2,700 | 30 | 1,042 | 0 | −1.2·10⁻¹⁰ | 22 |
| seed: Cantrell 37 minus a row and a column at random cuts (400 seeds) | 1,600 | 30 | 707 | 0 | −1.7·10⁻¹⁰ | 17 |
| seed: Bidwell 17 plus an L-shaped border (8 symmetries) | 2,400 | 30 | 1,079 | 0 | −2.1·10⁻¹⁰ | 41 |
| seed: Bidwell 17 plus a row and a column at random cuts (400 seeds) | 1,600 | 30 | 503 | 0 | −1.1·10⁻¹⁰ | 9 |
| seed: tilted block at a free angle with aligned fill (4,000 seeds) | 4,000 | 30 | 876 | 0 | −1.3·10⁻¹⁰ | 26 |
| seed: the 22 competing local optima nearest to U | 2,200 | 60 | 2,151 | 0 | −1.7·10⁻¹⁰ | 48 |
| total | 123,000 | | 11,710 | 0 | −2.2·10⁻¹⁰ | 228 |

The perturbation sizes of the seeded chains were 0.03, 0.08 and 0.15 in position and 0.03, 0.12 and 0.30 rad in angle; at the largest size three squares were also re-drawn at random. The tilted-block seeds place a block of 1×3 to 4×4 squares at an angle drawn between 25° and 65°, with optional shear, and fill the rest of the container with axis-aligned squares anchored at the four corners.

**Structured seeds return to U or stay above it.** I ran 19,900 chains of 30 to 60 rounds from perturbed structured seeds. The nine-tilt and seven-tilt seeds with free tilt angles returned to U in 2,938 of 3,600 chains and never went below it. The seeds adapted from Cantrell's 37 packing (the four staircases shrunk by one layer, and a row and a column removed at random cut lines) and from Bidwell's 17 packing (an L-shaped border added, and a row and a column inserted at random cut lines) ended at U in 1,749 of 4,300 and 1,582 of 4,000 chains. One possible explanation is that the strips of squares tilted near 40° to 48° in those patterns need a longer diagonal than a 5-row frame offers, so that they relax into the 45° diamond of the record. Consequently I found no Bidwell-like or Cantrell-like pattern for n = 26 that beats the record; the best patterns with tilt angles other than 45° are the competing local optima listed below, at least 7.4·10⁻³ above U.

**No fixed-side run reaches zero overlap below U.** The table gives the smallest overlap energy found at each side U − d. In every family the smallest energy is the same, E ≈ 0.42·d². It coincides with the smallest energy reached from the nine-tilt and seven-tilt seeds, that is, with the record arrangement compressed by d, and random starts reach this value as well (median chain within 5% of it). Thus, at each of the four sides, the lowest-energy state that the search can find from any start is the compressed record, and its energy is not zero.

| d | fixed-side chains | zero-energy chains | smallest energy E | E / d² | smallest E, random starts | smallest E, nine-tilt seed |
|---|---|---|---|---|---|---|
| 10⁻² | 1,620 | 0 | 4.2109·10⁻⁵ | 0.4211 | 4.2109·10⁻⁵ | 4.2110·10⁻⁵ |
| 3·10⁻³ | 5,620 | 0 | 3.7595·10⁻⁶ | 0.4177 | 3.7595·10⁻⁶ | 3.7595·10⁻⁶ |
| 10⁻³ | 1,620 | 0 | 4.1700·10⁻⁷ | 0.4170 | 4.1700·10⁻⁷ | 4.1751·10⁻⁷ |
| 10⁻⁴ | 5,620 | 0 | 4.1752·10⁻⁹ | 0.4175 | 4.1862·10⁻⁹ | 4.1883·10⁻⁹ |

Each side was attacked by 400 chains of 200 rounds from random starts and by chains of 60 rounds from the nine-tilt (200), seven-tilt (200), Stromquist-side (200), Cantrell-derived (300) and Bidwell-plus-border (320) seeds; the 4,000 tilted-block seeds were run at d = 3·10⁻³ and d = 10⁻⁴. The calibration column "fixed side" shows that the same procedure reaches zero energy at the known side plus 10⁻⁴ in 36% of chains for n = 17 and in 0.5% of chains for n = 28 and n = 29.

**The apparent improvements of order 10⁻¹⁰ are tolerance artifacts.** The twelve smallest sides reported by the engine lie between U − 2.25·10⁻¹⁰ and U − 1.65·10⁻¹⁰. For each of them `artifact_check.py` finds, with exact rational arithmetic, the smallest dilation that makes all 325 pair conditions and 104 wall conditions hold; the resulting exactly valid sides lie between U + 2.3·10⁻¹⁰ and U + 4.7·10⁻⁹, and the exact test (2S − 7)² < 18 fails for all of them. The sequential-LP optimiser `slp_polish.py`, which shares no code with the engine, was applied to a random sample of 40 side-U configurations: the first-order linear programme predicts a decrease of the side of at most 7.5·10⁻¹¹ within a trust region of 10⁻⁴, which is the size of the residual violations, and after its own iterations the sides lie within 4·10⁻¹¹ of U with violations of at most 6·10⁻¹¹. Thus the configurations of side U are first-order stationary, and none of them is a packing below U.

**Starts whose polish did not converge are also at U or above it.** The polish of the campaign used 40 augmented-Lagrangian iterations, and 3,041 starts in or just above the window kept a residual violation above 10⁻⁹. Their reported sides can lie up to 1.7·10⁻⁷ below U with violations of the same size, so they need separate treatment. I re-ran all of them (every start is a deterministic function of its seed and index) with 300 iterations (`fixpass.py`); the counts in the table above include these re-runs, and 228 starts remained not converged. I then finished these 228 configurations with the sequential-LP optimiser (`fixpass2.py`, `runs/fix2_slp.txt`). After it, 213 have violations below 10⁻⁹: 188 are at U (smallest side U − 5.0·10⁻¹⁰) and 25 are at other local optima at least 1.1·10⁻² above U. The remaining 15 keep violations between 1.3·10⁻⁹ and 2.2·10⁻⁸; their sides are not more than 1.0·10⁻⁸ below U, and for each of them the side plus six times the violation exceeds U by at least 9·10⁻⁹. One possible explanation for the slow convergence is that these configurations contain many redundant contacts among loose squares, for which the multipliers are not unique. Thus none of the unconverged starts is a candidate improvement.

**Landscape.** The search found 144 distinct local optima with side at most 1.01·U; `runs/landscape.txt` lists all of them and `best_configs/` holds one configuration and one picture for each. The record side U was found 11,710 times. Among its configurations, 1,315 have seven squares tilted by more than 5°, 2,934 have eight, 5,509 have nine and 1,952 have ten to twelve; the counts above nine come from loose axis-aligned squares that happened to rotate, and the diamond itself contains loose squares whose angle drifts from 45°. The next local optimum is 7.4·10⁻³ above U, so the record is isolated in side. The table lists the optima nearest to U and the most frequent ones.

| side | side − U | times found | tilted squares held by contacts (angle × count) | remark |
|---|---|---|---|---|
| 5.6213203 | 0 | 11,710 | 45.00° × 6 to 9 | record (Friedman); variants with seven, eight or nine squares in the tilted block |
| 5.6287673 | +0.00745 | 5 | 36.05° × 3, 44.11° × 1, 44.17° × 5 | nearest competitor, mixed angles |
| 5.6326762 | +0.01136 | 55 | 36.44° × 3, 43.76° × 5 | mixed angles, sheared strip |
| 5.6327006 | +0.01138 | 7 | 35.42° × 1, 36.41° × 1, 36.43° × 2, 43.75° × 5 | variant of the previous one |
| 5.6352307 | +0.01391 | 24 | 34.80° × 3, 43.49° × 6 | |
| 5.6365549 | +0.01523 | 6 | 30.43° × 1, 37.46° × 3, 43.35° × 4 | |
| 5.6398151 | +0.01849 | 8 | 37.24° × 6, 43.03° × 3 | |
| 5.6445310 | +0.02321 | 18 | 38.48° × 3, 42.54° × 3, 43.42° × 3 | |
| 5.6506292 | +0.02931 | 1,430 | 27.58° × 12 | side of Stromquist 1984 (root of s³ − 14s² + 67s − 112) |
| 5.6551516 | +0.03383 | 441 | 41.56° × 6 | |
| 5.6594188 | +0.03810 | 868 | 6.35° × 1, 41.73° × 1, 43.14° × 5 | |
| 5.6655841 | +0.04426 | 152 | 7.31° × 1, 40.71° × 4, 42.21° × 1, 44.54° × 1 | |
| 5.6755301 | +0.05421 | 279 | 39.80° × 6, 36.62° × 1 | Bidwell's 17 packing plus an L-shaped border, s(17) + 1 |

## Limitations

The search is heuristic and its null result is not a proof. It bounds only the chance of missing a better packing whose basin is comparable to those in the calibration; a better packing reachable only through a very small basin, or through a rearrangement that the perturbation moves do not generate, could have been missed.

The acceptance rule of the chains compares sides computed with the penalty method, which resolves differences of about 10⁻⁴. An improvement smaller than 10⁻⁴ is therefore tested only by the final polish of each chain and by the fixed-side runs at U − 10⁻⁴. An improvement smaller than about 10⁻⁹ cannot be resolved by this engine at all.

The n = 28 and n = 29 calibration rates rest on 5 and 2 hits in 1,000 chains each, so they are known only to within a factor of about three. The calibration did not include n = 50, whose record was also improved in 2025.

The Stromquist seed is an engine-found arrangement with Stromquist's side, not his published coordinates, and the seven-tilt seed is my own construction. The catalogue page lists only square-26b.svg for n = 26. The web sources were read through a text-extraction tool; I validated the transcribed n = 17 and n = 37 coordinates by reproducing the published sides to 10⁻¹⁰.

The list of local optima contains what the search found and is not claimed to be complete. The tilt counts for side U depend on a contact tolerance of 10⁻⁶ and on which loose squares happen to be tilted.

## Next steps

The proof effort can treat the record as an isolated optimum: the nearest competing arrangement found is 7.4·10⁻³ above U and uses squares at 36° and 44°. The compressed record has overlap energy 0.42·d² at side U − d, which suggests that the binding structure is a single chain of contacts (wall, staircase, diamond, staircase, wall); the exact contact graph of this chain is the natural object for a local optimality proof.

A stronger numerical test would add moves that the present chains lack, in particular the removal and re-insertion of a square in the largest hole, and a run of the same engine on n = 50 as a further calibration.

## Files

- `sqpack.cpp`: the engine (source of `sqpack.exe`, used for the campaign, and of `sqpack2.exe`, the same code with the option to re-run listed start ids).
- `exact_check.py`: independent exact rational checker (325 pair conditions, 104 wall conditions, exact comparison with U). `artifact_check.py`: exact scrutiny of the smallest reported sides.
- `slp_polish.py`, `slp_batch.py`: independent sequential-LP optimiser and its batch application.
- `make_seeds.py`, `seeds/`: structured seeds and the reference packings for n = 17 and n = 37.
- `calib.sh`, `calib2.sh`, `calibfix.py`, `calib/`: calibration runs; `calib/calibration_table.txt`.
- `run26.py`, `campaign.sh`, `post.sh`, `post2.sh`, `fixpass.py`, `fixpass2.py`, `runs/`: the n = 26 campaign; `runs/search_log.txt` (one line per job), `runs/summary.txt`, `runs/report_tables.md`, `runs/landscape.txt`, `runs/artifact_check.out`, `runs/exact_check_examples.out`, `runs/slp_batch.out`, `runs/fix2_slp.txt`; `runs/*.res` (one line per start: id, seed index, side, maximal violation, tilted squares, fixed-side energy) and `runs/*.cfg` (configurations with side in the window).
- `analyze.py`, `uplateau.py`, `report_tables.py`: analysis scripts.
- `best_configs/`: one configuration (`x y theta` per square, radians) and one SVG picture per distinct local optimum; `U_tilted_7.txt` to `U_tilted_12.txt` are side-U configurations by number of tilted squares.
