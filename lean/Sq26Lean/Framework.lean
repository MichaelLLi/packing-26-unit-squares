import Sq26Lean.Defs

/-!
Framework definitions for the case split (agent L2).

Copy this file to `Sq26Lean/Framework.lean` and `import Sq26Lean.Framework`.
It contains definitions only: no proofs, no `sorry`.  The theorems about these objects are in
`Sq26Lean/Framework/*.lean` of agent L2 (folder `D:\square_packing\lean_L2`); their statements are
listed in the comment at the end of this file.

Conventions.
* The marks are a family `mk : ι → Pt` over an index type `ι` (for the production boards
  `ι = Fin 30`, the index of the mark in the certificate file).  A set of marks is a `Finset ι`.
* A class is named by its ASSIGNED set `A : Finset ι` (the complement of the unassigned set).
* A family of squares indexed by the assigned marks is a pair of total functions
  `c : ι → Pt`, `θ : ι → ℝ`; only the values at `i ∈ A` are constrained.
* The angle `θ` of a square is an arbitrary real number here.  The reduction to `[0, π/2]` is a
  lemma (`ClassExcluded.of_reduced`, file `Framework/AngleReduction.lean`).

INTERFACE FOR L3.  What a certificate for the class with assigned set `A` has to prove is
`ClassExcluded L mk ρ A`.
-/

noncomputable section

namespace Sq26

/-! ### Marks, the core property, the class conditions -/

section Marks

variable {ι : Type*}

/-- Core property `CP(L, M, ρ)`: every unit square in the board `[0, L]²` has a mark at own-norm
distance at most `ρ` from its centre. -/
def CP (L : ℝ) (mk : ι → Pt) (ρ : ℝ) : Prop :=
  ∀ (c : Pt) (θ : ℝ), unitSquare c θ ⊆ board L → ∃ i, ownNorm c θ (mk i) ≤ ρ

/-- The mark `i` is a nearest mark of the square with centre `c` and angle `θ`, in the own norm
of that square. -/
def IsNearestMark (mk : ι → Pt) (c : Pt) (θ : ℝ) (i : ι) : Prop :=
  ∀ j, ownNorm c θ (mk i) ≤ ownNorm c θ (mk j)

/-- The class conditions (W), (C), (N), (A), (D) of SPEC.md Section 1 for a family of unit squares
`S_i = unitSquare (c i) (θ i)`, `i ∈ A`, on the board of side `L` with marks `mk` and core
half-side `ρ`.  `A` is the assigned set. -/
structure ClassFamily (L : ℝ) (mk : ι → Pt) (ρ : ℝ) (A : Finset ι)
    (c : ι → Pt) (θ : ι → ℝ) : Prop where
  /-- (W) every square lies in the board. -/
  wall : ∀ i ∈ A, unitSquare (c i) (θ i) ⊆ board L
  /-- (C) the own mark is within `ρ` of the centre. -/
  core : ∀ i ∈ A, ownNorm (c i) (θ i) (mk i) ≤ ρ
  /-- (N) no mark of `M` is nearer to the centre than the own mark. -/
  nearest : ∀ i ∈ A, ∀ j, ownNorm (c i) (θ i) (mk i) ≤ ownNorm (c i) (θ i) (mk j)
  /-- (A) no other assigned mark lies in the open square. -/
  noAssigned : ∀ i ∈ A, ∀ j ∈ A, j ≠ i → mk j ∉ openSquare (c i) (θ i)
  /-- (D) the open squares are pairwise disjoint. -/
  disjoint : ∀ i ∈ A, ∀ j ∈ A, i ≠ j →
    Disjoint (openSquare (c i) (θ i)) (openSquare (c j) (θ j))

/-- The class with assigned set `A` is excluded on the board `L`: no family of squares satisfies
the class conditions.  This is the statement that one accepted exclusion certificate proves. -/
def ClassExcluded (L : ℝ) (mk : ι → Pt) (ρ : ℝ) (A : Finset ι) : Prop :=
  ∀ (c : ι → Pt) (θ : ι → ℝ), ¬ ClassFamily L mk ρ A c θ

end Marks

/-! ### The eight symmetries of the board -/

/-- A symmetry of the board, coded as in LEAF_SPEC.md Section 1: first the swap of the two
coordinates (`sw`), then the reflection `x ↦ L - x` (`fx`), then the reflection `y ↦ L - y`
(`fy`). -/
structure BoardSym where
  sw : Bool
  fx : Bool
  fy : Bool

/-- Swap of the coordinates, if `b`. -/
def swapIf : Bool → Pt → Pt
  | true, p => (p.2, p.1)
  | false, p => p

/-- Reflection `x ↦ L - x`, if `b`. -/
def flipXIf (L : ℝ) : Bool → Pt → Pt
  | true, p => (L - p.1, p.2)
  | false, p => p

/-- Reflection `y ↦ L - y`, if `b`. -/
def flipYIf (L : ℝ) : Bool → Pt → Pt
  | true, p => (p.1, L - p.2)
  | false, p => p

/-- Action of the coordinate swap on the angle of a square: `θ ↦ π/2 - θ`, if `b`. -/
def swapAngIf : Bool → ℝ → ℝ
  | true, θ => Real.pi / 2 - θ
  | false, θ => θ

