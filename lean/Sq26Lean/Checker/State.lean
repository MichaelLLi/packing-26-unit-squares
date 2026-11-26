import Sq26Lean.Checker.Cut

/-!
Soundness of the checker, part F (helper 6): the state arrays, index tests and splits.

`getPoly st i a = (st.getD i #[]).getD a []` is the polygon of tile `i` and bin `a`.  The lemmas
say how `getPoly` changes under the three updates of `SqCheck.run` and at the root.
-/

namespace SqCheck

theorem idx?_some {i : ℤ} {n k : ℕ} (h : idx? i n = some k) : (k : ℤ) = i ∧ k < n := by
  unfold idx? at h
  split at h
  · rename_i hc
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
    injection h with h
    subst h
    omega
  · cases h

/-- After a cut step every cell is unchanged, except possibly the cell of the cut, which then
holds the new polygon. -/
theorem getPoly_cut (st : State) (i a : ℕ) (R : Poly) (i' a' : ℕ) :
    getPoly (st.modify i (fun row => row.set! a R)) i' a' = getPoly st i' a' ∨
      (i' = i ∧ a' = a ∧ getPoly (st.modify i (fun row => row.set! a R)) i' a' = R) := by
  unfold getPoly
  simp only [Array.getD_eq_getD_getElem?, Array.getElem?_modify]
  by_cases hi : i = i'
  · subst hi
    simp only [ite_true]
    rcases hrow : st[i]? with _ | row
    · left; simp
    · simp only [Option.map_some, Option.getD_some, Array.set!_eq_setIfInBounds,
        Array.getElem?_setIfInBounds]
      by_cases ha : a = a'
      · subst ha
        by_cases hlt : a < row.size
        · right; simp [hlt]
        · left
          simp [hlt]
      · left; simp [ha]
  · left; simp [hi]

private theorem st_cutPoly_nil (A B C : ℤ) : cutPoly A B C [] = ([], []) := rfl

theorem splitPoly_nil (kind v : ℤ) (side a : ℕ) : splitPoly kind v side a [] = [] := by
  unfold splitPoly
  simp only [st_cutPoly_nil]
  split_ifs <;> rfl

/-- After a split of tile `i` the cells of tile `i` are the split polygons. -/
theorem getPoly_split (st : State) (i : ℕ) (kind v : ℤ) (side : ℕ) (i' a' : ℕ) :
    getPoly (st.modify i (splitRow kind v side)) i' a' =
      if i' = i then splitPoly kind v side a' (getPoly st i' a') else getPoly st i' a' := by
  unfold getPoly splitRow
  simp only [Array.getD_eq_getD_getElem?, Array.getElem?_modify]
  by_cases hi : i = i'
  · subst hi
    simp only [ite_true]
    rcases hrow : st[i]? with _ | row
    · simp [splitPoly_nil]
    · simp only [Option.map_some, Option.getD_some, Array.getElem?_mapIdx]
      rcases row[a']? with _ | P
      · simp [splitPoly_nil]
      · simp
  · have hi' : ¬ i' = i := fun h => hi h.symm
    simp [hi, hi']

theorem getPoly_rootState (L : Frac) (geo : Geo) (n i a : ℕ) (hi : i < n) (ha : a < geo.K) :
    getPoly (rootState L geo n) i a = wallBox L geo a := by
  unfold getPoly rootState
  simp [hi, ha]

/-- Every cell of the root state is a wall box or empty. -/
theorem getPoly_rootState_cases (L : Frac) (geo : Geo) (n i a : ℕ) :
    getPoly (rootState L geo n) i a = wallBox L geo a ∨ getPoly (rootState L geo n) i a = [] := by
  by_cases hi : i < n
  · by_cases ha : a < geo.K
    · left; exact getPoly_rootState L geo n i a hi ha
    · right
      unfold getPoly rootState
      simp [hi, ha]
  · right
    unfold getPoly rootState
    simp [hi]

/-- The test of a leaf: all cells of the tile are empty. -/
theorem getPoly_of_all_empty (st : State) (i : ℕ)
    (h : (st.getD i #[]).all (·.isEmpty) = true) (a : ℕ) : getPoly st i a = [] := by
  unfold getPoly
  rw [Array.all_eq_true] at h
  by_cases ha : a < (st.getD i #[]).size
  · have h1 := h a ha
    rw [Array.getD_eq_getD_getElem? (xs := st.getD i #[]), Array.getElem?_eq_getElem ha]
    simpa using h1
  · rw [Array.getD_eq_getD_getElem? (xs := st.getD i #[]),
      Array.getElem?_eq_none (Nat.le_of_not_lt ha)]
    rfl

theorem pairTab_get (inner : Array Inner) (a b : ℕ) (ha : a < inner.size) (hb : b < inner.size) :
    ((mkPairTab inner).getD a #[]).getD b [] =
      pairFacets (inner.getD a default) (inner.getD b default) := by
  unfold mkPairTab
  simp [ha, hb]

theorem posPoly_splitPoly (kind v : ℤ) (side a : ℕ) {P : Poly} (hP : PosPoly P) :
    PosPoly (splitPoly kind v side a P) := by
  have hnil : PosPoly [] := fun p hp => by simp at hp
  unfold splitPoly
  dsimp only
  split_ifs <;>
    first
      | exact hnil
      | exact hP
      | exact posPoly_cutPoly_fst _ _ _ hP
      | exact posPoly_cutPoly_snd _ _ _ hP

/-- The two children of a split cover the parent. -/
theorem mem_hullR_splitPoly {kind : ℤ} (v : ℤ) (hk : kind = 0 ∨ kind = 1 ∨ kind = 2) (a : ℕ)
    {P : Poly} (hP : PosPoly P) {c : ℝ × ℝ} (hc : c ∈ hullR P) :
    c ∈ hullR (splitPoly kind v 0 a P) ∨ c ∈ hullR (splitPoly kind v 1 a P) := by
  rcases hk with rfl | rfl | rfl
  · have e0 : splitPoly 0 v 0 a P = (cutPoly 1 0 v P).2 := by simp [splitPoly]
    have e1 : splitPoly 0 v 1 a P = (cutPoly 1 0 v P).1 := by simp [splitPoly]
    rw [e0, e1]
    rcases le_total (((1 : ℤ) : ℝ) * c.1 + ((0 : ℤ) : ℝ) * c.2) ((v : ℝ) / 1024) with h | h
    · left; exact mem_hullR_cutPoly_snd 1 0 v hP hc h
    · right; exact mem_hullR_cutPoly_fst 1 0 v hP hc h
  · have e0 : splitPoly 1 v 0 a P = (cutPoly 0 1 v P).2 := by simp [splitPoly]
    have e1 : splitPoly 1 v 1 a P = (cutPoly 0 1 v P).1 := by simp [splitPoly]
    rw [e0, e1]
    rcases le_total (((0 : ℤ) : ℝ) * c.1 + ((1 : ℤ) : ℝ) * c.2) ((v : ℝ) / 1024) with h | h
    · left; exact mem_hullR_cutPoly_snd 0 1 v hP hc h
    · right; exact mem_hullR_cutPoly_fst 0 1 v hP hc h
  · by_cases h : (a : ℤ) ≥ v
    · right
      have e1 : splitPoly 2 v 1 a P = P := by
        have h' : ¬ (a : ℤ) < v := not_lt.mpr h
        simp [splitPoly, h']
      rw [e1]; exact hc
    · left
      have e0 : splitPoly 2 v 0 a P = P := by simp [splitPoly, h]
      rw [e0]; exact hc

end SqCheck
