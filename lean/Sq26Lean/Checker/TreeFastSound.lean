import Sq26Lean.Checker.Fast
import SqCheck.TreeFast

/-!
The cached checker for statement trees accepts only what the reference checker accepts
(agent L1, helper 18).

`treeCheckFast` and `exclCheckFast` (`SqCheck/TreeFast.lean`) walk the tree with the cached step
function `stepCutF`.  The simulation of `Sq26Lean/Checker/Fast.lean` (`absF`, `FStateOK`,
`fast_stepCut`, `fast_absF_split`, ...) carries over to the tree walk: a leaf `H` is tested on the
plain state `plainOf st = absF st`.
-/

namespace Sq26.Tree

open SqCheck

/-- The plain state of a cached state is the state that the simulation of
`Sq26Lean/Checker/Fast.lean` uses. -/
theorem tf_plainOf (st : FState) : plainOf st = absF st := rfl

/-- The cached tree walk is simulated by the reference tree walk. -/
theorem tf_run (env : FEnv) (hE : FEnvOK env) (leafOk : State → Bool) : ∀ (fuel : Nat)
    (st : FState) (steps : List TStep) (used : List Nat) (r : List TStep × List Nat),
    FStateOK env st → runTF env leafOk fuel st steps used = .ok r →
    runT ⟨env.ctx, mkPairTab env.ctx.geo.inner⟩ leafOk fuel (absF st) steps used = .ok r
  | 0, st, steps, used, r, _, h => by simp [runTF] at h
  | fuel + 1, st, [], used, r, _, h => by simp [runTF] at h
  | fuel + 1, st, .cut i a A B C rr :: rest, used, r, hS, h => by
    simp only [runTF] at h
    simp only [runT]
    rcases hsc : stepCutF env st used i a A B C rr with e | su
    · rw [hsc] at h; dsimp only at h; cases h
    · rw [hsc] at h
      dsimp only at h
      obtain ⟨h1, h2⟩ := fast_stepCut env hE st hS used i a A B C rr su hsc
      rw [h1]
      exact tf_run env hE leafOk fuel su.1 rest su.2 r h2 h
  | fuel + 1, st, .leaf i :: rest, used, r, hS, h => by
    simp only [runTF] at h
    simp only [runT]
    rcases hi : idx? i env.ctx.tiles.size with _ | i'
    · rw [hi] at h; dsimp only at h; cases h
    · rw [hi] at h
      dsimp only at h ⊢
      rw [fast_leaf st i']
      exact h
  | fuel + 1, st, .hleaf :: rest, used, r, hS, h => by
    simp only [runTF, tf_plainOf] at h
    simp only [runT]
    exact h
  | fuel + 1, st, .split i kind v :: rest, used, r, hS, h => by
    simp only [runTF] at h
    simp only [runT]
    rcases hi : idx? i env.ctx.tiles.size with _ | i'
    · rw [hi] at h; dsimp only at h; cases h
    · rw [hi] at h
      dsimp only at h ⊢
      split at h
      · cases h
      · rename_i hk
        simp only [hk, Bool.false_eq_true, ↓reduceIte]
        rcases hr1 : runTF env leafOk fuel (st.modify i' (splitTile env kind v 0)) rest used
          with e | ru
        · rw [hr1] at h; dsimp only at h; cases h
        · rw [hr1] at h
          dsimp only at h
          have h1 := tf_run env hE leafOk fuel _ rest used ru
            (fast_ok_modify env st hS i' _ (fast_ok_splitTile env kind v 0)) hr1
          rw [fast_absF_split] at h1
          rw [h1]
          dsimp only
          have h2 := tf_run env hE leafOk fuel _ ru.1 ru.2 r
            (fast_ok_modify env st hS i' _ (fast_ok_splitTile env kind v 1)) h
          rw [fast_absF_split] at h2
          exact h2

/-- The plain state of the cached state of `st` is `st`. -/
theorem tf_absF_fastOf (env : FEnv) (st : State) : absF (fastOf env st) = st := by
  unfold absF fastOf
  apply Array.ext_getElem?
  intro i
  simp only [Array.getElem?_map]
  cases st[i]? with
  | none => rfl
  | some row =>
    simp only [Option.map_some]
    congr 1
    show (row.mapIdx fun a P => mkCell (env.base.getD a []) P).map (·.poly) = row
    apply Array.ext_getElem?
    intro j
    simp only [Array.getElem?_map, Array.getElem?_mapIdx]
    cases row[j]? with
    | none => rfl
    | some P => rfl

/-- The cached state of a plain state with positive denominators is well formed. -/
theorem tf_ok_fastOf (env : FEnv) (st : State) (hp : posState st = true) :
    FStateOK env (fastOf env st) := by
  intro i t ht
  unfold fastOf at ht
  rw [Array.getElem?_map] at ht
  rcases hx : st[i]? with _ | row
  · rw [hx] at ht; cases ht
  · rw [hx] at ht
    simp only [Option.map_some, Option.some.injEq] at ht
    subst ht
    refine ⟨_, rfl, ?_⟩
    intro b c hbc
    rw [Array.getElem?_mapIdx] at hbc
    rcases hy : row[b]? with _ | P
    · rw [hy] at hbc; cases hbc
    · rw [hy] at hbc
      simp only [Option.map_some, Option.some.injEq] at hbc
      subst hbc
      refine ⟨P, rfl, ?_⟩
      unfold posState at hp
      rw [Array.all_eq_true] at hp
      obtain ⟨hi, rfl⟩ := Array.getElem?_eq_some_iff.1 hx
      obtain ⟨hb, rfl⟩ := Array.getElem?_eq_some_iff.1 hy
      have h1 := hp i hi
      rw [Array.all_eq_true] at h1
      have h2 := h1 b hb
      rw [List.all_eq_true] at h2
      intro p hp'
      exact of_decide_eq_true (h2 p hp')

/-- An accepting cached walk gives an accepting reference walk from the same initial state. -/
theorem tf_runG {lf : Ctx → State → Bool} {tc : TCert} {u : Unit}
    (h : treeRunFastG lf tc = .ok u) :
    ∃ ctx st0 res, mkCtx tc.cert = .ok ctx ∧ initState tc ctx = some st0 ∧
      runT ⟨ctx, mkPairTab ctx.geo.inner⟩ (lf ctx) (tc.steps.length + 1) st0 tc.steps
        (ctx.tiles.toList.foldl addUsed []) = .ok res ∧ res.1.isEmpty = true := by
  unfold treeRunFastG at h
  rcases hc : mkCtx tc.cert with e | ctx
  · rw [hc] at h; dsimp only at h; cases h
  rw [hc] at h
  dsimp only at h
  rcases he : mkFEnv ctx with e | env
  · rw [he] at h; dsimp only at h; cases h
  rw [he] at h
  dsimp only at h
  obtain ⟨hctx, hE⟩ := fast_mkFEnv hc he
  subst hctx
  rcases hi : initState tc env.ctx with _ | st0
  · rw [hi] at h; dsimp only at h; cases h
  rw [hi] at h
  dsimp only at h
  split at h
  · cases h
  rename_i hpos
  rcases hr : runTF env (lf env.ctx) (tc.steps.length + 1) (fastOf env st0) tc.steps
      (env.ctx.tiles.toList.foldl addUsed []) with e | res
  · rw [hr] at h; dsimp only at h; cases h
  rw [hr] at h
  dsimp only at h
  split at h
  swap
  · cases h
  rename_i hemp
  have h1 := tf_run env hE (lf env.ctx) _ _ _ _ res
    (tf_ok_fastOf env st0 (by simpa using hpos)) hr
  rw [tf_absF_fastOf] at h1
  exact ⟨env.ctx, st0, res, rfl, hi, h1, hemp⟩

theorem treeCheckFast_imp {tc : TCert} {s : Sel} (h : treeCheckFast tc s = true) :
    treeCheck tc s = true := by
  unfold treeCheckFast at h
  rcases hr : treeRunFastG (fun ctx => leafOk ctx.geo ctx.tiles.size s) tc with e | u
  · rw [hr] at h; cases h
  obtain ⟨ctx, st0, res, hc, hi, hrun, hemp⟩ := tf_runG hr
  unfold treeCheck
  rw [hc]
  dsimp only
  rw [hi]
  dsimp only
  rw [hrun]
  exact hemp

theorem exclCheckFast_imp {tc : TCert} (h : exclCheckFast tc = true) : exclCheck tc = true := by
  unfold exclCheckFast at h
  rcases hr : treeRunFastG (fun _ _ => false) tc with e | u
  · rw [hr] at h; cases h
  obtain ⟨ctx, st0, res, hc, hi, hrun, hemp⟩ := tf_runG hr
  unfold exclCheck
  rw [hc]
  dsimp only
  rw [hi]
  dsimp only
  rw [hrun]
  exact hemp

end Sq26.Tree
