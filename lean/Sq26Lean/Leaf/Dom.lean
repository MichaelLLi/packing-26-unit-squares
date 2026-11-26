import Sq26Lean.LeafInterface
import Sq26Lean.Leaf.Box

/-!
Containment leaf, board level (agent L5).

A tile domain `Tile` is the set of LEAF_SPEC.md Sections 4 and 6 for one square: the octagon cut
out by eight rational bounds on `x, -x, y, -y, x + y, -x - y, -x + y, x - y` (board coordinates),
times an interval of deviations `[lo, hi]` whose ends are of the form `2 arctan t - off` with `t`
rational and `off ∈ {0, π/4, π/2}`.  This file moves a tile domain to the frame of a corner for a
pattern symmetry (LEAF_SPEC.md Section 2) and proves that the result contains the frame pose.
-/

namespace Sq26.Leaf

open Real CoreLemma

/-! ### Octagons -/

/-- The point `c` lies in the octagon `o`. -/
def Oct.Mem (o : Oct) (c : Pt) : Prop :=
  c.1 ≤ (o.q0 : ℝ) ∧ -c.1 ≤ (o.q1 : ℝ) ∧ c.2 ≤ (o.q2 : ℝ) ∧ -c.2 ≤ (o.q3 : ℝ) ∧
    c.1 + c.2 ≤ (o.q4 : ℝ) ∧ -c.1 - c.2 ≤ (o.q5 : ℝ) ∧ -c.1 + c.2 ≤ (o.q6 : ℝ) ∧
    c.1 - c.2 ≤ (o.q7 : ℝ)

theorem Oct.frame_mem {o : Oct} {c : Pt} (hc : o.Mem c) (sw nx ny : Bool) :
    (o.frame sw nx ny).Mem (bsign nx * (swapIf sw c).1, bsign ny * (swapIf sw c).2) := by
  obtain ⟨h0, h1, h2, h3, h4, h5, h6, h7⟩ := hc
  cases sw <;> cases nx <;> cases ny <;>
    simp only [Oct.frame, Oct.cswap, Oct.cnegX, Oct.cnegY, Oct.swap, Oct.negX, Oct.negY,
      Oct.Mem, bsign, swapIf] <;>
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> linarith

theorem Oct.mem_intervals {o : Oct} {X Y : ℝ} (h : o.Mem (X, Y)) :
    I.Mem X o.xI ∧ I.Mem Y o.yI ∧ I.Mem (X + Y) o.pI ∧ I.Mem (-X + Y) o.mI := by
  obtain ⟨h0, h1, h2, h3, h4, h5, h6, h7⟩ := h
  simp only at h0 h1 h2 h3 h4 h5 h6 h7
  simp only [I.Mem, Oct.xI, Oct.yI, Oct.pI, Oct.mI]
  push_cast
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> linarith

/-! ### End points of angle intervals -/

noncomputable def Off.val : Off → ℝ
  | .zero => 0
  | .quarter => π / 4
  | .half => π / 2

noncomputable def EndPt.val (e : EndPt) : ℝ := bsign e.neg * (2 * arctan (e.t : ℝ) - e.off.val)

theorem EndPt.c0_cast (e : EndPt) : ((e.c0 : ℚ) : ℝ) = cos (2 * arctan (e.t : ℝ)) := by
  rw [cos_two_arctan]
  simp only [EndPt.c0]
  push_cast
  ring

theorem EndPt.s0_cast (e : EndPt) : ((e.s0 : ℚ) : ℝ) = sin (2 * arctan (e.t : ℝ)) := by
  rw [sin_two_arctan]
  simp only [EndPt.s0]
  push_cast
  ring

theorem EndPt.mem_cos0 (e : EndPt) : I.Mem (cos (2 * arctan (e.t : ℝ) - e.off.val)) e.cosI := by
  rcases e with ⟨t, off, neg⟩
  cases off
  · simp only [EndPt.cosI, Off.val, sub_zero]
    rw [← EndPt.c0_cast ⟨t, .zero, neg⟩]
    exact I.mem_pt _
  · simp only [EndPt.cosI, Off.val]
    rw [cos_sub_quarter]
    refine I.mem_mul ?_ mem_r2
    rw [← EndPt.c0_cast ⟨t, .quarter, neg⟩, ← EndPt.s0_cast ⟨t, .quarter, neg⟩]
    have := I.mem_pt ((EndPt.c0 ⟨t, .quarter, neg⟩) + (EndPt.s0 ⟨t, .quarter, neg⟩))
    push_cast at this
    exact this
  · simp only [EndPt.cosI, Off.val]
    rw [cos_sub_half, ← EndPt.s0_cast ⟨t, .half, neg⟩]
    exact I.mem_pt _

