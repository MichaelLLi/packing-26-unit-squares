# Re-check after the defect in the first checker (agent e2)

Written on 26 November 2026 at 16:05. Agent e2 continues the work of agent e1, the independent certificate checker. The figures are the state of my records at 16:02. All producers of the board L0 had finished by then; the Lean run on the three lower boards is the only work of mine that is still running.

## Question and answer

The question is what remains established now that the first checker, `checker_fast`, is known to accept a false certificate with a split, and `checker_f1` is known to share the defect. A split is a step of a proof tree that divides a case in two. The answer has four parts.

**The checkers of record are sound against the defect.** `e1check` and `e1check2` gave the correct verdict on all 18 test files: they rejected the 12 false split certificates (6 of the permanent test set, 6 that I built with restriction lines and containment leaves) and the control that must fail, and they accepted the 5 valid controls. I read the source of `e1check` and the additions of `e1check2` for a stored result that could pass from the first child of a split to the second. There is none.

**Boards 1113/200, 279/50 and 28/5 stand.** Every class of each board has a certificate that `e1check` accepted with the recorded hash (e1's result), and this result does not use the defective checker. Of the 41,265 certificates on the three boards, 40,383 have no split and are accepted by two checkers that are sound for them (`e1check` and `checker_fast`). Of the 882 certificates with a split, 423 are now also accepted by the Lean checker `sqcheck`; the other 459 rest on `e1check` alone until that run ends.

**Board L0 = 28107/5000: all 13,755 classes are closed on my records, and no certificate was rejected.** `e1check` accepted an exclusion certificate with the recorded hash for 13,704 classes, which is every class that the producers c1, c4 and c5 hold. The other 51 classes are covered by statement trees that `e1check2` accepted, and every containment leaf of these trees is verified by reviewer d1's verifier on the leaf-domain files that `e1check2` wrote. No class is left without one of the two. The 404 exclusion certificates with a split, and all trees, have one sound checker in my records.

**Lemma trees: every certificate that a producer reports as closed is accepted.** `e1check2` accepted 381 trees of agent f1 (e1's run), all 200 trees of agent f2 (regenerated, each with f2's recorded hash) and all 226 stored certificate files of agent h1. The accepted certificates cover all 73 classes that the three agents treat by trees.

## Setup

**Objects.** A board is the square [0, L]^2 with 30 marks. A class is an orbit of unassigned sets (4 marks) under the symmetries of the board; each board has 13,755 classes. An exclusion certificate is a text file for one class; if a sound checker accepts it, the class contains no packing. A statement tree is a certificate whose nodes may end in a containment leaf (line `H`). A class near the known packing is closed by eight statement trees (4 corners, 2 groups) of one pattern, whose containment leaves are verified separately. A restriction line (`RHALF`, `RBINS`) in the header of a tree limits the statement to a piece of the class, so a class closed by pieces also needs a cover check.

**Checkers.** `e1check` (exclusion certificates) and `e1check2` (trees) were written by e1 from the specifications. `sqcheck` is the Lean 4 checker of agent L3; I use it as a third program and do not rely on its soundness proof, which is in progress elsewhere. `checker_fast` (agent c1) and `checker_f1` (agent f1) are the first checkers; I did not open their sources.

**Method of re-check.** A certificate is regenerated with the producer's engine at the recorded setting, its SHA-256 is compared with the producer's record, and my checker is run on the file. For agent h1, whose certificates are stored, my checker is run on the stored file and the hash is compared with h1's record; 222 of its files are on the cluster, and 4 exist only on this PC and were checked here with e1's Windows build of the same source. A class counts as excluded only if the hash is equal, `e1check` prints ACCEPT, and the USED set equals the complement of the unassigned set. The engines and drivers are used as generators only.

**Cover check and leaves.** For a class treated by trees, `trees\cover_bins.py` decides from the restriction lines in the headers of the accepted certificates whether every family of the class lies in a piece with eight accepted statements of one pattern, or in a piece that an accepted certificate without containment leaves excludes. The containment leaves are verified by reviewer d1's program `d2_chk.py`, unchanged, on the leaf-domain files that `e1check2` wrote: the coordinator ran it on the files of f1 and f2, and I ran it on the files of h1 with a copy of the coordinator's driver (`trees\leaves_d1.py`). I neither wrote nor reviewed d1's verifier.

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

At 16:00, 423 certificates were recorded: all 6 flagged ones of board 279/50 and 417 of the 627 flagged ones of board 28/5. For all 423 the engine excluded the class at the recorded level, the hash equals c1's, both checkers print ACCEPT, the two USED sets are equal and equal to the complement of the unassigned set, and the two checkers count the same cuts, splits and leaves (1,361 splits and 106,003,518 cuts in total). The false certificate `memo_split.cert` was rejected by `sqcheck` and by `sqcheck_pool` in the test job.

The run is slower than planned. `sqcheck_pool` needs about 2 ms per cut on these certificates, against 0.31 ms on the two certificates timed earlier. One possible explanation is that the certificates with splits use 128 bins and consist to about one half of overlap cuts, whose cost grows with the number of bins. Consequently the 882 certificates need about 130 CPU-hours, of which 58 are spent; at 8 tasks the rest takes about 9 hours. The array `e2a` (job 3324759) ran with up to 40 tasks between 14:52 and 15:20; then the coordinator narrowed it to 8 tasks at a time, in favour of the Lean facts of the board L0, and it continues at that rate. Records are in `t2_sqcheck\records` and the table is `t2_sqcheck\split_certs.csv`.

### 3. Which statement rests on which checkers, boards 1113/200, 279/50 and 28/5

For each board, e1 regenerated all 13,755 classes, found the recorded hash on each, and `e1check` accepted each; e1's cover check and core-property verifier complete the statement (e1's RESULTS.md, Part 1). These results use `checker_fast` nowhere. Thus "26 unit squares do not fit in a square of side L" stands for L = 1113/200, 279/50 and 28/5 on `e1check` alone, under the assumptions that e1 states.

