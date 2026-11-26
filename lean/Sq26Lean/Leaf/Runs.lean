import Sq26Lean.Leaf.Check

/-!
Containment leaves in terms of side angles and angle bins (agent L5).

A leaf-domain file (LEAF_SPEC.md Section 6) gives, for each tile, an octagon of centres and the
maximal runs of non-empty angle bins.  `RTile` is this set: the octagon times the union of the
runs `[2 arctan tlo, 2 arctan thi]` of the side angle `θ`, reduced to `[0, π/2]`.  Each run
carries the offset `off` that turns the side angle into the deviation `d = θ - off` (LEAF_SPEC.md
Section 2), and the tile carries the hull `[lo, hi]` of the deviation intervals of its runs.  The
checker verifies that the offset is one admitted for the kind of the role, that every run lies in
the hull, and that the hull lies in `(-π/4, π/4)`; then it runs the interval test of
`Sq26Lean/Leaf/Check.lean` on the hull.

The main theorems `rleafCheck1_sound`, `rleafCheck2W_sound`, `rleafCheck2E_sound` conclude the
predicates `LeafStmt1`, `LeafStmt2W`, `LeafStmt2E` of `Sq26Lean/LeafInterface.lean` (agent L2) for
every configuration of the product of the tile domains.
-/

namespace Sq26.Leaf

open Real CoreLemma

/-! ### Comparison of end points and the bound `π/4` -/

theorem EndPt.le_sound {e1 e2 : EndPt} (h : e1.le e2 = true) : e1.val ≤ e2.val := by
  rcases e1 with ⟨t1, o1, n1⟩
  rcases e2 with ⟨t2, o2, n2⟩
  simp only [EndPt.le, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true',
    decide_eq_true_eq] at h
  obtain ⟨⟨hn1, hn2⟩, h⟩ := h
  subst hn1 hn2
  simp only [EndPt.val, bsign, one_mul]
  rcases h with ⟨ho, ht⟩ | ⟨⟨⟨ho1, ho2⟩, ht1⟩, ht2⟩
  · subst ho
    have hr : (t1 : ℝ) ≤ (t2 : ℝ) := by exact_mod_cast ht
    have := two_arctan_mono hr
    linarith
  · subst ho1 ho2
    have h1 : (t1 : ℝ) ≤ 1 := by exact_mod_cast ht1
    have h2 : (0 : ℝ) ≤ (t2 : ℝ) := by exact_mod_cast ht2
    have a1 := two_arctan_le h1
    have a2 := two_arctan_nonneg h2
    simp only [Off.val]
    linarith

theorem EndPt.val_mk_false (t : ℚ) (off : Off) :
    (⟨t, off, false⟩ : EndPt).val = 2 * arctan (t : ℝ) - off.val := by
  simp only [EndPt.val, bsign, one_mul]

theorem EndPt.quarter_sound {e : EndPt} (hok : e.ok = true) (h : e.quarterOk = true) :
    -(π / 4) < e.val ∧ e.val < π / 4 := by
  simp only [EndPt.quarterOk, decide_eq_true_eq] at h
  have hb := EndPt.val_bounds hok
  have hs := I.mem_absI e.mem_sin
  have hc := e.mem_cos
  have hr : (e.sinI.absI.hi : ℝ) < (e.cosI.lo : ℝ) := by exact_mod_cast h
  exact abs_lt_quarter_of_abs_sin_lt_cos hb.1 hb.2 (lt_of_le_of_lt hs.2 (lt_of_lt_of_le hr hc.1))

/-! ### Runs of bins and tile domains in terms of the side angle -/

/-- The side angle `θ` lies in the run. -/
def Run.Has (r : Run) (θ : ℝ) : Prop :=
  2 * arctan (r.tlo : ℝ) ≤ θ ∧ θ ≤ 2 * arctan (r.thi : ℝ)

/-- The square with centre `c` and side angle `θ` lies in the tile domain. -/
def RTile.Has (t : RTile) (c : Pt) (θ : ℝ) : Prop :=
  t.oct.Mem c ∧ ∃ r ∈ t.runs, r.Has θ

/-- The catalogue angle of a role kind. -/
noncomputable def baseOf : Bool → ℝ
  | true => π / 4
  | false => 0

theorem RTile.tile_ok {tilted : Bool} {t : RTile} (h : t.ok tilted = true) : t.tile.ok = true := by
  simp only [RTile.ok, Bool.and_eq_true] at h
  simp only [Tile.ok, RTile.tile, Bool.and_eq_true]
  exact ⟨h.1.1.1.1, h.1.1.1.2⟩

