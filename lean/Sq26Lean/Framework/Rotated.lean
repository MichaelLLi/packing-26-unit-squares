import Sq26Lean.Framework.Basic

/-!
Square containers in general position (helper agent L2a).

A family of unit squares with pairwise disjoint interiors inside a square of side `L` with any
centre and any orientation gives a packing in the axis-parallel board `[0, L]²`
(`packs_of_squareAt`).  The proof uses the motion `p ↦ (ucoord c0 φ p + L/2, vcoord c0 φ p + L/2)`
with the action `θ ↦ θ - φ` on angles.
-/

noncomputable section

namespace Sq26

/-- The closed square of side `L` with centre `c0` and side angle `φ`. -/
def squareAt (c0 : Pt) (φ L : ℝ) : Set Pt :=
  {p | |ucoord c0 φ p| ≤ L / 2 ∧ |vcoord c0 φ p| ≤ L / 2}

/-- The first own coordinate is preserved by the map that carries the frame `(c0, φ)` to the
frame of the board. -/
theorem ucoord_toBoard (c0 : Pt) (φ L : ℝ) (c : Pt) (θ : ℝ) (p : Pt) :
    ucoord (ucoord c0 φ c + L / 2, vcoord c0 φ c + L / 2) (θ - φ)
      (ucoord c0 φ p + L / 2, vcoord c0 φ p + L / 2) = ucoord c θ p := by
  simp only [ucoord, vcoord, Real.cos_sub, Real.sin_sub]
  linear_combination ((p.1 - c.1) * Real.cos θ + (p.2 - c.2) * Real.sin θ) *
    Real.cos_sq_add_sin_sq φ

/-- The second own coordinate is preserved by the map that carries the frame `(c0, φ)` to the
frame of the board. -/
theorem vcoord_toBoard (c0 : Pt) (φ L : ℝ) (c : Pt) (θ : ℝ) (p : Pt) :
    vcoord (ucoord c0 φ c + L / 2, vcoord c0 φ c + L / 2) (θ - φ)
      (ucoord c0 φ p + L / 2, vcoord c0 φ p + L / 2) = vcoord c θ p := by
  simp only [ucoord, vcoord, Real.cos_sub, Real.sin_sub]
  linear_combination (-(p.1 - c.1) * Real.sin θ + (p.2 - c.2) * Real.cos θ) *
    Real.cos_sq_add_sin_sq φ

/-- The point with own coordinates `(a, b)` in the frame `(c0, φ)`. -/
def framePt (c0 : Pt) (φ a b : ℝ) : Pt :=
  (c0.1 + a * Real.cos φ - b * Real.sin φ, c0.2 + a * Real.sin φ + b * Real.cos φ)

theorem ucoord_framePt (c0 : Pt) (φ a b : ℝ) : ucoord c0 φ (framePt c0 φ a b) = a := by
  simp only [ucoord, framePt]
  linear_combination a * Real.cos_sq_add_sin_sq φ

theorem vcoord_framePt (c0 : Pt) (φ a b : ℝ) : vcoord c0 φ (framePt c0 φ a b) = b := by
  simp only [vcoord, framePt]
  linear_combination b * Real.cos_sq_add_sin_sq φ

/-- The motion that carries the square `squareAt c0 φ L` onto the board of side `L`. -/
def Motion.toBoard (c0 : Pt) (φ L : ℝ) : Motion where
  f := fun p => (ucoord c0 φ p + L / 2, vcoord c0 φ p + L / 2)
  τ := fun θ => θ - φ
  surj := fun q => by
    refine ⟨framePt c0 φ (q.1 - L / 2) (q.2 - L / 2), ?_⟩
    change ((ucoord c0 φ (framePt c0 φ (q.1 - L / 2) (q.2 - L / 2)) + L / 2,
      vcoord c0 φ (framePt c0 φ (q.1 - L / 2) (q.2 - L / 2)) + L / 2) : Pt) = q
    rw [ucoord_framePt, vcoord_framePt, sub_add_cancel, sub_add_cancel]
  abs_u := fun c θ p => by rw [ucoord_toBoard]
  abs_v := fun c θ p => by rw [vcoord_toBoard]

/-- The motion `Motion.toBoard c0 φ L` maps the square `squareAt c0 φ L` into the board. -/
theorem Motion.toBoard_mem_board (c0 : Pt) (φ L : ℝ) :
    ∀ p ∈ squareAt c0 φ L, (Motion.toBoard c0 φ L).f p ∈ board L := by
  rintro p ⟨hu, hv⟩
  rw [abs_le] at hu hv
  change 0 ≤ ucoord c0 φ p + L / 2 ∧ ucoord c0 φ p + L / 2 ≤ L ∧
    0 ≤ vcoord c0 φ p + L / 2 ∧ vcoord c0 φ p + L / 2 ≤ L
  refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith [hu.1, hu.2, hv.1, hv.2]

/-- `n` unit squares with pairwise disjoint interiors inside a square of side `L` in any position
and orientation can be packed into the board `[0, L]²`. -/
theorem packs_of_squareAt {n : ℕ} {L : ℝ} (c0 : Pt) (φ : ℝ) (c : Fin n → Pt) (θ : Fin n → ℝ)
    (hin : ∀ i, unitSquare (c i) (θ i) ⊆ squareAt c0 φ L)
    (hdis : ∀ i j, i ≠ j → Disjoint (openSquare (c i) (θ i)) (openSquare (c j) (θ j))) :
    Packs n L :=
  ⟨fun i => (Motion.toBoard c0 φ L).f (c i), fun i => (Motion.toBoard c0 φ L).τ (θ i),
    ⟨fun i => (Motion.toBoard c0 φ L).unitSquare_subset (Motion.toBoard_mem_board c0 φ L) (hin i),
      fun i j hij => (Motion.toBoard c0 φ L).disjoint_openSquare (hdis i j hij)⟩⟩

/-- Conversely the board is the square `squareAt (L/2, L/2) 0 L`. -/
theorem board_eq_squareAt (L : ℝ) : board L = squareAt (L / 2, L / 2) 0 L := by
  ext p
  change (0 ≤ p.1 ∧ p.1 ≤ L ∧ 0 ≤ p.2 ∧ p.2 ≤ L) ↔
    (|ucoord (L / 2, L / 2) 0 p| ≤ L / 2 ∧ |vcoord (L / 2, L / 2) 0 p| ≤ L / 2)
  have hu : ucoord (L / 2, L / 2) 0 p = p.1 - L / 2 := by
    simp [ucoord]
  have hv : vcoord (L / 2, L / 2) 0 p = p.2 - L / 2 := by
    simp [vcoord]
  rw [hu, hv, abs_le, abs_le]
  constructor
  · rintro ⟨h1, h2, h3, h4⟩
    refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> linarith
  · rintro ⟨⟨h1, h2⟩, ⟨h3, h4⟩⟩
    refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith

end Sq26

#print axioms Sq26.packs_of_squareAt
#print axioms Sq26.board_eq_squareAt
