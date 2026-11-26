import Sq26Lean.Leaf.Dom

/-!
The containment-leaf checker on intervals of deviations (agent L5).

`leafCheck1`, `leafCheck2W`, `leafCheck2E` are executable functions on exact rational data;
they are the functions `leafCheck1B`, `leafCheck2WB`, `leafCheck2EB` of `SqCheck/LeafCore.lean`
(no Mathlib) applied to the signs of the pattern symmetry `h` and the corner `k`.  They
take the pattern symmetry `h`, the corner `k` and the tile domains of the squares of the statement
(an octagon of centres times an interval of deviations for each square) and return `true` when the
interval test of LEAF_SPEC.md Section 4 succeeds.  The theorems `leafCheck1_sound`,
`leafCheck2W_sound`, `leafCheck2E_sound` state that an accepted check proves (H1), respectively
(H2), (H3), (G) with common parameters, in the frame coordinates of LEAF_SPEC.md Section 2
(`leafPose` of agent L2), for every configuration of the product of the tile domains.

The statements in terms of the side angles and the angle bins, which conclude the predicates
`LeafStmt1`, `LeafStmt2W`, `LeafStmt2E` of `Sq26Lean/LeafInterface.lean`, are in
`Sq26Lean/Leaf/Runs.lean`.
-/

namespace Sq26.Leaf

open Real CoreLemma

/-- The frame domain of a tile domain for the pattern symmetry `h` and the corner `k`. -/
def Tile.fd (t : Tile) (h : BoardSym) (k : Corner) : FDom :=
  t.fdom h.sw (negX h k) (negY h k) (negE h k)

/-- Leaf check for statement (k, 1). -/
def leafCheck1 (h : BoardSym) (k : Corner) (l : Leaf1) : Bool :=
  leafCheck1B h.sw (negX h k) (negY h k) (negE h k) l

/-- Leaf check for statement (k, 2) at a west corner. -/
def leafCheck2W (h : BoardSym) (k : Corner) (l : Leaf2W) : Bool :=
  leafCheck2WB h.sw (negX h k) (negY h k) (negE h k) l

/-- Leaf check for statement (k, 2) at an east corner. -/
def leafCheck2E (h : BoardSym) (k : Corner) (l : Leaf2E) : Bool :=
  leafCheck2EB h.sw (negX h k) (negY h k) (negE h k) l

/-- West leaf with the parameters of f1's rule (`s'+ = 0`, `s'- = 1`). -/
def autoLeaf2W (h : BoardSym) (k : Corner) (B A : Tile) (mu : ℚ) : Leaf2W :=
  autoLeaf2WB h.sw (negX h k) (negY h k) (negE h k) B A mu

/-- East leaf with the parameters of f1's rule. -/
def autoLeaf2E (h : BoardSym) (k : Corner) (B A C : Tile) (mu : ℚ) : Leaf2E :=
  autoLeaf2EB h.sw (negX h k) (negY h k) (negE h k) B A C mu

/-- Leaf check for statement (k, 2) at a west corner with the parameters of f1's rule for the
margin `mu`. -/
def leafCheck2WAuto (h : BoardSym) (k : Corner) (mu : ℚ) (d : Dom2W) : Bool :=
  leafCheck2WAutoB h.sw (negX h k) (negY h k) (negE h k) mu d

/-- Leaf check for statement (k, 2) at an east corner with the parameters of f1's rule for the
margin `mu`. -/
def leafCheck2EAuto (h : BoardSym) (k : Corner) (mu : ℚ) (d : Dom2E) : Bool :=
  leafCheck2EAutoB h.sw (negX h k) (negY h k) (negE h k) mu d

/-! ### Group 1 -/

/-- **Containment leaf, group 1.**  If `leafCheck1 h k l = true`, then (H1a), (H1b), (H1c) hold in
the frame of the corner `k` for all centres `pB`, `pT`, `pZ` and deviations `dB`, `dT`, `dZ`
(board coordinates) of the squares of the roles `B_k`, `T_k`, `Z` in their tile domains. -/
theorem leafCheck1_sound {h : BoardSym} {k : Corner} {l : Leaf1} (hc : leafCheck1 h k l = true)
    {pB pT pZ : Pt} {dB dT dZ : ℝ} (hB : l.B.Has pB dB) (hT : l.T.Has pT dT)
    (hZ : l.Z.Has pZ dZ) :
    HypH1 (leafPose h k pB dB) (leafPose h k pT dT) (leafPose h k pZ dZ) := by
  simp only [leafCheck1, leafCheck1B, Bool.and_eq_true] at hc
  obtain ⟨⟨⟨oB, oT⟩, oZ⟩, hh⟩ := hc
  exact h1Check_sound hh (Tile.fdom_has_leafPose oB h k hB) (Tile.fdom_has_leafPose oT h k hT)
    (Tile.fdom_has_leafPose oZ h k hZ)

/-! ### Group 2 -/

