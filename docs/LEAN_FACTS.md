# How a Lean fact is produced

Written on 26 November 2026 for the release. It describes the compiled Lean facts that discharge the hypotheses of `s26` and `packs_26_iff` (`lean/Final/S26.lean`), and how one of them can be produced again. The compiled facts themselves are not in this repository; their records, generators and job scripts are, in `lean_facts/`, copied by `copy_lean_facts` in `scripts/refresh_from_workspace.py`.

## Question and answer

The question is how a reader of this repository can see, and repeat, how a Lean fact about one case is produced. The answer is that every fact is a Lean module written by a generator from one certificate (or, for the side argument, from the certificates of one case), compiled by `lean` with the checker of the frozen sources, and recorded in a table with the SHA-256 of each certificate and of the compiled file. The tables, the generators, the job scripts and the hashes of the frozen sources are now in `lean_facts/`. The compiled files (about 84 GB for the exclusion facts) are not.

## What is in `lean_facts/`

| path | content | source in the workspace |
|---|---|---|
| `lean_facts/FinalInterface.md` | the interface agreed between the Lean agents L1, L3 and L5, with the hashes of the frozen sources | `lean_shared/FinalInterface.md` |
| `lean_facts/records/exclusion_L3/STATUS.md` | status of the exclusion facts of board 28107/5000 | `l0_facts/STATUS.md` |
| `lean_facts/records/exclusion_L3/facts_master.tsv` | one line per compiled exclusion fact | `l0_facts/facts_master.tsv` |
| `lean_facts/records/exclusion_L3/not_in_ex.txt` | the cases without an exclusion fact task (handed to the tree facts) | `l0_facts/not_in_ex.txt` |
| `lean_facts/records/trees_L5/STATUS.md` | status of the tree facts of the 51 cases of the side argument | `l5_facts/STATUS.md` |
| `lean_facts/records/trees_L5/fact_records.tsv` | one line per compiled tree fact | `l5_facts/fact_records.tsv` |
| `lean_facts/records/trees_L5/tree_facts.tsv`, `trees_used.tsv`, `C_10_12_13_19_trees_of_e2.tsv` | modules with the SHA-256 of each compiled file; which accepted trees each case uses | `l5_facts/` |
| `lean_facts/records/trees_L5/manifest/` | generator output per case: one line per tree with its module, corner, group and certificate SHA-256 | `l5_facts/manifest/` |
| `lean_facts/tools/exclusion_L3/` | generator and job scripts of the exclusion facts | `lean_L3/`, `lean_L3/grid/`, `lean_L3/grid/l3_pilot/` |
| `lean_facts/tools/trees_L5/` | generators and job scripts of the tree facts, and the test of the check in pieces | `lean_L5d/prod/` |

The generators of the final Lean project (`gen_fact.py`, `gen_agg.py`, `gen_class_facts.py`, `gen_s26.py`, `mk_ext.sh`) are also in `lean/tools/`. The tables are rewritten by the running productions every ten minutes, so the copy holds the counts at the time of the refresh (`records/COPIED_AT.txt`). Every copied file passed through the scrub rules of the refresh script: host names, user names and home folders are replaced by `<CLUSTER>`, `<USER>` and `<HOME>`. The job scripts are copied although the refresh script excludes `job*.sh` elsewhere, because they hold the exact commands that produce a fact. Scripts that only copy files from the cluster, submit or balance jobs, or name hosts are not copied.

## What a fact module is

A fact module is a Lean source file that states that a checker, written in Lean and run as native code, returns `true` on a certificate, and proves it by `native_decide`. The certificate text is embedded in the module with `include_str`, so the compiled file (`.olean`) is about as large as the certificate. The soundness of the checker is proved in Lean: from `true` on the certificate the final theorems conclude that the case admits no packing (exclusion facts) or only packings of side at least (7 + 3 sqrt(2))/2 (tree facts). Each fact adds one axiom of the form `..._native.native_decide.ax_1_1` to `#print axioms`, which is how Lean records a proof by `native_decide`.

