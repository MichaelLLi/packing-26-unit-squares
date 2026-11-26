import Mathlib

namespace Sq26.Leaf

open Real

/-! ### Angles `2 arctan t` -/

theorem cos_two_arctan (t : ℝ) : cos (2 * arctan t) = (1 - t ^ 2) / (1 + t ^ 2) := by
  have h : (0 : ℝ) < 1 + t ^ 2 := by positivity
  rw [Real.cos_two_mul, Real.cos_sq_arctan, eq_div_iff h.ne']
  have e : 1 / (1 + t ^ 2) * (1 + t ^ 2) = 1 := by
    rw [one_div]; exact inv_mul_cancel₀ h.ne'
  linear_combination 2 * e

theorem sin_two_arctan (t : ℝ) : sin (2 * arctan t) = 2 * t / (1 + t ^ 2) := by
  have h : (0 : ℝ) < 1 + t ^ 2 := by positivity
  have hs : Real.sqrt (1 + t ^ 2) * Real.sqrt (1 + t ^ 2) = 1 + t ^ 2 := Real.mul_self_sqrt h.le
  rw [Real.sin_two_mul, Real.sin_arctan, Real.cos_arctan, mul_assoc, div_mul_div_comm, mul_one, hs]
  ring

theorem two_arctan_nonneg {t : ℝ} (h : 0 ≤ t) : 0 ≤ 2 * arctan t := by
  have := Real.arctan_nonneg.mpr h
  linarith

theorem two_arctan_le {t : ℝ} (h : t ≤ 1) : 2 * arctan t ≤ π / 2 := by
  have := Real.arctan_mono h
  rw [Real.arctan_one] at this
  linarith

theorem two_arctan_mono {s t : ℝ} (h : s ≤ t) : 2 * arctan s ≤ 2 * arctan t := by
  have := Real.arctan_mono h
  linarith

/-! ### Offsets -/

theorem half_sqrt_two_eq : Real.sqrt 2 / 2 = 1 / Real.sqrt 2 := by
  have h : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)
  have hpos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  rw [div_eq_div_iff (by norm_num) hpos.ne']
  linarith

theorem cos_sub_quarter (x : ℝ) : cos (x - π / 4) = (cos x + sin x) * (1 / Real.sqrt 2) := by
  rw [Real.cos_sub, Real.cos_pi_div_four, Real.sin_pi_div_four, half_sqrt_two_eq]
  ring

theorem sin_sub_quarter (x : ℝ) : sin (x - π / 4) = (sin x - cos x) * (1 / Real.sqrt 2) := by
  rw [Real.sin_sub, Real.cos_pi_div_four, Real.sin_pi_div_four, half_sqrt_two_eq]
  ring

theorem cos_sub_half (x : ℝ) : cos (x - π / 2) = sin x := Real.cos_sub_pi_div_two x

theorem sin_sub_half (x : ℝ) : sin (x - π / 2) = -cos x := Real.sin_sub_pi_div_two x

/-! ### Enclosure of `1 / √2` -/

theorem inv_sqrt_two_lower : (7071067811865475 / 10000000000000000 : ℝ) ≤ 1 / Real.sqrt 2 := by
  have hpos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have h : Real.sqrt 2 ≤ 10000000000000000 / 7071067811865475 := by
    rw [Real.sqrt_le_left (by norm_num)]
    norm_num
  rw [le_div_iff₀ hpos]
  linarith

theorem inv_sqrt_two_upper : 1 / Real.sqrt 2 ≤ (7071067811865476 / 10000000000000000 : ℝ) := by
  have hpos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have h : (10000000000000000 / 7071067811865476 : ℝ) ≤ Real.sqrt 2 := by
    rw [Real.le_sqrt' (by norm_num)]
    norm_num
  rw [div_le_iff₀ hpos]
  linarith

/-! ### Enclosures of sin and cos on an interval inside [-π/2, π/2] -/

theorem sin_encl {lo hi x : ℝ} (hlo : -(π / 2) ≤ lo) (hhi : hi ≤ π / 2) (h1 : lo ≤ x) (h2 : x ≤ hi) :
    sin lo ≤ sin x ∧ sin x ≤ sin hi :=
  ⟨Real.sin_le_sin_of_le_of_le_pi_div_two hlo (h2.trans hhi) h1,
    Real.sin_le_sin_of_le_of_le_pi_div_two (hlo.trans h1) hhi h2⟩

theorem cos_lower_encl {lo hi x : ℝ} (hlo : -(π / 2) ≤ lo) (hhi : hi ≤ π / 2) (h1 : lo ≤ x)
    (h2 : x ≤ hi) : min (cos lo) (cos hi) ≤ cos x := by
  have hpi := Real.pi_pos
  rcases le_total 0 x with hx | hx
  · exact (min_le_right _ _).trans
      (Real.cos_le_cos_of_nonneg_of_le_pi hx (by linarith) h2)
  · have hc := Real.cos_le_cos_of_nonneg_of_le_pi (x := -x) (y := -lo)
      (by linarith) (by linarith) (by linarith)
    rw [Real.cos_neg, Real.cos_neg] at hc
    exact (min_le_left _ _).trans hc

theorem cos_upper_of_sin_lo_nonneg {lo hi x : ℝ} (hlo : -(π / 2) ≤ lo) (hhi : hi ≤ π / 2)
    (h1 : lo ≤ x) (h2 : x ≤ hi) (hs : 0 ≤ sin lo) : cos x ≤ cos lo := by
  have hpi := Real.pi_pos
  have h0 : 0 ≤ lo := by
    by_contra hneg
    rw [not_le] at hneg
    have := Real.sin_neg_of_neg_of_neg_pi_lt hneg (by linarith)
    linarith
  exact Real.cos_le_cos_of_nonneg_of_le_pi h0 (by linarith) h1

theorem cos_upper_of_sin_hi_nonpos {lo hi x : ℝ} (hlo : -(π / 2) ≤ lo) (hhi : hi ≤ π / 2)
    (h1 : lo ≤ x) (h2 : x ≤ hi) (hs : sin hi ≤ 0) : cos x ≤ cos hi := by
  have hpi := Real.pi_pos
  have h0 : hi ≤ 0 := by
    by_contra hpos
    rw [not_le] at hpos
    have := Real.sin_pos_of_pos_of_lt_pi hpos (by linarith)
    linarith
  have hc := Real.cos_le_cos_of_nonneg_of_le_pi (x := -hi) (y := -x)
    (by linarith) (by linarith) (by linarith)
  rwa [Real.cos_neg, Real.cos_neg] at hc

/-- From `|sin x| < cos x` on `[-π/2, π/2]` to `|x| < π/4`. -/
theorem abs_lt_quarter_of_abs_sin_lt_cos {x : ℝ} (h1 : -(π / 2) ≤ x) (h2 : x ≤ π / 2)
    (h : |sin x| < cos x) : -(π / 4) < x ∧ x < π / 4 := by
  have hpi := Real.pi_pos
  constructor
  · by_contra hc
    rw [not_lt] at hc
    have hs : sin x ≤ sin (-(π / 4)) :=
      Real.sin_le_sin_of_le_of_le_pi_div_two h1 (by linarith) hc
    have hcos := Real.cos_le_cos_of_nonneg_of_le_pi (x := π / 4) (y := -x)
      (by linarith) (by linarith) (by linarith)
    rw [Real.cos_neg, Real.cos_pi_div_four] at hcos
    rw [Real.sin_neg, Real.sin_pi_div_four] at hs
    have := neg_abs_le (sin x)
    linarith
  · by_contra hc
    rw [not_lt] at hc
    have hs : sin (π / 4) ≤ sin x :=
      Real.sin_le_sin_of_le_of_le_pi_div_two (by linarith) h2 hc
    have hcos := Real.cos_le_cos_of_nonneg_of_le_pi (x := π / 4) (y := x)
      (by linarith) (by linarith) hc
    rw [Real.cos_pi_div_four] at hcos
    rw [Real.sin_pi_div_four] at hs
    have := le_abs_self (sin x)
    linarith

/-! ### The gain condition (G): `M (1 - cos β) ≤ sin β · D` from the same inequality at the end
of the interval -/

/-- Algebraic core of the gain condition, in the half-angle variables. -/
theorem gain_alg {M D s c S C : ℝ} (hM : 0 ≤ M) (hD : 0 ≤ D) (hs0 : 0 ≤ s) (hsS : s ≤ S)
    (hCc : C ≤ c) (hG : M * S ^ 2 ≤ D * (S * C)) : M * s ^ 2 ≤ s * c * D := by
  rcases (hs0.trans hsS).eq_or_lt with hS | hS
  · have hs : s = 0 := le_antisymm (by linarith) hs0
    subst hs
    simp
  · have hDC : M * S ≤ D * C := by
      by_contra hcon
      rw [not_le] at hcon
      nlinarith [mul_pos hS (sub_pos.mpr hcon)]
    have h1 : M * s ≤ M * S := mul_le_mul_of_nonneg_left hsS hM
    have h2 : D * C ≤ D * c := mul_le_mul_of_nonneg_left hCc hD
    have h3 : 0 ≤ s * (D * c - M * s) := mul_nonneg hs0 (by linarith)
    nlinarith [h3]

theorem gain_of_nonneg {M D β h : ℝ} (hM : 0 ≤ M) (hD : 0 ≤ D) (h0 : 0 ≤ β) (hβ : β ≤ h)
    (hh : h ≤ π / 2) (hG : M * (1 - cos h) ≤ D * sin h) : M * (1 - cos β) ≤ sin β * D := by
  have hpi := Real.pi_pos
  have hsinβ : sin β = 2 * sin (β / 2) * cos (β / 2) := by
    rw [← Real.sin_two_mul]; congr 1; ring
  have hcosβ : 1 - cos β = 2 * sin (β / 2) ^ 2 := by
    have e0 : cos β = 2 * cos (β / 2) ^ 2 - 1 := by
      rw [← Real.cos_two_mul]; congr 1; ring
    have e := Real.sin_sq_add_cos_sq (β / 2)
    linarith
  have hsinh : sin h = 2 * sin (h / 2) * cos (h / 2) := by
    rw [← Real.sin_two_mul]; congr 1; ring
  have hcosh : 1 - cos h = 2 * sin (h / 2) ^ 2 := by
    have e0 : cos h = 2 * cos (h / 2) ^ 2 - 1 := by
      rw [← Real.cos_two_mul]; congr 1; ring
    have e := Real.sin_sq_add_cos_sq (h / 2)
    linarith
  have hs0 : 0 ≤ sin (β / 2) :=
    Real.sin_nonneg_of_nonneg_of_le_pi (by linarith) (by linarith)
  have hsS : sin (β / 2) ≤ sin (h / 2) :=
    Real.sin_le_sin_of_le_of_le_pi_div_two (by linarith) (by linarith) (by linarith)
  have hCc : cos (h / 2) ≤ cos (β / 2) :=
    Real.cos_le_cos_of_nonneg_of_le_pi (by linarith) (by linarith) (by linarith)
  rw [hcosh, hsinh] at hG
  have key := gain_alg hM hD hs0 hsS hCc (by linarith)
  rw [hcosβ, hsinβ]
  linarith

theorem gain_of_nonpos {M D β l : ℝ} (hM : 0 ≤ M) (hD : 0 ≤ D) (h0 : β ≤ 0) (hβ : l ≤ β)
    (hl : -(π / 2) ≤ l) (hG : M * (1 - cos l) ≤ -(D * sin l)) : M * (1 - cos β) ≤ sin β * (-D) := by
  have key := gain_of_nonneg (β := -β) (h := -l) hM hD (by linarith) (by linarith) (by linarith)
    (by rw [Real.cos_neg, Real.sin_neg, mul_neg]; exact hG)
  rw [Real.cos_neg, Real.sin_neg, neg_mul] at key
  rw [mul_neg]
  exact key

end Sq26.Leaf

#print axioms Sq26.Leaf.cos_two_arctan
#print axioms Sq26.Leaf.sin_two_arctan
#print axioms Sq26.Leaf.two_arctan_nonneg
#print axioms Sq26.Leaf.two_arctan_le
#print axioms Sq26.Leaf.two_arctan_mono
#print axioms Sq26.Leaf.cos_sub_quarter
#print axioms Sq26.Leaf.sin_sub_quarter
#print axioms Sq26.Leaf.cos_sub_half
#print axioms Sq26.Leaf.sin_sub_half
#print axioms Sq26.Leaf.inv_sqrt_two_lower
#print axioms Sq26.Leaf.inv_sqrt_two_upper
#print axioms Sq26.Leaf.sin_encl
#print axioms Sq26.Leaf.cos_lower_encl
#print axioms Sq26.Leaf.cos_upper_of_sin_lo_nonneg
#print axioms Sq26.Leaf.cos_upper_of_sin_hi_nonpos
#print axioms Sq26.Leaf.abs_lt_quarter_of_abs_sin_lt_cos
#print axioms Sq26.Leaf.gain_of_nonneg
#print axioms Sq26.Leaf.gain_of_nonpos
