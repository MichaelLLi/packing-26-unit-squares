import Sq26Lean.Class.Trees

/-!
Soundness of the checker for exclusion trees (agent L1, helper 15).

`exclCheck tc` is the tree checker of agent L5 in which no leaf `H` is accepted.  If it accepts,
no family of tile poses that satisfies the class conditions satisfies the restriction lines of the
header.
-/

namespace Sq26.Tree

open SqCheck

theorem exclCheck_sound_tileFam {tc : TCert} {ctx : Ctx} (hctx : mkCtx tc.cert = .ok ctx)
    (hacc : exclCheck tc = true)
    (F : TileFam ⟨ctx, mkPairTab ctx.geo.inner⟩ tc.cert.L.toR)
    (hbins : BinsOK ctx.geo ctx.tiles.size tc.rbins F.pθ)
    (hhalf : HalfOK ctx.tiles.size tc.rhalf F.pc) : False := by
  have needs := treeNeeds_tileFam (envOK_of_mkCtx hctx) (mkCtx_ok hctx).L_d_pos
  unfold exclCheck at hacc
  rw [hctx] at hacc
  simp only at hacc
  split at hacc
  · cases hacc
  · rename_i st0 hst0
    split at hacc
    · cases hacc
    · rename_i res hres
      have hroot :=
        applyHalf_inv needs.half F tc.rhalf _ st0 hst0 (needs.root tc.rbins F hbins) hhalf
      exact runT_sound (S := fun _ => False) needs.cut needs.split needs.leafE
        (fun st hl F hF => by cases hl) _ _ _ _ _ hres F hroot

end Sq26.Tree