There are two kinds of fact. An exclusion fact is the module `Classes_master.C_a_b_c_d`, which proves `classOKStr masterBoard (a, b, c, d) <text> = true` and the form without the text, `C_a_b_c_d_ex : ∃ cert : Cert, classOK masterBoard (a, b, c, d) cert = true` (`lean_facts/FinalInterface.md`, sections of 13:05 and 13:22). The index modules `L0Index.L0ex_<k>` use only the second form, so that they do not copy the certificate text. A tree fact is a set of modules per case: one group module `TreeFacts.C_a_b_c_d_g<j>` per group of statement trees with a common header, which proves `treesCheckFast tc0 items = true` by `native_decide`, and the case module `TreeClass.C_a_b_c_d`, which proves the cover test `classShapeOK2` by `native_decide` and assembles `classTreesFastOK masterBoard (a, b, c, d) D = true` (sections of 14:30, 15:00 and 15:12).

## How one exclusion fact is produced

The job script is `lean_facts/tools/exclusion_L3/job_prod_v4.sh`. One line of its task file reads `BATCH BOARD CFG LIST IDX a b c d SHA256 STEPS LEVEL`, and for each line the script does four things.

1. It regenerates the certificate. For a case of the c1 sweep the list is a job list of the independent re-check and the command is `python3 regen.py <e1 folder> <CFG> <LIST> <IDX> <cert>`, which runs the engine at the level that the list entry records and joins the proof tree to the exact header (`regen.py`, after `independent_check/e1_run.py`). For a case of agents c4 or c5 the list is a manifest row and the command is `python3 regen_manifest.py <MANIFEST.csv> <CFG> <class_id> <cert>` (after `exclusion_L0/c5/recheck_example.py`). The configuration is `cfg_n26master_56214_10000.json` (side 56214/10000 = 28107/5000).
2. It compares the SHA-256 of the regenerated file with the recorded one, and stops the case with `status=SHA_MISMATCH` if they differ.
3. It writes the module: `python3 gen_fact.py class master a b c d <cert> <WORKDIR>/src`.
4. It compiles the module in `<WORKDIR>/src` with Lean 4.36.0 and the build of the frozen sources, with the checker loaded as native code: `lean -j 1 -s 1048576 --plugin=$PC/libl3facts_SqCheck.so --plugin=$PC/libl3facts_SqCli.so --plugin=$PC/libl3facts_SqClass.so -o <olean> -i <ilean> Classes_master/C_a_b_c_d.lean`, with `LEAN_PATH=$PC/lean`. Without the three plugins the same fact is evaluated by the interpreter, much more slowly. The fact is accepted when `lean` exits with 0, writes the `.olean` and prints nothing; the result line then has `status=OK fmt=2` with the SHA-256 of the certificate and of the `.olean`.

`build_index.py` collects verified facts into index chunks of 100, and `lean/tools/sync_l0_index.sh` and `gen_s26.py` bring them into `lean/Final/S26.lean`. `facts_master.tsv` has seven columns without a header: the case, the SHA-256 of the certificate, the SHA-256 of the `.olean`, the number of steps, the number of bins of the grid, the seconds of `lean`, and the mode (`pc` for native code). These columns are those that `sync_facts.py` of agent L3 writes (its docstring); the script itself is not copied because it only fetches files from the cluster.

## How one tree fact is produced

For a case with eight statement trees in one group, the job script is `lean_facts/tools/trees_L5/job_class.sh`, and it does five things.

1. It regenerates the trees with f1's engine through `gen_f1.py` of the independent checker: `python3 gen_f1.py <F1DIR> <SPEC> <rec.jsonl> <arguments> --chk <dir> --work <certs> --keep` (`independent_check/gen_f1.py`).
2. It writes the case description with `python3 mk_desc.py <SPEC> <certs> desc.txt` (lines `CLASS`, `PATTERN`, `TREE k g 1 10000 <file>`; margin 1/10000) and the modules with `python3 gen_class_facts.py desc.txt <src>`.
3. It compares the SHA-256 of every certificate with the table of the independent re-check (`python3 check_hashes.py gen.out <HASHFILE>`, the table being `recheck/trees_e1check2.csv` in this repository); a difference stops the case.
4. It compiles every group module: `LEAN_PATH=$L/lean lean -j 1 -s 1048576 --plugin=$L/libl5tree_SqCheck.so --plugin=$L/libl5tree_SqTreeCli.so --plugin=$L/libl5tree_SqClassTree.so -o <olean> -i <ilean> TreeFacts/<module>.lean`.
5. It compiles the case module with the folder of the group `.olean` files added to `LEAN_PATH`: the same command on `TreeClass/C_a_b_c_d.lean`.

