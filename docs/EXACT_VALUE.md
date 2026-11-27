# How the exact value handles the irrational side

This note explains how a proof that runs on boards with rational sides reaches the irrational value U = (7 + 3 sqrt(2))/2, and how the hypotheses that the final Lean theorem carried at filing were discharged. It is built from `lean/LEAN_README.md`, `lean/Final/S26.lean`, `lean/STATUS_L1_trees.md`, `docs/SPEC.md` (Section 8) and `docs/LEAF_SPEC.md`. Theorem names refer to the files under `lean/`.

## The board above U

The exact value is approached from one board whose side is rational and slightly larger than U. Specifically, the board has side L0 = 28107/5000 = 5.6214, while U = 5.62132... The marks of this board have the mark property `cp_master_L0 : CP (28107/5000) masterMarks (99999/200000)` (`lean/Sq26Lean/CP/Main.lean`), proved by kernel computation without `native_decide` (`lean/Sq26Lean/CP/Main.lean`, comment near line 48). The inequality U <= 28107/5000 is the lemma `U_le_28107_div_5000`, used in `packs_26_iff_of_sideGE_list` (`lean/Sq26Lean/Class/SideGE.lean`).

Every case of this board is closed in one of two ways. Either an exclusion certificate shows that the case contains no packing on the board, or the side argument shows that every packing of the case has side at least U. Neither way compares a rational number with U numerically: the exclusion argument never mentions U, and the side argument ends in an inequality that is proved for real numbers.

## The inequality at U is proved for real numbers

The side argument rests on the lemma on 15 squares (`docs/LEMMA.md`). Its Lean form is `Sq26.core_lemma (L) (c) (dev) (hW : CoreInBoard ..) (hD : CoreDisjoint ..) (hH : CoreHyp ..) : U <= L` in `lean/Sq26Lean/CoreLemma/Main.lean` (line 18). The proof derives `3 * Real.sqrt 2 <= 2 * L - 7` (line 57) and concludes with `unfold U; linarith` (lines 58 and 59), which uses the identity 2U - 7 = 3 sqrt(2). There is no separately named lemma for that identity. Consequently the boundary case, a packing of side exactly U, is handled by an exact statement over the reals and not by a rational approximation.

## Transfer to smaller boards

A case closed on the board of side L0 is closed on every smaller board as well. Specifically, `docs/SPEC.md`, Section 8, shows that a packing in a concentric board of side L <= L0 is a packing in the board of side L0 after translation, with the same unowned marks. The Lean statements of this step are `packs_mono` (`lean/Sq26Lean/Framework/Basic.lean`), `ClassFamily.concentric` and `ClassExcluded.concentric` (`lean/Sq26Lean/Framework/Concentric.lean`, commented as Item 1 of SPEC Section 8), `cp_master_concentric` (`lean/Sq26Lean/CP/Concentric.lean`) and `not_packs_26_concentric` (`lean/Sq26Lean/Framework/Assembly.lean`). The final route of the side argument uses `side_ge_of_sideGE_assigned` (`lean/Sq26Lean/Class/SideGE.lean`), which places a packing of side s <= L0 in the corner of the board of side L0 and uses that `SideGE` holds for every axis-parallel container.

## The chain of theorems

The final statements are assembled in the following order.

- `packs_26_U : Packs 26 U` (`lean/Sq26Lean/Known/Packs26.lean`) gives the known packing, hence s(26) <= U.
- `checkCert_sound` and `checkCertFast_sound` (`lean/Sq26Lean/Checker/Main.lean`) state that acceptance by the Lean exclusion checker implies that the case is excluded; `master_classes` (`lean/Sq26Lean/Rules/ClassCert.lean`) and `masterSideGE_of_run` (`lean/Sq26Lean/Class2/Assemble.lean`) turn this into `MasterSideGE` for the case.
- `treeCheck_sound_tileFam` (`lean/Sq26Lean/Tree/Inst.lean`), `classTreesOK2_sound` and `classTreesFastOK_sound` (`lean/Sq26Lean/Class2/Sound.lean`), `master_sideGE_of_trees2` (`lean/Sq26Lean/Class2/Final.lean`) and `masterSideGE_of_treeRun` (`lean/Sq26Lean/Class2/Assemble.lean`) do the same for the cases of the side argument, through `core_lemma`.
- `packs_26_iff_of_facts` (`lean/Sq26Lean/Class2/Assemble.lean`, line 62) combines the cover of all 13,755 cases (`coverOK_orbitReps`) with the per-case statements, and `sInf_packs_26_of_iff` (`lean/Sq26Lean/Framework/Assembly.lean`) gives the infimum.
- `packs_26_iff : forall L, Packs 26 L <-> U <= L` and `s26 : sInf {L | Packs 26 L} = U` are in `lean/Final/S26.lean` (lines 96 to 106).

## The hypotheses at filing and their discharge

At filing, on 26 November 2026, the final theorems `packs_26_iff` and `s26` carried three hypotheses, each standing for one list of cases without a compiled fact (`lean/Final/S26.lean` at commit `62c2534`).

- `hex : ExternalRun masterBoard S26.exRemaining` stated that every exclusion case without a compiled fact has a certificate accepted by the Lean class checker.
- `htree : ExternalTreeRun2 masterBoard S26.treeRemaining` stated the same for the cases of the side argument without a compiled fact.
- `hopen : forall q in S26.openClasses, MasterSideGE q` was a mathematical statement for the cases (5,13,14,22) and (7,15,16,19), which had been closed outside Lean by exact checkers.

The first two hypotheses were runs of checkers whose soundness is proved, and they disappeared as the facts were compiled. Since 27 November 2026 all 13,704 exclusion facts and all 51 tree facts are compiled, and `lean/Final/S26.lean` is generated with `python tools/gen_s26.py --complete --no-open`. The three lists are empty, and `packs_26_iff` and `s26` have no hypothesis (`STATUS.md`, section "All Lean facts compiled"). The compiled facts use `native_decide`, which trusts the Lean compiler and the compiled code of the checkers in addition to the kernel.
