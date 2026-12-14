# Rules of the last stage of the recorded build, on a second machine

Written on 14 December 2026 at 02:18 EST (07:18 UTC), before the index `L0Index.L0ex` or `Final/S26.lean` was compiled in this stage. A change after this time is recorded at the end of this file with its time and reason.

## Why there is a second machine

The rules of the run (`RUN_RULES.md`) say that every module is compiled on one compute node of a Linux cluster. On that node the run compiled every module below the index: 13,704 exclusion facts, 394 tree modules, 51 tree class modules and 138 index pieces. The index `L0Index.L0ex` was attempted once there and failed, because the import closure needs about 69,500 memory mappings and the node allows a process 65,530 (`vm.max_map_count`, the Linux default). The limit can be raised only by the administrators of the cluster. The last two files, `L0Index/L0ex.lean` and `Final/S26.lean`, are therefore compiled on a Windows 10 PC, which has no such limit. This is a departure from the one-machine rule, and the receipt states it.

## What is compiled on the PC, and from what

1. The sources are a fresh clone at the tag `h1-trees-2026-12-11` (commit `249c2d997b7611b0a71c18b5749911c8e713a864`), without conversion of line ends.
2. The project modules (`Sq26Lean`, `SqCheck`, `SqClass`, `SqClassTree` and what they import) are built in the clone with `lake build`, with the target list of the cluster run. Mathlib and its packages are a copy of an existing folder on the PC, at the revisions of `lean/lake-manifest.json`; they are not rebuilt.
3. The 14,149 fact modules and the 138 index pieces are not recompiled. A compiled file is used only if its SHA-256 equals the one that the cluster run recorded for the module. The files were already on the PC from the build of November 2026, so they were compared by digest and not copied from the node.
4. One module, `TreeFacts.C_8_10_13_17_g0`, differs between the PC's file and the run's, because the two were compiled under different module names and Lean derives the stored addresses from the name. The PC's file is converted by moving its stored addresses to the base address of the run's file, and is used only if the result has the SHA-256 of the run's file.

## When the two files count as compiled

`L0Index.L0ex` counts when `lean` exits with code 0, prints nothing and writes the `.olean`. `Final/S26.lean` counts when `lean` exits with code 0, writes the `.olean`, and its output holds no error, no warning and no `sorry`. Its output is kept whole and compared with `lean/verification/final_s26.log.gz`. The commands are those of the cluster run: `lean -j 1 -DrelaxedAutoImplicit=false -DmaxSynthPendingDepth=3 -o OUT FILE`, with one thread.

Every attempt is recorded with its command, environment, exit code, output, times, peak memory and digest. A failed attempt is kept and is not retried without a recorded reason.

## Changes after the time above

None so far.
