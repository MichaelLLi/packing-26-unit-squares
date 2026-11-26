# Test certificates

Written by `scripts/refresh_from_workspace.py`. The SHA-256 is that of the certificate bytes with Unix line endings, which are the stored bytes (after `gzip -d` for a `.gz` file); `.gitattributes` turns off line-ending conversion. The expected verdicts of the split test set are those of its `EXPECTED.txt`; the mutants are single changes of the accepted certificate `base_class_6_8_16_22.cert.gz` of board 1113/200 (case (6,8,16,22)), described in `mutants/damaged.txt`. Check every file with the configuration of board 1113/200 (`independent_check/cfg/n26rows_1113_200.txt`) and the unowned set in the table. The column for `checker_fast` gives the verdict it is known to return (split test set: `EXPECTED.txt`, Part 3; mutants: `lean/checker_author_NOTES.md`, Section 7.2); it is not a checker of record for certificates with a split.

| file | bytes | SHA-256 | unowned set | correct verdict | checker_fast | what it is |
|---|---|---|---|---|---|---|
| `tests/certificates/mutants/base_class_6_8_16_22.cert.gz` | 3082023 | `e6f2a31818a532db36669d1811e2ca1c73913107ad605436346ba61ad0bd9121` | 6,8,16,22 | ACCEPT | ACCEPT | accepted certificate of case (6,8,16,22), board 1113/200 |
| `tests/certificates/splitset/ctl_other_tile_accept.cert.gz` | 6164494 | `05345fa88246a2f962f8aeed05dca270c302344c1436cc454bdd2f33b07caf94` | 6,8,16,22 | ACCEPT | ACCEPT | split test set |
| `tests/certificates/splitset/ctl_other_tile_reject.cert` | 3892 | `d097915413a2554b2b1f4cea2f7b48d82ac2d46e04c6e4401b01c07be77a4d67` | 6,8,16,22 | REJECT | REJECT | split test set |
| `tests/certificates/splitset/ctl_valid_split_kind0.cert.gz` | 6162801 | `29efcf578b3477a927b9b0af4c82d13ab6616139c54f34fd142568aee35298b0` | 6,8,16,22 | ACCEPT | ACCEPT | split test set |
| `tests/certificates/splitset/ctl_valid_split_kind2.cert.gz` | 6162799 | `af81bc4f90f0e332a016e5a4c4471591d71463aacf577de907d9eb05b4455441` | 6,8,16,22 | ACCEPT | ACCEPT | split test set |
| `tests/certificates/splitset/k0_false.cert` | 3567 | `69c2f7e7de4ca2f342f883f5be605b0c800fbc1f6a32abab8b11d4a576107793` | 6,8,16,22 | REJECT | ACCEPT (defect) | split test set |
| `tests/certificates/splitset/k0_vacuous_false.cert` | 3346 | `c10ff6d15e6ccd6b1f255e7f38b95b5fd1d7989f2eaf4be7ab86b64b58e5ed48` | 6,8,16,22 | REJECT | ACCEPT (defect) | split test set |
| `tests/certificates/splitset/k1_false.cert` | 3567 | `d824a2c0e20a1f0d1a86c8e75961fb3e7a52e1d208eea95a5bca34c19201172e` | 6,8,16,22 | REJECT | ACCEPT (defect) | split test set |
| `tests/certificates/splitset/k1_vacuous_false.cert` | 3346 | `54446a7e698ecf37bd5fabd453496c5456b5efcdd073fe3bda3751d3c083862e` | 6,8,16,22 | REJECT | ACCEPT (defect) | split test set |
| `tests/certificates/splitset/memo_split.cert` | 3342 | `48294982dfa5bf0228c68e5c640fdebbe3de253d087ce602585647a0d93903d5` | 0,1,13,19 | REJECT | ACCEPT (defect) | split test set |
| `tests/certificates/splitset/nested_false.cert` | 4729 | `28bcdc15107de6e93d35947b0010f7c68185bd86f69ba4678115c2baede5a573` | 6,8,16,22 | REJECT | ACCEPT (defect) | split test set |
| `tests/certificates/mutants/d01_core_C_minus1024.cert.gz` | 3082023 | `a13a3202f840a76c52c598baa247eb4e755add418e07f18ccfc7ea1ba46c5165` | 6,8,16,22 | REJECT | REJECT (NOTES 7.2) | step 445 (reason 0): C lowered by 1024 |
| `tests/certificates/mutants/d04_pair_C_minus1.cert.gz` | 3082023 | `f9f5a5184ccc4457ebce48176cf4fbe041d4fc8d8cb899520e0d287f850cc078` | 6,8,16,22 | ACCEPT | ACCEPT (NOTES 7.2) | step 60026 (reason 4): C lowered by 1 |
| `tests/certificates/mutants/d05_near_C_minus1.cert.gz` | 3082023 | `b26b4e66ab161f17677f1939aa2a16942adfb79acbc050b6f82a8778aacb908a` | 6,8,16,22 | ACCEPT | ACCEPT (NOTES 7.2) | step 732 (reason 1): C lowered by 1 |
| `tests/certificates/mutants/d10_leaf_deleted.cert.gz` | 3082018 | `d1b627f3ba057343ee31599ec990988ec11feeb82b414b540a97a12e353658e9` | 6,8,16,22 | REJECT | REJECT (NOTES 7.2) | final leaf deleted |
| `tests/certificates/mutants/d13_pair_partner_changed.cert.gz` | 3082023 | `17d2ae53b8f937867c1b22f4ce9302b270d738d0a7449a10021e0a1bae519af2` | 6,8,16,22 | REJECT | REJECT (NOTES 7.2) | step 60026 (reason 4): partner tile changed |
| `tests/certificates/mutants/d17_rho_half.cert.gz` | 3082014 | `3107dbc80294d88ed08a9a9337ed76575645f276d8193352ee50d26b27312810` | 6,8,16,22 | REJECT | REJECT (NOTES 7.2) | header: RHO 1/2 |
| `tests/certificates/mutants/d23_empty_piece_valid.cert.gz` | 3082059 | `1370b86f7b4fbca2961efcf0e9c907dc1c190f1fb71c926069fe7127cd8dbc88` | 6,8,16,22 | ACCEPT | ACCEPT (NOTES 7.2) | valid: extra first cut (step 1 with C raised by 102400, reason 0), which removes a smaller piece first |
