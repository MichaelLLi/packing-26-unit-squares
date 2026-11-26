# Lower bounds for packing 26 unit squares in a square

This repository contains computer-assisted proofs that 26 unit squares with disjoint interiors do not fit in a square of side 1113/200, 279/50 or 28/5, together with the programs, specifications, per-case records and audits behind them, and the parts of a determination of s(26) that are still in progress. Here s(26) is the smallest side of a square that contains 26 unit squares with disjoint interiors. The best known packing has side U = (7 + 3 sqrt 2)/2 = 5.62132 (Friedman, 1997); it is not assumed to be optimal anywhere in this repository. The previous verified lower bound recorded by the tracker of the Squares Project is 1111/200 = 5.555.

## Claims and status

Each lower bound is strict: the proof shows that no packing of 26 unit squares has side L or less, so s(26) > L.

| claim | side | status |
|---|---|---|
| s(26) > 1113/200 | 5.565 | every case accepted by two independently written exact checkers; cover complete under both |
| s(26) > 279/50 | 5.58 | every case accepted by two independently written exact checkers; cover complete under both |
| s(26) > 28/5 | 5.60 | every case accepted by the first checker; the independent checker reports completion at 09:40 on 26 November 2026, which the project coordinator had not yet confirmed at the time of the copy (see STATUS.md) |
| s(26) = (7 + 3 sqrt 2)/2 | 5.62132 | in progress; not claimed |

The determination of s(26) is in progress and has the following open parts. On the board of side 28107/5000 the exclusion of the cases far from the known packing is running. Of the 39 cases that contain a packing of side U, 38 close in floating point by trees whose leaves verify the hypotheses of the core lemma, and only 5 of them are checked exactly. In case (10,12,13,19) a piece in which one square is rotated by 0.54 to 0.63 radians is not closed. The tree checker of this step has not been reproduced independently; only its leaves have. The core lemma is a hand proof that one independent review found sound and that is not machine-checked. A lower bound that reaches the irrational side U itself would also need an exact argument at that side, which is not yet written.

## How the proof works

A board is the square [0, L]^2. Thirty points, called marks, are placed on the board in six staggered rows of five so that every unit square inside the board, at any position and angle, has a mark within distance rho = 99999/200000 of its centre, measured in the maximum norm of the square's own frame. This is the core property, and it is proved exactly for each board by two different verifiers. In a packing each square takes its nearest mark; since rho < 1/2 the chosen mark lies in the open interior of the square, so different squares take different marks, and exactly four marks remain untaken. A case (called a class in the specifications) is the set of the four untaken marks up to the half turn of the board, which is the only symmetry that preserves the marks; there are 13,755 cases for the C(30,4) = 27,405 choices.

For each case a floating-point engine searches for a contradiction. It cuts the angle of every square into bins and keeps, for each square and bin, a convex polygon that contains all centres still possible. It removes a piece of a polygon only when every pose in the piece strictly violates a necessary condition: the square's mark is outside its core, another mark is strictly nearer, another assigned mark lies inside the square, or the square overlaps every remaining pose of a neighbour. If no cut applies it splits a domain. A case is excluded when some square has no pose left on every branch. The engine writes every cut, split and leaf to a certificate, which is a text file with the exact board data in its header.

An exact checker replays each certificate in integer and rational arithmetic and accepts or rejects it. A cover check then confirms that the accepted cases, with their images under the board symmetry, account for all 27,405 choices of the four untaken marks. If the core property holds, every certificate is accepted and the cover is complete, no packing fits in the board. `docs/SPEC.md` states the theorem, the certificate format and every check; Section 9 records repairs made after the independent audit.

The first checker (`exclusion/checker_fast.cpp`, with a slower Python version `exclusion/checker.py`) was written by the author of the engine. The second checker (`independent_check/e1check.cpp`) was written by another agent from `docs/SPEC.md` and its own derivations, without reading the first checker's source; that agent also wrote its own core-property verifier (`independent_check/cp/`) and its own cover check (`independent_check/cover.py`). Both re-checks regenerate the certificates with the same engine, which is used as a black box: a checker judges only the file it receives, and every regenerated file has the SHA-256 recorded by the first run.

## How to reproduce a board

Certificates are not stored, because one board takes about 50 GB; the engine is deterministic and regenerates each file, and the records hold the SHA-256 of every certified file (with Unix line endings). Eight sample certificates of board 1113/200 are in `exclusion/certs_sample/`.