A case with several groups, or with trees that exist only as stored files of agent h1, runs in stages: `job_regen.sh` (one tree per task), `job_gen.sh` (the shape test on the headers alone, then the modules), `job_mod.sh` (one group module per task) and `job_classmod.sh` (the case module and delivery). The variant `_s` writes one module per tree for five cases with long groups (`gen_class_facts_split.py` with `GEN_SPLIT=n`), and the variant `_t` checks single long trees in pieces (next section). Each fact appends a line to `fact_records.tsv` with the case, the module, its certificates with corner, group, file name and SHA-256, the SHA-256 and size of the `.olean`, the job, wall and processor seconds, peak memory, the first 16 digits of the SHA-256 of the 14 frozen sources as they were on the cluster, and those of the generator.

## The frozen sources and their hashes

The Lean checker that the facts run must not change while facts are compiled, because a fact is valid only for the sources it was compiled with. The following hashes are the first 16 hexadecimal digits of the SHA-256, as `lean_facts/FinalInterface.md` gives them (sections of 13:05, 15:00 and 15:12 for the first sixteen, 17:45 for the last two).

| file | SHA-256, first 16 digits | used by |
|---|---|---|
| `SqClass.lean` | f348b6ea31991d49 | exclusion facts |
| `SqCli.lean` | 10c9d18d24b9c2aa | exclusion facts |
| `SqCheck/Core.lean` | f20cd9a6d8057453 | both |
| `SqCheck/Ref.lean` | bebf409bca1a47a9 | both |
| `SqCheck/Fast.lean` | ba6127ad629b2e6a | both |
| `SqCheck/Boards.lean` | d2397b9f9acb8d93 | both |
| `SqCheck/Tree.lean` | bce0fbefa5d1ffca | tree facts |
| `SqCheck/LeafCore.lean` | 040c82b4cf2ee1be | tree facts |
| `SqCheck/TreeCheck.lean` | 2039b92dc04dc23c | tree facts |
| `SqCheck/TreeFast.lean` | 4aabc04042944156 | tree facts |
| `SqCheck/ClassTrees.lean` | 31394b81102fd705 | tree facts |
| `SqCheck/TreeShare.lean` | 9081065da318a422 | tree facts |
| `SqCheck/TreeShareSound.lean` | 0f3bb2f9f4075cd9 | tree facts |
| `SqCheck/ClassFacts.lean` | b3d87697da69859b | tree facts |
| `SqTreeCli.lean` | e0554a8d326c243e | tree facts |
| `SqClassTree.lean` | 431db78241b1851f | tree facts |
| `SqCheck/TreeSplit.lean` | 5a33bab23680a174 | tree facts checked in pieces |
| `SqCheck/TreeSplitSound.lean` | df406f0fcf61f24e | tree facts checked in pieces |

I computed the SHA-256 of the copies in `lean/` of this repository on 26 November at 18:08. The first sixteen files have the hashes of the table, and so do the files in the final Lean project of the workspace. The last two files are in the final Lean project of the workspace with the hashes of the table, but not yet in `lean/` of this repository, because they were added after the last refresh; the next run of `scripts/refresh_from_workspace.py` copies them. The 82 lines of `fact_records.tsv` at the time of the copy all carry the same string of 14 source hashes, equal to the table, and the generator hash 3e445e1091e2a7a4 of `gen_class_facts.py`. The generators have the hashes `gen_fact.py` 730948ab5e525223, `gen_class_facts.py` 3e445e1091e2a7a4, `gen_class_facts_split.py` 4a26c2678e9d4d68 and `split_tree.py` 8b2a7329399e2868 (computed by me on the workspace copies). The copies that the job scripts use, in `lean_L3` and `lean_L5d/prod`, are byte for byte equal to those of the final Lean project's `tools` folder. `gen_class_facts_split.py` and `split_tree.py` are not yet in `lean/tools/` of this repository, for the same reason as the two Lean files above.

## A long tree checked in pieces: `treeSplit_imp`

Some single statement trees are so long that one walk in one process takes 7 to 14 hours. They are checked in pieces of at most 1,000,000 steps, in separate processes, without any change to the certificate. The two records do not give the same number of such trees: `lean_facts/FinalInterface.md` (section of 17:45) names three trees of 4.8 to 5.5 million steps after their root cuts, and `lean_facts/records/trees_L5/STATUS.md` (section "Trees checked in pieces", written later) names five, of 2.7 to 5.5 million steps. The later file adds two modules.

