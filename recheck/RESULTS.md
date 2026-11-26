# Re-check after the defect in the first checker (agent e2)

Written on 26 November 2026 at 14:50. Agent e2 continues the work of agent e1, the independent certificate checker. The figures are the state of my records at 14:47, except those of the Lean run (finding 2 and the table of finding 3), which are of 14:37. Three arrays were still running on the cluster at that time; they are named in the findings and in the section on running work.

## Question and answer

The question is what remains established now that the first checker, `checker_fast`, is known to accept a false certificate with a split, and `checker_f1` is known to share the defect. A split is a step of a proof tree that divides a case in two. The answer has four parts.

**The checkers of record are sound against the defect.** `e1check` and `e1check2` gave the correct verdict on all 18 test files: they rejected the 12 false split certificates (6 of the permanent test set, 6 that I built with restriction lines and containment leaves) and the control that must fail, and they accepted the 5 valid controls. I read the source of `e1check` and the additions of `e1check2` for a stored result that could pass from the first child of a split to the second. There is none.

**Boards 1113/200, 279/50 and 28/5 stand.** Every class of each board has a certificate that `e1check` accepted with the recorded hash (e1's result), and this result does not use the defective checker. Of the 41,265 certificates on the three boards, 40,383 have no split and are accepted by two checkers that are sound for them (`e1check` and `checker_fast`). Of the 882 certificates with a split, 147 are now also accepted by the Lean checker `sqcheck`; the other 735 rest on `e1check` alone until the run in progress ends.

**Board L0 = 28107/5000 is not settled, and no certificate was rejected.** On my records, 13,431 of the 13,755 classes have an exclusion certificate accepted by `e1check` with the recorded hash. A further 59 classes are covered by statement trees accepted by `e1check2`, subject to the verification of their containment leaves. Two classes have accepted trees that do not yet cover the class, and 263 classes have neither. Of these 263, agent c5 holds an exclusion certificate for 247, whose regeneration is running; 16 classes appear in no producer's list that I hold.

**Lemma trees: every certificate that a producer reports as closed is accepted.** `e1check2` accepted 381 trees of agent f1 (e1's run), all 200 trees of agent f2 (regenerated, each with f2's recorded hash) and all 172 stored certificate files of agent h1. The accepted certificates cover 71 of the 73 classes that the three agents treat by trees. A tree counts only together with a verification of its containment leaves on my leaf-domain files, which I do not run.

## Setup

**Objects.** A board is the square [0, L]^2 with 30 marks. A class is an orbit of unassigned sets (4 marks) under the symmetries of the board; each board has 13,755 classes. An exclusion certificate is a text file for one class; if a sound checker accepts it, the class contains no packing. A statement tree is a certificate whose nodes may end in a containment leaf (line `H`). A class near the known packing is closed by eight statement trees (4 corners, 2 groups) of one pattern, whose containment leaves are verified separately. A restriction line (`RHALF`, `RBINS`) in the header of a tree limits the statement to a piece of the class, so a class closed by pieces also needs a cover check.

**Checkers.** `e1check` (exclusion certificates) and `e1check2` (trees) were written by e1 from the specifications. `sqcheck` is the Lean 4 checker of agent L3; I use it as a third program and do not rely on its soundness proof, which is in progress elsewhere. `checker_fast` (agent c1) and `checker_f1` (agent f1) are the first checkers; I did not open their sources.

**Method of re-check.** A certificate is regenerated with the producer's engine at the recorded setting, its SHA-256 is compared with the producer's record, and my checker is run on the file. For agent h1, whose certificates are stored, my checker is run on the stored file and the hash is compared with h1's record. A class counts as excluded only if the hash is equal, `e1check` prints ACCEPT, and the USED set equals the complement of the unassigned set. The engines and drivers are used as generators only.

## Findings

### 1. `e1check` and `e1check2` reject the false split certificates and hold no state across the children of a split

Both checkers gave the expected verdict on all 18 test files, in each of three modes (`e1check`, `e1check2`, `e1check2 --leaf`). The first table is the permanent test set `lean_L3b\work\tests\splitset` of agent L3. Its false files repeat, in the second child of a split, cuts that are valid or vacuous in the first child.

| file | split | expected | e1check | e1check2 | e1check2 --leaf |
|---|---|---|---|---|---|
| memo_split | bins (kind 2), first child empty | REJECT | REJECT | REJECT | REJECT |
| k0_false | x (kind 0), cuts valid on the first side | REJECT | REJECT | REJECT | REJECT |
| k0_vacuous_false | x, first side empty | REJECT | REJECT | REJECT | REJECT |
| k1_false | y (kind 1), cuts valid on the first side | REJECT | REJECT | REJECT | REJECT |
| k1_vacuous_false | y, first side empty | REJECT | REJECT | REJECT | REJECT |
| nested_false | x inside x, run of the innermost child repeated | REJECT | REJECT | REJECT | REJECT |
| ctl_other_tile_reject | bins, the last leaf fails | REJECT | REJECT | REJECT | REJECT |
| ctl_other_tile_accept | bins, valid | ACCEPT | ACCEPT | ACCEPT | ACCEPT |
| ctl_valid_split_kind0 | x, valid | ACCEPT | ACCEPT | ACCEPT | ACCEPT |
| ctl_valid_split_kind2 | bins, valid | ACCEPT | ACCEPT | ACCEPT | ACCEPT |

Each false file is rejected at the first repeated cut of the second child, with the message that the reason does not hold on the removed piece. The second table holds the 8 files that I built for trees with restriction lines and containment leaves (`t1\mk_restricted.py`). A file with `RHALF`, `RBINS` or `H` is accepted only with `--leaf`, as the format requires, so the last two columns are REJECT for every file.

| file | content | expected with --leaf | e1check2 --leaf | e1check2 | e1check |
|---|---|---|---|---|---|
| r1 | memo_split with RBINS on another tile | REJECT | REJECT | REJECT | REJECT |
| r2 | k0_false with RHALF on another tile | REJECT | REJECT | REJECT | REJECT |
| r3 | k1_false with RBINS on the split tile | REJECT | REJECT | REJECT | REJECT |
| r4 | k0_false, leaf of the first child replaced by H | REJECT | REJECT | REJECT | REJECT |
| r5 | k0_false, leaf of the second child replaced by H | REJECT | REJECT | REJECT | REJECT |
| r6 | RBINS 0 20 54 and a bin split at 20, so that the first child is empty by restriction and split together | REJECT | REJECT | REJECT | REJECT |
| r7 | valid split certificate with RBINS and RHALF lines that remove nothing | ACCEPT | ACCEPT | REJECT | REJECT |
| r8 | valid split certificate with both leaves replaced by H | ACCEPT (2 containment leaves) | ACCEPT | REJECT | REJECT |

The source confirms the tests. At a split, `e1check` copies the whole polygon state (`std::vector<Poly> saved = c.P`), runs the first child on the working state and assigns the saved copy back before the second child. Every cut is clipped against the current polygon of its tile and bin, and the reason is evaluated on the piece that this clip removes.

The bracket filter of the overlap reason (reason 4) is the place where a shortcut could hide, and it holds none. For each cut it computes the minimum over the vertices of the removed piece and the maximum over the vertices of the partner's current polygon, from the integer brackets stored in the vertices, and compares the difference with a threshold that depends only on the angle grid. A bracket is the pair floor(x 2^56), floor(y 2^56), computed exactly when a vertex is created, so it is a function of the vertex alone. The filter can only accept an inequality that the brackets imply; otherwise the exact rational test decides. Nothing is stored between cuts.

The one cache of the program, `geo_cache`, holds the inner shapes and thresholds of an angle grid. It is keyed by the exact text of the grid lines, built once and never changed, and it does not depend on the node. The remaining state that survives a split is the USED set and the counters, which are meant to accumulate over the tree. `e1check2` differs from `e1check` in seven places (the header lines `RHALF` and `RBINS` applied to the initial state, the leaf `H`, three counters, the option `--leaf`); none of them stores a result. Thus I found no path by which the second child of a split can use a polygon of the first, in either checker.

### 2. Lean checker on the certificates with a split (boards 1113/200, 279/50, 28/5)

The three boards have 882 certificates with a split: 6, 19 and 857. Of these, 633 are the ones that c1's records flag with a positive cache counter (0, 6 and 627). My helper e2a regenerates each of the 882 with e1's pipeline, compares the hash with c1's record, and runs `e1check` and `sqcheck_pool --fast` on the same file. The flagged certificates run first.

At 14:37, 147 certificates were recorded: all 6 flagged ones of board 279/50 and 141 of the 627 flagged ones of board 28/5. For all 147 the engine excluded the class at the recorded level, the hash equals c1's, both checkers print ACCEPT, the two USED sets are equal and equal to the complement of the unassigned set, and the two checkers count the same cuts, splits and leaves (549 splits and 38,971,538 cuts in total). The false certificate `memo_split.cert` was rejected by `sqcheck` and by `sqcheck_pool` in the test job.

The run is slower than planned. `sqcheck_pool` needs about 2 ms per cut on these certificates, against 0.31 ms on the two certificates timed earlier. One possible explanation is that the certificates with splits use 128 bins and consist to about one half of overlap cuts, whose cost grows with the number of bins. Consequently the 882 certificates need about 140 CPU-hours, of which 24 are spent. The array `e2a` (job 3324759) continues with 12 tasks at a time; records are in `t2_sqcheck\records` and the table is `t2_sqcheck\split_certs.csv`.

### 3. Which statement rests on which checkers, boards 1113/200, 279/50 and 28/5

For each board, e1 regenerated all 13,755 classes, found the recorded hash on each, and `e1check` accepted each; e1's cover check and core-property verifier complete the statement (e1's RESULTS.md, Part 1). These results use `checker_fast` nowhere. Thus "26 unit squares do not fit in a square of side L" stands for L = 1113/200, 279/50 and 28/5 on `e1check` alone, under the assumptions that e1 states.

