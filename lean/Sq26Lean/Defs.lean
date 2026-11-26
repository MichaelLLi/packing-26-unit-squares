import Mathlib

/-!
# Shared definitions for the 26-square packing project

Every agent proves statements about these objects. Do not change a definition here without
telling the coordinator, because other files depend on the exact form.
-/

noncomputable section

namespace Sq26

/-- A point of the plane. -/
abbrev Pt := ℝ × ℝ

/-- First own coordinate of `p` in the frame of a square with centre `c` and side angle `θ`:
the component of `p - c` along `u = (cos θ, sin θ)`. -/
def ucoord (c : Pt) (θ : ℝ) (p : Pt) : ℝ :=
  (p.1 - c.1) * Real.cos θ + (p.2 - c.2) * Real.sin θ

/-- Second own coordinate: the component of `p - c` along `v = (-sin θ, cos θ)`. -/
def vcoord (c : Pt) (θ : ℝ) (p : Pt) : ℝ :=
  -(p.1 - c.1) * Real.sin θ + (p.2 - c.2) * Real.cos θ

/-- Own norm of the square with angle `θ`, applied to the vector `p - c`. -/
def ownNorm (c : Pt) (θ : ℝ) (p : Pt) : ℝ :=
  max |ucoord c θ p| |vcoord c θ p|

/-- The closed unit square with centre `c` and side angle `θ`. -/
def unitSquare (c : Pt) (θ : ℝ) : Set Pt :=
  {p | |ucoord c θ p| ≤ 1 / 2 ∧ |vcoord c θ p| ≤ 1 / 2}

/-- The open unit square (strict inequalities). It is the topological interior of `unitSquare`;
that equality is a lemma to be proved, not part of the definition. -/
def openSquare (c : Pt) (θ : ℝ) : Set Pt :=
  {p | |ucoord c θ p| < 1 / 2 ∧ |vcoord c θ p| < 1 / 2}

/-- The board `[0, L]²`. -/
def board (L : ℝ) : Set Pt :=
  {p | 0 ≤ p.1 ∧ p.1 ≤ L ∧ 0 ≤ p.2 ∧ p.2 ≤ L}

/-- `n` unit squares, with centres `c i` and angles `θ i`, lie in the board of side `L` and have
pairwise disjoint interiors. -/
structure IsPacking (n : ℕ) (L : ℝ) (c : Fin n → Pt) (θ : Fin n → ℝ) : Prop where
  inside : ∀ i, unitSquare (c i) (θ i) ⊆ board L
  disjoint : ∀ i j, i ≠ j → Disjoint (openSquare (c i) (θ i)) (openSquare (c j) (θ j))

/-- `n` unit squares can be packed into a square of side `L`. -/
def Packs (n : ℕ) (L : ℝ) : Prop :=
  ∃ (c : Fin n → Pt) (θ : Fin n → ℝ), IsPacking n L c θ

/-- The side of the best known packing of 26 unit squares (Friedman 1997). -/
def U : ℝ := (7 + 3 * Real.sqrt 2) / 2

/-
Target statements (to be proved in other files; listed here so that everyone aims at the same
theorems):

  theorem not_packs_26_of_lt_560 : ¬ Packs 26 (28 / 5)        -- a lower bound from one board
  theorem packs_26_U : Packs 26 U                              -- the known packing
  theorem packs_mono {n} {L L'} (h : L ≤ L') : Packs n L → Packs n L'
  theorem s26 (L : ℝ) : Packs 26 L ↔ U ≤ L                    -- the determination, if it holds
-/

end Sq26
