import Sq26Lean.Checker.Reason

/-!
Soundness of the checker: one cut step (helper 10).

An accepted cut step keeps the positivity of the state, and every admissible family in the
region of the old state is in the region of the new state.
-/

namespace SqCheck

open Sq26

private theorem sc_hullR_nil : hullR [] = (∅ : Set (ℝ × ℝ)) := by
  simp [hullR]

/-- The cut step on natural indices: if the removed piece is excluded, the new state is positive
and keeps the region. -/
private theorem sc_core {env : Env} {pc : ℕ → ℝ × ℝ} {pθ : ℕ → ℝ}
    {st : State} (hpos : StatePos env st) (hreg : Region env pc pθ st) {i a : ℕ}
    (hi : i < env.ctx.tiles.size) (ha : a < env.ctx.geo.K) (A B C : ℤ)
    (hX : InBinA env.ctx.geo a (pθ i) → pc i ∈ hullR (cutPoly A B C (getPoly st i a)).1 → False) :
    StatePos env (st.modify i (fun row => row.set! a (cutPoly A B C (getPoly st i a)).2)) ∧
      Region env pc pθ (st.modify i (fun row => row.set! a (cutPoly A B C (getPoly st i a)).2)) := by
  have hP : PosPoly (getPoly st i a) := hpos i hi a ha
  constructor
  · intro j hj b hb
    rcases getPoly_cut st i a (cutPoly A B C (getPoly st i a)).2 j b with h | ⟨_, _, h⟩
    · rw [h]; exact hpos j hj b hb
    · rw [h]; exact posPoly_cutPoly_snd A B C hP
  · intro j hj
    obtain ⟨b, hb, hbin, hc⟩ := hreg j hj
    rcases getPoly_cut st i a (cutPoly A B C (getPoly st i a)).2 j b with h | ⟨hji, hba, h⟩
    · exact ⟨b, hb, hbin, by rw [h]; exact hc⟩
    · subst hji; subst hba
      refine ⟨b, hb, hbin, ?_⟩
      rw [h]
      rcases le_total ((A : ℝ) * (pc j).1 + (B : ℝ) * (pc j).2) ((C : ℝ) / 1024) with hle | hle
      · exact mem_hullR_cutPoly_snd A B C hP hc hle
      · exact (hX hbin (mem_hullR_cutPoly_fst A B C hP hc hle)).elim

theorem stepCut_sound {env : Env} (henv : EnvOK env) {pc : ℕ → ℝ × ℝ} {pθ : ℕ → ℝ}
    (hadm : Admissible env pc pθ) {st : State} (hpos : StatePos env st)
    (hreg : Region env pc pθ st) {used : List ℕ} {i a A B C : ℤ} {r : Reason}
    {su : State × List ℕ} (h : stepCut env st used i a A B C r = .ok su) :
    StatePos env su.1 ∧ Region env pc pθ su.1 := by
  unfold stepCut at h
  rcases hi : idx? i env.ctx.tiles.size with _ | i'
  · rw [hi] at h; simp at h
  rcases ha : idx? a env.ctx.geo.K with _ | a'
  · rw [hi, ha] at h; simp at h
  rw [hi, ha] at h
  have hi' : i' < env.ctx.tiles.size := (idx?_some hi).2
  have ha' : a' < env.ctx.geo.K := (idx?_some ha).2
  dsimp only at h
  split at h
  · cases h
  · split at h
    · rename_i hemp
      have hnil : (cutPoly A B C (getPoly st i' a')).1 = [] := by
        simpa using hemp
      have hsu := Except.ok.inj h
      subst hsu
      refine sc_core hpos hreg hi' ha' A B C ?_
      intro _ hc
      rw [hnil, sc_hullR_nil] at hc
      exact hc
    · rcases hr : checkReason env st used i' a' (cutPoly A B C (getPoly st i' a')).1 r with e | used'
      · rw [hr] at h; cases h
      · rw [hr] at h
        have hsu := Except.ok.inj h
        subst hsu
        refine sc_core hpos hreg hi' ha' A B C ?_
        intro hbin hc
        exact checkReason_sound henv hadm hpos hreg hi' ha'
          (posPoly_cutPoly_fst A B C (hpos i' hi' a' ha')) hr hbin hc

end SqCheck