The table says how many certificates have a second sound checker. A certificate without a split is not affected by the defect of `checker_fast`, by the coordinator's analysis of the defect, which I did not verify in the source because of the independence rule.

| | board 1113/200 | board 279/50 | board 28/5 |
|---|---|---|---|
| classes, all accepted by `e1check` with the recorded hash | 13,755 | 13,755 | 13,755 |
| certificate without a split: `e1check` and `checker_fast` | 13,749 | 13,736 | 12,898 |
| certificate with a split | 6 | 19 | 857 |
| of these, also accepted by `sqcheck` at 14:37 | 0 | 6 | 141 |
| of these, on `e1check` alone at 14:37 | 6 | 13 | 716 |

### 4. Board L0 = 28107/5000: exclusion certificates

At 14:47 my records hold an exclusion certificate accepted by `e1check` for 13,431 of the 13,755 classes: 12,788 from c1's sweep, 488 from c4's records and 155 from c5's. Each was regenerated with the recorded hash, and each has USED equal to the complement of the unassigned set. No certificate was rejected, no hash differs, and the engine excluded every class that was run. The re-check of c1's sweep and of c4's records is complete: all 12,788 classes of c1's list and all 488 of c4's list are accepted. Of the 13,431 certificates, 231 contain a split (123 from c4's records, 108 from c5's); in my records these rest on `e1check` alone.

