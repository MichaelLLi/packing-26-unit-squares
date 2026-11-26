# Draft of the result-registration issue

This is a draft of the eight sections of the tracker's result-registration template (`SUBMISSION_NOTES.md`, Section 4). Fields marked `[OWNER TO FILL]` are for the owner. Counts that are still moving refer to `records/STATE_AT_REFRESH.json` at the time of the refresh. Nothing has been filed.

## 1. Credit

Name: `[OWNER TO FILL]`. Affiliation or link (optional): `[OWNER TO FILL]`.

## 2. Claim and what the record currently holds

The release makes three lower-bound claims for n = 26, each proved in strict form:

- `s(26) >= 1113/200` (proved: s(26) > 1113/200),
- `s(26) >= 279/50` (proved: s(26) > 279/50),
- `s(26) >= 28/5` (proved: s(26) > 28/5).

The case page for n = 26 records the lower bound 1111/200 = 5.555 (T-233) and the upper bound (7 + 3 sqrt(2))/2 from Friedman's packing. The exact value `s(26) = (7 + 3 sqrt(2))/2` is in progress and is not claimed; `claims.yaml` lists what is missing.

## 3. Certificate, location and revision

A certificate is one text file per case, in the format of `docs/SPEC.md`, for each of the 13,755 cases of a board; the 27,405 sets of four unowned marks reduce to these cases under the half turn of the board. The certificates are regenerated deterministically by the engine (`exclusion/engine_v1.cpp`) and compared by SHA-256 with the records; they are not shipped, because one board takes about 50 GB. Repository: `[OWNER TO FILL: public location]`, revision `[OWNER TO FILL: full commit id]`. Hashes per case: `data/cases_<board>.csv`; packed records: `records/`; their digests: `records/STATE_AT_REFRESH.json`.

## 4. Checkers that accepted it

- `e1check` (`independent_check/e1check.cpp`), exact integer arithmetic with GMP and no floating point. It accepted 13,755 of 13,755 cases on each of the three boards, each with the recorded hash, and its own cover check reports all 27,405 sets covered. Command per board: `scripts/reproduce_board.sh s565|s558|s560 --threads 8`. Cost from the records: 28.0, 29.7 and 69.6 CPU-hours (including repeated runs).
- `checker_fast` (`exclusion/checker_fast.cpp`), exact arithmetic, accepted every case; it counts only for the 13,749, 13,736 and 12,898 certificates without a split, because a cache makes it accept a false certificate after a split step.
- The Lean checker `sqcheck` (`lean/SqCheck/`), with soundness proved in Lean, accepted 147 of the 882 certificates with a split at 14:37 on 26 November (partial run).
- Negative controls: `tests/negative_control.py`; measured output in `tests/negative_control_output.txt`.

## 5. What the checkers share

`e1check` was written from the specification without reading the first checker's source; the Lean checker was written from the specification by an author who had read the other checkers' sources; they share no code. All re-checks use the same engine as a generator and the same specification. The point test (mark property) was verified by two separate programs and in Lean. The symmetry reduction (half turn) is shared. All programs were written by Claude models. Details: `docs/INDEPENDENCE.md`.

## 6. Not done

- No human and no outside party has reviewed any program, proof or audit.
- The Lean checker has not run on every certificate with a split; 735 of 882 rested on `e1check` alone at 14:37.
- The exact value is not complete: case (7,15,16,19) is open, the independent re-check of the board of side 28107/5000 is unfinished, and the Lean facts are incomplete.
- The searches for a packing below (7 + 3 sqrt(2))/2 are heuristic.
- No paper has been written.
- `[OWNER TO FILL: anything else]`

## 7. Lineage and credit

The method builds on the angle-net and fine-net lower bounds registered on the tracker (Hosono's certificate for 1111/200, T-233) and on Friedman's packing of 1997 for the upper bound. `[OWNER TO FILL: further lineage]`.

## 8. AI assistance

Draft for the owner to edit: "The proofs, programs, audits, reviews and reports in this release were produced by Claude models (Anthropic) operating as agents under my direction on 25 and 26 November 2026. I directed the work and am responsible for publishing it. No other person has reviewed it." `[OWNER TO FILL: final wording]`.

Licence: `[OWNER TO FILL]` (see `LICENSE`).
