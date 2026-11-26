## Region design, six classes, bin width about 0.006 rad
| class | instance | tolerance | bins K | proven at the root | proven with search | open | nodes | CPU s | open problems with a control inside | control violations |
|---|---|---|---|---|---|---|---|---|---|---|
| (7,10,13,17) | family_ext | 0.035 | 270 | 59 | 0 | 24 | 7272133 | 3989 | 0 | 0 |
| (7,10,13,17) | wide_ext | 0.02 | 236 | 50 | 0 | 33 | 9999116 | 4102 | 0 | 0 |
| (12,13,14,15) | family_ext | 0.035 | 270 | 65 | 0 | 18 | 5454101 | 2829 | 0 | 0 |
| (12,13,14,15) | wide_ext | 0.02 | 236 | 54 | 0 | 29 | 8787112 | 3143 | 0 | 0 |
| (5,14,16,17) | family_ext | 0.035 | 270 | 63 | 0 | 20 | 6060103 | 2691 | 0 | 0 |
| (5,14,16,17) | wide_ext | 0.02 | 236 | 54 | 0 | 29 | 8787112 | 2580 | 0 | 0 |
| (10,14,16,17) | family_ext | 0.035 | 270 | 66 | 0 | 17 | 5151100 | 2237 | 0 | 0 |
| (10,14,16,17) | wide_ext | 0.02 | 236 | 54 | 0 | 29 | 8787112 | 2573 | 0 | 0 |
| (7,10,13,18) | family_ext | 0.035 | 270 | 65 | 0 | 18 | 5454101 | 2752 | 0 | 0 |
| (7,10,13,18) | wide_ext | 0.02 | 236 | 52 | 0 | 31 | 9393146 | 2658 | 0 | 0 |
| (8,10,13,17) | family_ext | 0.035 | 270 | 60 | 1 | 22 | 6732258 | 2646 | 0 | 0 |
| (8,10,13,17) | wide_ext | 0.02 | 236 | 50 | 0 | 33 | 9999116 | 3009 | 0 | 0 |

## Region design, class (7,10,13,17): tolerance of the region, bin width about 0.006 rad
| tolerance | bins K | attempted | proven at the root | proven with search | open | largest node count on an open problem | CPU s |
|---|---|---|---|---|---|---|---|
| 0.01 (inside wide_ext) | 316 | 83 of 83 | 50 | 0 | 33 | 20000 | 1943 |
| 0.02 (wide_ext) | 236 | 83 of 83 | 50 | 0 | 33 | 300000 | 4102 |
| 0.035 (family_ext) | 270 | 83 of 83 | 59 | 0 | 24 | 300000 | 3989 |
| 0.06 (hypothetical) | 262 | 83 of 83 | 73 | 0 | 10 | 20000 | 904 |
| 0.10 (hypothetical) | 268 | 83 of 83 | 79 | 0 | 4 | 20000 | 727 |
| 0.15 (hypothetical) | 274 | 83 of 83 | 81 | 0 | 2 | 20000 | 702 |
| 0.20 (hypothetical) | 268 | 83 of 83 | 83 | 0 | 0 | 0 | 836 |

## Region design, class (7,10,13,17), family_ext (tolerance 0.035): width of the angle bins
| bin width (rad) | attempted | proven at the root | proven with search | open | CPU s |
|---|---|---|---|---|---|
| 0.048 near pi/8, 0.0117 near 0 and pi/4 (K = 60) | 83 of 83 | 44 | 0 | 39 | 183 |
|  | open: angle of role 0 (A, mark 0) within delta of 0 mod pi/2; centre of role 0 (A, mark 0): 1 x + 0 y <= 547/1024; centre of role 0 (A, mark 0): 0 x + 1 y <= 885/1024; angle of role 1 (B, mark 1) within delta of 0 mod pi/2; centre of role 1 (B, mark 1): 1 x + 0 y <= 1571/1024; centre of role 1 (B, mark 1): 0 x + 1 y <= 547/1024; angle of role 3 (A, mark 20) within delta of 0 mod pi/2; centre of role 3 (A, mark 20): 1 x + 0 y <= 547/1024; angle of role 4 (B, mark 21) within delta of 0 mod pi/2; centre of role 4 (B, mark 21): 0 x + -1 y <= -4185/1024; centre of role 4 (B, mark 21): 1 x + 0 y <= 1571/1024; angle of role 6 (A, mark 4) within delta of 0 mod pi/2; centre of role 6 (A, mark 4): -1 x + 0 y <= -5209/1024; angle of role 7 (B, mark 3) within delta of 0 mod pi/2; centre of role 7 (B, mark 3): 0 x + 1 y <= 547/1024; centre of role 7 (B, mark 3): -1 x + 0 y <= -4185/1024; angle of role 9 (A, mark 24) within delta of 0 mod pi/2; centre of role 9 (A, mark 24): -1 x + 0 y <= -5209/1024; angle of role 10 (B, mark 23) within delta of 0 mod pi/2; centre of role 10 (B, mark 23): 0 x + -1 y <= -4185/1024; centre of role 10 (B, mark 23): -1 x + 0 y <= -4185/1024; angle of role 12 (T, mark 6) within delta of pi/4; centre of role 12 (T, mark 6): -1 x + -1 y <= -3725/1024; centre of role 12 (T, mark 6): -1 x + 0 y <= -2119/1024; angle of role 14 (T, mark 8) within delta of pi/4; centre of role 14 (T, mark 8): 1 x + -1 y <= 2031/1024; centre of role 14 (T, mark 8): 1 x + 0 y <= 3638/1024; angle of role 16 (T, mark 16) within delta of pi/4; centre of role 16 (T, mark 16): 1 x + 0 y <= 2363/1024; centre of role 16 (T, mark 16): 0 x + 1 y <= 3299/1024; centre of role 16 (T, mark 16): -1 x + 1 y <= 1007/1024; centre of role 16 (T, mark 16): -1 x + 0 y <= -2119/1024; angle of role 18 (T, mark 18) within delta of pi/4; centre of role 18 (T, mark 18): 1 x + 0 y <= 3638/1024; centre of role 18 (T, mark 18): 1 x + 1 y <= 6764/1024; angle of role 22 (C, mark 26) within delta of 0 mod pi/2; centre of role 22 (C, mark 26): 0 x + -1 y <= -5209/1024; angle of role 24 (C, mark 28) within delta of 0 mod pi/2; centre of role 24 (C, mark 28): 0 x + -1 y <= -5209/1024 |
| 0.0058 (K = 270) | 83 of 83 | 59 | 0 | 24 | 3989 |
|  | open: angle of role 0 (A, mark 0) within delta of 0 mod pi/2; centre of role 0 (A, mark 0): 1 x + 0 y <= 547/1024; angle of role 1 (B, mark 1) within delta of 0 mod pi/2; angle of role 3 (A, mark 20) within delta of 0 mod pi/2; centre of role 3 (A, mark 20): 1 x + 0 y <= 547/1024; angle of role 4 (B, mark 21) within delta of 0 mod pi/2; centre of role 4 (B, mark 21): 1 x + 0 y <= 1571/1024; angle of role 6 (A, mark 4) within delta of 0 mod pi/2; centre of role 6 (A, mark 4): -1 x + 0 y <= -5209/1024; angle of role 7 (B, mark 3) within delta of 0 mod pi/2; angle of role 9 (A, mark 24) within delta of 0 mod pi/2; centre of role 9 (A, mark 24): -1 x + 0 y <= -5209/1024; angle of role 10 (B, mark 23) within delta of 0 mod pi/2; centre of role 10 (B, mark 23): -1 x + 0 y <= -4185/1024; angle of role 12 (T, mark 6) within delta of pi/4; centre of role 12 (T, mark 6): -1 x + -1 y <= -3725/1024; angle of role 14 (T, mark 8) within delta of pi/4; angle of role 16 (T, mark 16) within delta of pi/4; centre of role 16 (T, mark 16): -1 x + 1 y <= 1007/1024; angle of role 18 (T, mark 18) within delta of pi/4; angle of role 22 (C, mark 26) within delta of 0 mod pi/2; centre of role 22 (C, mark 26): 0 x + -1 y <= -5209/1024; angle of role 24 (C, mark 28) within delta of 0 mod pi/2; centre of role 24 (C, mark 28): 0 x + -1 y <= -5209/1024 |
| 0.0029 (K = 540) | 83 of 83 | 73 | 0 | 10 | 6802 |
|  | open: angle of role 3 (A, mark 20) within delta of 0 mod pi/2; angle of role 4 (B, mark 21) within delta of 0 mod pi/2; angle of role 9 (A, mark 24) within delta of 0 mod pi/2; angle of role 10 (B, mark 23) within delta of 0 mod pi/2; angle of role 12 (T, mark 6) within delta of pi/4; angle of role 14 (T, mark 8) within delta of pi/4; angle of role 16 (T, mark 16) within delta of pi/4; angle of role 18 (T, mark 18) within delta of pi/4; angle of role 22 (C, mark 26) within delta of 0 mod pi/2; angle of role 24 (C, mark 28) within delta of 0 mod pi/2 |
| 0.0019 (K = 808), only the 24 problems open at K = 270 | 24 of 83 | 19 | 0 | 5 | 6276 |
|  | open: angle of role 10 (B, mark 23) within delta of 0 mod pi/2; angle of role 12 (T, mark 6) within delta of pi/4; angle of role 14 (T, mark 8) within delta of pi/4; angle of role 16 (T, mark 16) within delta of pi/4; angle of role 18 (T, mark 18) within delta of pi/4 |

