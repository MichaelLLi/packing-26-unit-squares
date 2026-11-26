import Sq26Lean.Class2.Sound
import Sq26Lean.Class.Final
import SqCheck.ClassFacts

/-!
The final theorems for the board of side 28107/5000 with lemma trees that carry their own headers
(agent L1).

`ExternalTreeRun2 b pc`: every class of the list `pc` has class data `D : ClassData` (patterns
with their trees, exclusion trees; `SqCheck/ClassTrees.lean`) on which the class checker is `true`,
with the reference step function (`classTreesOK2`) or with the cached one (`classTreesFastOK`).
The trees of a class may use different angle grids; the cover test compares integer direction
vectors.  The lemmas that assemble the Boolean of a class from facts on trees are in
`SqCheck/ClassFacts.lean` (core Lean), and `Sq26Lean/Class2/Assemble.lean` puts the classes
together.
-/

namespace Sq26

open SqCheck CoreLemma Sq26.Tree

/-- The outcome of a run of the class checker for trees on the classes `pc` of the board `b`. -/
def ExternalTreeRun2 (b : Board) (pc : List Quad) : Prop :=
  ∀ q ∈ pc, ∃ D : ClassData, classTreesOK2 b q D = true ∨ classTreesFastOK b q D = true

/-- One class of the board of side 28107/5000 closed by lemma trees. -/
theorem master_sideGE_of_trees2 {q : Quad} {D : ClassData}
    (h : classTreesOK2 masterBoard q D = true ∨ classTreesFastOK masterBoard q D = true) :
    SideGE (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ := by
  have h1 : SideGE masterBoard.L.toR (boardMarks masterBoard) masterBoard.rho.toR
      (quadSet q)ᶜ := by
    rcases h with h | h
    · exact classTreesOK2_sound (b := masterBoard) rfl h
    · exact classTreesFastOK_sound (b := masterBoard) rfl h
  rwa [masterBoard_marks, masterBoard_L, masterBoard_rho] at h1

/-- **Determination of the smallest square for 26 unit squares, from two runs.**  `ex` is the list
of the classes excluded by certificates and `pc` the list of the classes closed by lemma trees on
the board of side `28107/5000`.  If the two lists cover all classes, every class of `ex` has a
certificate that passes `classOK masterBoard`, and every class of `pc` has class data that pass
the class checker for trees, then 26 unit squares fit in a square of side `L` exactly when
`U ≤ L`. -/
theorem packs_26_iff_of_runs2 (ex pc : List Quad) (hcover : coverOK (ex ++ pc) = true)
    (hrun : ExternalRun masterBoard ex) (htrees : ExternalTreeRun2 masterBoard pc) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L := by
  refine packs_26_iff_of_sideGE_list (ex ++ pc) hcover ?_
  intro q hq
  rcases List.mem_append.1 hq with h | h
  · exact SideGE.of_classExcluded (master_classes checkCertFastSound hrun q h)
  · obtain ⟨D, hD⟩ := htrees q h
    exact master_sideGE_of_trees2 hD

/-- The same in the form `s(26) = U = (7 + 3 √2)/2`. -/
theorem sInf_packs_26_of_runs2 (ex pc : List Quad) (hcover : coverOK (ex ++ pc) = true)
    (hrun : ExternalRun masterBoard ex) (htrees : ExternalTreeRun2 masterBoard pc) :
    sInf {L : ℝ | Packs 26 L} = U :=
  sInf_packs_26_of_iff (packs_26_iff_of_runs2 ex pc hcover hrun htrees)

theorem ExternalTreeRun2.nil (b : Board) : ExternalTreeRun2 b [] :=
  fun _ h => absurd h List.not_mem_nil

theorem ExternalTreeRun2.cons {b : Board} {q : Quad} {D : ClassData} {pc : List Quad}
    (h : classTreesOK2 b q D = true ∨ classTreesFastOK b q D = true)
    (hs : ExternalTreeRun2 b pc) : ExternalTreeRun2 b (q :: pc) := by
  intro q' hq'
  rcases List.mem_cons.1 hq' with rfl | h'
  · exact ⟨D, h⟩
  · exact hs q' h'

end Sq26
