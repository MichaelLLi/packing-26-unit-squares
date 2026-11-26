import Sq26Lean.Checker.Defs

/-!
Soundness of the checker, part B1 (helper 4): test (i) of SPEC.md Section 3.

A vertex that passes `innerVertOk` lies in the closed unit square (centred at the origin) of
every angle of the bin.
-/

namespace SqCheck

/-- For a unit vector `e = α A + β B` (`A`, `B` unit vectors with `A · B = d`, `0 < d ≤ 1`):
`e · A = α + β d` lies between `d` and `1`. -/
private theorem iv_ab {α β d : ℝ} (hα : 0 ≤ α) (hβ : 0 ≤ β) (hd0 : 0 < d) (hd1 : d ≤ 1)
    (hN : α * α + β * β + 2 * α * β * d = 1) : α + β * d ≤ 1 ∧ d ≤ α + β * d := by
  have hdd : 0 ≤ 1 - d * d := by nlinarith
  constructor
  · have h1 : 0 ≤ β * β * (1 - d * d) := mul_nonneg (mul_nonneg hβ hβ) hdd
    have h2 : (α + β * d) * (α + β * d) ≤ 1 := by linarith
    nlinarith
  · by_contra hc
    have hc := not_le.mp hc
    by_cases hb : 1 ≤ β
    · have := mul_nonneg (sub_nonneg.mpr hb) hd0.le
      linarith
    · have hb := not_le.mp hb
      have hbb : 0 ≤ 1 - β * β := by
        have := mul_nonneg hβ (sub_nonneg.mpr hb.le)
        linarith
      have h2 : 0 < (d - (α + β * d)) * (d + α + d * β) :=
        mul_pos (by linarith) (by have := mul_nonneg hd0.le hβ; linarith)
      have h3 : 0 ≤ (1 - β * β) * (1 - d * d) := mul_nonneg hbb hdd
      linarith

