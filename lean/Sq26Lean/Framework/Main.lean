import Sq26Lean.Framework.Production
import Sq26Lean.Framework.CoverCheck

/-!
Summary file of the framework (agent L2): a few corollaries and the axioms of the main theorems.

The production theorems are in `Framework/Production.lean`: `not_packs_26_560_of_list`,
`lt_sInf_packs_26_560_of_list`, `packs_26_iff_of_list`, `packs_26_iff_of_list_eight`,
`sInf_packs_26_of_list_eight`.  Their hypotheses are a cover condition, decided by the kernel
for a concrete list, and facts about the listed classes: `ClassExcluded` (agent L3) and
`EightStatements` (agents L3 and L5).  The inputs that are used as theorems are

* the Core Lemma, `core_lemma` of agent L1 (`Sq26Lean/CoreLemma/`),
* the known packing, `packs_26_U` of agent L4 (`Sq26Lean/Known/Packs26.lean`),
* the core property of the two boards, `cp_rows_560` and `cp_master_L0` of agent L1
  (`Sq26Lean/CP/`).

The `#print axioms` commands at the end record the dependencies.
-/

noncomputable section

namespace Sq26

open CoreLemma

variable {ι : Type*}

/-- The upper bound, proved outright: 26 unit squares fit in every square of side `L ≥ U`. -/
theorem packs_26_of_U_le {L : ℝ} (h : U ≤ L) : Packs 26 L :=
  packs_mono h packs_26_U

/-- `s(26) ≤ U`, proved outright. -/
theorem sInf_packs_26_le : sInf {L : ℝ | Packs 26 L} ≤ U := by
  refine csInf_le ⟨0, ?_⟩ packs_26_U
  rintro L ⟨c, θ, hP⟩
  have h0 := hP.inside 0 (center_mem_unitSquare (c 0) (θ 0))
  exact h0.1.trans h0.2.1

/-- (a) in terms of the smallest side, for an arbitrary board: under the computed facts for the
board `L`, the smallest side that admits a packing of 26 unit squares exceeds `L`. -/
theorem lt_sInf_packs_26_of_computed_facts [Fintype ι] [DecidableEq ι] {L ρ : ℝ} {mk : ι → Pt}
    (hρ : ρ < 1 / 2) (hCP : CP L mk ρ)
    (hclasses : ∀ Un : Finset ι, Un.card = Fintype.card ι - 26 →
      ∃ σ : Equiv.Perm ι, IsMarkSym L mk σ ∧ ClassExcluded L mk ρ (Un.map σ.toEmbedding)ᶜ) :
    L < sInf {L' : ℝ | Packs 26 L'} :=
  lt_sInf_of_not_packs ⟨U, packs_26_U⟩ (not_packs_26_of_computed_facts hρ hCP hclasses)

/-- Lower bound 5.6 from the 13,755 orbit representatives: no cover condition remains, because
it is proved for this list (`coverOK_orbitReps`). -/
theorem not_packs_26_560_of_orbitReps
    (hex : ∀ q ∈ orbitReps, ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ) :
    ¬ Packs 26 (28 / 5) :=
  not_packs_26_560_of_list orbitReps coverOK_orbitReps hex

end Sq26

/-! ### Axioms -/

-- inputs of the other agents
#print axioms Sq26.core_lemma
#print axioms Sq26.packs_26_U
#print axioms Sq26.cp_rows_560
#print axioms Sq26.cp_master_L0
-- basic lemmas
#print axioms Sq26.packs_mono
#print axioms Sq26.openSquare_eq_interior
#print axioms Sq26.IsPacking.translate
#print axioms Sq26.IsPacking.boardSym
#print axioms Sq26.packs_sInf
#print axioms Sq26.packs_of_squareAt
-- the case split, concentric boards, the class theorem, the bridge
#print axioms Sq26.IsPacking.exists_classFamily
#print axioms Sq26.no_packing_of_classes_excluded
#print axioms Sq26.no_packing_concentric
#print axioms Sq26.ClassExcluded.of_reduced
#print axioms Sq26.ClassFamily.side_ge_of_patternClosed
#print axioms Sq26.EightStatements.patternClosed
-- the assembly for an abstract board
#print axioms Sq26.not_packs_26_of_computed_facts
#print axioms Sq26.not_packs_26_concentric
#print axioms Sq26.packs_26_iff_of_computed_facts
#print axioms Sq26.lt_sInf_packs_26_of_computed_facts
-- the concrete boards and the cover condition
#print axioms Sq26.rowMarks_isMarkSym
#print axioms Sq26.masterMarks_isMarkSym
#print axioms Sq26.coverOK_sound
#print axioms Sq26.allQuads_length
#print axioms Sq26.orbitReps_length
#print axioms Sq26.coverOK_orbitReps
-- the production theorems
#print axioms Sq26.packs_26_of_U_le
#print axioms Sq26.sInf_packs_26_le
#print axioms Sq26.not_packs_26_560_of_list
#print axioms Sq26.not_packs_26_560_of_orbitReps
#print axioms Sq26.lt_sInf_packs_26_560_of_list
#print axioms Sq26.packs_26_iff_of_list
#print axioms Sq26.packs_26_iff_of_list_eight
#print axioms Sq26.sInf_packs_26_of_list_eight
