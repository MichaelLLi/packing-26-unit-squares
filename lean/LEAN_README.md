# The Lean project for 26 unit squares: what is proved and what remains

Integration by agent L1, 26 November 2026, 13:05 (PC clock); the tree part was added at 13:34 and brought to trees with their own headers at 14:24; the final file `Final\S26.lean` was added at 14:53. Project: `<local path>` (Lean 4.36.0, Mathlib v4.36.0). The final theorems are in `Sq26Lean\Final.lean`, `Sq26Lean\Class\Final.lean` and `Sq26Lean\Class2\Final.lean`; `Sq26Lean\Main.lean` states them and prints their axioms.

## Question and answer

The question is what the Lean project proves about the smallest square that contains 26 unit squares, and which inputs are still hypotheses. The project proves the full chain from "a checker accepts these certificate files" to the two results. The results themselves hold in Lean under hypotheses that shrink as the facts about the single classes are compiled: `Final\S26.lean` states them with exactly what remains, which at 14:58 on 26 November is a checker run for 12,804 exclusion classes, a checker run for 49 tree classes, and the class statement for two open classes.

## The final theorems

`U = (7 + 3√2)/2`, `Packs n L` means that n unit squares fit in the square `[0, L]²` with disjoint interiors, and `orbitReps` is the list of the 13,755 classes of a board (one for each orbit of the half turn on the sets of four unassigned marks).

| theorem | statement | hypotheses that remain |
|---|---|---|
| `Sq26.packs_26_of_U_le` | `U ≤ L → Packs 26 L` | none |
| `Sq26.sInf_packs_26_le` | `sInf {L \| Packs 26 L} ≤ U` | none |
| `Sq26.not_packs_26_560` | `¬ Packs 26 (28 / 5)` | `hrun : ExternalRun rowBoard560 orbitReps` |
| `Sq26.lt_sInf_packs_26_560` | `28 / 5 < sInf {L \| Packs 26 L}` | the same |
| `packs_26_iff`, `s26` in `Final\S26.lean` (outside Lake) | `∀ L, Packs 26 L ↔ U ≤ L`; `sInf {L \| Packs 26 L} = U` | `hex`, `htree`, `hopen`: what remains of the three lists of classes (see "The final file") |
| `Sq26.packs_26_iff_of_facts`, `Sq26.sInf_packs_26_of_facts` | the same two statements | the general form behind `Final\S26.lean`: facts for two lists, hypotheses for three |
| `Sq26.packs_26_iff_of_runs2` | `∀ L, Packs 26 L ↔ U ≤ L` | `hcover`, `hrun : ExternalRun masterBoard ex`, `htrees : ExternalTreeRun2 masterBoard pc` |
| `Sq26.sInf_packs_26_of_runs2` | `sInf {L \| Packs 26 L} = U` | the same |
| `Sq26.packs_26_iff_of_runs`, `Sq26.sInf_packs_26_of_runs` | the same two statements | the form of 13:33: `htrees : ExternalTreeRun masterBoard pc` (one header per class) |
| `Sq26.packs_26_iff`, `Sq26.sInf_packs_26` | the same two statements | `hcover`, `hrun`, and the eight statements of every class of `pc` as a mathematical hypothesis (the form of 13:05, kept) |

**`ExternalRun b cls`.** For every class `q` of the list there is a certificate `cert` with `SqCheck.classOK b q cert = true`: the header of the certificate is the board `b`, no mark of its ASSIGNED list is one of the four unassigned marks of `q`, and the cached checker `SqCheck.checkCertFast` accepts it. Two things discharge it. Form (i): one module per class with `classOKStr b q (include_str "file") = true := by native_decide`; each fact adds one axiom of the form `…native_decide.ax…`, that is, trust in the Lean compiler for that evaluation. Form (ii): a run of the compiled program `sqclass` on the certificate files, taken as the hypothesis; this is not checked by Lean.