## Hypothesis design, bin width 0.0058 rad (K = 270): eight statement trees per class
| class | images in census | trees closed | nodes | containment leaves | exclusion leaves | open or unexplored | CPU s | largest tree (nodes) | controls in containment leaves (min over trees) | control violations |
|---|---|---|---|---|---|---|---|---|---|---|
| (7,10,13,17) | 28902 | 8 of 8 | 212 | 107 | 3 | 0 | 266 | 93 | 16 of 16 | 0 |
| (12,13,14,15) | 21752 | 8 of 8 | 100 | 53 | 1 | 0 | 396 | 81 | 15 of 15 | 0 |
| (5,14,16,17) | 6196 | 8 of 8 | 138 | 72 | 1 | 0 | 300 | 119 | 16 of 16 | 0 |
| (10,14,16,17) | 5868 | 8 of 8 | 20 | 14 | 0 | 0 | 277 | 5 | 16 of 16 | 0 |
| (7,10,13,18) | 5648 | 8 of 8 | 182 | 94 | 1 | 0 | 347 | 113 | 16 of 16 | 0 |
| (8,10,13,17) | 4812 | 8 of 8 | 236 | 116 | 6 | 0 | 301 | 121 | 15 of 15 | 0 |
| (11,14,15,17) | 4324 | 8 of 8 | 100 | 51 | 3 | 0 | 303 | 87 | 15 of 15 | 0 |
| (8,10,13,18) | 2836 | 8 of 8 | 156 | 73 | 9 | 0 | 185 | 77 | 15 of 15 | 0 |
| (7,13,15,17) | 1990 | 8 of 8 | 146 | 76 | 1 | 0 | 167 | 85 | 16 of 16 | 0 |
| (10,12,13,14) | 1790 | 8 of 8 | 118 | 61 | 2 | 0 | 223 | 97 | 16 of 16 | 0 |
| (10,12,14,18) | 1412 | 8 of 8 | 96 | 49 | 3 | 0 | 193 | 87 | 15 of 15 | 0 |
| (8,10,14,18) | 1288 | 8 of 8 | 158 | 76 | 7 | 0 | 198 | 83 | 16 of 16 | 0 |
| (10,11,14,17) | 1030 | 8 of 8 | 14 | 11 | 0 | 0 | 185 | 5 | 15 of 15 | 0 |
| (5,11,14,17) | 1008 | 8 of 8 | 92 | 49 | 1 | 0 | 219 | 75 | 14 of 14 | 0 |
| (10,13,14,17) | 682 | 8 of 8 | 154 | 77 | 4 | 0 | 206 | 81 | 13 of 13 | 0 |
| (10,12,13,19) | 634 | 6 of 7 | 439 | 55 | 150 | 36 | 2014 | 133 | 6 of 15 | 0 |
| (5,16,17,19) | 614 | 8 of 8 | 142 | 33 | 42 | 0 | 564 | 67 | 14 of 14 | 0 |
| (7,12,14,15) | 572 | 8 of 8 | 260 | 74 | 60 | 0 | 1265 | 63 | 14 of 14 | 0 |
| (11,14,16,17) | 464 | 8 of 8 | 14 | 11 | 0 | 0 | 224 | 7 | 16 of 16 | 0 |
| (8,15,16,17) | 400 | 8 of 8 | 66 | 36 | 1 | 0 | 122 | 53 | 15 of 15 | 0 |
| (10,13,14,18) | 294 | 8 of 8 | 78 | 43 | 0 | 0 | 156 | 45 | 15 of 15 | 0 |
| (7,10,14,18) | 252 | 8 of 8 | 174 | 88 | 3 | 0 | 215 | 115 | 13 of 13 | 0 |
| (8,11,15,17) | 170 | 8 of 8 | 68 | 37 | 1 | 0 | 152 | 57 | 14 of 14 | 0 |
| (7,12,15,19) | 152 | 8 of 8 | 14 | 11 | 0 | 0 | 262 | 5 | 12 of 12 | 0 |
| (7,13,15,18) | 126 | 8 of 8 | 148 | 76 | 2 | 0 | 213 | 93 | 11 of 11 | 0 |
| (5,14,17,22) | 78 | 8 of 8 | 124 | 60 | 6 | 0 | 246 | 111 | 11 of 11 | 0 |
| (7,10,12,14) | 70 | 8 of 8 | 52 | 29 | 1 | 0 | 189 | 39 | 14 of 14 | 0 |
| (8,10,16,17) | 58 | 8 of 8 | 14 | 11 | 0 | 0 | 131 | 5 | 12 of 12 | 0 |
| (5,8,16,17) | 58 | 8 of 8 | 106 | 55 | 2 | 0 | 156 | 93 | 12 of 12 | 0 |
| (8,11,16,17) | 42 | 8 of 8 | 12 | 10 | 0 | 0 | 161 | 5 | 10 of 10 | 0 |
| (8,10,11,17) | 38 | 8 of 8 | 12 | 10 | 0 | 0 | 139 | 5 | 11 of 11 | 0 |
| (5,8,11,17) | 36 | 8 of 8 | 78 | 39 | 4 | 0 | 214 | 67 | 11 of 11 | 0 |
| (10,11,17,19) | 28 | 8 of 8 | 10 | 9 | 0 | 0 | 152 | 3 | 9 of 9 | 0 |
| (7,10,12,19) | 22 | 8 of 8 | 14 | 11 | 0 | 0 | 236 | 5 | 8 of 8 | 0 |
| (10,12,13,18) | 12 | 8 of 8 | 8 | 8 | 0 | 0 | 186 | 1 | 6 of 6 | 0 |
| (7,14,15,18) | 10 | 8 of 8 | 166 | 80 | 7 | 0 | 229 | 113 | 5 of 5 | 0 |
| (5,11,17,19) | 6 | 8 of 8 | 88 | 47 | 1 | 0 | 181 | 75 | 3 of 3 | 0 |
| (5,17,19,22) | 4 | 8 of 8 | 126 | 61 | 6 | 0 | 198 | 113 | 2 of 2 | 0 |
| (7,12,19,21) | 2 | 8 of 8 | 12 | 10 | 0 | 0 | 121 | 3 | 1 of 1 | 0 |
| all | | 310 of 311 trees; 38 of 39 classes complete | 4147 | 1883 | 328 | 36 | 11494 | | | 0 |

## Hypothesis design, class (7,10,13,17): width of the angle bins
| bin width (rad) | bins K | trees closed | nodes | containment leaves | exclusion leaves | unexplored measure (largest over trees) | CPU s |
|---|---|---|---|---|---|---|---|
| 0.0117 | 136 | 6 of 8 | 3741499 | 1496939 | 373786 | 0.831 | 1861 |
| 0.0088 | 180 | 8 of 8 | 1934 | 895 | 76 | 0 | 156 |
| 0.0070 | 226 | 8 of 8 | 672 | 325 | 15 | 0 | 151 |
| 0.0058 | 270 | 8 of 8 | 212 | 107 | 3 | 0 | 266 |
| 0.0044 | 360 | 8 of 8 | 26 | 17 | 0 | 0 | 279 |
| 0.0029 | 540 | 8 of 8 | 8 | 8 | 0 | 0 | 697 |

## Hypothesis design without the split into statements, class (7,10,13,17), coarse grid (K = 60): depth limit
| depth limit | nodes | exclusion leaves | containment leaves | open leaves | measure excluded | measure contained | measure open | measure unexplored | CPU s |
|---|---|---|---|---|---|---|---|---|---|
| 8 | 441 | 11 | 14 | 196 | 0.0977 | 0.137 | 0.766 | 0 | 9 |
| 12 | 5133 | 208 | 441 | 1918 | 0.192 | 0.339 | 0.468 | 0 | 63 |
| 16 | 10131 | 219 | 1728 | 3113 | 0.0162 | 0.0848 | 0.0475 | 0.852 | 100 |
| 20 | 15384 | 266 | 3128 | 4291 | 0.00419 | 0.0393 | 0.00409 | 0.952 | 100 |
| 24 | 36769 | 242 | 3225 | 14910 | 0.00107 | 0.0023 | 0.000889 | 0.996 | 100 |

