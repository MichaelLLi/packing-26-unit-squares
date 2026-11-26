import Sq26Lean.Framework.Classes

/-!
Reduction of the angle of a square to `[0, π/2)` (agent L2; a service for agent L3).

A unit square is invariant under a quarter turn of its frame, and so is its own norm.  Hence a
family that satisfies the class conditions can be re-parametrised with all angles in `[0, π/2)`,
and a class is excluded as soon as it has no family with all angles in `[0, π/2)`
(`ClassExcluded.of_reduced`).  The certificates parametrise the angle by `t = tan(θ/2) ∈ [0, 1]`,
that is, `θ ∈ [0, π/2]`.
-/

noncomputable section

namespace Sq26

variable {ι : Type*}

/-- The own norm is invariant under any number of quarter turns of the frame. -/
theorem ownNorm_add_int_mul_pi_div_two (c : Pt) (θ : ℝ) (p : Pt) (k : ℤ) :
    ownNorm c (θ + (k : ℝ) * (Real.pi / 2)) p = ownNorm c θ p := by
  refine Int.induction_on k ?_ ?_ ?_
  · simp
  · intro i ih
    have h : θ + ((((i : ℤ) + 1 : ℤ)) : ℝ) * (Real.pi / 2) =
        (θ + ((i : ℤ) : ℝ) * (Real.pi / 2)) + Real.pi / 2 := by
      push_cast
      ring
    rw [h, ownNorm_add_pi_div_two, ih]
  · intro i ih
    have h := ownNorm_add_pi_div_two c (θ + (((-(i : ℤ) - 1 : ℤ)) : ℝ) * (Real.pi / 2)) p
    have h2 : θ + (((-(i : ℤ) - 1 : ℤ)) : ℝ) * (Real.pi / 2) + Real.pi / 2 =
        θ + (((-(i : ℤ) : ℤ)) : ℝ) * (Real.pi / 2) := by
      push_cast
      ring
    rw [h2] at h
    rw [← h, ih]

/-- The representative in `[0, π/2)` of an angle modulo a quarter turn. -/
def redAngle (θ : ℝ) : ℝ := θ - (⌊θ / (Real.pi / 2)⌋ : ℝ) * (Real.pi / 2)

theorem redAngle_nonneg (θ : ℝ) : 0 ≤ redAngle θ :=
  Int.sub_floor_div_mul_nonneg θ (half_pos Real.pi_pos)

theorem redAngle_lt (θ : ℝ) : redAngle θ < Real.pi / 2 :=
  Int.sub_floor_div_mul_lt θ (half_pos Real.pi_pos)

theorem ownNorm_redAngle (c : Pt) (θ : ℝ) (p : Pt) : ownNorm c (redAngle θ) p = ownNorm c θ p := by
  have h := ownNorm_add_int_mul_pi_div_two c θ p (-⌊θ / (Real.pi / 2)⌋)
  have h2 : θ + ((-⌊θ / (Real.pi / 2)⌋ : ℤ) : ℝ) * (Real.pi / 2) = redAngle θ := by
    unfold redAngle
    push_cast
    ring
  rw [h2] at h
  exact h

theorem unitSquare_redAngle (c : Pt) (θ : ℝ) : unitSquare c (redAngle θ) = unitSquare c θ := by
  ext p
  rw [mem_unitSquare_iff, mem_unitSquare_iff, ownNorm_redAngle]

theorem openSquare_redAngle (c : Pt) (θ : ℝ) : openSquare c (redAngle θ) = openSquare c θ := by
  ext p
  rw [mem_openSquare_iff, mem_openSquare_iff, ownNorm_redAngle]

/-- A family that satisfies the class conditions satisfies them with every angle replaced by its
representative in `[0, π/2)`; the squares are the same sets. -/
theorem ClassFamily.redAngle {L ρ : ℝ} {mk : ι → Pt} {A : Finset ι} {c : ι → Pt} {θ : ι → ℝ}
    (hF : ClassFamily L mk ρ A c θ) : ClassFamily L mk ρ A c (fun i => redAngle (θ i)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro i hi
    simp only [unitSquare_redAngle]
    exact hF.wall i hi
  · intro i hi
    simp only [ownNorm_redAngle]
    exact hF.core i hi
  · intro i hi j
    simp only [ownNorm_redAngle]
    exact hF.nearest i hi j
  · intro i hi j hj hji
    simp only [openSquare_redAngle]
    exact hF.noAssigned i hi j hj hji
  · intro i hi j hj hij
    simp only [openSquare_redAngle]
    exact hF.disjoint i hi j hj hij

/-- To exclude a class it suffices to exclude the families whose angles all lie in
`[0, π/2)`. -/
theorem ClassExcluded.of_reduced {L ρ : ℝ} {mk : ι → Pt} {A : Finset ι}
    (h : ∀ (c : ι → Pt) (θ : ι → ℝ), (∀ i, 0 ≤ θ i ∧ θ i < Real.pi / 2) →
      ¬ ClassFamily L mk ρ A c θ) : ClassExcluded L mk ρ A :=
  fun c _ hF => h c _ (fun _ => ⟨redAngle_nonneg _, redAngle_lt _⟩) hF.redAngle

end Sq26