/-- The real statement behind test (i), for unit vectors `A = (a1, a2)`, `B = (b1, b2)`. -/
private theorem iv_key {a1 a2 b1 b2 α β x y : ℝ} (hA : a1 * a1 + a2 * a2 = 1)
    (hB : b1 * b1 + b2 * b2 = 1) (hD : 0 < a1 * b2 - a2 * b1) (hd : 0 < a1 * b1 + a2 * b2)
    (hα : 0 ≤ α) (hβ : 0 ≤ β)
    (hE : (α * a1 + β * b1) * (α * a1 + β * b1) + (α * a2 + β * b2) * (α * a2 + β * b2) = 1)
    (hcone : 0 ≤ a1 * y - a2 * x → 0 ≤ x * b2 - y * b1 → x * x + y * y ≤ 1 / 4)
    (hout : ¬(0 ≤ a1 * y - a2 * x ∧ 0 ≤ x * b2 - y * b1) →
      a1 * x + a2 * y ≤ 1 / 2 ∧ b1 * x + b2 * y ≤ 1 / 2) :
    (α * a1 + β * b1) * x + (α * a2 + β * b2) * y ≤ 1 / 2 := by
  by_cases hc : 0 ≤ a1 * y - a2 * x ∧ 0 ≤ x * b2 - y * b1
  · have hP := hcone hc.1 hc.2
    have key : ((α * a1 + β * b1) * x + (α * a2 + β * b2) * y) *
        ((α * a1 + β * b1) * x + (α * a2 + β * b2) * y) +
        ((α * a1 + β * b1) * y - (α * a2 + β * b2) * x) *
        ((α * a1 + β * b1) * y - (α * a2 + β * b2) * x) =
        ((α * a1 + β * b1) * (α * a1 + β * b1) + (α * a2 + β * b2) * (α * a2 + β * b2)) *
          (x * x + y * y) := by ring
    rw [hE, one_mul] at key
    have hw := mul_self_nonneg ((α * a1 + β * b1) * y - (α * a2 + β * b2) * x)
    generalize (α * a1 + β * b1) * x + (α * a2 + β * b2) * y = u at key ⊢
    nlinarith
  · obtain ⟨hAP, hBP⟩ := hout hc
    have hdD : (a1 * b1 + a2 * b2) * (a1 * b1 + a2 * b2) +
        (a1 * b2 - a2 * b1) * (a1 * b2 - a2 * b1) = 1 := by
      have : (a1 * b1 + a2 * b2) * (a1 * b1 + a2 * b2) +
          (a1 * b2 - a2 * b1) * (a1 * b2 - a2 * b1) =
          (a1 * a1 + a2 * a2) * (b1 * b1 + b2 * b2) := by ring
      rw [this, hA, hB, one_mul]
    have hd1 : a1 * b1 + a2 * b2 ≤ 1 := by
      have := mul_self_nonneg (a1 * b2 - a2 * b1)
      nlinarith
    have hN : α * α + β * β + 2 * α * β * (a1 * b1 + a2 * b2) = 1 := by
      linear_combination hE - α * α * hA - β * β * hB
    have hN' : β * β + α * α + 2 * β * α * (a1 * b1 + a2 * b2) = 1 := by linarith
    obtain ⟨hEA1, hEAd⟩ := iv_ab hα hβ hd hd1 hN
    obtain ⟨hEB1, hEBd⟩ := iv_ab hβ hα hd hd1 hN'
    -- `D P = m A + n B` with `m = x b2 - y b1`, `n = a1 y - a2 x`
    have hEP : ((α * a1 + β * b1) * x + (α * a2 + β * b2) * y) * (a1 * b2 - a2 * b1) =
        (x * b2 - y * b1) * (α + β * (a1 * b1 + a2 * b2)) +
        (a1 * y - a2 * x) * (β + α * (a1 * b1 + a2 * b2)) := by
      linear_combination ((x * b2 - y * b1) * α) * hA + ((a1 * y - a2 * x) * β) * hB
    have hAPD : (a1 * x + a2 * y) * (a1 * b2 - a2 * b1) =
        (x * b2 - y * b1) + (a1 * y - a2 * x) * (a1 * b1 + a2 * b2) := by
      linear_combination (x * b2 - y * b1) * hA
    have hBPD : (b1 * x + b2 * y) * (a1 * b2 - a2 * b1) =
        (x * b2 - y * b1) * (a1 * b1 + a2 * b2) + (a1 * y - a2 * x) := by
      linear_combination (a1 * y - a2 * x) * hB
    generalize (α * a1 + β * b1) * x + (α * a2 + β * b2) * y = eP at hEP ⊢
    generalize a1 * x + a2 * y = AP at hAPD hAP
    generalize b1 * x + b2 * y = BP at hBPD hBP
    generalize x * b2 - y * b1 = m at hEP hAPD hBPD hc
    generalize a1 * y - a2 * x = n at hEP hAPD hBPD hc
    generalize a1 * b1 + a2 * b2 = d at *
    generalize a1 * b2 - a2 * b1 = D at *
    by_cases hm : 0 ≤ m
    · have hn : n < 0 := by
        by_contra hn
        exact hc ⟨not_lt.mp hn, hm⟩
      have t1 := mul_nonneg hm (sub_nonneg.mpr hEA1)
      have t2 := mul_nonneg (neg_nonneg.mpr hn.le) (sub_nonneg.mpr hEBd)
      have : eP * D ≤ AP * D := by linarith
      have := le_of_mul_le_mul_right this hD
      linarith
    · have hm := not_le.mp hm
      by_cases hn : 0 ≤ n
      · have t1 := mul_nonneg (neg_nonneg.mpr hm.le) (sub_nonneg.mpr hEAd)
        have t2 := mul_nonneg hn (sub_nonneg.mpr hEB1)
        have : eP * D ≤ BP * D := by linarith
        have := le_of_mul_le_mul_right this hD
        linarith
      · have hn := not_le.mp hn
        have t1 := mul_nonneg (neg_nonneg.mpr hm.le) (by linarith : (0 : ℝ) ≤ α + β * d)
        have t2 := mul_nonneg (neg_nonneg.mpr hn.le) (by linarith : (0 : ℝ) ≤ β + α * d)
        have : eP * D ≤ 0 * D := by linarith
        have := le_of_mul_le_mul_right this hD
        linarith

