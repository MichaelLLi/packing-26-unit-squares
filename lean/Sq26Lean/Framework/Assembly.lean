import Sq26Lean.Framework.ClassTheorem
import Sq26Lean.Framework.Concentric
import Sq26Lean.Framework.AngleReduction

/-!
The assembly (agent L2, deliverable 5): theorems whose hypotheses are exactly the computed facts.

Nothing in this file uses the theorem `core_lemma` or the theorem `packs_26_U`; the Core Lemma and
the known packing enter as hypotheses (`CoreLemmaStatement`, `Packs 26 U`).  The file
`Framework/Main.lean` plugs in the two theorems.

## (a) Lower bound from one board: `not_packs_26_of_computed_facts`

Conclusion: `¬ Packs 26 L` (and `L < L'` for every side `L'` that admits a packing).

| hypothesis | meaning | computation that discharges it |
|---|---|---|
| `hρ : ρ < 1/2` | core half-side | arithmetic (`ρ = 99999/200000`) |
| `hCP : CP L mk ρ` | core property of the board | `coverage.py` of c1 (SPEC.md Section 7), or `cp\cpverify.cpp` of e1 |
| `hclasses` | every set `Un` of `|M| - 26` marks is, after a symmetry `σ` of the marked board, the unassigned set of an excluded class | per class: an exclusion certificate accepted by `checker_fast.cpp` (c1) or `e1check.cpp` (e1), whose soundness is the theorem of agent L3 with conclusion `ClassExcluded L mk ρ A`; the cover: `summarize.py` (c1) or `cover.py` (e1), with `σ` the identity or the half turn; `IsMarkSym` for the half turn is an exact identity between the rational marks (`isMarkSym_halfTurn`) |

`not_packs_26_concentric` is the variant of SPEC.md Section 8 for a board `L ≤ L0` of the master
family: `hCP` is needed for `L0` only, and each class may be excluded on the board `L0` or on the
board `L`.

## (b) Determination: `packs_26_iff_of_computed_facts`

Conclusion: `∀ L, Packs 26 L ↔ U ≤ L`, that is, `s(26) = U` (`sInf_packs_26_of_computed_facts`).

| hypothesis | meaning | computation or proof that discharges it |
|---|---|---|
| `hcore : CoreLemmaStatement` | the Core Lemma (Theorem 1 of LEMMA.md) | the theorem `Sq26.core_lemma` of agent L1 |
| `hpack : Packs 26 U` | the known packing has side `U` | the theorem `Sq26.packs_26_U` of agent L4 (proved) |
| `hρ : ρ < 1/2` | core half-side | arithmetic |
| `hUL0 : U ≤ L0` | the board is not smaller than `U` | arithmetic (`U_le_28107_div_5000` for `L0 = 28107/5000`) |
| `hCP : CP L0 mk ρ` | core property of the board `L0` | `coverage.py` of c1, or `cp\cpverify.cpp` of e1 (proved by e1 for `L0 = 28107/5000`, not formalised) |
| `hclasses` | every set `Un` of `|M| - 26` marks is, after a symmetry `σ` of the marked board, the unassigned set of a class that is excluded on the board `L0` or closed by lemma trees | far classes: exclusion certificates at `L0` (agent c4; checker of c1 or e1; soundness: agent L3); classes near the known packing: for a pattern `(h, r)`, the eight statement trees accepted by `checker_f1.cpp` with every containment leaf verified by `leafcheck.py` (f1) or `d2_leaf.py` (d2), which is the predicate `PatternClosed L0 mk ρ A` (agents f1, f2; soundness of the tree rules and of the leaf test is not formalised here); the cover as in (a) |

At the time of writing `hclasses` is not established: class (10,12,13,19) has an open piece and
most classes of the board `28107/5000` have not been run.
-/

noncomputable section

namespace Sq26

variable {ι : Type*}

/-! ### (a) Lower bound from one board -/

