import Sq26Lean.Leaf.Trig

namespace Sq26.Leaf

open Real

/-- `cos (2 arctan (p/q))` and `sin (2 arctan (p/q))` in terms of `p`, `q`. -/
theorem cos_two_arctan_div {p q : ℝ} (hq : q ≠ 0) :
    cos (2 * arctan (p / q)) = (q ^ 2 - p ^ 2) / (q ^ 2 + p ^ 2) := by
  obtain ⟨t, rfl⟩ : ∃ t, p = t * q := ⟨p / q, (div_mul_cancel₀ p hq).symm⟩
  have hq2 : 0 < q ^ 2 := by positivity
  have h1 : (1 : ℝ) + t ^ 2 ≠ 0 := by positivity
  have h2 : q ^ 2 + (t * q) ^ 2 ≠ 0 := by positivity
  rw [mul_div_cancel_right₀ t hq, cos_two_arctan, div_eq_div_iff h1 h2]
  ring

theorem sin_two_arctan_div {p q : ℝ} (hq : q ≠ 0) :
    sin (2 * arctan (p / q)) = 2 * p * q / (q ^ 2 + p ^ 2) := by
  obtain ⟨t, rfl⟩ : ∃ t, p = t * q := ⟨p / q, (div_mul_cancel₀ p hq).symm⟩
  have hq2 : 0 < q ^ 2 := by positivity
  have h1 : (1 : ℝ) + t ^ 2 ≠ 0 := by positivity
  have h2 : q ^ 2 + (t * q) ^ 2 ≠ 0 := by positivity
  rw [mul_div_cancel_right₀ t hq, sin_two_arctan, div_eq_div_iff h1 h2]
  ring

