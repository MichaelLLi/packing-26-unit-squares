/-
Definitions for the Core Lemma (Theorem 1 of `sq26/b2_core_lemma/LEMMA.md`).

Fifteen unit squares (the core) with the 8 wall conditions (W), the 14 disjointness conditions
(D) and the hypotheses (H1), (H2), (H3), (G) at the four corners force `U ≤ L`.

The hypotheses are written in the coordinate form of `sq26/f1_endgame/LEAF_SPEC.md`, Sections 2
and 3: frame coordinates `X = σx * x`, `Y = σy * y`, `U = (X + Y)/√2`, `V = (-X + Y)/√2` and frame
deviation `ε * dev`.  For the core lemma itself the pattern symmetry is the identity, so
`σx = sx`, `σy = sy` and `ε = sx * sy` for the corner with signs `(sx, sy)`.

This file contains the definitions; the theorem `Sq26.core_lemma` is proved in
`Sq26Lean/CoreLemma/Main.lean`.
-/
import Sq26Lean.Defs

noncomputable section

namespace Sq26

namespace CoreLemma

open Real

/-! ### Corners and roles -/

/-- The four corners of the container. -/
inductive Corner
  | SW | SE | NW | NE
  deriving DecidableEq

/-- Sign of the `x`-axis in the frame of a corner (`sx` of LEAF_SPEC Section 2). -/
def Corner.sx : Corner → ℝ
  | .SW => 1
  | .SE => -1
  | .NW => 1
  | .NE => -1

/-- Sign of the `y`-axis in the frame of a corner (`sy` of LEAF_SPEC Section 2). -/
def Corner.sy : Corner → ℝ
  | .SW => 1
  | .SE => 1
  | .NW => -1
  | .NE => -1

/-- The fifteen roles of the core (LEMMA.md Section 1).  In the indices of the first agent:
`A` = corner squares 0 (SW), 3 (SE), 6 (NW), 9 (NE); `B` = inner squares 1, 4, 7, 10;
`T` = arms 12 (SW), 16 (SE), 14 (NW), 18 (NE); `CSE`, `CNE` = column squares 22, 24;
`Z` = centre of the tilted plus, 15. -/
inductive Role
  | A (k : Corner)
  | B (k : Corner)
  | T (k : Corner)
  | CSE
  | CNE
  | Z
  deriving DecidableEq

/-! ### Poses in a corner frame and the hypotheses of LEAF_SPEC Section 3 -/

/-- The pose of a square in the frame of a corner: frame coordinates `X`, `Y` of the centre and the
deviation `dev` of the angle from the catalogue angle (0 for the roles A, B, C and π/4 for the
roles T, Z), measured in the frame. -/
structure FPose where
  X : ℝ
  Y : ℝ
  dev : ℝ

/-- `U = (X + Y)/√2`. -/
def FPose.U (q : FPose) : ℝ := (q.X + q.Y) / Real.sqrt 2

/-- `V = (-X + Y)/√2`. -/
def FPose.V (q : FPose) : ℝ := (-q.X + q.Y) / Real.sqrt 2

/-- The centre of the square in frame coordinates, as a point. -/
def FPose.ctr (q : FPose) : Pt := (q.X, q.Y)

/-- The frame pose of a square with centre `c` and deviation `d` in board coordinates, for the
signs `σx`, `σy`, `ε` of LEAF_SPEC Section 2 (the coordinates are taken up to a constant that is
the same for all squares; the hypotheses contain only differences). -/
def framePose (σx σy ε : ℝ) (c : Pt) (d : ℝ) : FPose := ⟨σx * c.1, σy * c.2, ε * d⟩

/-- `pU = bU + cos β / √2`: the `U`-coordinate of the apex of the inner square `B`. -/
def apexU (B : FPose) : ℝ := B.U + cos B.dev / Real.sqrt 2

/-- `pV = bV + sin β / √2`: the `V`-coordinate of the apex of the inner square `B`. -/
def apexV (B : FPose) : ℝ := B.V + sin B.dev / Real.sqrt 2