/-- (a) From "CP at `L` and all classes excluded" to "26 unit squares do not fit in a square of
side `L`". -/
theorem not_packs_26_of_computed_facts [Fintype ι] [DecidableEq ι] {L ρ : ℝ} {mk : ι → Pt}
    (hρ : ρ < 1 / 2) (hCP : CP L mk ρ)
    (hclasses : ∀ Un : Finset ι, Un.card = Fintype.card ι - 26 →
      ∃ σ : Equiv.Perm ι, IsMarkSym L mk σ ∧ ClassExcluded L mk ρ (Un.map σ.toEmbedding)ᶜ) :
    ¬ Packs 26 L :=
  no_packing_of_classes_excluded hρ hCP hclasses

/-- (a), as a strict lower bound for every side that admits a packing: `s(26) > L` without
reference to the attainment of the minimum. -/
theorem lt_side_of_computed_facts [Fintype ι] [DecidableEq ι] {L ρ : ℝ} {mk : ι → Pt}
    (hρ : ρ < 1 / 2) (hCP : CP L mk ρ)
    (hclasses : ∀ Un : Finset ι, Un.card = Fintype.card ι - 26 →
      ∃ σ : Equiv.Perm ι, IsMarkSym L mk σ ∧ ClassExcluded L mk ρ (Un.map σ.toEmbedding)ᶜ)
    {L' : ℝ} (hL' : Packs 26 L') : L < L' := by
  by_contra hle
  exact not_packs_26_of_computed_facts hρ hCP hclasses (packs_mono (not_lt.1 hle) hL')

/-- (a) for a board `L ≤ L0` of the master family (SPEC.md Section 8): the core property is
needed for the board `L0` only, and each class may be excluded on the board `L0` (marks `mk0`) or
on the board `L` (marks `marksAt L0 L mk0`). -/
theorem not_packs_26_concentric [Fintype ι] [DecidableEq ι] {L0 L ρ : ℝ} {mk0 : ι → Pt}
    (hL : L ≤ L0) (hρ : ρ < 1 / 2) (hCP : CP L0 mk0 ρ)
    (hclasses : ∀ Un : Finset ι, Un.card = Fintype.card ι - 26 →
      ∃ σ : Equiv.Perm ι, IsMarkSym L0 mk0 σ ∧
        (ClassExcluded L0 mk0 ρ (Un.map σ.toEmbedding)ᶜ ∨
          ClassExcluded L (marksAt L0 L mk0) ρ (Un.map σ.toEmbedding)ᶜ)) :
    ¬ Packs 26 L :=
  no_packing_concentric hL hρ hCP
    (assigned_of_unassigned (Q := fun A => ClassExcluded L0 mk0 ρ A ∨
      ClassExcluded L (marksAt L0 L mk0) ρ A) hclasses)

/-! ### (b) Determination -/

/-- Lower bound of (b): under the computed facts for the board `L0`, every packing of 26 unit
squares in a square of side `s ≤ L0` has `U ≤ s`. -/
theorem side_ge_of_computed_facts [Fintype ι] [DecidableEq ι] (hcore : CoreLemmaStatement)
    {L0 ρ : ℝ} {mk : ι → Pt} (hρ : ρ < 1 / 2) (hCP : CP L0 mk ρ)
    (hclasses : ∀ Un : Finset ι, Un.card = Fintype.card ι - 26 →
      ∃ σ : Equiv.Perm ι, IsMarkSym L0 mk σ ∧
        (ClassExcluded L0 mk ρ (Un.map σ.toEmbedding)ᶜ ∨
          PatternClosed L0 mk ρ (Un.map σ.toEmbedding)ᶜ))
    {s : ℝ} (hs : s ≤ L0) (hpack : Packs 26 s) : U ≤ s := by
  refine side_ge_of_classes (forcesSideU_coreH hcore) hρ hCP ?_ hs hpack
  intro A hA
  obtain ⟨σ, hσ, hcase⟩ := assigned_of_unassigned (Q := fun A => ClassExcluded L0 mk ρ A ∨
    PatternClosed L0 mk ρ A) hclasses A hA
  exact ⟨σ, hσ, hcase.imp id PatternClosed.lemmaClosed⟩

/-- (b) From "the Core Lemma, the known packing, CP at `L0 ≥ U`, and every class either excluded
at `L0` or closed by lemma trees" to: 26 unit squares fit in a square of side `L` if and only if
`U ≤ L`. -/
theorem packs_26_iff_of_computed_facts [Fintype ι] [DecidableEq ι] (hcore : CoreLemmaStatement)
    (hpack : Packs 26 U) {L0 ρ : ℝ} {mk : ι → Pt} (hρ : ρ < 1 / 2) (hUL0 : U ≤ L0)
    (hCP : CP L0 mk ρ)
    (hclasses : ∀ Un : Finset ι, Un.card = Fintype.card ι - 26 →
      ∃ σ : Equiv.Perm ι, IsMarkSym L0 mk σ ∧
        (ClassExcluded L0 mk ρ (Un.map σ.toEmbedding)ᶜ ∨
          PatternClosed L0 mk ρ (Un.map σ.toEmbedding)ᶜ)) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L := by
  intro L
  constructor
  · intro hL
    by_cases h : L ≤ L0
    · exact side_ge_of_computed_facts hcore hρ hCP hclasses h hL
    · exact hUL0.trans (not_le.1 h).le
  · intro hL
    exact packs_mono hL hpack

/-- If 26 unit squares fit exactly in the sides `L ≥ U`, the smallest side is `U`: `s(26) = U`. -/
theorem sInf_packs_26_of_iff (h : ∀ L : ℝ, Packs 26 L ↔ U ≤ L) :
    sInf {L : ℝ | Packs 26 L} = U := by
  have hset : {L : ℝ | Packs 26 L} = Set.Ici U := by
    ext L
    exact h L
  rw [hset, csInf_Ici]

/-- (b) in the form `s(26) = U`. -/
theorem sInf_packs_26_of_computed_facts [Fintype ι] [DecidableEq ι] (hcore : CoreLemmaStatement)
    (hpack : Packs 26 U) {L0 ρ : ℝ} {mk : ι → Pt} (hρ : ρ < 1 / 2) (hUL0 : U ≤ L0)
    (hCP : CP L0 mk ρ)
    (hclasses : ∀ Un : Finset ι, Un.card = Fintype.card ι - 26 →
      ∃ σ : Equiv.Perm ι, IsMarkSym L0 mk σ ∧
        (ClassExcluded L0 mk ρ (Un.map σ.toEmbedding)ᶜ ∨
          PatternClosed L0 mk ρ (Un.map σ.toEmbedding)ᶜ)) :
    sInf {L : ℝ | Packs 26 L} = U :=
  sInf_packs_26_of_iff (packs_26_iff_of_computed_facts hcore hpack hρ hUL0 hCP hclasses)

/-! ### Arithmetic facts for the production boards -/

/-- The core half-side of all production boards is below `1/2`. -/
theorem rho_lt_half : (99999 / 200000 : ℝ) < 1 / 2 := by norm_num

/-- The board `L0 = 28107/5000 = 5.6214` is not smaller than `U = 5.62132...`. -/
theorem U_le_28107_div_5000 : U ≤ 28107 / 5000 := by
  have h2 : Real.sqrt 2 ≤ 141426 / 100000 := by
    rw [show (141426 / 100000 : ℝ) = Real.sqrt ((141426 / 100000) ^ 2) from
      (Real.sqrt_sq (by norm_num)).symm]
    exact Real.sqrt_le_sqrt (by norm_num)
  unfold U
  linarith

/-- The boards `1113/200`, `279/50`, `28/5` of the lower bounds are smaller than `U`. -/
theorem lt_U_28_div_5 : (28 / 5 : ℝ) < U := by
  have h2 : (14 / 10 : ℝ) < Real.sqrt 2 := by
    rw [show (14 / 10 : ℝ) = Real.sqrt ((14 / 10) ^ 2) from (Real.sqrt_sq (by norm_num)).symm]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  unfold U
  linarith

end Sq26
