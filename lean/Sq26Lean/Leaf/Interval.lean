import Mathlib
import SqCheck.LeafCore

/-!
Rational interval arithmetic for the containment-leaf checker (agent L5).

An interval `I` has rational end points.  `I.Mem x a` says that the real number `x` lies in `a`.
The interval type and its operations `add`, `neg`, `sub`, `mul`, `absI` are defined in
`SqCheck/LeafCore.lean` (no Mathlib); they are exact (no rounding) and each has a
membership lemma.  The checker evaluates every margin of LEAF_SPEC.md Section 3 with these
operations and accepts when the lower end is positive.
-/

namespace Sq26.Leaf

theorem qmin_eq_min (a b : ℚ) : qmin a b = min a b := by
  unfold qmin
  split_ifs with h
  · exact (min_eq_left h).symm
  · exact (min_eq_right (le_of_lt (not_le.mp h))).symm

theorem qmax_eq_max (a b : ℚ) : qmax a b = max a b := by
  unfold qmax
  split_ifs with h
  · exact (max_eq_right h).symm
  · exact (max_eq_left (le_of_lt (not_le.mp h))).symm

namespace I

/-- The real number `x` lies in the interval `a`. -/
def Mem (x : ℝ) (a : I) : Prop := (a.lo : ℝ) ≤ x ∧ x ≤ (a.hi : ℝ)

theorem mem_pt (q : ℚ) : Mem (q : ℝ) (pt q) := ⟨le_refl _, le_refl _⟩

theorem mem_add {x y : ℝ} {a b : I} (hx : Mem x a) (hy : Mem y b) : Mem (x + y) (a.add b) := by
  obtain ⟨h1, h2⟩ := hx
  obtain ⟨h3, h4⟩ := hy
  simp only [Mem, add]
  push_cast
  constructor <;> linarith

theorem mem_neg {x : ℝ} {a : I} (hx : Mem x a) : Mem (-x) a.neg := by
  obtain ⟨h1, h2⟩ := hx
  simp only [Mem, neg]
  push_cast
  constructor <;> linarith

theorem mem_sub {x y : ℝ} {a b : I} (hx : Mem x a) (hy : Mem y b) : Mem (x - y) (a.sub b) := by
  obtain ⟨h1, h2⟩ := hx
  obtain ⟨h3, h4⟩ := hy
  simp only [Mem, sub]
  push_cast
  constructor <;> linarith

theorem mul_mem_aux {a b c d x y : ℝ} (hx1 : a ≤ x) (hx2 : x ≤ b) (hy1 : c ≤ y) (hy2 : y ≤ d) :
    min (min (a * c) (a * d)) (min (b * c) (b * d)) ≤ x * y ∧
      x * y ≤ max (max (a * c) (a * d)) (max (b * c) (b * d)) := by
  constructor
  · rcases le_total 0 y with hy | hy
    · have h1 : a * y ≤ x * y := mul_le_mul_of_nonneg_right hx1 hy
      rcases le_total 0 a with ha | ha
      · have h2 : a * c ≤ a * y := mul_le_mul_of_nonneg_left hy1 ha
        exact le_trans (le_trans (min_le_left _ _) (min_le_left _ _)) (le_trans h2 h1)
      · have h2 : a * d ≤ a * y := mul_le_mul_of_nonpos_left hy2 ha
        exact le_trans (le_trans (min_le_left _ _) (min_le_right _ _)) (le_trans h2 h1)
    · have h1 : b * y ≤ x * y := mul_le_mul_of_nonpos_right hx2 hy
      rcases le_total 0 b with hb | hb
      · have h2 : b * c ≤ b * y := mul_le_mul_of_nonneg_left hy1 hb
        exact le_trans (le_trans (min_le_right _ _) (min_le_left _ _)) (le_trans h2 h1)
      · have h2 : b * d ≤ b * y := mul_le_mul_of_nonpos_left hy2 hb
        exact le_trans (le_trans (min_le_right _ _) (min_le_right _ _)) (le_trans h2 h1)
  · rcases le_total 0 y with hy | hy
    · have h1 : x * y ≤ b * y := mul_le_mul_of_nonneg_right hx2 hy
      rcases le_total 0 b with hb | hb
      · have h2 : b * y ≤ b * d := mul_le_mul_of_nonneg_left hy2 hb
        exact le_trans (le_trans h1 h2) (le_trans (le_max_right _ _) (le_max_right _ _))
      · have h2 : b * y ≤ b * c := mul_le_mul_of_nonpos_left hy1 hb
        exact le_trans (le_trans h1 h2) (le_trans (le_max_left _ _) (le_max_right _ _))
    · have h1 : x * y ≤ a * y := mul_le_mul_of_nonpos_right hx1 hy
      rcases le_total 0 a with ha | ha
      · have h2 : a * y ≤ a * d := mul_le_mul_of_nonneg_left hy2 ha
        exact le_trans (le_trans h1 h2) (le_trans (le_max_right _ _) (le_max_left _ _))
      · have h2 : a * y ≤ a * c := mul_le_mul_of_nonpos_left hy1 ha
        exact le_trans (le_trans h1 h2) (le_trans (le_max_left _ _) (le_max_left _ _))

theorem mem_mul {x y : ℝ} {a b : I} (hx : Mem x a) (hy : Mem y b) : Mem (x * y) (a.mul b) := by
  obtain ⟨h1, h2⟩ := hx
  obtain ⟨h3, h4⟩ := hy
  simp only [Mem, mul, qmin_eq_min, qmax_eq_max]
  push_cast
  exact mul_mem_aux h1 h2 h3 h4

theorem mem_absI {x : ℝ} {a : I} (hx : Mem x a) : Mem |x| a.absI := by
  obtain ⟨h1, h2⟩ := hx
  unfold absI
  split_ifs with h0 h0'
  · have h0r : (0 : ℝ) ≤ (a.lo : ℝ) := by exact_mod_cast h0
    rw [abs_of_nonneg (le_trans h0r h1)]
    exact ⟨h1, h2⟩
  · have h0r : (a.hi : ℝ) ≤ 0 := by exact_mod_cast h0'
    rw [abs_of_nonpos (le_trans h2 h0r)]
    exact mem_neg ⟨h1, h2⟩
  · simp only [Mem, qmax_eq_max]
    push_cast
    refine ⟨abs_nonneg x, ?_⟩
    rw [abs_le]
    constructor
    · have := le_max_left (-(a.lo : ℝ)) (a.hi : ℝ)
      linarith
    · exact le_trans h2 (le_max_right _ _)

theorem pos_of_mem {x : ℝ} {a : I} (hx : Mem x a) (h : 0 < a.lo) : 0 < x := by
  have h0 : (0 : ℝ) < (a.lo : ℝ) := by exact_mod_cast h
  exact lt_of_lt_of_le h0 hx.1

theorem mem_half : Mem (1 / 2 : ℝ) half := by
  simp only [Mem, half, pt]
  push_cast
  constructor <;> norm_num

theorem mem_div_two {x : ℝ} {a : I} (hx : Mem x a) : Mem (x / 2) (a.mul half) := by
  have h : x / 2 = x * (1 / 2) := by ring
  rw [h]
  exact mem_mul hx mem_half

end I

end Sq26.Leaf