/-- `q_S = (sU - pU) cos δ + (sV - pV) sin δ` for a tilted square `S` with deviation `δ`:
`q_T` for `S = T` and `q_Z` for `S = Z`. -/
def qPar (B S : FPose) : ℝ := (S.U - apexU B) * cos S.dev + (S.V - apexV B) * sin S.dev

/-- `a = pV - zV`: the signed distance from the centre of `Z` to the diagonal line through the
apex of `B` (the number `a_κ` of LEMMA.md, Theorem 1). -/
def cornerA (B Z : FPose) : ℝ := apexV B - Z.V

/-- Statement (k, 1): hypothesis (H1), parts (a), (b), (c). -/
def HypH1 (B T Z : FPose) : Prop :=
  (0 < apexV B - Z.V ∧ apexV B - Z.V < (cos Z.dev - |sin Z.dev|) / 2) ∧
  |apexV B - T.V| < (cos T.dev - |sin T.dev|) / 2 ∧
  (0 < qPar B T ∧ 0 < qPar B Z * cos T.dev - qPar B T * cos Z.dev)

/-- Hypothesis (H2), parts (a), (b), for the parameter `s`:
`d = (bX - aX) cos β + (bY - aY) sin β`, `γ = β - β_A`, `w = (cos γ - |sin γ|)/2`. -/
def HypH2 (B A : FPose) (s : ℝ) : Prop :=
  |((B.X - A.X) * cos B.dev + (B.Y - A.Y) * sin B.dev) + 1 / 2 - s|
      < (cos (B.dev - A.dev) - |sin (B.dev - A.dev)|) / 2 ∧
  0 < -(B.X - A.X) * sin A.dev + (B.Y - A.Y) * cos A.dev + (1 / 2 - s) * sin (B.dev - A.dev)

