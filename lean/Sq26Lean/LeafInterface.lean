import Sq26Lean.Framework
import Sq26Lean.CoreLemmaStatement

/-!
Interface for the lemma trees (agent L2): the eight statements of LEAF_SPEC.md Section 3.

Copy this file to `Sq26Lean/LeafInterface.lean` and `import Sq26Lean.LeafInterface`.  It contains
definitions only: no proofs, no `sorry`.  It needs `Sq26Lean/Framework.lean` (agent L2) and the
definitions of the Core Lemma (`Sq26Lean/CoreLemmaStatement.lean`, agent L1).

Data of a class certificate (LEAF_SPEC.md Section 1): the board side `L0`, the marks `mk`, the
core half-side `ρ`, the assigned set `A`, and a pattern, that is, a board symmetry
`h = (sw, fx, fy)` and a map `r` from the fifteen roles to marks.

What the trees have to prove.  For a corner `k` and a group `g`, one accepted statement tree with
all containment leaves verified proves `TreeStmt L0 mk ρ A r S`, where `S` is

* `LeafStmt1 h k` for the group 1 (hypothesis (H1) at the corner `k`),
* `LeafStmt2W h k` for the group 2 at a west corner `k` (hypotheses (H2), (G)),
* `LeafStmt2E h k C` for the group 2 at an east corner `k` with column role `C`
  (hypotheses (H2), (H3), (G)).

`TreeStmt` says: for every family that satisfies the class conditions on the board `L0`, the
statement holds for the squares carried by the roles.  The eight statements of a class form the
structure `EightStatements`.  The theorem `EightStatements.patternClosed` (file
`Framework/LeafBridge.lean` of agent L2) derives `PatternClosed L0 mk ρ A`, which is the
hypothesis of the final theorem for this class.

Angles.  The angle `θ` of a square of a family is an arbitrary real number.  A statement speaks
about the deviation `d` of the square from the catalogue angle of its role, in board
coordinates: `IsDev j θ d` says `|d| < π/4` and `θ = roleBase j + d + n * (π/2)` for an integer
`n`, with `roleBase j = 0` for the roles A, B, C and `π/4` for the roles T, Z.  For an angle bin
`[θ_a, θ_(a+1)] ⊆ [0, π/2]` of an axis-parallel role this is `d = θ` if `θ_(a+1) < π/4` and
`d = θ - π/2` if `θ_a > π/4`; for a tilted role it is `d = θ - π/4` (LEAF_SPEC.md Section 2).
The bound `|d| < π/4` is part of the statement: it makes the deviation of a square unique, so
that the eight trees speak about the same deviations.

Frames.  `leafPose h k p d` is the pose, in the frame of the corner `k` for the pattern symmetry
`h`, of a square with centre `p` and deviation `d` in board coordinates: `X = σx a`, `Y = σy b`
with `(a, b) = (y, x)` if `sw` and `(x, y)` otherwise, `σx = sx (-1)^fx`, `σy = sy (-1)^fy`, and
frame deviation `ε d` with `ε = sx sy (-1)^(sw + fx + fy)` (LEAF_SPEC.md Section 2).  The
quantities `U`, `V`, `pU`, `pV`, `q_T`, `q_Z`, `d`, `d'`, `w`, `w'` of Section 3 are those of the
definitions `FPose.U`, `FPose.V`, `apexU`, `apexV`, `qPar`, `HypH1`, `HypH2`, `HypH3`, `HypG` of
agent L1.
-/

noncomputable section

namespace Sq26

open CoreLemma

/-! ### Frames of LEAF_SPEC.md Section 2 -/

/-- The sign `(-1)^b`. -/
def bsign : Bool → ℝ
  | true => -1
  | false => 1

/-- The sign `(-1)^(sw + fx + fy)` of a board symmetry: `-1` if it reverses orientation. -/
def BoardSym.esign (h : BoardSym) : ℝ := bsign h.sw * bsign h.fx * bsign h.fy

/-- The catalogue angle of a role: `0` for the axis-parallel roles A, B, C and `π/4` for the
tilted roles T, Z. -/
def roleBase : Role → ℝ
  | .A _ => 0
  | .B _ => 0
  | .T _ => Real.pi / 4
  | .CSE => 0
  | .CNE => 0
  | .Z => Real.pi / 4

