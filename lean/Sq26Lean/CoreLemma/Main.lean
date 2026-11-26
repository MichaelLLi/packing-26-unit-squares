/-
Core Lemma, part 4: Steps 5 and 6 and the theorem.

The inequalities of the four corners are added over the two pairs of opposite corners, and one
of the two sums gives `U ≤ L`.
-/
import Sq26Lean.CoreLemma.Frame

noncomputable section

namespace Sq26

open CoreLemma CoreLemma.Pf Real

/-- **Core Lemma (Theorem 1).**  Fifteen unit squares with centres `c r` and angles
`coreAngle dev r` that satisfy the wall conditions (W) in the board of side `L`, the disjointness
conditions (D) and the hypotheses (H1), (H2), (H3), (G) at the four corners force `U ≤ L`. -/
theorem core_lemma (L : ℝ) (c : Role → Pt) (dev : Role → ℝ)
    (hW : CoreInBoard L c dev) (hD : CoreDisjoint c dev) (hH : CoreHyp c dev) : U ≤ L := by
  have hSW := frame_west (σx := 1) (σy := 1) (Or.inl rfl) (Or.inl rfl) L
    (c (.B .SW)) (c (.A .SW)) (c (.T .SW)) (c .Z)
    (dev (.B .SW)) (dev (.A .SW)) (dev (.T .SW)) (dev .Z)
    (hD.AB .SW) (hD.BT .SW) (hD.TZ .SW) (hW.A .SW) hW.B_SW hH.SW
  have hNE := frame_east (σx := -1) (σy := -1) (Or.inr rfl) (Or.inr rfl) L
    (c (.B .NE)) (c (.A .NE)) (c .CNE) (c (.T .NE)) (c .Z)
    (dev (.B .NE)) (dev (.A .NE)) (dev .CNE) (dev (.T .NE)) (dev .Z)
    (hD.AB .NE) hD.CB_NE (hD.BT .NE) (hD.TZ .NE) (hW.A .NE) hW.C_NE hH.NE
  have hSE := frame_east (σx := -1) (σy := 1) (Or.inr rfl) (Or.inl rfl) L
    (c (.B .SE)) (c (.A .SE)) (c .CSE) (c (.T .SE)) (c .Z)
    (dev (.B .SE)) (dev (.A .SE)) (dev .CSE) (dev (.T .SE)) (dev .Z)
    (hD.AB .SE) hD.CB_SE (hD.BT .SE) (hD.TZ .SE) (hW.A .SE) hW.C_SE hH.SE
  have hNW := frame_west (σx := 1) (σy := -1) (Or.inl rfl) (Or.inr rfl) L
    (c (.B .NW)) (c (.A .NW)) (c (.T .NW)) (c .Z)
    (dev (.B .NW)) (dev (.A .NW)) (dev (.T .NW)) (dev .Z)
    (hD.AB .NW) (hD.BT .NW) (hD.TZ .NW) (hW.A .NW) hW.B_NW hH.NW
  obtain ⟨a1, hφ, i1⟩ := hSW
  obtain ⟨a2, -, i2⟩ := hNE
  obtain ⟨a3, -, i3⟩ := hSE
  obtain ⟨a4, -, i4⟩ := hNW
  generalize cornerA (framePose 1 1 (1 * 1) (c (.B .SW)) (dev (.B .SW)))
    (framePose 1 1 (1 * 1) (c .Z) (dev .Z)) = A1 at a1 i1
  generalize cornerA (framePose (-1) (-1) (-1 * -1) (c (.B .NE)) (dev (.B .NE)))
    (framePose (-1) (-1) (-1 * -1) (c .Z) (dev .Z)) = A2 at a2 i2
  generalize cornerA (framePose (-1) 1 (-1 * 1) (c (.B .SE)) (dev (.B .SE)))
    (framePose (-1) 1 (-1 * 1) (c .Z) (dev .Z)) = A3 at a3 i3
  generalize cornerA (framePose 1 (-1) (1 * -1) (c (.B .NW)) (dev (.B .NW)))
    (framePose 1 (-1) (1 * -1) (c .Z) (dev .Z)) = A4 at a4 i4
  have hc : 0 < cos (dev .Z) := lt_of_le_of_lt (abs_nonneg _) hφ
  have hc1 : cos (dev .Z) ≤ 1 := cos_le_one _
  have h2 : (0 : ℝ) < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have key : 3 * Real.sqrt 2 * cos (dev .Z) ≤ (2 * L - 7) * cos (dev .Z) := by
    rcases le_total 0 (sin (dev .Z)) with hs | hs
    · nlinarith [mul_nonneg h2.le (mul_nonneg (add_pos a1 a2).le hs),
        mul_nonneg h2.le (sub_nonneg.mpr hc1)]
    · nlinarith [mul_nonneg h2.le (mul_nonneg (add_pos a3 a4).le (neg_nonneg.mpr hs)),
        mul_nonneg h2.le (sub_nonneg.mpr hc1)]
  have h3 : 3 * Real.sqrt 2 ≤ 2 * L - 7 := le_of_mul_le_mul_right key hc
  unfold U
  linarith

end Sq26