/-- A unit vector `(cos θ, sin θ)` that is a non-negative combination of the directions of two
angles `θa ≤ θb` in `[0, π/2]` has, modulo `2π`, an angle in `[θa, θb]`. -/
theorem angle_of_cone {θa θb θ α β : ℝ} (ha : 0 ≤ θa) (hab : θa ≤ θb) (hb : θb ≤ π / 2)
    (hα : 0 ≤ α) (hβ : 0 ≤ β)
    (hc : cos θ = α * cos θa + β * cos θb) (hs : sin θ = α * sin θa + β * sin θb) :
    ∃ m : ℤ, θa ≤ θ - (m : ℝ) * (2 * π) ∧ θ - (m : ℝ) * (2 * π) ≤ θb := by
  have hpi := Real.pi_pos
  have h2pi : (0 : ℝ) < 2 * π := by linarith
  have hsqa := Real.sin_sq_add_cos_sq θa
  -- the opening angle `θb - θa` lies in `[0, π/2]`
  have hcδ : 0 ≤ cos (θb - θa) :=
    Real.cos_nonneg_of_neg_pi_div_two_le_of_le (by linarith) (by linarith)
  have hsδ : 0 ≤ sin (θb - θa) :=
    Real.sin_nonneg_of_nonneg_of_le_pi (by linarith) (by linarith)
  -- the three identities
  have e1 : cos (θ - θa) = α + β * cos (θb - θa) := by
    rw [Real.cos_sub θ θa, Real.cos_sub θb θa, hc, hs]
    linear_combination α * hsqa
  have e2 : sin (θ - θa) = β * sin (θb - θa) := by
    rw [Real.sin_sub θ θa, Real.sin_sub θb θa, hc, hs]
    ring
  have e3 : sin (θb - θ) = α * sin (θb - θa) := by
    rw [Real.sin_sub θb θ, Real.sin_sub θb θa, hc, hs]
    ring
  have hc1 : 0 ≤ cos (θ - θa) := by
    rw [e1]
    linarith [mul_nonneg hβ hcδ]
  have hs1 : 0 ≤ sin (θ - θa) := by
    rw [e2]
    exact mul_nonneg hβ hsδ
  have hs3 : 0 ≤ sin (θb - θ) := by
    rw [e3]
    exact mul_nonneg hα hsδ
  -- the representative of `θ - θa` in `[-π, π)`
  have hm1 := Int.floor_le ((θ - θa + π) / (2 * π))
  have hm2 := Int.lt_floor_add_one ((θ - θa + π) / (2 * π))
  generalize ⌊(θ - θa + π) / (2 * π)⌋ = m at hm1 hm2
  rw [le_div_iff₀ h2pi] at hm1
  rw [div_lt_iff₀ h2pi] at hm2
  have hψc : 0 ≤ cos (θ - θa - (m : ℝ) * (2 * π)) := by
    rw [Real.cos_sub_int_mul_two_pi]
    exact hc1
  have hψs : 0 ≤ sin (θ - θa - (m : ℝ) * (2 * π)) := by
    rw [Real.sin_sub_int_mul_two_pi]
    exact hs1
  have hψs3 : 0 ≤ sin (θb - θa - (θ - θa - (m : ℝ) * (2 * π))) := by
    have e : θb - θa - (θ - θa - (m : ℝ) * (2 * π)) = θb - θ + (m : ℝ) * (2 * π) := by ring
    rw [e, Real.sin_add_int_mul_two_pi]
    exact hs3
  obtain ⟨ψ, hψ⟩ : ∃ ψ : ℝ, θ - θa - (m : ℝ) * (2 * π) = ψ := ⟨_, rfl⟩
  rw [hψ] at hψc hψs hψs3
  have hψlo : -π ≤ ψ := by linarith
  have hψhi : ψ < π := by linarith
  have h0 : 0 ≤ ψ := by
    by_contra hneg
    rw [not_le] at hneg
    rcases hψlo.eq_or_lt with heq | hlt
    · rw [← heq, Real.cos_neg, Real.cos_pi] at hψc
      linarith
    · have := Real.sin_neg_of_neg_of_neg_pi_lt hneg hlt
      linarith
  have h1 : ψ ≤ π / 2 := by
    by_contra hgt
    rw [not_le] at hgt
    have := Real.cos_neg_of_pi_div_two_lt_of_lt hgt (by linarith)
    linarith
  have h2 : ψ ≤ θb - θa := by
    by_contra hgt
    rw [not_le] at hgt
    have := Real.sin_neg_of_neg_of_neg_pi_lt (x := θb - θa - ψ) (by linarith) (by linarith)
    linarith
  exact ⟨m, by linarith, by linarith⟩

/-- A linear functional that is at most `M` on a set is at most `M` on its convex hull. -/
theorem linear_le_of_mem_convexHull {s : Set (ℝ × ℝ)} {a b M : ℝ}
    (h : ∀ x ∈ s, a * x.1 + b * x.2 ≤ M) {c : ℝ × ℝ} (hc : c ∈ convexHull ℝ s) :
    a * c.1 + b * c.2 ≤ M := by
  have hconv : Convex ℝ {x : ℝ × ℝ | a * x.1 + b * x.2 ≤ M} := by
    intro x hx y hy u v hu hv huv
    simp only [Set.mem_ofPred_eq, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd,
      smul_eq_mul] at hx hy ⊢
    have e : u * M + v * M = M := by rw [← add_mul, huv, one_mul]
    nlinarith [mul_le_mul_of_nonneg_left hx hu, mul_le_mul_of_nonneg_left hy hv]
  have hsub : s ⊆ {x : ℝ × ℝ | a * x.1 + b * x.2 ≤ M} := fun x hx => h x hx
  exact convexHull_min hsub hconv hc

end Sq26.Leaf

#print axioms Sq26.Leaf.cos_two_arctan_div
#print axioms Sq26.Leaf.sin_two_arctan_div
#print axioms Sq26.Leaf.angle_of_cone
#print axioms Sq26.Leaf.linear_le_of_mem_convexHull