## Negative controls of the hypothesis leaf, class (7,10,13,17), K = 270
| control | tree (corner, group) | result | nodes | containment leaves | controls in containment leaves |
|---|---|---|---|---|---|
| arms 12 and 14 exchanged | 0,1 | UNDECIDED | 4933 | 0 | 0 of 16 |
| arms 12 and 14 exchanged | 0,2 | CLOSED | 1 | 1 | 16 of 16 |
| arms 12 and 14 exchanged | 1,1 | CLOSED | 7 | 4 | 16 of 16 |
| arms 12 and 14 exchanged | 1,2 | CLOSED | 91 | 46 | 16 of 16 |
| arms 12 and 14 exchanged | 2,1 | UNDECIDED | 720280 | 0 | 0 of 16 |
| arms 12 and 14 exchanged | 2,2 | CLOSED | 1 | 1 | 16 of 16 |
| arms 12 and 14 exchanged | 3,1 | CLOSED | 5 | 3 | 16 of 16 |
| arms 12 and 14 exchanged | 3,2 | CLOSED | 93 | 44 | 16 of 16 |
| wrong board symmetry | 0,1 | UNDECIDED | 169493 | 0 | 0 of 16 |
| wrong board symmetry | 0,2 | UNDECIDED | 889447 | 0 | 0 of 16 |
| wrong board symmetry | 1,1 | UNDECIDED | 883442 | 0 | 0 of 16 |
| wrong board symmetry | 1,2 | UNDECIDED | 1012838 | 0 | 0 of 16 |
| wrong board symmetry | 2,1 | UNDECIDED | 39183 | 0 | 0 of 16 |
| wrong board symmetry | 2,2 | UNDECIDED | 9476 | 0 | 0 of 16 |
| wrong board symmetry | 3,1 | UNDECIDED | 190813 | 0 | 0 of 16 |
| wrong board symmetry | 3,2 | UNDECIDED | 764469 | 0 | 0 of 16 |

## 500 control packings, class (7,10,13,17), K = 270
| tree | result | nodes | controls in the root | controls in containment leaves | violations |
|---|---|---|---|---|---|
| 0,2 | CLOSED | 1 | 500 | 500 | 0 |
| 0,1 | CLOSED | 11 | 500 | 500 | 0 |
| 1,1 | CLOSED | 7 | 500 | 500 | 0 |
| 1,2 | CLOSED | 91 | 500 | 500 | 0 |
| 2,1 | CLOSED | 3 | 500 | 500 | 0 |
| 2,2 | CLOSED | 1 | 500 | 500 | 0 |
| 3,1 | CLOSED | 5 | 500 | 500 | 0 |
| 3,2 | CLOSED | 93 | 500 | 500 | 0 |

## Control: hypothetical region with short slide ranges (0.035; corner [0,0.10], column [0,0.30], arm [0,0.10]), class (7,10,13,17), K = 270
| constraint | result | nodes | control packings inside the problem | control violations |
|---|---|---|---|---|
| centre of role 0 (A, mark 0): 0 x + 1 y <= 650/1024 | UNDECIDED | 20000 | 1 | 0 |
| centre of role 3 (A, mark 20): 0 x + -1 y <= -4083/1024 | UNDECIDED | 20000 | 1 | 0 |
| centre of role 12 (T, mark 6): 0 x + -1 y <= -1534/1024 | UNDECIDED | 20000 | 2 | 0 |
| centre of role 12 (T, mark 6): 1 x + 0 y <= 2262/1024 | UNDECIDED | 20000 | 2 | 0 |
| centre of role 16 (T, mark 16): 1 x + 0 y <= 2262/1024 | UNDECIDED | 20000 | 2 | 0 |
| centre of role 16 (T, mark 16): 0 x + 1 y <= 3198/1024 | UNDECIDED | 20000 | 2 | 0 |
| centre of role 22 (C, mark 26): 1 x + 0 y <= 1879/1024 | UNDECIDED | 20000 | 3 | 0 |
| centre of role 24 (C, mark 28): -1 x + 0 y <= -3878/1024 | UNDECIDED | 20000 | 7 | 0 |

