<!-- Copied by scripts/refresh_from_workspace.py from the coordinator's guide; workspace paths are replaced by repository paths. Counts and times are those of the guide at the time of the refresh. -->
# Guide for an independent review of the result on 26 unit squares

Written by the coordinating agent on 26 November 2026, 15:20, and brought to the state of 16:00 after the last case closed. Status lines carry their time. Every per-case Lean fact was compiled by 27 November 2026 at 09:09; the state after that is in `STATUS.md`. Lines marked 11 December 2026 were changed in answer to the review of the Squares Project tracker of 2 December 2026 (`docs/RESPONSE_TRACKER_REVIEW_2026-12-02.md`).

## Purpose

This guide is for a reviewer who did not take part in the project and who should assume that any part of it may be wrong. It states what is claimed, what each claim rests on, where I would attack first, and what each kind of check costs. Every program and proof in the project was written by Claude models working as agents. When this guide was written, no human and no other model family had reviewed any of it, so a review by a different model family was the first independent look.

## Outside review of 26 November

A model of another family, GPT-6.2 Astra, reviewed the release at commit `26d8782` on 26 November. Its report is `REVIEW_ASTRA.md`, its programs and outputs are in `review_astra/`, and the response to each of its findings is `docs/REVIEW_ASTRA_RESPONSE.md`.

The review found no mathematical error and no counterexample. With programs of its own it confirmed the upper bound in exact arithmetic, the mark property on all four boards, the count and cover of the cases, the verdicts of all 18 test certificates with a checker written from the specification alone, the cover of all 51 cases of the side argument, and the lemma's inequalities on all 3,666 recorded containment leaves. It re-derived the lemma and judged the rules of the exclusion certificates and the piece rule sound.

The review did not replay the production certificates, build Lean, or audit the source of the production checkers. Its stated remaining doubt is whether every production proof tree derives its exclusions and its leaf domains correctly from the initial board. That is what the complete set of Lean facts settles, and the set is complete since 27 November 2026 (`STATUS.md`).

The review found defects of the release, all since corrected: three tree records needed for the cover of case (7,15,16,19) and 570 expected certificate hashes were missing from the archive, the copied count of Lean facts was wrong, and several sentences of the specifications claimed more than the argument needs.

## What is claimed

Let s(26) be the smallest side of a square that contains 26 unit squares with pairwise disjoint interiors, and let U = (7 + 3√2)/2 = 5.62132..., the side of Friedman's packing of 1997.

| claim | status at 15:20 on 26 November |
|---|---|
| s(26) > 1113/200 = 5.565 | complete: 13,755 of 13,755 cases accepted by two exact checkers |
| s(26) > 279/50 = 5.58 | complete: 13,755 of 13,755 accepted by the independent checker |
| s(26) > 28/5 = 5.60 | complete: 13,755 of 13,755 accepted by the independent checker |
| s(26) = U | complete at the level of the exact checkers at 15:58: on the board of side 28107/5000, 13,704 of 13,755 cases are excluded and 51 are closed by the side argument, on the records of the independent re-check, with no case left; the Lean facts are unfinished |

The published bracket before this work was 1111/200 ≤ s(26) ≤ U.

## The argument in seven steps

Each step names the document that states it and the Lean theorem that proves it. Lean names are in the namespace `Sq26` of the Lean project in `lean/`.

1. **The problem.** `Packs n L` says that n closed unit squares, each with a centre and an angle, lie in the board [0, L]² and have pairwise disjoint open interiors. File `lean/Sq26Lean/Defs.lean` (66 lines). The final statements are `packs_26_iff : ∀ L, Packs 26 L ↔ U ≤ L` and `s26 : sInf {L | Packs 26 L} = U` in `lean/Final/S26.lean`.
2. **The known packing.** `packs_26_U : Packs 26 U`, an explicit packing.
3. **The mark property.** Thirty marks on the board of side L0 = 28107/5000 are such that every unit square in the board has a mark at distance at most ρ = 99999/200000 from its centre, where distance is the larger of the two coordinates in the square's own frame. Document: `docs/SPEC.md`, Sections 1 and 7. Lean: `cp_master_L0`, proved by 40 kernel computations.
4. **Cases.** In a packing each square owns the mark nearest to its centre. Because ρ < 1/2, that mark is an interior point of the square, so no two squares own the same mark and four marks are unowned. A case is the set of the four unowned marks up to the half turn of the board, which is the only board symmetry that preserves the marks. There are 13,755 cases. A packing in a smaller concentric board has the same case after translation. Document: `docs/SPEC.md`, Sections 1 and 8. Lean: `lean/Sq26Lean/Framework/`.
5. **Exclusion.** For 13,704 cases a certificate proves that no packing of the case exists on the board of side L0, hence on no smaller concentric board. A certificate is a proof tree whose steps are specified in `docs/SPEC.md`, Sections 2 to 4 and 9. Lean: `checkCert_sound` proves that acceptance by the Lean checker implies the case is excluded.
6. **The side argument.** For the other 51 cases, every packing of the case in a board of side L ≤ L0 has L ≥ U. This rests on a lemma about 15 named squares (`docs/LEMMA.md`; Lean `core_lemma`) and on trees whose leaves either exclude a region or verify the hypotheses of the lemma on a region (`docs/LEAF_SPEC.md`, `docs/PIECES_SPEC.md`; Lean `treeCheck_sound` and `SideGE.of_pieces`, and on the route that the final file uses, `treeCheck_sound_tileFam`, `classTreesOK2_sound` and `classTreesFastOK_sound`).
7. **Assembly.** Steps 2 to 6 give `Packs 26 L ↔ U ≤ L`. Lean: `packs_26_iff_of_facts`.