/-- `d` is the deviation, in board coordinates, of a square of role `j` with side angle `θ`:
`|d| < π/4`, and `θ` is the catalogue angle of the role plus `d`, up to a multiple of a quarter
turn. -/
def IsDev (j : Role) (θ d : ℝ) : Prop :=
  |d| < Real.pi / 4 ∧ ∃ n : ℤ, θ = roleBase j + d + (n : ℝ) * (Real.pi / 2)

/-- The pose, in the frame of the corner `k` for the pattern symmetry `h`, of a square with
centre `p` and deviation `d` in board coordinates (LEAF_SPEC.md Section 2). -/
def leafPose (h : BoardSym) (k : Corner) (p : Pt) (d : ℝ) : FPose :=
  framePose (k.sx * bsign h.fx) (k.sy * bsign h.fy) (k.sx * k.sy * h.esign) (swapIf h.sw p) d

/-! ### The statements of LEAF_SPEC.md Section 3

In all statements `c j` is the centre and `θ j` the side angle, in board coordinates, of the
square that carries the role `j`. -/

/-- Statement `(k, 1)`: hypothesis (H1) at the corner `k`, for the inner square `B k`, the arm
`T k` and the centre `Z`. -/
def LeafStmt1 (h : BoardSym) (k : Corner) (c : Role → Pt) (θ : Role → ℝ) : Prop :=
  ∃ dB dT dZ : ℝ, IsDev (.B k) (θ (.B k)) dB ∧ IsDev (.T k) (θ (.T k)) dT ∧
    IsDev .Z (θ .Z) dZ ∧
    HypH1 (leafPose h k (c (.B k)) dB) (leafPose h k (c (.T k)) dT) (leafPose h k (c .Z) dZ)

/-- Statement `(k, 2)` at a west corner `k`: there are `s ∈ (0, 1)` and `s' ∈ [0, 1]` with (H2)
and (G), `m = 1`, for the inner square `B k` and the corner square `A k`. -/
def LeafStmt2W (h : BoardSym) (k : Corner) (c : Role → Pt) (θ : Role → ℝ) : Prop :=
  ∃ dB dA : ℝ, IsDev (.B k) (θ (.B k)) dB ∧ IsDev (.A k) (θ (.A k)) dA ∧
    ∃ s s' : ℝ, (0 < s ∧ s < 1) ∧ (0 ≤ s' ∧ s' ≤ 1) ∧
      HypH2 (leafPose h k (c (.B k)) dB) (leafPose h k (c (.A k)) dA) s ∧
      HypG 1 (leafPose h k (c (.B k)) dB) s s'

/-- Statement `(k, 2)` at an east corner `k` with column role `C`: there are `s ∈ (0, 1)` and
`s' ∈ (0, 1)` with (H2), (H3) and (G), `m = 2`, for the inner square `B k`, the corner square
`A k` and the column square `C`. -/
def LeafStmt2E (h : BoardSym) (k : Corner) (C : Role) (c : Role → Pt) (θ : Role → ℝ) : Prop :=
  ∃ dB dA dC : ℝ, IsDev (.B k) (θ (.B k)) dB ∧ IsDev (.A k) (θ (.A k)) dA ∧
    IsDev C (θ C) dC ∧
    ∃ s s' : ℝ, (0 < s ∧ s < 1) ∧ (0 < s' ∧ s' < 1) ∧
      HypH2 (leafPose h k (c (.B k)) dB) (leafPose h k (c (.A k)) dA) s ∧
      HypH3 (leafPose h k (c (.B k)) dB) (leafPose h k (c C) dC) s' ∧
      HypG 2 (leafPose h k (c (.B k)) dB) s s'

/-! ### Statement trees and the eight statements of a class -/

section Trees

variable {ι : Type*}

/-- What one accepted statement tree proves (LEAF_SPEC.md Section 1): for every family of unit
squares that satisfies the class conditions (W), (C), (N), (A), (D) on the board `L0` for the
assigned set `A`, the statement `S` holds for the squares carried by the roles, `r j` being the
mark of the role `j`. -/
def TreeStmt (L0 : ℝ) (mk : ι → Pt) (ρ : ℝ) (A : Finset ι) (r : Role → ι)
    (S : (Role → Pt) → (Role → ℝ) → Prop) : Prop :=
  ∀ (c : ι → Pt) (θ : ι → ℝ), ClassFamily L0 mk ρ A c θ →
    S (fun j => c (r j)) (fun j => θ (r j))

