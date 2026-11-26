# Exclusion engine for the marks and case split method: results

Agent c1, 25 to 26 November 2026. Version of 09:00 on 26 November (cluster clock). All numbers were measured in this folder or on the cluster. The baselines are the verified bound s(26) > 5.555 and the unverified claim 5.5554. The record packing has side U = (7 + 3 sqrt 2)/2 = 5.62132; U is not assumed to be optimal anywhere in this file.

## Answer

**New bound by my engine and my exact checker: s(26) > 5.60.** On the boards of side 1113/200 = 5.565, 279/50 = 5.58 and 28/5 = 5.60 every one of the 13,755 classes of unassigned marks is excluded by my engine, every exclusion is accepted by my exact checker, and the cover check marks all 27,405 choices of the four unassigned marks. The gain over the verified baseline 5.555 is 0.045, and the distance to the record side U = 5.62132 falls from 0.066 to 0.021.

**Status of the independent re-check.** According to the coordinator, the independent checker of agent e1 has accepted all 13,755 classes at 5.565 and all 13,755 at 5.58, each with the hash that I recorded. The board 5.60 was completed at 08:42 and has not been re-checked yet. Thus 5.58 is confirmed by two checkers and 5.60 by one.

No class is open on these three boards. Hence, if the core property and the checker are correct, no packing of 26 unit squares has side 5.60 or less, whether or not U is optimal.

The calibration reproduces the published n = 20 result completely (67 of 67 classes at the board 4.95) and the published n = 18 result in part (175 of the 181 published outright exclusions).

## Setup

**Method.** A mark set M with the core property is fixed: every unit square in the board [0, L]^2 has a mark within distance rho of its centre in its own maximum norm. Each square takes a nearest mark in its own norm, distinct squares take distinct marks, and the marks not taken form the unassigned set. A class is an orbit of unassigned sets under the board symmetries that preserve M. A board is settled when every class is excluded. The exact statement, the certificate format and every check are in `SPEC.md`; Section 1 of that file is the theorem that an accepted certificate establishes, Section 6 is the cover check, and Section 8 is the lemma on concentric boards.

**Core convention.** All runs use core half-side rho = 99999/200000, that is core side 1 - 1/100000, measured in the frame of the square itself. I verified the core property with my own exact verifier `coverage.py` for every mark set and board that I use. The mark-set agents a3 and c2 verified their sets with their own verifiers under a different statement (cores of side 1000/1001 at 416 net angles); I do not rely on it.

**Mark sets for n = 26.** Up to L = 5.60 I use the 30 marks of agent a3 (six staggered rows of five; `marks_n26_rows` in `sqlib.py`). Above 5.60 I use the master row set of agent c2 (`R30master_L5.637.json`, shifted by (L - 5.637)/2). Both leave 4 unassigned marks, C(30,4) = 27,405 choices, and 13,755 classes, because the half turn is the only symmetry. My mark indices are in increasing order of (y, x); the map to the order of the c2 file is in Section 8 of `SPEC.md`.

**Engine.** The side angle of each square is cut into bins. For every square and every bin the engine keeps a closed convex polygon that contains all centres still possible. It removes a piece of a polygon only when every pose in the piece strictly violates a necessary condition: the mark is outside the core, another mark is strictly nearer, another assigned mark lies in the open square, or the square overlaps every remaining pose of a neighbour. When no cut applies it splits a domain into two closed halves. A node is excluded when some square has no pose left. The engine works in floating point with a margin of 1e-9 on every removing comparison and an outward tolerance on every clip. With the verdict UNDECIDED it prints the surviving domains.

**Engine versions.** `engine_v1.cpp` (identical to `engine.cpp`, SHA-256 7143a7ad...) produced every certificate counted in this file. `engine_v2.cpp` (SHA-256 ca8b3f2f...) has the same cuts and the same certificate format; it differs in the choice of splits (it first looks for a thin end slice of a domain that propagation alone excludes) and it stops a branch whose domains are all below 3/1024, reporting that node as a candidate point. With probing switched off it reproduces `engine_v1` (same node, leaf and cut counts on a test class). No certificate counted in this file comes from it; it is used in `candidate.py` and in 16 control runs.