## Exact check of statement trees (checker_f1 for cuts and exclusion leaves; ball or interval arithmetic for containment leaves)
| class | bins K | tree | leaf arithmetic | nodes | cuts checked exactly | exclusion leaves | containment leaves verified | smallest certified margin | checker s | verdict |
|---|---|---|---|---|---|---|---|---|---|---|
| (10,12,13,19) | 270 | 0,2 | interval | 1 | 403624 | 1 | 0 of 0 |  | 248.6 | PROVED |
| (10,12,13,19) | 270 | 0,2 | interval | 1 | 445785 | 0 | 1 of 1 | 1.0e-04 | 336.7 | PROVED |
| (7,10,13,17) | 180 | 0,2 | ball | 1 | 302436 | 0 | 1 of 1 | 1.0e-04 | 248.8 | PROVED |
| (7,10,13,17) | 180 | 0,1 | ball | 59 | 353350 | 0 | 30 of 30 | 2.3e-04 | 275.2 | PROVED |
| (7,10,13,17) | 180 | 2,1 | ball | 17 | 327604 | 1 | 8 of 8 | 2.1e-03 | 266.1 | PROVED |
| (7,10,13,17) | 180 | 1,1 | ball | 37 | 345012 | 2 | 17 of 17 | 2.6e-03 | 272.1 | PROVED |
| (7,10,13,17) | 180 | 2,2 | ball | 1 | 302436 | 0 | 1 of 1 | 1.0e-04 | 221.7 | PROVED |
| (7,10,13,17) | 180 | 3,1 | ball | 33 | 340275 | 0 | 17 of 17 | 1.6e-03 | 236.7 | PROVED |
| (7,10,13,17) | 180 | 1,2 | ball | 1059 | 1210873 | 44 | 472 of 486 | 1.0e-04 | 516.5 | leaves not all verified |
| (7,10,13,17) | 180 | 3,2 | ball | 727 | 924913 | 29 | 329 of 335 | 1.0e-04 | 330.7 | leaves not all verified |
| (7,10,13,17) | 180 | 1,2 | interval | 1059 | 1210873 | 44 | 486 of 486 | 1.0e-04 | 442.7 | PROVED |
| (7,10,13,17) | 180 | 3,2 | interval | 727 | 924913 | 29 | 335 of 335 | 1.0e-04 | 363.7 | PROVED |
| (7,10,13,17) | 270 | 1,1 | interval | 7 | 459521 | 0 | 4 of 4 | 1.6e-03 | 359.7 | PROVED |
| (7,10,13,17) | 270 | 0,1 | interval | 11 | 465052 | 0 | 6 of 6 | 2.6e-02 | 360.3 | PROVED |
| (7,10,13,17) | 270 | 3,2 | interval | 93 | 552345 | 3 | 44 of 44 | 1.0e-04 | 393.4 | PROVED |
| (7,10,13,17) | 270 | 1,2 | interval | 91 | 551821 | 0 | 46 of 46 | 1.0e-04 | 401.8 | PROVED |
| (7,10,13,17) | 270 | 2,2 | interval | 1 | 452031 | 0 | 1 of 1 | 1.0e-04 | 343.4 | PROVED |
| (7,10,13,17) | 270 | 2,1 | interval | 3 | 455713 | 0 | 2 of 2 | 8.1e-03 | 346.2 | PROVED |
| (7,10,13,17) | 270 | 3,1 | interval | 5 | 458760 | 0 | 3 of 3 | 7.3e-03 | 348.2 | PROVED |
| (7,10,13,17) | 270 | 0,2 | ball | 1 | 452031 | 0 | 1 of 1 | 1.0e-04 | 487.7 | PROVED |
| (10,14,16,17) | 270 | 0,1 | interval | 1 | 471679 | 0 | 1 of 1 | 5.6e-02 | 394.5 | PROVED |
| (10,14,16,17) | 270 | 0,2 | interval | 1 | 471679 | 0 | 1 of 1 | 1.0e-04 | 388.9 | PROVED |
| (10,14,16,17) | 270 | 1,1 | interval | 5 | 478187 | 0 | 3 of 3 | 1.2e-02 | 391.5 | PROVED |
| (10,14,16,17) | 270 | 1,2 | interval | 1 | 471679 | 0 | 1 of 1 | 1.0e-04 | 391.0 | PROVED |
| (10,14,16,17) | 270 | 2,1 | interval | 5 | 477246 | 0 | 3 of 3 | 1.6e-02 | 394.8 | PROVED |
| (10,14,16,17) | 270 | 2,2 | interval | 1 | 471679 | 0 | 1 of 1 | 1.0e-04 | 333.2 | PROVED |
| (10,14,16,17) | 270 | 3,1 | interval | 5 | 476919 | 0 | 3 of 3 | 9.2e-03 | 337.6 | PROVED |
| (10,14,16,17) | 270 | 3,2 | interval | 1 | 471679 | 0 | 1 of 1 | 1.0e-04 | 337.6 | PROVED |
| (12,13,14,15) | 270 | 0,1 | ball | 5 | 502225 | 0 | 3 of 3 | 1.3e-02 | 385.3 | PROVED |
| (12,13,14,15) | 270 | 0,2 | ball | 1 | 496362 | 0 | 1 of 1 | 1.0e-04 | 465.7 | PROVED |
| (12,13,14,15) | 270 | 1,1 | interval | 5 | 501799 | 0 | 3 of 3 | 1.2e-03 | 452.9 | PROVED |
| (12,13,14,15) | 270 | 1,2 | interval | 81 | 586362 | 1 | 40 of 40 | 1.0e-04 | 410.2 | PROVED |
| (12,13,14,15) | 270 | 2,1 | interval | 1 | 496362 | 0 | 1 of 1 | 5.6e-02 | 440.8 | PROVED |
| (12,13,14,15) | 270 | 2,2 | interval | 1 | 496362 | 0 | 1 of 1 | 1.0e-04 | 463.8 | PROVED |
| (12,13,14,15) | 270 | 3,1 | interval | 5 | 503096 | 0 | 3 of 3 | 1.2e-02 | 468.2 | PROVED |
| (12,13,14,15) | 270 | 3,2 | interval | 1 | 496362 | 0 | 1 of 1 | 1.0e-04 | 460.7 | PROVED |
| (5,14,16,17) | 270 | 0,1 | interval | 1 | 464907 | 0 | 1 of 1 | 5.5e-02 | 390.0 | PROVED |
| (5,14,16,17) | 270 | 0,2 | interval | 1 | 464907 | 0 | 1 of 1 | 1.0e-04 | 389.0 | PROVED |
| (5,14,16,17) | 270 | 1,1 | interval | 5 | 471269 | 0 | 3 of 3 | 7.9e-03 | 312.4 | PROVED |
| (5,14,16,17) | 270 | 1,2 | interval | 119 | 587320 | 1 | 59 of 59 | 1.0e-04 | 372.2 | PROVED |
| (5,14,16,17) | 270 | 2,1 | interval | 5 | 470363 | 0 | 3 of 3 | 1.1e-02 | 334.0 | PROVED |
| (5,14,16,17) | 270 | 2,2 | interval | 1 | 464907 | 0 | 1 of 1 | 1.0e-04 | 330.1 | PROVED |
| (5,14,16,17) | 270 | 3,1 | interval | 5 | 470149 | 0 | 3 of 3 | 8.2e-03 | 335.1 | PROVED |
| (5,14,16,17) | 270 | 3,2 | interval | 1 | 464907 | 0 | 1 of 1 | 1.0e-04 | 332.7 | PROVED |
| (7,10,13,18) | 270 | 0,1 | interval | 5 | 501265 | 0 | 3 of 3 | 6.6e-03 | 434.2 | PROVED |
| (7,10,13,18) | 270 | 0,2 | interval | 1 | 497917 | 0 | 1 of 1 | 1.0e-04 | 428.1 | PROVED |
| (7,10,13,18) | 270 | 1,1 | interval | 5 | 501641 | 0 | 3 of 3 | 2.5e-03 | 455.6 | PROVED |
| (7,10,13,18) | 270 | 2,1 | interval | 3 | 500181 | 0 | 2 of 2 | 1.1e-02 | 346.7 | PROVED |
| (7,10,13,18) | 270 | 2,2 | interval | 1 | 497917 | 0 | 1 of 1 | 1.0e-04 | 364.5 | PROVED |
| (7,10,13,18) | 270 | 3,1 | interval | 1 | 497917 | 0 | 1 of 1 | 3.4e-02 | 364.9 | PROVED |
| (10,14,16,17) | 270 | 3,2 | interval | 1 | 471679 | 0 | 1 of 1 | 1.0e-04 | 336.1 | PROVED |
| (7,10,13,18) | 270 | 0,1 | interval | 5 | 501265 | 0 | 3 of 3 | 6.6e-03 | 381.3 | PROVED |
| (7,10,13,18) | 270 | 0,2 | interval | 1 | 497917 | 0 | 1 of 1 | 1.0e-04 | 399.1 | PROVED |
| (7,10,13,18) | 270 | 1,1 | interval | 5 | 501641 | 0 | 3 of 3 | 2.5e-03 | 456.2 | PROVED |
| (7,10,13,18) | 270 | 1,2 | interval | 113 | 596136 | 1 | 56 of 56 | 1.0e-04 | 409.4 | PROVED |
| (7,10,13,18) | 270 | 2,1 | interval | 3 | 500181 | 0 | 2 of 2 | 1.1e-02 | 375.9 | PROVED |
| (7,10,13,18) | 270 | 2,2 | interval | 1 | 497917 | 0 | 1 of 1 | 1.0e-04 | 386.6 | PROVED |
| (7,10,13,18) | 270 | 3,1 | interval | 1 | 497917 | 0 | 1 of 1 | 3.4e-02 | 380.2 | PROVED |
| (7,10,13,18) | 270 | 3,2 | interval | 53 | 552277 | 0 | 27 of 27 | 1.0e-04 | 403.3 | PROVED |
| (8,10,13,17) | 270 | 0,1 | interval | 11 | 482727 | 0 | 6 of 6 | 2.6e-02 | 337.6 | PROVED |
| (8,10,13,17) | 270 | 0,2 | interval | 1 | 464159 | 0 | 1 of 1 | 1.0e-04 | 328.6 | PROVED |
| (8,10,13,17) | 270 | 1,1 | interval | 7 | 473460 | 0 | 4 of 4 | 8.1e-03 | 334.0 | PROVED |

