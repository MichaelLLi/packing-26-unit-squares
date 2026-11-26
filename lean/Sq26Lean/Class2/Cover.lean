import Sq26Lean.Class.CoverSig

/-!
The cover test in directions: every family has an admitted signature (agent L1, helper 19).

`CellHas x y d`: the direction `d` lies in the cell with the end directions `x`, `y` (integer
vectors with non-negative coordinates, not zero).  If the lists of end directions pass `cellsOK`
and the cover test `coverOK2` passes, then for every assignment `dir` of a direction with
non-negative coordinates to every mark, and every list of sides, there is an assignment of cells
that contains the directions and is admitted.
-/

namespace Sq26.Tree

open SqCheck

/-- The direction `d` lies in the cell with the end directions `x` and `y`. -/
def CellHas (x y : Int × Int) (d : ℝ × ℝ) : Prop :=
  0 ≤ x.1 ∧ 0 ≤ x.2 ∧ x ≠ (0, 0) ∧ 0 ≤ y.1 ∧ 0 ≤ y.2 ∧ y ≠ (0, 0) ∧
  0 ≤ (x.1 : ℝ) * d.2 - (x.2 : ℝ) * d.1 ∧ 0 ≤ d.1 * (y.2 : ℝ) - d.2 * (y.1 : ℝ)

/-- The test of one end direction in `cellsOK`. -/
theorem cv_entry {b : Int × Int}
    (h : (decide (0 ≤ b.1) && decide (0 ≤ b.2) && !(b.1 == 0 && b.2 == 0)) = true) :
    0 ≤ b.1 ∧ 0 ≤ b.2 ∧ b ≠ (0, 0) := by
  obtain ⟨b1, b2⟩ := b
  simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true', Bool.and_eq_false_iff,
    beq_eq_false_iff_ne, ne_eq] at h
  refine ⟨h.1.1, h.1.2, ?_⟩
  intro h0
  rw [Prod.mk.injEq] at h0
  rcases h.2 with h2 | h2
  · exact h2 h0.1
  · exact h2 h0.2

/-- A direction on the left of the first end direction of a chain that ends with `(0, 1)` lies in
one of the cells of the chain. -/
theorem cv_chain (d : ℝ × ℝ) (hd1 : 0 ≤ d.1) :
    ∀ (l : List (Int × Int)) (a : Int × Int), l ≠ [] →
      0 ≤ (a.1 : ℝ) * d.2 - (a.2 : ℝ) * d.1 →
      (a :: l).getLast? = some (0, 1) →
      (∀ b ∈ a :: l, 0 ≤ b.1 ∧ 0 ≤ b.2 ∧ b ≠ (0, 0)) →
      ∃ c ∈ pairsOf (a :: l), CellHas c.1 c.2 d := by
  intro l
  induction l with
  | nil => intro a h; exact absurd rfl h
  | cons b l' ih =>
    intro a _ ha hlast hall
    have hA := hall a (by simp)
    have hB := hall b (by simp)
    by_cases hcase : 0 ≤ d.1 * (b.2 : ℝ) - d.2 * (b.1 : ℝ)
    · exact ⟨(a, b), by simp [pairsOf], hA.1, hA.2.1, hA.2.2, hB.1, hB.2.1, hB.2.2, ha, hcase⟩
    · by_cases hl : l' = []
      · subst hl
        exfalso
        apply hcase
        have hb : b = (0, 1) := by simpa using hlast
        subst hb
        simpa using hd1
      · have hb' : 0 ≤ (b.1 : ℝ) * d.2 - (b.2 : ℝ) * d.1 := by
          have := not_le.1 hcase
          nlinarith
        have hlast' : (b :: l').getLast? = some (0, 1) := by
          rw [List.getLast?_cons_cons] at hlast
          exact hlast
        obtain ⟨c, hc, hcell⟩ :=
          ih b hl hb' hlast' (fun x hx => hall x (List.mem_cons_of_mem _ hx))
        refine ⟨c, ?_, hcell⟩
        obtain ⟨b', l'', rfl⟩ := List.exists_cons_of_ne_nil hl
        simp only [pairsOf] at hc ⊢
        exact List.mem_cons_of_mem _ hc