**Checkers.** `checker_fast.cpp` replays every cut with exact integers and rationals (GMP) and accepts or rejects; it is the checker behind every count in this file. `checker.py` is a second implementation in Python rationals, used to cross-validate the first. Neither shares code with the engine. Agent e1 is writing a third checker from `SPEC.md`.

**Levels of effort for n = 26** (stored in each `cfg_*.json`).
- Level 0: 55 angle bins (0.70 degrees within 10 degrees of the axis directions, 2.8 degrees elsewhere), no split.
- Level 1: 128 uniform bins (0.70 degrees), no split.
- Level 2: 128 uniform bins, splits, at most 40 nodes.
- Level 3 (first level of `cfg_n26rows_28_5_last.json`): 128 uniform bins, splits, at most 300 nodes, `engine_v1`. The second level of that file (`engine_v2` with probing) was not needed.

**Which configuration produced which board.** 5.565: `cfg_n26rows_1113_200.json`, levels 0 to 2. 5.58: `cfg_n26rows_279_50.json`, levels 0 to 2. 5.60: `cfg_n26rows_28_5.json` with levels 0 and 1 for all classes, then `cfg_n26rows_28_5_deep.json` (its first level is level 2 above) for the 857 classes left open, then `cfg_n26rows_28_5_last.json` (level 3) for the 3 classes still open (class indices 2431, 2439, 2440). Samples at 5.61 and 5.62: `cfg_n26master_561_100.json` and `cfg_n26master_281_50.json`, levels 0 to 2, every 69th class. All with `engine_v1` and `checker_fast`.

**Pipeline.** `prove.py` runs the engine on a class with all 26 squares, joins the proof tree to the exact problem data, runs `checker_fast`, and records the class as closed only on ACCEPT. `summarize.py` then checks, independently of the class list used by the pipeline, that the orbits of the closed classes cover all 27,405 choices. Records are in `runs/`.

## Findings

**Boards for n = 26.** The table gives, for each board, the classes excluded with an accepted exact certificate at each level, the open classes, and the recorded CPU time on the cluster (engine plus checker).

| board | mark set | classes | level 0 | level 1 | level 2 | level 3 | open | failed checks | terminal regions | CPU-hours | cover of the 27,405 choices |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1113/200 = 5.565 | a3 rows | 13,755 | 13,709 | 40 | 6 | not needed | 0 | 0 | 13,762 | 37.3 | 27,405, complete |
| 279/50 = 5.58 | a3 rows | 13,755 | 13,610 | 126 | 19 | not needed | 0 | 0 | 13,793 | 45.7 | 27,405, complete |
| 28/5 = 5.60 | a3 rows | 13,755 | 11,728 | 1,170 | 854 | 3 | 0 | 0 | 16,663 | 112.0 | 27,405, complete |
| 561/100 = 5.61 | c2 master | 200 sampled | 172 | 21 | 3 | not run | 4 | 0 | 202 | 1.6 | sample |
| 281/50 = 5.62 | c2 master | 200 sampled | 149 | 39 | 8 | not run | 4 | 0 | 212 | 2.5 | sample |

No certificate that the engine produced was rejected by the checker on any board. On the cluster a class at level 0 costs 0.8 to 1.1 s of engine time and 9 to 13 s of checker time, with about 90,000 to 106,000 cuts; a class at level 1 costs about 5 s and 60 s, with about 200,000 cuts; a class at level 2 costs 2.7 minutes on average at 5.60 and has 4.3 terminal regions on average there.

**The bounds 5.565 and 5.58.** Every class on these two boards is closed, and almost all without a split: 99.7 percent at level 0 on 5.565 and 98.9 percent on 5.58. The cover check was run on the cluster and again on this PC from the copied records, and the coordinator's independent tally agrees.

