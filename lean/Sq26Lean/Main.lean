import Sq26Lean.Final
import Sq26Lean.Class.Facts
import Sq26Lean.Class2.Final
import Sq26Lean.Class2.Assemble

/-!
The final theorems of the project and their axioms.

Board 28/5 (lower bound):
  `Sq26.not_packs_26_560 (hrun : ExternalRun rowBoard560 orbitReps) : ¬ Packs 26 (28 / 5)`
  `Sq26.lt_sInf_packs_26_560 (hrun : …) : 28 / 5 < sInf {L | Packs 26 L}`
Board 28107/5000 (determination), with two run hypotheses and no mathematical hypothesis:
  `Sq26.packs_26_iff_of_runs ex pc (hcover : coverOK (ex ++ pc) = true)
      (hrun : ExternalRun masterBoard ex) (htrees : ExternalTreeRun masterBoard pc) :
      ∀ L, Packs 26 L ↔ U ≤ L`
  `Sq26.sInf_packs_26_of_runs ex pc hcover hrun htrees : sInf {L | Packs 26 L} = U`
The same with trees that carry their own headers and grids, and the cached tree checker:
  `Sq26.packs_26_iff_of_runs2 ex pc hcover hrun (htrees : ExternalTreeRun2 masterBoard pc)`
  `Sq26.sInf_packs_26_of_runs2 ex pc hcover hrun htrees`
The same with the tree part as a mathematical hypothesis (eight statements per class):
  `Sq26.packs_26_iff ex pc hcover hrun htrees`, `Sq26.sInf_packs_26 ex pc hcover hrun htrees`
Proved outright:
  `Sq26.packs_26_of_U_le : U ≤ L → Packs 26 L` and `Sq26.sInf_packs_26_le`.

`LEAN_README.md` in the project root says which hypotheses remain and what discharges them.
-/

#check @Sq26.not_packs_26_560
#check @Sq26.lt_sInf_packs_26_560
#check @Sq26.packs_26_iff_of_runs
#check @Sq26.sInf_packs_26_of_runs
#check @Sq26.packs_26_iff_of_runs2
#check @Sq26.sInf_packs_26_of_runs2
#check @Sq26.packs_26_iff
#check @Sq26.sInf_packs_26
#check @Sq26.packs_26_of_U_le
#check @Sq26.sInf_packs_26_le

#print axioms Sq26.not_packs_26_560
#print axioms Sq26.lt_sInf_packs_26_560
#print axioms Sq26.packs_26_iff_of_runs
#print axioms Sq26.sInf_packs_26_of_runs
#print axioms Sq26.packs_26_iff_of_runs2
#print axioms Sq26.sInf_packs_26_of_runs2
#print axioms Sq26.packs_26_iff
#print axioms Sq26.sInf_packs_26
#print axioms Sq26.packs_26_of_U_le
#print axioms Sq26.sInf_packs_26_le

-- the inputs
#print axioms Sq26.core_lemma
#print axioms Sq26.packs_26_U
#print axioms Sq26.cp_rows_560
#print axioms Sq26.cp_master_L0
#print axioms Sq26.checkCert_sound
#print axioms Sq26.checkCertFast_sound
#print axioms Sq26.coverOK_orbitReps
-- the class theorem for lemma trees
#print axioms Sq26.SideGE.of_pieces
#print axioms Sq26.FamEight.side_ge
#print axioms Sq26.Tree.exclCheck_sound_tileFam
#print axioms Sq26.Tree.coverSigOK_spec
#print axioms Sq26.Tree.classTreesOK_sound
#print axioms Sq26.Tree.treeCheck_sound_tileFam
-- the class theorem for trees with their own headers, and the cached tree checker
#print axioms Sq26.Tree.treeCheckFast_imp
#print axioms Sq26.Tree.exclCheckFast_imp
#print axioms Sq26.Tree.coverOK2_spec
#print axioms Sq26.Tree.viewAdmit_sound
#print axioms Sq26.Tree.classTreesOK2_sound
#print axioms Sq26.Tree.classTreesFastOK_sound
-- the assembly from fact lists and the shared walk of several trees
#check @Sq26.sInf_packs_26_of_facts
#check @Sq26.sInf_packs_26_of_complete
#print axioms Sq26.packs_26_iff_of_facts
#print axioms Sq26.sInf_packs_26_of_facts
#print axioms Sq26.sInf_packs_26_of_complete
#print axioms Sq26.Tree.treesCheckFast_imp
#print axioms Sq26.Tree.treesCheckFast_get