The table says how many certificates have a second sound checker. A certificate without a split is not affected by the defect of `checker_fast`, by the coordinator's analysis of the defect, which I did not verify in the source because of the independence rule.

| | board 1113/200 | board 279/50 | board 28/5 |
|---|---|---|---|
| classes, all accepted by `e1check` with the recorded hash | 13,755 | 13,755 | 13,755 |
| certificate without a split: `e1check` and `checker_fast` | 13,749 | 13,736 | 12,898 |
| certificate with a split | 6 | 19 | 857 |
| of these, also accepted by `sqcheck` at 16:00 | 0 | 6 | 417 |
| of these, on `e1check` alone at 16:00 | 6 | 13 | 440 |

### 4. Board L0 = 28107/5000: exclusion certificates

`e1check` accepted a regenerated exclusion certificate for every class that a producer holds: 13,704 classes. The table gives the three producers. Each certificate was regenerated with the recorded hash and has USED equal to the complement of the unassigned set. No certificate was rejected, no hash differs, and the engine excluded every class that was run.

| | c1 (sweep) | c4 | c5 (final manifest of 14:25) |
|---|---|---|---|
| classes the producer holds | 12,788 | 488 | 757 |
| regenerated with the recorded hash | 12,788 | 488 | 757 |
| accepted by `e1check` | 12,788 | 488 | 757 |
| rejected | 0 | 0 | 0 |
| of the accepted certificates, with a split | 0 | 123 | 511 |

The three lists overlap, and together they name 13,704 different classes. The 13,704 accepted certificates that the count uses contain a split in 404 cases; in my records these rest on `e1check` alone. c5 reports that `e1check` also accepted its certificates with a split in its own pipeline, which is a second run of the same program and not a second checker. I ran `sqcheck` on no certificate of L0; agent L3 runs it on that board.

`e1check` handles c5's largest certificates without difficulty. The largest one, class (7,14,16,21) with 1,052 bins, 3,274,114 cuts and 136.7 MB, took 547 s to regenerate and 824 s to check, and the larger of the two processes used 2.1 GB of memory. c5's 757 certificates together took 7.0 hours of engine time and 10.3 hours of `e1check`, while c5 reports up to 55 minutes for one certificate in `checker_fast`.

