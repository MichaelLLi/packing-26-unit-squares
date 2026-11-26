/-
SqCheck.TreeCheck -- the checker for statement trees (agent L5), computable part.

Imports `SqCheck.Tree` (the tree walk `runT` and the header restrictions) and `SqCheck.LeafCore`
(the leaf checker); no Mathlib.  The exclusion-certificate checker of helper L3b
(`SqCheck/Core.lean`, `SqCheck/Ref.lean`) is used unchanged.

At a leaf line `H` the checker computes the leaf domain of the node from its own state and runs
the leaf checker on it (`tileDom`, `leafOk`).  For each tile of the statement the domain is the
octagon of the eight bounds over all vertices of all non-empty polygons, and one run for every
non-empty bin.  The soundness proof is in `Sq26Lean/Tree/Sound.lean`.
-/
import SqCheck.Tree
import SqCheck.LeafCore

namespace Sq26.Tree

open SqCheck Sq26.Leaf

/-! ### The leaf domain of a node, computed from the state -/

/-- The linear functional `a x + b y` at the point denoted by `p`, as a rational. -/
def lin (a b : Rat) (p : SqCheck.Pt) : Rat :=
  a * ((p.x : Rat) / (p.d : Rat)) + b * ((p.y : Rat) / (p.d : Rat))

/-- The largest value of `f` on a list (0 on the empty list). -/
def maxOf (f : SqCheck.Pt → Rat) : List SqCheck.Pt → Rat
  | [] => 0
  | p :: ps => ps.foldr (fun q m => qmax (f q) m) (f p)

/-- The eight bounds of LEAF_SPEC.md Section 6 over a list of vertices. -/
def octOf (vs : List SqCheck.Pt) : Oct :=
  ⟨maxOf (lin 1 0) vs, maxOf (lin (-1) 0) vs, maxOf (lin 0 1) vs, maxOf (lin 0 (-1)) vs,
    maxOf (lin 1 1) vs, maxOf (lin (-1) (-1)) vs, maxOf (lin (-1) 1) vs, maxOf (lin 1 (-1)) vs⟩

/-- All vertices of the polygons of the bins `0, ..., K - 1` of one tile. -/
def rowVerts (K : Nat) (row : Array Poly) : List SqCheck.Pt :=
  (List.range K).flatMap fun a => row.getD a []

/-- The bins of a tile whose polygon is not empty. -/
def liveBins (K : Nat) (row : Array Poly) : List Nat :=
  (List.range K).filter fun a => !(row.getD a []).isEmpty

/-- `tan (θ/2)` for the direction `u / r` of angle `θ`: `sin θ / (1 + cos θ) = u.2 / (r + u.1)`. -/
def tHalf (u : Int × Int) (r : Int) : Rat := (u.2 : Rat) / ((r : Rat) + (u.1 : Rat))

/-- The direction `u / r` is a unit vector of the closed first quadrant. -/
def dirOk (u : Int × Int) (r : Int) : Bool :=
  decide (0 < r) && decide (0 ≤ u.1) && decide (0 ≤ u.2) &&
    decide (u.1 * u.1 + u.2 * u.2 = r * r)

/-- The two end directions of bin `a` are unit vectors of the first quadrant, in this order. -/
def binOk (geo : Geo) (a : Nat) : Bool :=
  dirOk (geo.U.getD a (1, 0)) (geo.R.getD a 1) &&
    dirOk (geo.U.getD (a + 1) (1, 0)) (geo.R.getD (a + 1) 1) &&
    decide (tHalf (geo.U.getD a (1, 0)) (geo.R.getD a 1)
      ≤ tHalf (geo.U.getD (a + 1) (1, 0)) (geo.R.getD (a + 1) 1))

/-- The run that consists of the bin `a` alone, with the offset of LEAF_SPEC.md Section 2:
`π/4` for a tilted role; for an axis-parallel role `0` if the bin lies below `π/4` (tested as
`(t + 1)² < 2` at its upper end) and `π/2` otherwise. -/
def binRun (geo : Geo) (tilted : Bool) (a : Nat) : Run :=
  let tlo := tHalf (geo.U.getD a (1, 0)) (geo.R.getD a 1)
  let thi := tHalf (geo.U.getD (a + 1) (1, 0)) (geo.R.getD (a + 1) 1)
  ⟨tlo, thi, if tilted then Off.quarter else if (thi + 1) * (thi + 1) < 2 then Off.zero
    else Off.half⟩

def minQ : List Rat → Rat
  | [] => 0
  | x :: xs => xs.foldl qmin x

def maxQ : List Rat → Rat
  | [] => 0
  | x :: xs => xs.foldl qmax x

/-- The ends of the hull of the deviation intervals of a list of runs.  The leaf checker tests
that every run lies in the hull, so this function needs no proof. -/
def hullEnds (tilted : Bool) (runs : List Run) : EndPt × EndPt :=
  if tilted then
    (⟨minQ (runs.map (·.tlo)), Off.quarter, false⟩, ⟨maxQ (runs.map (·.thi)), Off.quarter, false⟩)
  else
    let hs := runs.filter fun r => decide (r.off = Off.half)
    let zs := runs.filter fun r => decide (r.off = Off.zero)
    (if hs.isEmpty then ⟨minQ (zs.map (·.tlo)), Off.zero, false⟩
      else ⟨minQ (hs.map (·.tlo)), Off.half, false⟩,
     if zs.isEmpty then ⟨maxQ (hs.map (·.thi)), Off.half, false⟩
      else ⟨maxQ (zs.map (·.thi)), Off.zero, false⟩)

