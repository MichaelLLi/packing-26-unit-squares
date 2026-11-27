# Independence record of the checkers

This record states, for each program that decides a certificate, who wrote it, what its author read, what it shares with the other programs, and whether it was written clean-room. Each statement is taken from the author's own notes, which are named. The labels are those of the tracker: `same-implementation`, `shared-components` and `independent-implementation`.

## Who wrote the programs

All programs, proofs, audits and reviews in this repository were written by Claude models (Anthropic) working as agents under the direction of the repository's owner. The agents had separate working folders and separate instructions, and the independence rules below were rules of those instructions. Nevertheless, every author belongs to one model family, so the diversity of authorship is low: a misreading of the specification that is natural for this family could be shared by all checkers. No human has checked any program, proof or audit in detail; the owner has read the argument of the proof in outline. The only outside review is that of a model of another family (`REVIEW_ASTRA.md`).

## First checker and reference checker (`exclusion/`)

The engine, `checker_fast.cpp` and the reference checker `checker.py` were written by the same agent (c1), which also wrote `docs/SPEC.md` (`exclusion/README.md`, `docs/SPEC.md` line 3). The two checkers are therefore `same-implementation` with respect to each other and to the specification.

`checker_fast` has a known defect. After a split step, a cache of runs of static cuts (the map `staticMemo` and the flag `fresh` in `exclusion/checker_fast.cpp`, lines 315 to 333) can return a stored polygon without verification, so the checker accepts a false certificate. The file `tests/certificates/splitset/memo_split.cert` is such a certificate; `checker_fast` accepts it and `checker.py`, `e1check` and the Lean checker reject it (`tests/certificates/splitset/EXPECTED.txt`, Part 3; the description is in `lean/checker_author_NOTES.md`, lines 13 to 17). `checker_fast` is sound on certificates without a split, by the coordinator's analysis of the defect (`recheck/RESULTS.md`, Limitations). It is not a checker of record for any certificate with a split. `docs/SPEC.md`, as copied, still names `checker_fast` as the checker used for every class and does not mention the defect.

## Independent checker `e1check` and its successor `e1check2` (`independent_check/`)

The independent checker was written by a separate agent (e1) from the specification alone. Its author states that it did not open `checker.py`, `checker_fast.cpp`, `coverage.py` or `xcheck.py` (`independent_check/RESULTS.md`, line 19), and the source header reads "Written from SPEC.md and my own derivations only" (`independent_check/e1check.cpp`, line 3). The author ran `checker_fast` as a black box for comparison only after its own checker was complete, and did not change its checker afterwards (`independent_check/RESULTS.md`, line 225). The same agent wrote its own mark-property verifier (`independent_check/cp/`, by a forked instance of e1, reviewed line by line) and its own cover check (`independent_check/cover.py`) (`independent_check/RESULTS.md`, lines 29 and 33).

The independent checker shares three things with the first pipeline. First, the specification `docs/SPEC.md`. Second, the engine, which regenerates each certificate; the engine is used as a generator only, and a regenerated file counts only if its SHA-256 equals the recorded one. Third, the generator side of the re-check driver uses copies of c1's `sqlib.py` and engine (`independent_check/RESULTS.md`, line 249; `independent_check/e1_run.py`). No checking code is shared. Label: `independent-implementation` for the checking code, `shared-components` for the specification and the generator.

`e1check2` is produced from `e1check.cpp` by literal replacements in `independent_check/mk_e1check2.py`. It adds the header lines `RHALF` and `RBINS` and the containment leaf `H` of `docs/LEAF_SPEC.md`, Section 5, active only with the option `--leaf`. It does not verify containment leaves itself; a leaf verifier is needed for that (`independent_check/RESULTS.md`, lines 134 to 140). For the trees, its author read the drivers of agent f1 (`certify.py`, `run_rounds.py`, `run_hyp.py`) but not `checker_f1.cpp` or `leafcheck.py` (`independent_check/RESULTS.md`, line 140). The files disagree on the number of replacements: `independent_check/RESULTS.md` (line 138) and `recheck/RESULTS.md` say seven, while `mk_e1check2.py` contains eleven calls of its replacement function.

## Lean checker (`lean/SqCheck/`)

The Lean checker was written by agent L3b. Its task was to implement the checking rules of `docs/SPEC.md`, Sections 1 to 4 and 9, and `Ref.lean` is described as a direct transcription of the rules without a cache (`lean/checker_author_NOTES.md`, lines 7 and 57). The author also read the sources of the first checker: the notes cite lines of `checker_fast.cpp`, compare with `checker.py`, and refer to the source header of `e1check` (`lean/checker_author_NOTES.md`, lines 15, 25, 105 and 257). Some design points were requested by the coordinating Lean agent L3 (`lean/checker_author_NOTES.md`, line 103). Thus the Lean checker is not clean-room, and no file claims that it is.

The Lean checker shares no code with `exclusion/` or `independent_check/`. Its files `SqCheck/Core.lean`, `Ref.lean` and `Fast.lean` contain no C code; the only C file of its workspace is a 60-line allocator of GMP limbs without arithmetic (`lean/checker_author_NOTES.md`, lines 56 to 66 and 245). Its soundness, `checkCert_sound` and `checkCertFast_sound`, is proved in Lean by a different agent (L1) (`lean/LEAN_README.md`). Label: `independent-implementation` for the code, written with knowledge of the other checkers' sources.

## Tree checker and leaf verifiers (side argument)

The trees of the side argument were produced and first checked by agent f1 with `endgame/checker_f1.cpp`, which shares the cache defect of `checker_fast` (`recheck/RESULTS.md`, question and answer). The checker of record for the trees is `e1check2`. The containment leaves are verified by `endgame/leafcheck.py` (agent f1) and by the leaf reviewer's program (`endgame/review/`, agent d2), whose report is `endgame/review/RESULTS.md`. The Lean tree checker (`lean/Sq26Lean/Tree/`, `SqClassTree.lean`) has proved soundness, but no tree fact is compiled.

## Review of the mathematics

The lemma on 15 squares was reviewed by a separate agent (d1, `lemma/review/RESULTS.md`), and is proved in Lean as `core_lemma`. The specification was audited by agent e1, whose three repairable defects of wording are repaired in `docs/SPEC.md`, Section 9 (`independent_check/AUDIT_NOTES.txt`). All of these reviewers are agents of the same model family as the authors.