**The bound 5.60.** Levels 0 and 1 close 12,898 classes, level 2 closes 854 of the remaining 857 with 3,686 terminal regions, and level 3 closes the last three. These three classes leave unassigned the row-end marks 0, 9 and 19, which lie 0.61 from the left wall (mark 0) and from the right wall (marks 9 and 19) in the three lowest rows, plus one mark of the fifth or sixth row (20, 28 or 29). They need 51 to 53 nodes and 26 to 27 terminal regions each, with 620,000 to 760,000 cuts, 2.3 to 3.4 minutes of engine time and 7.6 to 9.9 minutes of checker time. The cover check on this PC from the copied records (`runs/s560`, `runs/s560deep`, `runs/s560last`) marks 27,405 of 27,405 choices. Thus, given the core property of the mark set (next finding) and the correctness of the checker, 26 unit squares do not fit in a square of side 5.60. Because all three classes closed, no surviving configuration remains to describe on this board.

**Core property.** `coverage.py` accepted the following sets with rho = 99999/200000: the 22 marks for n = 20 at 4.95 (54 angle intervals, 139,931 rectangles); the 21-point rack for n = 18 at 4.822876 (49 intervals, 99,736 rectangles); the a3 rows at 5.565 (109 intervals, 2,895,355 rectangles), 5.58 (99 intervals, 2,740,946 rectangles) and 5.60 (93 intervals, 2,705,714 rectangles); the c2 master set at 5.61, 5.62 and 28107/5000 = 5.6214. Each n = 26 verification takes 210 to 300 s.

**A wrong core constant was caught before it entered a result.** My first cluster run used rho = 500/1001, read from the summary "core of side 1000/1001". My verifier does not accept that value at 5.565: for an axis-parallel square against the top wall the only reachable marks are two neighbours of the top row at distance 0.999, against a core side of 0.999001, a margin of 5e-7 that disappears under a small tilt. The statement that a3 verified concerns cores at net angles and gives a half-side of (B/2)(1 + 1/S) = 0.4999995 in the frame of the square. I discarded that run (940 classes, about 6 CPU-hours) and reran everything with rho = 0.499995, which my verifier accepts.

**Calibration on n = 20 (de Winter, board 99/20).** I reproduce the counts: 22 marks, 231 choices of the two unassigned marks, 67 classes of sizes 1, 2 and 4 occurring 3, 14 and 50 times. All 67 classes are excluded with accepted certificates at 128 uniform bins: 59 without a split and 8 with splits into 24 terminal regions, 83 terminal regions in all. The published run has 60 classes without a split, 7 split into 15 branches, and 75 terminal regions. The engine took 274 s on one core of this PC and the exact checker 2,362 s; the published time is about two minutes on two cores. The one class that I split and the published kernel does not is a difference between kernels. My kernel removes the centres that overlap every remaining pose of a neighbour; the published kernel, as its text describes it, removes the centres that overlap a forced interior of the neighbour. With the forced-interior rule alone my engine closed none of the test classes at 128 bins, so the two kernels differ in strength and the split counts need not agree.

**Calibration on n = 18 (Mira Cult, test box 4.822876).** I reproduce 21 marks, 1,330 assignments and 187 classes under the eight symmetries. With 128 uniform bins and at most 60 nodes my engine excludes 175 classes with accepted certificates (157 without a split, 18 with splits, 216 terminal regions) and leaves 12 open. The published proof excludes 181 classes outright with 235 terminal regions and treats 6 by endpoint tests, because the optimum is attained in that box. The class of the optimal packing (unassigned marks 4, 10, 16 in my order) is among my 12 open classes, as it must be. Thus I confirm 175 of the 181 published exclusions; the other 6 are open at my node limit, and I did not run them deeper.