Two files are added for this, both core Lean without `sorry` or `native_decide`. `SqCheck/TreeSplit.lean` defines a cut tree `Skel` (a tree cut at some of its split steps), its step list `Skel.steps`, its pieces `Skel.pieces` (each with its way from the root), and the check of one piece, `pieceCheckFast`. This check builds the context and the initial state from the header and restriction lines exactly as the walk of the whole tree does, replays the root cuts and the cuts on the way of the piece with the step function of the walk, takes the child of each split on the way with the function the walk uses, and walks the subtree of the piece with the leaf test of the statement. `SqCheck/TreeSplitSound.lean` proves

```
theorem Sq26.Tree.treeSplit_imp {tc0 : TCert} {sel : Sel} {sk : Skel}
    (h : ∀ p ∈ sk.pieces, pieceCheckFast tc0 sel p = true) :
    treeCheckFast ⟨tc0.cert, tc0.rhalf, tc0.rbins, tc0.steps ++ sk.steps⟩ sel = true
```

that is, a tree all of whose pieces pass the piece check passes the walk of the whole tree. According to `FinalInterface.md` its axioms are `propext`, `Classical.choice` and `Quot.sound`. The modules are written by `lean_facts/tools/trees_L5/split_tree.py` from the module of one tree: a data module `M_d`, one fact `M_q<k>` per piece (`pieceCheckFast ... = true` by `native_decide`) and the assembly module `M` under the old name, whose theorem `t0` follows from the pieces by `treeSplit_imp`. The case module is unchanged. A test on a tree of 366,619 steps, walked once and in five pieces, gave the same steps, header, restriction lines and statement; its output is `lean_facts/tools/trees_L5/split_test/RESULT.txt`. The job scripts are `job_gen_t.sh`, `job_mod_t.sh` and `job_classmod_t.sh`.

## How to run one fact again from the table alone

For an exclusion fact, take its line of `facts_master.tsv`: the case `C_a_b_c_d` and the certificate digest. Regenerate the certificate by the recipe of the case: for a case of the c1 sweep, the level in `data/cases_28107_5000.csv` with the levels of `exclusion/cfg_n26master_56214_10000.json` and `regen.py`; for a case of c4 or c5, its row of `exclusion_L0/c5/recheck_manifest.csv` with `regen_manifest.py`. Compare the SHA-256 of the file (Unix line endings) with the second column. The replay script `scripts/reproduce_exact_value.py` does the regeneration for one case from `recheck/exact_value_tasks.csv`, but it compares the digest of `data/cases_28107_5000.csv`, which differs from the digest of the fact for 83 cases of agent c4 whose fact embeds the certificate of the c5 manifest row; for those cases use the manifest row. Then run `python3 gen_fact.py class master a b c d <cert> <out>` and, in `<out>`, `lean -j 1 -s 1048576 -o C_a_b_c_d.olean Classes_master/C_a_b_c_d.lean` with `LEAN_PATH` set to a Lean 4.36.0 build of `lean/` (the frozen sources of the table above). The fact holds if `lean` exits with 0 and prints nothing. The SHA-256 of the `.olean` in the third column can be compared only with a build on the same system, because `.olean` files of different builds of `SqClass` are not byte for byte equal (`FinalInterface.md`, reply of agent L3 of 13:05, point 1).

For a tree fact, take the lines of the case in `fact_records.tsv` and the generator output `manifest/C_a_b_c_d.txt`. Obtain each certificate of the line: a file named `c<a>_<b>_<c>_<d>_family_ext_n6_sel<k>_<g>[_<piece>].cert` is regenerated with f1's engine through `gen_f1.py`, and every other file is a stored certificate of agent h1. Compare each SHA-256 with the line. Write the description (`mk_desc.py` for a case in one group; `mk_stage.py` writes the descriptions of the cases with pieces), run `python3 gen_class_facts.py DESC OUT`, and compile the group modules and then the case module with the commands of steps 4 and 5 above. `trees_used.tsv` says which accepted trees of the re-check table each case uses.

## What I could not verify by running

