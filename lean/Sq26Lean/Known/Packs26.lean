/-
The best known packing of 26 unit squares (Friedman 1997, nine tilted squares, variant
`nine_tilt_split` of a1_local) is a packing in the square of side U = (7 + 3 √2) / 2.

Method. Every centre coordinate is (A + B √2) / 4 with integers A, B. Each open square lies in
a slab of known half-width for each of the four directions x, y, x + y, x - y. Two squares are
disjoint when one of these four slabs separates them (non-strictly). All side conditions are
statements 0 ≤ A + B √2, which a Boolean function on integers decides exactly; the whole
certificate (104 wall conditions, 650 ordered pairs) is checked by kernel evaluation of one
Boolean, and soundness of the Boolean is proved once.
-/
import Sq26Lean.Defs

noncomputable section

namespace Sq26
namespace Known

/-- The real number (A + B √2) / 4. -/
def val (z : ℤ × ℤ) : ℝ := ((z.1 : ℝ) + (z.2 : ℝ) * Real.sqrt 2) / 4

lemma val_add (z w : ℤ × ℤ) : val (z + w) = val z + val w := by
  simp only [val, Prod.fst_add, Prod.snd_add, Int.cast_add]; ring

lemma val_sub (z w : ℤ × ℤ) : val (z - w) = val z - val w := by
  simp only [val, Prod.fst_sub, Prod.snd_sub, Int.cast_sub]; ring

lemma sqrt2_mul_self : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)

/-- Exact decision of 0 ≤ A + B √2 from integer conditions. -/
def nonnegB (z : ℤ × ℤ) : Bool :=
  (decide (0 ≤ z.1) && decide (0 ≤ z.2)) ||
  (decide (0 ≤ z.1) && decide (z.2 ≤ 0) && decide (2 * z.2 * z.2 ≤ z.1 * z.1)) ||
  (decide (z.1 ≤ 0) && decide (0 ≤ z.2) && decide (z.1 * z.1 ≤ 2 * z.2 * z.2))

