# Status of the classes at U + 2.504e-4 handled by agent h1

Written by `forced/class_report.py` at 15:47:17 (clock of this PC) from the records `forced/grid_fnodes.jsonl` and `forced/local_nodes.jsonl`.

Rules. The checker of record is `e1check2`. A certificate (one tree) is proved when `e1check2` accepts it and every containment leaf is verified, on the node states that `e1check2` wrote, by f1's `leafcheck.py` and by d1's verifier `d2_chk.py`. A piece with a pattern is closed when the eight statements (4 corners, groups 1 and 2) of the pattern are proved under the restriction lines of the piece; a statement is proved by its whole tree or by pieces of the tree that are all proved and keep every signature. An exclusion piece is closed when one certificate without containment leaf is proved under its restriction lines. A class is closed when every signature (one angle bin for each restricted tile) is kept by a closed piece. The statement names are corner,group with corners 0 = south-west, 1 = south-east, 2 = north-west, 3 = north-east. The column of `checker_f1` is a comparison and decides nothing.

## Classes

| class | class closed | closed pieces | statements proved without restriction of the class (whole tree or pieces of the statement) | cover: signatures decided, all kept by a closed piece | certificates accepted by e1check2 in the closed pieces | containment leaves in them | verified by leafcheck | verified by d1 | restriction lines read from the certificate headers |
|---|---|---|---|---|---|---|---|---|---|
| (10,13,14,16) | yes | pA, pB2, pX | not run (the class is closed by its pieces) | 72900, yes | 17 | 30 | 30 | 30 | yes |
| (10,13,16,19) | yes | pA, pB2, pX | not run (the class is closed by its pieces) | 72900, yes | 17 | 26 | 26 | 26 | yes |
| (13,14,15,16) | yes | pA, pB2, pX | not run (the class is closed by its pieces) | 72900, yes | 17 | 34 | 34 | 34 | yes |
| (5,13,14,22) | yes | whole class | 8 of 8; in pieces: 0,2 1,2 2,2 3,2 | one piece without restriction | 29 | 148 | 148 | 148 | yes |
| (7,10,16,19) | yes | whole class | 8 of 8; in pieces: 1,2 2,2 | one piece without restriction | 18 | 256 | 256 | 256 | yes |
| (7,14,15,16) | yes | whole class | 8 of 8 | one piece without restriction | 8 | 65 | 65 | 65 | yes |
| (7,14,16,21) | yes | whole class | 8 of 8 | one piece without restriction | 8 | 31 | 31 | 31 | yes |
| (7,15,16,19) | yes | whole class | 8 of 8; in pieces: 1,2 2,2 | one piece without restriction | 50 | 294 | 294 | 294 | yes |
| (8,13,15,16) | yes | whole class | 8 of 8 | one piece without restriction | 8 | 11 | 11 | 11 | yes |

## Pieces

