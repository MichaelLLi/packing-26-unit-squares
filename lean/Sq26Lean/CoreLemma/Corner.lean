/-
Core Lemma, part 2: one corner in its own frame.

The container corner is at `(x0, y0)`, the walls through it are `{X = x0}` and `{Y = y0}`, and
the squares are given by their frame poses.  `corner_west` and `corner_east` are Steps 1 to 4 of
the proof of Theorem 1 in LEMMA.md.
-/
import Sq26Lean.CoreLemma.Defs
import Sq26Lean.CoreLemma.Abstract

noncomputable section

namespace Sq26

namespace CoreLemma

namespace Pf

open Real

/-! ### Trigonometric preliminaries -/

theorem sqrt_two_inv_mul_self : (Real.sqrt 2)⁻¹ * (Real.sqrt 2)⁻¹ = 1 / 2 := by
  rw [← mul_inv, Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
  norm_num

theorem sqrt_two_inv_pos : 0 < (Real.sqrt 2)⁻¹ :=
  inv_pos.mpr (Real.sqrt_pos.mpr (by norm_num))

theorem sqrt_two_half : Real.sqrt 2 / 2 = (Real.sqrt 2)⁻¹ := by
  have h2 : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)
  have h : Real.sqrt 2 * (Real.sqrt 2 / 2) = 1 := by linarith
  exact (inv_eq_of_mul_eq_one_right h).symm

theorem cos_quarter_add (x : ℝ) : cos (π / 4 + x) = (Real.sqrt 2)⁻¹ * (cos x - sin x) := by
  rw [cos_add, cos_pi_div_four, sin_pi_div_four, sqrt_two_half]
  ring

theorem sin_quarter_add (x : ℝ) : sin (π / 4 + x) = (Real.sqrt 2)⁻¹ * (cos x + sin x) := by
  rw [sin_add, cos_pi_div_four, sin_pi_div_four, sqrt_two_half]
  ring