## Two lines of support

The claims rest on two lines of support that share the certificates but not the checking programs.

The first line is exact checking outside Lean. An engine in floating point finds each certificate; nothing rests on the engine. The independent checker `e1check` (and `e1check2` for trees) was written from `docs/SPEC.md` and `docs/LEAF_SPEC.md` without reading the first checker's source; its author's account of what was read is in `independent_check/RESULTS.md`. The leaves of the side argument were verified by two programs, `endgame/leafcheck.py` and `endgame/review/d2_chk.py`. The second was written by the agent that reviewed the lemma, in its second task, the review of the leaves.

Two limits of this line should be clear from the start. First, there is one sound tree checker, `e1check2`. The re-check of the last cases ran the same binary on the same certificate bytes as the agent that produced them, so for tree certificates the re-check is a second execution and not a second program; only its cover computation and its leaf run are independent. Second, the pattern and the statement assigned to each tree come from the agent that produced it, and the leaf verifiers use that assignment unchanged.

The second line is Lean. All mathematical steps are proved on the three standard axioms `propext`, `Classical.choice` and `Quot.sound`. What remains is one fact per case of the form "the Lean checker accepts this certificate text", proved by `native_decide`, which adds the Lean compiler to the trusted base. At 14:50, 2,435 of 13,704 exclusion facts were compiled and none had failed; no tree fact was compiled.

## Where I would attack first

The list is ordered by how much damage an error would do relative to how little the point has been examined.

1. **The definitions.** If `lean/Sq26Lean/Defs.lean` does not state the intended problem, everything after it is beside the point. Check closedness of the squares, the meaning of disjoint interiors (`openSquare_eq_interior` is proved in `lean/Sq26Lean/Framework/Basic.lean`), the free angle, and that `sInf` is attained.
2. **The hypotheses of the final theorem.** `lean/Final/S26.lean` carried three hypotheses at filing, which listed the cases without a compiled fact. Since 27 November 2026 every fact is compiled and the file is generated with no hypothesis, so the three lists are empty; the check below applies to the version at filing and, for the current version, to the cover test inside the file. Check that the lists `exRemaining`, `treeRemaining` and `openClasses` together with the compiled facts cover all 13,755 cases, and that no hypothesis is stronger than a checker run.
3. **The pieces of the side argument.** A statement of a case is often proved in pieces, each restricted to a range of angle intervals by header lines, sometimes on two different angle grids. The rule is specified in `docs/PIECES_SPEC.md`, written by its author on 26 November after the last case closed; that file lists its own doubts, marked "Not sure". Six of the 51 cases rest on this rule: (10,13,14,16), (10,13,16,19), (13,14,15,16), (7,10,16,19), (5,13,14,22) and (7,15,16,19). The rule and its proofs have been read by no second party. Two programs by different authors computed every cover (the author's enumeration of signatures and the independent re-check's exact comparison of angle intervals), and the Lean theorems `SideGE.of_pieces` and `classTreesOK2_sound` formalise it; the Lean facts for these six cases were not yet compiled at 16:00. The hardest instances are the last two cases, which mix the base grid of 270 intervals with banded grids of 522 and 526. The base grid is not exactly uniform in angle: its breakpoints are fractions of t with denominator 2^20, and its intervals are between 0.3329 and 0.3343 degrees wide, so any check must use the recorded breakpoints.
4. **Rule 4 of the exclusion certificates.** The overlap rule removes a piece of one square's polygon when the square would overlap another square in every remaining pose. Its soundness needs the invariant in the union form of `docs/SPEC.md`, Section 9; the earlier wording was wrong at interval endpoints and was repaired after the independent audit.
5. **The patterns.** In the side argument a pattern maps the 15 roles of the lemma to marks, after a board symmetry. Check that the eight statements of a pattern give the hypotheses of the lemma (`EightStatements.patternClosed`) and that several patterns for one case cover the case.
6. **The lemma.** `docs/LEMMA.md` is a hand proof; `core_lemma` is its Lean proof. The lemma is false for 15 squares alone at distance 0.098 from the known family, so its hypotheses matter; check that the Lean hypotheses `CoreInBoard`, `CoreDisjoint` and `CoreHyp` are what the leaves verify.
7. **The cover of the cases.** Recount the 27,405 sets and 13,755 orbits from the mark coordinates, and check for every record that the set of marks the certificate used is disjoint from the unowned set.
8. **`native_decide` and the unverified parser.** The parser of certificate text is not verified; the argument is that the fact only asserts that some certificate passes. Check that this is so in `classOKStr`.

