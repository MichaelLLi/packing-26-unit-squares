# Packing 26 unit squares in the smallest square

The claims of this repository were filed with the tracker of the Squares Project on 26 November 2026 as [jlevy/squares#1114](https://github.com/jlevy/squares/issues/1114), pinned at commit `62c2534d67872d16757482f12a92a4a87c42ed75` (tag `claim-2026-11-26`). The text as filed is [`docs/ISSUE_FINAL.md`](docs/ISSUE_FINAL.md). Later commits add evidence, mainly compiled Lean facts.

A reviewer should start with [`REVIEW_GUIDE.md`](REVIEW_GUIDE.md), which states what is claimed, what each claim rests on, where to attack first and what each check costs. A reader's account of the proof is [`docs/PROOF_OVERVIEW.md`](docs/PROOF_OVERVIEW.md).

This repository contains computer-assisted proofs that 26 unit squares with disjoint interiors do not fit in a square of side 1113/200, 279/50 or 28/5, together with the programs, specifications, per-case records, reviews and Lean sources behind them, and a determination of s(26) = (7 + 3 sqrt 2)/2 that is complete at the level of the exact checkers and whose Lean facts are still compiling. Here s(26) is the smallest side of a square that contains 26 unit squares with disjoint interiors. The best known packing has side U = (7 + 3 sqrt 2)/2 = 5.62132 (Friedman, 1997). The lower bound recorded by the tracker of the Squares Project is 1111/200 = 5.555.

## Claims and status

Each lower bound is strict: the proof shows that no packing of 26 unit squares has side L or less, so s(26) > L; the tracker records it as `s(26) >= L`. The claims in checkable form, with their checkers of record, records and what is missing, are in [`claims.yaml`](claims.yaml).

| claim | side | status |
|---|---|---|
| s(26) > 1113/200 | 5.565 | complete: 13,755 of 13,755 cases accepted by the independent checker with the recorded hash; cover of the 27,405 sets complete |
| s(26) > 279/50 | 5.58 | complete, as above |
| s(26) > 28/5 | 5.60 | complete, as above |
| s(26) = (7 + 3 sqrt 2)/2 | 5.62132 | all 13,755 cases of the board of side 28107/5000 closed by exact checkers, independent re-check complete on 26 November at 15:58; all 13,755 per-case Lean facts compiled on 27 November 2026, so `lean/Final/S26.lean` proves the value with no hypothesis left (`STATUS.md`; the facts use `native_decide`); reviewed by a model of another family; read in outline by the owner; reviewed by no independent human |

The counts at the last refresh are in `records/STATE_AT_REFRESH.json`; the state at the time of the report is in `docs/REPORT_2026-11-26.md` (report of 16:00).

## How the proof works

A board is the square [0, L]^2. Thirty marks are placed on the board so that every unit square inside the board has a mark within distance rho = 99999/200000 of its centre, measured in the maximum norm of the square's own frame. In a packing each square owns its nearest mark; since rho < 1/2 no two squares own the same mark, and four marks are unowned. A case is the set of the four unowned marks up to the half turn of the board; there are 13,755 cases for the 27,405 sets. The exclusion argument proves that a case contains no packing, by a certificate that an exact checker replays. The side argument proves, for cases that contain packings near the known one, that every packing has side at least U. `docs/PROOF_OVERVIEW.md` explains both; `docs/SPEC.md`, `docs/LEAF_SPEC.md` and `docs/LEMMA.md` specify them; `docs/EXACT_VALUE.md` explains how the irrational side U is reached and which Lean hypotheses remain.

## Checkers

The checker of record for exclusion certificates is the independent checker `independent_check/e1check.cpp`, written from the specification without reading the first checker's source; for trees of the side argument it is `independent_check/e1check2.cpp` together with the leaf verifiers. The Lean checker (`lean/SqCheck/`) has a proof of soundness in Lean and is the second checker of record where it has run.

The first checker `exclusion/checker_fast.cpp` has a known defect: after a split step a cache lets it accept a false certificate (`tests/certificates/splitset/memo_split.cert` is one). It is sound on certificates without a split and is not counted as a checker of record for any certificate with a split. The reference checker `exclusion/checker.py` has no such cache but is too slow for production. `docs/INDEPENDENCE.md` records who wrote each checker, what its author read and what the checkers share.

## How to reproduce

Certificates are not stored, because one board takes about 50 GB; the engine is deterministic, and the records hold the SHA-256 of every certificate (Unix line endings). `docs/REPLAY.md` gives one command per claim and its cost. Quick checks without a build:

    python data/recount.py                     # recount sets, cases and the cover from plain data
    python tests/negative_control.py --e1check <e1check binary> --sqcheck <built sqcheck binary>   # checkers of record refuse mutants
    python tests/private_strings.py            # no private strings in the tree or history

The measured output of the negative-control test is `tests/negative_control_output.txt`.

## Layout

- `REVIEW_GUIDE.md`, `claims.yaml`, `RELEASE_CHECKLIST.md`, `STATUS.md`, `SUBMISSION_NOTES.md`, `LICENSE` (MIT, for everything in the repository except the manuscript in `paper/`).
- `paper/`: the manuscript "The smallest square containing 26 unit squares" (`s26.pdf`) and its LaTeX sources.
- `docs/`: specifications (`SPEC.md`, `LEAF_SPEC.md`, `LEMMA.md`), `REPORT_2026-11-26.md`, `PROOF_OVERVIEW.md`, `EXACT_VALUE.md`, `PREMISES.md`, `INDEPENDENCE.md`, `REPLAY.md`, `ISSUE_FINAL.md`, `FILING_CHECKLIST.md`.
- `data/`: mark coordinates of the four boards, one table of cases per board, `recount.py`.
- `exclusion/`: engine, first and reference checkers, pipeline, mark-property verifier, configurations, results (agent c1).
- `exclusion_L0/`: producers of exclusion certificates on the board of side 28107/5000 (agents c4 and c5).
- `independent_check/`: independent checkers `e1check` and `e1check2`, mark-property verifier, cover check, controls, audit notes (agent e1).
- `recheck/`: independent re-check of all boards after the defect of the first checker, with the count tables (agent e2).
- `endgame/`, `trees_f2/`, `open_case/`: trees of the side argument (agents f1, f2, h1), with the review of the leaves in `endgame/review/`.
- `lemma/`: the lemma on 15 squares and its review in `lemma/review/`.
- `lean/`: Lean sources, lakefile, toolchain file and manifest (no `.lake`, no compiled facts), with the notes of the Lean checker's author and the status of the fact production.
- `records/`: packed per-case records of every checker on the four boards and the tree records, with their digests in `STATE_AT_REFRESH.json`.
- `tests/`: test certificates with expected verdicts (`tests/certificates/TABLE.md`), negative-control test and its output, private-string test.
- `search/`: exact coordinates of the known packings and the searches for better ones.
- `scripts/`: reproduction scripts and `refresh_from_workspace.py`, which repeats the copy and scrub in one command.

## Credit and licences

Credit: Michael Lingzhi Li, Harvard Business School. The work was carried out by Claude models (Anthropic) working as agents under his direction; the AI-assistance statement is `docs/AI_ASSISTANCE.md`.

Everything in this repository except the manuscript in `paper/` is licensed under the MIT licence (`LICENSE`): the programs, the Lean sources, the documents, the records, the data tables and the test certificates. The manuscript remains under the author's copyright, with all rights reserved (`paper/README.md`). The report and the programs of the outside reviewer in `REVIEW_ASTRA.md` and `review_astra/` are published with the owner's agreement under the same licence.

## Limitations

Every program, verifier, audit and review in this repository was produced by Claude models (Anthropic) working as agents under the owner's direction. The owner has read the argument of the proof as presented in the manuscript (`paper/s26.pdf`) and judged its outline sound; this reading is not a detailed verification. No human has checked the programs, the certificates or the Lean development, and no human independent of the project has reviewed any of it. A model of another family, GPT-6.2 Astra, reviewed the release on 26 November (`REVIEW_ASTRA.md`) without replaying the production runs. All authors belong to one model family, so a shared misreading of the specification cannot be excluded. The correctness of GMP, the compilers and the hardware is assumed, and the compiled Lean facts trust the Lean compiler through `native_decide`. The searches for packings below U are heuristic.