**Plugging in facts of form (i).** The generators of agent L3 are in `tools\`. `python tools\gen_fact.py class BOARD a b c d CERT` writes the fact module `Classes_<BOARD>\C_a_b_c_d.lean` (the three libraries `Classes_rows560`, `Classes_master`, `Classes_rows565` are declared in `lakefile.toml`). `python tools\gen_agg.py BOARD TASKFILE NAME` writes the index modules `Sq26Lean\Facts\<NAME>*.lean` with `Facts.<NAME>.all` and `Facts.<NAME>.excluded : ∀ q ∈ all, ClassExcluded …`. The result then follows in one line from agent L2's theorems, for example `not_packs_26_560_of_list Facts.<NAME>.all (by decide +kernel) Facts.<NAME>.excluded : ¬ Packs 26 (28 / 5)`. The agreement with L3 is in `lean_shared\FinalInterface.md`. `Classes_rows565\C_1_8_15_26.lean` with `Sq26Lean\Facts\Demo565.lean` is one real fact, for a class of the board 1113/200 (certificate of 82,289 steps, 3.4 MB). In this project `lake build Sq26Lean.Facts.Demo565` compiled the fact in 123 seconds, and `#print axioms Sq26.Facts.Demo565.excluded` shows the three standard axioms and `SqCheck.Classes_rows565.C_1_8_15_26._native.native_decide.ax_1_1`. Facts compiled on the cluster cannot go through Lake; agent L3 compiles the index modules with `lean` directly (reply of L3 in `lean_shared\FinalInterface.md`).

**`hcover : coverOK (ex ++ pc) = true`.** The two lists together contain a representative of every class. For concrete lists it is proved by `decide +kernel`, as `coverOK_orbitReps` is for `orbitReps`.

**`ExternalTreeRun2 b pc`.** For every class `q` of the list there are class data `D : ClassData` with `classTreesOK2 b q D = true` or `classTreesFastOK b q D = true` (`SqCheck\ClassTrees.lean`, no Mathlib). The class data are a list of patterns and a list of exclusion trees. A pattern has a pattern symmetry, the marks of its fifteen roles, and eight lists of statement trees (four corners, two groups). Every tree is a whole tree certificate with its own header: its own angle grid, TILES list and restriction lines `RBINS`, `RHALF`. The checker is the conjunction of two tests.

- `classRunOK2 D` or `classRunFastOK D`: the tree checker accepts every statement tree for its statement and every exclusion tree with no containment leaf allowed. `treeCheck` and `exclCheck` use the reference step function; `treeCheckFast` and `exclCheckFast` (`SqCheck\TreeFast.lean`) use the cached step function of the exclusion checker, and `treeCheckFast_imp`, `exclCheckFast_imp` (`Sq26Lean\Checker\TreeFastSound.lean`) show that they accept only what the reference functions accept.
- `classShapeOK2 b q D`: every header is the board `b` and avoids the four unassigned marks of `q`; the fifteen role marks are distinct and are tiles of every tree of the pattern; and the cover test `coverOK2` passes.

**The cover test.** It compares directions, so the trees of a class may use different grids. For every restricted mark, the end directions of all bin ranges `RBINS` of all trees (integer vectors of the grids), with `(1, 0)` and `(0, 1)`, are sorted by angle; two neighbours form a cell. A signature assigns one cell to every restricted mark and one side to every half-plane `RHALF`. A tree admits a signature when, for each of its restricted tiles, the cell of the mark of the tile lies in one of its bin ranges (two comparisons of integer cross products), and each of its half-plane lines is the chosen side. The test passes when every signature is admitted by an exclusion tree, or by one tree in each of the eight lists of one and the same pattern. The cells and half-planes are computed from the restriction lines in the headers of the trees themselves (`mkCells`, `mkAtoms`), not read from a separate cover file. The number of signatures is the product of the numbers of cells: 9 for class (10,13,14,16), where the count in bins is 72,900.

