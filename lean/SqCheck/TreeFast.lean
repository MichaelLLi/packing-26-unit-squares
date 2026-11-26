/-
SqCheck.TreeFast -- the checker for statement trees with the cached step function of
`SqCheck/Fast.lean` (agent L1).  No Mathlib.

`treeCheckFast tc s` performs the computation of `Sq26.Tree.treeCheck tc s` (agent L5,
`SqCheck/TreeCheck.lean`) with `SqCheck.stepCutF` in place of `SqCheck.stepCut`: the initial
state is the one of `treeCheck` (`initState`), turned into a cached state, and a leaf `H` is tested
on the plain state of the node.  `exclCheck` and `exclCheckFast` are the same walks in which no
leaf `H` is accepted (exclusion trees).

`Sq26Lean/Checker/TreeFastSound.lean` proves `treeCheckFast tc s = true → treeCheck tc s = true`
and `exclCheckFast tc = true → exclCheck tc = true`.
-/
import SqCheck.TreeCheck
import SqCheck.Fast

namespace Sq26.Tree

open SqCheck

/-- The plain state of a cached state. -/
def plainOf (st : FState) : State := st.map fun t => t.cells.map (·.poly)

/-- The cached state of a plain state. -/
def fastOf (env : FEnv) (st : State) : FState :=
  st.map fun row => mkTile env (row.mapIdx fun a P => mkCell (env.base.getD a []) P)

/-- All vertices of all polygons of the state have positive denominators. -/
def posState (st : State) : Bool :=
  st.all fun row => row.all fun P => P.all fun p => decide (0 < p.d)

/-- `runT` with the cached step function. -/
def runTF (env : FEnv) (leafOk : State → Bool) :
    Nat → FState → List TStep → List Nat → Except (Nat × String) (List TStep × List Nat)
  | 0, _, steps, _ => .error (steps.length, "out of fuel")
  | fuel + 1, st, steps, used =>
    match steps with
    | [] => .error (0, "unexpected end of proof")
    | .cut i a A B C r :: rest =>
      match stepCutF env st used i a A B C r with
      | .error e => .error (rest.length, e)
      | .ok su => runTF env leafOk fuel su.1 rest su.2
    | .leaf i :: rest =>
      match idx? i env.ctx.tiles.size with
      | none => .error (rest.length, "E index")
      | some i =>
        if (st.getD i emptyTile).cells.all (·.poly.isEmpty) then .ok (rest, used)
        else .error (rest.length, "tile not empty at E")
    | .hleaf :: rest =>
      if leafOk (plainOf st) then .ok (rest, used)
      else .error (rest.length, "containment leaf not verified")
    | .split i kind v :: rest =>
      match idx? i env.ctx.tiles.size with
      | none => .error (rest.length, "split")
      | some i =>
        if !(kind == 0 || kind == 1 || kind == 2) then .error (rest.length, "split")
        else
          match runTF env leafOk fuel (st.modify i (splitTile env kind v 0)) rest used with
          | .error e => .error e
          | .ok ru => runTF env leafOk fuel (st.modify i (splitTile env kind v 1)) ru.1 ru.2

/-- The walk of a tree certificate with the leaf test `lf`, reference step function, with the
place and the message of a rejection. -/
def treeRunG (lf : Ctx → State → Bool) (tc : TCert) : Except (Nat × String) Unit :=
  match mkCtx tc.cert with
  | .error e => .error (tc.steps.length + 1, e)
  | .ok ctx =>
    match initState tc ctx with
    | none => .error (tc.steps.length + 1, "RHALF line")
    | some st0 =>
      match runT ⟨ctx, mkPairTab ctx.geo.inner⟩ (lf ctx) (tc.steps.length + 1) st0 tc.steps
          (ctx.tiles.toList.foldl addUsed []) with
      | .error e => .error e
      | .ok res => if res.1.isEmpty then .ok () else .error (res.1.length - 1, "trailing lines")

/-- The same walk with the cached step function. -/
def treeRunFastG (lf : Ctx → State → Bool) (tc : TCert) : Except (Nat × String) Unit :=
  match mkCtx tc.cert with
  | .error e => .error (tc.steps.length + 1, e)
  | .ok ctx =>
    match mkFEnv ctx with
    | .error e => .error (tc.steps.length + 1, e)
    | .ok env =>
      match initState tc ctx with
      | none => .error (tc.steps.length + 1, "RHALF line")
      | some st0 =>
        if !(posState st0) then .error (tc.steps.length + 1, "denominator")
        else
          match runTF env (lf ctx) (tc.steps.length + 1) (fastOf env st0) tc.steps
              (ctx.tiles.toList.foldl addUsed []) with
          | .error e => .error e
          | .ok res =>
            if res.1.isEmpty then .ok () else .error (res.1.length - 1, "trailing lines")

/-- **The checker for statement trees, cached.** -/
def treeCheckFast (tc : TCert) (s : Sel) : Bool :=
  match treeRunFastG (fun ctx => leafOk ctx.geo ctx.tiles.size s) tc with
  | .ok _ => true
  | .error _ => false

/-- The checker for an exclusion tree: the tree checker in which no leaf `H` is accepted. -/
def exclCheck (tc : TCert) : Bool :=
  match mkCtx tc.cert with
  | .error _ => false
  | .ok ctx =>
    match initState tc ctx with
    | none => false
    | some st0 =>
      match runT ⟨ctx, mkPairTab ctx.geo.inner⟩ (fun _ => false)
          (tc.steps.length + 1) st0 tc.steps (ctx.tiles.toList.foldl addUsed []) with
      | .error _ => false
      | .ok res => res.1.isEmpty

/-- **The checker for exclusion trees, cached.** -/
def exclCheckFast (tc : TCert) : Bool :=
  match treeRunFastG (fun _ _ => false) tc with
  | .ok _ => true
  | .error _ => false

end Sq26.Tree
