/-
SqCheck.Tree -- the tree walk of a statement tree (agent L5): `SqCheck.run` of `SqCheck/Ref.lean`
with one more step type, the leaf line `H` of LEAF_SPEC.md Section 5, and the header lines
`RHALF` and `RBINS`.

Imports `SqCheck.Ref` only (no Mathlib).  The test of a leaf `H` is a parameter `leafOk` of
`runT`; the checker for statement trees (`Sq26Lean/Tree/Check.lean`) passes the leaf checker on
the leaf domain computed from the state.
-/
import SqCheck.Ref

namespace Sq26.Tree

open SqCheck

/-- A step of a statement tree: the steps of an exclusion certificate, and the leaf line `H`. -/
inductive TStep where
  | cut (i a : Int) (A B C : Int) (r : Reason)
  | split (i kind v : Int)
  | leaf (i : Int)
  | hleaf

/-- Consume one subtree of a statement tree.  This is `SqCheck.run` with one more case: at a
leaf `H` the test `leafOk` is applied to the state of the node. -/
def runT (env : Env) (leafOk : State → Bool) :
    Nat → State → List TStep → List Nat → Except (Nat × String) (List TStep × List Nat)
  | 0, _, steps, _ => .error (steps.length, "out of fuel")
  | fuel + 1, st, steps, used =>
    match steps with
    | [] => .error (0, "unexpected end of proof")
    | .cut i a A B C r :: rest =>
      match stepCut env st used i a A B C r with
      | .error e => .error (rest.length, e)
      | .ok su => runT env leafOk fuel su.1 rest su.2
    | .leaf i :: rest =>
      match idx? i env.ctx.tiles.size with
      | none => .error (rest.length, "E index")
      | some i =>
        if (st.getD i #[]).all (·.isEmpty) then .ok (rest, used)
        else .error (rest.length, "tile not empty at E")
    | .hleaf :: rest =>
      if leafOk st then .ok (rest, used)
      else .error (rest.length, "containment leaf not verified")
    | .split i kind v :: rest =>
      match idx? i env.ctx.tiles.size with
      | none => .error (rest.length, "split")
      | some i =>
        if !(kind == 0 || kind == 1 || kind == 2) then .error (rest.length, "split")
        else
          match runT env leafOk fuel (st.modify i (splitRow kind v 0)) rest used with
          | .error e => .error e
          | .ok ru => runT env leafOk fuel (st.modify i (splitRow kind v 1)) ru.1 ru.2

/-! ### Header restrictions -/

/-- Tile `i` keeps bin `a`: it has no `RBINS` line, or `a` lies in the range of one of its
lines. -/
def keepBin (rbins : List (Int × Int × Int)) (i a : Nat) : Bool :=
  !(rbins.any fun r => r.1 == (i : Int)) ||
    rbins.any fun r => r.1 == (i : Int) && decide (r.2.1 ≤ (a : Int)) && decide ((a : Int) ≤ r.2.2)

/-- The state with the polygons of the removed bins emptied. -/
def restrictBins (rbins : List (Int × Int × Int)) (st : State) : State :=
  st.mapIdx fun i row => row.mapIdx fun a P => if keepBin rbins i a then P else []

/-- The polygons of one tile cut to the half-plane `A x + B y ≤ C/1024`. -/
def halfRow (A B C : Int) (row : Array Poly) : Array Poly := row.map fun P => (cutPoly A B C P).2

/-- Apply the lines `RHALF`; `none` if a tile number is out of range or `(A, B) = (0, 0)`. -/
def applyHalf (ntiles : Nat) (st : State) : List (Int × Int × Int × Int) → Option State
  | [] => some st
  | r :: rest =>
    match idx? r.1 ntiles with
    | none => none
    | some i =>
      if r.2.1 == 0 && r.2.2.1 == 0 then none
      else applyHalf ntiles (st.modify i (halfRow r.2.1 r.2.2.1 r.2.2.2)) rest

end Sq26.Tree
