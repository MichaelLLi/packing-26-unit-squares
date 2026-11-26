import SqCheck.TreeSplitSound

/-!
SqCheck.TreeSplitMany -- several pieces of one statement tree checked by one process (agent L5).
Core Lean only.

`pieceCheckFast tc0 sel p` (file `SqCheck/TreeSplit.lean`) replays the first cuts `tc0.steps` for
every piece.  For small pieces this replay is most of the work.  `piecesCheckFast tc0 sel ps` does
the header checks and the replay of the first cuts once and then checks every piece of the list
`ps` with the same function `pieceOK`.  `piecesCheckFast_imp` states that every piece of the list
then passes `pieceCheckFast`, so that `treeSplit_imp` applies as before.
-/

namespace Sq26.Tree

open SqCheck

/-- **The check of several pieces of a statement tree in one go.**  As `pieceCheckFast`, with the
first cuts `tc0.steps` replayed once. -/
def piecesCheckFast (tc0 : TCert) (sel : Sel) (ps : List (List Seg × List TStep)) : Bool :=
  match mkCtx tc0.cert with
  | .error _ => false
  | .ok ctx =>
    match mkFEnv ctx with
    | .error _ => false
    | .ok env =>
      match initState tc0 ctx with
      | none => false
      | some st0 =>
        if !(posState st0) then false
        else
          match cutsF env (fastOf env st0) (ctx.tiles.toList.foldl addUsed []) tc0.steps with
          | none => false
          | some su => ps.all fun p => pieceOK env (leafOk ctx.geo ctx.tiles.size sel) su.2 su.1 p

/-- Every piece of an accepted list passes the check of one piece. -/
theorem piecesCheckFast_imp {tc0 : TCert} {sel : Sel} {ps : List (List Seg × List TStep)}
    (h : piecesCheckFast tc0 sel ps = true) : ∀ p ∈ ps, pieceCheckFast tc0 sel p = true := by
  intro p hp
  unfold piecesCheckFast at h
  unfold pieceCheckFast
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
            simp only [hctx, henv, hst0, hpos, hsu]
            exact List.all_eq_true.1 h p hp

end Sq26.Tree

#print axioms Sq26.Tree.piecesCheckFast_imp