/-- Every square of a tile domain that passes `RTile.ok` has a deviation in the sense of
`IsDev` (LeafInterface.lean), and with this deviation it lies in the tile domain `t.tile`. -/
theorem RTile.exists_dev {tilted : Bool} {t : RTile} (hok : t.ok tilted = true) {j : Role}
    (hj : roleBase j = baseOf tilted) {c : Pt} {θ : ℝ} (h : t.Has c θ) :
    ∃ d : ℝ, IsDev j θ d ∧ t.tile.Has c d := by
  simp only [RTile.ok, Bool.and_eq_true, List.all_eq_true] at hok
  obtain ⟨⟨⟨⟨olo, ohi⟩, qlo⟩, qhi⟩, hruns⟩ := hok
  obtain ⟨hc, r, hr, h1, h2⟩ := h
  obtain ⟨⟨hoff, hle1⟩, hle2⟩ := hruns r hr
  have b1 := EndPt.le_sound hle1
  have b2 := EndPt.le_sound hle2
  rw [EndPt.val_mk_false] at b1 b2
  have q1 := (EndPt.quarter_sound olo qlo).1
  have q2 := (EndPt.quarter_sound ohi qhi).2
  refine ⟨θ - r.off.val, ⟨?_, ?_⟩, hc, ?_, ?_⟩
  · rw [abs_lt]
    constructor <;> linarith
  · rw [hj]
    rcases r with ⟨tlo, thi, off⟩
    cases tilted <;> cases off <;> simp only [offOk, Bool.false_eq_true] at hoff
    · exact ⟨0, by simp only [baseOf, Off.val]; push_cast; ring⟩
    · exact ⟨1, by simp only [baseOf, Off.val]; push_cast; ring⟩
    · exact ⟨0, by simp only [baseOf, Off.val]; push_cast; ring⟩
  · simp only [RTile.tile]
    linarith
  · simp only [RTile.tile]
    linarith

/-! ### The leaf checker on leaf domains and its soundness -/

/-- **Leaf checker, group 1.** -/
def rleafCheck1 (h : BoardSym) (k : Corner) (l : RLeaf1) : Bool :=
  rleafCheck1B h.sw (negX h k) (negY h k) (negE h k) l

/-- **Leaf checker, group 2, west corner**, with the parameters of f1's rule for the margin
`mu`. -/
def rleafCheck2W (h : BoardSym) (k : Corner) (mu : ℚ) (l : RLeaf2W) : Bool :=
  rleafCheck2WB h.sw (negX h k) (negY h k) (negE h k) mu l

/-- **Leaf checker, group 2, east corner**, with the parameters of f1's rule for the margin
`mu`. -/
def rleafCheck2E (h : BoardSym) (k : Corner) (mu : ℚ) (l : RLeaf2E) : Bool :=
  rleafCheck2EB h.sw (negX h k) (negY h k) (negE h k) mu l

/-- **Soundness of the leaf checker, group 1.**  If `rleafCheck1 h k l = true`, then statement
`(k, 1)` holds for every configuration in which the squares that carry the roles `B_k`, `T_k`, `Z`
(centres `c`, side angles `θ`, board coordinates) lie in their tile domains. -/
theorem rleafCheck1_sound {h : BoardSym} {k : Corner} {l : RLeaf1}
    (hc : rleafCheck1 h k l = true) (c : Role → Pt) (θ : Role → ℝ)
    (hB : l.B.Has (c (.B k)) (θ (.B k))) (hT : l.T.Has (c (.T k)) (θ (.T k)))
    (hZ : l.Z.Has (c .Z) (θ .Z)) : LeafStmt1 h k c θ := by
  simp only [rleafCheck1, rleafCheck1B, Bool.and_eq_true] at hc
  obtain ⟨⟨⟨oB, oT⟩, oZ⟩, hh⟩ := hc
  obtain ⟨dB, iB, mB⟩ := RTile.exists_dev oB (j := .B k) rfl hB
  obtain ⟨dT, iT, mT⟩ := RTile.exists_dev oT (j := .T k) rfl hT
  obtain ⟨dZ, iZ, mZ⟩ := RTile.exists_dev oZ (j := .Z) rfl hZ
  exact ⟨dB, dT, dZ, iB, iT, iZ, leafCheck1_sound hh mB mT mZ⟩