/-- Hypothesis (H3), parts (a), (b), for the parameter `s'` (east corners):
`d' = -(bX - cX) sin β + (bY - cY) cos β`, `γ' = β - β_C`, `w' = (cos γ' - |sin γ'|)/2`. -/
def HypH3 (B C : FPose) (s' : ℝ) : Prop :=
  |(-(B.X - C.X) * sin B.dev + (B.Y - C.Y) * cos B.dev) + 1 / 2 - s'|
      < (cos (B.dev - C.dev) - |sin (B.dev - C.dev)|) / 2 ∧
  0 < (B.X - C.X) * cos C.dev + (B.Y - C.Y) * sin C.dev - (1 / 2 - s') * sin (B.dev - C.dev)

/-- The gain condition (G): `sin β (s - s') ≥ (m + 2)(1 - cos β)`, with `m = 1` at a west corner
and `m = 2` at an east corner. -/
def HypG (m : ℝ) (B : FPose) (s s' : ℝ) : Prop :=
  (m + 2) * (1 - cos B.dev) ≤ sin B.dev * (s - s')

/-- All hypotheses at a west corner: statement (k, 1) and statement (k, 2) with `m = 1`,
`s ∈ (0, 1)` and `s' ∈ [0, 1]`. -/
def WestHyp (B A T Z : FPose) : Prop :=
  HypH1 B T Z ∧
  ∃ s s' : ℝ, (0 < s ∧ s < 1) ∧ (0 ≤ s' ∧ s' ≤ 1) ∧ HypH2 B A s ∧ HypG 1 B s s'

/-- All hypotheses at an east corner: statement (k, 1) and statement (k, 2) with `m = 2`,
`s ∈ (0, 1)` and `s' ∈ (0, 1)`. -/
def EastHyp (B A C T Z : FPose) : Prop :=
  HypH1 B T Z ∧
  ∃ s s' : ℝ, (0 < s ∧ s < 1) ∧ (0 < s' ∧ s' < 1) ∧ HypH2 B A s ∧ HypH3 B C s' ∧ HypG 2 B s s'

/-! ### The fifteen squares -/

/-- The side angle of the square of a role: the deviation itself for the axis-parallel roles
A, B, C and `π/4 + dev` for the tilted roles T, Z. -/
def coreAngle (dev : Role → ℝ) : Role → ℝ
  | .A k => dev (.A k)
  | .B k => dev (.B k)
  | .T k => π / 4 + dev (.T k)
  | .CSE => dev .CSE
  | .CNE => dev .CNE
  | .Z => π / 4 + dev .Z

/-- The closed square of a role. -/
def coreSq (c : Role → Pt) (dev : Role → ℝ) (r : Role) : Set Pt :=
  unitSquare (c r) (coreAngle dev r)

/-- The open square of a role. -/
def coreOpenSq (c : Role → Pt) (dev : Role → ℝ) (r : Role) : Set Pt :=
  openSquare (c r) (coreAngle dev r)

/-- Conditions (W): the eight squares that carry a wall condition lie in the board.  (The proof
uses only one wall for each of them: `y ≥ 0` for A SW, A SE; `y ≤ L` for A NW, A NE; `x ≥ 0` for
B SW, B NW; `x ≤ L` for C SE, C NE.) -/
structure CoreInBoard (L : ℝ) (c : Role → Pt) (dev : Role → ℝ) : Prop where
  A : ∀ k : Corner, coreSq c dev (.A k) ⊆ board L
  B_SW : coreSq c dev (.B .SW) ⊆ board L
  B_NW : coreSq c dev (.B .NW) ⊆ board L
  C_SE : coreSq c dev .CSE ⊆ board L
  C_NE : coreSq c dev .CNE ⊆ board L

/-- Conditions (D): disjoint interiors for the 14 pairs `(A k, B k)`, `(B k, T k)`, `(T k, Z)`
for the four corners and `(C k, B k)` for the two east corners. -/
structure CoreDisjoint (c : Role → Pt) (dev : Role → ℝ) : Prop where
  AB : ∀ k : Corner, Disjoint (coreOpenSq c dev (.A k)) (coreOpenSq c dev (.B k))
  BT : ∀ k : Corner, Disjoint (coreOpenSq c dev (.B k)) (coreOpenSq c dev (.T k))
  TZ : ∀ k : Corner, Disjoint (coreOpenSq c dev (.T k)) (coreOpenSq c dev .Z)
  CB_SE : Disjoint (coreOpenSq c dev .CSE) (coreOpenSq c dev (.B .SE))
  CB_NE : Disjoint (coreOpenSq c dev .CNE) (coreOpenSq c dev (.B .NE))

/-- The pose of the role `r` in the frame of the corner `k`. -/
def cornerPose (c : Role → Pt) (dev : Role → ℝ) (k : Corner) (r : Role) : FPose :=
  framePose k.sx k.sy (k.sx * k.sy) (c r) (dev r)

/-- The hypotheses (H1), (H2), (H3), (G) at the four corners. -/
structure CoreHyp (c : Role → Pt) (dev : Role → ℝ) : Prop where
  SW : WestHyp (cornerPose c dev .SW (.B .SW)) (cornerPose c dev .SW (.A .SW))
    (cornerPose c dev .SW (.T .SW)) (cornerPose c dev .SW .Z)
  SE : EastHyp (cornerPose c dev .SE (.B .SE)) (cornerPose c dev .SE (.A .SE))
    (cornerPose c dev .SE .CSE) (cornerPose c dev .SE (.T .SE)) (cornerPose c dev .SE .Z)
  NW : WestHyp (cornerPose c dev .NW (.B .NW)) (cornerPose c dev .NW (.A .NW))
    (cornerPose c dev .NW (.T .NW)) (cornerPose c dev .NW .Z)
  NE : EastHyp (cornerPose c dev .NE (.B .NE)) (cornerPose c dev .NE (.A .NE))
    (cornerPose c dev .NE .CNE) (cornerPose c dev .NE (.T .NE)) (cornerPose c dev .NE .Z)

end CoreLemma

end Sq26