| class | piece | restriction lines | pattern (h; marks of the 15 roles) | closed by the engine | accepted by e1check2 | proved (e1check2, leaves verified twice) | checker_f1 accepts (comparison) | nodes | containment leaves | of these verified by leafcheck | verified by the verifier of d1 | exclusion leaves | headers read | piece closed |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| (10,13,14,16) | pA | RBINS 8 0 67; RBINS 8 202 269 | A: h = (0,0,0); 0 5 3 8 25 20 28 23 11 21 12 7 17 9 24 | 8 of 8 | 8 | 8 | 8 | 24 | 16 | 16 | 16 | 0 | yes | yes |
| (10,13,14,16) | pB | RBINS 8 68 201 | B: h = (0,1,0); 4 9 1 6 29 24 26 21 8 18 17 12 22 5 20 | 7 of 8 | 7 | 7 | 4 | 612 | 73 | 60 | 60 | 228 | no | no |
| (10,13,14,16) | pB2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | B: h = (0,1,0); 4 9 1 6 29 24 26 21 8 18 17 12 22 5 20 | 8 of 8 | 8 | 8 | 0 | 20 | 14 | 14 | 14 | 0 | yes | yes |
| (10,13,14,16) | pX | RBINS 8 68 201; RBINS 17 68 201 | exclusion (run with pattern B) | 1 of 1 | 1 | 1 | 1 | 19 | 0 | 0 | 0 | 10 | yes | yes |
| (10,13,16,19) | pA | RBINS 8 0 67; RBINS 8 202 269 | A: h = (0,0,0); 0 5 3 8 25 20 28 23 11 21 12 7 17 9 24 | 8 of 8 | 8 | 8 | 3 | 18 | 13 | 13 | 13 | 0 | yes | yes |
| (10,13,16,19) | pB | RBINS 8 68 201 | B: h = (0,1,0); 4 9 1 6 29 24 26 21 8 18 17 12 22 5 20 | 1 of 1 | 1 | 1 | 1 | 21 | 5 | 5 | 5 | 6 | yes | no |
| (10,13,16,19) | pB2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | B: h = (0,1,0); 4 9 1 6 29 24 26 21 8 18 17 12 22 5 20 | 8 of 8 | 8 | 8 | 0 | 18 | 13 | 13 | 13 | 0 | yes | yes |
| (10,13,16,19) | pX | RBINS 8 68 201; RBINS 17 68 201 | exclusion (run with pattern B) | 1 of 1 | 1 | 1 | 0 | 19 | 0 | 0 | 0 | 10 | yes | yes |
| (13,14,15,16) | pA | RBINS 8 0 67; RBINS 8 202 269 | A: h = (0,0,0); 0 5 3 8 25 20 28 23 11 21 12 7 17 9 24 | 8 of 8 | 8 | 8 | 8 | 26 | 17 | 17 | 17 | 0 | yes | yes |
| (13,14,15,16) | pB | RBINS 8 68 201 | B: h = (0,1,0); 4 9 1 6 29 24 26 21 8 18 17 12 22 5 20 | 3 of 3 | 2 | 2 | 0 | 95 | 25 | 17 | 17 | 24 | no | no |
| (13,14,15,16) | pB2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | B: h = (0,1,0); 4 9 1 6 29 24 26 21 8 18 17 12 22 5 20 | 8 of 8 | 8 | 8 | 0 | 26 | 17 | 17 | 17 | 0 | yes | yes |
| (13,14,15,16) | pX | RBINS 8 68 201; RBINS 17 68 201 | exclusion (run with pattern B) | 1 of 1 | 1 | 1 | 0 | 23 | 0 | 0 | 0 | 12 | yes | yes |
| (5,13,14,22) | whole class | none | A: h = (0,1,0); 4 9 1 6 29 24 26 21 8 18 17 12 16 10 20 | 4 of 4 | 4 | 4 | 0 | 124 | 32 | 32 | 32 | 32 | yes | yes |
| (5,13,14,22) | statement 0,2 in 8 pieces | RBINS on the tiles 4, 8 (lines in the certificate table) | A: same pattern | 5 of 8 | 5 | 5 | 0 | 1877 | 92 | 40 | 40 | 837 | yes | yes (72900 signatures) |
| (5,13,14,22) | statement 1,2 in 8 pieces | RBINS on the tiles 1, 5, 9 (lines in the certificate table) | A: same pattern | 8 of 8 | 8 | 8 | 0 | 24 | 8 | 8 | 8 | 8 | yes | yes (19683000 signatures) |
| (5,13,14,22) | statement 2,2 in 4 pieces | RBINS on the tiles 20, 25 (lines in the certificate table) | A: same pattern | 4 of 4 | 4 | 4 | 0 | 982 | 60 | 60 | 60 | 433 | yes | yes (72900 signatures) |
| (5,13,14,22) | statement 3,2 in 8 pieces | RBINS on the tiles 17, 18, 22 (lines in the certificate table) | A: same pattern | 8 of 8 | 8 | 8 | 0 | 24 | 8 | 8 | 8 | 8 | yes | yes (19683000 signatures) |
| (7,10,16,19) | whole class | none | A: h = (0,0,0); 0 5 3 8 25 20 28 23 11 21 12 13 17 9 24 | 6 of 6 | 6 | 6 | 0 | 314 | 44 | 44 | 44 | 116 | yes | yes |
| (7,10,16,19) | statement 1,2 in 8 pieces | RBINS on the tiles 3, 7, 8 (lines in the certificate table) | A: same pattern | 8 of 8 | 8 | 8 | 0 | 1300 | 127 | 127 | 127 | 527 | yes | yes (19683000 signatures) |
| (7,10,16,19) | statement 2,2 in 4 pieces | RBINS on the tiles 16, 21 (lines in the certificate table) | A: same pattern | 4 of 4 | 4 | 4 | 0 | 380 | 85 | 85 | 85 | 107 | yes | yes (72900 signatures) |
| (7,14,15,16) | whole class | none | A: h = (0,0,0); 0 5 3 8 25 20 28 23 11 21 12 13 17 9 24 | 8 of 8 | 8 | 8 | 0 | 756 | 65 | 65 | 65 | 317 | yes | yes |
| (7,14,16,21) | whole class | none | A: h = (0,0,0); 0 5 3 8 25 20 28 23 11 15 12 13 17 9 24 | 8 of 8 | 8 | 8 | 0 | 180 | 31 | 31 | 31 | 63 | yes | yes |
| (7,15,16,19) | whole class | none | A: h = (0,0,0); 0 5 3 8 25 20 28 23 11 21 12 13 17 9 24 | 6 of 7 | 6 | 6 | 0 | 2077 | 124 | 45 | 45 | 905 | yes | yes |
| (7,15,16,19) | statement 1,2 in 8 pieces | RBINS on the tiles 3, 7, 8 (lines in the certificate table) | A: same pattern | 8 of 8 | 8 | 8 | 0 | 1110 | 103 | 103 | 103 | 456 | yes | yes (19683000 signatures) |
| (7,15,16,19) | statement 2,2 in 49 pieces | RBINS on the tiles 16, 21 (lines in the certificate table) | A: same pattern | 43 of 49 | 36 | 36 | 0 | 3839 | 366 | 147 | 147 | 1533 | yes | yes (72900 signatures) |
| (8,13,15,16) | whole class | none | A: h = (0,1,0); 4 9 1 6 29 24 26 21 14 18 17 12 22 5 20 | 8 of 8 | 8 | 8 | 0 | 14 | 11 | 11 | 11 | 0 | yes | yes |

## Certificates