I did not compile any fact, and I did not run any generator, job script or Lean command; this task excluded any Lean build, and the job scripts run on the cluster. The commands above are read from the job scripts, not executed. I did not check that the 3,500 compiled exclusion facts and the 82 tree fact modules recorded at the time of the copy exist, or that their `.olean` hashes are those of the tables; agent L3's and L5's copy scripts state that they compare these hashes, and I did not repeat it. I did not check the axioms of `treeSplit_imp` myself.

What I did run is the following, on the copies in `lean_facts/` at about 18:08 on 26 November. All 3,500 certificate digests of `facts_master.tsv` belong to cases of `data/cases_28107_5000.csv`. For 3,417 of them the digest equals the digest of the case table. The other 83 are cases of agent c4 whose fact embeds the certificate of the manifest row in `exclusion_L0/c5/recheck_manifest.csv` (the digest equals its `expected_sha256`), while the case table gives the digest of c4's producer record. In all 83 cases the independent re-check accepted both certificates: its c4 run with the digest equal to the producer record, and its run on the manifest of c5 with a regenerated file whose digest equals that of the fact. All 328 certificate entries of the 41 group facts in `fact_records.tsv` have a digest that occurs in `recheck/trees_e1check2.csv`.

## Counts at the time of the copy

`lean_facts/records/exclusion_L3/STATUS.md`, written at 18:00, gives 3,495 of 13,704 submitted cases with a compiled exclusion fact; `facts_master.tsv`, copied a few minutes later, has 3,500 lines. The difference comes from the times of writing, since both files are rewritten by the running production. `lean_facts/records/trees_L5/STATUS.md` gives 41 of 51 cases of the side argument with a delivered case module. The productions continue after this refresh.

## Addendum of 11 December 2026

This section answers findings F3 and F4 and questions 4 and 5 of the review of the Squares Project tracker of 2 December 2026 (`docs/RESPONSE_TRACKER_REVIEW_2026-12-02.md`). The sections above keep their text of 26 November.

**The certificate of each fact.** `data/lean_certificates_28107_5000.csv` gives, for each of the 13,704 excluded cases, the SHA-256 of the certificate that its Lean fact was compiled from (the second column of the last line of the case in `lean_facts/records/exclusion_L3/facts_master.tsv`), the source of that certificate, the SHA-256 of the compiled `.olean`, and the digest of the case table `data/cases_28107_5000.csv`. The two certificate digests are equal for 13,612 cases and differ for 92. In 86 of the 92 the case table gives the certificate of agent c4's producer record, and the fact was compiled from the certificate of the row of `exclusion_L0/c5/recheck_manifest.csv` that the column `lean_certificate_source` names. In the other 6, the cases (6,8,13,16), (6,8,13,22), (6,8,13,23), (6,8,14,16), (6,16,17,19) and (6,17,19,22), the case table gives the certificate of the c5 manifest, and the fact was compiled from the certificate of the c1 sweep at the entry of the re-check's job list `mL0_full.json` that the column names. For each of the 92 cases the independent re-check regenerated both certificates with their digests and `e1check` accepted both; the columns `e1check_on_lean_certificate` and `e1check_on_case_table_certificate` name the two records in `records/independent_checker_L0.zip`. Any accepted certificate proves its case, so each of the 92 cases has two accepted certificates, and its Lean fact is about the one that the case table does not list. The paragraph "How to run one fact again from the table alone" above counts 83 such cases, the number at the time of the copy; the complete count is 92.

The digests are a separate table, keyed by case, and not new columns of the case table. The case table is rewritten with fixed columns by `scripts/refresh_from_workspace.py`, and its SHA-256 is recorded in `records/STATE_AT_REFRESH.json`; a new column would change both, while the readers of the case table (`data/recount.py`, `review_astra/recount.py`, `review_astra/hashes.py` and `scripts/reproduce_exact_value.py`) need none.

**The build of the final file.** `lean/verification/` holds the log of the compilation of `Final/S26.lean` on 27 November 2026 with the output of `#print axioms s26`, the axioms of the index of exclusion facts, the log of the index, the build script with placeholders for the machine paths, and `build-receipt.json`, which states how the build was done: the facts were compiled on a Linux cluster and the final file on the owner's Windows PC, importing those compiled facts. On 11 December 2026 I hashed all compiled facts on that PC again: 13,704 of 13,704 exclusion facts and 445 of 445 tree-fact modules have the `.olean` digest of their records.

