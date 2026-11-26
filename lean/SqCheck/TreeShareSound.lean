import SqCheck.TreeShare

/-!
Soundness of the shared walk of several statement trees (agent L5).

`treesCheckFast tc0 items` (file `SqCheck/TreeShare.lean`) walks the common first cuts of several
trees once.  `treesCheckFast_imp` states that an accepted shared walk gives `treeCheckFast` for
every single tree `⟨tc0.cert, tc0.rhalf, tc0.rbins, tc0.steps ++ rest⟩` with its statement.
Together with `treeCheckFast_imp` (agent L1, `Sq26Lean/Checker/TreeFastSound.lean`) and
`treeCheck_sound` this gives the statement of every tree.  The file uses core Lean only.
-/

namespace Sq26.Tree

open SqCheck

/-- The walk of `pre ++ rest`, where `pre` is a list of accepted cuts, is the walk of `rest` from
the state after the cuts. -/
theorem runTF_append (env : FEnv) (lf : State → Bool) :
    ∀ (pre : List TStep) (st : FState) (used : List Nat) (su : FState × List Nat),
      cutsF env st used pre = some su →
      ∀ (fuel : Nat) (rest : List TStep),
        runTF env lf (pre.length + fuel) st (pre ++ rest) used = runTF env lf fuel su.1 rest su.2
  | [], st, used, su, h, fuel, rest => by
    simp only [cutsF] at h
    cases h
    simp
  | .cut i a A B C r :: pre, st, used, su, h, fuel, rest => by
    simp only [cutsF] at h
    have hlen : (TStep.cut i a A B C r :: pre).length + fuel = (pre.length + fuel) + 1 := by
      simp only [List.length_cons]
      omega
    rw [hlen, List.cons_append]
    simp only [runTF]
    split at h
    · cases h
    · rename_i su0 hsu0
      rw [hsu0]
      exact runTF_append env lf pre su0.1 su0.2 su h fuel rest
  | .split _ _ _ :: _, _, _, _, h, _, _ => by simp [cutsF] at h
  | .leaf _ :: _, _, _, _, h, _, _ => by simp [cutsF] at h
  | .hleaf :: _, _, _, _, h, _, _ => by simp [cutsF] at h

/-- **Soundness of the shared walk.**  If `treesCheckFast tc0 items = true`, every tree with the
header and the restriction lines of `tc0` and the steps `tc0.steps ++ rest` passes `treeCheckFast`
with its statement. -/
theorem treesCheckFast_imp {tc0 : TCert} {items : List (List TStep × Sel)}
    (h : treesCheckFast tc0 items = true) :
    ∀ it ∈ items,
      treeCheckFast ⟨tc0.cert, tc0.rhalf, tc0.rbins, tc0.steps ++ it.1⟩ it.2 = true := by
  intro it hit
  unfold treesCheckFast at h
  split at h
  · cases h
  · rename_i ctx hctx
    split at h
    · cases h
    · rename_i env henv
      split at h
      · cases h
      · rename_i st0 hst0
        split at h
        · cases h
        · rename_i hpos
          split at h
          · cases h
          · rename_i su hsu
            have hit' := List.all_eq_true.1 h it hit
            unfold restOK at hit'
            have happ := runTF_append env (leafOk ctx.geo ctx.tiles.size it.2) tc0.steps _ _ su hsu
              (it.1.length + 1) it.1
            have hst0' : initState ⟨tc0.cert, tc0.rhalf, tc0.rbins, tc0.steps ++ it.1⟩ ctx
                = some st0 := hst0
            have hlen : (tc0.steps ++ it.1).length + 1 = tc0.steps.length + (it.1.length + 1) := by
              rw [List.length_append]
              omega
            unfold treeCheckFast treeRunFastG
            simp only [hctx, henv, hst0', hpos, hlen, happ]
            split at hit'
            · rename_i res hres
              rw [hres]
              simp only [hit']
              rfl
            · cases hit'

end Sq26.Tree

#print axioms Sq26.Tree.treesCheckFast_imp
