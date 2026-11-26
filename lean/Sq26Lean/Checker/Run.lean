import Sq26Lean.Checker.StepCut

/-!
Soundness of the checker: the induction over the proof tree (helper 11).

If `run` accepts a subtree on the state `st`, then no admissible family lies in the region of
`st`.  At a split the two children start from the state of the parent with the polygons of one
tile replaced by their two halves (`splitRow`); the state holds nothing else, so nothing is
carried from one child to the other.
-/

namespace SqCheck

open Sq26

/-- Leaf `E`: no family lies in the region of a state in which all polygons of one tile are
empty. -/
theorem leaf_sound {env : Env} {pc : ℕ → ℝ × ℝ} {pθ : ℕ → ℝ} {st : State} {i : ℕ}
    (hi : i < env.ctx.tiles.size) (h : (st.getD i #[]).all (·.isEmpty) = true) :
    ¬ Region env pc pθ st := by
  intro hreg
  obtain ⟨a, -, -, hc⟩ := hreg i hi
  rw [getPoly_of_all_empty st i h a] at hc
  simp [hullR] at hc

/-- Split: both children keep positive denominators, and every family in the region of the
parent is in the region of one of the two children. -/
theorem split_sound {env : Env} {pc : ℕ → ℝ × ℝ} {pθ : ℕ → ℝ} {st : State}
    (hpos : StatePos env st) (hreg : Region env pc pθ st) (i : ℕ) {kind : ℤ} (v : ℤ)
    (hk : kind = 0 ∨ kind = 1 ∨ kind = 2) :
    (StatePos env (st.modify i (splitRow kind v 0)) ∧
        StatePos env (st.modify i (splitRow kind v 1))) ∧
      (Region env pc pθ (st.modify i (splitRow kind v 0)) ∨
        Region env pc pθ (st.modify i (splitRow kind v 1))) := by
  have hposS : ∀ side, StatePos env (st.modify i (splitRow kind v side)) := by
    intro side j hj b hb
    rw [getPoly_split]
    split_ifs
    · exact posPoly_splitPoly _ _ _ _ (hpos j hj b hb)
    · exact hpos j hj b hb
  refine ⟨⟨hposS 0, hposS 1⟩, ?_⟩
  by_cases hi : i < env.ctx.tiles.size
  · obtain ⟨a, ha, hbin, hc⟩ := hreg i hi
    have key : ∀ side, pc i ∈ hullR (splitPoly kind v side a (getPoly st i a)) →
        Region env pc pθ (st.modify i (splitRow kind v side)) := by
      intro side hs j hj
      by_cases hji : j = i
      · rw [hji]
        exact ⟨a, ha, hbin, by simp only [getPoly_split, ↓reduceIte]; exact hs⟩
      · obtain ⟨b, hb, hbin', hc'⟩ := hreg j hj
        exact ⟨b, hb, hbin', by simp only [getPoly_split, hji, ↓reduceIte]; exact hc'⟩
    rcases mem_hullR_splitPoly v hk a (hpos i hi a ha) hc with h0 | h1
    · exact Or.inl (key 0 h0)
    · exact Or.inr (key 1 h1)
  · left
    intro j hj
    have hji : j ≠ i := by omega
    obtain ⟨b, hb, hbin', hc'⟩ := hreg j hj
    exact ⟨b, hb, hbin', by simp only [getPoly_split, hji, ↓reduceIte]; exact hc'⟩

theorem run_sound {env : Env} (henv : EnvOK env) {pc : ℕ → ℝ × ℝ} {pθ : ℕ → ℝ}
    (hadm : Admissible env pc pθ) :
    ∀ (fuel : ℕ) (st : State) (steps : List Step) (used : List ℕ) (res : List Step × List ℕ),
      run env fuel st steps used = .ok res → StatePos env st → Region env pc pθ st → False := by
  intro fuel
  induction fuel with
  | zero =>
    intro st steps used res h
    simp [run] at h
  | succ fuel ih =>
    intro st steps used res h hpos hreg
    cases steps with
    | nil => simp [run] at h
    | cons s rest =>
      cases s with
      | cut i a A B C r =>
        simp only [run] at h
        cases hsc : stepCut env st used i a A B C r with
        | error e => rw [hsc] at h; simp at h
        | ok su =>
          rw [hsc] at h
          obtain ⟨hp, hr⟩ := stepCut_sound henv hadm hpos hreg hsc
          exact ih _ _ _ _ h hp hr
      | leaf i =>
        simp only [run] at h
        cases hx : idx? i env.ctx.tiles.size with
        | none => rw [hx] at h; simp at h
        | some i' =>
          rw [hx] at h
          simp only at h
          split at h
          · rename_i hall
            exact leaf_sound (idx?_some hx).2 hall hreg
          · simp at h
      | split i kind v =>
        simp only [run] at h
        cases hx : idx? i env.ctx.tiles.size with
        | none => rw [hx] at h; simp at h
        | some i' =>
          rw [hx] at h
          simp only at h
          split at h
          · simp at h
          · rename_i hk
            have hk' : kind = 0 ∨ kind = 1 ∨ kind = 2 := by
              have hk2 := hk
              simp at hk2
              by_cases h0 : kind = 0
              · exact Or.inl h0
              · by_cases h1 : kind = 1
                · exact Or.inr (Or.inl h1)
                · exact Or.inr (Or.inr (hk2 h0 h1))
            cases h1 : run env fuel (st.modify i' (splitRow kind v 0)) rest used with
            | error e => rw [h1] at h; simp at h
            | ok ru =>
              rw [h1] at h
              obtain ⟨⟨hp0, hp1⟩, hr⟩ := split_sound hpos hreg i' v hk'
              rcases hr with hr | hr
              · exact ih _ _ _ _ h1 hp0 hr
              · exact ih _ _ _ _ h hp1 hr

end SqCheck
