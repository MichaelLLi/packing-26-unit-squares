import Sq26Lean.Class2.Final
import Sq26Lean.Framework.CoverCheck

/-!
The final theorems from lists of classes with facts and lists of classes without (agent L1).

The 13,755 classes of the board of side 28107/5000 are the list `orbitReps`.  At any moment of the
production they fall into five lists:

* `exDone`: classes excluded by a certificate whose fact is compiled (the index of agent L3);
* the remaining exclusion classes `exRemaining exDone other`: the classes of `orbitReps` that are
  in none of the other lists;
* `treeDone`: classes closed by lemma trees whose class fact is compiled;
* `treeRem`: classes closed by lemma trees outside Lean whose facts are not compiled yet;
* `openCls`: classes that are not closed.

`packs_26_iff_of_facts` and `sInf_packs_26_of_facts` take the facts of `exDone` and `treeDone` and,
as hypotheses, a checker run for the remaining exclusion classes, a checker run for `treeRem`, and
the class statement `MasterSideGE` for the open classes.  No list has to be complete and no cover
test is evaluated: the case split is made on membership.  When nothing remains,
`packs_26_iff_of_complete` takes the cover test of the lists instead (one kernel computation).
-/

namespace Sq26

open SqCheck Sq26.Tree

/-- The statement of a class on the board of side 28107/5000: every family of the class with the
unassigned marks `q` has side at least `U` in every container. -/
abbrev MasterSideGE (q : Quad) : Prop :=
  SideGE (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ

/-- The classes of `orbitReps` that are neither in `exDone` nor in `other`. -/
def exRemaining (exDone other : List Quad) : List Quad :=
  orbitReps.filter fun q => decide (q ∉ exDone ∧ q ∉ other)

theorem masterSideGE_of_run {cls : List Quad} (h : ExternalRun masterBoard cls) :
    ∀ q ∈ cls, MasterSideGE q := fun q hq =>
  SideGE.of_classExcluded (master_classes checkCertFastSound h q hq)

theorem masterSideGE_of_treeRun {cls : List Quad} (h : ExternalTreeRun2 masterBoard cls) :
    ∀ q ∈ cls, MasterSideGE q := fun q hq => by
  obtain ⟨D, hD⟩ := h q hq
  exact master_sideGE_of_trees2 hD

/-- A class with class data accepted by the cached class checker, in the form of a run. -/
theorem ExternalTreeRun2.of_fast {q : Quad}
    (h : ∃ D : ClassData, classTreesFastOK masterBoard q D = true) :
    ExternalTreeRun2 masterBoard [q] := by
  obtain ⟨D, hD⟩ := h
  exact ExternalTreeRun2.cons (Or.inr hD) (ExternalTreeRun2.nil _)

theorem ExternalTreeRun2.append {b : Board} {pc pc' : List Quad} (h : ExternalTreeRun2 b pc)
    (h' : ExternalTreeRun2 b pc') : ExternalTreeRun2 b (pc ++ pc') := by
  intro q hq
  rcases List.mem_append.1 hq with h1 | h1
  · exact h q h1
  · exact h' q h1

/-- **The determination of the smallest square from the facts that exist and three hypotheses for
what remains.** -/
theorem packs_26_iff_of_facts (exDone treeDone treeRem openCls : List Quad)
    (hexDone : ExternalRun masterBoard exDone)
    (htreeDone : ExternalTreeRun2 masterBoard treeDone)
    (hexRem : ExternalRun masterBoard (exRemaining exDone (treeDone ++ treeRem ++ openCls)))
    (htreeRem : ExternalTreeRun2 masterBoard treeRem)
    (hopen : ∀ q ∈ openCls, MasterSideGE q) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L := by
  refine packs_26_iff_of_sideGE_list orbitReps coverOK_orbitReps ?_
  intro q hq
  by_cases h1 : q ∈ exDone
  · exact masterSideGE_of_run hexDone q h1
  by_cases h2 : q ∈ treeDone ++ treeRem ++ openCls
  · rcases List.mem_append.1 h2 with h2 | h2
    · rcases List.mem_append.1 h2 with h2 | h2
      · exact masterSideGE_of_treeRun htreeDone q h2
      · exact masterSideGE_of_treeRun htreeRem q h2
    · exact hopen q h2
  · exact masterSideGE_of_run hexRem q (List.mem_filter.2 ⟨hq, decide_eq_true ⟨h1, h2⟩⟩)

/-- The same in the form `s(26) = U = (7 + 3 √2)/2`. -/
theorem sInf_packs_26_of_facts (exDone treeDone treeRem openCls : List Quad)
    (hexDone : ExternalRun masterBoard exDone)
    (htreeDone : ExternalTreeRun2 masterBoard treeDone)
    (hexRem : ExternalRun masterBoard (exRemaining exDone (treeDone ++ treeRem ++ openCls)))
    (htreeRem : ExternalTreeRun2 masterBoard treeRem)
    (hopen : ∀ q ∈ openCls, MasterSideGE q) :
    sInf {L : ℝ | Packs 26 L} = U :=
  sInf_packs_26_of_iff
    (packs_26_iff_of_facts exDone treeDone treeRem openCls hexDone htreeDone hexRem htreeRem hopen)

/-- **The determination of the smallest square when no exclusion class remains**: the lists cover
all classes (one kernel computation), and every class has its fact or its hypothesis. -/
theorem packs_26_iff_of_complete (exDone treeDone treeRem openCls : List Quad)
    (hcover : coverOK (exDone ++ (treeDone ++ (treeRem ++ openCls))) = true)
    (hexDone : ExternalRun masterBoard exDone)
    (htreeDone : ExternalTreeRun2 masterBoard treeDone)
    (htreeRem : ExternalTreeRun2 masterBoard treeRem)
    (hopen : ∀ q ∈ openCls, MasterSideGE q) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L := by
  refine packs_26_iff_of_sideGE_list _ hcover ?_
  intro q hq
  rcases List.mem_append.1 hq with h | h
  · exact masterSideGE_of_run hexDone q h
  rcases List.mem_append.1 h with h | h
  · exact masterSideGE_of_treeRun htreeDone q h
  rcases List.mem_append.1 h with h | h
  · exact masterSideGE_of_treeRun htreeRem q h
  · exact hopen q h

theorem sInf_packs_26_of_complete (exDone treeDone treeRem openCls : List Quad)
    (hcover : coverOK (exDone ++ (treeDone ++ (treeRem ++ openCls))) = true)
    (hexDone : ExternalRun masterBoard exDone)
    (htreeDone : ExternalTreeRun2 masterBoard treeDone)
    (htreeRem : ExternalTreeRun2 masterBoard treeRem)
    (hopen : ∀ q ∈ openCls, MasterSideGE q) :
    sInf {L : ℝ | Packs 26 L} = U :=
  sInf_packs_26_of_iff
    (packs_26_iff_of_complete exDone treeDone treeRem openCls hcover hexDone htreeDone htreeRem
      hopen)

end Sq26