/-- Test (i) for one pair of integer end vectors `ea`, `eb` of lengths `ra`, `rb`. -/
private theorem iv_int {ea eb : ℤ × ℤ} {ra rb : ℤ} (hra : 0 < ra) (hrb : 0 < rb)
    (hna : ea.1 * ea.1 + ea.2 * ea.2 = ra * ra) (hnb : eb.1 * eb.1 + eb.2 * eb.2 = rb * rb)
    (hcr : 0 < ea.1 * eb.2 - ea.2 * eb.1) (hdot : 0 < ea.1 * eb.1 + ea.2 * eb.2)
    {p : Pt} (hp : 0 < p.d)
    (htest : (if ea.1 * p.y - ea.2 * p.x ≥ 0 && p.x * eb.2 - p.y * eb.1 ≥ 0 then
        decide (4 * (p.x * p.x + p.y * p.y) ≤ p.d * p.d)
      else
        decide (2 * (ea.1 * p.x + ea.2 * p.y) ≤ ra * p.d) &&
          decide (2 * (eb.1 * p.x + eb.2 * p.y) ≤ rb * p.d)) = true)
    {α β : ℝ} (hα : 0 ≤ α) (hβ : 0 ≤ β)
    (hE : (α * ((ea.1 : ℝ) / ra) + β * ((eb.1 : ℝ) / rb)) *
        (α * ((ea.1 : ℝ) / ra) + β * ((eb.1 : ℝ) / rb)) +
        (α * ((ea.2 : ℝ) / ra) + β * ((eb.2 : ℝ) / rb)) *
        (α * ((ea.2 : ℝ) / ra) + β * ((eb.2 : ℝ) / rb)) = 1) :
    (α * ((ea.1 : ℝ) / ra) + β * ((eb.1 : ℝ) / rb)) * ((p.x : ℝ) / p.d) +
      (α * ((ea.2 : ℝ) / ra) + β * ((eb.2 : ℝ) / rb)) * ((p.y : ℝ) / p.d) ≤ 1 / 2 := by
  have hT : (0 ≤ ea.1 * p.y - ea.2 * p.x ∧ 0 ≤ p.x * eb.2 - p.y * eb.1 →
        4 * (p.x * p.x + p.y * p.y) ≤ p.d * p.d) ∧
      (¬(0 ≤ ea.1 * p.y - ea.2 * p.x ∧ 0 ≤ p.x * eb.2 - p.y * eb.1) →
        2 * (ea.1 * p.x + ea.2 * p.y) ≤ ra * p.d ∧ 2 * (eb.1 * p.x + eb.2 * p.y) ≤ rb * p.d) := by
    by_cases hc : (0 ≤ ea.1 * p.y - ea.2 * p.x ∧ 0 ≤ p.x * eb.2 - p.y * eb.1)
    · have hb : (decide (ea.1 * p.y - ea.2 * p.x ≥ 0) &&
          decide (p.x * eb.2 - p.y * eb.1 ≥ 0)) = true := by
        simp only [Bool.and_eq_true, decide_eq_true_eq, ge_iff_le]
        exact hc
      rw [ite_eq_left_of_eq_true _ _ (eq_true hb)] at htest
      exact ⟨fun _ => of_decide_eq_true htest, fun h => absurd hc h⟩
    · have hb : ¬((decide (ea.1 * p.y - ea.2 * p.x ≥ 0) &&
          decide (p.x * eb.2 - p.y * eb.1 ≥ 0)) = true) := by
        intro hb
        simp only [Bool.and_eq_true, decide_eq_true_eq, ge_iff_le] at hb
        exact hc hb
      rw [ite_eq_right_of_eq_false _ _ (eq_false hb)] at htest
      simp only [Bool.and_eq_true, decide_eq_true_eq] at htest
      exact ⟨fun h => absurd h hc, fun _ => htest⟩
  obtain ⟨hT1, hT2⟩ := hT
  have hRa : (0 : ℝ) < ra := by exact_mod_cast hra
  have hRb : (0 : ℝ) < rb := by exact_mod_cast hrb
  have hPd : (0 : ℝ) < p.d := by exact_mod_cast hp
  have hnaR : (ea.1 : ℝ) * ea.1 + ea.2 * ea.2 = ra * ra := by exact_mod_cast hna
  have hnbR : (eb.1 : ℝ) * eb.1 + eb.2 * eb.2 = rb * rb := by exact_mod_cast hnb
  have hcrR : (0 : ℝ) < ea.1 * eb.2 - ea.2 * eb.1 := by exact_mod_cast hcr
  have hdotR : (0 : ℝ) < ea.1 * eb.1 + ea.2 * eb.2 := by exact_mod_cast hdot
  have e1 : (ea.1 : ℝ) / ra * ((p.y : ℝ) / p.d) - (ea.2 : ℝ) / ra * ((p.x : ℝ) / p.d) =
      ((ea.1 : ℝ) * p.y - ea.2 * p.x) / (ra * p.d) := by
    field_simp
  have e2 : (p.x : ℝ) / p.d * ((eb.2 : ℝ) / rb) - (p.y : ℝ) / p.d * ((eb.1 : ℝ) / rb) =
      ((p.x : ℝ) * eb.2 - p.y * eb.1) / (rb * p.d) := by
    field_simp
  have hRaP := mul_pos hRa hPd
  have hRbP := mul_pos hRb hPd
  have c1 : (0 ≤ (ea.1 : ℝ) / ra * ((p.y : ℝ) / p.d) - (ea.2 : ℝ) / ra * ((p.x : ℝ) / p.d)) ↔
      0 ≤ ea.1 * p.y - ea.2 * p.x := by
    rw [e1, le_div_iff₀ hRaP, zero_mul]
    exact_mod_cast Iff.rfl
  have c2 : (0 ≤ (p.x : ℝ) / p.d * ((eb.2 : ℝ) / rb) - (p.y : ℝ) / p.d * ((eb.1 : ℝ) / rb)) ↔
      0 ≤ p.x * eb.2 - p.y * eb.1 := by
    rw [e2, le_div_iff₀ hRbP, zero_mul]
    exact_mod_cast Iff.rfl
  refine iv_key (a1 := (ea.1 : ℝ) / ra) (a2 := (ea.2 : ℝ) / ra) (b1 := (eb.1 : ℝ) / rb)
    (b2 := (eb.2 : ℝ) / rb) ?_ ?_ ?_ ?_ hα hβ hE ?_ ?_
  · rw [div_mul_div_comm, div_mul_div_comm, ← add_div, hnaR, div_self (ne_of_gt (mul_pos hRa hRa))]
  · rw [div_mul_div_comm, div_mul_div_comm, ← add_div, hnbR, div_self (ne_of_gt (mul_pos hRb hRb))]
  · have : (ea.1 : ℝ) / ra * ((eb.2 : ℝ) / rb) - (ea.2 : ℝ) / ra * ((eb.1 : ℝ) / rb) =
        ((ea.1 : ℝ) * eb.2 - ea.2 * eb.1) / (ra * rb) := by field_simp
    rw [this]
    exact div_pos hcrR (mul_pos hRa hRb)
  · have : (ea.1 : ℝ) / ra * ((eb.1 : ℝ) / rb) + (ea.2 : ℝ) / ra * ((eb.2 : ℝ) / rb) =
        ((ea.1 : ℝ) * eb.1 + ea.2 * eb.2) / (ra * rb) := by field_simp
    rw [this]
    exact div_pos hdotR (mul_pos hRa hRb)
  · intro h1 h2
    have hi := hT1 ⟨c1.mp h1, c2.mp h2⟩
    have hR : (4 : ℝ) * (p.x * p.x + p.y * p.y) ≤ p.d * p.d := by exact_mod_cast hi
    rw [div_mul_div_comm, div_mul_div_comm, ← add_div, div_le_iff₀ (mul_pos hPd hPd)]
    linarith
  · intro hc
    have hci : ¬(0 ≤ ea.1 * p.y - ea.2 * p.x ∧ 0 ≤ p.x * eb.2 - p.y * eb.1) :=
      fun h => hc ⟨c1.mpr h.1, c2.mpr h.2⟩
    obtain ⟨hi1, hi2⟩ := hT2 hci
    have hR1 : (2 : ℝ) * (ea.1 * p.x + ea.2 * p.y) ≤ ra * p.d := by exact_mod_cast hi1
    have hR2 : (2 : ℝ) * (eb.1 * p.x + eb.2 * p.y) ≤ rb * p.d := by exact_mod_cast hi2
    constructor
    · rw [div_mul_div_comm, div_mul_div_comm, ← add_div, div_le_iff₀ hRaP]
      linarith
    · rw [div_mul_div_comm, div_mul_div_comm, ← add_div, div_le_iff₀ hRbP]
      linarith

