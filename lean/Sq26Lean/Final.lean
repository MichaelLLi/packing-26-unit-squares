import Sq26Lean.Rules.Final560
import Sq26Lean.Checker.Main
import Sq26Lean.Framework.Main

/-!
The final theorems of the project (integration, agent L1).

This file joins the pieces of the five project copies:

* the framework of agent L2 (`Framework/`): the case split by unassigned marks, the cover of all
  classes by a list (decided by the kernel), the production theorems for the two boards;
* the Core Lemma, the core property of the two boards and the soundness of the two certificate
  checkers of agent L1 (`CoreLemma/`, `CP/`, `Checker/`);
* the known packing of agent L4 (`Known/Packs26.lean`);
* the step from an accepted certificate to `ClassExcluded` for the concrete boards, by agent L3
  (`Rules/`).

The hypothesis `CheckCertFastSound` of the theorems of agent L3 is discharged with
`Sq26.checkCertFast_sound` in `Rules/Discharge.lean` (`checkCertFastSound`).  What remains as
hypotheses is stated in each theorem:

* `ExternalRun b cls`: for every class of the list there is a certificate on which the test
  `SqCheck.classOK b q` is `true` (the header of the certificate is the board, no assigned mark
  is one of the four unassigned marks of the class, and the cached checker accepts);
* for the board `28107/5000`: a cover condition for the two lists (a kernel computation once the
  lists are concrete) and, for every class closed by lemma trees, a pattern for which the eight
  statements of the trees hold (`EightStatements`, the form of agent L2).
-/

namespace Sq26

open SqCheck CoreLemma

/-! ### The board of side 28/5 -/

/-- **26 unit squares do not fit in a square of side 28/5**, if every one of the 13,755 classes
of `orbitReps` has a certificate that passes `classOK rowBoard560`. -/
theorem not_packs_26_560 (hrun : ExternalRun rowBoard560 orbitReps) : ¬ Packs 26 (28 / 5) :=
  not_packs_26_560_of_run checkCertFastSound hrun

/-- The strict form: the smallest side that admits a packing of 26 unit squares exceeds 28/5. -/
theorem lt_sInf_packs_26_560 (hrun : ExternalRun rowBoard560 orbitReps) :
    28 / 5 < sInf {L : ℝ | Packs 26 L} :=
  lt_sInf_packs_26_560_of_list orbitReps coverOK_orbitReps
    (rows560_classes checkCertFastSound hrun)

/-- The same for any list of classes that passes the cover test (for runs whose list is not
`orbitReps` itself). -/
theorem not_packs_26_560_of_cover (cls : List Quad) (hcover : coverOK cls = true)
    (hrun : ExternalRun rowBoard560 cls) : ¬ Packs 26 (28 / 5) :=
  not_packs_26_560_of_list cls hcover (rows560_classes checkCertFastSound hrun)

/-! ### The board of side 28107/5000 -/

/-- **Determination of the smallest square for 26 unit squares.**  `ex` is the list of the classes
excluded by certificates and `pc` the list of the classes closed by lemma trees on the board of
side `28107/5000`.  If the two lists cover all classes, every class of `ex` has a certificate that
passes `classOK masterBoard`, and every class of `pc` has a pattern for which the eight statements
of the lemma trees hold, then 26 unit squares fit in a square of side `L` exactly when `U ≤ L`. -/
theorem packs_26_iff (ex pc : List Quad) (hcover : coverOK (ex ++ pc) = true)
    (hrun : ExternalRun masterBoard ex)
    (htrees : ∀ q ∈ pc, ∃ (h : BoardSym) (r : Role → Fin 30),
      EightStatements (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ h r) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L :=
  packs_26_iff_of_list_eight ex pc hcover (master_classes checkCertFastSound hrun) htrees

/-- The same in the form `s(26) = U = (7 + 3 √2)/2`. -/
theorem sInf_packs_26 (ex pc : List Quad) (hcover : coverOK (ex ++ pc) = true)
    (hrun : ExternalRun masterBoard ex)
    (htrees : ∀ q ∈ pc, ∃ (h : BoardSym) (r : Role → Fin 30),
      EightStatements (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ h r) :
    sInf {L : ℝ | Packs 26 L} = U :=
  sInf_packs_26_of_list_eight ex pc hcover (master_classes checkCertFastSound hrun) htrees

end Sq26
