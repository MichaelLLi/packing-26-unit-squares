/-
Core Lemma, part 3: the frames of the four corners.

The frame of a corner is obtained from the board by the reflection `(x, y) ↦ (σx x, σy y)` with
signs `σx, σy = ±1`.  A square with centre `c` and angle `θ` is mapped to the square with centre
`(σx c.1, σy c.2)` and angle `σx σy θ`; a tilted square with angle `π/4 + d` is mapped to the
tilted square with angle `π/4 + σx σy d`.  `frame_west` and `frame_east` restate `corner_west`
and `corner_east` for squares given in board coordinates.
-/
import Sq26Lean.CoreLemma.Corner

noncomputable section

namespace Sq26

namespace CoreLemma

namespace Pf

open Real

/-- The reflection of the plane with signs `σx`, `σy`. -/
def refl (σx σy : ℝ) (p : Pt) : Pt := (σx * p.1, σy * p.2)

theorem refl_refl {σx σy : ℝ} (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1) (p : Pt) :
    refl σx σy (refl σx σy p) = p := by
  rcases hx with rfl | rfl <;> rcases hy with rfl | rfl <;> simp [refl]

theorem abs_sign_mul {σ : ℝ} (h : σ = 1 ∨ σ = -1) (x : ℝ) : |σ * x| = |x| := by
  rcases h with rfl | rfl <;> simp

theorem cos_sign_mul {σx σy : ℝ} (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1) (d : ℝ) :
    cos (σx * σy * d) = cos d := by
  rcases hx with rfl | rfl <;> rcases hy with rfl | rfl <;> simp

theorem sin_sign_mul {σx σy : ℝ} (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1) (d : ℝ) :
    sin (σx * σy * d) = σx * σy * sin d := by
  rcases hx with rfl | rfl <;> rcases hy with rfl | rfl <;> simp

theorem ucoord_refl {σx σy : ℝ} (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1) (c p : Pt)
    (θ : ℝ) :
    ucoord (refl σx σy c) (σx * σy * θ) (refl σx σy p) = σx * ucoord c θ p := by
  rcases hx with rfl | rfl <;> rcases hy with rfl | rfl <;>
    simp only [ucoord, refl, one_mul, mul_one, neg_mul, mul_neg, neg_neg, cos_neg, sin_neg] <;>
    ring

theorem vcoord_refl {σx σy : ℝ} (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1) (c p : Pt)
    (θ : ℝ) :
    vcoord (refl σx σy c) (σx * σy * θ) (refl σx σy p) = σy * vcoord c θ p := by
  rcases hx with rfl | rfl <;> rcases hy with rfl | rfl <;>
    simp only [vcoord, refl, one_mul, mul_one, neg_mul, mul_neg, neg_neg, cos_neg, sin_neg] <;>
    ring

/-- The reflection maps the open square `(c, θ)` to the open square `(refl c, σx σy θ)`. -/
theorem refl_mem_openSquare {σx σy : ℝ} (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1)
    (c p : Pt) (θ : ℝ) :
    refl σx σy p ∈ openSquare (refl σx σy c) (σx * σy * θ) ↔ p ∈ openSquare c θ := by
  simp only [openSquare, Set.mem_ofPred_eq, ucoord_refl hx hy, vcoord_refl hx hy,
    abs_sign_mul hx, abs_sign_mul hy]

/-- The reflection maps the closed square `(c, θ)` to the closed square `(refl c, σx σy θ)`. -/
theorem refl_mem_unitSquare {σx σy : ℝ} (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1)
    (c p : Pt) (θ : ℝ) :
    refl σx σy p ∈ unitSquare (refl σx σy c) (σx * σy * θ) ↔ p ∈ unitSquare c θ := by
  simp only [unitSquare, Set.mem_ofPred_eq, ucoord_refl hx hy, vcoord_refl hx hy,
    abs_sign_mul hx, abs_sign_mul hy]