## Known defects and corrections

- The first checker, `checker_fast`, accepts a false certificate after a split step because of a cache. The file `tests/certificates/splitset/memo_split.cert` in the test set is such a certificate: `checker_fast` accepts it, and `exclusion/checker.py`, `e1check` and the Lean checker reject it at step 58. `checker_fast` is sound on certificates without a split. It is not a checker of record for certificates with a split. All 882 certificates with a split on the three lower boards were accepted by `e1check`.
- The invariant of `docs/SPEC.md`, Section 4, was wrong at interval endpoints; Section 9 replaces it.
- An early list of special cases used a different order of the marks. All files now number the marks by increasing (y, x); `docs/SPEC.md`, Section 8, gives the map to the older order.
- The body of `docs/SPEC.md` (Sections 3 and 5) still names `checker_fast` as the checker of every case, and `docs/LEAF_SPEC.md` says that no program checks the cover of pieces. Both statements are superseded; each file now ends with an addendum by the coordinator that says so.
- The reports of the independent checker say that `e1check2` differs from `e1check` in seven places, while the script that derives it, `mk_e1check2.py`, has eleven replacement calls. I have not resolved this difference; a reviewer should compare the two sources directly.
- The certificates are not stored, because one board takes about 50 GB. Each is regenerated by the engine and compared by SHA-256 with the recorded hash before it is checked. Soundness does not depend on this: any accepted certificate proves its case. Reproducibility does. (11 December 2026) The trees of agent h1 are the exception, because they are checked as stored files: the 177 files that the side argument uses are assets of the release `h1-trees-2026-12-11`, and the problem files and drivers that the trees of f1 and f2 need to regenerate are in `endgame/`, `trees_f2/` and `open_case/` (`docs/REPLAY.md`). (12 December 2026) 13 of the 177 files of h1 were regenerated from a fresh clone with their stored SHA-256; `open_case/h1_options.csv` gives the options of all 177 and `open_case/REGENERATE_H1.md` the procedure.

## Answers received on the doubts of `docs/PIECES_SPEC.md`

The author of `docs/PIECES_SPEC.md` marked three points about the Lean side as "Not sure". The agent that wrote the Lean leaf and tree checker answered them at 16:43 on 26 November. I have not verified the answers myself.

- `InBin` is the closed cone: `Sq26Lean\Checker\Defs.lean`, lines 37 to 40.
- `LeafStmt1`, `LeafStmt2W` and `LeafStmt2E` (`LeafInterface.lean`, lines 91, 98 and 107) agree with `docs/LEAF_SPEC.md`, Section 3. This was established by reading them line by line; no machine check of the agreement exists. The Lean chain does not need the agreement, because the Lean theorems are stated in terms of the Lean definitions; the chain of exact checkers outside Lean does.
- The marks of every certificate header are compared with `masterBoard` inside each shape fact (`SqCheck\Boards.lean`, lines 38 and 60).
- The margin `mu` of the group-2 trees is 1/10000 for every tree and enters only the leaf test.

## What a reviewer can check, and at what cost

| check | needs | cost |
|---|---|---|
| read the definitions and the final statements, print the axioms | `lean/Sq26Lean/Defs.lean`, `lean/Final/S26.lean` | minutes |
| audit the rules for soundness; try to write a false certificate that the rules accept | `docs/SPEC.md` | hours of reading |
| audit the lemma and the leaf format | `docs/LEMMA.md`, `docs/LEAF_SPEC.md` | hours of reading |
| write a checker from the specification alone and run it on the test set with expected verdicts | `docs/SPEC.md`, test set | a checker of a few hundred lines; seconds per file |
| recount cases and cover from the records | mark file, record tables | seconds |
| replay a random sample of cases end to end | engine, a checker, records | a sweep case takes about 2 minutes of one core at the median; a fine-grid case up to an hour |
| replay a whole board | the same | (11 December 2026) about 82 hours of summed wall time for the board of side L0 by the re-check's records; 15, 15 and 39 hours of summed wall time for the independent pipeline on the boards of side 1113/200, 279/50 and 28/5 with one record per case (`docs/REPLAY.md`; labelled CPU-hours here until 12 December 2026, although the records time single processes by the wall clock); 8.7 CPU-hours for the independent pipeline on board 1113/200, measured by the tracker's re-review of 11 December 2026; the figure of 600 to 1,500 given here before is the cost of the production runs |
| build the Lean project from scratch | Lean 4.36.0, Mathlib v4.36.0 | 49 minutes measured on 2 threads, without the facts |
| search for a packing below U, in the open case or anywhere | nothing of ours | open-ended |

