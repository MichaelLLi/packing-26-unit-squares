# Re-check manifest of agent c5

`recheck_manifest.csv` has one line per class that agent c5 closed on the board L0 = 28107/5000 with the master mark set (`cfg_n26master_56214_10000.json`: L, core half-side RHO = 99999/200000, 30 marks; mark indices in increasing (y, x), as in c1's files). A line is in the file only if c1's `checker_fast` printed ACCEPT for the certificate and the USED set of the checker line is disjoint from the unassigned set. When a class was closed more than once, the line is the accepted certificate with the fewest bins.

## Columns

- `class_id`, `u1` to `u4`: class index in c1's class list and the four unassigned marks (the representative of the class).
- `level`: name of the level (`u128 n60` = 128 uniform bins, at most 60 nodes; `u270+x3 n1` = 270 uniform bins refined once on the stuck root node, one node; `b3 ...` = banded grid; `md5e-05` = cut depth 5e-5).
- `engine`, `engine_binary_on_grid`, `engine_source`, `engine_source_sha256`: the engine that wrote the certificate. `engine_c5v1`, `engine_c5v2` and `engine_c5v3` are c1's `engine_v2.cpp` plus diagnostic output lines and write the same certificate for the same input (checked by hash for one class between `engine_c5v1` and `engine_c5v3`); `engine_v1` is c1's.
- `grid_file` (in this folder) and `grid_file_on_grid`: the angle grid. First line K+1, then K+1 lines "p q"; this is the GRID block of the certificate header.
- `bins`, `maxnodes`, `mindepth`, `wtheta`, `maxsweeps`, `pairmode`, `probe`, `maxdepth`, `probesweeps`: the engine input. `maxdepth` and `probesweeps` are empty when `probe` is 0, and then the lines PROBE, MAXDEPTH and PROBESWEEPS are not written.
- `expected_sha256`: SHA-256 of the certificate file as checked on the cluster (Unix line endings). `certificate_bytes`, `cuts`, `nodes`, `leaves`, `engine_seconds`, `checker_seconds`: size and cost measured on the cluster (one core).
- `record_file`: the file in `runs/` that holds the original record.

## Engine input (text file, one argument of the engine)

```
L <decimal, %.17g of 28107/5000>
RHO <decimal, %.17g of 99999/200000>
MARKS 30
<x y>                      30 lines, %.17g of the exact marks
K <bins>
<p q>                      bins+1 lines, the grid file without its first line
TILES 26 <the 26 marks not in u1..u4, increasing>
ASSIGNED 26 <the same 26 marks>
MAXNODES <maxnodes>
MINDEPTH <mindepth>
WTHETA <wtheta>
MAXSWEEPS <maxsweeps>
DUMP 0
PAIRMODE <pairmode>
PROBE <probe>              only if probe > 0, followed by MAXDEPTH <maxdepth> and PROBESWEEPS <probesweeps>
CERT <path of the proof tree to write>
```

The certificate is the header (`L p/q`, `RHO p/q`, `MARKS 30` and the 30 exact marks as `p/q p/q`, `GRID K+1` and the K+1 lines "p q", `TILES 26 ...`, `ASSIGNED 26 ...`, `PROOF`) followed by the proof tree that the engine wrote; `sqlib.header_text` and `sqlib.write_bundle` of c1 write exactly this, and `c5lib.run_one` calls them. The engine prints `RESULT EXCLUDED ...` when the tree is complete.

In Python, with the files of this folder: `regen_hash.py <class_id>[,<class_id>...]` regenerates certificates from `records/closed_c5.jsonl` and compares the SHA-256 after replacing CR LF by LF.

## Seven classes closed again for agent L3

On 26 November at 13:56, at the request of the coordinator, I ran the classes with ids 1701, 1827, 2522, 2530, 2960, 2962 and 5680 again (array `c5x7`, records `runs/grid_x7.jsonl`). c4 had closed them at 270 uniform bins with one node, and agent L3 had no recipe for them. Each is closed at 270 uniform bins with one node (no split) by `engine_c5v3`, and e1check accepted each certificate (engine 17 to 29 seconds, e1check 40 to 68 seconds). The SHA-256 of each certificate equals the one in c4's record, so the two pipelines write the same file. Their lines are in `recheck_manifest.csv` like those of every other class.