## Local minimisation of the side from survivor nodes
| source of the survivors | starts | reached a packing (overlap below 1e-8) | of these in the slide family at side U | other packings (side minus U) | smallest S + 6 v - U |
|---|---|---|---|---|---|
| c7_10_13_17_family_ext_w1.jsonl | 117 | 117 | 117 | none | +1.7e-14 |
| class_10_12_13_19.jsonl | 60 | 58 | 1 | +0.0338, +0.0383, +0.0496, +0.0724, +0.0858, +0.1073, +0.1442, +0.1464, +0.1476, +0.1487, +0.1496, +0.1499, +0.1500, +0.1541, +0.1644, +0.1645, +0.1741, +0.1742, +0.2067, +0.2071, +0.2137, +0.2369, +0.2495, +0.3787 | +2.1e-13 |
| hyp_sel_test.jsonl | 45 | 45 | 34 | +0.0454, +0.1001, +0.1002 | +2.0e-14 |
| hyp_test.jsonl | 24 | 24 | 24 | none | +2.8e-14 |
| kscale_n3.jsonl | 6 | 6 | 6 | none | +3.6e-15 |
| q02_a0_r03.jsonl | 150 | 143 | 0 | +0.0858, +0.0877, +0.1000, +0.1072, +0.1073, +0.1108, +0.1210, +0.1340, +0.1390, +0.1426, +0.1442, +0.1451, +0.1454, +0.1461, +0.1464, +0.1465, +0.1476, +0.1487, +0.1490, +0.1496, +0.1499, +0.1509, +0.1531, +0.1534, +0.1541, +0.1584, +0.1594, +0.1603, +0.1620, +0.1646, +0.1657, +0.1705, +0.1741, +0.1742, +0.1920, +0.1954, +0.1967, +0.1991, +0.2016, +0.2099, +0.2151, +0.2452, +0.2495, +0.2504, +0.2712, +0.2766, +0.3787 | +8.6e-02 |
| q02_a0_r04.jsonl | 150 | 143 | 0 | +0.0338, +0.0383, +0.0439, +0.0858, +0.1072, +0.1073, +0.1098, +0.1108, +0.1285, +0.1318, +0.1320, +0.1390, +0.1392, +0.1442, +0.1448, +0.1454, +0.1464, +0.1466, +0.1467, +0.1468, +0.1476, +0.1477, +0.1484, +0.1487, +0.1490, +0.1491, +0.1495, +0.1499, +0.1500, +0.1511, +0.1546, +0.1741, +0.1742, +0.1745, +0.1792, +0.1882, +0.1902, +0.1948, +0.2016, +0.2087, +0.2369, +0.2495, +0.2560, +0.2731, +0.2761, +0.2766, +0.3184, +0.3284, +0.3787 | +3.4e-02 |
| root_10_12_13_19.jsonl | 1678 | 1601 | 10 | +0.0114, +0.0139, +0.0185, +0.0232, +0.0293, +0.0297, +0.0309, +0.0338, +0.0341, +0.0346, +0.0348, +0.0379, +0.0383, +0.0418, +0.0478, +0.0481, +0.0556, +0.0557, +0.0558, +0.0560, +0.0561, +0.0563, +0.0573, +0.0583, +0.0596, +0.0601, +0.0606, +0.0607, +0.0613, +0.0619, +0.0622, +0.0627, +0.0661, +0.0671, +0.0675, +0.0684, +0.0692, +0.0710, +0.0724, +0.0726, +0.0735, +0.0753, +0.0772, +0.0784, +0.0792, +0.0811, +0.0832, +0.0835, +0.0858, +0.0863, +0.0874, +0.0875, +0.0877, +0.0878, +0.0890, +0.0900, +0.0912, +0.0924, +0.0927, +0.0929, +0.0930, +0.0937, +0.0944, +0.0947, +0.0953, +0.0965, +0.0968, +0.0975, +0.0976, +0.0984, +0.1002, +0.1009, +0.1012, +0.1019, +0.1031, +0.1035, +0.1042, +0.1044, +0.1054, +0.1058, +0.1062, +0.1067, +0.1069, +0.1072, +0.1073, +0.1076, +0.1077, +0.1086, +0.1087, +0.1097, +0.1098, +0.1101, +0.1106, +0.1108, +0.1109, +0.1112, +0.1119, +0.1123, +0.1125, +0.1131, +0.1142, +0.1143, +0.1153, +0.1163, +0.1168, +0.1171, +0.1177, +0.1178, +0.1180, +0.1186, +0.1191, +0.1192, +0.1195, +0.1201, +0.1202, +0.1203, +0.1210, +0.1213, +0.1216, +0.1220, +0.1236, +0.1238, +0.1245, +0.1250, +0.1252, +0.1256, +0.1262, +0.1268, +0.1271, +0.1272, +0.1275, +0.1285, +0.1292, +0.1295, +0.1301, +0.1302, +0.1304, +0.1308, +0.1312, +0.1313, +0.1318, +0.1322, +0.1327, +0.1333, +0.1340, +0.1343, +0.1344, +0.1347, +0.1357, +0.1365, +0.1392, +0.1394, +0.1399, +0.1402, +0.1414, +0.1418, +0.1419, +0.1422, +0.1424, +0.1426, +0.1427, +0.1428, +0.1431, +0.1437, +0.1440, +0.1442, +0.1443, +0.1445, +0.1450, +0.1453, +0.1454, +0.1455, +0.1458, +0.1461, +0.1464, +0.1465, +0.1466, +0.1468, +0.1473, +0.1474, +0.1476, +0.1482, +0.1484, +0.1487, +0.1490, +0.1491, +0.1494, +0.1495, +0.1496, +0.1497, +0.1499, +0.1500, +0.1502, +0.1504, +0.1506, +0.1511, +0.1513, +0.1515, +0.1520, +0.1525, +0.1527, +0.1529, +0.1530, +0.1531, +0.1544, +0.1545, +0.1546, +0.1567, +0.1576, +0.1578, +0.1580, +0.1581, +0.1584, +0.1588, +0.1590, +0.1595, +0.1599, +0.1603, +0.1605, +0.1611, +0.1612, +0.1617, +0.1619, +0.1620, +0.1636, +0.1643, +0.1644, +0.1645, +0.1647, +0.1656, +0.1657, +0.1660, +0.1662, +0.1670, +0.1674, +0.1679, +0.1692, +0.1699, +0.1704, +0.1705, +0.1707, +0.1710, +0.1712, +0.1729, +0.1730, +0.1734, +0.1740, +0.1741, +0.1742, +0.1744, +0.1747, +0.1749, +0.1752, +0.1759, +0.1778, +0.1779, +0.1784, +0.1787, +0.1792, +0.1795, +0.1798, +0.1803, +0.1812, +0.1819, +0.1820, +0.1831, +0.1835, +0.1839, +0.1848, +0.1849, +0.1853, +0.1854, +0.1866, +0.1878, +0.1879, +0.1880, +0.1882, +0.1894, +0.1905, +0.1911, +0.1921, +0.1928, +0.1929, +0.1937, +0.1942, +0.1948, +0.1958, +0.1962, +0.1986, +0.1987, +0.1991, +0.1992, +0.2005, +0.2008, +0.2016, +0.2018, +0.2021, +0.2023, +0.2026, +0.2027, +0.2030, +0.2032, +0.2033, +0.2045, +0.2055, +0.2060, +0.2067, +0.2070, +0.2071, +0.2072, +0.2073, +0.2083, +0.2086, +0.2101, +0.2104, +0.2105, +0.2127, +0.2137, +0.2141, +0.2148, +0.2149, +0.2156, +0.2177, +0.2183, +0.2186, +0.2196, +0.2203, +0.2204, +0.2212, +0.2217, +0.2219, +0.2220, +0.2226, +0.2230, +0.2240, +0.2242, +0.2244, +0.2246, +0.2258, +0.2270, +0.2305, +0.2314, +0.2320, +0.2327, +0.2328, +0.2330, +0.2350, +0.2358, +0.2369, +0.2370, +0.2371, +0.2373, +0.2388, +0.2394, +0.2398, +0.2410, +0.2417, +0.2433, +0.2441, +0.2454, +0.2473, +0.2480, +0.2495, +0.2497, +0.2502, +0.2552, +0.2553, +0.2559, +0.2577, +0.2581, +0.2590, +0.2611, +0.2626, +0.2636, +0.2641, +0.2643, +0.2646, +0.2650, +0.2661, +0.2666, +0.2678, +0.2682, +0.2683, +0.2685, +0.2706, +0.2711, +0.2712, +0.2731, +0.2750, +0.2766, +0.2783, +0.2786, +0.2796, +0.2806, +0.2843, +0.2874, +0.2880, +0.2929, +0.2945, +0.2951, +0.2960, +0.2994, +0.3026, +0.3033, +0.3158, +0.3215, +0.3283, +0.3284, +0.3286, +0.3347, +0.3449, +0.3496, +0.3698, +0.3710, +0.3787, +0.4355 | +7.3e-14 |
| rounds_c10_14_16_17_family_ext_n6.jsonl | 51 | 51 | 51 | none | +7.1e-15 |
| rounds_c10_14_16_17_wide_ext_n3.jsonl | 87 | 87 | 87 | none | +4.4e-15 |
| rounds_c12_13_14_15_family_ext_n6.jsonl | 54 | 54 | 54 | none | +5.3e-15 |
| rounds_c12_13_14_15_wide_ext_n3.jsonl | 87 | 87 | 87 | none | +3.6e-15 |
| rounds_c5_14_16_17_family_ext_n6.jsonl | 60 | 60 | 60 | none | +6.2e-15 |
| rounds_c5_14_16_17_wide_ext_n3.jsonl | 87 | 87 | 87 | none | +5.3e-15 |
| rounds_c7_10_13_17_family_ext_n6.jsonl | 72 | 72 | 72 | none | +4.4e-15 |
| rounds_c7_10_13_17_tol060.jsonl | 30 | 30 | 30 | none | +1.2e-14 |
| rounds_c7_10_13_17_tol100.jsonl | 12 | 12 | 12 | none | +1.1e-13 |
| rounds_c7_10_13_17_tol150.jsonl | 6 | 6 | 6 | none | +6.2e-15 |
| rounds_c7_10_13_17_wide_ext_n3.jsonl | 99 | 99 | 99 | none | +4.4e-15 |
| rounds_c7_10_13_18_family_ext_n6.jsonl | 54 | 54 | 54 | none | +3.1e-14 |
| rounds_c7_10_13_18_wide_ext_n3.jsonl | 93 | 93 | 93 | none | +1.2e-14 |
| rounds_c8_10_13_17_family_ext_n6.jsonl | 66 | 66 | 66 | none | +6.2e-15 |
| rounds_c8_10_13_17_wide_ext_n3.jsonl | 99 | 99 | 99 | none | +1.1e-14 |
| w02_a0_r04_0.jsonl | 100 | 95 | 0 | +0.0297, +0.0338, +0.0341, +0.0383, +0.0811, +0.0858, +0.0960, +0.1035, +0.1072, +0.1073, +0.1108, +0.1248, +0.1340, +0.1458, +0.1464, +0.1472, +0.1476, +0.1487, +0.1490, +0.1496, +0.1499, +0.1509, +0.1528, +0.1537, +0.1576, +0.1584, +0.1589, +0.1646, +0.1695, +0.1741, +0.1742, +0.1752, +0.1882, +0.1902, +0.1992, +0.2071, +0.2134, +0.2333, +0.2340, +0.2495, +0.2760, +0.2999, +0.3675, +0.3787 | +3.0e-02 |
| w02_a0_r04_1.jsonl | 74 | 71 | 0 | +0.0338, +0.0735, +0.0858, +0.0928, +0.1072, +0.1073, +0.1177, +0.1340, +0.1431, +0.1464, +0.1465, +0.1468, +0.1476, +0.1484, +0.1487, +0.1499, +0.1500, +0.1541, +0.1576, +0.1741, +0.1866, +0.1987, +0.2016, +0.2147, +0.2495, +0.3284 | +3.4e-02 |

All starts: 3361; reached a packing: 3260; in the slide family at side U: 1149; packings with S + 6 v below U - 1e-9: 0; smallest S + 6 v - U: +3.55e-15

