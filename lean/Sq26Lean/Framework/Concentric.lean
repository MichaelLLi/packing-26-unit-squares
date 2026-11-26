import Sq26Lean.Framework.Classes

/-!
Concentric boards (agent L2, deliverable 3): SPEC.md Section 8.

The board of side `L ≤ L0` carries the marks `marksAt L0 L mk0 = mk0 - (d, d)`, `d = (L0 - L)/2`.
The translation by `(d, d)` maps it onto the concentric square inside the board of side `L0` and
its marks onto `mk0`.

* `CP.concentric`: the core property of the board `L0` gives the core property of the board `L`.
* `ClassExcluded.concentric`: a class excluded on the board `L0` is excluded on the board `L`.
* `IsMarkSym.concentric`: the symmetries of the marked boards correspond.
* `no_packing_concentric`: the theorem for a board `L ≤ L0` of the master family.
-/

noncomputable section

namespace Sq26

variable {ι : Type*}

/-- The translation by `(d, d)`, `d = (L0 - L)/2`, maps the board of side `L` into the board of
side `L0` when `L ≤ L0`. -/
theorem concentric_mem_board {L0 L : ℝ} (hL : L ≤ L0) {p : Pt} (hp : p ∈ board L) :
    ((p.1 + (L0 - L) / 2, p.2 + (L0 - L) / 2) : Pt) ∈ board L0 := by
  obtain ⟨h1, h2, h3, h4⟩ := hp
  refine ⟨?_, ?_, ?_, ?_⟩
  · change 0 ≤ p.1 + (L0 - L) / 2
    linarith
  · change p.1 + (L0 - L) / 2 ≤ L0
    linarith
  · change 0 ≤ p.2 + (L0 - L) / 2
    linarith
  · change p.2 + (L0 - L) / 2 ≤ L0
    linarith

/-- The translation by `(d, d)` maps the marks of the board `L` to the marks of the board `L0`. -/
theorem marksAt_translate (L0 L : ℝ) (mk0 : ι → Pt) (i : ι) :
    mk0 i = (Motion.translate ((L0 - L) / 2, (L0 - L) / 2)).f (marksAt L0 L mk0 i) := by
  change mk0 i = ((mk0 i).1 - (L0 - L) / 2 + (L0 - L) / 2, (mk0 i).2 - (L0 - L) / 2 + (L0 - L) / 2)
  ext <;> simp

/-- The core property of the board `L0` gives the core property of every concentric smaller
board with the shifted marks. -/
theorem CP.concentric {L0 L ρ : ℝ} {mk0 : ι → Pt} (hL : L ≤ L0) (hCP : CP L0 mk0 ρ) :
    CP L (marksAt L0 L mk0) ρ := by
  intro c θ hc
  set g := Motion.translate ((L0 - L) / 2, (L0 - L) / 2) with hg
  have hin : unitSquare (g.f c) (g.τ θ) ⊆ board L0 :=
    g.unitSquare_subset (fun p hp => concentric_mem_board hL hp) hc
  obtain ⟨i, hi⟩ := hCP _ _ hin
  refine ⟨i, ?_⟩
  rw [marksAt_translate L0 L mk0 i, g.ownNorm_eq] at hi
  exact hi

/-- Lemma of SPEC.md Section 8: a family that satisfies the class conditions on the board `L`
with the shifted marks gives, after the translation by `(d, d)`, a family that satisfies the class
conditions on the board `L0` for the same assigned set. -/
theorem ClassFamily.concentric {L0 L ρ : ℝ} {mk0 : ι → Pt} {A : Finset ι} {c : ι → Pt}
    {θ : ι → ℝ} (hL : L ≤ L0) (hF : ClassFamily L (marksAt L0 L mk0) ρ A c θ) :
    ClassFamily L0 mk0 ρ A (fun i => ((c i).1 + (L0 - L) / 2, (c i).2 + (L0 - L) / 2)) θ :=
  hF.motion (Motion.translate ((L0 - L) / 2, (L0 - L) / 2))
    (fun _ hp => concentric_mem_board hL hp) (marksAt_translate L0 L mk0)

/-- Item 1 of SPEC.md Section 8: a class excluded on the board `L0` is excluded on every
concentric smaller board with the shifted marks. -/
theorem ClassExcluded.concentric {L0 L ρ : ℝ} {mk0 : ι → Pt} {A : Finset ι} (hL : L ≤ L0)
    (hex : ClassExcluded L0 mk0 ρ A) : ClassExcluded L (marksAt L0 L mk0) ρ A :=
  fun _ _ hF => hex _ _ (hF.concentric hL)

/-- A board symmetry commutes with the passage to a concentric board. -/
theorem BoardSym.pt_concentric (h : BoardSym) (L0 L : ℝ) (p : Pt) :
    h.pt L (p.1 - (L0 - L) / 2, p.2 - (L0 - L) / 2) =
      ((h.pt L0 p).1 - (L0 - L) / 2, (h.pt L0 p).2 - (L0 - L) / 2) := by
  rcases h with ⟨_ | _, _ | _, _ | _⟩ <;>
    simp only [BoardSym.pt, swapIf, flipXIf, flipYIf] <;> ext <;> simp <;> ring

/-- The symmetries of the marked board `L0` are symmetries of every concentric marked board. -/
theorem IsMarkSym.concentric {L0 : ℝ} (L : ℝ) {mk0 : ι → Pt} {σ : Equiv.Perm ι}
    (hσ : IsMarkSym L0 mk0 σ) : IsMarkSym L (marksAt L0 L mk0) σ := by
  obtain ⟨h, hh⟩ := hσ
  refine ⟨h, fun i => ?_⟩
  change ((mk0 (σ i)).1 - (L0 - L) / 2, (mk0 (σ i)).2 - (L0 - L) / 2) =
    h.pt L ((mk0 i).1 - (L0 - L) / 2, (mk0 i).2 - (L0 - L) / 2)
  rw [h.pt_concentric, hh i]

/-- Theorem for a board `L ≤ L0` in the master family (SPEC.md Section 8).  Assume the core
property of the board `L0` only.  If every set `A` of `n` marks is, after a symmetry of the marked
board `L0`, the assigned set of a class that is excluded on the board `L0` (marks `mk0`) or on the
board `L` (shifted marks), then `n` unit squares do not fit in the board of side `L`. -/
theorem no_packing_concentric [Finite ι] {n : ℕ} {L0 L ρ : ℝ} {mk0 : ι → Pt}
    (hL : L ≤ L0) (hρ : ρ < 1 / 2) (hCP : CP L0 mk0 ρ)
    (hex : ∀ A : Finset ι, A.card = n → ∃ σ : Equiv.Perm ι, IsMarkSym L0 mk0 σ ∧
      (ClassExcluded L0 mk0 ρ (A.map σ.toEmbedding) ∨
        ClassExcluded L (marksAt L0 L mk0) ρ (A.map σ.toEmbedding))) :
    ¬ Packs n L := by
  apply no_packing_of_assigned_excluded hρ (hCP.concentric hL)
  intro A hA
  obtain ⟨σ, hσ, hcase⟩ := hex A hA
  refine ⟨σ, hσ.concentric L, ?_⟩
  rcases hcase with h0 | h1
  · exact h0.concentric hL
  · exact h1

end Sq26
