# Status

The files in this repository were copied from the project's working folders on 26 November 2026 at 09:44 to 09:46 Eastern Standard Time (the exact time of the last copy is in `records/COPIED_AT.txt`). Other agents were still writing in those folders at that time, so the copy may lag the latest results; `scripts/refresh_from_workspace.py` re-copies everything in one step.

## Claims

| claim | evidence | first checker | independent checker | open items |
|---|---|---|---|---|
| s(26) > 1113/200 = 5.565 | 13,755 certificates, cover of 27,405 choices; core property | all 13,755 accepted, cover complete | all 13,755 accepted with the recorded hashes, cover complete, core property proved by its own verifier | no human or outside review |
| s(26) > 279/50 = 5.58 | 13,755 certificates, cover of 27,405 choices; core property | all 13,755 accepted, cover complete | all 13,755 accepted with the recorded hashes, cover complete, core property proved | no human or outside review |
| s(26) > 28/5 = 5.60 | 13,755 certificates (3 at a deeper level with 51 to 53 nodes), cover of 27,405 choices; core property | all 13,755 accepted, cover complete | the independent report (version of 09:45) states all 13,755 accepted with the recorded hashes and the cover complete; the coordinator's report of 09:20 still described this re-check as running | coordinator's confirmation of the independent tally; no human or outside review |
| s(26) = (7 + 3 sqrt 2)/2 | core lemma (hand proof, Theorem 1) and its verified regions (Theorem 2); endgame pilot on the board 28107/5000 | not applicable | lemma reviewed by a separate agent; 928 endgame leaves re-verified by separate code | in progress: exclusion of the far cases at 28107/5000 running; 38 of 39 cases near the known packing closed in floating point, 5 exactly; piece of case (10,12,13,19) with one square rotated 0.54 to 0.63 rad open; tree checker of the endgame not reproduced independently; lemma not machine-checked; exact argument at the irrational side not written |

The records of the three boards are in `records/`: `first_checker_<board>.zip` holds one JSON line per case and level with the node counts, the SHA-256 of the certificate and the checker verdict; `independent_checker_<board>.zip` holds the records of the independent re-check, which may contain more than one line per case where a case was run on two machines.

## Test of the reproduction scripts

I ran `scripts\reproduce_board.ps1 s565 --classes 5 --threads 2` on the project's Windows 10 PC (g++ 13.2.0 of MinGW-w64 with GMP, Python 3.9.4) from the files of this repository, on 26 November 2026 from 09:48 to 09:50. The test covered five classes of board 1113/200 only (class indices 0 to 4); no other board and no other class was run with these scripts.

All five classes were closed at level 0 by the first pipeline with ACCEPT from `checker_fast`, the level recorded in `records/`. The independent pipeline regenerated all five certificates, each with the SHA-256 recorded by the first run (after converting line endings to Unix), and `e1check` accepted all five. Both cover checks reported 10 of the 27,405 choices covered and the cover incomplete, as they must for five classes. One class cost about 12.7 CPU-seconds in the first pipeline and about 7.0 CPU-seconds in the independent pipeline on this PC. At these rates a full board of 1113/200, where 99.7 per cent of the classes close at level 0, would take roughly 75 CPU-hours on this PC; this is an extrapolation, not a measurement.

On Windows the hash written into the first pipeline's own records differs from the recorded one because the certificate file has Windows line endings; the independent pipeline compares hashes after converting line endings, which is the comparison reported above.

## Personal and machine details removed

I searched every copied file for user names, home-directory paths, e-mail addresses, cluster host and user names, SSH key names and local paths. No e-mail address, home-directory path, cluster host name, cluster user name or SSH key name occurred in the copied files. The copy script replaced the following.

| replaced text | replacement | occurrences | files |
|---|---|---|---|
| the name of the institution's computing cluster | "the cluster" | 4 | RESULTS.md of the exclusion, lemma, g1 and g2 folders |
| the absolute path of the project's Python interpreter | "python" | 1 | search/g1_class_search/RESULTS.md |
| the absolute path of the working folder | removed (paths become relative) | 15 | among them exclusion/sqlib.py, exclusion/controls.py, lemma/review/d1_census.py, docs/REPORT_2026-11-26.md |
| the absolute path of an earlier working folder | removed | 1 | search/a1_local/RESULTS.md |
| the install path of the Windows compiler | "the g++ of Strawberry Perl for Windows" | 1 | independent_check/cp/notes.md |

The terms that identify people, the institution and its hosts are listed in `scripts/scrub_terms.local.txt`, which `.gitignore` keeps out of the repository. The copy leaves out logs folders, job scripts for the cluster, scratch and patch scripts, binaries, pickles and every file larger than 5 MB. The git history contains one local commit made under a placeholder identity; there is no remote.

Two consequences of the path replacement are known. The default path of the master mark set in `exclusion/sqlib.py` (function `marks_n26_master`) now points to `c2_marks\sets\R30master_L5.637.json`, which is not in the repository; the three proved boards do not use it, because their configuration files list the marks explicitly, and the file itself is `exclusion/R30master_L5.637.json`. The scripts `exclusion/controls.py` and `lemma/review/d1_census.py` refer to the folders of other agents by relative names and need those folders to run.
