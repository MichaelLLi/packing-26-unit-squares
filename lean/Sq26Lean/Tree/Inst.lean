import Sq26Lean.Tree.Sound
import Sq26Lean.Checker.TreeInst

/-!
The tree checker of agent L5 with the invariant of the exclusion checker plugged in (integration,
agent L1).

`Sq26.Tree.treeCheck_sound` (agent L5) takes the six facts `TreeNeeds` about the exclusion
checker as a hypothesis.  `SqCheck.treeNeeds_tileFam` (agent L1) proves them for the families
`TileFam` (poses of the tiles that satisfy the conditions (C), (N), (A), (D) and (W)).  This file
joins the two: an accepted statement tree gives its statement for every such family whose angles
lie in the kept bins and whose centres lie in the half-planes of the header.
-/

namespace Sq26.Tree

open SqCheck

theorem treeCheck_sound_tileFam {tc : TCert} {s : Sel} {ctx : Ctx}
    (hctx : mkCtx tc.cert = .ok ctx) (hacc : treeCheck tc s = true)
    (F : TileFam ⟨ctx, mkPairTab ctx.geo.inner⟩ tc.cert.L.toR)
    (hbins : BinsOK ctx.geo ctx.tiles.size tc.rbins F.pθ)
    (hhalf : HalfOK ctx.tiles.size tc.rhalf F.pc) :
    s.Stmt (fun j => F.pc (s.roleTile j)) (fun j => F.pθ (s.roleTile j)) :=
  treeCheck_sound hctx
    (treeNeeds_tileFam (envOK_of_mkCtx hctx) (mkCtx_ok hctx).L_d_pos) hacc F hbins hhalf

end Sq26.Tree