**Positive controls: a class that contains a real packing was never closed.** In each control the engine receives a real packing as a control placement, and every node whose domains contain the placement must keep it after propagation and must not be excluded. I ran 109 such runs, all with the verdict UNDECIDED and zero violations.
- Control A, 12 runs: the 4 x 5 grid of 20 squares in the board of side 5, two vertical positions, six levels.
- Control B, 24 runs: the four known 26-square packings of side U on the board 5.6214 with a denser set of 39 staggered marks, six levels. The a3 rows cannot be used there: on that board they leave squares of these packings without any mark, in agreement with the report that this set fails above 5.60.
- Control C, 56 runs with `engine_v1` and 16 runs with `engine_v2`: the same four packings, centred and in a corner, on the board 5.6214 with the c2 master set, which is the configuration of the top board.
- n = 18, one run: the class of the optimal packing in the test box stays open at 128 bins and 60 nodes.
These controls test the engine. The exact checker is tested by the next finding. No control exists for a packing of side below U, because none is known.

**Checker controls.** On five small certificates covering all step types, both checkers accept. On 60 corrupted copies (a cut moved 0.05 deeper, a cut reversed, a cut replaced by "empty", wrong reason data) both checkers reject all 60. `checker.py` accepted 8 certificates of the board 5.565 regenerated on this PC (6 at level 0, 2 at level 1; 194 to 2,478 s each).

**Determinism and hashes.** The engine is deterministic on one machine: two runs of the same class give identical files. The SHA-256 recorded for each class is that of the file checked on the cluster, with Unix line endings. A file regenerated on this PC has Windows line endings, which is the whole difference: after replacing CR LF by LF the hash equals the recorded one (tested on classes 247 and 5959 of the board 5.565). The engine source on the cluster has the same SHA-256 as `engine_v1.cpp` here.

**Sub-configurations do not suffice.** The published accounts suggest that a few squares near a wall often exclude a class. I tested this by shrinking the set of squares around the square that ran out of poses. For the n = 20 class with unassigned marks (0, 1) and the n = 26 class (4, 18, 25, 27) at 5.565 no subset of up to 16 squares was excluded. One possible explanation is that the contradiction is a chain of pushes from wall to wall. Consequently every certificate involves all 26 squares, has about 100,000 cuts and 4 MB, and is specific to its class.

**Certificates are regenerated, not stored.** All certificates of one board take about 50 GB, above the 2 GB limit of this folder. Each record keeps the SHA-256 of the checked file, and the same engine and level regenerate the same file. Eight sample certificates are in `certs/s565`.

**How the effort grows with the board.** The share of classes that close at level 0 falls from 99.7 percent at 5.565 and 98.9 percent at 5.58 to 85.3 percent at 5.60 with the a3 rows; it is 86 percent at 5.61 and 75 percent at 5.62 in the samples with the master set. The share that needs splits rises from 0.04 percent (6 classes) at 5.565 and 0.14 percent (19 classes) at 5.58 to 6.2 percent (857 classes) at 5.60. Of these 857 classes, 688 contain at least one of the six row-end marks nearest a side wall (marks 0, 9, 10, 19, 20, 29) and 399 contain two or more, against 61 and 17 percent of all classes. One possible explanation is that an unassigned mark next to a wall leaves its row free to slide along that wall, so the wall no longer pins the chain of pushes.

**Open classes above 5.60.** In both samples the same 4 of 200 classes are open after level 2: (5, 8, 17, 22), (5, 13, 14, 16), (8, 10, 16, 17) and (10, 13, 14, 17) in my mark order. According to the coordinator's census, (8, 10, 16, 17) and (10, 13, 14, 17) contain packings of side U, (5, 13, 14, 16) contains a local optimum of side 5.6327, and (5, 8, 17, 22) contains no known configuration. For three of them at 5.61 I ran `engine_v2` to its resolution limit: the search ends at a node where every centre domain is smaller than 0.003 (after 70 to 94 nodes). The centre of that node is not a packing: its largest pairwise penetration is 0.0069 to 0.0073 and its largest wall violation 0.0028 to 0.0029, and it has 7 to 10 squares tilted by more than 2 degrees. The 128-bin resolution of 0.70 degrees cannot separate such a point from a packing, so these classes are open, and the candidate points are starting points for a search. They are stored in `runs/candidates/` (unassigned set, board, engine, per square the mark, centre, angle, domain size and live bins) and are regenerated by `python candidate.py 561/100 master 5,8,17,22 3000 out.json`.

