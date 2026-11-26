/-
Core Lemma, part 1: facts about real numbers.

`lemmaA` is the algebraic content of Lemma A of LEMMA.md, `interval_order` is Lemma B, and
`stack` and `diag` are the chains of Steps 1 to 3 written for the parameter of a line.
-/
import Mathlib

namespace Sq26

namespace CoreLemma

namespace Pf

/-- Lemma A, algebraic form.  `x` and `y` are the two own coordinates of a point of a line in a
square, `K = cos γ` and `k = ± sin γ` are the direction cosines, `h0` is the signed distance from
the centre to the line.  If the point is between the two edges that the line crosses
(`|y| ≤ 1/2`) then it is strictly between the two other edge lines. -/
theorem lemmaA {x y K k h0 : ℝ} (hid : x * K = h0 + y * k) (hh : |h0| < (K - |k|) / 2)
    (hy : |y| ≤ 1 / 2) : |x| < 1 / 2 := by
  have hk := abs_nonneg k
  have hK : 0 < K := by
    have := abs_nonneg h0
    linarith
  obtain ⟨hh1, hh2⟩ := abs_lt.mp hh
  have hyk : |y * k| ≤ 1 / 2 * |k| := by
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_right hy hk
  obtain ⟨hyk1, hyk2⟩ := abs_le.mp hyk
  rw [abs_lt]
  constructor
  · by_contra hcon
    rw [not_lt] at hcon
    have h3 : x * K ≤ -(1 / 2) * K := mul_le_mul_of_nonneg_right hcon hK.le
    linarith
  · by_contra hcon
    rw [not_lt] at hcon
    have h3 : 1 / 2 * K ≤ x * K := mul_le_mul_of_nonneg_right hcon hK.le
    linarith

/-- Lemma B: two open intervals of the parameter of a line, the first made of points with the
property `P1` and the second of points with `P2`, where no point has both properties, are
ordered. -/
theorem interval_order {a1 b1 a2 b2 : ℝ} (P1 P2 : ℝ → Prop)
    (h1 : ∀ r, a1 < r → r < b1 → P1 r) (h2 : ∀ r, a2 < r → r < b2 → P2 r)
    (hd : ∀ r, P1 r → P2 r → False) (h11 : a1 < b1) (h22 : a2 < b2) (h12 : a1 < b2) :
    b1 ≤ a2 := by
  by_contra hcon
  rw [not_le] at hcon
  have hlo : max a1 a2 < min b1 b2 := by
    rw [max_lt_iff, lt_min_iff, lt_min_iff]
    exact ⟨⟨h11, h12⟩, ⟨hcon, h22⟩⟩
  have hr1 : max a1 a2 < (max a1 a2 + min b1 b2) / 2 := by linarith
  have hr2 : (max a1 a2 + min b1 b2) / 2 < min b1 b2 := by linarith
  exact hd _
    (h1 _ (lt_of_le_of_lt (le_max_left _ _) hr1) (lt_of_lt_of_le hr2 (min_le_left _ _)))
    (h2 _ (lt_of_le_of_lt (le_max_right _ _) hr1) (lt_of_lt_of_le hr2 (min_le_right _ _)))

/-- The open chord `|r K - q| < 1/2` as an interval of `r`. -/
theorem chord_mem {K q r : ℝ} (hK : 0 < K) (h1 : (q - 1 / 2) / K < r) (h2 : r < (q + 1 / 2) / K) :
    |r * K - q| < 1 / 2 := by
  rw [div_lt_iff₀ hK] at h1
  rw [lt_div_iff₀ hK] at h2
  rw [abs_lt]
  constructor <;> linarith

