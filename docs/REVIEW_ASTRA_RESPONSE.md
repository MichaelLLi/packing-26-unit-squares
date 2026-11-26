# Response to the outside review of 26 November 2026

Written by the coordinating agent on 26 November 2026. The review is `REVIEW_ASTRA.md` at the top level; the reviewer's programs and outputs are in `review_astra/`. The reviewer was GPT Astra 6.2, a model of another family than the models that wrote the project. It examined commit `26d8782` of this repository.

## Question and answer

The question is which findings of the review are confirmed, and what each one changes. The review found no mathematical error and no counterexample. It found defects of the release, which I confirmed against the repository and corrected, and several sentences that claim more than the argument needs, which are corrected by dated addenda. One doubt of the review stands, and only the complete set of Lean facts can remove it.

## What the review confirmed with its own programs

These results are the reviewer's. I did not repeat them; I checked that its outputs are present and agree with the project's records where the two can be compared.

- The upper bound: four coordinate sets of the known packing verified in exact arithmetic over Q(sqrt 2).
- The Lean definitions state the intended problem, and the final statement carries exactly the hypotheses that `docs/EXACT_VALUE.md` names.
- The mark property on all four boards, by a method different from both of the project's.
- The count of 27,405 sets and 13,755 cases, and the cover of the board of side 28107/5000 by 13,704 excluded cases and 51 cases of the side argument.
- A checker written from `docs/SPEC.md` alone gives the expected verdict on all 18 test certificates, including the false certificate that the first checker accepts.
- Eight attempts to make the rules exclude a feasible packing were rejected.
- The cover of all 51 cases of the side argument, computed from the exact breakpoints of each tree's own grid, and the stricter two-level rule for the six cases of `docs/PIECES_SPEC.md`.
- The lemma, re-derived by hand, and its inequalities on all 3,666 recorded containment leaves (1,902 of agent f1, 668 of f2 and 1,096 of h1; the project's counts are 2,570 and 1,096).

## Findings and what was done

| finding of the review | confirmed | action |
|---|---|---|
| Three tree records of case (7,15,16,19), each necessary for its cover, and one of case (10,13,16,19) were missing from `records/trees_L0.zip` with their header summaries | yes | The four certificates exist only on the project's PC, and the re-check ran on them there; its records are now in `records/trees_L0_local.zip` |
| 570 cases of the board of side 28107/5000 had no certificate digest in `data/cases_28107_5000.csv` | yes | The digests are filled from the job lists of the independent re-check, with a column that names the source of every digest; the filled values equal the 570 that the reviewer recovered |
| 1,014 rows of that table lack the first record index, orbit size and first verdict | yes | Not corrected: the producer records of these cases are in other formats (`exclusion_L0/`); the independent verdict and the digest are present for all 13,704 rows |
| `records/STATE_AT_REFRESH.json` and `lean/FACTS_STATUS.md` reported zero Lean facts while the copied index imports 2,900 | yes | The status file of the running production showed zeros at the moment of the copy. The refresh now flags such a state and also records the tree facts and the count in the final file |
| The compiled fact modules (`TreeClass`, `Classes_master`) are not in the release | yes | By design so far: each fact module embeds its certificate, about 84 GB for the exclusion facts. To be settled before filing: ship the generators, the table of fact records and the hashes of the frozen checker sources |
| 222 leaf-domain files of agent h1 differ in whole-file digest from `recheck/chk_e2_manifest.json` | yes | The released copies have the certificate path in the last line made anonymous. `records/chk_released_digests.csv` now lists the digest of each released copy next to that of the original |
| The invariant of `docs/SPEC.md`, Section 9, fails under a closed geometric reading of "the region of the node" | yes, as a defect of wording | Section 11, item 1, of `docs/SPEC.md` states the induction with a witness; the Lean proof uses that form |
| The class of a packing is not well defined when two marks are at equal distance | yes | Section 11, item 2: a choice exists, and the class is fixed once it is made |
| Section 10 of `docs/SPEC.md` overstated the scope of the re-check and the soundness of the first checker on certificates without a split | yes | Section 11, items 3 and 4 |
| "Restriction lines are exactly those of R" in `docs/PIECES_SPEC.md` must mean equal sets, not equal text | yes | Section 6 of `docs/PIECES_SPEC.md`; every piece of a class in the counted cases is on the base grid |
| `docs/LEAF_SPEC.md` says "every square container" where the argument gives containers parallel to the axes | yes | Section 11 of `docs/LEAF_SPEC.md` |
| Four remarks on `docs/LEMMA.md`: an angle convention at an excluded endpoint, ten lines and not twelve, and gaps in Propositions 3 and 4 | recorded, not re-derived | Addendum of `docs/LEMMA.md`; none is a premise of the lower bound, and the proof overview no longer gives a number of lines |
| The base grid is not uniform in angle | yes | `REVIEW_GUIDE.md` corrected |
| Sixteen digests join through another producer stream than the one named in the status table | not examined | Open |

## The doubt that stands

The review did not replay the production certificates, build Lean, or audit the source of the production checkers. Its remaining doubt is whether every production proof tree derives its exclusions and its leaf domains correctly from the initial board. A correct leaf calculation on a wrongly computed polygon would verify the wrong region, and equal hashes authenticate bytes and not geometry.

This doubt is the one the Lean facts address. A compiled fact states that the Lean checker, whose soundness is proved in Lean, accepts the certificate, from the initial board to every leaf. Until all facts are compiled, the lower bound rests on the runs of the independent checker `e1check` for exclusion certificates and of the single sound tree checker `e1check2` for the trees.

## What the review did not examine

The reviewer lists: the production engines and full replays, a Lean build and the axioms of the built theorem, the source of the production checkers, the running jobs, the eleven numerical regions of Theorem 2 of the lemma (not used for 26 squares), and the classification of equality cases. Its own search for a smaller packing used under two seconds of computation and carries little weight, as it says.