/-- The gain condition (G) with `|s - s'| < 1` forces `cos β ≥ 4/5`, hence `|sin β| < cos β`. -/
theorem abs_sin_lt_cos_of_gain {cβ sβ m s s' : ℝ} (hcs : cβ ^ 2 + sβ ^ 2 = 1) (hm : 1 ≤ m)
    (hs : -1 < s - s') (hs' : s - s' < 1) (hG : (m + 2) * (1 - cβ) ≤ sβ * (s - s')) :
    |sβ| < cβ := by
  have hc1 : cβ ≤ 1 := by nlinarith [sq_nonneg sβ]
  have h2 : sβ * (s - s') ≤ |sβ| := by
    have h3 : |s - s'| ≤ 1 := abs_le.mpr ⟨by linarith, by linarith⟩
    calc sβ * (s - s') ≤ |sβ * (s - s')| := le_abs_self _
      _ = |sβ| * |s - s'| := abs_mul _ _
      _ ≤ |sβ| * 1 := mul_le_mul_of_nonneg_left h3 (abs_nonneg _)
      _ = |sβ| := mul_one _
  have h1 : 3 * (1 - cβ) ≤ |sβ| := by
    nlinarith [mul_nonneg (sub_nonneg.mpr hm) (sub_nonneg.mpr hc1)]
  have h3 : (3 * (1 - cβ)) ^ 2 ≤ sβ ^ 2 := by
    rw [← sq_abs sβ]
    exact pow_le_pow_left₀ (by linarith) h1 2
  have h4 : 4 / 5 ≤ cβ := by
    by_contra hcon
    rw [not_le] at hcon
    nlinarith [mul_pos (show 0 < 1 - cβ by linarith) (show 0 < 4 / 5 - cβ by linarith)]
  have h5 : |sβ| ≤ 3 / 5 := by
    rw [abs_le]
    constructor <;> nlinarith
  linarith

/-! ### Points given by own coordinates in the inner square -/

/-- The point `b + x e(β) + y f(β)`: the point with own coordinates `(x, y)` in the square `B`. -/
def ownPt (B : FPose) (x y : ℝ) : Pt :=
  (B.X + x * cos B.dev - y * sin B.dev, B.Y + x * sin B.dev + y * cos B.dev)

theorem ucoord_ownPt (B : FPose) (x y : ℝ) : ucoord B.ctr B.dev (ownPt B x y) = x := by
  simp only [ucoord, ownPt, FPose.ctr]
  linear_combination x * cos_sq_add_sin_sq B.dev

theorem vcoord_ownPt (B : FPose) (x y : ℝ) : vcoord B.ctr B.dev (ownPt B x y) = y := by
  simp only [vcoord, ownPt, FPose.ctr]
  linear_combination y * cos_sq_add_sin_sq B.dev

theorem ucoord_ownPt_other (B A : FPose) (x y : ℝ) :
    ucoord A.ctr A.dev (ownPt B x y) =
      (B.X - A.X) * cos A.dev + (B.Y - A.Y) * sin A.dev
        + x * cos (B.dev - A.dev) - y * sin (B.dev - A.dev) := by
  simp only [ucoord, ownPt, FPose.ctr, cos_sub, sin_sub]
  ring

theorem vcoord_ownPt_other (B A : FPose) (x y : ℝ) :
    vcoord A.ctr A.dev (ownPt B x y) =
      -(B.X - A.X) * sin A.dev + (B.Y - A.Y) * cos A.dev
        + x * sin (B.dev - A.dev) + y * cos (B.dev - A.dev) := by
  simp only [vcoord, ownPt, FPose.ctr, cos_sub, sin_sub]
  ring

theorem cos_rot (α β : ℝ) : cos α * cos (β - α) - sin α * sin (β - α) = cos β := by
  rw [← cos_add]
  congr 1
  ring

theorem sin_rot (α β : ℝ) : sin α * cos (β - α) + cos α * sin (β - α) = sin β := by
  rw [← sin_add]
  congr 1
  ring

/-- The identity of Lemma A for a line parallel to `f(β)` (Step 2): the distance from the centre
of `A` to the line is `d + x`. -/
theorem lemmaA_id_vert (B A : FPose) (x y : ℝ) :
    ucoord A.ctr A.dev (ownPt B x y) * cos (B.dev - A.dev) =
      ((B.X - A.X) * cos B.dev + (B.Y - A.Y) * sin B.dev + x)
        + vcoord A.ctr A.dev (ownPt B x y) * (-sin (B.dev - A.dev)) := by
  rw [ucoord_ownPt_other, vcoord_ownPt_other]
  linear_combination (B.X - A.X) * cos_rot A.dev B.dev + (B.Y - A.Y) * sin_rot A.dev B.dev
    + x * cos_sq_add_sin_sq (B.dev - A.dev)

/-- The identity of Lemma A for a line parallel to `e(β)` (Step 3): the distance from the centre
of `C` to the line is `d' + y`. -/
theorem lemmaA_id_hor (B C : FPose) (x y : ℝ) :
    vcoord C.ctr C.dev (ownPt B x y) * cos (B.dev - C.dev) =
      (-(B.X - C.X) * sin B.dev + (B.Y - C.Y) * cos B.dev + y)
        + ucoord C.ctr C.dev (ownPt B x y) * sin (B.dev - C.dev) := by
  rw [ucoord_ownPt_other, vcoord_ownPt_other]
  linear_combination -(B.X - C.X) * sin_rot C.dev B.dev + (B.Y - C.Y) * cos_rot C.dev B.dev
    + y * cos_sq_add_sin_sq (B.dev - C.dev)

/-! ### Step 1: the diagonal chain -/

/-- The point `p + r w₀` of the diagonal line through the apex `p` of `B`. -/
def diagPt (B : FPose) (r : ℝ) : Pt :=
  (B.X + (cos B.dev - sin B.dev) / 2 + r / Real.sqrt 2,
    B.Y + (sin B.dev + cos B.dev) / 2 + r / Real.sqrt 2)

theorem ucoord_diagPt (B S : FPose) (r : ℝ) :
    ucoord S.ctr (π / 4 + S.dev) (diagPt B r) = r * cos S.dev - qPar B S := by
  simp only [ucoord, diagPt, FPose.ctr, qPar, apexU, apexV, FPose.U, FPose.V, cos_quarter_add,
    sin_quarter_add]
  simp only [div_eq_mul_inv]
  linear_combination (2 * r * cos S.dev) * sqrt_two_inv_mul_self

theorem vcoord_diagPt (B S : FPose) (r : ℝ) :
    vcoord S.ctr (π / 4 + S.dev) (diagPt B r) * cos S.dev =
      (apexV B - S.V) + ucoord S.ctr (π / 4 + S.dev) (diagPt B r) * (-sin S.dev) := by
  simp only [ucoord, vcoord, diagPt, FPose.ctr, apexV, FPose.V, cos_quarter_add,
    sin_quarter_add]
  simp only [div_eq_mul_inv]
  linear_combination ((Real.sqrt 2)⁻¹ * (B.Y - B.X + sin B.dev - S.Y + S.X))
    * cos_sq_add_sin_sq S.dev

/-- The points of the diagonal line just before the apex are interior points of `B`. -/
theorem diagPt_mem (B : FPose) (hβ : |sin B.dev| < cos B.dev) {r : ℝ} (h1 : -1 < r) (h2 : r < 0) :
    diagPt B r ∈ openSquare B.ctr B.dev := by
  obtain ⟨hs1, hs2⟩ := abs_lt.mp hβ
  have hcs := cos_sq_add_sin_sq B.dev
  have hι0 := sqrt_two_inv_pos
  have hιι := sqrt_two_inv_mul_self
  have hu : ucoord B.ctr B.dev (diagPt B r) =
      1 / 2 + r * ((Real.sqrt 2)⁻¹ * (cos B.dev + sin B.dev)) := by
    simp only [ucoord, diagPt, FPose.ctr, div_eq_mul_inv]
    linear_combination (1 / 2 : ℝ) * hcs
  have hv : vcoord B.ctr B.dev (diagPt B r) =
      1 / 2 + r * ((Real.sqrt 2)⁻¹ * (cos B.dev - sin B.dev)) := by
    simp only [vcoord, diagPt, FPose.ctr, div_eq_mul_inv]
    linear_combination (1 / 2 : ℝ) * hcs
  have key : ∀ k : ℝ, 0 < k → k * k ≤ 1 → |1 / 2 + r * k| < 1 / 2 := by
    intro k hk hkk
    have hk1 : k ≤ 1 := by nlinarith
    rw [abs_lt]
    constructor
    · nlinarith [mul_nonneg (neg_nonneg.mpr h2.le) (sub_nonneg.mpr hk1)]
    · nlinarith [mul_pos (neg_pos.mpr h2) hk]
  have e1 : ((Real.sqrt 2)⁻¹ * (cos B.dev + sin B.dev))
      * ((Real.sqrt 2)⁻¹ * (cos B.dev + sin B.dev)) = (1 + 2 * cos B.dev * sin B.dev) / 2 := by
    linear_combination (cos B.dev + sin B.dev) ^ 2 * hιι + (1 / 2 : ℝ) * hcs
  have e2 : ((Real.sqrt 2)⁻¹ * (cos B.dev - sin B.dev))
      * ((Real.sqrt 2)⁻¹ * (cos B.dev - sin B.dev)) = (1 - 2 * cos B.dev * sin B.dev) / 2 := by
    linear_combination (cos B.dev - sin B.dev) ^ 2 * hιι + (1 / 2 : ℝ) * hcs
  refine ⟨?_, ?_⟩
  · rw [hu]
    refine key _ (mul_pos hι0 (by linarith)) ?_
    rw [e1]
    nlinarith [sq_nonneg (cos B.dev - sin B.dev)]
  · rw [hv]
    refine key _ (mul_pos hι0 (by linarith)) ?_
    rw [e2]
    nlinarith [sq_nonneg (cos B.dev + sin B.dev)]

/-- Step 1: `q_Z ≥ cos φ + 1/2`. -/
theorem step1 (B T Z : FPose) (hβ : |sin B.dev| < cos B.dev)
    (hBT : ∀ P, P ∈ openSquare B.ctr B.dev → P ∈ openSquare T.ctr (π / 4 + T.dev) → False)
    (hTZ : ∀ P, P ∈ openSquare T.ctr (π / 4 + T.dev) →
      P ∈ openSquare Z.ctr (π / 4 + Z.dev) → False)
    (h1 : HypH1 B T Z) : cos Z.dev + 1 / 2 ≤ qPar B Z := by
  obtain ⟨⟨h1a, h1a'⟩, h1b, h1c, h1c'⟩ := h1
  exact diag (cψ := cos T.dev) (sψ := -sin T.dev) (cφ := cos Z.dev) (sφ := -sin Z.dev)
    (qT := qPar B T) (qZ := qPar B Z) (hT := apexV B - T.V) (hZ := apexV B - Z.V)
    (fun r => ucoord T.ctr (π / 4 + T.dev) (diagPt B r))
    (fun r => vcoord T.ctr (π / 4 + T.dev) (diagPt B r))
    (fun r => ucoord Z.ctr (π / 4 + Z.dev) (diagPt B r))
    (fun r => vcoord Z.ctr (π / 4 + Z.dev) (diagPt B r))
    (fun r => diagPt B r ∈ openSquare B.ctr B.dev)
    (fun r => ucoord_diagPt B T r) (fun r => vcoord_diagPt B T r)
    (fun r => ucoord_diagPt B Z r) (fun r => vcoord_diagPt B Z r)
    (by rw [abs_neg]; exact h1b)
    (by rw [abs_neg, abs_of_pos h1a]; exact h1a')
    (cos_le_one _) h1c h1c'
    (fun r hr1 hr2 => diagPt_mem B hβ hr1 hr2)
    (fun r hB hu hv => hBT _ hB ⟨hu, hv⟩)
    (fun r hu hv hu' hv' => hTZ _ ⟨hu, hv⟩ ⟨hu', hv'⟩)

/-! ### Step 2: the vertical chain -/

/-- Step 2: `Y(p) - y0 ≥ s sin β + 2 cos β`. -/
theorem step2 (B A : FPose) (s y0 : ℝ) (hc : 0 < cos B.dev) (hs0 : 0 < s) (hs1 : s < 1)
    (hAB : ∀ P, P ∈ openSquare A.ctr A.dev → P ∈ openSquare B.ctr B.dev → False)
    (hwA : ∀ P ∈ unitSquare A.ctr A.dev, y0 ≤ P.2)
    (h2 : HypH2 B A s) :
    s * sin B.dev + 2 * cos B.dev ≤ B.Y + (sin B.dev + cos B.dev) / 2 - y0 := by
  obtain ⟨h2a, h2b⟩ := h2
  obtain ⟨r, hr, hx, hy⟩ := stack (K := cos (B.dev - A.dev)) (k := -sin (B.dev - A.dev))
    (h0 := (B.X - A.X) * cos B.dev + (B.Y - A.Y) * sin B.dev + 1 / 2 - s)
    (N := -(B.X - A.X) * sin A.dev + (B.Y - A.Y) * cos A.dev
      + (1 / 2 - s) * sin (B.dev - A.dev))
    (fun r => ucoord A.ctr A.dev (ownPt B (1 / 2 - s) (1 / 2 - r)))
    (fun r => vcoord A.ctr A.dev (ownPt B (1 / 2 - s) (1 / 2 - r)))
    (fun r => ownPt B (1 / 2 - s) (1 / 2 - r) ∈ openSquare B.ctr B.dev)
    (fun r => by rw [vcoord_ownPt_other])
    (fun r => by rw [lemmaA_id_vert]; ring)
    (by rw [abs_neg]; exact h2a) (cos_le_one _) h2b
    (fun r hr0 hr1 => ⟨by rw [ucoord_ownPt, abs_lt]; constructor <;> linarith,
      by rw [vcoord_ownPt, abs_lt]; constructor <;> linarith⟩)
    (fun r hB hx hy => hAB _ ⟨hx, hy⟩ hB)
  have hw : y0 ≤ B.Y + (1 / 2 - s) * sin B.dev + (1 / 2 - r) * cos B.dev :=
    hwA (ownPt B (1 / 2 - s) (1 / 2 - r)) ⟨hx, hy⟩
  nlinarith [mul_le_mul_of_nonneg_right hr hc.le]

/-! ### Step 3: the horizontal chain -/

/-- Step 3 at an east corner: `X(p) - x0 ≥ 2 cos β - s' sin β`. -/
theorem step3_east (B C : FPose) (s' x0 : ℝ) (hc : 0 < cos B.dev) (hs0 : 0 < s') (hs1 : s' < 1)
    (hCB : ∀ P, P ∈ openSquare C.ctr C.dev → P ∈ openSquare B.ctr B.dev → False)
    (hwC : ∀ P ∈ unitSquare C.ctr C.dev, x0 ≤ P.1)
    (h3 : HypH3 B C s') :
    2 * cos B.dev - s' * sin B.dev ≤ B.X + (cos B.dev - sin B.dev) / 2 - x0 := by
  obtain ⟨h3a, h3b⟩ := h3
  obtain ⟨r, hr, hx, hy⟩ := stack (K := cos (B.dev - C.dev)) (k := sin (B.dev - C.dev))
    (h0 := -(B.X - C.X) * sin B.dev + (B.Y - C.Y) * cos B.dev + 1 / 2 - s')
    (N := (B.X - C.X) * cos C.dev + (B.Y - C.Y) * sin C.dev
      - (1 / 2 - s') * sin (B.dev - C.dev))
    (fun r => vcoord C.ctr C.dev (ownPt B (1 / 2 - r) (1 / 2 - s')))
    (fun r => ucoord C.ctr C.dev (ownPt B (1 / 2 - r) (1 / 2 - s')))
    (fun r => ownPt B (1 / 2 - r) (1 / 2 - s') ∈ openSquare B.ctr B.dev)
    (fun r => by rw [ucoord_ownPt_other]; ring)
    (fun r => by rw [lemmaA_id_hor]; ring)
    h3a (cos_le_one _) h3b
    (fun r hr0 hr1 => ⟨by rw [ucoord_ownPt, abs_lt]; constructor <;> linarith,
      by rw [vcoord_ownPt, abs_lt]; constructor <;> linarith⟩)
    (fun r hB hx hy => hCB _ ⟨hy, hx⟩ hB)
  have hw : x0 ≤ B.X + (1 / 2 - r) * cos B.dev - (1 / 2 - s') * sin B.dev :=
    hwC (ownPt B (1 / 2 - r) (1 / 2 - s')) ⟨hy, hx⟩
  nlinarith [mul_le_mul_of_nonneg_right hr hc.le]

/-- Step 3 at a west corner: `X(p) - x0 ≥ cos β - s' sin β` for every `s' ∈ [0, 1]`. -/
theorem step3_west (B : FPose) (s' x0 : ℝ) (hs0 : 0 ≤ s') (hs1 : s' ≤ 1)
    (hwB : ∀ P ∈ unitSquare B.ctr B.dev, x0 ≤ P.1) :
    cos B.dev - s' * sin B.dev ≤ B.X + (cos B.dev - sin B.dev) / 2 - x0 := by
  have hhalf : |(1 / 2 : ℝ)| ≤ 1 / 2 := by rw [abs_of_pos (by norm_num)]
  have hhalf' : |(-(1 / 2) : ℝ)| ≤ 1 / 2 := by rw [abs_neg]; exact hhalf
  have hv1 : ownPt B (-(1 / 2)) (1 / 2) ∈ unitSquare B.ctr B.dev :=
    ⟨by rw [ucoord_ownPt]; exact hhalf', by rw [vcoord_ownPt]; exact hhalf⟩
  have hv2 : ownPt B (-(1 / 2)) (-(1 / 2)) ∈ unitSquare B.ctr B.dev :=
    ⟨by rw [ucoord_ownPt]; exact hhalf', by rw [vcoord_ownPt]; exact hhalf'⟩
  have h1 : x0 ≤ B.X + -(1 / 2) * cos B.dev - 1 / 2 * sin B.dev := hwB _ hv1
  have h2 : x0 ≤ B.X + -(1 / 2) * cos B.dev - -(1 / 2) * sin B.dev := hwB _ hv2
  have h1' : 0 ≤ B.X + (cos B.dev - sin B.dev) / 2 - x0 - cos B.dev := by linarith
  have h2' : 0 ≤ B.X + (cos B.dev - sin B.dev) / 2 - x0 - cos B.dev + sin B.dev := by linarith
  nlinarith [mul_nonneg (sub_nonneg.mpr hs1) h1', mul_nonneg hs0 h2']

/-! ### Step 4: one corner -/

/-- The end of Step 4: from the three chains and (G) to the inequality for the centre of `Z`. -/
theorem corner_final (B Z : FPose) (m x0 y0 s s' : ℝ)
    (h1a : 0 < apexV B - Z.V ∧ apexV B - Z.V < (cos Z.dev - |sin Z.dev|) / 2)
    (e1 : cos Z.dev + 1 / 2 ≤ qPar B Z)
    (e23 : (m + 2) * cos B.dev + (s - s') * sin B.dev ≤ B.X + B.Y + cos B.dev - x0 - y0)
    (hG : HypG m B s s') :
    0 < cornerA B Z ∧ |sin Z.dev| < cos Z.dev ∧
      Real.sqrt 2 * (cos Z.dev + 1 / 2 + cornerA B Z * sin Z.dev)
        ≤ (Z.X + Z.Y - x0 - y0 - (m + 2)) * cos Z.dev := by
  obtain ⟨ha, ha'⟩ := h1a
  have hφ : |sin Z.dev| < cos Z.dev := by linarith
  have hcφ : 0 < cos Z.dev := lt_of_le_of_lt (abs_nonneg _) hφ
  refine ⟨ha, hφ, ?_⟩
  have h2 : (0 : ℝ) < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have h20 : Real.sqrt 2 ≠ 0 := h2.ne'
  have hZU : Real.sqrt 2 * Z.U = Z.X + Z.Y := by
    unfold FPose.U
    field_simp
  have hpU : Real.sqrt 2 * apexU B = B.X + B.Y + cos B.dev := by
    unfold apexU FPose.U
    field_simp
  have hG' : (m + 2) * (1 - cos B.dev) ≤ sin B.dev * (s - s') := hG
  have hp : m + 2 + x0 + y0 ≤ Real.sqrt 2 * apexU B := by
    rw [hpU]
    nlinarith
  have e1' : cos Z.dev + 1 / 2 + cornerA B Z * sin Z.dev ≤ (Z.U - apexU B) * cos Z.dev := by
    unfold qPar at e1
    unfold cornerA
    linarith
  have e4 : Real.sqrt 2 * (cos Z.dev + 1 / 2 + cornerA B Z * sin Z.dev)
      ≤ Real.sqrt 2 * ((Z.U - apexU B) * cos Z.dev) := mul_le_mul_of_nonneg_left e1' h2.le
  have e5 : Real.sqrt 2 * ((Z.U - apexU B) * cos Z.dev)
      = (Z.X + Z.Y - Real.sqrt 2 * apexU B) * cos Z.dev := by
    rw [← hZU]
    ring
  have e6 : (Z.X + Z.Y - Real.sqrt 2 * apexU B) * cos Z.dev
      ≤ (Z.X + Z.Y - x0 - y0 - (m + 2)) * cos Z.dev :=
    mul_le_mul_of_nonneg_right (by linarith) hcφ.le
  linarith

/-- Steps 1 to 4 at a west corner, in the frame of the corner. -/
theorem corner_west (B A T Z : FPose) (x0 y0 : ℝ)
    (hAB : ∀ P, P ∈ openSquare A.ctr A.dev → P ∈ openSquare B.ctr B.dev → False)
    (hBT : ∀ P, P ∈ openSquare B.ctr B.dev → P ∈ openSquare T.ctr (π / 4 + T.dev) → False)
    (hTZ : ∀ P, P ∈ openSquare T.ctr (π / 4 + T.dev) →
      P ∈ openSquare Z.ctr (π / 4 + Z.dev) → False)
    (hwA : ∀ P ∈ unitSquare A.ctr A.dev, y0 ≤ P.2)
    (hwB : ∀ P ∈ unitSquare B.ctr B.dev, x0 ≤ P.1)
    (hH : WestHyp B A T Z) :
    0 < cornerA B Z ∧ |sin Z.dev| < cos Z.dev ∧
      Real.sqrt 2 * (cos Z.dev + 1 / 2 + cornerA B Z * sin Z.dev)
        ≤ (Z.X + Z.Y - x0 - y0 - (1 + 2)) * cos Z.dev := by
  obtain ⟨h1, s, s', ⟨hs0, hs1⟩, ⟨hs0', hs1'⟩, h2, hG⟩ := hH
  have hβ : |sin B.dev| < cos B.dev :=
    abs_sin_lt_cos_of_gain (cos_sq_add_sin_sq B.dev) (le_refl 1) (by linarith) (by linarith) hG
  have hc : 0 < cos B.dev := lt_of_le_of_lt (abs_nonneg _) hβ
  have e1 := step1 B T Z hβ hBT hTZ h1
  have e2 := step2 B A s y0 hc hs0 hs1 hAB hwA h2
  have e3 := step3_west B s' x0 hs0' hs1' hwB
  exact corner_final B Z 1 x0 y0 s s' h1.1 e1 (by linarith) hG

/-- Steps 1 to 4 at an east corner, in the frame of the corner. -/
theorem corner_east (B A C T Z : FPose) (x0 y0 : ℝ)
    (hAB : ∀ P, P ∈ openSquare A.ctr A.dev → P ∈ openSquare B.ctr B.dev → False)
    (hCB : ∀ P, P ∈ openSquare C.ctr C.dev → P ∈ openSquare B.ctr B.dev → False)
    (hBT : ∀ P, P ∈ openSquare B.ctr B.dev → P ∈ openSquare T.ctr (π / 4 + T.dev) → False)
    (hTZ : ∀ P, P ∈ openSquare T.ctr (π / 4 + T.dev) →
      P ∈ openSquare Z.ctr (π / 4 + Z.dev) → False)
    (hwA : ∀ P ∈ unitSquare A.ctr A.dev, y0 ≤ P.2)
    (hwC : ∀ P ∈ unitSquare C.ctr C.dev, x0 ≤ P.1)
    (hH : EastHyp B A C T Z) :
    0 < cornerA B Z ∧ |sin Z.dev| < cos Z.dev ∧
      Real.sqrt 2 * (cos Z.dev + 1 / 2 + cornerA B Z * sin Z.dev)
        ≤ (Z.X + Z.Y - x0 - y0 - (2 + 2)) * cos Z.dev := by
  obtain ⟨h1, s, s', ⟨hs0, hs1⟩, ⟨hs0', hs1'⟩, h2, h3, hG⟩ := hH
  have hβ : |sin B.dev| < cos B.dev :=
    abs_sin_lt_cos_of_gain (cos_sq_add_sin_sq B.dev) (by norm_num) (by linarith) (by linarith) hG
  have hc : 0 < cos B.dev := lt_of_le_of_lt (abs_nonneg _) hβ
  have e1 := step1 B T Z hβ hBT hTZ h1
  have e2 := step2 B A s y0 hc hs0 hs1 hAB hwA h2
  have e3 := step3_east B C s' x0 hc hs0' hs1' hCB hwC h3
  exact corner_final B Z 2 x0 y0 s s' h1.1 e1 (by linarith) hG

end Pf

end CoreLemma

end Sq26