Agent c5 holds more than I have re-checked. Its manifest names 732 classes; together with the lists of c1 and c4 the producers name 13,686 different classes. Of the 263 classes that are neither excluded nor treated by trees in my records, 247 are held by c5. The arrays `e2c5n` (c5's 237 certificates without a split) and `e2c5s` (c5's 495 certificates with a split) regenerate them from the manifest, which names the engine, the grid file and the hash of each class. At 14:47, 250 of c5's 732 certificates were recorded, 73 without a split and 177 with one, all accepted with the expected hash.

`e1check` handles c5's largest certificate without difficulty. Class (7,14,16,21), with 1,052 bins, 3,274,114 cuts and 136.7 MB, took 547 s to regenerate and 824 s to check, and the larger of the two processes used 2.1 GB of memory. The 250 certificates together took 2.9 hours of engine time and 4.2 hours of `e1check`.

The remaining 16 classes are in none of the three lists that I hold: (0,11,17,27), (0,11,17,28), (0,11,17,29), (0,11,18,20), (0,11,18,27), (0,11,18,28), (0,11,18,29), (0,11,19,22), (0,11,20,23), (0,11,20,27), (2,15,18,22), (2,15,18,24), (2,15,19,22), (5,11,13,22), (5,11,14,16), (5,11,14,20). My copies of the lists date from 13:50 (c1, c4) and 14:00 (c5), so a producer may have closed some of them since.