/-- **Soundness of the leaf checker, group 2, west corner.**  If `rleafCheck2W h k mu l = true`,
then statement `(k, 2)` holds for every configuration in which the squares that carry the roles
`B_k`, `A_k` lie in their tile domains. -/
theorem rleafCheck2W_sound {h : BoardSym} {k : Corner} {mu : ℚ} {l : RLeaf2W}
    (hc : rleafCheck2W h k mu l = true) (c : Role → Pt) (θ : Role → ℝ)
    (hB : l.B.Has (c (.B k)) (θ (.B k))) (hA : l.A.Has (c (.A k)) (θ (.A k))) :
    LeafStmt2W h k c θ := by
  simp only [rleafCheck2W, rleafCheck2WB, Bool.and_eq_true] at hc
  obtain ⟨⟨oB, oA⟩, hh⟩ := hc
  obtain ⟨dB, iB, mB⟩ := RTile.exists_dev oB (j := .B k) rfl hB
  obtain ⟨dA, iA, mA⟩ := RTile.exists_dev oA (j := .A k) rfl hA
  exact ⟨dB, dA, iB, iA, leafCheck2WAuto_sound (d := ⟨l.B.tile, l.A.tile⟩) hh mB mA⟩

/-- **Soundness of the leaf checker, group 2, east corner.**  If `rleafCheck2E h k mu l = true`,
then statement `(k, 2)` holds for every configuration in which the squares that carry the roles
`B_k`, `A_k` and the column role `C` (an axis-parallel role) lie in their tile domains. -/
theorem rleafCheck2E_sound {h : BoardSym} {k : Corner} {mu : ℚ} {l : RLeaf2E}
    (hc : rleafCheck2E h k mu l = true) (C : Role) (hCb : roleBase C = 0) (c : Role → Pt)
    (θ : Role → ℝ) (hB : l.B.Has (c (.B k)) (θ (.B k))) (hA : l.A.Has (c (.A k)) (θ (.A k)))
    (hC : l.C.Has (c C) (θ C)) : LeafStmt2E h k C c θ := by
  simp only [rleafCheck2E, rleafCheck2EB, Bool.and_eq_true] at hc
  obtain ⟨⟨⟨oB, oA⟩, oC⟩, hh⟩ := hc
  obtain ⟨dB, iB, mB⟩ := RTile.exists_dev oB (j := .B k) rfl hB
  obtain ⟨dA, iA, mA⟩ := RTile.exists_dev oA (j := .A k) rfl hA
  obtain ⟨dC, iC, mC⟩ := RTile.exists_dev oC (j := C) hCb hC
  exact ⟨dB, dA, dC, iB, iA, iC,
    leafCheck2EAuto_sound (d := ⟨l.B.tile, l.A.tile, l.C.tile⟩) hh mB mA mC⟩

/-! ### Lists of leaves (one statement tree) -/

theorem rleaves1_sound {h : BoardSym} {k : Corner} {ls : List RLeaf1}
    (hall : ls.all (rleafCheck1 h k) = true) {l : RLeaf1} (hl : l ∈ ls) (c : Role → Pt)
    (θ : Role → ℝ) (hB : l.B.Has (c (.B k)) (θ (.B k))) (hT : l.T.Has (c (.T k)) (θ (.T k)))
    (hZ : l.Z.Has (c .Z) (θ .Z)) : LeafStmt1 h k c θ :=
  rleafCheck1_sound (List.all_eq_true.1 hall l hl) c θ hB hT hZ

theorem rleaves2W_sound {h : BoardSym} {k : Corner} {mu : ℚ} {ls : List RLeaf2W}
    (hall : ls.all (rleafCheck2W h k mu) = true) {l : RLeaf2W} (hl : l ∈ ls) (c : Role → Pt)
    (θ : Role → ℝ) (hB : l.B.Has (c (.B k)) (θ (.B k))) (hA : l.A.Has (c (.A k)) (θ (.A k))) :
    LeafStmt2W h k c θ :=
  rleafCheck2W_sound (List.all_eq_true.1 hall l hl) c θ hB hA

theorem rleaves2E_sound {h : BoardSym} {k : Corner} {mu : ℚ} {ls : List RLeaf2E}
    (hall : ls.all (rleafCheck2E h k mu) = true) {l : RLeaf2E} (hl : l ∈ ls) (C : Role)
    (hCb : roleBase C = 0) (c : Role → Pt) (θ : Role → ℝ)
    (hB : l.B.Has (c (.B k)) (θ (.B k))) (hA : l.A.Has (c (.A k)) (θ (.A k)))
    (hC : l.C.Has (c C) (θ C)) : LeafStmt2E h k C c θ :=
  rleafCheck2E_sound (List.all_eq_true.1 hall l hl) C hCb c θ hB hA hC

end Sq26.Leaf

#print axioms Sq26.Leaf.rleafCheck1_sound
#print axioms Sq26.Leaf.rleafCheck2W_sound
#print axioms Sq26.Leaf.rleafCheck2E_sound