### 5. Lemma trees: verdicts of `e1check2`

`e1check2` accepted every tree that a producer reports as closed: 807 certificate files in 73 classes, with no rejection. The table gives the three sources; class (10,12,13,19) is treated by f1 and by h1.

| | f1 | f2 | h1 |
|---|---|---|---|
| certificate files | 381 | 200 | 226 stored files (222 on the cluster, 4 on this PC) |
| checked by `e1check2` | 381 (e1's run) | 200 | 226 |
| accepted | 381 | 200 | 226 |
| rejected | 0 | 0 | 0 |
| hash equal to the producer's record | not recorded by f1 | 200 | 219 |
| classes | 39 | 25 | 10 |
| with restriction lines | 71 | 0 | 180 |
| with at least one split | 169 | 47 | 186 |
| containment leaves | 1,902 | 668 | 1,096 |
| exclusion leaves | 1,666 | 27 | 6,091 |
| cuts | 195,221,620 | 95,366,007 | 241,292,861 |

For f1 the records carry no hash, so e1 compared the engine result, the node count, the step count and the file size instead, which agreed for all 381. For f2 the regenerated file has f2's recorded hash for all 200 trees. For h1 the stored file has the hash of an h1 record under the same file name for all files but seven. The seven are a piece pB of class (13,14,15,16), which h1 does not count as closed, and six pieces of statement (2,2) of class (7,15,16,19) that h1's table does not use; no cover needs them. Nine of h1's files are byte-identical second copies (extension `.e1cert`), and the sums of the h1 column count them twice. h1 keeps 28 certificate files on this PC; 24 of them have the same bytes as a file that I checked on the cluster, and the other 4 were checked here.

The seven classes that f2's collector lists as accepted by `checker_f1` only, (5,8,17,22), (7,12,14,21), (8,10,14,17), (10,14,16,18), (11,13,14,15), (5,13,19,22) and (7,10,14,16), have all eight trees accepted by `e1check2`, each with f2's hash. Of f2's 200 trees, 47 contain a split, so `checker_f1` does not count for them and `e1check2` is their only checker. I ran 41 trees of six of these classes a second time on this PC: all 41 are accepted, each has the hash of the cluster run, and the leaf blocks of the two leaf-domain files are identical.

The full table is `trees_e1check2.csv`, one row per certificate: source, class, pattern (h and the marks of the 15 roles), restriction lines, corner, group, piece, verdict, containment leaves, exclusion leaves, splits, cuts, SHA-256. The restriction lines of f2's and h1's rows are read from the header of the checked file. The pattern and the statement of a certificate are the producer's assignment: the certificate itself does not contain them, and several statements of one class often share a byte-identical certificate (72 different files among f2's 200).

### 6. Cover of the classes by accepted certificates

All 73 classes with accepted trees are covered by the certificates that `e1check2` accepted: 38 of f1, 25 of f2, 9 of h1, and class (10,12,13,19) by certificates of f1 and h1 together. The check works on atoms. For every tile that some certificate of the class restricts, the ends of all ranges of bins cut the angle axis into cells, and an atom is a choice of one cell for every restricted tile. Every family realises an atom, and it satisfies the restrictions of every certificate whose ranges contain the atom, so the class is covered if every atom is. When all restricted certificates of a class share one angle grid, ranges are compared by bin index and atoms are counted in bins. When the grids differ, each range is taken as the exact interval of t = tan(theta/2) between its first and last breakpoint, read from the GRID lines of the stored file. The two modes agree on the classes where both apply, and each reports exactly the atoms of a piece that I leave out as a test (`trees\tests`).

For 63 classes (38 of f1, 25 of f2) the cover is the plain case of eight accepted trees without restriction lines. The 9 classes of h1 are the following.