## Root domains after propagation (one node, K = 270) and cost of the hypothesis design
| class | live angle bins of core tiles (median) | (max) | box width of core tiles (median) | centre of the plus: live bins | box width | root CPU s | nodes of the eight trees | exclusion leaves | CPU s |
|---|---|---|---|---|---|---|---|---|---|
| (7,10,13,17) | 25 | 37 | 0.127 | 7 | 0.021 | 25 | 212 | 3 | 266.4 |
| (12,13,14,15) | 19 | 32 | 0.188 | 6 | 0.018 | 42 | 100 | 1 | 395.9 |
| (5,14,16,17) | 18 | 33 | 0.187 | 6 | 0.019 | 29 | 138 | 1 | 300.4 |
| (10,14,16,17) | 19 | 32 | 0.187 | 6 | 0.018 | 30 | 20 | 0 | 276.9 |
| (7,10,13,18) | 25 | 33 | 0.088 | 7 | 0.021 | 34 | 182 | 1 | 346.6 |
| (8,10,13,17) | 26 | 37 | 0.190 | 7 | 0.021 | 31 | 236 | 6 | 300.7 |
| (11,14,15,17) | 19 | 32 | 0.146 | 6 | 0.017 | 34 | 100 | 3 | 303.0 |
| (8,10,13,18) | 24 | 34 | 0.171 | 7 | 0.021 | 29 | 156 | 9 | 185.0 |
| (7,13,15,17) | 23 | 32 | 0.110 | 6 | 0.020 | 24 | 146 | 1 | 167.0 |
| (10,12,13,14) | 19 | 33 | 0.151 | 6 | 0.018 | 36 | 118 | 2 | 222.8 |
| (10,12,14,18) | 18 | 32 | 0.093 | 6 | 0.018 | 31 | 96 | 3 | 193.0 |
| (8,10,14,18) | 25 | 33 | 0.171 | 7 | 0.021 | 30 | 158 | 7 | 198.3 |
| (10,11,14,17) | 19 | 31 | 0.146 | 6 | 0.018 | 33 | 14 | 0 | 185.1 |
| (5,11,14,17) | 18 | 32 | 0.147 | 6 | 0.019 | 37 | 92 | 1 | 219.1 |
| (10,13,14,17) | 25 | 34 | 0.097 | 7 | 0.021 | 30 | 154 | 4 | 206.5 |
| (10,12,13,19) | 270 | 270 | 0.789 | 165 | 0.450 | 52 | 439 | 150 | 2013.8 |
| (5,16,17,19) | 256 | 270 | 0.698 | 93 | 0.469 | 46 | 142 | 42 | 564.3 |
| (7,12,14,15) | 270 | 270 | 0.761 | 270 | 0.761 | 63 | 260 | 60 | 1265.3 |
| (11,14,16,17) | 16 | 31 | 0.119 | 6 | 0.018 | 38 | 14 | 0 | 224.2 |
| (8,15,16,17) | 19 | 32 | 0.082 | 6 | 0.017 | 21 | 66 | 1 | 122.5 |
| (10,13,14,18) | 20 | 27 | 0.079 | 6 | 0.019 | 24 | 78 | 0 | 155.9 |
| (7,10,14,18) | 25 | 33 | 0.087 | 7 | 0.021 | 34 | 174 | 3 | 215.2 |
| (8,11,15,17) | 19 | 32 | 0.076 | 6 | 0.017 | 25 | 68 | 1 | 151.7 |
| (7,12,15,19) | 17 | 32 | 0.106 | 6 | 0.018 | 29 | 14 | 0 | 262.5 |
| (7,13,15,18) | 25 | 33 | 0.088 | 7 | 0.021 | 32 | 148 | 2 | 212.6 |
| (5,14,17,22) | 19 | 33 | 0.086 | 7 | 0.019 | 38 | 124 | 6 | 245.5 |
| (7,10,12,14) | 18 | 32 | 0.080 | 6 | 0.018 | 30 | 52 | 1 | 189.2 |
| (8,10,16,17) | 16 | 32 | 0.075 | 6 | 0.017 | 22 | 14 | 0 | 131.0 |
| (5,8,16,17) | 16 | 33 | 0.076 | 6 | 0.018 | 24 | 106 | 2 | 155.9 |
| (8,11,16,17) | 16 | 31 | 0.071 | 6 | 0.017 | 27 | 12 | 0 | 160.9 |
| (8,10,11,17) | 16 | 31 | 0.074 | 6 | 0.017 | 24 | 12 | 0 | 139.4 |
| (5,8,11,17) | 15 | 32 | 0.073 | 6 | 0.018 | 25 | 78 | 4 | 214.3 |
| (10,11,17,19) | 18 | 31 | 0.092 | 6 | 0.017 | 28 | 10 | 0 | 152.2 |
| (7,10,12,19) | 17 | 32 | 0.077 | 6 | 0.018 | 27 | 14 | 0 | 236.1 |
| (10,12,13,18) | 14 | 29 | 0.070 | 6 | 0.017 | 32 | 8 | 0 | 186.1 |
| (7,14,15,18) | 25 | 33 | 0.087 | 7 | 0.021 | 37 | 166 | 7 | 228.6 |
| (5,11,17,19) | 18 | 31 | 0.092 | 6 | 0.018 | 30 | 88 | 1 | 181.1 |
| (5,17,19,22) | 18 | 33 | 0.078 | 7 | 0.019 | 30 | 126 | 6 | 198.0 |
| (7,12,19,21) | 16 | 31 | 0.076 | 6 | 0.017 | 18 | 12 | 0 | 121.3 |

## Class (10,12,13,19), K = 270: the two slow trees split into sub-problems by region constraints of the corner square (angle window) and the inner square (angle window and four edges)
| tree | sub-problem | constraints imposed | constraints violated | result | nodes | exclusion leaves | containment leaves | unexplored measure | CPU s | controls inside | controls in containment leaves | violations |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0,2 | piece_a0_b0 | 0,5,6,7,8,9 | - | CLOSED | 1 | 0 | 1 | 0 | 61 | 15 | 15 | 0 |
| 0,2 | piece_a0_b2 | 0,5 | 6 | EXCLUDED | 1 | 1 | 0 | 0 | 1 | 0 | 0 | 0 |
| 0,2 | piece_a0_b3 | 0,5,6 | 7 | CLOSED | 3 | 1 | 1 | 0 | 50 | 0 | 0 | 0 |
| 0,2 | piece_a0_b4 | 0,5,6,7 | 8 | CLOSED | 1 | 0 | 1 | 0 | 43 | 0 | 0 | 0 |
| 0,2 | piece_a0_b5 | 0,5,6,7,8 | 9 | EXCLUDED | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0 |
| 0,2 | piece_a1_b0 | 5,6,7,8,9 | 0 | CLOSED | 1 | 0 | 1 | 0 | 40 | 0 | 0 | 0 |
| 0,2 | piece_a1_b2 | 5 | 0,6 | EXCLUDED | 1 | 1 | 0 | 0 | 1 | 0 | 0 | 0 |
| 0,2 | piece_a1_b3 | 5,6 | 0,7 | CLOSED | 19 | 7 | 3 | 0 | 246 | 0 | 0 | 0 |
| 0,2 | piece_a1_b4 | 5,6,7 | 0,8 | CLOSED | 11 | 4 | 2 | 0 | 89 | 0 | 0 | 0 |
| 0,2 | piece_a1_b5 | 5,6,7,8 | 0,9 | EXCLUDED | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0 |
| 1,2 | piece12_a0_b0 | 10,15,16,17,18,19 | - | CLOSED | 1 | 0 | 1 | 0 | 18 | 15 | 15 | 0 |
| 1,2 | piece12_a0_b2 | 10,15 | 16 | EXCLUDED | 1 | 1 | 0 | 0 | 1 | 0 | 0 | 0 |
| 1,2 | piece12_a0_b3 | 10,15,16 | 17 | EXCLUDED | 1 | 1 | 0 | 0 | 1 | 0 | 0 | 0 |
| 1,2 | piece12_a0_b4 | 10,15,16,17 | 18 | CLOSED | 15 | 7 | 1 | 0 | 65 | 0 | 0 | 0 |
| 1,2 | piece12_a0_b5 | 10,15,16,17,18 | 19 | EXCLUDED | 1 | 1 | 0 | 0 | 19 | 0 | 0 | 0 |
| 1,2 | piece12_a1_b0 | 15,16,17,18,19 | 10 | CLOSED | 1 | 0 | 1 | 0 | 19 | 0 | 0 | 0 |
| 1,2 | piece12_a1_b2 | 15 | 10,16 | EXCLUDED | 1 | 1 | 0 | 0 | 4 | 0 | 0 | 0 |
| 1,2 | piece12_a1_b3 | 15,16 | 10,17 | EXCLUDED | 1 | 1 | 0 | 0 | 2 | 0 | 0 | 0 |
| 1,2 | piece12_a1_b4 | 15,16,17 | 10,18 | EXCLUDED | 35 | 18 | 0 | 0 | 201 | 0 | 0 | 0 |
| 1,2 | piece12_a1_b5 | 15,16,17,18 | 10,19 | EXCLUDED | 1 | 1 | 0 | 0 | 27 | 0 | 0 | 0 |