theorem innerVertOk_sound {ua ub : ℤ × ℤ} {ra rb : ℤ} (hbin : BinOK ua ub ra rb) {p : Pt}
    (hp : 0 < p.d) (h : innerVertOk ua ub ra rb p = true) {C S : ℝ} (hCS : C * C + S * S = 1)
    (hin : InBin ua ub ra rb C S) :
    |p.toR.1 * C + p.toR.2 * S| ≤ 1 / 2 ∧ |-p.toR.1 * S + p.toR.2 * C| ≤ 1 / 2 := by
  obtain ⟨α, β, hα, hβ, -, rfl, rfl⟩ := hin
  unfold innerVertOk at h
  rw [List.all_eq_true] at h
  have h0 := h 0 (by simp)
  have h1 := h 1 (by simp)
  have h2 := h 2 (by simp)
  have h3 := h 3 (by simp)
  have na := hbin.norm_a
  have nb := hbin.norm_b
  have cr := hbin.cross_pos
  have dt := hbin.dot_pos
  show |(p.x : ℝ) / p.d * _ + (p.y : ℝ) / p.d * _| ≤ 1 / 2 ∧
    |-((p.x : ℝ) / p.d) * _ + (p.y : ℝ) / p.d * _| ≤ 1 / 2
  have v0 := iv_int (ea := ua) (eb := ub) hbin.ra_pos hbin.rb_pos na nb cr dt hp h0 hα hβ hCS
  have v1 := iv_int (ea := (-ua.2, ua.1)) (eb := (-ub.2, ub.1)) hbin.ra_pos hbin.rb_pos
    (by show (-ua.2) * (-ua.2) + ua.1 * ua.1 = ra * ra; linarith)
    (by show (-ub.2) * (-ub.2) + ub.1 * ub.1 = rb * rb; linarith)
    (by show 0 < (-ua.2) * ub.1 - ua.1 * (-ub.2); linarith)
    (by show 0 < (-ua.2) * (-ub.2) + ua.1 * ub.1; linarith) hp h1 hα hβ
    (by push_cast; linear_combination hCS)
  have v2 := iv_int (ea := (-ua.1, -ua.2)) (eb := (-ub.1, -ub.2)) hbin.ra_pos hbin.rb_pos
    (by show (-ua.1) * (-ua.1) + (-ua.2) * (-ua.2) = ra * ra; linarith)
    (by show (-ub.1) * (-ub.1) + (-ub.2) * (-ub.2) = rb * rb; linarith)
    (by show 0 < (-ua.1) * (-ub.2) - (-ua.2) * (-ub.1); linarith)
    (by show 0 < (-ua.1) * (-ub.1) + (-ua.2) * (-ub.2); linarith) hp h2 hα hβ
    (by push_cast; linear_combination hCS)
  have v3 := iv_int (ea := (ua.2, -ua.1)) (eb := (ub.2, -ub.1)) hbin.ra_pos hbin.rb_pos
    (by show ua.2 * ua.2 + (-ua.1) * (-ua.1) = ra * ra; linarith)
    (by show ub.2 * ub.2 + (-ub.1) * (-ub.1) = rb * rb; linarith)
    (by show 0 < ua.2 * (-ub.1) - (-ua.1) * ub.2; linarith)
    (by show 0 < ua.2 * ub.2 + (-ua.1) * (-ub.1); linarith) hp h3 hα hβ
    (by push_cast; linear_combination hCS)
  push_cast at v1 v2 v3
  rw [abs_le, abs_le]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · linear_combination v2
  · linear_combination v0
  · linear_combination v3
  · linear_combination v1

end SqCheck