/-- The eight statements (4 corners, 2 groups) of a class with the pattern `(h, r)`, together
with the two requirements on the role map: it is injective and its values are assigned marks. -/
structure EightStatements (L0 : ℝ) (mk : ι → Pt) (ρ : ℝ) (A : Finset ι) (h : BoardSym)
    (r : Role → ι) : Prop where
  inj : Function.Injective r
  mem : ∀ j, r j ∈ A
  sw1 : TreeStmt L0 mk ρ A r (LeafStmt1 h .SW)
  sw2 : TreeStmt L0 mk ρ A r (LeafStmt2W h .SW)
  se1 : TreeStmt L0 mk ρ A r (LeafStmt1 h .SE)
  se2 : TreeStmt L0 mk ρ A r (LeafStmt2E h .SE .CSE)
  nw1 : TreeStmt L0 mk ρ A r (LeafStmt1 h .NW)
  nw2 : TreeStmt L0 mk ρ A r (LeafStmt2W h .NW)
  ne1 : TreeStmt L0 mk ρ A r (LeafStmt1 h .NE)
  ne2 : TreeStmt L0 mk ρ A r (LeafStmt2E h .NE .CNE)

end Trees

/-! ### The hypotheses of the Core Lemma for a pattern -/

/-- The pose of the role `r` in the frame of the corner `k` for the pattern symmetry `h`, when
the role `r` has centre `c r` and deviation `dev r` in board coordinates. -/
def patternPose (h : BoardSym) (c : Role → Pt) (dev : Role → ℝ) (k : Corner) (r : Role) : FPose :=
  leafPose h k (c r) (dev r)

/-- The eight statements with one common deviation `dev r` for every role: the hypotheses of the
Core Lemma in the frames of LEAF_SPEC.md Section 2 for the pattern symmetry `h`.  The squares are
given in board coordinates: the role `r` has centre `c r` and angle `coreAngle dev r`. -/
structure PatternHyp (h : BoardSym) (c : Role → Pt) (dev : Role → ℝ) : Prop where
  SW : WestHyp (patternPose h c dev .SW (.B .SW)) (patternPose h c dev .SW (.A .SW))
    (patternPose h c dev .SW (.T .SW)) (patternPose h c dev .SW .Z)
  SE : EastHyp (patternPose h c dev .SE (.B .SE)) (patternPose h c dev .SE (.A .SE))
    (patternPose h c dev .SE .CSE) (patternPose h c dev .SE (.T .SE)) (patternPose h c dev .SE .Z)
  NW : WestHyp (patternPose h c dev .NW (.B .NW)) (patternPose h c dev .NW (.A .NW))
    (patternPose h c dev .NW (.T .NW)) (patternPose h c dev .NW .Z)
  NE : EastHyp (patternPose h c dev .NE (.B .NE)) (patternPose h c dev .NE (.A .NE))
    (patternPose h c dev .NE .CNE) (patternPose h c dev .NE (.T .NE)) (patternPose h c dev .NE .Z)

/-- The class with assigned set `A` is closed by lemma trees (LEAF_SPEC.md Section 1): there is a
pattern, that is, a board symmetry `h` and an injective map `r` from the fifteen roles to assigned
marks, such that for every family that satisfies the class conditions on the board `L0` the
hypotheses of the Core Lemma hold for the role squares in the frames of the pattern, for some
deviations `dev` that represent their angles (the square with centre `c (r j)` and angle
`coreAngle dev j` is the square of the mark `r j`). -/
def PatternClosed {ι : Type*} (L0 : ℝ) (mk : ι → Pt) (ρ : ℝ) (A : Finset ι) : Prop :=
  ∃ (h : BoardSym) (r : Role → ι), Function.Injective r ∧ (∀ j, r j ∈ A) ∧
    ∀ (c : ι → Pt) (θ : ι → ℝ), ClassFamily L0 mk ρ A c θ →
      ∃ dev : Role → ℝ,
        (∀ j, unitSquare (c (r j)) (coreAngle dev j) = unitSquare (c (r j)) (θ (r j))) ∧
        PatternHyp h (fun j => c (r j)) dev

end Sq26