## Class (10,12,13,19), K = 270: second split of the sub-problems "angle of the inner square outside its window" into 12 ranges of angle bins
| tree | sub-problem | angle bins of the inner square (tile:first:last) | corner square angle window | result | nodes | exclusion leaves | containment leaves | unexplored measure | CPU s | violations |
|---|---|---|---|---|---|---|---|---|---|---|
| 0,2 | q02_a0_r00 | 5:6:27 | imposed | CLOSED | 9 | 4 | 1 | 0 | 52 | 0 |
| 0,2 | q02_a0_r01 | 5:28:48 | imposed | CLOSED | 11 | 4 | 2 | 0 | 219 | 0 |
| 0,2 | q02_a0_r02 | 5:49:69 | imposed | EXCLUDED | 3 | 2 | 0 | 0 | 75 | 0 |
| 0,2 | q02_a0_r03 | 5:70:91 | imposed | UNDECIDED | 406 | 193 | 0 | 0.999 | 1510 | 0 |
| 0,2 | q02_a0_r04 | 5:92:113 | imposed | UNDECIDED | 369 | 168 | 0 | 1 | 1515 | 0 |
| 0,2 | q02_a0_r05 | 5:114:134 | imposed | EXCLUDED | 3 | 2 | 0 | 0 | 72 | 0 |
| 0,2 | q02_a0_r06 | 5:135:155 | imposed | EXCLUDED | 1 | 1 | 0 | 0 | 20 | 0 |
| 0,2 | q02_a0_r07 | 5:156:177 | imposed | EXCLUDED | 1 | 1 | 0 | 0 | 20 | 0 |
| 0,2 | q02_a0_r08 | 5:178:199 | imposed | EXCLUDED | 1 | 1 | 0 | 0 | 20 | 0 |
| 0,2 | q02_a0_r09 | 5:200:220 | imposed | EXCLUDED | 1 | 1 | 0 | 0 | 20 | 0 |
| 0,2 | q02_a0_r10 | 5:221:241 | imposed | EXCLUDED | 1 | 1 | 0 | 0 | 14 | 0 |
| 0,2 | q02_a0_r11 | 5:242:263 | imposed | CLOSED | 9 | 4 | 1 | 0 | 57 | 0 |
| 0,2 | q02_a1_r00 | 5:6:27 | violated | CLOSED | 23 | 10 | 2 | 0 | 143 | 0 |
| 0,2 | q02_a1_r01 | 5:28:48 | violated | CLOSED | 27 | 11 | 3 | 0 | 291 | 0 |
| 0,2 | q02_a1_r02 | 5:49:69 | violated | EXCLUDED | 17 | 9 | 0 | 0 | 188 | 0 |
| 0,2 | q02_a1_r03 | 5:70:91 | violated | EXCLUDED | 27 | 14 | 0 | 0 | 239 | 0 |
| 0,2 | q02_a1_r04 | 5:92:113 | violated | EXCLUDED | 131 | 66 | 0 | 0 | 599 | 0 |
| 0,2 | q02_a1_r05 | 5:114:134 | violated | EXCLUDED | 1 | 1 | 0 | 0 | 17 | 0 |
| 0,2 | q02_a1_r06 | 5:135:155 | violated | EXCLUDED | 1 | 1 | 0 | 0 | 17 | 0 |
| 0,2 | q02_a1_r07 | 5:156:177 | violated | EXCLUDED | 1 | 1 | 0 | 0 | 20 | 0 |
| 0,2 | q02_a1_r08 | 5:178:199 | violated | EXCLUDED | 1 | 1 | 0 | 0 | 17 | 0 |
| 0,2 | q02_a1_r09 | 5:200:220 | violated | EXCLUDED | 1 | 1 | 0 | 0 | 14 | 0 |
| 0,2 | q02_a1_r10 | 5:221:241 | violated | EXCLUDED | 1 | 1 | 0 | 0 | 17 | 0 |
| 0,2 | q02_a1_r11 | 5:242:263 | violated | CLOSED | 25 | 11 | 2 | 0 | 224 | 0 |
| 1,2 | q12_a0_r00 | 8:6:27 | imposed | CLOSED | 7 | 3 | 1 | 0 | 54 | 0 |
| 1,2 | q12_a0_r01 | 8:28:48 | imposed | EXCLUDED | 5 | 3 | 0 | 0 | 60 | 0 |
| 1,2 | q12_a0_r02 | 8:49:69 | imposed | EXCLUDED | 1 | 1 | 0 | 0 | 28 | 0 |
| 1,2 | q12_a0_r03 | 8:70:91 | imposed | EXCLUDED | 1 | 1 | 0 | 0 | 18 | 0 |
| 1,2 | q12_a0_r04 | 8:92:113 | imposed | EXCLUDED | 1 | 1 | 0 | 0 | 16 | 0 |
| 1,2 | q12_a0_r05 | 8:114:134 | imposed | EXCLUDED | 19 | 10 | 0 | 0 | 72 | 0 |
| 1,2 | q12_a0_r06 | 8:135:155 | imposed | EXCLUDED | 93 | 47 | 0 | 0 | 187 | 0 |
| 1,2 | q12_a0_r07 | 8:156:177 | imposed | EXCLUDED | 5 | 3 | 0 | 0 | 43 | 0 |
| 1,2 | q12_a0_r08 | 8:178:199 | imposed | EXCLUDED | 67 | 34 | 0 | 0 | 127 | 0 |
| 1,2 | q12_a0_r09 | 8:200:220 | imposed | EXCLUDED | 39 | 20 | 0 | 0 | 97 | 0 |
| 1,2 | q12_a0_r10 | 8:221:241 | imposed | EXCLUDED | 15 | 8 | 0 | 0 | 63 | 0 |
| 1,2 | q12_a0_r11 | 8:242:263 | imposed | CLOSED | 13 | 6 | 1 | 0 | 61 | 0 |
| 1,2 | q12_a1_r00 | 8:6:27 | violated | CLOSED | 13 | 6 | 1 | 0 | 62 | 0 |
| 1,2 | q12_a1_r01 | 8:28:48 | violated | EXCLUDED | 15 | 8 | 0 | 0 | 114 | 0 |
| 1,2 | q12_a1_r02 | 8:49:69 | violated | EXCLUDED | 1 | 1 | 0 | 0 | 27 | 0 |
| 1,2 | q12_a1_r03 | 8:70:91 | violated | EXCLUDED | 1 | 1 | 0 | 0 | 27 | 0 |
| 1,2 | q12_a1_r04 | 8:92:113 | violated | EXCLUDED | 1 | 1 | 0 | 0 | 27 | 0 |
| 1,2 | q12_a1_r05 | 8:114:134 | violated | EXCLUDED | 49 | 25 | 0 | 0 | 202 | 0 |
| 1,2 | q12_a1_r06 | 8:135:155 | violated | EXCLUDED | 209 | 105 | 0 | 0 | 541 | 0 |
| 1,2 | q12_a1_r07 | 8:156:177 | violated | EXCLUDED | 167 | 84 | 0 | 0 | 341 | 0 |
| 1,2 | q12_a1_r08 | 8:178:199 | violated | EXCLUDED | 245 | 123 | 0 | 0 | 441 | 0 |
| 1,2 | q12_a1_r09 | 8:200:220 | violated | EXCLUDED | 125 | 63 | 0 | 0 | 228 | 0 |
| 1,2 | q12_a1_r10 | 8:221:241 | violated | EXCLUDED | 43 | 22 | 0 | 0 | 114 | 0 |
| 1,2 | q12_a1_r11 | 8:242:263 | violated | CLOSED | 37 | 18 | 1 | 0 | 97 | 0 |

## Class (10,12,13,19), K = 270: third split of two second-level sub-problems into 4 ranges of angle bins each
| tree | sub-problem | angle bins of the inner square | result | nodes | exclusion leaves | containment leaves | CPU s |
|---|---|---|---|---|---|---|---|
| 0,2 | w02_a0_r03_0 | 5:70:75 | EXCLUDED | 3 | 2 | 0 | 49 |
| 0,2 | w02_a0_r03_1 | 5:76:80 | EXCLUDED | 9 | 5 | 0 | 77 |
| 0,2 | w02_a0_r03_2 | 5:81:85 | EXCLUDED | 179 | 90 | 0 | 519 |
| 0,2 | w02_a0_r03_3 | 5:86:91 | EXCLUDED | 449 | 225 | 0 | 1092 |
| 0,2 | w02_a0_r04_0 | 5:92:97 | UNDECIDED | 584 | 281 | 0 | 1501 |
| 0,2 | w02_a0_r04_1 | 5:98:102 | UNDECIDED | 677 | 323 | 0 | 1511 |
| 0,2 | w02_a0_r04_2 | 5:103:107 | UNDECIDED | 929 | 453 | 0 | 1500 |
| 0,2 | w02_a0_r04_3 | 5:108:113 | EXCLUDED | 535 | 268 | 0 | 1040 |