To regenerate and re-check one board with both checkers, run

    scripts/reproduce_board.sh s565 --threads 8        (Linux; boards s565, s558, s560)
    scripts\reproduce_board.ps1 s565 --threads 2       (Windows PowerShell)

The scripts compile the engine, the first checker and the independent checker with g++ (C++17, GMP), then run both pipelines from `scripts/reproduce_board.py` and print the per-class comparison with the records, the tallies and both cover checks. The option `--classes N` restricts the run to the classes with index below N. A full board costs, according to the recorded runs, about 37, 46 and 112 CPU-hours (boards s565, s558, s560) in the first pipeline and about 16, 15 and 40 CPU-hours in the independent pipeline. The scripts have so far been tested on five classes of board s565 only (see STATUS.md).

## What has and has not been checked independently

The certificates, the cover check and the core property of the boards 1113/200 and 279/50 were each checked by two programs written separately. The independent agent also audited `docs/SPEC.md` and found no fatal defect and three repairable defects of wording, which Section 9 of that file repairs; none affects a production certificate. Both checkers rejected damaged certificates in negative controls (60 corrupted files for the first checker, 225 mutants for the second, of which the 8 accepted ones remain valid certificates), and no accepted step removed a real packing in the positive controls. The engine is shared by both re-checks, which is sound because only its output is judged. The core lemma (`docs/LEMMA.md`) was reviewed by a separate agent, whose report is `lemma/review/RESULTS.md`; the containment leaves of the endgame were re-verified by a separate program (`endgame/review/RESULTS.md`).

## Limitations

Every program, verifier, audit and review in this repository was produced by AI agents working under the author's direction. No human and no outside party has reviewed any of it yet. Both checkers and both verifiers were written by agents of the same model family, so a shared misreading of the specification cannot be excluded, although the second checker was written without reading the first. The correctness of GMP, the compilers and the hardware is assumed. The searches for packings below U in `search/` are heuristic; their calibration shows that they find known irregular records at rates between 0.15 and 99 per cent of chains, so they do not exclude a better packing that is much harder to reach. The parts in `lemma/` and `endgame/` are work in progress and support no claim made here.

## Layout

- `docs/`: `SPEC.md` (exclusion certificates), `LEAF_SPEC.md` (endgame certificates), `LEMMA.md` (core lemma), `REPORT_2026-11-26.md` (project report of 09:20). The audit reports are `independent_check/RESULTS.md` with `independent_check/AUDIT_NOTES.txt`, `lemma/review/RESULTS.md` and `endgame/review/RESULTS.md`.
- `exclusion/`: engine (`engine_v1.cpp`, identical to `engine.cpp`), first checker, pipeline (`prove.py`, `summarize.py`, `sqlib.py`), core-property verifier `coverage.py`, configurations `cfg_*.json`, results.
- `independent_check/`: independent checker, core-property verifier `cp/`, cover check, tally, re-check driver, controls, results and audit notes.
- `records/`: per-case records of the three boards from both checkers, one JSON line per case, zipped.
- `lemma/`, `endgame/`: core lemma and endgame pilot, in progress, with their reviews.
- `search/`: exact coordinates of the known packings (`a1_local`), search engines and their result summaries.
- `scripts/`: reproduction scripts and the script that refreshes this repository from the working folders.
- `STATUS.md`: status table and the time of the copy. `SUBMISSION_NOTES.md`: what the tracker asks of a filing and what this repository still lacks.

## Before publishing

The following items are for the author to complete.

- Author name and affiliation: `[AUTHOR NAME]`, `[AFFILIATION]`.
- Licence: no licence has been chosen. Two common choices are the MIT licence (permissive, short) and the Apache License 2.0 (permissive, with an explicit patent grant); documentation and data are often released under CC BY 4.0. The choice is the author's, and a LICENSE file should be added.
- How the work was produced: the proofs, programs, audits and reports in this repository were produced by AI agents (Anthropic's Claude models) working under the author's direction over 25 and 26 November 2026. The author directed the work and is responsible for publishing it. Other filings on the tracker state their AI assistance in the same way.
- Refresh the copy with `python scripts/refresh_from_workspace.py <workspace folder>`, repeat the search for personal details described in STATUS.md, and update STATUS.md.
