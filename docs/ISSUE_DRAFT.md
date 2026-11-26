# Draft of the result-registration issue

This is a draft of the eight sections of the tracker's result-registration template (`SUBMISSION_NOTES.md`, Section 4). It is written for the state in which the owner plans to file: every case of the board of side 28107/5000 closed by exact checkers, the independent re-check of that board complete, and the Lean facts still compiling. The first two conditions were met on 26 November 2026 at 15:58 (`docs/REPORT_2026-11-26.md`, `recheck/L0_tally.json`); the Lean facts are still compiling. Square brackets mark numbers and sentences to be confirmed at filing; `[OWNER TO FILL]` marks what only the owner can supply. Nothing has been filed.

## 1. Credit

Michael Lingzhi Li, Harvard Business School.

## 2. Claim and what the record currently holds

The release makes four claims for n = 26:

- `s(26) >= 1113/200`, proved in strict form (s(26) > 1113/200),
- `s(26) >= 279/50`, proved in strict form,
- `s(26) >= 28/5`, proved in strict form,
- `s(26) = (7 + 3 sqrt(2))/2`, the lower half by the exclusion argument and the side argument on the board of side 28107/5000, the upper half by Friedman's packing.

The case page for n = 26 records the lower bound 1111/200 = 5.555 (T-233) and the upper bound (7 + 3 sqrt(2))/2 from Friedman's packing, verified exactly over Q(sqrt 2).

## 3. Certificate, location and revision

An exclusion certificate is one text file per case, in the format of `docs/SPEC.md`; a tree of the side argument is a file in the format of `docs/LEAF_SPEC.md`. Each board has 13,755 cases, the orbits of the 27,405 sets of four unowned marks under the half turn of the board. The exclusion certificates are regenerated deterministically by the engine and compared by SHA-256 with the records; they are not shipped, because one board takes about 50 GB. Repository: `[OWNER TO FILL: public location]`, revision `[OWNER TO FILL: full commit id]`. Hashes per case: `data/cases_<board>.csv`; packed records: `records/`; their digests: `records/STATE_AT_REFRESH.json`.

## 4. Checkers that accepted it

- `e1check` (`independent_check/e1check.cpp`), exact integer arithmetic with GMP and no floating point. On each of the boards 1113/200, 279/50 and 28/5 it accepted 13,755 of 13,755 cases with the recorded hash, and its own cover check reports all 27,405 sets covered. Command per board: `scripts/reproduce_board.sh s565|s558|s560 --threads 8`. Cost from the records: 28.0, 29.7 and 69.6 CPU-hours (including repeated runs). On the board of side 28107/5000 it accepted 13,704 exclusion certificates with the recorded hash (`recheck/L0_tally.json`).
- `e1check2` (`independent_check/e1check2.cpp`) with the leaf verifiers `endgame/leafcheck.py` and `endgame/review/d2_chk.py` accepted every tree of the 51 cases of the side argument (`recheck/trees_e1check2.csv`), with the containment leaves verified by the leaf reviewer's program ([N] leaves; see `docs/REPORT_2026-11-26.md`).
- `checker_fast` (`exclusion/checker_fast.cpp`), exact arithmetic, accepted every case of the three lower boards; it counts only for the certificates without a split (13,749, 13,736 and 12,898), because a cache makes it accept a false certificate after a split step.
- The Lean checkers (`lean/SqCheck/`, `lean/Sq26Lean/Tree/`) have soundness proofs in Lean. At filing, [N] of 13,704 exclusion facts and [M] of 51 tree facts were compiled with `native_decide`, and the rest were in production; the final theorem `s26` in `lean/Final/S26.lean` carries one hypothesis for each list of cases without a compiled fact.
- Negative controls: `tests/negative_control.py`; measured output in `tests/negative_control_output.txt`.

## 5. What the checkers share

`e1check` was written by a separate agent from the specification without reading the first checker's source. The Lean checker was written from the specification by an author who had read the other checkers' sources; it shares no code with them. All re-checks use the same engine as a generator and the same specification. The mark property was verified by two separate programs and in Lean. The symmetry reduction (half turn) and the case enumeration are shared. All programs were written by Claude models, so the diversity of authorship is low. Details: `docs/INDEPENDENCE.md`.

## 6. Not done

- No human has reviewed any program, proof or audit. A model of another family reviewed the work on 26 November (`REVIEW_ASTRA.md`); it did not replay the production certificates, build Lean, or audit the source of the production checkers.
- The Lean facts are incomplete at filing: [N] of 13,704 exclusion facts and [M] of 51 tree facts.
- Of the 13,704 exclusion certificates of the board of side 28107/5000, 404 contain a split step and rest on the independent checker alone until their Lean facts compile; almost all tree certificates rest on the independent tree checker alone for the same reason.
- Six cases are proved in pieces under the piece-and-pattern rule of `docs/PIECES_SPEC.md`, which no second party has read.
- The last two cases were closed at 14:56 and 15:43, and the independent re-check of the whole board finished at 15:58 on 26 November, so these closures have had little time for scrutiny.
- The compiled facts use `native_decide`, which trusts the Lean compiler.
- The Lean checker has not run on every certificate with a split of the three lower boards; [N] of 882 had run at filing.
- The searches for a packing below (7 + 3 sqrt(2))/2 are heuristic; they are not part of the proof.
- No paper has been written.

## 7. Lineage and credit

The mark property is a quantitative form of the classical method of unavoidable point sets for packing unit squares, described in Friedman's survey "Packing unit squares in squares". The upper bound is Friedman's packing of 1997. The prior lower bound 1111/200 is Hosono's fine-net certificate, as recorded by the tracker (T-233).

To be checked by the owner: the RESULTS files of the searches mention Stromquist's packing of 1984 and its coordinates (`search/a2_search/RESULTS.md`, `search/g2_search_upper/RESULTS.md`), and the agent that built the exact coordinates of the known packings read Friedman's survey (section 3) and the catalogue files of the tracker (`search/a1_local/RESULTS.md`). `docs/LEMMA.md` cites no author.

## 8. AI assistance

The statement below is copied from `docs/AI_ASSISTANCE_DRAFT.md`, Statement section; the square brackets are to be confirmed at filing.

This work was carried out by AI agents under my direction. I chose the problem, set the goals and the priorities, supplied the computing resources, and made the decisions on scope and release.

The agents were Claude models from Anthropic, running in Claude Code: Claude Fable 5.2 as coordinator and for most tasks, and Claude Opus 5.5 for some production tasks. They devised the proof strategy, wrote the search engine, the checkers, the specifications, the proofs and the Lean formalisation, ran the computations, and reviewed one another's work. The second checker was written by a separate agent from the written specification alone, without reading the first checker's source.

[A model of another family, GPT Astra 6.2 from OpenAI, reviewed the work on 26 November 2026 at my request, before this filing. With programs of its own it confirmed the upper bound, the mark property, the count and cover of the cases, the verdicts of the test certificates, and the lemma's inequalities on all recorded leaves; it re-derived the lemma and found no mathematical error. It did not replay the production certificates or build Lean, and it found defects in the release, which were then corrected. Its report is `REVIEW_ASTRA.md`, and the response to each finding is `docs/REVIEW_ASTRA_RESPONSE.md`.]

I have not checked the proofs by hand, and no human expert has reviewed them. [The Lean formalisation covers every mathematical step; at the time of filing, N of 13,704 exclusion facts and M of 51 tree facts were compiled, and the rest were in production.]

Licence: MIT for code (`LICENSE`), CC BY 4.0 for documents and data (`LICENSE-docs`).
