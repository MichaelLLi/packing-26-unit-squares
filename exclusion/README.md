# c1_exclusion: exclusion engine for the marks and case split method

Files, in the order in which they are used.

- `sqlib.py`: mark sets (n = 18, 20, 26), symmetry classes, angle grids, the call of the engine, certificate files.
- `coverage.py`: exact verifier of the core property of a mark set (rational arithmetic).
- `engine.cpp` = `engine_v1.cpp`: the exclusion engine (outward-rounded floating point) that produced every counted certificate. `engine_v2.cpp`: same cuts and format, probing splits and candidate points; `candidate.py` uses it.
- `SPEC.md`: specification of the statement, the certificate format, every check, the cover check, the lemma on concentric boards (Section 8) and the audit repairs (Section 9). Input: board, core half-side, marks, tiles, assigned marks, angle grid, effort. Output: `EXCLUDED` with a proof tree, or `UNDECIDED` with the surviving domains.
- `checker_fast.cpp`: exact checker of proof trees (GMP integers and rationals, no floating point). This is the checker used for every class.
- `checker.py`: the same check written again in Python with rationals; slow, used to cross-validate `checker_fast`.
- `xcheck.py`: cross-validation of the two checkers on small certificates and on corrupted copies.
- `controls.py`: positive controls (classes that contain a real packing must survive).
- `mkconfig.py`, `prove.py`, `summarize.py`: configuration files, the production pipeline (engine, then checker, per class) and the cover check.
- `RESULTS.md`: results. `logs/`: logs. `runs/`: per-class records of the runs. `certs/`: sample certificates.

Build: `g++ -O2 -std=c++17 -o engine engine.cpp` and `g++ -O2 -std=c++17 -o checker_fast checker_fast.cpp -lgmp`.