### 5. Lemma trees: verdicts of `e1check2`

`e1check2` accepted every tree that a producer reports as closed: 753 certificate files in 73 classes, with no rejection. The table gives the three sources; class (10,12,13,19) is treated by f1 and by h1.

| | f1 | f2 | h1 |
|---|---|---|---|
| certificates the producer holds as closed | 381 | 200 | 172 stored files |
| checked by `e1check2` | 381 (e1's run) | 200 | 172 |
| accepted | 381 | 200 | 172 |
| rejected | 0 | 0 | 0 |
| hash equal to the producer's record | not recorded by f1 | 200 | 171 |
| classes | 39 | 25 | 10 |
| with restriction lines | 71 | 0 | 126 |
| with at least one split | 169 | 47 | 136 |
| containment leaves | 1,902 | 668 | 778 |
| exclusion leaves | 1,666 | 27 | 4,711 |
| cuts | 195,221,620 | 95,366,007 | 157,150,965 |

For f1 the records carry no hash, so e1 compared the engine result, the node count, the step count and the file size instead, which agreed for all 381. For f2 the regenerated file has f2's recorded hash for all 200 trees. For h1 the stored file has the hash of h1's record under the same file name for 171 files; the one exception, `c13_14_15_16_h1B_n6_sel1_2_pB`, belongs to a piece (pB) that h1 does not count as closed. Nine of h1's files are byte-identical second copies (extension `.e1cert`), and the sums of the h1 column count them twice. The largest file, statement (2,2) of class (7,14,15,16) with 212 MB, is accepted like the others.

The seven classes that f2's collector lists as accepted by `checker_f1` only, (5,8,17,22), (7,12,14,21), (8,10,14,17), (10,14,16,18), (11,13,14,15), (5,13,19,22) and (7,10,14,16), have all eight trees accepted by `e1check2`, each with f2's hash. Of f2's 200 trees, 47 contain a split, so `checker_f1` does not count for them and `e1check2` is their only checker. I ran 41 trees of six of these classes a second time on this PC: all 41 are accepted, each has the hash of the cluster run, and the leaf blocks of the two leaf-domain files are identical.

The full table is `trees_e1check2.csv`, one row per certificate: source, class, pattern (h and the marks of the 15 roles), restriction lines, corner, group, piece, verdict, containment leaves, exclusion leaves, splits, cuts, SHA-256. The restriction lines of f2's and h1's rows are read from the header of the checked file. The pattern and the statement of a certificate are the producer's assignment: the certificate itself does not contain them, and several statements of one class often share a byte-identical certificate (72 different files among f2's 200).

### 6. Cover of the classes by accepted certificates