lemma val_nonneg (z : ℤ × ℤ) (h : nonnegB z = true) : 0 ≤ val z := by
  obtain ⟨a, b⟩ := z
  simp only [nonnegB, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, and_assoc, or_assoc] at h
  unfold val
  apply div_nonneg _ (by norm_num)
  have hs := sqrt2_mul_self
  have hs0 : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  rcases h with ⟨ha, hb⟩ | ⟨ha, hb, hab⟩ | ⟨ha, hb, hab⟩
  · have ha' : (0 : ℝ) ≤ a := by exact_mod_cast ha
    have hb' : (0 : ℝ) ≤ b := by exact_mod_cast hb
    have := mul_nonneg hb' hs0
    simp only at this ⊢
    linarith
  · have ha' : (0 : ℝ) ≤ a := by exact_mod_cast ha
    have hb' : (b : ℝ) ≤ 0 := by exact_mod_cast hb
    have hab' : 2 * (b : ℝ) * b ≤ a * a := by exact_mod_cast hab
    simp only
    have ht : 0 ≤ -((b : ℝ) * Real.sqrt 2) := by nlinarith
    have htt : (-((b : ℝ) * Real.sqrt 2)) * (-((b : ℝ) * Real.sqrt 2)) ≤ (a : ℝ) * a := by
      have e : (-((b : ℝ) * Real.sqrt 2)) * (-((b : ℝ) * Real.sqrt 2)) = 2 * b * b := by
        linear_combination ((b : ℝ) * b) * hs
      rw [e]; exact hab'
    have := (mul_self_le_mul_self_iff ht ha').mpr htt
    linarith
  · have ha' : (a : ℝ) ≤ 0 := by exact_mod_cast ha
    have hb' : (0 : ℝ) ≤ b := by exact_mod_cast hb
    have hab' : (a : ℝ) * a ≤ 2 * (b : ℝ) * b := by exact_mod_cast hab
    simp only
    have ht : 0 ≤ (b : ℝ) * Real.sqrt 2 := mul_nonneg hb' hs0
    have hna : (0 : ℝ) ≤ -a := by linarith
    have htt : (-(a : ℝ)) * (-(a : ℝ)) ≤ ((b : ℝ) * Real.sqrt 2) * ((b : ℝ) * Real.sqrt 2) := by
      have e : ((b : ℝ) * Real.sqrt 2) * ((b : ℝ) * Real.sqrt 2) = 2 * b * b := by
        linear_combination ((b : ℝ) * b) * hs
      rw [e]; linarith
    have := (mul_self_le_mul_self_iff hna ht).mpr htt
    linarith

/-- Angle of a square: `false` is axis-parallel, `true` is turned by π/4. -/
def ang : Bool → ℝ
  | false => 0
  | true => Real.pi / 4

/-- Four times the half-width of a unit square on the directions (1,0) and (0,1). -/
def rA : Bool → ℤ × ℤ
  | false => (2, 0)
  | true => (0, 2)

/-- Four times the half-width of a unit square on the functionals x + y and x - y. -/
def rD : Bool → ℤ × ℤ
  | false => (4, 0)
  | true => (0, 2)

lemma val_20 : val (2, 0) = 1 / 2 := by simp [val]; norm_num
lemma val_02 : val (0, 2) = Real.sqrt 2 / 2 := by simp [val]; ring
lemma val_40 : val (4, 0) = 1 := by simp [val]

lemma ucoord_zero (c p : Pt) : ucoord c 0 p = p.1 - c.1 := by simp [ucoord]
lemma vcoord_zero (c p : Pt) : vcoord c 0 p = p.2 - c.2 := by simp [vcoord]
lemma ucoord_pi4 (c p : Pt) :
    ucoord c (Real.pi / 4) p = ((p.1 - c.1) + (p.2 - c.2)) * (Real.sqrt 2 / 2) := by
  simp only [ucoord, Real.cos_pi_div_four, Real.sin_pi_div_four]; ring
lemma vcoord_pi4 (c p : Pt) :
    vcoord c (Real.pi / 4) p = -((p.1 - c.1) - (p.2 - c.2)) * (Real.sqrt 2 / 2) := by
  simp only [vcoord, Real.cos_pi_div_four, Real.sin_pi_div_four]; ring

/-- From |w √2 / 2| < 1/2 to |w| < √2 / 2. -/
lemma tilt_lt (w : ℝ) (h : |w * (Real.sqrt 2 / 2)| < 1 / 2) : |w| < Real.sqrt 2 / 2 := by
  have hs := sqrt2_mul_self
  have hs0 : 0 < Real.sqrt 2 := by positivity
  rw [abs_lt] at h ⊢
  obtain ⟨h1, h2⟩ := h
  have e : w * (Real.sqrt 2 / 2) * Real.sqrt 2 = w := by linear_combination (w / 2) * hs
  have k1 := mul_lt_mul_of_pos_right h1 hs0
  have k2 := mul_lt_mul_of_pos_right h2 hs0
  rw [e] at k1 k2
  constructor <;> linarith

lemma tilt_le (w : ℝ) (h : |w * (Real.sqrt 2 / 2)| ≤ 1 / 2) : |w| ≤ Real.sqrt 2 / 2 := by
  have hs := sqrt2_mul_self
  have hs0 : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  rw [abs_le] at h ⊢
  obtain ⟨h1, h2⟩ := h
  have e : w * (Real.sqrt 2 / 2) * Real.sqrt 2 = w := by linear_combination (w / 2) * hs
  have k1 := mul_le_mul_of_nonneg_right h1 hs0
  have k2 := mul_le_mul_of_nonneg_right h2 hs0
  rw [e] at k1 k2
  constructor <;> linarith

/-- Slab bounds for a point of an open square, in the four directions. -/
lemma open_bounds (k : Bool) (c p : Pt) (hp : p ∈ openSquare c (ang k)) :
    |p.1 - c.1| < val (rA k) ∧ |p.2 - c.2| < val (rA k) ∧
    |(p.1 + p.2) - (c.1 + c.2)| < val (rD k) ∧ |(p.1 - p.2) - (c.1 - c.2)| < val (rD k) := by
  obtain ⟨hu, hv⟩ := hp
  cases k
  · simp only [ang, rA, rD] at hu hv ⊢
    rw [ucoord_zero] at hu
    rw [vcoord_zero] at hv
    rw [val_20, val_40]
    rw [abs_lt] at hu hv
    refine ⟨abs_lt.mpr ⟨by linarith, by linarith⟩, abs_lt.mpr ⟨by linarith, by linarith⟩,
      abs_lt.mpr ⟨by linarith, by linarith⟩, abs_lt.mpr ⟨by linarith, by linarith⟩⟩
  · simp only [ang, rA, rD] at hu hv ⊢
    rw [ucoord_pi4] at hu
    rw [vcoord_pi4] at hv
    rw [val_02]
    have h1 := tilt_lt _ hu
    have h2 := tilt_lt _ hv
    rw [abs_neg] at h2
    rw [abs_lt] at h1 h2
    refine ⟨abs_lt.mpr ⟨by linarith, by linarith⟩, abs_lt.mpr ⟨by linarith, by linarith⟩,
      abs_lt.mpr ⟨by linarith, by linarith⟩, abs_lt.mpr ⟨by linarith, by linarith⟩⟩

/-- Box bounds for a point of a closed square. -/
lemma closed_bounds (k : Bool) (c p : Pt) (hp : p ∈ unitSquare c (ang k)) :
    |p.1 - c.1| ≤ val (rA k) ∧ |p.2 - c.2| ≤ val (rA k) := by
  obtain ⟨hu, hv⟩ := hp
  cases k
  · simp only [ang, rA] at hu hv ⊢
    rw [ucoord_zero] at hu
    rw [vcoord_zero] at hv
    rw [val_20]
    exact ⟨hu, hv⟩
  · simp only [ang, rA] at hu hv ⊢
    rw [ucoord_pi4] at hu
    rw [vcoord_pi4] at hv
    rw [val_02]
    have h1 := tilt_le _ hu
    have h2 := tilt_le _ hv
    rw [abs_neg] at h2
    rw [abs_le] at h1 h2
    exact ⟨abs_le.mpr ⟨by linarith, by linarith⟩, abs_le.mpr ⟨by linarith, by linarith⟩⟩

/-- A square: orientation flag and the two centre coordinates, each as (A, B) for (A + B√2)/4. -/
structure Sq where
  k : Bool
  x : ℤ × ℤ
  y : ℤ × ℤ

def cen (S : Sq) : Pt := (val S.x, val S.y)

/-- Non-strict separation of two slabs with centres fi, fj and half-widths ri, rj. -/
def sepDir (fi fj ri rj : ℤ × ℤ) : Bool :=
  nonnegB (fj - fi - ri - rj) || nonnegB (fi - fj - ri - rj)

lemma sepDir_sound {fi fj ri rj : ℤ × ℤ} (h : sepDir fi fj ri rj = true) {a : ℝ}
    (ha : |a - val fi| < val ri) (hb : |a - val fj| < val rj) : False := by
  simp only [sepDir, Bool.or_eq_true] at h
  rw [abs_lt] at ha hb
  rcases h with h | h
  · have := val_nonneg _ h
    simp only [val_sub] at this
    linarith [ha.2, hb.1]
  · have := val_nonneg _ h
    simp only [val_sub] at this
    linarith [ha.1, hb.2]

def sepB (S T : Sq) : Bool :=
  sepDir S.x T.x (rA S.k) (rA T.k) || sepDir S.y T.y (rA S.k) (rA T.k) ||
  sepDir (S.x + S.y) (T.x + T.y) (rD S.k) (rD T.k) ||
  sepDir (S.x - S.y) (T.x - T.y) (rD S.k) (rD T.k)

lemma sepB_sound (S T : Sq) (h : sepB S T = true) :
    Disjoint (openSquare (cen S) (ang S.k)) (openSquare (cen T) (ang T.k)) := by
  rw [Set.disjoint_left]
  intro p hS hT
  obtain ⟨a1, a2, a3, a4⟩ := open_bounds S.k _ p hS
  obtain ⟨b1, b2, b3, b4⟩ := open_bounds T.k _ p hT
  simp only [cen] at a1 a2 a3 a4 b1 b2 b3 b4
  rw [← val_add] at a3 b3
  rw [← val_sub] at a4 b4
  simp only [sepB, Bool.or_eq_true] at h
  rcases h with ((h | h) | h) | h
  · exact sepDir_sound h a1 b1
  · exact sepDir_sound h a2 b2
  · exact sepDir_sound h a3 b3
  · exact sepDir_sound h a4 b4

/-- 4 U = 14 + 6 √2. -/
def Uz : ℤ × ℤ := (14, 6)

lemma val_Uz : val Uz = U := by simp [val, Uz, U]; ring

def insideB (S : Sq) : Bool :=
  nonnegB (S.x - rA S.k) && nonnegB (Uz - S.x - rA S.k) &&
  nonnegB (S.y - rA S.k) && nonnegB (Uz - S.y - rA S.k)

lemma insideB_sound (S : Sq) (h : insideB S = true) :
    unitSquare (cen S) (ang S.k) ⊆ board U := by
  intro p hp
  obtain ⟨h1, h2⟩ := closed_bounds S.k _ p hp
  simp only [cen] at h1 h2
  simp only [insideB, Bool.and_eq_true] at h
  obtain ⟨⟨⟨g1, g2⟩, g3⟩, g4⟩ := h
  have k1 := val_nonneg _ g1
  have k2 := val_nonneg _ g2
  have k3 := val_nonneg _ g3
  have k4 := val_nonneg _ g4
  simp only [val_sub, val_Uz] at k1 k2 k3 k4
  rw [abs_le] at h1 h2
  refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith [h1.1, h1.2, h2.1, h2.2]

/-- The nine-tilt packing (variant `nine_tilt_split`): indices 0-11 staircases, 12-20 the
tilted 3 x 3 block, 21-25 the column. Coordinates (A, B) mean (A + B √2) / 4. -/
def dat : List Sq := [
  ⟨false, (2, 0), (2, 0)⟩,
  ⟨false, (2, 0), (6, 0)⟩,
  ⟨false, (6, 0), (2, 0)⟩,
  ⟨false, (8, 6), (2, 0)⟩,
  ⟨false, (8, 6), (6, 0)⟩,
  ⟨false, (4, 6), (2, 0)⟩,
  ⟨false, (2, 0), (12, 6)⟩,
  ⟨false, (2, 0), (8, 6)⟩,
  ⟨false, (6, 0), (12, 6)⟩,
  ⟨false, (8, 6), (12, 6)⟩,
  ⟨false, (8, 6), (8, 6)⟩,
  ⟨false, (4, 6), (12, 6)⟩,
  ⟨true, (5, 1), (7, 1)⟩,
  ⟨true, (5, 3), (7, -1)⟩,
  ⟨true, (5, 1), (7, 5)⟩,
  ⟨true, (5, 3), (7, 3)⟩,
  ⟨true, (5, 5), (7, 1)⟩,
  ⟨true, (5, 3), (7, 7)⟩,
  ⟨true, (5, 5), (7, 5)⟩,
  ⟨true, (5, -1), (7, 3)⟩,
  ⟨true, (5, 7), (7, 3)⟩,
  ⟨false, (12, 6), (2, 0)⟩,
  ⟨false, (12, 6), (6, 0)⟩,
  ⟨false, (12, 6), (4, 6)⟩,
  ⟨false, (12, 6), (8, 6)⟩,
  ⟨false, (12, 6), (12, 6)⟩
]

def d0 : Sq := ⟨false, (0, 0), (0, 0)⟩

def sq (i : Fin 26) : Sq := dat.getD i.val d0

/-- The whole certificate as one Boolean: 104 wall conditions and 650 ordered pairs. -/
def allOK : Bool :=
  (List.range 26).all (fun i => insideB (dat.getD i d0)) &&
  (List.range 26).all (fun i => (List.range 26).all (fun j =>
    (i == j) || sepB (dat.getD i d0) (dat.getD j d0)))

theorem allOK_true : allOK = true := by decide +kernel

/-- Centres of the 26 squares. -/
def centres (i : Fin 26) : Pt := cen (sq i)

/-- Angles of the 26 squares, 0 or π/4. -/
def angles (i : Fin 26) : ℝ := ang (sq i).k

theorem isPacking_26_U : IsPacking 26 U centres angles := by
  have h := allOK_true
  unfold allOK at h
  rw [Bool.and_eq_true, List.all_eq_true, List.all_eq_true] at h
  obtain ⟨hin, hsep⟩ := h
  refine ⟨fun i => ?_, fun i j hij => ?_⟩
  · exact insideB_sound (sq i) (hin i.val (List.mem_range.mpr i.isLt))
  · have h2 := hsep i.val (List.mem_range.mpr i.isLt)
    rw [List.all_eq_true] at h2
    have h3 := h2 j.val (List.mem_range.mpr j.isLt)
    rw [Bool.or_eq_true, beq_iff_eq] at h3
    rcases h3 with h3 | h3
    · exact absurd (Fin.ext h3) hij
    · exact sepB_sound (sq i) (sq j) h3

end Known

/-- The best known packing of 26 unit squares fits in the square of side U = (7 + 3 √2) / 2. -/
theorem packs_26_U : Packs 26 U := ⟨Known.centres, Known.angles, Known.isPacking_26_U⟩

end Sq26

#print axioms Sq26.packs_26_U