/-- A direction with non-negative coordinates lies in one of the cells of a list of end
directions that passes the tests of `cellsOK`. -/
theorem cv_cell (d : ℝ × ℝ) (hd : 0 ≤ d.1 ∧ 0 ≤ d.2) (bps : List (Int × Int))
    (h : (bps.head? == some (1, 0) && bps.getLast? == some (0, 1) &&
      bps.all fun b => decide (0 ≤ b.1) && decide (0 ≤ b.2) && !(b.1 == 0 && b.2 == 0)) = true) :
    ∃ c ∈ pairsOf bps, CellHas c.1 c.2 d := by
  rw [Bool.and_eq_true, Bool.and_eq_true, beq_iff_eq, beq_iff_eq, List.all_eq_true] at h
  obtain ⟨⟨hh, hl⟩, hall⟩ := h
  match bps, hh, hl, hall with
  | [], hh, _, _ => simp at hh
  | [a], hh, hl, _ =>
    exfalso
    have h1 : a = (1, 0) := by simpa using hh
    have h2 : a = (0, 1) := by simpa using hl
    rw [h1] at h2
    exact absurd h2 (by decide)
  | a :: b :: l, hh, hl, hall =>
    have ha : a = (1, 0) := by simpa using hh
    subst ha
    refine cv_chain d hd.1 (b :: l) (1, 0) (by simp) (by simpa using hd.2) hl ?_
    intro x hx
    exact cv_entry (hall x hx)

/-- If the lists of end directions pass `cellsOK`, some assignment of cells contains the
directions. -/
theorem cv_asg (dir : ℕ → ℝ × ℝ) (hdir : ∀ m, 0 ≤ (dir m).1 ∧ 0 ≤ (dir m).2) :
    ∀ cells : List (Nat × List (Int × Int)), cellsOK cells = true →
      ∃ asg ∈ allCellAsg cells, ∀ e ∈ asg, CellHas e.2.1 e.2.2 (dir e.1) := by
  intro cells
  induction cells with
  | nil => intro _; exact ⟨[], by simp [allCellAsg], by simp⟩
  | cons e rest ih =>
    intro h
    unfold cellsOK at h
    rw [List.all_cons, Bool.and_eq_true] at h
    obtain ⟨asg, hasg, hall⟩ := ih h.2
    obtain ⟨c, hc, hcell⟩ := cv_cell (dir e.1) (hdir e.1) e.2 h.1
    refine ⟨(e.1, c.1, c.2) :: asg, ?_, ?_⟩
    · simp only [allCellAsg, List.mem_flatMap, List.mem_map]
      exact ⟨c, hc, asg, hasg, rfl⟩
    · intro x hx
      rcases List.mem_cons.1 hx with rfl | hx
      · exact hcell
      · exact hall x hx

theorem coverOK2_spec {cells : List (Nat × List (Int × Int))}
    {atoms : List (Int × Int × Int × Int)} {ex : List TView} {ps : List PatViews}
    (hc : cellsOK cells = true) (h : coverOK2 cells atoms ex ps = true) (dir : ℕ → ℝ × ℝ)
    (hdir : ∀ m, 0 ≤ (dir m).1 ∧ 0 ≤ (dir m).2) (bits : List Bool)
    (hbits : bits.length = atoms.length) :
    ∃ asg : List (Nat × (Int × Int) × (Int × Int)),
      (∀ e ∈ asg, CellHas e.2.1 e.2.2 (dir e.1)) ∧ sigOK2 ex ps atoms bits asg = true := by
  obtain ⟨asg, hasg, hall⟩ := cv_asg dir hdir cells hc
  refine ⟨asg, hall, ?_⟩
  unfold coverOK2 at h
  rw [List.all_eq_true] at h
  have h1 := h asg hasg
  rw [List.all_eq_true] at h1
  have hm := cs_mem_allBits bits
  rw [hbits] at hm
  exact h1 bits hm

end Sq26.Tree
