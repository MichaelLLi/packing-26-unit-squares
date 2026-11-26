import Sq26Lean.Class.Trees

/-!
Soundness of the cover test on signatures (agent L1, helper 16).

A family of tile poses has a signature: a bin `a i` for every tile and, for every half-plane of
the list `atoms`, the side on which the centre of its tile lies (`famBits`).  If the cover test
`coverSigOK` passes, this signature is admitted (`coverSigOK_spec`), and a tree that admits the
signature of a family has its restriction lines satisfied by the family (`itemAdmit_sound`).
-/

namespace Sq26.Tree

open SqCheck

/-- The line `RHALF i A B C` holds for the centres `pos` (indexed by tile number). -/
def HalfLineOK (n : ℕ) (pos : ℕ → ℝ × ℝ) (l : Int × Int × Int × Int) : Prop :=
  ∀ i, idx? l.1 n = some i →
    (l.2.1 : ℝ) * (pos i).1 + (l.2.2.1 : ℝ) * (pos i).2 ≤ (l.2.2.2 : ℝ) / 1024

theorem halfOK_iff (n : ℕ) (rhalf : List (Int × Int × Int × Int)) (pos : ℕ → ℝ × ℝ) :
    HalfOK n rhalf pos ↔ ∀ l ∈ rhalf, HalfLineOK n pos l :=
  Iff.rfl

open Classical in
/-- The sides of the half-planes `atoms` for the centres `pos`. -/
noncomputable def famBits (n : ℕ) (pos : ℕ → ℝ × ℝ) (atoms : List (Int × Int × Int × Int)) :
    List Bool :=
  atoms.map fun a => decide (HalfLineOK n pos a)

theorem famBits_length (n : ℕ) (pos : ℕ → ℝ × ℝ) (atoms : List (Int × Int × Int × Int)) :
    (famBits n pos atoms).length = atoms.length := by
  simp [famBits]