**A command that rebuilds exclusion facts.** `scripts/rebuild_lean_facts.py` follows the four steps of "How one exclusion fact is produced" without cluster paths, for given cases, the first N cases of `facts_master.tsv`, or all of them. For each case it regenerates the certificate by the recipe of `data/lean_certificates_28107_5000.csv`, compares its digest with `facts_master.tsv` (last line of the case), writes the module with `lean/tools/gen_fact.py`, runs `lean` and compares the SHA-256 of the `.olean` with the record. Its header gives the options; the plugins of the production are optional.

I tested it on 11 December 2026 on the checking PC (Windows 10, Lean 4.36.0, the existing Lake build of `lean/` on that PC, no plugins, so that Lean evaluated the checker in its interpreter, one thread). Two facts were rebuilt completely: `C_8_15_18_20`, the fact of the c1 sweep with the shortest recorded compilation, and `C_6_8_13_23`, one of the 6 cases above whose fact used the certificate of `mL0_full.json`. Both certificates were regenerated with the recorded digest, `lean` exited with 0 and printed nothing, and both `.olean` files had the SHA-256 recorded for the build on the cluster. Lean took 243 and 340 seconds, against 57 and 138 seconds recorded with the plugins. With the option `--certificates-only` the script regenerated four more certificates with their recorded digests: two of the c5 manifest for cases among the 86 above, (0,13,22,26) and (2,12,15,19), one of the c5 manifest that the case table also lists, (1,7,22,27), and one of c4, (1,11,15,27). The `.olean` of the checker module `SqClass` differs between the cluster's build and the Windows build (`lean_facts/FinalInterface.md`, reply of agent L3 of 13:05, point 1), and the records hold five cases with the same certificate and two different `.olean` digests, so the remark above that `.olean` digests compare only within one system remains the safe reading; for the two facts of this test the digests were equal across the two systems. The tracker's reviewer rebuilt two other exclusion facts, also with the recorded digests.

**Sources of the tree facts.** `lean_facts/sources/trees_L5/` holds the 445 modules of the tree facts as they were compiled: 394 modules in `TreeFacts/` (the group modules, and the data, piece and assembly modules of the trees checked in pieces) and 51 case modules in `TreeClass/` (994,140 bytes). A group module includes the texts `../split/<group>_prefix.cert` and `../split/<group>_t<i>.rest`, which `gen_class_facts.py` writes from the certificates of the group; these texts are the certificates cut at their common steps, and they are not stored. A tree fact is rebuilt by the steps of "How one tree fact is produced", with the trees of f1 and f2 regenerated from `endgame/` and `trees_f2/` and the trees of h1 taken from the assets of the release `h1-trees-2026-12-11` (`docs/REPLAY.md`); the modules that the generator writes can then be compared byte for byte with these sources. `scripts/rebuild_lean_facts.py` covers the exclusion facts only.

## Addendum of 12 December 2026

This section answers the question of the Squares Project tracker's re-review of 11 December 2026 (file `reviews/review-2026-12-11-li-1114-response.md` of the repository jlevy/squares) on the commit of the sources, gives the measure of the recorded cost of the facts, and adds three steps that a build of the facts from a fresh clone needs and that the sections above do not give. The three steps are those of a clean build on the cluster from a fresh clone at the tag `h1-trees-2026-12-11` (commit `249c2d9`), on 12 December 2026.

**The commit of the sources.** The facts and `Final/S26.lean` were built from working folders of the project, not from a checkout of this repository. The sources they were built from are those of commit `24beace` (27 November 2026, 09:22:20 -0500) and of every later commit. The seven source digests of `lean/verification/build-receipt.json` hold first at `24beace` and at every later commit, and the digests of `lean/Final/S26.lean` and `lean/L0Index/L0ex.lean` fail at every earlier commit. After `24beace` the folder `lean/` changed only by six files added under `lean/verification/`. The 17 sources that `fact_records.tsv` records for the 445 tree-fact modules, and the six sources of the exclusion facts whose digests `lean_facts/FinalInterface.md` gives (reply of agent L3 of 13:05, point 2), have their recorded digests at `24beace` and at `249c2d9`. `lean/verification/SOURCE_COMMIT.md` gives the four checks and the commands that repeat them. The table of frozen sources above lists 18 files; the records of the tree facts name a nineteenth, `SqCheck/TreeSplitMany.lean` (6f8a966733e14651), which holds `piecesCheckFast_imp` for the bundle modules of the trees checked in pieces.