/-- A square is not changed when its angle is increased by a quarter turn. -/
theorem openSquare_add_pi_div_two (c : Pt) (θ : ℝ) :
    openSquare c (θ + π / 2) = openSquare c θ := by
  ext p
  have hu : ucoord c (θ + π / 2) p = vcoord c θ p := by
    simp only [ucoord, vcoord, cos_add_pi_div_two, sin_add_pi_div_two]
    ring
  have hv : vcoord c (θ + π / 2) p = -ucoord c θ p := by
    simp only [ucoord, vcoord, cos_add_pi_div_two, sin_add_pi_div_two]
    ring
  simp only [openSquare, Set.mem_ofPred_eq, hu, hv, abs_neg]
  exact and_comm

/-- A square is not changed when its angle is increased by a quarter turn. -/
theorem unitSquare_add_pi_div_two (c : Pt) (θ : ℝ) :
    unitSquare c (θ + π / 2) = unitSquare c θ := by
  ext p
  have hu : ucoord c (θ + π / 2) p = vcoord c θ p := by
    simp only [ucoord, vcoord, cos_add_pi_div_two, sin_add_pi_div_two]
    ring
  have hv : vcoord c (θ + π / 2) p = -ucoord c θ p := by
    simp only [ucoord, vcoord, cos_add_pi_div_two, sin_add_pi_div_two]
    ring
  simp only [unitSquare, Set.mem_ofPred_eq, hu, hv, abs_neg]
  exact and_comm

/-- The reflection maps the tilted open square `(c, π/4 + d)` to the tilted open square
`(refl c, π/4 + σx σy d)`. -/
theorem refl_mem_openSquare_tilt {σx σy : ℝ} (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1)
    (c p : Pt) (d : ℝ) :
    refl σx σy p ∈ openSquare (refl σx σy c) (π / 4 + σx * σy * d) ↔
      p ∈ openSquare c (π / 4 + d) := by
  rcases hx with rfl | rfl <;> rcases hy with rfl | rfl
  · have e : π / 4 + 1 * 1 * d = 1 * 1 * (π / 4 + d) := by ring
    rw [e]
    exact refl_mem_openSquare (Or.inl rfl) (Or.inl rfl) c p (π / 4 + d)
  · have e : π / 4 + 1 * -1 * d = 1 * -1 * (π / 4 + d) + π / 2 := by ring
    rw [e, openSquare_add_pi_div_two]
    exact refl_mem_openSquare (Or.inl rfl) (Or.inr rfl) c p (π / 4 + d)
  · have e : π / 4 + -1 * 1 * d = -1 * 1 * (π / 4 + d) + π / 2 := by ring
    rw [e, openSquare_add_pi_div_two]
    exact refl_mem_openSquare (Or.inr rfl) (Or.inl rfl) c p (π / 4 + d)
  · have e : π / 4 + -1 * -1 * d = -1 * -1 * (π / 4 + d) := by ring
    rw [e]
    exact refl_mem_openSquare (Or.inr rfl) (Or.inr rfl) c p (π / 4 + d)

/-! ### Membership in the squares of a frame -/

section frame

variable {σx σy : ℝ}

theorem frame_mem_open (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1) (c : Pt) (d : ℝ)
    (P : Pt) :
    P ∈ openSquare (framePose σx σy (σx * σy) c d).ctr (framePose σx σy (σx * σy) c d).dev ↔
      refl σx σy P ∈ openSquare c d := by
  have h := refl_mem_openSquare hx hy c (refl σx σy P) d
  rw [refl_refl hx hy] at h
  exact h

theorem frame_mem_closed (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1) (c : Pt) (d : ℝ)
    (P : Pt) :
    P ∈ unitSquare (framePose σx σy (σx * σy) c d).ctr (framePose σx σy (σx * σy) c d).dev ↔
      refl σx σy P ∈ unitSquare c d := by
  have h := refl_mem_unitSquare hx hy c (refl σx σy P) d
  rw [refl_refl hx hy] at h
  exact h

theorem frame_mem_open_tilt (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1) (c : Pt) (d : ℝ)
    (P : Pt) :
    P ∈ openSquare (framePose σx σy (σx * σy) c d).ctr
        (π / 4 + (framePose σx σy (σx * σy) c d).dev) ↔
      refl σx σy P ∈ openSquare c (π / 4 + d) := by
  have h := refl_mem_openSquare_tilt hx hy c (refl σx σy P) d
  rw [refl_refl hx hy] at h
  exact h