## Class (10,12,13,19), K = 270: exact check of the direct trees and of the sub-problems
| record | tree | constraints imposed | violated | angle bins | engine | nodes | cuts checked | exclusion leaves | containment leaves verified | checker s | verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|
| piece12_a0_b0 | 1,2 | 10,15,16,17,18,19 | - | - | CLOSED | 1 | 433347 | 0 | 1 of 1 | 249.2 | PROVED |
| piece12_a0_b2 | 1,2 | 10,15 | 16 | - | EXCLUDED | 1 | 271806 | 1 | 0 of 0 | 27.8 | PROVED |
| piece12_a0_b3 | 1,2 | 10,15,16 | 17 | - | EXCLUDED | 1 | 271682 | 1 | 0 of 0 | 27.6 | PROVED |
| piece12_a0_b4 | 1,2 | 10,15,16,17 | 18 | - | CLOSED | 15 | 495380 | 7 | 1 of 1 | 327.7 | PROVED |
| piece12_a0_b5 | 1,2 | 10,15,16,17,18 | 19 | - | EXCLUDED | 1 | 435899 | 1 | 0 of 0 | 253.7 | PROVED |
| piece12_a1_b3 | 1,2 | 15,16 | 10,17 | - | EXCLUDED | 1 | 282802 | 1 | 0 of 0 | 30.2 | PROVED |
| piece12_a1_b4 | 1,2 | 15,16,17 | 10,18 | - | EXCLUDED | 35 | 637511 | 18 | 0 of 0 | 525.3 | PROVED |
| piece12_a1_b5 | 1,2 | 15,16,17,18 | 10,19 | - | EXCLUDED | 1 | 447999 | 1 | 0 of 0 | 267.8 | PROVED |
| piece_a0_b0 | 0,2 | 0,5,6,7,8,9 | - | - | CLOSED | 1 | 445785 | 0 | 1 of 1 | 307.4 | PROVED |
| piece_a0_b2 | 0,2 | 0,5 | 6 | - | EXCLUDED | 1 | 279259 | 1 | 0 of 0 | 21.8 | PROVED |
| piece_a0_b3 | 0,2 | 0,5,6 | 7 | - | CLOSED | 3 | 459811 | 1 | 1 of 1 | 303.6 | PROVED |
| piece_a0_b4 | 0,2 | 0,5,6,7 | 8 | - | CLOSED | 1 | 443675 | 0 | 1 of 1 | 287.7 | PROVED |
| piece_a0_b5 | 0,2 | 0,5,6,7,8 | 9 | - | EXCLUDED | 1 | 0 | 1 | 0 of 0 | 0.0 | PROVED |
| piece_a1_b0 | 0,2 | 5,6,7,8,9 | 0 | - | CLOSED | 1 | 453381 | 0 | 1 of 1 | 299.5 | PROVED |
| piece_a1_b2 | 0,2 | 5 | 0,6 | - | EXCLUDED | 1 | 284722 | 1 | 0 of 0 | 24.3 | PROVED |
| piece_a1_b3 | 0,2 | 5,6 | 0,7 | - | CLOSED | 19 | 606020 | 7 | 3 of 3 | 540.8 | PROVED |
| piece_a1_b4 | 0,2 | 5,6,7 | 0,8 | - | CLOSED | 11 | 533108 | 4 | 2 of 2 | 404.2 | PROVED |
| piece_a1_b5 | 0,2 | 5,6,7,8 | 0,9 | - | EXCLUDED | 1 | 0 | 1 | 0 of 0 | 0.1 | PROVED |
| q02_a0_r00 | 0,2 | 0 | - | 5:6:27 | CLOSED | 9 | 484561 | 4 | 1 of 1 | 336.4 | PROVED |
| q02_a0_r01 | 0,2 | 0 | - | 5:28:48 | CLOSED | 11 | 513149 | 4 | 2 of 2 | 396.9 | PROVED |
| q02_a0_r02 | 0,2 | 0 | - | 5:49:69 | EXCLUDED | 3 | 468981 | 2 | 0 of 0 | 319.3 | PROVED |
| q02_a0_r05 | 0,2 | 0 | - | 5:114:134 | EXCLUDED | 3 | 453951 | 2 | 0 of 0 | 275.1 | PROVED |
| q02_a0_r06 | 0,2 | 0 | - | 5:135:155 | EXCLUDED | 1 | 403624 | 1 | 0 of 0 | 196.1 | PROVED |
| q02_a0_r07 | 0,2 | 0 | - | 5:156:177 | EXCLUDED | 1 | 402836 | 1 | 0 of 0 | 203.6 | PROVED |
| q02_a0_r08 | 0,2 | 0 | - | 5:178:199 | EXCLUDED | 1 | 403245 | 1 | 0 of 0 | 202.5 | PROVED |
| q02_a0_r09 | 0,2 | 0 | - | 5:200:220 | EXCLUDED | 1 | 403347 | 1 | 0 of 0 | 205.0 | PROVED |
| q02_a0_r10 | 0,2 | 0 | - | 5:221:241 | EXCLUDED | 1 | 404166 | 1 | 0 of 0 | 207.4 | PROVED |
| q02_a0_r11 | 0,2 | 0 | - | 5:242:263 | CLOSED | 9 | 478804 | 4 | 1 of 1 | 328.7 | PROVED |
| q02_a1_r00 | 0,2 | - | 0 | 5:6:27 | CLOSED | 23 | 646012 | 10 | 2 of 2 | 623.7 | PROVED |
| q02_a1_r01 | 0,2 | - | 0 | 5:28:48 | CLOSED | 27 | 690304 | 11 | 3 of 3 | 725.8 | PROVED |
| q02_a1_r02 | 0,2 | - | 0 | 5:49:69 | EXCLUDED | 17 | 636880 | 9 | 0 of 0 | 620.2 | PROVED |
| q02_a1_r03 | 0,2 | - | 0 | 5:70:91 | EXCLUDED | 27 | 680929 | 14 | 0 of 0 | 809.9 | PROVED |
| q02_a1_r05 | 0,2 | - | 0 | 5:114:134 | EXCLUDED | 1 | 425817 | 1 | 0 of 0 | 288.4 | PROVED |
| q02_a1_r06 | 0,2 | - | 0 | 5:135:155 | EXCLUDED | 1 | 411206 | 1 | 0 of 0 | 219.4 | PROVED |
| q02_a1_r07 | 0,2 | - | 0 | 5:156:177 | EXCLUDED | 1 | 410602 | 1 | 0 of 0 | 215.3 | PROVED |
| q02_a1_r08 | 0,2 | - | 0 | 5:178:199 | EXCLUDED | 1 | 410760 | 1 | 0 of 0 | 215.9 | PROVED |
| q02_a1_r09 | 0,2 | - | 0 | 5:200:220 | EXCLUDED | 1 | 410547 | 1 | 0 of 0 | 220.6 | PROVED |
| q02_a1_r10 | 0,2 | - | 0 | 5:221:241 | EXCLUDED | 1 | 411501 | 1 | 0 of 0 | 213.2 | PROVED |
| q02_a1_r11 | 0,2 | - | 0 | 5:242:263 | CLOSED | 25 | 643266 | 11 | 2 of 2 | 598.6 | PROVED |
| q12_a0_r00 | 1,2 | 10 | - | 8:6:27 | CLOSED | 7 | 481280 | 3 | 1 of 1 | 333.9 | PROVED |
| q12_a0_r01 | 1,2 | 10 | - | 8:28:48 | EXCLUDED | 5 | 442505 | 3 | 0 of 0 | 308.1 | PROVED |
| q12_a0_r02 | 1,2 | 10 | - | 8:49:69 | EXCLUDED | 1 | 427134 | 1 | 0 of 0 | 268.5 | PROVED |
| q12_a0_r03 | 1,2 | 10 | - | 8:70:91 | EXCLUDED | 1 | 419971 | 1 | 0 of 0 | 260.0 | PROVED |
| q12_a0_r04 | 1,2 | 10 | - | 8:92:113 | EXCLUDED | 1 | 424668 | 1 | 0 of 0 | 302.2 | PROVED |
| q12_a0_r05 | 1,2 | 10 | - | 8:114:134 | EXCLUDED | 19 | 513633 | 10 | 0 of 0 | 390.0 | PROVED |
| q12_a0_r07 | 1,2 | 10 | - | 8:156:177 | EXCLUDED | 5 | 469885 | 3 | 0 of 0 | 333.8 | PROVED |
| w02_a0_r03_0 | 0,2 | 0 | - | 5:70:75 | EXCLUDED | 3 | 469559 | 2 | 0 of 0 | 332.7 | PROVED |
| w02_a0_r03_1 | 0,2 | 0 | - | 5:76:80 | EXCLUDED | 9 | 501172 | 5 | 0 of 0 | 376.0 | PROVED |
| certify_hard | 0,2 | 0 | - | 5:135:155 | EXCLUDED | 1 | 403624 | 1 | 0 of 0 | 248.6 | PROVED |
| certify_hard | 0,2 | 0,5,6,7,8,9 | - | - | CLOSED | 1 | 445785 | 0 | 1 of 1 | 336.7 | PROVED |
