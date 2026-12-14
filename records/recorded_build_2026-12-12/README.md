# Recorded build of `Final/S26.lean`, 12 to 14 December 2026

This folder records a new build of the whole import closure of `lean/Final/S26.lean`, from a fresh clone at the tag `h1-trees-2026-12-11` (commit `249c2d9`). It was made in answer to the second question of the Squares Project tracker's re-review of 11 December 2026, which asked whether one recorded run could compile the whole closure on one machine.

**Result.** The whole closure compiles, and the final theorem is the one of 27 November 2026. `Final/S26.lean` compiled with exit code 0 and without an error, a warning or `sorry`. It proves `packs_26_iff : ∀ L : ℝ, Packs 26 L ↔ U ≤ L` and `s26 : sInf {L | Packs 26 L} = U`, with `U = (7 + 3 √2) / 2`, and neither has a hypothesis. `#print axioms s26` lists the same 14,116 names in the same order as the log of 27 November: `propext`, `Classical.choice`, `Quot.sound` and 14,113 axioms of `native_decide`. The compiled files of `L0Index.L0ex` and `Final.S26` have the SHA-256 of the files of 27 November.

**It is not a build on one machine.** One compute node of a Linux cluster compiled every module below the index. The last two files, `L0Index/L0ex.lean` and `Final/S26.lean`, were compiled on a Windows PC. Their import closure needs about 70,000 memory mappings in one process, and the node allows a process 65,530 (`vm.max_map_count`, the Linux default), which only an administrator can raise. The one attempt of `L0Index.L0ex` on the node failed for this reason (`MAP_COUNT_NOTE.md`).

## What was produced again, and how it compares

On the node, the run read no compiled file, certificate or other output of the earlier build. All comparisons are by SHA-256 with the records of the earlier build in this repository, except for the index pieces, for which those records hold no digests; they were compared with the earlier build's files on the PC.

| Object | Produced again | Equal | Different |
|---|---:|---:|---:|
| Exclusion certificates | 13,704 | 13,704 | 0 |
| Tree certificates of agents f1 and f2 | 384 | 384 | 0 |
| Exclusion facts (`Classes_master`), `.olean` | 13,704 | 13,704 | 0 |
| Tree modules (`TreeFacts`), `.olean` | 394 | 393 | 1 |
| Tree class modules (`TreeClass`), `.olean` | 51 | 51 | 0 |
| Index pieces (`L0Index.L0ex_k`), `.olean` | 138 | 138 | 0 |

The 177 stored trees of agent h1 were read from the release assets after their digests were checked; they were not regenerated in this run.

The one different file is `TreeFacts.C_8_10_13_17_g0`. The earlier build compiled it under another module name, and Lean derives the base address of a compiled file from that name. The 34,575 bytes that differ are the 11,525 addresses stored in the file. The same source compiled on the node under the earlier name gave the recorded digest.

## The last stage on the PC

The rules of this stage, `PC_STAGE_RULES.md`, were written before either of the two files was compiled in it. The 137 project modules were built in a fresh clone at the tag. The 14,149 fact modules and 138 index pieces were files that the PC held from the earlier build. Each was used only because its SHA-256 equals the one that the run recorded on the node, so the files are the same, although they were not copied from the node. For `TreeFacts.C_8_10_13_17_g0` the PC's file was converted with `pc/relocate.py`, which moves the stored addresses, and the result has the SHA-256 of the node's file.

Two things were not compared. Mathlib on the PC is at the revisions of `lean/lake-manifest.json`, but its compiled files were not compared with those on the node. The project modules of the two machines were not compared either. Against the PC build of November, the sources of all 137 project modules are equal, 49 of the compiled files are equal and 88 differ; those that differ hold the path of the build folder or the package name (`pc/project_module_comparison.txt`).

## What the build does and does not show

The build shows that the exclusion certificates, the trees of f1 and f2 and all compiled facts of the exact value can be produced again with the recorded digests, from the public repository, the stored trees of h1 in the release assets and the build steps of `docs/LEAN_FACTS.md` (addendum of 12 December 2026). It does not test whether the programs are right, since it runs the same programs. The facts are proved by `native_decide`, so the result trusts the Lean compiler and the compiled checkers in addition to the kernel. The build was made by the project itself, and the receipt is the project's own account.

## Files

- `receipt.json`: the receipt, with commits, digests, toolchains, counts and the axioms.
- `RUN_RULES.md`: the rules of the run, written before its first step, with the dated change of machine at the end.
- `PC_STAGE_RULES.md`: the rules of the last stage.
- `MAP_COUNT_NOTE.md`: the limit on memory mappings, with the measured counts and the system calls.
- `cluster/attempts.tsv.gz`: every attempt on the node, 14,729 lines with command, exit code, times, memory and digests; the node is given by a hash. `cluster/tally.json` counts them, and `cluster/scripts/` holds the scripts, with the node and the home folder replaced by placeholders.
- `pc/`: the script, the attempts, the digests of all inputs, the log of the project build and `final_s26.log.gz`, the complete output of `Final/S26.lean`.