/-- A wall of the board in the frame: `Y = σy y ≥ (σy - 1) L / 2`, that is `y ≥ 0` for
`σy = 1` and `y ≤ L` for `σy = -1`. -/
theorem wall_of_board {σ L t : ℝ} (h : σ = 1 ∨ σ = -1) (h0 : 0 ≤ t) (h1 : t ≤ L) :
    (σ - 1) * L / 2 ≤ σ * t := by
  rcases h with rfl | rfl <;> linarith

/-- Steps 1 to 4 at a west corner, for squares given in board coordinates.  The corner has the
signs `(σx, σy)`; the squares are the corner square `(cA, dA)`, the inner square `(cB, dB)`, the
arm `(cT, π/4 + dT)` and the centre square `(cZ, π/4 + dZ)`. -/
theorem frame_west (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1) (L : ℝ)
    (cB cA cT cZ : Pt) (dB dA dT dZ : ℝ)
    (hAB : Disjoint (openSquare cA dA) (openSquare cB dB))
    (hBT : Disjoint (openSquare cB dB) (openSquare cT (π / 4 + dT)))
    (hTZ : Disjoint (openSquare cT (π / 4 + dT)) (openSquare cZ (π / 4 + dZ)))
    (hwA : unitSquare cA dA ⊆ board L) (hwB : unitSquare cB dB ⊆ board L)
    (hH : WestHyp (framePose σx σy (σx * σy) cB dB) (framePose σx σy (σx * σy) cA dA)
      (framePose σx σy (σx * σy) cT dT) (framePose σx σy (σx * σy) cZ dZ)) :
    0 < cornerA (framePose σx σy (σx * σy) cB dB) (framePose σx σy (σx * σy) cZ dZ) ∧
      |sin dZ| < cos dZ ∧
      Real.sqrt 2 * (cos dZ + 1 / 2 +
          cornerA (framePose σx σy (σx * σy) cB dB) (framePose σx σy (σx * σy) cZ dZ)
            * (σx * σy * sin dZ))
        ≤ (σx * cZ.1 + σy * cZ.2 - (σx - 1) * L / 2 - (σy - 1) * L / 2 - (1 + 2)) * cos dZ := by
  have h := corner_west (framePose σx σy (σx * σy) cB dB) (framePose σx σy (σx * σy) cA dA)
    (framePose σx σy (σx * σy) cT dT) (framePose σx σy (σx * σy) cZ dZ)
    ((σx - 1) * L / 2) ((σy - 1) * L / 2)
    (fun P h1 h2 => Set.disjoint_left.mp hAB ((frame_mem_open hx hy cA dA P).mp h1)
      ((frame_mem_open hx hy cB dB P).mp h2))
    (fun P h1 h2 => Set.disjoint_left.mp hBT ((frame_mem_open hx hy cB dB P).mp h1)
      ((frame_mem_open_tilt hx hy cT dT P).mp h2))
    (fun P h1 h2 => Set.disjoint_left.mp hTZ ((frame_mem_open_tilt hx hy cT dT P).mp h1)
      ((frame_mem_open_tilt hx hy cZ dZ P).mp h2))
    (fun P hP => by
      obtain ⟨_, _, hb3, hb4⟩ := hwA ((frame_mem_closed hx hy cA dA P).mp hP)
      have hw := wall_of_board hy hb3 hb4
      rcases hy with rfl | rfl <;> simp only [refl] at hw <;> linarith)
    (fun P hP => by
      obtain ⟨hb1, hb2, _, _⟩ := hwB ((frame_mem_closed hx hy cB dB P).mp hP)
      have hw := wall_of_board hx hb1 hb2
      rcases hx with rfl | rfl <;> simp only [refl] at hw <;> linarith)
    hH
  have hdev : (framePose σx σy (σx * σy) cZ dZ).dev = σx * σy * dZ := rfl
  have hX : (framePose σx σy (σx * σy) cZ dZ).X = σx * cZ.1 := rfl
  have hY : (framePose σx σy (σx * σy) cZ dZ).Y = σy * cZ.2 := rfl
  rw [hdev, hX, hY, cos_sign_mul hx hy, sin_sign_mul hx hy] at h
  have habs : |σx * σy * sin dZ| = |sin dZ| := by
    rw [mul_assoc, abs_sign_mul hx, abs_sign_mul hy]
  rw [habs] at h
  exact h