**Why this suffices** (`Sq26Lean\Class2\`, all without `sorry`, three standard axioms). The angles of a family are reduced to [0, π/2), so the direction of every square has non-negative coordinates and lies in a cell of its mark, and every centre lies on one side of every half-plane (`coverOK2_spec`). A tree that admits this signature has its restriction lines satisfied by the family, seen through the header of that tree: a direction between the two ends of a bin range lies in one bin of the range (`viewAdmit_sound`). If the tree is an exclusion tree, no such family exists (`exclCheck_sound_tileFam`). Otherwise one pattern has, for each of the eight statements, an accepted tree whose restriction lines the family satisfies; `treeCheck_sound_tileFam` gives the eight statements for this family, `conv1`, `conv2W`, `conv2E` bring them from tile numbers to roles, and the Core Lemma gives side at least `U` (`FamEight.side_ge`). The class-level conclusion is `SideGE L0 mk ρ A`: every family of the class has side at least `U` in every container. `classTreesOK2_sound` and `classTreesFastOK_sound` state this for the checker, classes excluded by certificates satisfy `SideGE` vacuously (`SideGE.of_classExcluded`), and `packs_26_iff_of_sideGE_list` repeats agent L2's assembly for `SideGE`.

**The earlier form.** `Sq26.packs_26_iff_of_runs` with `ExternalTreeRun` (`Sq26Lean\Class\`) is the form of 13:33: one header for all trees of a class and a cover test that enumerates bin numbers. It is proved and kept; the form above replaces it for production.

**Facts for trees.** The tree facts are produced on the cluster by agent L5 with a shared walk: the trees of a class that have the same header and restriction lines share their first cuts (452,031 of 452,032 to 552,438 steps for class (7,10,13,17)), and `treesCheckFast tc0 items` (`SqCheck\TreeShare.lean`, agent L5) walks the common cuts once; `treesCheckFast_imp` gives `treeCheckFast` for every tree. `tools\gen_class_facts.py DESC OUTDIR` writes, from a class description, the group modules `TreeFacts\C_a_b_c_d_g<j>.lean` (one `native_decide` per group; these are byte for byte the modules of L5's `gen_shared_fact.py`), the exclusion modules `TreeFacts\C_a_b_c_d_x<e>.lean`, and the class module `TreeClass\C_a_b_c_d.lean`, which defines the class data `D`, proves `shape : classShapeOK2 masterBoard (a, b, c, d) D = true` by `native_decide`, and assembles `all : classTreesFastOK masterBoard (a, b, c, d) D = true` with the lemmas of `SqCheck\ClassFacts.lean`. None of these modules imports Mathlib. The compiled modules are expected in `<local path>` and `<local path>`. The agreed format and the hashes of the frozen sources are in `lean_shared\FinalInterface.md`.

**The final file.** `Final\S26.lean` states the two results from the facts that exist. It is written by `tools\gen_s26.py` and lies outside the Lake build, because it imports fact modules compiled elsewhere.

```
theorem packs_26_iff (hex : ExternalRun masterBoard S26.exRemaining)
    (htree : ExternalTreeRun2 masterBoard S26.treeRemaining)
    (hopen : ∀ q ∈ S26.openClasses, MasterSideGE q) : ∀ L : ℝ, Packs 26 L ↔ U ≤ L
theorem s26 (hex) (htree) (hopen) : sInf {L : ℝ | Packs 26 L} = U
```

The 13,755 classes are the entries of `orbitReps`, and each hypothesis is what remains for one list of classes. `S26.exRemaining` is the list of the classes that are neither in the index of compiled exclusion facts (`Sq26.Facts.L0ex.all`, agent L3) nor a tree class nor an open class; `hex` says that each has a certificate accepted by the class checker. `S26.treeRemaining` lists the tree classes without a compiled class module; `htree` says that each has class data accepted by the class checker for trees. `S26.openClasses` lists the classes that are not closed; `hopen` is the class statement itself (`MasterSideGE q`: every family of the class has side at least `U`), a mathematical hypothesis. The proof splits on membership in the lists (`packs_26_iff_of_facts`, `Sq26Lean\Class2\Assemble.lean`), so no list has to be complete. A hypothesis is absent when its list is empty, and `gen_s26.py --complete` replaces `hex` by the cover test of the lists in the kernel once every exclusion class has its fact.

At 14:58 on 26 November the file compiles in 13 s with 900 exclusion facts in the index: `S26.exRemaining` has 12,804 classes, `S26.treeRemaining` 49, and `S26.openClasses` is `[(5,13,14,22), (7,15,16,19)]`. `#print axioms s26` shows `propext`, `Classical.choice`, `Quot.sound` and the 900 axioms `Classes_master.C_a_b_c_d._native.native_decide.ax_1_1`, one per fact.

To refresh it, in `<local path>`:

```
bash tools/sync_l0_index.sh          # copy agent L3's index to L0Index\ and compile the new chunks here
python tools/gen_s26.py              # write Final\S26.lean from the lists as they are now
bash tools/mk_ext.sh Final/S26.lean  # compile it with lean directly; the .olean goes to tfacts\Final\
```

**State of the two test classes** (26 November, 15:00). The shape test of class (7,10,13,17) returns `true` in the compiled program `sqclasstree` (eight trees, one signature; parsing 15.2 s, test 5.4 s) and as a `native_decide` fact in an earlier module layout (1,012 s under full load). Agent L5 ran the eight trees of this class through `treeCheckFast` on the cluster, compiled, in 1,007 to 1,138 s each, all accepted. For class (10,13,14,16) eight of the 17 certificates are on this PC; with stand-ins that carry only the header and the restriction lines of the nine others, the nine signatures of the cover test are admitted. With `sorry` in place of `native_decide`, the group module and the class module of class (7,10,13,17) elaborate and `Final\S26.lean` accepts the class module; this was a test of the assembly and its build products are deleted. The tree walks and fact compiles that I had started on this PC were stopped at 14:43 on the coordinator's instruction; no tree fact was compiled here.

**Limits of the tree part.** No class fact for trees exists yet. The agreement of the SHA-256 of the certificate files with the records of agents e2 and h1 is checked outside Lean. The parser `SqTreeCli.lean` is not verified and need not be, as for certificates. I have not run a class with half-plane restrictions or with two grids on real data; the cover test for these is proved, and tested on synthetic lines (`trees\nd\TwoGrids.lean`).

## What is proved without hypotheses

| piece | file | author |
|---|---|---|
| Core Lemma `core_lemma` | `Sq26Lean\CoreLemma\` | L1 |
| known packing `packs_26_U` | `Sq26Lean\Known\Packs26.lean` | L4 |
| core property `cp_rows_560`, `cp_master_L0` (40 kernel computations) | `Sq26Lean\CP\` | L1 |
| case split, class theorem, concentric boards, cover of the classes, attainment of the minimum | `Sq26Lean\Framework\` | L2 |
| soundness of the two certificate checkers, `checkCert_sound`, `checkCertFast_sound` | `Sq26Lean\Checker\` | L1 with helpers |
| from an accepted certificate to `ClassExcluded` on the three boards | `Sq26Lean\Rules\`, `SqCheck\Boards.lean` | L3 |
| leaf checker (`rleafCheck1_sound` and two more) | `Sq26Lean\Leaf\` | L5 |
| tree checker with containment leaves, from `TreeNeeds`; `TreeNeeds` itself; the two joined | `Sq26Lean\Tree\Sound.lean`; `Sq26Lean\Checker\TreeInst.lean`; `Sq26Lean\Tree\Inst.lean` | L5; L1; L1 |

The checkers themselves (`SqCheck\Core.lean`, `Ref.lean`, `Fast.lean`, helper L3b) import nothing and are the programs that the proofs are about; `SqCli.lean` and `SqClass.lean` are the parser and the per-class test on the text of a file.

## Trusted base

For the theorems as stated, with their hypotheses: the Lean kernel and the three standard axioms `propext`, `Classical.choice`, `Quot.sound`. `Main.lean` prints exactly these for the final theorems of the Lake build, for the inputs and for the theorems of the tree part. `Final\S26.lean` adds one `native_decide` axiom per fact it imports. No file imported by `Main.lean` uses `sorry` or `native_decide`. For a theorem without the hypothesis `hrun`, obtained with facts of form (i), the trusted base grows by the Lean compiler and one axiom per class. The statements also rest on the definitions being the intended ones: `Sq26Lean\Defs.lean` (the definitions `unitSquare`, `openSquare`, `board`, `IsPacking`, `Packs`, `U`), and for the hypotheses the checker sources and `SqCheck\Boards.lean`.

## Build

**From scratch.** The recipe is `bash tools/build_from_scratch.sh N` in a copy of the project that holds the sources and `.lake\packages` (Mathlib and its dependencies, built), where `N` is the number of threads. The script builds the targets in sequence with `LEAN_NUM_THREADS=N`: the checker programs (`SqCheck SqCli SqClass`), `Sq26Lean.Defs Sq26Lean.Framework`, the Core Lemma, the 40 core-property files one at a time, the known packing, the cover check, the framework, the checker soundness, the rules, the final theorems, the leaf and tree checker, `Sq26Lean.Main`, and then `lake build`. Each stage writes its exit code and its seconds to `build_from_scratch.log`. Measured on 26 November in the fresh copy `<local path>` with `N = 2`, at priority BelowNormal, while other agents used the PC: 49 minutes (13:07:51 to 13:56:54), 54 stages, all with exit code 0. The 40 core-property files took 26 to 58 seconds each and at most about 5 GB of memory one at a time; the longest single stage was the cover check of agent L2 (199 s), then the checker soundness (175 s). That copy has the sources of 13:07; the files added since (`Class\`, `Class2\`, the tree checker without Mathlib, `SqCheck\TreeFast.lean`, `ClassTrees.lean`, `TreeShare*.lean`, `ClassFacts.lean`) are not in it. In `lean_final`, `lake build` completed with them at 14:58 (18,526 jobs); I have not repeated the build from scratch with them.

**Without the script.** `lake build` builds the library `Sq26Lean`, whose root file imports `Sq26Lean.Main`, the framework, the checker soundness, the leaf checker, the tree checker and the class theorems. The core-property files import one another in four chains, so plain `lake build` runs at most four of them at once, about 20 GB in total.

**Outside Lake.** The fact modules and the files that import them are compiled with `lean` directly (`tools\mk_ext.sh`, `tools\sync_l0_index.sh`): `L0Index\` (the index of the exclusion facts), `TreeClass\` (class modules for trees) and `Final\S26.lean`. Their `.olean` files go to `tfacts\`, and for class modules to `<local path>`.

Not built by default: `Sq26Lean\Leaf\Data\` (the leaf facts of agent L5, one kernel computation per tree), `Sq26Lean\Facts\Demo565.lean` and `Sq26Lean\Rules\Demo565.lean` (each one `native_decide` on the same 3.4 MB certificate), `Sq26Lean\Rules\AxiomsCheck.lean`, `Sq26Lean\Checker\Axioms.lean`, `Sq26Lean\CP\Axioms.lean` and `Controls.lean`. Build them by name, for example `lake build Sq26Lean.Facts.Demo565`.

## Where copies differed

The sources come from five copies. Where two copies of a file differed I took the newer one:

- `Sq26Lean\Framework\Cover.lean` and `Framework\Main.lean`: the versions of `lean_L2` (newer than the copies in `lean_L6` and `lean_L5`).
- `Sq26Lean\Framework\ClassTheorem.lean`, `Sq26Lean\CoreLemmaStatement.lean`: the versions of `lean_L2` (the copies in `lean_L5` are older; the old `CoreLemmaStatement.lean` still carried `sorry`).
- `Sq26Lean\Rules\ClassRun.lean`: the version of `lean_L3` of 12:43 (newer than `lean_shared\Rules`).
- `Sq26Lean\Tree\Needs.lean`: the version of `lean_shared\TreeNeeds.lean` of 12:05 without my appended comment; it differs from the copy in `lean_L5` only in the header comment.
- `SqCheck\Core.lean`, `Ref.lean`, `Fast.lean` are byte-identical in `lean_L3b`, `lean_L3`, `lean_L5` (Core, Ref) and `lean_L6`.

## Limits

The parser is not verified and need not be: `classOKStr` only asserts that some certificate passes, and the soundness theorem starts from that certificate. The transcription of the leaf domains and trees into Lean data (agent L5's generators) is not verified in Lean. `Packs n L` concerns the axis-parallel container `[0, L]²`; agent L2's `Framework\Rotated.lean` treats containers in general position.