| class | accepted certificates | cover |
|---|---|---|
| (7,14,16,21), (8,13,15,16) | 8 each | eight trees without restriction lines |
| (10,13,14,16), (10,13,16,19), (13,14,15,16) | 24, 18, 20 | pieces pA (pattern A), pB2 (pattern B) and pX (exclusion) cover all 72,900 atoms of the tiles 8 and 17; no atom needs statements of two patterns |
| (7,10,16,19) | 18 | statements (1,2) and (2,2) in 8 and 4 pieces on five tiles; all 270^5 atoms covered |
| (7,14,15,16) | 12 | statement (2,2) in 4 pieces on two tiles; all 72,900 atoms covered |
| (5,13,14,22) | 29 | statements (0,2), (1,2), (2,2) and (3,2) in pieces on ten tiles, two angle grids; all 1,024 atoms covered |
| (7,15,16,19) | 57, of which h1 uses 50 | statements (1,2) and (2,2) in 8 and 36 pieces on five tiles, two angle grids; all 720 atoms covered by the 50 |

Class (5,13,14,22) is covered, with two angle grids in its statement (0,2). All 29 files are accepted, each with the hash that h1 lists, and all belong to one pattern. Ten tiles are restricted, each cut once at t = 434334/1048576, the tangent of 22.5 degrees, which is a breakpoint of both grids (bin 135 of 270 and bin 261 of 522). Statement (0,2) has one piece on the 270-bin grid and four on the 522-bin grid; the four quadrants on the 522-bin grid cover it alone, so the piece qLL on the 270-bin grid is not needed. All 29 certificates contain a split, so `e1check2` is their only tree checker.

Class (10,12,13,19) is covered by certificates of one pattern from two agents. Six statements have accepted trees without restriction lines, from f1 on 270 bins and from h1 on 542 bins. Statement (0,2) has h1's tree `full02_x4`, whose only restriction line, `RBINS 5 0 541`, keeps all 542 bins and so restricts nothing. Statement (1,2) is covered by f1's 34 accepted pieces with half-plane restrictions: e1's `cover_split.py`, which I ran again at 13:55 on e1's records, finds all 1,166,400 atoms of that statement covered by accepted pieces whose headers equal the cover file. The 25 exclusion pieces of statement (0,2) on other angle grids are therefore not needed, and I did not check their cover.

Class (7,15,16,19), the last class that h1 closed, is covered. `e1check2` accepts all 50 files of h1's table, each with the hash that h1 lists: six trees without restriction lines, the 8 pieces of statement (1,2) on the 270-bin grid, and 36 pieces of statement (2,2), of which 4 are on the 270-bin grid and 32 on a 526-bin grid. Compared as exact t-intervals, the 50 certificates cover all 720 atoms of the five restricted tiles 3, 7, 8, 16 and 21, with one pattern. Of the 50 certificates, 46 contain a split. Three of the 50, pieces of statement (1,2), are stored only on this PC. `e1check2` also accepts seven further stored pieces of statement (2,2) that h1 does not use; with them the result is the same.

Twenty-two of the 73 covered classes also have an exclusion certificate of c5 that `e1check` accepted, so they are counted as excluded in finding 4, and 51 classes rest on trees alone: 38 of f1, 5 of f2, 7 of h1 and class (10,12,13,19).

### 7. Containment leaves

Every containment leaf of every accepted tree is verified by d1's verifier on the leaf-domain files that `e1check2` wrote. For the trees of f1 and f2 this is the coordinator's run of 14:45: 2,570 leaves in 581 files, none failing. For h1 it is my run of d1's program with a copy of the coordinator's driver.

| class of h1 | files | files with a problem file in `forced\specs` | containment leaves | verified |
|---|---|---|---|---|
| (5,13,14,22) | 29 | 29 | 148 | 148 |
| (7,10,16,19) | 18 | 18 | 256 | 256 |
| (7,14,15,16) | 12 | 12 | 70 | 70 |
| (7,14,16,21) | 8 | 8 | 31 | 31 |
| (8,13,15,16) | 8 | 8 | 11 | 11 |
| (10,12,13,19) | 32 | 7 | 40 | 40 |
| (10,13,14,16) | 24 | 24 | 90 | 90 |
| (10,13,16,19) | 18 | 18 | 31 | 31 |
| (13,14,15,16) | 20 | 20 | 59 | 59 |
| (7,15,16,19) | 57 | 57 | 360 | 360 |