theorem EndPt.mem_sin0 (e : EndPt) : I.Mem (sin (2 * arctan (e.t : ℝ) - e.off.val)) e.sinI0 := by
  rcases e with ⟨t, off, neg⟩
  cases off
  · simp only [EndPt.sinI0, Off.val, sub_zero]
    rw [← EndPt.s0_cast ⟨t, .zero, neg⟩]
    exact I.mem_pt _
  · simp only [EndPt.sinI0, Off.val]
    rw [sin_sub_quarter]
    refine I.mem_mul ?_ mem_r2
    rw [← EndPt.c0_cast ⟨t, .quarter, neg⟩, ← EndPt.s0_cast ⟨t, .quarter, neg⟩]
    have := I.mem_pt ((EndPt.s0 ⟨t, .quarter, neg⟩) - (EndPt.c0 ⟨t, .quarter, neg⟩))
    push_cast at this
    exact this
  · simp only [EndPt.sinI0, Off.val]
    rw [sin_sub_half, ← EndPt.c0_cast ⟨t, .half, neg⟩]
    have := I.mem_pt (-(EndPt.c0 ⟨t, .half, neg⟩))
    push_cast at this
    exact this

theorem EndPt.mem_cos (e : EndPt) : I.Mem (cos e.val) e.cosI := by
  have h := e.mem_cos0
  rcases e with ⟨t, off, neg⟩
  cases neg
  · simpa only [EndPt.val, bsign, one_mul] using h
  · simpa only [EndPt.val, bsign, neg_one_mul, Real.cos_neg] using h

theorem EndPt.mem_sin (e : EndPt) : I.Mem (sin e.val) e.sinI := by
  have h := e.mem_sin0
  rcases e with ⟨t, off, neg⟩
  cases neg
  · simpa only [EndPt.val, bsign, one_mul, EndPt.sinI] using h
  · simp only [EndPt.val, bsign, neg_one_mul, Real.sin_neg, EndPt.sinI]
    exact I.mem_neg h

