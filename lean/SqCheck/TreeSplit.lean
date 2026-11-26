/-
SqCheck.TreeSplit -- one statement tree checked in pieces (agent L5).  Core Lean only.

A statement tree is a run of cuts, then either a leaf or a split step followed by the proofs of
the two children.  The walk `runTF` handles the two children one after the other in one process.
This file states the check of ONE piece of a tree, so that the pieces can be checked by separate
processes: `pieceCheckFast tc0 sel p` replays the first cuts `tc0.steps` (as the shared walk of
`SqCheck/TreeShare.lean` does), then follows the way of the piece from the node after these cuts
(the cuts of every node on the way, with the step function of the walk, and the child of every
split on the way, with `splitTile`), and walks the subtree of the piece with `runTF` and the
leaf test of the statement.

`SqCheck/TreeSplitSound.lean` proves that a tree all of whose pieces pass this check passes
`treeCheckFast`.  The certificate, the class data and the cover test are not changed.
-/
import SqCheck.TreeShare

namespace Sq26.Tree

open SqCheck

/-- A statement tree cut at some of its split steps.  A piece is a complete subtree, walked in
one go; a node is a run of cuts, a split step, and the two children. -/
inductive Skel where
  | piece (sub : List TStep)
  | node (cuts : List TStep) (i kind v : Int) (l r : Skel)

/-- The steps of the tree in the order of the certificate. -/
def Skel.steps : Skel → List TStep
  | .piece sub => sub
  | .node cuts i kind v l r => cuts ++ (TStep.split i kind v :: (l.steps ++ r.steps))

/-- One stage of the way from the root to a piece: the cuts of a node, its split step, and the
child taken (0 or 1). -/
structure Seg where
  cuts : List TStep
  i : Int
  kind : Int
  v : Int
  side : Nat

/-- The pieces of the tree with their ways, in the order of the certificate. -/
def Skel.pieces : Skel → List (List Seg × List TStep)
  | .piece sub => [([], sub)]
  | .node cuts i kind v l r =>
    (l.pieces.map fun p => (Seg.mk cuts i kind v 0 :: p.1, p.2)) ++
      (r.pieces.map fun p => (Seg.mk cuts i kind v 1 :: p.1, p.2))

/-- Follow a way from the state `st`: the state of the node at its end.  Every run of cuts must
be accepted by the step function of the walk and leave the USED list `u` as it is; every split
must be a split that the walk accepts. -/
def descend (env : FEnv) (u : List Nat) : FState → List Seg → Option FState
  | st, [] => some st
  | st, s :: rest =>
    match cutsF env st u s.cuts with
    | none => none
    | some su =>
      if !(su.2 == u) then none
      else
        match idx? s.i env.ctx.tiles.size with
        | none => none
        | some j =>
          if !(s.kind == 0 || s.kind == 1 || s.kind == 2) then none
          else if s.side == 0 then descend env u (su.1.modify j (splitTile env s.kind s.v 0)) rest
          else if s.side == 1 then descend env u (su.1.modify j (splitTile env s.kind s.v 1)) rest
          else none

/-- The subtree `sub` is accepted from the state `st` and consumed exactly, and the USED list
`u` is the same after it. -/
def subOK (env : FEnv) (lf : State → Bool) (u : List Nat) (st : FState) (sub : List TStep) :
    Bool :=
  match runTF env lf (sub.length + 1) st sub u with
  | .ok res => res.1.isEmpty && res.2 == u
  | .error _ => false

/-- The piece `p` (its way and its subtree) is accepted from the state `st`. -/
def pieceOK (env : FEnv) (lf : State → Bool) (u : List Nat) (st : FState)
    (p : List Seg × List TStep) : Bool :=
  match descend env u st p.1 with
  | none => false
  | some s => subOK env lf u s p.2

/-- **The check of one piece of a statement tree.**  `tc0` holds the header, the restriction
lines and the first steps of the tree, which must all be cuts; `p` is the way of the piece from
the node after these cuts, and its subtree. -/
def pieceCheckFast (tc0 : TCert) (sel : Sel) (p : List Seg × List TStep) : Bool :=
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
          | some su => pieceOK env (leafOk ctx.geo ctx.tiles.size sel) su.2 su.1 p

end Sq26.Tree