/-- Steps 1 to 4 at an east corner, for squares given in board coordinates.  In addition to the
squares of `frame_west` there is the column square `(cC, dC)`. -/
theorem frame_east (hx : σx = 1 ∨ σx = -1) (hy : σy = 1 ∨ σy = -1) (L : ℝ)
    (cB cA cC cT cZ : Pt) (dB dA dC dT dZ : ℝ)
    (hAB : Disjoint (openSquare cA dA) (openSquare cB dB))
    (hCB : Disjoint (openSquare cC dC) (openSquare cB dB))
    (hBT : Disjoint (openSquare cB dB) (openSquare cT (π / 4 + dT)))
    (hTZ : Disjoint (openSquare cT (π / 4 + dT)) (openSquare cZ (π / 4 + dZ)))
    (hwA : unitSquare cA dA ⊆ board L) (hwC : unitSquare cC dC ⊆ board L)
    (hH : EastHyp (framePose σx σy (σx * σy) cB dB) (framePose σx σy (σx * σy) cA dA)
      (framePose σx σy (σx * σy) cC dC) (framePose σx σy (σx * σy) cT dT)
      (framePose σx σy (σx * σy) cZ dZ)) :
    0 < cornerA (framePose σx σy (σx * σy) cB dB) (framePose σx σy (σx * σy) cZ dZ) ∧
      |sin dZ| < cos dZ ∧
      Real.sqrt 2 * (cos dZ + 1 / 2 +
          cornerA (framePose σx σy (σx * σy) cB dB) (framePose σx σy (σx * σy) cZ dZ)
            * (σx * σy * sin dZ))
        ≤ (σx * cZ.1 + σy * cZ.2 - (σx - 1) * L / 2 - (σy - 1) * L / 2 - (2 + 2)) * cos dZ := by
  have h := corner_east (framePose σx σy (σx * σy) cB dB) (framePose σx σy (σx * σy) cA dA)
    (framePose σx σy (σx * σy) cC dC)
    (framePose σx σy (σx * σy) cT dT) (framePose σx σy (σx * σy) cZ dZ)
    ((σx - 1) * L / 2) ((σy - 1) * L / 2)
    (fun P h1 h2 => Set.disjoint_left.mp hAB ((frame_mem_open hx hy cA dA P).mp h1)
      ((frame_mem_open hx hy cB dB P).mp h2))
    (fun P h1 h2 => Set.disjoint_left.mp hCB ((frame_mem_open hx hy cC dC P).mp h1)
      ((frame_mem_open hx hy cB dB P).mp h2))
    (fun P h1 h2 => Set.disjoint_left.mp hBT ((frame_mem_open hx hy cB dB P).mp h1)
      ((frame_mem_open_tilt hx hy cT dT P).mp h2))
    (fun P h1 h2 => Set.disjoint_left.mp hTZ ((frame_mem_open_tilt hx hy cT dT P).mp h1)
      ((frame_mem_open_tilt hx hy cZ dZ P).mp h2))
    (fun P hP => by
      obtain ⟨_, _, hb3, hb4⟩ := hwA ((frame_mem_closed hx hy cA dA P).mp hP)
      have hw := wall_of_board hy hb3 hb4
      rcases hy with rfl | rfl <;> simp only [refl] at hw <;> linarith)
    (fun P hP => by
      obtain ⟨hb1, hb2, _, _⟩ := hwC ((frame_mem_closed hx hy cC dC P).mp hP)
      have hw := wall_of_board hx hb1 hb2
      rcases hx with rfl | rfl <;> simp only [refl] at hw <;> linarith)
    hH
  have hdev : (framePose σx σy (σx * σy) cZ dZ).dev = σx * σy * dZ := rfl
  have hX : (framePose σx σy (σx * σy) cZ dZ).X = σx * cZ.1 := rfl
  have hY : (framePose σx σy (σx * σy) cZ dZ).Y = σy * cZ.2 := rfl
  rw [hdev, hX, hY, cos_sign_mul hx hy, sin_sign_mul hx hy] at h
  have habs : |σx * σy * sin dZ| = |sin dZ| := by
    rw [mul_assoc, abs_sign_mul hx, abs_sign_mul hy]
  rw [habs] at h
  exact h

end frame

end Pf

end CoreLemma

end Sq26
