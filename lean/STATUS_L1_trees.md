# The tree part and the final file (agent L1): status

Written on 26 November 2026 at 15:02 (PC clock); it replaces the status of 14:42. Project: `<local path>`.

## Question and answer

The question is whether the two results on 26 unit squares are stated in Lean with exactly the hypotheses that the missing facts leave. They are: `Final\S26.lean` compiles (15:00, 12 s) with `theorem packs_26_iff` and `theorem s26 : sInf {L | Packs 26 L} = U` under three hypotheses, one for each list of classes without a compiled fact. `#print axioms s26` shows `propext`, `Classical.choice`, `Quot.sound` and one `native_decide` axiom for each of the 900 exclusion facts in the index.

## Setup

The 13,755 classes of the board of side 28107/5000 are the entries of `orbitReps`. The exclusion facts are agent L3's (`<local path>`, index `Sq26.Facts.L0ex`), the tree facts will be agent L5's (cluster, shared walk), and the two classes (5,13,14,22) and (7,15,16,19) are open. `LEAN_README.md` describes the files; `lean_shared\FinalInterface.md` (section of 15:00) holds the agreed fact format and the hashes of the sources to freeze.

## Findings

**The final file carries exactly what remains.** At 14:58 the hypotheses are: a run of the certificate checker for the 12,804 exclusion classes without a compiled fact (`hex`), a run of the class checker for the 49 tree classes without a compiled class module (`htree`), and the class statement for the two open classes (`hopen`). The proof splits on membership in the lists (`packs_26_iff_of_facts`, `Sq26Lean\Class2\Assemble.lean`), so the file compiles for any state of the production. `tools\sync_l0_index.sh`, `tools\gen_s26.py` and `tools\mk_ext.sh` refresh it; `gen_s26.py --complete` writes the form without `hex` once the index holds every exclusion class.

**The shared walk of agent L5 is in the project and the class fact uses it.** `SqCheck\TreeShare.lean` and `TreeShareSound.lean` are copied unchanged. `tools\gen_class_facts.py` writes L5's group modules, byte for byte, and one class module per class (`TreeClass\C_a_b_c_d.lean`: class data, shape fact, class fact, all without Mathlib; lemmas in `SqCheck\ClassFacts.lean`). A class costs one `native_decide` per group of trees, one per exclusion tree, and one for the shape test.

**The assembly is tested with `sorry` in place of `native_decide`.** For class (7,10,13,17) the group module and the class module elaborate (2 s and 1 s), and the final file accepts the class module as a done class (48 tree classes remaining in that test). The test build products are deleted.

**The index of L3 compiles against this project.** Nine chunks of 100 facts take 11 s each and the index 10 s.

**Runs on this PC are stopped.** The twelve running tree walks, their queue and the nine fact compiles were stopped at 14:43, each by its own process id (`trees\logs\stopped.log`).

## Limits

No tree fact and no class module is compiled. The three new sources (`TreeShare.lean`, `TreeShareSound.lean`, `ClassFacts.lean`) are proposed for the freeze; L5 has confirmed only the earlier group. The form of `gen_s26.py --complete` is the instance of a proved theorem (`packs_26_iff_of_complete`); it typechecks with its cover test left as `sorry` (test file, deleted), and the cover test itself can be evaluated only when the index is complete. The from-scratch build (49 minutes, 54 stages) covers the sources of 13:07, not the files added since.

## Next steps

1. L5: use `gen_class_facts.py` on the cluster and deliver `TreeFacts\*.olean` and `TreeClass\*.olean` to `<local path>`.
2. Refresh `Final\S26.lean` as facts arrive (three commands in `LEAN_README.md`).
3. Repeat the from-scratch build with the present sources.