Of the 73 classes with accepted trees, 71 are covered by the certificates that `e1check2` accepted: 38 of f1, 25 of f2, 7 of h1, and class (10,12,13,19) by certificates of f1 and h1 together. A class is covered when every family lies in a piece for which the eight statements of one pattern have an accepted certificate, or in a piece that an accepted certificate without containment leaves excludes. `trees\cover_bins.py` checks this from the restriction lines in the headers of the accepted certificates. An atom is a choice of one bin for every restricted tile; every family realises an atom, so the class is covered if every atom is.

For 63 classes (38 of f1, 25 of f2) the cover is the plain case of eight accepted trees without restriction lines. The 7 classes of h1 are (7,14,16,21) and (8,13,15,16), with eight unrestricted trees each; (7,10,16,19), where statements (1,2) and (2,2) are split into 8 and 4 pieces by bin restrictions on five tiles and all 270^5 atoms are covered; (7,14,15,16), where statement (2,2) is split into 4 pieces on two tiles and all 72,900 atoms are covered; and the three classes with two patterns, (10,13,14,16), (10,13,16,19) and (13,14,15,16). In each of these three, the pieces pA (pattern A, eight statements), pB2 (pattern B, eight statements) and pX (one certificate without containment leaves) cover all 72,900 atoms of the two restricted tiles 8 and 17, and no atom needs statements of two different patterns.

Class (10,12,13,19) is covered by certificates of one pattern from two agents. Six statements have accepted trees without restriction lines, from f1 on 270 bins and from h1 on 542 bins. Statement (0,2) has h1's tree `full02_x4`, whose only restriction line, `RBINS 5 0 541`, keeps all 542 bins and so restricts nothing. Statement (1,2) is covered by f1's 34 accepted pieces with half-plane restrictions: e1's `cover_split.py` found all 1,166,400 atoms of that statement covered by accepted pieces whose headers equal the cover file. The pieces of statement (0,2) on the other angle grids are therefore not needed, and I did not check their cover.

Twelve of the 71 covered classes also have an exclusion certificate of c5 that `e1check` accepted, so they are counted as excluded in finding 4, and 59 classes rest on trees alone: 38 of f1, 15 of f2, 5 of h1 and class (10,12,13,19).

Two classes are not covered on my records. h1's own table lists both as not closed.

| class | accepted certificates | atoms not covered | at the first atom that is not covered |
|---|---|---|---|
| (5,13,14,22) | 20 | all 270^6 | statements (0,2) and (2,2) have no accepted certificate |
| (7,15,16,19) | 13 | 986,487,356,250 of 1,434,890,700,000 | statement (2,2) has no accepted certificate |

### 7. Leaf-domain files

`e1_checker\chk_e1` now holds 753 leaf-domain files written by `e1check2`: the 381 of e1's run and 372 of mine (200 for f2, 172 for h1). `chk_e2_manifest.json` lists the 372 with class, statement, piece, pattern file, restriction lines, the number of containment-leaf blocks and hashes; the number of blocks equals the counter of the checker's final line in every file. e1's `chk_e1_manifest.json` still lists the 381. None of the trees proves its statement before a leaf verifier has accepted every block of its file for the pattern and statement named in the manifest.

## Limitations

The audit of finding 1 is a reading of the source by one reader. It shows the absence of a stored result across a split; it does not prove the checkers correct in other respects, for which e1's audit, e1's controls and the agreement with `sqcheck` are the evidence.

The second checker on the certificates with a split is `sqcheck_pool`, whose soundness proof is not finished. Until it is, the 147 certificates of finding 2 are accepted by two independent programs, not by a verified one. The other 735 certificates with a split have one checker.

The statement that `checker_fast` is sound on certificates without a split is taken from the coordinator's description of the defect. If it were wrong, the three boards would still stand on `e1check`, but the second checker for the 40,383 certificates without a split would be missing.

On the board L0 nothing is established for the board as a whole. I ran `sqcheck` on none of the L0 certificates; agent L3 runs it on that board. On h1's stored files my run and h1's own run use the same binary of `e1check2`, so my verdicts on them are a second execution on the same bytes and not a second program. The trees have a single sound checker, `e1check2`.