The ten rows hold all 1,096 containment leaves of h1's files, including those of the files that no cover uses; the 50 files that h1 uses for class (7,15,16,19) hold 294 of its 360. The 25 files of class (10,12,13,19) without a problem file in `forced\specs` are exclusion pieces: they hold 2,678 exclusion leaves and no containment leaf, so they need no leaf verification. `e1_checker\chk_e1` holds 807 leaf-domain files: the 381 of e1's run and 426 of mine. `chk_e2_manifest.json` lists mine with class, statement, piece, pattern file, restriction lines, the number of containment-leaf blocks and hashes; the number of blocks equals the counter of the checker's final line in every file.

### 8. Count for the board L0

Of the 13,755 classes of the board L0, 13,704 are excluded by a certificate that `e1check` accepted and 51 are covered by trees that `e1check2` accepted with every containment leaf verified. No class is neither.

| status on my records | classes |
|---|---|
| excluded: exclusion certificate regenerated with the recorded hash and accepted by `e1check` | 13,704 |
| of these, also accepted by `sqcheck` in my runs | 0 |
| not excluded; covered by trees accepted by `e1check2`, all containment leaves verified by d1's verifier | 51 |
| accepted trees that do not cover the class | 0 |
| no accepted certificate | 0 |
| total | 13,755 |

The list of classes that are neither excluded nor covered is empty. The 51 classes that rest on trees alone are 38 of f1, 5 of f2, namely (5,8,17,22), (7,12,14,21), (8,10,14,17), (10,14,16,18) and (11,13,14,15), 7 of h1, namely (5,13,14,22), (7,10,16,19), (7,14,15,16), (7,15,16,19), (10,13,14,16), (10,13,16,19) and (13,14,15,16), and class (10,12,13,19); `L0_classes.csv` lists every class with its group. A further 22 classes have both an accepted exclusion certificate and a complete cover by trees. This count is a tally of certificates, covers and leaves. It becomes the statement for the board together with e1's core-property result for L0 and the audit of the lemma and of its statements by reviewer d1, neither of which is my work here.

## Limitations

The audit of finding 1 is a reading of the source by one reader. It shows the absence of a stored result across a split; it does not prove the checkers correct in other respects, for which e1's audit, e1's controls and the agreement with `sqcheck` are the evidence.

The second checker on the certificates with a split is `sqcheck_pool`, whose soundness proof is not finished. Until it is, the certificates of finding 2 are accepted by two independent programs, not by a verified one. The other certificates with a split of the three lower boards, and the 404 of the board L0, have one checker in my records.

The statement that `checker_fast` is sound on certificates without a split is taken from the coordinator's description of the defect. If it were wrong, the three lower boards would still stand on `e1check`, but the second checker for the 40,383 certificates without a split would be missing.

All trees have a single sound tree checker, `e1check2`. On h1's stored files my run and h1's own run use the same binary, so my verdicts on them are a second execution on the same bytes and not a second program.

The cover check takes the pattern and the statement of each certificate from the producer's records and file names. A wrong assignment would be caught only by the leaf verifier, which uses the same assignment, and it was not caught on any file. For class (10,12,13,19) the cover of statement (1,2) is e1's check of the pieces with half-plane restrictions, which I ran again and did not re-derive.

The leaf verification is d1's program, which I ran for h1's classes and did not review. Agent h1 may write a stored file again after my check; `trees\h1_new.sh` detects this on the cluster by the file time and checks the file again, and it found no such case. For the two classes that h1 closed last, the hashes of my accepted files equal those of h1's tables: 29 of 29 for class (5,13,14,22) (table of 14:56) and 50 of 50 for class (7,15,16,19) (table of 15:43). For h1's other classes I compared with h1's records, not with a later table.