/-- Steps 2 and 3 for the parameter of the line.  The points with `0 < r < 1` are interior points
of `B`.  The second square has own coordinates `x r` (across) and `y r = N + (1/2 - r) K` (along)
at the point with parameter `r`, the line traverses it (`hx`, `hh`), and the midpoint of its chord
comes after that of `B` (`0 < N`).  Then the closed second square contains a point of the line with
parameter at least 2. -/
theorem stack {K k h0 N : ℝ} (x y : ℝ → ℝ) (inB : ℝ → Prop)
    (hy : ∀ r, y r = N + (1 / 2 - r) * K) (hx : ∀ r, x r * K = h0 + y r * k)
    (hh : |h0| < (K - |k|) / 2) (hK1 : K ≤ 1) (hN : 0 < N)
    (hB : ∀ r, 0 < r → r < 1 → inB r)
    (hd : ∀ r, inB r → |x r| < 1 / 2 → |y r| < 1 / 2 → False) :
    ∃ r, 2 ≤ r ∧ |x r| ≤ 1 / 2 ∧ |y r| ≤ 1 / 2 := by
  have hK : 0 < K := by
    have := abs_nonneg h0
    have := abs_nonneg k
    linarith
  have hyabs : ∀ r, |y r| = |(r - 1 / 2) * K - N| := by
    intro r
    rw [hy r, ← abs_neg]
    congr 1
    ring
  have hA : ∀ r, 1 / 2 + (N - 1 / 2) / K < r → r < 1 / 2 + (N + 1 / 2) / K →
      (|x r| < 1 / 2 ∧ |y r| < 1 / 2) := by
    intro r hr1 hr2
    have hyr : |y r| < 1 / 2 := by
      rw [hyabs r]
      exact chord_mem hK (by linarith) (by linarith)
    exact ⟨lemmaA (hx r) hh hyr.le, hyr⟩
  have hdiv : (N - 1 / 2) / K < (N + 1 / 2) / K := by
    apply div_lt_div_of_pos_right _ hK
    linarith
  have hb2 : 0 < 1 / 2 + (N + 1 / 2) / K := by
    have : 0 < (N + 1 / 2) / K := div_pos (by linarith) hK
    linarith
  have hord : (1 : ℝ) ≤ 1 / 2 + (N - 1 / 2) / K :=
    interval_order inB (fun r => |x r| < 1 / 2 ∧ |y r| < 1 / 2) hB hA
      (fun r h1 h2 => hd r h1 h2.1 h2.2) one_pos (by linarith) hb2
  have hN2 : K / 2 ≤ N - 1 / 2 := by
    have h3 : 1 / 2 ≤ (N - 1 / 2) / K := by linarith
    rw [le_div_iff₀ hK] at h3
    linarith
  have hyend : y (1 / 2 + (N + 1 / 2) / K) = -(1 / 2) := by
    rw [hy]
    field_simp
    ring
  have hyle : |y (1 / 2 + (N + 1 / 2) / K)| ≤ 1 / 2 := by
    rw [hyend, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
  refine ⟨1 / 2 + (N + 1 / 2) / K, ?_, ?_, hyle⟩
  · have h4 : 3 / 2 ≤ (N + 1 / 2) / K := by
      rw [le_div_iff₀ hK]
      nlinarith
    linarith
  · exact (lemmaA (hx _) hh hyle).le

/-- Step 1 for the parameter of the diagonal line.  The points with `-1 < r < 0` are interior
points of `B`; `uT`, `vT` and `uZ`, `vZ` are the own coordinates of the point with parameter `r`
in the arm `T` and in the centre square `Z`.  The conclusion is `r_Z ≥ sec ψ + (sec φ)/2` in the
weaker form `q_Z ≥ cos φ + 1/2`. -/
theorem diag {cψ sψ cφ sφ qT qZ hT hZ : ℝ} (uT vT uZ vZ : ℝ → ℝ) (inB : ℝ → Prop)
    (huT : ∀ r, uT r = r * cψ - qT) (hvT : ∀ r, vT r * cψ = hT + uT r * sψ)
    (huZ : ∀ r, uZ r = r * cφ - qZ) (hvZ : ∀ r, vZ r * cφ = hZ + uZ r * sφ)
    (hhT : |hT| < (cψ - |sψ|) / 2) (hhZ : |hZ| < (cφ - |sφ|) / 2)
    (hcψ1 : cψ ≤ 1)
    (hqT : 0 < qT) (hq : 0 < qZ * cψ - qT * cφ)
    (hB : ∀ r, -1 < r → r < 0 → inB r)
    (hBT : ∀ r, inB r → |uT r| < 1 / 2 → |vT r| < 1 / 2 → False)
    (hTZ : ∀ r, |uT r| < 1 / 2 → |vT r| < 1 / 2 → |uZ r| < 1 / 2 → |vZ r| < 1 / 2 → False) :
    cφ + 1 / 2 ≤ qZ := by
  have hcψ : 0 < cψ := by
    have := abs_nonneg hT
    have := abs_nonneg sψ
    linarith
  have hcφ : 0 < cφ := by
    have := abs_nonneg hZ
    have := abs_nonneg sφ
    linarith
  have hT' : ∀ r, (qT - 1 / 2) / cψ < r → r < (qT + 1 / 2) / cψ →
      (|uT r| < 1 / 2 ∧ |vT r| < 1 / 2) := by
    intro r hr1 hr2
    have hu : |uT r| < 1 / 2 := by
      rw [huT r]
      exact chord_mem hcψ hr1 hr2
    exact ⟨hu, lemmaA (hvT r) hhT hu.le⟩
  have hZ' : ∀ r, (qZ - 1 / 2) / cφ < r → r < (qZ + 1 / 2) / cφ →
      (|uZ r| < 1 / 2 ∧ |vZ r| < 1 / 2) := by
    intro r hr1 hr2
    have hu : |uZ r| < 1 / 2 := by
      rw [huZ r]
      exact chord_mem hcφ hr1 hr2
    exact ⟨hu, lemmaA (hvZ r) hhZ hu.le⟩
  have hTint : (qT - 1 / 2) / cψ < (qT + 1 / 2) / cψ := by
    apply div_lt_div_of_pos_right _ hcψ
    linarith
  have hZint : (qZ - 1 / 2) / cφ < (qZ + 1 / 2) / cφ := by
    apply div_lt_div_of_pos_right _ hcφ
    linarith
  have hTpos : 0 < (qT + 1 / 2) / cψ := div_pos (by linarith) hcψ
  -- the apex comes before the chord of the arm
  have h1 : (0 : ℝ) ≤ (qT - 1 / 2) / cψ :=
    interval_order inB (fun r => |uT r| < 1 / 2 ∧ |vT r| < 1 / 2) hB hT'
      (fun r h1 h2 => hBT r h1 h2.1 h2.2) (by norm_num) hTint (by linarith)
  have hqT2 : 1 / 2 ≤ qT := by
    rw [le_div_iff₀ hcψ] at h1
    linarith
  -- the chord of the arm comes before the chord of the centre square
  have h12 : (qT - 1 / 2) / cψ < (qZ + 1 / 2) / cφ := by
    rw [div_lt_div_iff₀ hcψ hcφ]
    nlinarith
  have h2 : (qT + 1 / 2) / cψ ≤ (qZ - 1 / 2) / cφ :=
    interval_order (fun r => |uT r| < 1 / 2 ∧ |vT r| < 1 / 2)
      (fun r => |uZ r| < 1 / 2 ∧ |vZ r| < 1 / 2) hT' hZ'
      (fun r h1 h2 => hTZ r h1.1 h1.2 h2.1 h2.2) hTint hZint h12
  rw [div_le_div_iff₀ hcψ hcφ] at h2
  nlinarith

end Pf

end CoreLemma

end Sq26
