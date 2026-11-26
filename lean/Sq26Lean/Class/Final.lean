import Sq26Lean.Class.Sound
import Sq26Lean.Final

/-!
The final theorems for the board of side 28107/5000 with the lemma trees as a run hypothesis
(agent L1).

`ExternalTreeRun b pc`: every class of the list `pc` has class data (patterns with their trees,
exclusion trees, restricted tiles and half-planes) on which the checker `classTreesOK b q` is
`true`: the header is the board, the trees are accepted by the tree checker, and the restriction
lines of the accepted trees pass the cover test.  It is a hypothesis of the same kind as
`ExternalRun`: a Boolean computation on certificate data for each class.
-/

namespace Sq26

open SqCheck CoreLemma Sq26.Tree

/-- The outcome of a run of the class checker for trees on the classes `pc` of the board `b`. -/
def ExternalTreeRun (b : Board) (pc : List Quad) : Prop :=
  ∀ q ∈ pc, ∃ D : ClassTrees, classTreesOK b q D = true

/-- One class of the board of side 28107/5000 closed by lemma trees. -/
theorem master_sideGE_of_trees {q : Quad} {D : ClassTrees}
    (h : classTreesOK masterBoard q D = true) :
    SideGE (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ := by
  have h1 := classTreesOK_sound (b := masterBoard) rfl h
  rwa [masterBoard_marks, masterBoard_L, masterBoard_rho] at h1

/-- **Determination of the smallest square for 26 unit squares, from two runs.**  `ex` is the list
of the classes excluded by certificates and `pc` the list of the classes closed by lemma trees on
the board of side `28107/5000`.  If the two lists cover all classes, every class of `ex` has a
certificate that passes `classOK masterBoard`, and every class of `pc` has class data that pass
`classTreesOK masterBoard`, then 26 unit squares fit in a square of side `L` exactly when
`U ≤ L`. -/
theorem packs_26_iff_of_runs (ex pc : List Quad) (hcover : coverOK (ex ++ pc) = true)
    (hrun : ExternalRun masterBoard ex) (htrees : ExternalTreeRun masterBoard pc) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L := by
  refine packs_26_iff_of_sideGE_list (ex ++ pc) hcover ?_
  intro q hq
  rcases List.mem_append.1 hq with h | h
  · exact SideGE.of_classExcluded (master_classes checkCertFastSound hrun q h)
  · obtain ⟨D, hD⟩ := htrees q h
    exact master_sideGE_of_trees hD

/-- The same in the form `s(26) = U = (7 + 3 √2)/2`. -/
theorem sInf_packs_26_of_runs (ex pc : List Quad) (hcover : coverOK (ex ++ pc) = true)
    (hrun : ExternalRun masterBoard ex) (htrees : ExternalTreeRun masterBoard pc) :
    sInf {L : ℝ | Packs 26 L} = U :=
  sInf_packs_26_of_iff (packs_26_iff_of_runs ex pc hcover hrun htrees)

end Sq26