/-- Action of an axis reflection on the angle of a square: `θ ↦ -θ`, if `b`. -/
def negAngIf : Bool → ℝ → ℝ
  | true, θ => -θ
  | false, θ => θ

/-- Action of a board symmetry on the points of the board of side `L`. -/
def BoardSym.pt (h : BoardSym) (L : ℝ) (p : Pt) : Pt :=
  flipYIf L h.fy (flipXIf L h.fx (swapIf h.sw p))

/-- Action of a board symmetry on the angle of a square. -/
def BoardSym.ang (h : BoardSym) (θ : ℝ) : ℝ :=
  negAngIf h.fy (negAngIf h.fx (swapAngIf h.sw θ))

/-- The half turn of the board, `(x, y) ↦ (L - x, L - y)`. -/
def BoardSym.halfTurn : BoardSym := ⟨false, true, true⟩

/-- The permutation `σ` of the mark indices is induced by a symmetry of the board of side `L`
that maps the mark set onto itself. -/
def IsMarkSym {ι : Type*} (L : ℝ) (mk : ι → Pt) (σ : Equiv.Perm ι) : Prop :=
  ∃ h : BoardSym, ∀ i, mk (σ i) = h.pt L (mk i)

/-! ### Concentric boards (SPEC.md Section 8) -/

/-- The mark set `M_L = M0 - (d, d)`, `d = (L0 - L)/2`, of the board of side `L` concentric with
the board of side `L0`. -/
def marksAt {ι : Type*} (L0 L : ℝ) (mk0 : ι → Pt) : ι → Pt :=
  fun i => ((mk0 i).1 - (L0 - L) / 2, (mk0 i).2 - (L0 - L) / 2)

/-! ### Containers in general position, and classes closed by the Core Lemma -/

/-- The axis-parallel square of side `s` with lower left corner `t`. -/
def boardAt (t : Pt) (s : ℝ) : Set Pt :=
  {p | t.1 ≤ p.1 ∧ p.1 ≤ t.1 + s ∧ t.2 ≤ p.2 ∧ p.2 ≤ t.2 + s}

/-- `H` is a hypothesis on the poses of a family of squares (indexed by the roles `R`) that forces
every axis-parallel square container of the family to have side at least `U`.  The Core Lemma of
agent L1, with its hypotheses (H1), (H2), (H3), (G) as `H`, is a statement of this form. -/
def ForcesSideU {R : Type*} (H : (R → Pt) → (R → ℝ) → Prop) : Prop :=
  ∀ (s : ℝ) (t : Pt) (c : R → Pt) (θ : R → ℝ),
    (∀ j, unitSquare (c j) (θ j) ⊆ boardAt t s) →
    (∀ j k, j ≠ k → Disjoint (openSquare (c j) (θ j)) (openSquare (c k) (θ k))) →
    H c θ → U ≤ s

/-- The class with assigned set `A` is closed by the lemma with hypothesis `H` (LEAF_SPEC.md
Section 1): there is a pattern, that is, a board symmetry `h` and an injective map `r` from the
roles to assigned marks, such that for every family that satisfies the class conditions on the
board `L0` the role squares, after `h`, satisfy `H`.  The poses `(c₁, θ₁)` handed to `H` may use
any representative of the angle: only the squares as sets must be the images under `h`. -/
def LemmaClosed {ι R : Type*} (H : (R → Pt) → (R → ℝ) → Prop) (L0 : ℝ) (mk : ι → Pt) (ρ : ℝ)
    (A : Finset ι) : Prop :=
  ∃ (h : BoardSym) (r : R → ι), Function.Injective r ∧ (∀ j, r j ∈ A) ∧
    ∀ (c : ι → Pt) (θ : ι → ℝ), ClassFamily L0 mk ρ A c θ →
      ∃ (c₁ : R → Pt) (θ₁ : R → ℝ),
        (∀ j, unitSquare (c₁ j) (θ₁ j) = unitSquare (h.pt L0 (c (r j))) (h.ang (θ (r j)))) ∧
        H c₁ θ₁

/-
Statements proved by agent L2 about these objects (see `D:\square_packing\lean_L2\STATUS.md`
for what compiles):

  theorem packs_mono {n} {L L'} (h : L ≤ L') : Packs n L → Packs n L'
  theorem openSquare_eq_interior (c θ) : openSquare c θ = interior (unitSquare c θ)

  -- a packing gives an injective assignment and a class family
  theorem IsPacking.exists_classFamily (hρ : ρ < 1/2) (hCP : CP L mk ρ) (hP : IsPacking n L c θ) :
      ∃ (a : Fin n → ι) (c' : ι → Pt) (θ' : ι → ℝ), Function.Injective a ∧
        (∀ k, c' (a k) = c k) ∧ (∀ k, θ' (a k) = θ k) ∧
        ClassFamily L mk ρ (Finset.univ.image a) c' θ'

  -- the theorem for a board
  theorem no_packing_of_classes_excluded (hρ : ρ < 1/2) (hCP : CP L mk ρ)
      (hex : ∀ Un : Finset ι, Un.card = Fintype.card ι - n →
        ∃ σ : Equiv.Perm ι, IsMarkSym L mk σ ∧ ClassExcluded L mk ρ (Un.map σ.toEmbedding)ᶜ) :
      ¬ Packs n L
-/

end Sq26