theorem cs_lineEq {l a : Int × Int × Int × Int} (h : lineEq l a = true) : l = a := by
  obtain ⟨l1, l2, l3, l4⟩ := l
  obtain ⟨a1, a2, a3, a4⟩ := a
  simp only [lineEq, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  subst h1 h2 h3 h4
  rfl

theorem cs_neg {n : ℕ} {pos : ℕ → ℝ × ℝ} {a : Int × Int × Int × Int}
    (h : ¬ HalfLineOK n pos a) : HalfLineOK n pos (negLine a) := by
  unfold HalfLineOK at h
  push Not at h
  obtain ⟨i, hi, hlt⟩ := h
  intro i' hi'
  have hi'' : idx? a.1 n = some i' := hi'
  rw [hi] at hi''
  obtain rfl := Option.some.inj hi''
  show ((-a.2.1 : ℤ) : ℝ) * (pos i).1 + ((-a.2.2.1 : ℤ) : ℝ) * (pos i).2
    ≤ ((-a.2.2.2 : ℤ) : ℝ) / 1024
  push_cast
  linarith

/-- A line that `halfAdmit` accepts for the sides of a family holds for the family. -/
theorem halfAdmit_famBits {n : ℕ} {pos : ℕ → ℝ × ℝ} (atoms : List (Int × Int × Int × Int))
    (l : Int × Int × Int × Int) (h : halfAdmit atoms (famBits n pos atoms) l = true) :
    HalfLineOK n pos l := by
  induction atoms with
  | nil => simp [halfAdmit] at h
  | cons a as ih =>
    simp only [famBits, List.map_cons, halfAdmit, Bool.or_eq_true, Bool.and_eq_true] at h
    rcases h with (⟨hl, hb⟩ | ⟨hl, hb⟩) | h
    · have hla : l = a := cs_lineEq hl
      subst hla
      exact @of_decide_eq_true _ (Classical.propDecidable _) hb
    · have hla : l = negLine a := cs_lineEq hl
      subst hla
      have hna : ¬ HalfLineOK n pos a := by
        intro hc
        simp [hc] at hb
      exact cs_neg hna
    · exact ih h

private theorem cs_mem_allAssign (K : ℕ) (a : ℕ → ℕ) (ha : ∀ i, a i < K) (rt : List ℕ) :
    (rt.map fun i => (i, a i)) ∈ allAssign K rt := by
  induction rt with
  | nil => simp [allAssign]
  | cons i rt ih =>
    simp only [List.map_cons, allAssign, List.mem_flatMap, List.mem_range, List.mem_map]
    exact ⟨a i, ha i, _, ih, rfl⟩

theorem cs_mem_allBits (bits : List Bool) : bits ∈ allBits bits.length := by
  induction bits with
  | nil => simp [allBits]
  | cons b bs ih =>
    simp only [List.length_cons, allBits, List.mem_flatMap]
    refine ⟨bs, ih, ?_⟩
    cases b <;> simp

/-- The signature of a family is among the enumerated signatures, so it is admitted when the
cover test passes. -/
theorem coverSigOK_spec {K : ℕ} {D : ClassTrees} (h : coverSigOK K D = true) (a : ℕ → ℕ)
    (ha : ∀ i, a i < K) (n : ℕ) (pos : ℕ → ℝ × ℝ) :
    sigOK D (D.rtiles.map fun i => (i, a i)) (famBits n pos D.atoms) = true := by
  unfold coverSigOK at h
  rw [List.all_eq_true] at h
  have h1 := h _ (cs_mem_allAssign K a ha D.rtiles)
  rw [List.all_eq_true] at h1
  have hm := cs_mem_allBits (famBits n pos D.atoms)
  rw [famBits_length] at hm
  exact h1 _ hm

/-- If every line `RBINS` names a tile of `rt` and the lines keep the bins `a i` of the tiles of
`rt`, they keep the bin `a i` of every tile. -/
theorem binsAdmit_keep {rt : List ℕ} {rbins : List (Int × Int × Int)} {a : ℕ → ℕ}
    (hin : rbinsInTiles rt rbins = true)
    (hadm : binsAdmit rbins (rt.map fun i => (i, a i)) = true) (i : ℕ) :
    keepBin rbins i (a i) = true := by
  by_cases hi : i ∈ rt
  · unfold binsAdmit at hadm
    rw [List.all_eq_true] at hadm
    exact hadm (i, a i) (List.mem_map.mpr ⟨i, hi, rfl⟩)
  · have hno : (rbins.any fun r => r.1 == (i : Int)) = false := by
      rw [List.any_eq_false]
      intro r hr hri
      unfold rbinsInTiles at hin
      rw [List.all_eq_true] at hin
      have hr' := hin r hr
      rw [List.any_eq_true] at hr'
      obtain ⟨i', hi', he⟩ := hr'
      have h1 : r.1 = (i' : Int) := by simpa using he
      have h2 : r.1 = (i : Int) := by simpa using hri
      have h3 : i' = i := by exact_mod_cast h1.symm.trans h2
      exact hi (h3 ▸ hi')
    unfold keepBin
    rw [hno]
    rfl

/-- A tree that admits the signature of a family has its restriction lines satisfied by the
family. -/
theorem itemAdmit_sound {geo : Geo} {n : ℕ} {rt : List ℕ}
    {atoms : List (Int × Int × Int × Int)} {t : TreeItem} {a : ℕ → ℕ} {ang : ℕ → ℝ}
    {pos : ℕ → ℝ × ℝ} (hin : rbinsInTiles rt t.rbins = true)
    (hadm : itemAdmit atoms (famBits n pos atoms) (rt.map fun i => (i, a i)) t = true)
    (ha : ∀ i, i < n → a i < geo.K ∧
      InBin (geo.U.getD (a i) (1, 0)) (geo.U.getD (a i + 1) (1, 0)) (geo.R.getD (a i) 1)
        (geo.R.getD (a i + 1) 1) (Real.cos (ang i)) (Real.sin (ang i))) :
    BinsOK geo n t.rbins ang ∧ HalfOK n t.rhalf pos := by
  unfold itemAdmit at hadm
  rw [Bool.and_eq_true] at hadm
  obtain ⟨hb, hh⟩ := hadm
  refine ⟨?_, ?_⟩
  · intro i hi
    exact ⟨a i, (ha i hi).1, binsAdmit_keep hin hb i, (ha i hi).2⟩
  · rw [halfOK_iff]
    rw [List.all_eq_true] at hh
    intro l hl
    exact halfAdmit_famBits atoms l (hh l hl)

end Sq26.Tree