The cover check of finding 6 takes the pattern and the statement of each certificate from the producer's records and file names. A wrong assignment would be caught only by the leaf verifier, which must use the same assignment. For class (10,12,13,19) the cover of statement (1,2) is e1's check of the pieces with half-plane restrictions, which I did not repeat.

I did not verify any containment leaf. Between 12:35 and 13:48 e1's scheduler was not running and I started no array except the helper's, so the re-check of the trees and of the board L0 made no progress in that interval. The cluster account was at its limit of 150 running tasks from 13:50 to about 14:05, so my arrays started late.

## Running work and next steps

1. Three arrays are running: `e2a` (3324759, Lean checker, 735 certificates left at 14:37), `e2c5n` (3324903) and `e2c5s` (3324919), which together hold c5's 732 certificates, 250 of them recorded. The arrays for c1, c4, f2 and h1 have ended. `bash refresh.sh` fetches all records over one connection and rebuilds `trees_e1check2.csv`, `cover_bins.csv`, `L0_classes.csv`, `L0_tally.json` and the manifest, and copies new leaf-domain files to `e1_checker\chk_e1`. `bash t2_sqcheck\fetch.sh` followed by `mksummary.py` does the same for the Lean run.
2. Run the leaf verifiers on the 372 new files of `chk_e1`, with the pattern and statement of `chk_e2_manifest.json`.
3. Repeat e1's cover check of statement (1,2) of class (10,12,13,19), so that the class does not rest on a check made before the hand-over.
4. Take up new certificates of the producers: h1's pending trees for (5,13,14,22) and (7,15,16,19), and the 16 classes of finding 4. For h1 a new list of stored files and one more array of `trees\job_stored.sh` suffice; for f1 and f2, e1's `mk_f1_tasks.py` finds new records with verdict PROVED.
5. State the final count for L0 from `L0_tally.json` when the groups "neither" and "pieces" are empty: the classes excluded by a certificate that `e1check` accepted, the classes covered by trees that `e1check2` accepted with all leaves verified, and the number of those also accepted by `sqcheck`, which is L3's count.

## Compute

At 14:47 the ended tasks of e1 and e2 had used about 165 CPU-hours on the cluster: 121 in e1's folder (including the two arrays that I started with e1's scheduler), 26 for the Lean run, 5 for f2's trees, 8 for h1's files and 6 for c5's certificates. On this PC I used at most 6 threads. One array of the helper ran for about 90 seconds at 13:50 with a slot limit of 60 instead of 12 and reached 18 running tasks; I set it back to 12.

## Files

- `t1\`: `run_split.sh` and `logs\splitset_verdicts.tsv` (test set of L3); `mk_restricted.py` and `restricted\restricted_verdicts.tsv` (my 8 files).
- `t2_sqcheck\`: helper e2a's scripts, records, `split_certs.csv`, `SUMMARY.md`.
- `L0\`: `e2c5_run.py`, `job_c5.sh`, `setup_c5.sh` (c5's certificates), `tally_L0.py`. Outputs: `L0_tally.json`, `L0_classes.csv`.
- `trees\`: `chk_stored.py`, `job_stored.sh` (h1's stored files), `job_f2.sh`, `setup_grid.sh`, `reorder_grid2.sh` (order of the pending tasks), `local_f2.py` (second run on this PC), `mk_trees_table.py`, `cover_bins.py`. Outputs: `trees_e1check2.csv`, `trees_summary.json`, `cover_bins.csv`, `cover_bins.json`, `chk_e2_manifest.json`.
- `fetch_e2.sh`, `refresh.sh`: fetch and rebuild. `grid\`: copies of my cluster records and of the producers' records that the tables read.
- On the cluster: `<cluster work folder>/e2/t2` (Lean run), `<cluster work folder>/e2/f2`, `<cluster work folder>/e2/h1`, `<cluster work folder>/e2/L0`, and e1's folder `<cluster work folder>/e1` for the lists of c1 and c4.