/-- The tile domain of one tile at a node: `none` if the tile has no non-empty polygon or if a
non-empty bin fails `binOk`. -/
def tileDom (geo : Geo) (tilted : Bool) (row : Array Poly) : Option RTile :=
  let live := liveBins geo.K row
  if live.isEmpty then none
  else if !(live.all (binOk geo)) then none
  else
    let runs := live.map (binRun geo tilted)
    some ⟨octOf (rowVerts geo.K row), runs, (hullEnds tilted runs).1, (hullEnds tilted runs).2⟩

/-! ### The statement of a tree -/

/-- The statement that a tree proves: the pattern symmetry `(sw, fx, fy)`, the corner (east or
west, north or south), the group (1, or anything else for group 2), the tile numbers (positions in
the TILES list) of the roles `B_k`, `T_k`, `Z`, `A_k`, `C_k`, and the margin `mu` of the parameter
rule of group 2. -/
structure Sel where
  sw : Bool
  fx : Bool
  fy : Bool
  east : Bool
  north : Bool
  group : Nat
  tB : Nat
  tT : Nat
  tZ : Nat
  tA : Nat
  tC : Nat
  mu : Rat

/-- `σx = -1` in the frame of the corner (LEAF_SPEC.md Section 2). -/
def Sel.nx (s : Sel) : Bool := Bool.xor s.east s.fx

/-- `σy = -1`. -/
def Sel.ny (s : Sel) : Bool := Bool.xor s.north s.fy

/-- `ε = -1`. -/
def Sel.ne (s : Sel) : Bool := Bool.xor (Bool.xor s.east s.north) (Bool.xor s.sw (Bool.xor s.fx s.fy))

/-- The test of a leaf `H`: the leaf checker on the leaf domain of the node. -/
def leafOk (geo : Geo) (ntiles : Nat) (s : Sel) (st : State) : Bool :=
  if s.group == 1 then
    decide (s.tB < ntiles) && decide (s.tT < ntiles) && decide (s.tZ < ntiles) &&
    match tileDom geo false (st.getD s.tB #[]), tileDom geo true (st.getD s.tT #[]),
        tileDom geo true (st.getD s.tZ #[]) with
    | some B, some T, some Z => rleafCheck1B s.sw s.nx s.ny s.ne ⟨B, T, Z⟩
    | _, _, _ => false
  else if s.east then
    decide (s.tB < ntiles) && decide (s.tA < ntiles) && decide (s.tC < ntiles) &&
    match tileDom geo false (st.getD s.tB #[]), tileDom geo false (st.getD s.tA #[]),
        tileDom geo false (st.getD s.tC #[]) with
    | some B, some A, some C => rleafCheck2EB s.sw s.nx s.ny s.ne s.mu ⟨B, A, C⟩
    | _, _, _ => false
  else
    decide (s.tB < ntiles) && decide (s.tA < ntiles) &&
    match tileDom geo false (st.getD s.tB #[]), tileDom geo false (st.getD s.tA #[]) with
    | some B, some A => rleafCheck2WB s.sw s.nx s.ny s.ne s.mu ⟨B, A⟩
    | _, _ => false

/-! ### Header restrictions and the checker -/

/-- A certificate of a statement tree: the header of an exclusion certificate (`cert`, whose
field `steps` is not used), the lines `RHALF i A B C`, the lines `RBINS i lo hi`, and the proof
tree. -/
structure TCert where
  cert : Cert
  rhalf : List (Int × Int × Int × Int)
  rbins : List (Int × Int × Int)
  steps : List TStep

/-- The initial state: the wall boxes, restricted by the lines `RBINS` and `RHALF`. -/
def initState (tc : TCert) (ctx : Ctx) : Option State :=
  applyHalf ctx.tiles.size
    (restrictBins tc.rbins (rootState tc.cert.L ctx.geo ctx.tiles.size)) tc.rhalf

/-- **The checker for statement trees.**  `treeCheck tc s = true` when the header passes the
checks of `SqCheck.mkCtx`, the restrictions are well formed, and the tree is consumed exactly with
every cut, split, leaf `E` and leaf `H` verified. -/
def treeCheck (tc : TCert) (s : Sel) : Bool :=
  match mkCtx tc.cert with
  | .error _ => false
  | .ok ctx =>
    match initState tc ctx with
    | none => false
    | some st0 =>
      match runT ⟨ctx, mkPairTab ctx.geo.inner⟩ (leafOk ctx.geo ctx.tiles.size s)
          (tc.steps.length + 1) st0 tc.steps (ctx.tiles.toList.foldl addUsed []) with
      | .error _ => false
      | .ok res => res.1.isEmpty

/-- The same computation as `treeCheck`, with the place and the message of a rejection:
`.error (k, msg)` where `k` is the number of proof steps after the failing one
(`steps.length + 1` for the header). -/
def treeRun (tc : TCert) (s : Sel) : Except (Nat × String) Unit :=
  match mkCtx tc.cert with
  | .error e => .error (tc.steps.length + 1, e)
  | .ok ctx =>
    match initState tc ctx with
    | none => .error (tc.steps.length + 1, "RHALF line")
    | some st0 =>
      match runT ⟨ctx, mkPairTab ctx.geo.inner⟩ (leafOk ctx.geo ctx.tiles.size s)
          (tc.steps.length + 1) st0 tc.steps (ctx.tiles.toList.foldl addUsed []) with
      | .error e => .error e
      | .ok res => if res.1.isEmpty then .ok () else .error (res.1.length - 1, "trailing lines")

end Sq26.Tree