| class | piece | statement (corner, group) | restriction lines | engine | nodes | exclusion leaves | containment leaves | e1check2 | leaves verified by leafcheck | leaves verified by d1 | proved | SHA-256 of the certificate (first 16 digits) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| (10,13,14,16) | pA | 0,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 11 | 0 | 6 | ACCEPT | 6 | 6 | yes | 655d510b89eb7bf4 |
| (10,13,14,16) | pA | 0,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | ac537602ebdf27d3 |
| (10,13,14,16) | pA | 1,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | ac537602ebdf27d3 |
| (10,13,14,16) | pA | 1,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | ac537602ebdf27d3 |
| (10,13,14,16) | pA | 2,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 3 | 0 | 2 | ACCEPT | 2 | 2 | yes | e8f57bd8609abcbf |
| (10,13,14,16) | pA | 2,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | ac537602ebdf27d3 |
| (10,13,14,16) | pA | 3,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | ea245270045b7a72 |
| (10,13,14,16) | pA | 3,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | ac537602ebdf27d3 |
| (10,13,14,16) | pB | 0,1 | RBINS 8 68 201 | CLOSED | 27 | 8 | 6 | ACCEPT | 6 | 6 | yes | d1a58f9f2085dea5 |
| (10,13,14,16) | pB | 0,2 | RBINS 8 68 201 | UNDECIDED | 285 | 121 | 13 | not | 0 | 0 | no |  |
| (10,13,14,16) | pB | 1,1 | RBINS 8 68 201 | CLOSED | 37 | 8 | 11 | ACCEPT | 11 | 11 | yes | c3b6aa59373cddfc |
| (10,13,14,16) | pB | 1,2 | RBINS 8 68 201 | CLOSED | 31 | 8 | 8 | ACCEPT | 8 | 8 | yes | 7b013bd642cb8cd5 |
| (10,13,14,16) | pB | 2,1 | RBINS 8 68 201 | CLOSED | 49 | 14 | 11 | ACCEPT | 11 | 11 | yes | bb78c924ffed13a1 |
| (10,13,14,16) | pB | 2,2 | RBINS 8 68 201 | CLOSED | 85 | 35 | 8 | ACCEPT | 8 | 8 | yes | e35fb5f107f73ad4 |
| (10,13,14,16) | pB | 3,1 | RBINS 8 68 201 | CLOSED | 47 | 16 | 8 | ACCEPT | 8 | 8 | yes | 6f6befc13046820c |
| (10,13,14,16) | pB | 3,2 | RBINS 8 68 201 | CLOSED | 51 | 18 | 8 | ACCEPT | 8 | 8 | yes | 8126960d21e62709 |
| (10,13,14,16) | pB2 | 0,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | c1088666d8d669c0 |
| (10,13,14,16) | pB2 | 0,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 00fc2338f03e5fd2 |
| (10,13,14,16) | pB2 | 1,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | 70126c48b4c1a17f |
| (10,13,14,16) | pB2 | 1,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 00fc2338f03e5fd2 |
| (10,13,14,16) | pB2 | 2,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | a50f735d2790ee05 |
| (10,13,14,16) | pB2 | 2,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 00fc2338f03e5fd2 |
| (10,13,14,16) | pB2 | 3,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 00fc2338f03e5fd2 |
| (10,13,14,16) | pB2 | 3,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 00fc2338f03e5fd2 |
| (10,13,14,16) | pX | 0,1 | RBINS 8 68 201; RBINS 17 68 201 | EXCLUDED | 19 | 10 | 0 | ACCEPT | 0 | 0 | yes | 45fbb02a82573550 |
| (10,13,16,19) | pA | 0,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | ea090b021f8edc74 |
| (10,13,16,19) | pA | 0,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | d3e8bee1ea7e3697 |
| (10,13,16,19) | pA | 1,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | d3e8bee1ea7e3697 |
| (10,13,16,19) | pA | 1,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | d3e8bee1ea7e3697 |
| (10,13,16,19) | pA | 2,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 3 | 0 | 2 | ACCEPT | 2 | 2 | yes | bc89ba5d6502f592 |
| (10,13,16,19) | pA | 2,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | d3e8bee1ea7e3697 |
| (10,13,16,19) | pA | 3,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | f3ca548018681ee9 |
| (10,13,16,19) | pA | 3,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | d3e8bee1ea7e3697 |
| (10,13,16,19) | pB | 0,1 | RBINS 8 68 201 | CLOSED | 21 | 6 | 5 | ACCEPT | 5 | 5 | yes | 67b2313d07a1313c |
| (10,13,16,19) | pB2 | 0,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 3 | 0 | 2 | ACCEPT | 2 | 2 | yes | a2bfee25cb1baff3 |
| (10,13,16,19) | pB2 | 0,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | d9164c84e3ff4f07 |
| (10,13,16,19) | pB2 | 1,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | 8930cdcee9695342 |
| (10,13,16,19) | pB2 | 1,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | d9164c84e3ff4f07 |
| (10,13,16,19) | pB2 | 2,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | 59371b7c3c36ed8d |
| (10,13,16,19) | pB2 | 2,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | d9164c84e3ff4f07 |
| (10,13,16,19) | pB2 | 3,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | d9164c84e3ff4f07 |
| (10,13,16,19) | pB2 | 3,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | d9164c84e3ff4f07 |
| (10,13,16,19) | pX | 0,1 | RBINS 8 68 201; RBINS 17 68 201 | EXCLUDED | 19 | 10 | 0 | ACCEPT | 0 | 0 | yes | 680b7e9c61a1f75c |
| (13,14,15,16) | pA | 0,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 11 | 0 | 6 | ACCEPT | 6 | 6 | yes | 45ac419aa1718517 |
| (13,14,15,16) | pA | 0,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | f71511ee60c91e69 |
| (13,14,15,16) | pA | 1,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | f71511ee60c91e69 |
| (13,14,15,16) | pA | 1,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | f71511ee60c91e69 |
| (13,14,15,16) | pA | 2,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | 886c0812d53f6461 |
| (13,14,15,16) | pA | 2,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | f71511ee60c91e69 |
| (13,14,15,16) | pA | 3,1 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | 5e406d914fdcc623 |
| (13,14,15,16) | pA | 3,2 | RBINS 8 0 67; RBINS 8 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | f71511ee60c91e69 |
| (13,14,15,16) | pB | 0,1 | RBINS 8 68 201 | CLOSED | 27 | 8 | 6 | ACCEPT | 6 | 6 | yes | 110163ca47c68802 |
| (13,14,15,16) | pB | 1,1 | RBINS 8 68 201 | CLOSED | 37 | 8 | 11 | ACCEPT | 11 | 11 | yes | 40c97645c7ccdded |
| (13,14,15,16) | pB | 1,2 | RBINS 8 68 201 | CLOSED | 31 | 8 | 8 | not | 0 | 0 | no |  |
| (13,14,15,16) | pB2 | 0,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | 4b4895e84e11ebb0 |
| (13,14,15,16) | pB2 | 0,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 7ec699a8ba764b30 |
| (13,14,15,16) | pB2 | 1,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | 84cd6f816c15dc39 |
| (13,14,15,16) | pB2 | 1,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 7ec699a8ba764b30 |
| (13,14,15,16) | pB2 | 2,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 11 | 0 | 6 | ACCEPT | 6 | 6 | yes | a3e5efd6626fe650 |
| (13,14,15,16) | pB2 | 2,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 7ec699a8ba764b30 |
| (13,14,15,16) | pB2 | 3,1 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 7ec699a8ba764b30 |
| (13,14,15,16) | pB2 | 3,2 | RBINS 8 68 201; RBINS 17 0 67; RBINS 17 202 269 | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 7ec699a8ba764b30 |
| (13,14,15,16) | pX | 0,1 | RBINS 8 68 201; RBINS 17 68 201 | EXCLUDED | 23 | 12 | 0 | ACCEPT | 0 | 0 | yes | b0bbba74202bc9b3 |
| (5,13,14,22) | whole class | 0,1 | none | CLOSED | 31 | 8 | 8 | ACCEPT | 8 | 8 | yes | 13bfa0e95b09541a |
| (5,13,14,22) | whole class | 1,1 | none | CLOSED | 21 | 4 | 7 | ACCEPT | 7 | 7 | yes | 8683a3f397aa6579 |
| (5,13,14,22) | whole class | 2,1 | none | CLOSED | 41 | 12 | 9 | ACCEPT | 9 | 9 | yes | d1702d9ceee0eda7 |
| (5,13,14,22) | whole class | 3,1 | none | CLOSED | 31 | 8 | 8 | ACCEPT | 8 | 8 | yes | 98fd6bfba0054ab8 |
| (5,13,14,22) | statement piece qHH | 0,2 | RBINS 4 135 269; RBINS 8 135 269 | UNDECIDED | 432 | 212 | 1 | not | 0 | 0 | no |  |
| (5,13,14,22) | statement piece qHL | 0,2 | RBINS 4 135 269; RBINS 8 0 134 | UNDECIDED | 564 | 227 | 48 | not | 0 | 0 | no |  |
| (5,13,14,22) | statement piece qLH | 0,2 | RBINS 4 0 134; RBINS 8 135 269 | UNDECIDED | 398 | 194 | 3 | not | 0 | 0 | no |  |
| (5,13,14,22) | statement piece qLL | 0,2 | RBINS 4 0 134; RBINS 8 0 134 | CLOSED | 315 | 126 | 32 | ACCEPT | 32 | 32 | yes | 2c4975c4e5510885 |
| (5,13,14,22) | statement piece qwHH | 0,2 | RBINS 4 261 521; RBINS 8 261 521 | CLOSED | 47 | 22 | 2 | ACCEPT | 2 | 2 | yes | fb6783ff066fb2c9 |
| (5,13,14,22) | statement piece qwHL | 0,2 | RBINS 4 261 521; RBINS 8 0 260 | CLOSED | 37 | 17 | 2 | ACCEPT | 2 | 2 | yes | 9c0b039026b3f232 |
| (5,13,14,22) | statement piece qwLH | 0,2 | RBINS 4 0 260; RBINS 8 261 521 | CLOSED | 43 | 20 | 2 | ACCEPT | 2 | 2 | yes | 797178540c114f37 |
| (5,13,14,22) | statement piece qwLL | 0,2 | RBINS 4 0 260; RBINS 8 0 260 | CLOSED | 41 | 19 | 2 | ACCEPT | 2 | 2 | yes | 6ab7b0aba04221d0 |
| (5,13,14,22) | statement piece qHHH | 1,2 | RBINS 1 135 269; RBINS 5 135 269; RBINS 9 135 269 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | c2a221af96eddd51 |
| (5,13,14,22) | statement piece qHHL | 1,2 | RBINS 1 135 269; RBINS 5 135 269; RBINS 9 0 134 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | 1ca4b7c77d559420 |
| (5,13,14,22) | statement piece qHLH | 1,2 | RBINS 1 135 269; RBINS 5 0 134; RBINS 9 135 269 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | 3ac5b01576ed26ac |
| (5,13,14,22) | statement piece qHLL | 1,2 | RBINS 1 135 269; RBINS 5 0 134; RBINS 9 0 134 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | ab82e1eb4db44e7c |
| (5,13,14,22) | statement piece qLHH | 1,2 | RBINS 1 0 134; RBINS 5 135 269; RBINS 9 135 269 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | c045c6fd7dc5c339 |
| (5,13,14,22) | statement piece qLHL | 1,2 | RBINS 1 0 134; RBINS 5 135 269; RBINS 9 0 134 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | f93b403777efbc4a |
| (5,13,14,22) | statement piece qLLH | 1,2 | RBINS 1 0 134; RBINS 5 0 134; RBINS 9 135 269 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | f3546cbb867c9127 |
| (5,13,14,22) | statement piece qLLL | 1,2 | RBINS 1 0 134; RBINS 5 0 134; RBINS 9 0 134 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | e53e1deefe8715c0 |
| (5,13,14,22) | statement piece qHH | 2,2 | RBINS 25 135 269; RBINS 20 135 269 | CLOSED | 55 | 19 | 9 | ACCEPT | 9 | 9 | yes | 9891e88cb48c25aa |
| (5,13,14,22) | statement piece qHL | 2,2 | RBINS 25 135 269; RBINS 20 0 134 | CLOSED | 441 | 201 | 20 | ACCEPT | 20 | 20 | yes | 357587b2a35144cc |
| (5,13,14,22) | statement piece qLH | 2,2 | RBINS 25 0 134; RBINS 20 135 269 | CLOSED | 97 | 34 | 15 | ACCEPT | 15 | 15 | yes | 8e1810231d5b4c1f |
| (5,13,14,22) | statement piece qLL | 2,2 | RBINS 25 0 134; RBINS 20 0 134 | CLOSED | 389 | 179 | 16 | ACCEPT | 16 | 16 | yes | 4582cf82d8f396e0 |
| (5,13,14,22) | statement piece qHHH | 3,2 | RBINS 22 135 269; RBINS 18 135 269; RBINS 17 135 269 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | b3a53140bdbc4e06 |
| (5,13,14,22) | statement piece qHHL | 3,2 | RBINS 22 135 269; RBINS 18 135 269; RBINS 17 0 134 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | e7269e496be241fb |
| (5,13,14,22) | statement piece qHLH | 3,2 | RBINS 22 135 269; RBINS 18 0 134; RBINS 17 135 269 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | 314b3ad72b9c5152 |
| (5,13,14,22) | statement piece qHLL | 3,2 | RBINS 22 135 269; RBINS 18 0 134; RBINS 17 0 134 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | 858eb129bf08c41e |
| (5,13,14,22) | statement piece qLHH | 3,2 | RBINS 22 0 134; RBINS 18 135 269; RBINS 17 135 269 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | 189209573dea305f |
| (5,13,14,22) | statement piece qLHL | 3,2 | RBINS 22 0 134; RBINS 18 135 269; RBINS 17 0 134 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | d364e94656c906a6 |
| (5,13,14,22) | statement piece qLLH | 3,2 | RBINS 22 0 134; RBINS 18 0 134; RBINS 17 135 269 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | bb2412ae5e1a3b69 |
| (5,13,14,22) | statement piece qLLL | 3,2 | RBINS 22 0 134; RBINS 18 0 134; RBINS 17 0 134 | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | 15870fba95e3400c |
| (7,10,16,19) | whole class | 0,1 | none | CLOSED | 27 | 8 | 6 | ACCEPT | 6 | 6 | yes | 5513b62428c15f67 |
| (7,10,16,19) | whole class | 0,2 | none | CLOSED | 213 | 87 | 20 | ACCEPT | 20 | 20 | yes | 04e20e6e199079aa |
| (7,10,16,19) | whole class | 1,1 | none | CLOSED | 7 | 2 | 2 | ACCEPT | 2 | 2 | yes | 1e97988802636592 |
| (7,10,16,19) | whole class | 2,1 | none | CLOSED | 15 | 4 | 4 | ACCEPT | 4 | 4 | yes | 066e145eb43b6c9c |
| (7,10,16,19) | whole class | 3,1 | none | CLOSED | 13 | 3 | 4 | ACCEPT | 4 | 4 | yes | 5fb982691eb62b70 |
| (7,10,16,19) | whole class | 3,2 | none | CLOSED | 39 | 12 | 8 | ACCEPT | 8 | 8 | yes | a5ac026549accbe4 |
| (7,10,16,19) | statement piece qHHH | 1,2 | RBINS 3 135 269; RBINS 7 135 269; RBINS 8 135 269 | CLOSED | 165 | 68 | 15 | ACCEPT | 15 | 15 | yes | f1b0d95f7dbcd56d |
| (7,10,16,19) | statement piece qHHL | 1,2 | RBINS 3 135 269; RBINS 7 135 269; RBINS 8 0 134 | CLOSED | 185 | 75 | 18 | ACCEPT | 18 | 18 | yes | 855b94b21aadd21f |
| (7,10,16,19) | statement piece qHLH | 1,2 | RBINS 3 135 269; RBINS 7 0 134; RBINS 8 135 269 | CLOSED | 195 | 80 | 18 | ACCEPT | 18 | 18 | yes | 46ca71a267091809 |
| (7,10,16,19) | statement piece qHLL | 1,2 | RBINS 3 135 269; RBINS 7 0 134; RBINS 8 0 134 | CLOSED | 189 | 81 | 14 | ACCEPT | 14 | 14 | yes | 839039e187450a11 |
| (7,10,16,19) | statement piece qLHH | 1,2 | RBINS 3 0 134; RBINS 7 135 269; RBINS 8 135 269 | CLOSED | 139 | 53 | 17 | ACCEPT | 17 | 17 | yes | 3b2773b91dc9e7b1 |
| (7,10,16,19) | statement piece qLHL | 1,2 | RBINS 3 0 134; RBINS 7 135 269; RBINS 8 0 134 | CLOSED | 161 | 64 | 17 | ACCEPT | 17 | 17 | yes | cdf821e10b5aa2cb |
| (7,10,16,19) | statement piece qLLH | 1,2 | RBINS 3 0 134; RBINS 7 0 134; RBINS 8 135 269 | CLOSED | 131 | 50 | 16 | ACCEPT | 16 | 16 | yes | 454422836a098b1d |
| (7,10,16,19) | statement piece qLLL | 1,2 | RBINS 3 0 134; RBINS 7 0 134; RBINS 8 0 134 | CLOSED | 135 | 56 | 12 | ACCEPT | 12 | 12 | yes | 5a68a92c8bdd5b6d |
| (7,10,16,19) | statement piece qHH | 2,2 | RBINS 16 135 269; RBINS 21 135 269 | CLOSED | 85 | 25 | 18 | ACCEPT | 18 | 18 | yes | d5be502316112c76 |
| (7,10,16,19) | statement piece qHL | 2,2 | RBINS 16 135 269; RBINS 21 0 134 | CLOSED | 173 | 47 | 40 | ACCEPT | 40 | 40 | yes | 04ba902fcc55226d |
| (7,10,16,19) | statement piece qLH | 2,2 | RBINS 16 0 134; RBINS 21 135 269 | CLOSED | 75 | 21 | 17 | ACCEPT | 17 | 17 | yes | b8a93990ab8a9e72 |
| (7,10,16,19) | statement piece qLL | 2,2 | RBINS 16 0 134; RBINS 21 0 134 | CLOSED | 47 | 14 | 10 | ACCEPT | 10 | 10 | yes | ec009b1ecb75ef95 |
| (7,14,15,16) | whole class | 0,1 | none | CLOSED | 35 | 8 | 10 | ACCEPT | 10 | 10 | yes | c4a253bf2f53da45 |
| (7,14,15,16) | whole class | 0,2 | none | CLOSED | 15 | 4 | 4 | ACCEPT | 4 | 4 | yes | 9604a6d9557acd28 |
| (7,14,15,16) | whole class | 1,1 | none | CLOSED | 129 | 55 | 10 | ACCEPT | 10 | 10 | yes | df8db8652a739f97 |
| (7,14,15,16) | whole class | 1,2 | none | CLOSED | 209 | 94 | 11 | ACCEPT | 11 | 11 | yes | b0cdecec642853d6 |
| (7,14,15,16) | whole class | 2,1 | none | CLOSED | 139 | 62 | 8 | ACCEPT | 8 | 8 | yes | c09780976e3dfa36 |
| (7,14,15,16) | whole class | 2,2 | none | CLOSED | 165 | 78 | 5 | ACCEPT | 5 | 5 | yes | 2ddeaedbc4103199 |
| (7,14,15,16) | whole class | 3,1 | none | CLOSED | 33 | 8 | 9 | ACCEPT | 9 | 9 | yes | 1d5c1592ac758f38 |
| (7,14,15,16) | whole class | 3,2 | none | CLOSED | 31 | 8 | 8 | ACCEPT | 8 | 8 | yes | bbf10359500c460d |
| (7,14,15,16) | statement piece qHH | 2,2 | RBINS 16 135 269; RBINS 21 135 269 | CLOSED | 59 | 28 | 2 | ACCEPT | 2 | 2 | yes | ba21cab2acc34349 |
| (7,14,15,16) | statement piece qHL | 2,2 | RBINS 16 135 269; RBINS 21 0 134 | CLOSED | 41 | 20 | 1 | ACCEPT | 1 | 1 | yes | 2c6d8c1e4b30291b |
| (7,14,15,16) | statement piece qLH | 2,2 | RBINS 16 0 134; RBINS 21 135 269 | CLOSED | 33 | 16 | 1 | ACCEPT | 1 | 1 | yes | 57a1fe194426640d |
| (7,14,15,16) | statement piece qLL | 2,2 | RBINS 16 0 134; RBINS 21 0 134 | CLOSED | 29 | 14 | 1 | ACCEPT | 1 | 1 | yes | 1adecf8229dc01e1 |
| (7,14,16,21) | whole class | 0,1 | none | CLOSED | 31 | 11 | 5 | ACCEPT | 5 | 5 | yes | d0867c8f231d8715 |
| (7,14,16,21) | whole class | 0,2 | none | CLOSED | 43 | 14 | 8 | ACCEPT | 8 | 8 | yes | f7bc284d9fc3c219 |
| (7,14,16,21) | whole class | 1,1 | none | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | 5e88107f2e9054e2 |
| (7,14,16,21) | whole class | 1,2 | none | CLOSED | 15 | 4 | 4 | ACCEPT | 4 | 4 | yes | ca2de90a54fc71ed |
| (7,14,16,21) | whole class | 2,1 | none | CLOSED | 3 | 1 | 1 | ACCEPT | 1 | 1 | yes | 18824ff6a33264ae |
| (7,14,16,21) | whole class | 2,2 | none | CLOSED | 59 | 26 | 4 | ACCEPT | 4 | 4 | yes | c5ee07bf1ea5d4cf |
| (7,14,16,21) | whole class | 3,1 | none | CLOSED | 9 | 2 | 3 | ACCEPT | 3 | 3 | yes | 845b537ec0117fd0 |
| (7,14,16,21) | whole class | 3,2 | none | CLOSED | 17 | 4 | 5 | ACCEPT | 5 | 5 | yes | 496c751a1ad2246a |
| (7,15,16,19) | whole class | 0,1 | none | CLOSED | 27 | 8 | 6 | ACCEPT | 6 | 6 | yes | 49ce8be96a5d4fa3 |
| (7,15,16,19) | whole class | 0,2 | none | CLOSED | 221 | 90 | 21 | ACCEPT | 21 | 21 | yes | 77b70ad7778b8211 |
| (7,15,16,19) | whole class | 1,1 | none | CLOSED | 7 | 2 | 2 | ACCEPT | 2 | 2 | yes | 9aa03acf6b7f0bf3 |
| (7,15,16,19) | whole class | 2,1 | none | CLOSED | 15 | 4 | 4 | ACCEPT | 4 | 4 | yes | ea8040b523bc6e76 |
| (7,15,16,19) | whole class | 2,2 | none | UNDECIDED | 1759 | 788 | 79 | not | 0 | 0 | no |  |
| (7,15,16,19) | whole class | 3,1 | none | CLOSED | 13 | 3 | 4 | ACCEPT | 4 | 4 | yes | 6a7d8f5561e1dfa2 |
| (7,15,16,19) | whole class | 3,2 | none | CLOSED | 35 | 10 | 8 | ACCEPT | 8 | 8 | yes | 478ed5f83e5075fc |
| (7,15,16,19) | statement piece qHHH | 1,2 | RBINS 3 135 269; RBINS 7 135 269; RBINS 8 135 269 | CLOSED | 147 | 63 | 11 | ACCEPT | 11 | 11 | yes | d9c28acf68543e25 |
| (7,15,16,19) | statement piece qHHL | 1,2 | RBINS 3 135 269; RBINS 7 135 269; RBINS 8 0 134 | CLOSED | 163 | 69 | 13 | ACCEPT | 13 | 13 | yes | 5d4eaa7f1b95d1d9 |
| (7,15,16,19) | statement piece qHLH | 1,2 | RBINS 3 135 269; RBINS 7 0 134; RBINS 8 135 269 | CLOSED | 159 | 66 | 14 | ACCEPT | 14 | 14 | yes | c5929aaa48275442 |
| (7,15,16,19) | statement piece qHLL | 1,2 | RBINS 3 135 269; RBINS 7 0 134; RBINS 8 0 134 | CLOSED | 175 | 74 | 14 | ACCEPT | 14 | 14 | yes | d0e10c17daa80045 |
| (7,15,16,19) | statement piece qLHH | 1,2 | RBINS 3 0 134; RBINS 7 135 269; RBINS 8 135 269 | CLOSED | 119 | 47 | 13 | ACCEPT | 13 | 13 | yes | 787210d9d36cbbc5 |
| (7,15,16,19) | statement piece qLHL | 1,2 | RBINS 3 0 134; RBINS 7 135 269; RBINS 8 0 134 | CLOSED | 139 | 54 | 16 | ACCEPT | 16 | 16 | yes | c345e56f586e4fd1 |
| (7,15,16,19) | statement piece qLLH | 1,2 | RBINS 3 0 134; RBINS 7 0 134; RBINS 8 135 269 | CLOSED | 99 | 38 | 12 | ACCEPT | 12 | 12 | yes | 0f57ae915abaf204 |
| (7,15,16,19) | statement piece qLLL | 1,2 | RBINS 3 0 134; RBINS 7 0 134; RBINS 8 0 134 | CLOSED | 109 | 45 | 10 | ACCEPT | 10 | 10 | yes | 933dc736c5ae78c9 |
| (7,15,16,19) | statement piece qAH | 2,2 | RBINS 16 135 167; RBINS 16 202 269; RBINS 21 135 269 | UNDECIDED | 1203 | 538 | 54 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qAL | 2,2 | RBINS 16 135 167; RBINS 16 202 269; RBINS 21 0 134 | UNDECIDED | 388 | 141 | 43 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qBH | 2,2 | RBINS 16 168 201; RBINS 21 135 256 | CLOSED | 45 | 20 | 3 | ACCEPT | 3 | 3 | yes | 319ef912fc3365ca |
| (7,15,16,19) | statement piece qBL | 2,2 | RBINS 16 168 201; RBINS 21 13 134 | CLOSED | 49 | 22 | 3 | ACCEPT | 3 | 3 | yes | ae800852014a3af3 |
| (7,15,16,19) | statement piece qCH | 2,2 | RBINS 16 206 307; RBINS 21 375 413 | UNDECIDED | 99 | 35 | 11 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qCL | 2,2 | RBINS 16 206 307; RBINS 21 0 38 | UNDECIDED | 127 | 46 | 10 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qLH | 2,2 | RBINS 16 0 134; RBINS 21 135 269 | CLOSED | 163 | 61 | 21 | ACCEPT | 21 | 21 | yes | 720ad7529f37f4ae |
| (7,15,16,19) | statement piece qLL | 2,2 | RBINS 16 0 134; RBINS 21 0 134 | CLOSED | 105 | 37 | 16 | ACCEPT | 16 | 16 | yes | f421ae06071c2e31 |
| (7,15,16,19) | statement piece qu1a | 2,2 | RBINS 16 317 334; RBINS 21 0 17 | EXCLUDED | 5 | 3 | 0 | ACCEPT | 0 | 0 | yes | cb2ae696ce6b8ce8 |
| (7,15,16,19) | statement piece qu1b | 2,2 | RBINS 16 317 334; RBINS 21 18 50 | EXCLUDED | 5 | 3 | 0 | ACCEPT | 0 | 0 | yes | e3e606666acc69a1 |
| (7,15,16,19) | statement piece qu1c | 2,2 | RBINS 16 317 334; RBINS 21 475 507 | EXCLUDED | 7 | 4 | 0 | ACCEPT | 0 | 0 | yes | b841781fa49a8f6c |
| (7,15,16,19) | statement piece qu1d | 2,2 | RBINS 16 317 334; RBINS 21 508 525 | EXCLUDED | 7 | 4 | 0 | ACCEPT | 0 | 0 | yes | bc838e4d25e130d6 |
| (7,15,16,19) | statement piece qu2a | 2,2 | RBINS 16 335 352; RBINS 21 0 17 | CLOSED | 51 | 18 | 8 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qu2b | 2,2 | RBINS 16 335 352; RBINS 21 18 50 | EXCLUDED | 5 | 3 | 0 | ACCEPT | 0 | 0 | yes | 021c01293051a0ee |
| (7,15,16,19) | statement piece qu2c | 2,2 | RBINS 16 335 352; RBINS 21 475 507 | CLOSED | 23 | 11 | 1 | ACCEPT | 1 | 1 | yes | d81067aad8e73d2e |
| (7,15,16,19) | statement piece qu2d | 2,2 | RBINS 16 335 352; RBINS 21 508 525 | CLOSED | 41 | 16 | 5 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qu3a | 2,2 | RBINS 16 353 367; RBINS 21 0 17 | CLOSED | 25 | 10 | 3 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qu3b | 2,2 | RBINS 16 353 367; RBINS 21 18 50 | CLOSED | 21 | 10 | 1 | not | 1 | 1 | no |  |
| (7,15,16,19) | statement piece qu3c | 2,2 | RBINS 16 353 367; RBINS 21 475 507 | CLOSED | 15 | 7 | 1 | ACCEPT | 1 | 1 | yes | ca2ba3700a3e5634 |
| (7,15,16,19) | statement piece qu3d | 2,2 | RBINS 16 353 367; RBINS 21 508 525 | CLOSED | 27 | 11 | 3 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qwHH | 2,2 | RBINS 16 261 521; RBINS 21 261 521 | UNDECIDED | 177 | 67 | 17 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qwHL | 2,2 | RBINS 16 261 521; RBINS 21 0 260 | UNDECIDED | 190 | 69 | 19 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qy1a | 2,2 | RBINS 16 177 367; RBINS 21 0 109 | CLOSED | 127 | 51 | 13 | ACCEPT | 13 | 13 | yes | aa4c04245b20f445 |
| (7,15,16,19) | statement piece qy1b | 2,2 | RBINS 16 177 367; RBINS 21 110 176 | EXCLUDED | 1 | 1 | 0 | ACCEPT | 0 | 0 | yes | e80054eaae032f64 |
| (7,15,16,19) | statement piece qy1c | 2,2 | RBINS 16 177 367; RBINS 21 177 367 | EXCLUDED | 1 | 1 | 0 | ACCEPT | 0 | 0 | yes | 06722620005ffc91 |
| (7,15,16,19) | statement piece qy1d | 2,2 | RBINS 16 177 367; RBINS 21 368 525 | CLOSED | 91 | 36 | 10 | ACCEPT | 10 | 10 | yes | 0e7e5881423e1179 |
| (7,15,16,19) | statement piece qy2b | 2,2 | RBINS 16 368 525; RBINS 21 110 176 | EXCLUDED | 1 | 1 | 0 | ACCEPT | 0 | 0 | yes | d1b3d2c2eb84e74c |
| (7,15,16,19) | statement piece qy2c | 2,2 | RBINS 16 368 525; RBINS 21 177 367 | EXCLUDED | 1 | 1 | 0 | ACCEPT | 0 | 0 | yes | 9219bce485d607d6 |
| (7,15,16,19) | statement piece qy2d | 2,2 | RBINS 16 368 525; RBINS 21 368 525 | CLOSED | 151 | 48 | 28 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qz1a | 2,2 | RBINS 16 177 241; RBINS 21 0 50 | EXCLUDED | 7 | 4 | 0 | ACCEPT | 0 | 0 | yes | cb7dff44e69febc7 |
| (7,15,16,19) | statement piece qz1b | 2,2 | RBINS 16 177 241; RBINS 21 51 176 | EXCLUDED | 7 | 4 | 0 | ACCEPT | 0 | 0 | yes | 338a590b3e065b73 |
| (7,15,16,19) | statement piece qz1c | 2,2 | RBINS 16 177 241; RBINS 21 177 474 | EXCLUDED | 9 | 5 | 0 | ACCEPT | 0 | 0 | yes | ccca08038834db88 |
| (7,15,16,19) | statement piece qz1d | 2,2 | RBINS 16 177 241; RBINS 21 475 525 | EXCLUDED | 7 | 4 | 0 | ACCEPT | 0 | 0 | yes | 1a3d1b274ff13ec7 |
| (7,15,16,19) | statement piece qz2a | 2,2 | RBINS 16 242 316; RBINS 21 0 50 | EXCLUDED | 5 | 3 | 0 | ACCEPT | 0 | 0 | yes | b35f89d11e4dcb32 |
| (7,15,16,19) | statement piece qz2b | 2,2 | RBINS 16 242 316; RBINS 21 51 176 | EXCLUDED | 7 | 4 | 0 | ACCEPT | 0 | 0 | yes | 60ea5ae5dec1364f |
| (7,15,16,19) | statement piece qz2c | 2,2 | RBINS 16 242 316; RBINS 21 177 474 | EXCLUDED | 9 | 5 | 0 | ACCEPT | 0 | 0 | yes | cab8adf7183b59c9 |
| (7,15,16,19) | statement piece qz2d | 2,2 | RBINS 16 242 316; RBINS 21 475 525 | EXCLUDED | 7 | 4 | 0 | ACCEPT | 0 | 0 | yes | 31a3a2341b83e00c |
| (7,15,16,19) | statement piece qz3a | 2,2 | RBINS 16 317 367; RBINS 21 0 50 | CLOSED | 163 | 64 | 18 | not | 0 | 0 | no |  |
| (7,15,16,19) | statement piece qz3b | 2,2 | RBINS 16 317 367; RBINS 21 51 176 | EXCLUDED | 7 | 4 | 0 | ACCEPT | 0 | 0 | yes | c14b3ddf412c1959 |
| (7,15,16,19) | statement piece qz3c | 2,2 | RBINS 16 317 367; RBINS 21 177 474 | CLOSED | 27 | 13 | 1 | ACCEPT | 1 | 1 | yes | 2f523a9349d433a1 |
| (7,15,16,19) | statement piece qz3d | 2,2 | RBINS 16 317 367; RBINS 21 475 525 | CLOSED | 89 | 35 | 10 | ACCEPT | 10 | 10 | yes | a956024fd10977ac |
| (7,15,16,19) | statement piece qz4a | 2,2 | RBINS 16 368 418; RBINS 21 0 50 | CLOSED | 63 | 21 | 11 | ACCEPT | 11 | 11 | yes | c8523e37125be5f0 |
| (7,15,16,19) | statement piece qz4b | 2,2 | RBINS 16 368 418; RBINS 21 51 176 | EXCLUDED | 7 | 4 | 0 | ACCEPT | 0 | 0 | yes | 2c0aa4d3b1096a99 |
| (7,15,16,19) | statement piece qz4c | 2,2 | RBINS 16 368 418; RBINS 21 177 474 | CLOSED | 13 | 6 | 1 | ACCEPT | 1 | 1 | yes | 3a05771e863c8510 |
| (7,15,16,19) | statement piece qz4d | 2,2 | RBINS 16 368 418; RBINS 21 475 525 | CLOSED | 27 | 11 | 3 | ACCEPT | 3 | 3 | yes | 7a884ccfc348e5f3 |
| (7,15,16,19) | statement piece qz5a | 2,2 | RBINS 16 419 525; RBINS 21 0 50 | CLOSED | 95 | 26 | 22 | ACCEPT | 22 | 22 | yes | ac3c6269ee21b1a4 |
| (7,15,16,19) | statement piece qz5b | 2,2 | RBINS 16 419 525; RBINS 21 51 176 | CLOSED | 27 | 13 | 1 | ACCEPT | 1 | 1 | yes | be785ddc918bcb4f |
| (7,15,16,19) | statement piece qz5c | 2,2 | RBINS 16 419 525; RBINS 21 177 474 | CLOSED | 45 | 15 | 8 | ACCEPT | 8 | 8 | yes | e392fedcb6feb358 |
| (7,15,16,19) | statement piece qz5d | 2,2 | RBINS 16 419 525; RBINS 21 475 525 | CLOSED | 67 | 13 | 21 | ACCEPT | 21 | 21 | yes | 9ff335e22b1f806a |
| (8,13,15,16) | whole class | 0,1 | none | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 0ab0e658dc842bee |
| (8,13,15,16) | whole class | 0,2 | none | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 0ab0e658dc842bee |
| (8,13,15,16) | whole class | 1,1 | none | CLOSED | 5 | 0 | 3 | ACCEPT | 3 | 3 | yes | d16641411058be4e |
| (8,13,15,16) | whole class | 1,2 | none | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 0ab0e658dc842bee |
| (8,13,15,16) | whole class | 2,1 | none | CLOSED | 3 | 0 | 2 | ACCEPT | 2 | 2 | yes | 001de928c7fcc6af |
| (8,13,15,16) | whole class | 2,2 | none | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 0ab0e658dc842bee |
| (8,13,15,16) | whole class | 3,1 | none | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 0ab0e658dc842bee |
| (8,13,15,16) | whole class | 3,2 | none | CLOSED | 1 | 0 | 1 | ACCEPT | 1 | 1 | yes | 0ab0e658dc842bee |