**Top board 28107/5000 with the master set.** This run is in progress (levels 0 and 1). Of the first 2,420 classes, 2,043 closed at level 0, 286 at level 1, and 91 (3.8 percent) are open at these two levels; according to the coordinator none of the first 53 open ones is in its census of classes that contain a packing of side U. By Section 8 of `SPEC.md` every class closed on this board is closed on every smaller concentric board of the master family.

## Limitations

The bound rests on four pieces: the core property (verified only by my `coverage.py`, although a3 and c2 accept the same sets under their convention), the exact checker, the cover check and the argument of `SPEC.md`. Both checkers and the specification were written by me in one session, so they can share a misreading; the independent checker of agent e1 is the control for that. It has accepted the boards 5.565 and 5.58 and found three repairable defects in the wording of `SPEC.md`, which Section 9 of that file now corrects; none of them affects a production certificate. The board 5.60 should be called verified only after the same re-check. The Python reference checker has seen 8 of the 41,265 accepted n = 26 certificates.

The certificates are not stored. A re-check regenerates them with my engine as a black box, which is sound, because the checker judges the file it receives, but it depends on the engine remaining reproducible.

An open class is not evidence for or against a packing in it. The engine relaxes the problem in two ways: an angle bin of 0.70 degrees lets a square lean without paying for it, and each square is constrained only through polygons per bin. A class stays open when the relaxed problem has a point, as the candidate points above show. The split rule of `engine_v1` (bisect the largest domain, depth first) also stops at split values of 1/1024, so it cannot refine a node below that size.

The positive controls cover packings of side 5 for n = 20, the optimum for n = 18 and side U for n = 26. They cannot cover an unknown better packing.

The calibration timings were taken on a PC shared with other jobs and are upper bounds. The PC shut down at 04:04; the local rechecks of level 2 certificates with `checker.py` were lost and not repeated.

I attempted once to stop a hung process of mine with a command that would have stopped every Python process on the PC; the permission system blocked it, nothing was stopped, and the process had already ended.

## Compute on the cluster

Recorded CPU time: 37.3 h (5.565), 45.7 h (5.58), 112.0 h (5.60: 72.9 + 38.5 + 0.6), 4.1 h (samples), 2.0 h (n = 18), about 6 h (discarded run), 20 h so far (top board), in total about 227 of the 1,300 CPU-hours allowed. The number of concurrent single-core jobs stayed within the limit in force at each moment (40 to 70).

## Status (09:00 cluster clock)

- Running: jobs 3324403 (array c1k, elements 1 to 10, started 07:02) and 3324431 (array c1n, elements 11 to 30, started 08:28): all 13,755 classes of the master set on the top board 28107/5000 at levels 0 and 1, 30 slots, records `out/mL0_*.jsonl` on the cluster. At 30 s per class the elements of c1k should end near 11:00 and those of c1n near 12:20, with about 94 CPU-hours still to spend. The classes left open form the set R of Section 8 of `SPEC.md`.
- Not started: R on the boards 5.61 and 5.62 with the master set at deeper levels. The board 5.60 no longer needs it.
- Nothing else of mine is running on the cluster or on this PC.

## Files

`SPEC.md` (specification, with the addendum on concentric boards), `README.md` (file list), `engine.cpp` = `engine_v1.cpp`, `engine_v2.cpp`, `checker_fast.cpp`, `checker.py`, `coverage.py`, `prove.py`, `summarize.py`, `recheck.py`, `controls.py`, `candidate.py`, `xcheck.py`, `mkconfig.py`, `open_list.py`, `sqlib.py`, `cfg_*.json` (exact problem data and level lists), `runs/` (records: `s565`, `s558`, `s560`, `s560deep`, `m561`, `m562`, `n18`, `n20`; candidate points in `candidates`), `logs/` (controls, coverage, recheck, calibration), `certs/s565` (sample certificates), `scratch/` (exploratory scripts).