**The measure of the recorded cost.** `lean/FACTS_STATUS.md` and `lean_facts/records/exclusion_L3/STATUS.md` give 1,470.5 "CPU-hours" for the compiled exclusion facts. The figure is a sum of wall-clock times. `job_prod_v4.sh` times the regeneration of each certificate with `date +%s` (field `gen_s`) and each compilation with `/usr/bin/time -f "%e %M"`, whose `%e` is the elapsed time (field `lean_s`); the column of `lean` seconds of `facts_master.tsv`, last line per case, sums to 1,451.0 hours. I call such a sum hours of summed wall time. The records of the tree facts hold both measures: for the 445 modules, the columns `wall_seconds` and `cpu_seconds` of `fact_records.tsv` sum to 833.8 hours of wall time and 833.4 CPU-hours.

**The shared libraries of the checker.** The facts load the checker as native code from shared libraries (`--plugin`, step 4 of "How one exclusion fact is produced" and step 4 of "How one tree fact is produced"). They are built by Lake with `precompileModules = true` in a project of their own, which `lean/lakefile.toml` is not, and the production's lakefile of that project is not in this repository. The clean build made the two projects from the sources of `lean/`. The project `l3facts` holds `SqCheck/`, `SqCheck.lean`, `SqCli.lean`, `SqClass.lean` and `lean-toolchain`, with the `lakefile.toml`

```
name = "l3facts"
version = "0.1.0"
defaultTargets = ["SqClass"]

[[lean_lib]]
name = "SqCheck"
globs = ["SqCheck.*"]
precompileModules = true

[[lean_lib]]
name = "SqCli"
precompileModules = true

[[lean_lib]]
name = "SqClass"
precompileModules = true
```

and the project `l5tree` is the same with `SqTreeCli.lean` and `SqClassTree.lean` in place of `SqCli.lean` and `SqClass.lean` (`name = "l5tree"`, `defaultTargets = ["SqClassTree"]`, libraries `SqCheck`, `SqTreeCli` and `SqClassTree`). In such a project `lake build SqCheck SqCli SqClass` builds all `.olean` files and the libraries `libl3facts_SqCheck.so` and `libl3facts_SqCli.so`, but not `libl3facts_SqClass.so`, which the facts also load. The facet `:shared` builds all three libraries of each project:

```
lake build SqCheck:shared SqCli:shared SqClass:shared            # in l3facts, for the exclusion facts
lake build SqCheck:shared SqTreeCli:shared SqClassTree:shared    # in l5tree, for the tree facts
```

In the clean build these two commands added `libl3facts_SqClass.so` and `libl5tree_SqClassTree.so` and changed nothing else: the SHA-256 of every `.olean` of both projects and of the four libraries built before were the same before and after. A fact is then compiled with `LEAN_PATH` set to the folder `.lake/build/lib/lean` of the project whose libraries it loads, as the job scripts do (`LEAN_PATH=$PC/lean` in `job_prod_v4.sh`, `LEAN_PATH=$L/lean` in `job_class.sh`, where `$PC` and `$L` are the folders `.lake/build/lib` of the two projects).

**Git for Lake.** Lake 4.36.0 runs git with the option `-C`, which git accepts from version 1.8.5 on. With git 1.8.3, the default git of the cluster's nodes, Lake stops; the clean build put git 2.38.1 first on the `PATH`.

**The modules of the trees checked in pieces.** Eighteen trees are checked in pieces, and their modules are written in two more steps after `gen_class_facts.py` (or `gen_class_facts_split.py`, which writes one module per tree). `lean/tools/split_tree.py SRC MODULE OUT MAXSTEPS` cuts the tree of `MODULE` into pieces of at most `MAXSTEPS` steps and writes the data module, one module per piece and the assembly module. `lean/tools/bundle_tree.py OUT MODULE SMALL BUNDLE KEEP TreeFacts CAP` then groups small pieces into bundle modules, keeps the pieces listed in `KEEP` in their own modules, and writes the assembly module again. These arguments are not recorded with the modules. The clean build read them from the stored modules of `lean_facts/sources/trees_L5/TreeFacts/`: `MAXSTEPS` from the text "pieces of at most M steps" of the data module `MODULE_d`, `KEEP` from the piece modules that the assembly module imports, and `CAP` as the value among 0, 220000, 330000, 250000, 300000 and 200000 for which the bundle modules equal the stored ones. `SMALL` is 300000 and `BUNDLE` 450000 for every tree.