theorem EndPt.val_bounds {e : EndPt} (h : e.ok = true) : -(π / 2) ≤ e.val ∧ e.val ≤ π / 2 := by
  simp only [EndPt.ok, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨h0, h1⟩ := h
  have h0r : (0 : ℝ) ≤ (e.t : ℝ) := by exact_mod_cast h0
  have h1r : (e.t : ℝ) ≤ 1 := by exact_mod_cast h1
  have a0 := two_arctan_nonneg h0r
  have a1 := two_arctan_le h1r
  have hpi := Real.pi_pos
  rcases e with ⟨t, off, neg⟩
  cases off <;> cases neg <;> simp only [EndPt.val, Off.val, bsign] <;> constructor <;> linarith

theorem EndPt.flip_val (e : EndPt) : e.flip.val = -e.val := by
  rcases e with ⟨t, off, neg⟩
  cases neg <;> simp only [EndPt.flip, EndPt.val, bsign, Bool.not_false, Bool.not_true] <;> ring

theorem EndPt.flip_ok (e : EndPt) : e.flip.ok = e.ok := rfl

/-! ### Tile domains -/

/-- The square with centre `c` and deviation `dev` (both in board coordinates) lies in the tile
domain. -/
def Tile.Has (t : Tile) (c : Pt) (dev : ℝ) : Prop :=
  t.oct.Mem c ∧ t.lo.val ≤ dev ∧ dev ≤ t.hi.val

theorem Tile.adom_has {t : Tile} (h : t.ok = true) (ne : Bool) :
    (t.adom ne).Has (t.flo ne).val (t.fhi ne).val := by
  simp only [Tile.ok, Bool.and_eq_true] at h
  obtain ⟨hl, hh⟩ := h
  have b1 : -(π / 2) ≤ (t.flo ne).val := by
    cases ne
    · exact (EndPt.val_bounds hl).1
    · exact (EndPt.val_bounds (e := t.hi.flip) hh).1
  have b2 : (t.fhi ne).val ≤ π / 2 := by
    cases ne
    · exact (EndPt.val_bounds hh).2
    · exact (EndPt.val_bounds (e := t.lo.flip) hl).2
  exact ⟨b1, b2, EndPt.mem_cos _, EndPt.mem_sin _, EndPt.mem_cos _, EndPt.mem_sin _⟩

theorem Tile.frame_dev {t : Tile} {c : Pt} {dev : ℝ} (h : t.Has c dev) (ne : Bool) :
    (t.flo ne).val ≤ bsign ne * dev ∧ bsign ne * dev ≤ (t.fhi ne).val := by
  obtain ⟨-, h1, h2⟩ := h
  cases ne
  · simp only [Tile.flo, Tile.fhi, bsign, one_mul]
    exact ⟨h1, h2⟩
  · simp only [Tile.flo, Tile.fhi, bsign, EndPt.flip_val]
    constructor <;> linarith

theorem Tile.fdom_has {t : Tile} (ht : t.ok = true) {c : Pt} {dev : ℝ} (h : t.Has c dev)
    (sw nx ny ne : Bool) :
    (t.fdom sw nx ny ne).Has
      ⟨bsign nx * (swapIf sw c).1, bsign ny * (swapIf sw c).2, bsign ne * dev⟩ := by
  obtain ⟨m1, m2, m3, m4⟩ := Oct.mem_intervals (Oct.frame_mem h.1 sw nx ny)
  obtain ⟨d1, d2⟩ := Tile.frame_dev h ne
  exact ⟨m1, m2, m3, m4, ADom.mem_cos (Tile.adom_has ht ne) d1 d2,
    ADom.mem_sin (Tile.adom_has ht ne) d1 d2⟩

/-! ### The signs of a corner and a pattern symmetry -/

def isEast : Corner → Bool
  | .SW => false
  | .SE => true
  | .NW => false
  | .NE => true

def isNorth : Corner → Bool
  | .SW => false
  | .SE => false
  | .NW => true
  | .NE => true

/-- `σx = -1`. -/
def negX (h : BoardSym) (k : Corner) : Bool := xor (isEast k) h.fx

/-- `σy = -1`. -/
def negY (h : BoardSym) (k : Corner) : Bool := xor (isNorth k) h.fy

/-- `ε = -1`. -/
def negE (h : BoardSym) (k : Corner) : Bool :=
  xor (xor (isEast k) (isNorth k)) (xor h.sw (xor h.fx h.fy))

theorem sx_mul (h : BoardSym) (k : Corner) : k.sx * bsign h.fx = bsign (negX h k) := by
  rcases h with ⟨_ | _, _ | _, _ | _⟩ <;> cases k <;>
    simp [Corner.sx, bsign, negX, isEast]

theorem sy_mul (h : BoardSym) (k : Corner) : k.sy * bsign h.fy = bsign (negY h k) := by
  rcases h with ⟨_ | _, _ | _, _ | _⟩ <;> cases k <;>
    simp [Corner.sy, bsign, negY, isNorth]

theorem eps_mul (h : BoardSym) (k : Corner) :
    k.sx * k.sy * h.esign = bsign (negE h k) := by
  rcases h with ⟨_ | _, _ | _, _ | _⟩ <;> cases k <;>
    simp [Corner.sx, Corner.sy, BoardSym.esign, bsign, negE, isEast, isNorth]

/-- The frame pose of LEAF_SPEC.md Section 2 with the signs as booleans. -/
theorem leafPose_eq (h : BoardSym) (k : Corner) (p : Pt) (d : ℝ) :
    leafPose h k p d =
      ⟨bsign (negX h k) * (swapIf h.sw p).1, bsign (negY h k) * (swapIf h.sw p).2,
        bsign (negE h k) * d⟩ := by
  simp only [leafPose, framePose, sx_mul, sy_mul, eps_mul]

theorem leafPose_dev (h : BoardSym) (k : Corner) (p : Pt) (d : ℝ) :
    (leafPose h k p d).dev = bsign (negE h k) * d := by
  rw [leafPose_eq]

/-- The frame domain of a tile domain contains the frame pose of every square of the tile
domain. -/
theorem Tile.fdom_has_leafPose {t : Tile} (ht : t.ok = true) (h : BoardSym) (k : Corner)
    {p : Pt} {d : ℝ} (hr : t.Has p d) :
    (t.fdom h.sw (negX h k) (negY h k) (negE h k)).Has (leafPose h k p d) := by
  rw [leafPose_eq]
  exact Tile.fdom_has ht hr _ _ _ _

end Sq26.Leaf
