# Release checklist

One line per item of `SUBMISSION_NOTES.md`, Section 7, and per item of the release brief. Status is one of: **done** (with the file, and only if the file exists and what it describes was run), **waits for the final count**, or **owner's decision**. Prepared on 26 November 2026; nothing has been pushed, posted or filed.

## Items of SUBMISSION_NOTES.md, Section 7

| item | status | file |
|---|---|---|
| Witness/v2 file for the best known packing | owner's decision (needed only if the release cites its own packing; the tracker already verifies Friedman's packing over Q(sqrt 2)); exact coordinates exist | `search/a1_local/` |
| Pinned public release (host, tag, DOI) | done on 26 November: `https://github.com/MichaelLLi/packing-26-unit-squares`, tag `claim-2026-11-26` at commit `62c2534d67872d16757482f12a92a4a87c42ed75`; no DOI | `docs/ISSUE_FINAL.md` |
| Retrievable certificates | done as a statement: certificates are regenerated deterministically and compared by SHA-256, not shipped (about 50 GB per board, figure from the README of 09:46, not measured) | `docs/REPLAY.md`, `claims.yaml`, `data/cases_<board>.csv` |
| One replay command per claim with its cost | done for the three lower bounds (costs summed from the records); for the exact value `scripts/reproduce_exact_value.py`, which passed for all 13,755 cases in the complete run of 26 to 27 November and nine separate runs of 27 November, about 82 hours of summed wall time of single-threaded processes for `--all` from the records (labelled CPU-hours until 12 December 2026); a complete replay uses the folders `endgame/`, `trees_f2/` and `open_case/` of this repository and the stored trees of agent h1 from the release `h1-trees-2026-12-11` | `docs/REPLAY.md`, `records/replay_summary_2026-11-27.json`, `records/replay_side_cases_2026-11-27.json` |
| Negative controls held in a test | done; run on 26 November, output stored | `tests/negative_control.py`, `tests/negative_control_output.txt` |
| Independence record | done | `docs/INDEPENDENCE.md` |
| Premise checklist in the tracker's four headings | done | `docs/PREMISES.md` |
| Machine-readable claim metadata | done; digests of the records are written by the refresh | `claims.yaml`, `records/STATE_AT_REFRESH.json` |
| Separation of strict and non-strict statements | done | `README.md`, `claims.yaml` |
| Exact-value claim: handling of the irrational side | done; all cases closed by exact checkers with the independent re-check complete at 15:58; the Lean counts wait for the end of the production | `docs/EXACT_VALUE.md`, `claims.yaml` |
| Licence | done: MIT for everything, decided by the owner on 26 November; the MIT text was compared with the standard wording by the coordinator | `LICENSE`, `README.md` |
| Credit and AI-assistance text | done: credit Michael Lingzhi Li, Harvard Business School (owner's decision); AI-assistance statement copied from the coordinator's draft, with bracketed items to confirm at filing | `README.md`, `docs/ISSUE_FINAL.md`, `docs/AI_ASSISTANCE.md` |
| Plain list of what is not done | done | `docs/ISSUE_FINAL.md` (Section 6), `claims.yaml` (missing), `REVIEW_GUIDE.md` |
| Paper or explanatory note for the exact value | owner's decision; a reader's overview exists | `docs/PROOF_OVERVIEW.md` |

## Items of the release brief and of the coordinator's additions

| item | status | file |
|---|---|---|
| Refresh of specifications, checkers, engines, records of four boards, tree records, reviews, Lean sources | done at the time of the refresh; counts still move | `scripts/refresh_from_workspace.py`, `records/COPIED_AT.txt` |
| One command repeats copy and scrub | done | `python scripts/refresh_from_workspace.py <workspace>` |
| Defect of `checker_fast` stated where it is described; not a checker of record with a split | done in the repository's own files; `docs/SPEC.md` as copied still names `checker_fast` as the checker of every class | `README.md`, `docs/INDEPENDENCE.md`, `claims.yaml` |
| REVIEW_GUIDE.md at top level with repository paths, linked from README | done; every file and Lean name it mentions exists in the repository | `REVIEW_GUIDE.md`, `README.md` |
| Test certificates for a reviewer with hashes and expected verdicts | done (about 18 MB with gzip) | `tests/certificates/TABLE.md` |
| Mark coordinates and case tables in plain files; recount without project scripts | done; `data/recount.py` run | `data/` |
| `.gitattributes` without line-ending conversion; `.gitignore` for build products | done | `.gitattributes`, `.gitignore` |
| Private-string search on tree and history | done; result below | `tests/private_strings.py` |
| Final count of board 28107/5000 | done: 13,704 excluded and 51 by the side argument (e2's table, refreshed at 16:00; coordinator's count run by the refresh) | `recheck/L0_tally.json`, `recheck/count_L0_final_output.txt` |
| Final count of the Lean facts | waits for the final count (production until early 27 November) | `records/STATE_AT_REFRESH.json` after a new refresh |

## Decisions for the owner

- Decided on 26 November: MIT only; repository name `packing-26-unit-squares`; the outside reviewer's report and programs are published; the AI-assistance statement is the owner's text in `docs/AI_ASSISTANCE.md`.
- The final wording of the AI-assistance statement and its bracketed items (review sentence, Lean counts, model names).
- Further lineage: whether to cite Stromquist's packing of 1984 and other sources named in the search reports.
- Published on GitHub and filed as jlevy/squares#1114 on 26 November. Still open: whether to ship the stored tree certificates as a data release, and a DOI.
- Whether to cite the project's own packing with a Witness/v2 file.
- Whether to file the three lower bounds before the exact value is complete.
- Whether to write a paper for the exact value.
- Whether `docs/SPEC.md` should be amended by its author to name the checkers of record and the defect, and to make the specifications self-contained (the places are listed in `docs/PREMISES.md`).

## Results of the checks run for this checklist (26 November 2026)

- Negative-control test, run from 15:47 to 16:09: `python tests/negative_control.py --e1check <e1_checker>/e1check.exe --checker-fast <c1_exclusion>/checker_fast.exe --sqcheck <lean_L3b>/.lake/build/bin/sqcheck.exe`. `checker.py`, `e1check` and the Lean checker `sqcheck` accepted the accepted certificate of case (6,8,16,22) (recorded hash equal) and its valid variant d23, and refused all six false certificates (d01, d10, d13, d17, `memo_split`, `k0_false`). `checker_fast`, run for information, accepted `memo_split` and `k0_false`, as its known defect predicts. Exit code 0. Output: `tests/negative_control_output.txt`. The `e1check` and `checker_fast` binaries are those built by their authors in the working folders, because the copies under `build/bin` did not start on this PC (Windows status 0xc0000139, a missing library entry point); `e1check.cpp` in the working folder is identical to `independent_check/e1check.cpp`.
- An earlier run of the same test (15:19 to 15:46) had listed mutant d05 as a mutant to be refused; `checker.py` and `sqcheck` accepted it. d05 lowers one cut constant by one unit and is a valid certificate (`lean/checker_author_NOTES.md`, Section 7.2), so the expectation was wrong; d05 and d04 are marked as valid in `tests/certificates/TABLE.md`.
- `python data/recount.py`: on each of the four boards 27,405 sets and 13,755 orbits under the half turn; on the three lower boards the 13,755 accepted rows cover 27,405 of 27,405 sets; on the board of side 28107/5000 the 13,704 accepted exclusion rows cover 27,305 sets, and the remaining sets belong to the 51 cases of the side argument (`recheck/count_L0_final_output.txt` counts 27,405 of 27,405 sets covered by the two groups together).
- Hashes of the 18 test certificates in the working tree equal those of `tests/certificates/TABLE.md`; a `git clone` of the repository into a scratch folder gave the recorded hashes for `memo_split.cert` and the accepted certificate of case (6,8,16,22). `git ls-files --eol` shows no file stored with CR LF.
- `python tests/private_strings.py`: zero occurrences of each pattern of the release brief in the working tree (including inside every zip and gzip file) and in `git log -p --all`.