| module of the tree | `MAXSTEPS` | `KEEP` | `CAP` |
|---|---|---|---|
| `C_10_12_13_19_g1` | 250000 | 0,1 | 330000 |
| `C_5_13_14_22_g1`, `_g2`, `_g3`, `_g4` | 180000 | `-` (none) | 220000 |
| `C_5_13_14_22_g5` | 1000000 | 3,5,8,9 | 0 |
| `C_5_13_14_22_g15` | 1000000 | 4,5,17,23,24,25,29,32 | 0 |
| `C_5_13_14_22_g17` | 1000000 | 2,17,18,20,24 | 0 |
| `C_7_14_15_16_g0_p2`, `_g0_p4` | 180000 | `-` (none) | 220000 |
| `C_7_14_15_16_g0_p3` | 1000000 | 0,1,2,3 | 0 |
| `C_7_14_15_16_g0_p5` | 1000000 | 0,1,2,3,6,7,8 | 0 |
| `C_7_15_16_19_g16`, `_g19`, `_g32`, `_g33`, `_g37`, `_g40` | 180000 | `-` (none) | 220000 |

One rule is not visible from the bundle modules. The tree `C_7_14_15_16_g0_p3` has 4 pieces, each in its own module, and no bundle module, but its stored assembly module was written by `bundle_tree.py` (its text names `split_tree.py and bundle_tree.py`). The assembly module that `split_tree.py` writes differs from it; `bundle_tree.py` run after it with every piece in `KEEP` (0,1,2,3, `CAP` 0) gives the stored text. The rule is therefore: if the stored assembly module names `bundle_tree.py`, run `bundle_tree.py` after `split_tree.py`, with all pieces in `KEEP` when the tree has no bundle module. Of the 18 trees, `C_7_14_15_16_g0_p3` is the only one with no bundle module.

With these arguments the generators wrote, in the clean build, all 445 modules of `lean_facts/sources/trees_L5/` byte for byte, from certificates with the recorded SHA-256. This includes the 15 bundle modules for which `fact_records.tsv` records the generator digest ee9d8a798bd0b61e, the earlier version of `bundle_tree.py` without the argument `CAP` (`lean_facts/FinalInterface.md`, line 422); the version of `lean/tools/` (be8ff1b7c771f0b3) writes them unchanged with `CAP` 0.

## Addendum of 14 December 2026

**The second build.** All facts and the final file were built again from a fresh clone at the tag `h1-trees-2026-12-11`; the record, with the digests and the limits of the comparison, is `records/recorded_build_2026-12-12/`. The facts were compiled on one node of the cluster, and the last two files on a Windows PC for the reason of the next paragraph.

**The limit on memory mappings under Linux.** Lean 4.36 maps every file of an imported module into memory. The import closure of `L0Index/L0ex.lean` needs about 69,500 mappings in one process and that of `Final/S26.lean` about 70,000, while Linux allows a process 65,530 by default. With the default, `lean` stops after about ten seconds with `failed to read file '.../Classes_master/C_a_b_c_d.olean'`, although the named file is intact. Before these two files are compiled on Linux, `cat /proc/sys/vm/max_map_count` should print at least 75,000; an administrator sets a larger value with `sysctl -w vm.max_map_count=262144`. The facts and the index pieces compile under the default limit. The measured counts and the system calls are in `records/recorded_build_2026-12-12/MAP_COUNT_NOTE.md`.

**Module names and `.olean` digests.** Lean derives the base address of a compiled file from the name of its module, and the file stores absolute addresses. The same source compiled under another module name therefore gives a file with another SHA-256. This is the case for `TreeFacts.C_8_10_13_17_g0`, whose digest in `tree_facts.tsv` is that of a file compiled under the name `prod.c8_10_13_17_family_ext_n6.gen.TreeFacts.C_8_10_13_17_g0`. Compiled as `TreeFacts.C_8_10_13_17_g0`, it has the SHA-256 `e022d0f7ba333f216129cccabd97cecf1a5d612ab1b38f4ebc2e5b57707d76ce`, and `records/recorded_build_2026-12-12/pc/relocate.py` converts one file into the other.
