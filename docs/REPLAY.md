# Replay of each claim and its cost

This note gives one replay command per claim, the cost of a complete replay, and the policy for certificates.

## Certificates are regenerated, not shipped

The certificates are not stored in this repository. The engine is deterministic: running it at the recorded level regenerates the certificate of a case, and the replay compares the SHA-256 of the regenerated file (with Unix line endings) with the hash in the records before a checker reads it. Soundness does not depend on this comparison, because any accepted certificate proves its case; reproducibility does. Shipping the certificates would take about 50 GB per board (`README.md` of 26 November 09:46 and `REVIEW_GUIDE.md`; I did not measure this for the present release). The hashes are in `data/cases_<board>.csv` and in the packed records under `records/`.

## Commands and cost

| claim | command | cost of a complete replay |
|---|---|---|
| s(26) > 1113/200 | `scripts/reproduce_board.sh s565 --threads 8` | 37.1 CPU-hours for the first pipeline; 28.0 CPU-hours in the independent records |
| s(26) > 279/50 | `scripts/reproduce_board.sh s558 --threads 8` | 45.6 and 29.7 CPU-hours |
| s(26) > 28/5 | `scripts/reproduce_board.sh s560 --threads 8` | 111.8 and 69.6 CPU-hours |
| s(26) = (7 + 3 sqrt(2))/2 | no single command yet | about 600 to 1,500 CPU-hours for the board of side 28107/5000 (`REVIEW_GUIDE.md`); about 1,500 CPU-hours for the Lean facts (`lean/FACTS_STATUS.md`) |

The CPU-hours of the three lower boards are sums of the engine and checker times in the record zips (`records/first_checker_<board>.zip` and `records/independent_checker_<board>.zip`), which I computed on 26 November at 15:22. The independent records repeat some cases that ran on two machines, so their sums overstate a single replay. On Windows the same scripts are `scripts\reproduce_board.ps1`. The scripts were tested on five cases of board 1113/200 only (`STATUS.md`).

The commands that are cheap and need no build of the Lean project are the following.

- `python data/recount.py` recounts the sets, the cases and the cover from the plain data in seconds.
- `python tests/negative_control.py --sqcheck <built sqcheck>` runs the checkers of record on one accepted certificate, one accepted variant and six false certificates (four single-change mutants and two false certificates with a split); its measured output is `tests/negative_control_output.txt`.
- `python tests/private_strings.py` counts private strings in the tree and the history.

For the board of side 28107/5000, the components are the re-check driver in `recheck/` (exclusion certificates of the producers c1, c4 and c5, regenerated from `exclusion_L0/c5/recheck_manifest.csv` and the records in `records/producers_L0.zip`), `e1check2` with the leaf verifiers for the trees (`recheck/trees/`), and the Lean build described in `lean/LEAN_README.md`. A single driver for this claim waits for the final count.
