# Status

The copied files date from the last run of `scripts/refresh_from_workspace.py`; its time is in `records/COPIED_AT.txt`, and the counts it read from the working folders are in `records/STATE_AT_REFRESH.json`. Other agents were still writing in those folders at that time, so the copy lags the latest results. The coordinator's report of the day, in the version current at the refresh, is `docs/REPORT_2026-11-26.md`.

## Claims

The claims and what is missing for each are in `claims.yaml`. In brief, the bounds s(26) > 1113/200, 279/50 and 28/5 are complete on the independent checker. For the exact value, all 13,755 cases of the board of side 28107/5000 are closed by exact checkers, and the independent re-check finished on 26 November at 15:58; the Lean facts are in production, with the counts at the time of the refresh in `records/STATE_AT_REFRESH.json`; no outside review has taken place. The list of what is not done is in `docs/ISSUE_FINAL.md`, Section 6, and in `REVIEW_GUIDE.md`.

## Review and filing

A reviewer of another model family, GPT-6.2 Astra, read the local repository on 26 November after every case was closed (`REVIEW_ASTRA.md`, `docs/REVIEW_ASTRA_RESPONSE.md`). The owner then published the repository at `https://github.com/MichaelLLi/packing-26-unit-squares` and filed the claims as [jlevy/squares#1114](https://github.com/jlevy/squares/issues/1114), pinned at commit `62c2534d67872d16757482f12a92a4a87c42ed75`, while the Lean facts were still compiling: 42 of 51 tree facts and 3,514 of 13,704 exclusion facts at filing. The counts at the last refresh are in `records/STATE_AT_REFRESH.json`.

## Test of the reproduction scripts (26 November, 09:48 to 09:50)

I ran `scripts\reproduce_board.ps1 s565 --classes 5 --threads 2` on the project's Windows 10 PC (g++ 13.2.0 of MinGW-w64 with GMP, Python 3.9.4). The test covered five cases of board 1113/200 only (case indices 0 to 4). All five were closed at level 0 by the first pipeline; the independent pipeline regenerated all five certificates, each with the recorded SHA-256 after converting line endings to Unix, and `e1check` accepted all five. One case cost about 12.7 CPU-seconds in the first pipeline and about 7.0 CPU-seconds in the independent pipeline on this PC. On Windows the hash written into the first pipeline's own records differs from the recorded one because the certificate file has Windows line endings.

## Personal and machine details removed

The refresh script replaces user names, home-directory paths, e-mail addresses, cluster host names and account names, SSH key names, the institution's name and absolute local paths in every copied text file and record (rules in `scripts/refresh_from_workspace.py`; the identifying terms are in `scripts/scrub_terms.local.txt`, which `.gitignore` keeps out of the repository). Certificates in `tests/certificates/` are copied byte for byte apart from line endings, after a check that they contain no path or address. `tests/private_strings.py` counts the patterns of the release brief in the working tree, inside every zip and gzip file, and in `git log -p --all`; its result at the last commit is in `RELEASE_CHECKLIST.md`.

Two consequences of the path replacement are known. Default paths inside some scripts (for example the master mark set in `exclusion/sqlib.py`, and the tools in `lean/tools/`) now read `<local path>` and must be given explicitly. The scripts `exclusion/controls.py` and `lemma/review/d1_census.py` refer to the folders of other agents by relative names and need those folders to run.