A sample replay supports the records but does not establish a board. Only a complete replay or the complete set of Lean facts does.

## What is not done

- The last two cases, (5,13,14,22) and (7,15,16,19), were closed and re-checked within about three hours on 26 November. They have had less scrutiny than any other part.
- Of the 13,704 exclusion certificates of record of the board of side L0, 408 contain a split step, with 893 splits in all. (11 December 2026: this line said 404, the count of the status table `data/cases_28107_5000_status.csv`, which for 16 cases describes another certificate than the case table; four of those cases have a split only in the certificate of record.) They rested on the independent checker alone until their Lean facts compiled, because the first checker is unsound after a split. The same holds for almost all tree certificates. The 631 trees of the 51 cases of the side argument have 3,102 containment leaves.
- The Lean facts are incomplete: 3,009 of 13,704 exclusion facts and 1 of 51 tree facts at 15:51. The last exclusion fact is expected at about 08:00 on 27 November.
- The build from scratch was measured on the sources of 13:07 and has not been repeated with the files added since.
- The searches for a better packing are heuristic. They found nothing below U, and they do not prove that none exists.
- No human has checked any proof in detail. The owner has read the argument in outline (the manuscript in `paper/`).

## File map

| item | repository location |
|---|---|
| specification of exclusion certificates | `docs/SPEC.md` |
| lemma on 15 squares | `docs/LEMMA.md` |
| tree and leaf format | `docs/LEAF_SPEC.md` |
| pieces, patterns and banded grids | `docs/PIECES_SPEC.md` |
| final table of the 13,755 cases | `recheck/L0_classes.csv`, counted by `recheck/count_L0_final.py` |
| first checker, reference checker, engine | `exclusion/` |
| independent checker and its audit notes | `independent_check/` |
| independent re-check and counts | `recheck/` |
| reviews of the lemma and of the leaves | `lemma/review/`, `endgame/review/` |
| last cases | `open_case/` |
| Lean project | `lean/` (`lean/LEAN_README.md`) |
| test certificates with expected verdicts | `tests/certificates/splitset/` |
| report of the day | `docs/REPORT_2026-11-26.md` |
| mark coordinates of the four boards | `data/boards.json` |
| cases of each board with hashes and verdicts | `data/cases_<board>.csv` |
| certificate of the Lean fact of each excluded case (11 December 2026) | `data/lean_certificates_28107_5000.csv` |
| problem files of the trees | `endgame/specs/`, `trees_f2/specs/`, `open_case/specs/` |
| stored trees of agent h1 | assets of the release `h1-trees-2026-12-11`; digests in `records/h1_tree_certificates_SHA256SUMS.txt` |
| leaf-domain files of agent f1 | `records/f1_leaf_domains.zip` |
| build log of `Final/S26.lean` and build receipt | `lean/verification/` (27 November 2026); `records/recorded_build_2026-12-12/` (second build of all facts and the final file, December 2026) |
| rebuild of exclusion facts | `scripts/rebuild_lean_facts.py` |
| packed per-case records of every checker | `records/` |
| test certificates, mutants, hashes and expected verdicts | `tests/certificates/TABLE.md` |

## What is outside the repository

The compiled Lean facts are not in the repository: they take about 92 GB. `lean/verification/` holds the log of the build of `Final/S26.lean` with the output of `#print axioms s26` and a build receipt, `records/recorded_build_2026-12-12/` records a second build of all facts from a fresh clone, with the final file compiled on a second machine, and `scripts/rebuild_lean_facts.py` rebuilds exclusion facts from regenerated certificates (`docs/LEAN_FACTS.md`). The exclusion certificates are regenerated by the replay commands of `docs/REPLAY.md`, and the stored trees of agent h1 are assets of the release `h1-trees-2026-12-11`. A reviewer should work in a folder of its own.

## Plain data for recounting

The mark coordinates, the side and the distance bound of each of the four boards are in `data/boards.json`. The cases of each board, one row per set of four unowned marks with the hash of its certificate and the verdicts of the checkers, are in `data/cases_<board>.csv`; `data/cases_28107_5000_status.csv` gives the state of every case of the board of side 28107/5000 at the time of the refresh. These files allow the count of 27,405 sets and 13,755 cases, and the cover, to be recomputed without any program of the project; `data/recount.py` is a short program that does so with the Python standard library only. The test certificates with their hashes and expected verdicts are listed in `tests/certificates/TABLE.md`.