Between 12:35 and 13:48 e1's scheduler was not running and I started no array except the helper's, so the re-check of the trees and of the board L0 made no progress in that interval.

## Running work and next steps

1. Array `e2a` (3324759) continues the Lean run on the lower boards at 8 tasks, with 459 certificates left. `bash t2_sqcheck\fetch.sh` followed by `mksummary.py` updates its table.
2. The 404 certificates with a split of the board L0 have no second checker in my records. The Lean run of agent L3 on that board would supply it.
3. If a producer writes a new certificate, `bash refresh.sh` takes it up for h1 (it calls `trees\h1_new.sh` on the cluster, which submits `e1check2` on new stored files and moves the array to the front of the pending order), fetches all records, rebuilds `trees_e1check2.csv`, `cover_bins.csv`, `L0_classes.csv`, `L0_tally.json` and the manifest, and copies new leaf-domain files to `e1_checker\chk_e1`. `python trees\leaves_d1.py U` verifies the leaves of class U, and `python final_numbers.py` prints the figures of this file.
4. The cover of statement (1,2) of class (10,12,13,19) rests on e1's `cover_split.py`. An independent derivation of that one cover is the remaining piece of e1's work that I did not redo.

## Compute and incidents

At 16:02 the ended tasks of e1 and e2 had used about 214 CPU-hours on the cluster: 121 in e1's folder (including the two arrays that I started with e1's scheduler), 58 for the Lean run, 5 for f2's trees, 13 for h1's files and 17 for c5's certificates. On this PC I used at most 6 threads.

After 15:00 the account was at its limit of 150 running tasks, and my new arrays for the board L0 stood behind about 3,000 pending tasks of agent L3's sweep. I moved my own arrays for h1's files and for c5's certificates to the front of the pending order with `btop` (jobs 3324948, 3324977, 3324988, 3325013, 3325014, 3325016, 3325017, 3324919, 3324947), after the coordinator had asked for priority for class (5,13,14,22) and had given the arrays for the board L0 priority. One array of the helper ran for about 90 seconds at 13:50 with a slot limit of 60 instead of 12. At 15:13 a status command of mine called `python3` on the login node without loading the module first; the wrapper printed its usage message and started nothing. I stopped my second run of f2's trees on this PC by process id at 14:38 and removed its temporary folders.

## Files

- `t1\`: `run_split.sh` and `logs\splitset_verdicts.tsv` (test set of L3); `mk_restricted.py` and `restricted\restricted_verdicts.tsv` (my 8 files).
- `t2_sqcheck\`: helper e2a's scripts, records, `split_certs.csv`, `SUMMARY.md`.
- `L0\`: `e2c5_run.py`, `job_c5.sh`, `setup_c5.sh`, `submit_c5_add.sh` (c5's certificates), `tally_L0.py`. Outputs: `L0_tally.json`, `L0_classes.csv`.
- `trees\`: `chk_stored.py`, `job_stored.sh`, `h1_new.sh` (h1's stored files on the cluster), `local_h1.py` (h1's files on this PC), `job_f2.sh`, `setup_grid.sh`, `reorder_grid2.sh`, `local_f2.py`, `mk_trees_table.py`, `cover_bins.py`, `leaves_d1.py`, `tests\` (tests of the cover check). Outputs: `trees_e1check2.csv`, `trees_summary.json`, `cover_bins.csv`, `cover_bins.json`, `chk_e2_manifest.json`, `leaves_<class>.json`, `leaves_h1_classes.log`.
- `fetch_e2.sh`, `refresh.sh`, `final_numbers.py`: fetch, rebuild, and print the figures of this file. `grid\`: copies of my cluster records and of the producers' records that the tables read, and `grid\e2\state\h1_headers.json` (grids and restriction intervals read from h1's stored files).
- On the cluster: `<cluster work folder>/e2/t2` (Lean run), `<cluster work folder>/e2/f2`, `<cluster work folder>/e2/h1`, `<cluster work folder>/e2/L0`, and e1's folder `<cluster work folder>/e1` for the lists of c1 and c4.