/-- **Containment leaf, group 2, west corner.**  If `leafCheck2W h k l = true`, then for all
centres and deviations of the squares of the roles `B_k`, `A_k` in their tile domains there are
`s ∈ (0, 1)` and `s' ∈ [0, 1]` with (H2a), (H2b) and (G) for `m = 1`. -/
theorem leafCheck2W_sound {h : BoardSym} {k : Corner} {l : Leaf2W}
    (hc : leafCheck2W h k l = true) {pB pA : Pt} {dB dA : ℝ} (hB : l.B.Has pB dB)
    (hA : l.A.Has pA dA) :
    ∃ s s' : ℝ, (0 < s ∧ s < 1) ∧ (0 ≤ s' ∧ s' ≤ 1) ∧
      HypH2 (leafPose h k pB dB) (leafPose h k pA dA) s ∧ HypG 1 (leafPose h k pB dB) s s' := by
  simp only [leafCheck2W, leafCheck2WB, Bool.and_eq_true] at hc
  obtain ⟨⟨oB, oA⟩, hh⟩ := hc
  obtain ⟨d1, d2⟩ := Tile.frame_dev hB (negE h k)
  obtain ⟨e1, e2⟩ := Tile.frame_dev hA (negE h k)
  rw [← leafPose_dev h k pB dB] at d1 d2
  rw [← leafPose_dev h k pA dA] at e1 e2
  exact g2West_sound hh (Tile.fdom_has_leafPose oB h k hB) (Tile.fdom_has_leafPose oA h k hA)
    (Tile.adom_has oB _) d1 d2 (Tile.adom_has oA _) e1 e2

/-- **Containment leaf, group 2, east corner.**  If `leafCheck2E h k l = true`, then for all
centres and deviations of the squares of the roles `B_k`, `A_k`, `C_k` in their tile domains there
are `s, s' ∈ (0, 1)` with (H2a), (H2b), (H3a), (H3b) and (G) for `m = 2`. -/
theorem leafCheck2E_sound {h : BoardSym} {k : Corner} {l : Leaf2E}
    (hc : leafCheck2E h k l = true) {pB pA pC : Pt} {dB dA dC : ℝ} (hB : l.B.Has pB dB)
    (hA : l.A.Has pA dA) (hC : l.C.Has pC dC) :
    ∃ s s' : ℝ, (0 < s ∧ s < 1) ∧ (0 < s' ∧ s' < 1) ∧
      HypH2 (leafPose h k pB dB) (leafPose h k pA dA) s ∧
      HypH3 (leafPose h k pB dB) (leafPose h k pC dC) s' ∧ HypG 2 (leafPose h k pB dB) s s' := by
  simp only [leafCheck2E, leafCheck2EB, Bool.and_eq_true] at hc
  obtain ⟨⟨⟨oB, oA⟩, oC⟩, hh⟩ := hc
  obtain ⟨d1, d2⟩ := Tile.frame_dev hB (negE h k)
  obtain ⟨e1, e2⟩ := Tile.frame_dev hA (negE h k)
  obtain ⟨f1, f2⟩ := Tile.frame_dev hC (negE h k)
  rw [← leafPose_dev h k pB dB] at d1 d2
  rw [← leafPose_dev h k pA dA] at e1 e2
  rw [← leafPose_dev h k pC dC] at f1 f2
  exact g2East_sound hh (Tile.fdom_has_leafPose oB h k hB) (Tile.fdom_has_leafPose oA h k hA)
    (Tile.fdom_has_leafPose oC h k hC) (Tile.adom_has oB _) d1 d2 (Tile.adom_has oA _) e1 e2
    (Tile.adom_has oC _) f1 f2

/-! ### The parameters of f1's verifier (LEAF_SPEC.md Section 4)

Any parameters that pass the check are valid; these functions compute the choice of f1's verifier
from the intervals of `d`, `w`, `d'`, `w'` with the margin `mu`, with `β` restricted to
`[max 0 β_lo, β_hi]` for `(s+, s'+)` and to `[β_lo, min 0 β_hi]` for `(s-, s'-)`. -/

/-! ### Leaf domains without parameters: the checker computes f1's parameters itself -/

theorem leafCheck2WAuto_sound {h : BoardSym} {k : Corner} {mu : ℚ} {d : Dom2W}
    (hc : leafCheck2WAuto h k mu d = true) {pB pA : Pt} {dB dA : ℝ} (hB : d.B.Has pB dB)
    (hA : d.A.Has pA dA) :
    ∃ s s' : ℝ, (0 < s ∧ s < 1) ∧ (0 ≤ s' ∧ s' ≤ 1) ∧
      HypH2 (leafPose h k pB dB) (leafPose h k pA dA) s ∧ HypG 1 (leafPose h k pB dB) s s' :=
  leafCheck2W_sound (l := autoLeaf2W h k d.B d.A mu) hc hB hA

theorem leafCheck2EAuto_sound {h : BoardSym} {k : Corner} {mu : ℚ} {d : Dom2E}
    (hc : leafCheck2EAuto h k mu d = true) {pB pA pC : Pt} {dB dA dC : ℝ} (hB : d.B.Has pB dB)
    (hA : d.A.Has pA dA) (hC : d.C.Has pC dC) :
    ∃ s s' : ℝ, (0 < s ∧ s < 1) ∧ (0 < s' ∧ s' < 1) ∧
      HypH2 (leafPose h k pB dB) (leafPose h k pA dA) s ∧
      HypH3 (leafPose h k pB dB) (leafPose h k pC dC) s' ∧ HypG 2 (leafPose h k pB dB) s s' :=
  leafCheck2E_sound (l := autoLeaf2E h k d.B d.A d.C mu) hc hB hA hC

end Sq26.Leaf

#print axioms Sq26.Leaf.leafCheck1_sound
#print axioms Sq26.Leaf.leafCheck2W_sound
#print axioms Sq26.Leaf.leafCheck2E_sound
#print axioms Sq26.Leaf.leafCheck2WAuto_sound
#print axioms Sq26.Leaf.leafCheck2EAuto_sound
