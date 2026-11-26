/-
SqCheck.TreeShare -- several statement trees with a common beginning, walked once (agent L5).
No Mathlib.

The eight statement trees of a class have the same header and, as written by f1's engine, the same
first steps: the cuts that close the root region before the first split (452,031 of 452,032 to
552,438 steps for class (7,10,13,17) at K = 270).  `treesCheckFast tc0 items` walks the common
cuts `tc0.steps` once with the cached step function `SqCheck.stepCutF` and then, from the state
reached, the rest of every tree with its own statement.

`Sq26Lean/Tree/Share.lean` proves: if `treesCheckFast tc0 items = true`, then for every
`(rest, s)` in `items` the tree `⟨tc0.cert, tc0.rhalf, tc0.rbins, tc0.steps ++ rest⟩` passes
`treeCheckFast` with the statement `s`.
-/
import SqCheck.TreeFast

namespace Sq26.Tree

open SqCheck

/-- Run a list of cut steps with the cached step function.  `none` if a step is not a cut or if a
cut is rejected. -/
def cutsF (env : FEnv) : FState → List Nat → List TStep → Option (FState × List Nat)
  | st, used, [] => some (st, used)
  | st, used, .cut i a A B C r :: rest =>
    match stepCutF env st used i a A B C r with
    | .error _ => none
    | .ok su => cutsF env su.1 su.2 rest
  | _, _, .split _ _ _ :: _ => none
  | _, _, .leaf _ :: _ => none
  | _, _, .hleaf :: _ => none

/-- The walk of the rest of one tree from a cached state: accepted and consumed exactly. -/
def restOK (env : FEnv) (lf : State → Bool) (st : FState) (used : List Nat)
    (steps : List TStep) : Bool :=
  match runTF env lf (steps.length + 1) st steps used with
  | .ok res => res.1.isEmpty
  | .error _ => false

/-- **Several statement trees with a common beginning.**  `tc0` holds the common header, the
common restriction lines and the common first steps, which must all be cuts; an item is the rest
of the steps of one tree and its statement. -/
def treesCheckFast (tc0 : TCert) (items : List (List TStep × Sel)) : Bool :=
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
          | some su =>
            items.all fun it => restOK env (leafOk ctx.geo ctx.tiles.size it.2) su.1 su.2 it.1

end Sq26.Tree
