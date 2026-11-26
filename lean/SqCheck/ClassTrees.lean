/-
SqCheck.ClassTrees -- the checker for a class closed by lemma trees, every tree with its own
header (agent L1).  No Mathlib.

A class is given by patterns and exclusion trees (`ClassData`).  A pattern has a pattern symmetry,
the MARKS of its fifteen roles, and for each of the eight statements (four corners, two groups) a
list of statement trees.  Every tree is a complete tree certificate `TCert` with its own header:
its own angle grid, its own TILES list and its own restriction lines `RBINS`, `RHALF`.  The tile
numbers of the roles in a tree are the positions of the role marks in the TILES list of that tree.

The cover test speaks in directions, not in bin numbers.  For every restricted mark the end
directions of all bin ranges `RBINS` of all trees (integer vectors of the grids of these trees),
together with `(1, 0)` and `(0, 1)`, are sorted by angle; two neighbours form a cell.  A signature
assigns one cell to every restricted mark and one side to every half-plane `RHALF`.  A tree admits
a signature when, for each of its restricted tiles, the cell of the mark of the tile lies inside
one of its bin ranges (two comparisons of integer cross products), and each of its half-plane
lines is the chosen side.  The class passes when every signature is admitted by an exclusion tree
or by one tree in each of the eight lists of one pattern.

`Sq26Lean/Class2/Sound.lean` proves that `classTreesOK2 b q D = true` gives side at least `U` for
every family of the class.
-/
import SqCheck.TreeFast
import SqCheck.Boards

namespace Sq26.Tree

open SqCheck

/-! ### Small list functions -/

/-- The entries of a list of natural numbers are pairwise distinct. -/
def distinctNats : List Nat → Bool
  | [] => true
  | a :: l => !(l.contains a) && distinctNats l

/-- The opposite line `RHALF i -A -B -C`. -/
def negLine (l : Int × Int × Int × Int) : Int × Int × Int × Int :=
  (l.1, -l.2.1, -l.2.2.1, -l.2.2.2)

def lineEq (l l' : Int × Int × Int × Int) : Bool :=
  l.1 == l'.1 && l.2.1 == l'.2.1 && l.2.2.1 == l'.2.2.1 && l.2.2.2 == l'.2.2.2

/-- The line `l` holds for the sides `bits` of the half-planes `atoms`: it is an atom whose bit is
`true`, or the opposite of an atom whose bit is `false`. -/
def halfAdmit : List (Int × Int × Int × Int) → List Bool → Int × Int × Int × Int → Bool
  | a :: as, b :: bs, l => (lineEq l a && b) || (lineEq l (negLine a) && !b) || halfAdmit as bs l
  | _, _, _ => false

/-- All lists of `m` sides. -/
def allBits : Nat → List (List Bool)
  | 0 => [[]]
  | m + 1 => (allBits m).flatMap fun bs => [true :: bs, false :: bs]

/-! ### The data of a class -/

/-- A statement tree with the margin `mu` of the parameter rule (used by the trees of group 2). -/
structure TItem where
  tc : TCert
  mu : Rat

/-- A pattern with its trees: the pattern symmetry `(sw, fx, fy)`, the marks of the fifteen roles
in the order A SW, A SE, A NW, A NE, B SW, B SE, B NW, B NE, T SW, T SE, T NW, T NE, CSE, CNE, Z,
and the lists of trees of the eight statements. -/
structure PatTrees where
  sw : Bool
  fx : Bool
  fy : Bool
  marks : List Nat
  sw1 : List TItem
  sw2 : List TItem
  se1 : List TItem
  se2 : List TItem
  nw1 : List TItem
  nw2 : List TItem
  ne1 : List TItem
  ne2 : List TItem

/-- The data of a class closed by lemma trees. -/
structure ClassData where
  pats : List PatTrees
  excl : List TCert

/-- The tile number of the mark `m` in a header: its position in the TILES list (the length of
the list if the mark is not a tile). -/
def tileOf (cert : Cert) (m : Nat) : Nat := cert.tiles.idxOf (Int.ofNat m)

/-- Position of the corner `(east, north)` among SW, SE, NW, NE. -/
def cidx (east north : Bool) : Nat := (if east then 1 else 0) + (if north then 2 else 0)

/-- The mark at position `i` of the role list. -/
def PatTrees.mark (p : PatTrees) (i : Nat) : Nat := p.marks.getD i 0

/-- The statement of a tree of the pattern at the corner `(east, north)` and the group, for a tree
with the header `cert`. -/
def PatTrees.sel (p : PatTrees) (cert : Cert) (east north : Bool) (group : Nat) (mu : Rat) : Sel :=
  { sw := p.sw, fx := p.fx, fy := p.fy, east := east, north := north, group := group,
    tB := tileOf cert (p.mark (4 + cidx east north)),
    tT := tileOf cert (p.mark (8 + cidx east north)),
    tZ := tileOf cert (p.mark 14),
    tA := tileOf cert (p.mark (cidx east north)),
    tC := tileOf cert (p.mark (if north then 13 else 12)),
    mu := mu }

/-- All trees of a pattern. -/
def PatTrees.items (p : PatTrees) : List TItem :=
  p.sw1 ++ p.sw2 ++ p.se1 ++ p.se2 ++ p.nw1 ++ p.nw2 ++ p.ne1 ++ p.ne2

/-! ### The trees are accepted -/

/-- All trees of one statement are accepted (reference step function). -/
def itemsOK2 (p : PatTrees) (east north : Bool) (group : Nat) (items : List TItem) : Bool :=
  items.all fun t => treeCheck t.tc (p.sel t.tc.cert east north group t.mu)

/-- All trees of the eight statements of a pattern are accepted. -/
def patTreesOK (p : PatTrees) : Bool :=
  itemsOK2 p false false 1 p.sw1 && itemsOK2 p false false 2 p.sw2 &&
  itemsOK2 p true false 1 p.se1 && itemsOK2 p true false 2 p.se2 &&
  itemsOK2 p false true 1 p.nw1 && itemsOK2 p false true 2 p.nw2 &&
  itemsOK2 p true true 1 p.ne1 && itemsOK2 p true true 2 p.ne2

/-- All trees of the class are accepted. -/
def classRunOK2 (D : ClassData) : Bool := D.pats.all patTreesOK && D.excl.all exclCheck

/-- The same with the cached step function. -/
def itemsFastOK (p : PatTrees) (east north : Bool) (group : Nat) (items : List TItem) : Bool :=
  items.all fun t => treeCheckFast t.tc (p.sel t.tc.cert east north group t.mu)

def patTreesFastOK (p : PatTrees) : Bool :=
  itemsFastOK p false false 1 p.sw1 && itemsFastOK p false false 2 p.sw2 &&
  itemsFastOK p true false 1 p.se1 && itemsFastOK p true false 2 p.se2 &&
  itemsFastOK p false true 1 p.nw1 && itemsFastOK p false true 2 p.nw2 &&
  itemsFastOK p true true 1 p.ne1 && itemsFastOK p true true 2 p.ne2

def classRunFastOK (D : ClassData) : Bool := D.pats.all patTreesFastOK && D.excl.all exclCheckFast

/-! ### What the cover test reads from a tree -/

/-- The part of a tree certificate that the cover test reads: the number of bins, the grid
directions, the marks of the tiles, and the restriction lines. -/
structure TView where
  K : Nat
  U : Array (Int × Int)
  tiles : Array Nat
  rbins : List (Int × Int × Int)
  rhalf : List (Int × Int × Int × Int)

def viewD (tc : TCert) : TView :=
  match mkCtx tc.cert with
  | .ok ctx => ⟨ctx.geo.K, ctx.geo.U, ctx.tiles, tc.rbins, tc.rhalf⟩
  | .error _ => ⟨0, #[], #[], tc.rbins, tc.rhalf⟩

/-- The views of the trees of the eight statements of a pattern. -/
structure PatViews where
  sw1 : List TView
  sw2 : List TView
  se1 : List TView
  se2 : List TView
  nw1 : List TView
  nw2 : List TView
  ne1 : List TView
  ne2 : List TView

def PatTrees.views (p : PatTrees) : PatViews :=
  ⟨p.sw1.map fun t => viewD t.tc, p.sw2.map fun t => viewD t.tc,
   p.se1.map fun t => viewD t.tc, p.se2.map fun t => viewD t.tc,
   p.nw1.map fun t => viewD t.tc, p.nw2.map fun t => viewD t.tc,
   p.ne1.map fun t => viewD t.tc, p.ne2.map fun t => viewD t.tc⟩

/-- The views of all trees of a class. -/
def ClassData.views (D : ClassData) : List TView :=
  D.excl.map viewD ++ D.pats.flatMap fun p => p.items.map fun t => viewD t.tc

/-! ### Signatures and the cover test -/

/-- Cross product of two integer vectors. -/
def crossI (u v : Int × Int) : Int := u.1 * v.2 - u.2 * v.1

/-- The cell with the end directions `x`, `y` lies in the range of the bins `lo, ..., hi` of the
grid of the view: `lo` and `hi` are bin numbers, the direction `lo` of the grid is not after `x`,
and `y` is not after the direction `hi + 1` of the grid. -/
def rangeHas (v : TView) (lo hi : Int) (x y : Int × Int) : Bool :=
  decide (0 ≤ lo) && decide (lo ≤ hi) && decide (hi < Int.ofNat v.K) &&
  decide (0 ≤ crossI (v.U.getD lo.toNat (1, 0)) x) &&
  decide (0 ≤ crossI y (v.U.getD (hi.toNat + 1) (1, 0)))

/-- The lines `RBINS` of the view hold for the cells `asg` (pairs of a mark and the two end
directions of its cell): for every line, the mark of its tile has a cell, and the cell lies in the
range of a line of the same tile. -/
def binsAdmit2 (v : TView) (asg : List (Nat × (Int × Int) × (Int × Int))) : Bool :=
  v.rbins.all fun r =>
    match asg.find? (fun e => e.1 == v.tiles.getD r.1.toNat 0) with
    | none => false
    | some e => v.rbins.any fun r' => r'.1 == r.1 && rangeHas v r'.2.1 r'.2.2 e.2.1 e.2.2

/-- The line `RHALF i A B C` of a tree with the tile number replaced by the mark of the tile. -/
def markLine (v : TView) (l : Int × Int × Int × Int) : Int × Int × Int × Int :=
  (Int.ofNat (v.tiles.getD l.1.toNat 0), l.2.1, l.2.2.1, l.2.2.2)

/-- The tree admits the signature. -/
def viewAdmit (atoms : List (Int × Int × Int × Int)) (bits : List Bool)
    (asg : List (Nat × (Int × Int) × (Int × Int))) (v : TView) : Bool :=
  binsAdmit2 v asg && v.rhalf.all fun l => halfAdmit atoms bits (markLine v l)

/-- The pattern admits the signature: one tree of each of the eight statements admits it. -/
def patAdmit (atoms : List (Int × Int × Int × Int)) (bits : List Bool)
    (asg : List (Nat × (Int × Int) × (Int × Int))) (pv : PatViews) : Bool :=
  pv.sw1.any (viewAdmit atoms bits asg) && pv.sw2.any (viewAdmit atoms bits asg) &&
  pv.se1.any (viewAdmit atoms bits asg) && pv.se2.any (viewAdmit atoms bits asg) &&
  pv.nw1.any (viewAdmit atoms bits asg) && pv.nw2.any (viewAdmit atoms bits asg) &&
  pv.ne1.any (viewAdmit atoms bits asg) && pv.ne2.any (viewAdmit atoms bits asg)

/-- The signature is admitted by an exclusion tree or by a pattern. -/
def sigOK2 (ex : List TView) (ps : List PatViews) (atoms : List (Int × Int × Int × Int))
    (bits : List Bool) (asg : List (Nat × (Int × Int) × (Int × Int))) : Bool :=
  ex.any (viewAdmit atoms bits asg) || ps.any (patAdmit atoms bits asg)

/-- The pairs of neighbours of a list. -/
def pairsOf : List (Int × Int) → List ((Int × Int) × (Int × Int))
  | a :: b :: l => (a, b) :: pairsOf (b :: l)
  | _ => []

/-- All assignments of a cell to every restricted mark. -/
def allCellAsg : List (Nat × List (Int × Int)) → List (List (Nat × (Int × Int) × (Int × Int)))
  | [] => [[]]
  | e :: rest =>
    (pairsOf e.2).flatMap fun c => (allCellAsg rest).map fun asg => (e.1, c.1, c.2) :: asg

/-- The lists of end directions are well formed: each starts with `(1, 0)`, ends with `(0, 1)`,
and consists of non-zero vectors with non-negative coordinates. -/
def cellsOK (cells : List (Nat × List (Int × Int))) : Bool :=
  cells.all fun e =>
    e.2.head? == some (1, 0) && e.2.getLast? == some (0, 1) &&
    e.2.all fun b => decide (0 ≤ b.1) && decide (0 ≤ b.2) && !(b.1 == 0 && b.2 == 0)

/-- The cover test: every signature is admitted. -/
def coverOK2 (cells : List (Nat × List (Int × Int))) (atoms : List (Int × Int × Int × Int))
    (ex : List TView) (ps : List PatViews) : Bool :=
  (allCellAsg cells).all fun asg =>
    (allBits atoms.length).all fun bits => sigOK2 ex ps atoms bits asg

/-! ### The end directions and half-planes of a class, computed from its trees

These two functions need no proof: the soundness theorem holds for every list of cells that passes
`cellsOK` and every list of half-planes. -/

/-- The end directions of the bin ranges of a view, with the marks of their tiles. -/
def viewEnds (v : TView) : List (Nat × (Int × Int)) :=
  v.rbins.flatMap fun r =>
    [(v.tiles.getD r.1.toNat 0, v.U.getD r.2.1.toNat (1, 0)),
     (v.tiles.getD r.1.toNat 0, v.U.getD (r.2.2.toNat + 1) (1, 0))]

/-- Insert a direction into a list sorted by angle; a direction parallel to an entry is dropped. -/
def insDir (b : Int × Int) : List (Int × Int) → List (Int × Int)
  | [] => [b]
  | a :: l =>
    if crossI a b == 0 then a :: l
    else if decide (0 < crossI b a) then b :: a :: l
    else a :: insDir b l

def mkCells (vs : List TView) : List (Nat × List (Int × Int)) :=
  let ends := vs.flatMap viewEnds
  (ends.map (·.1)).eraseDups.map fun m =>
    (m, (ends.filter fun e => e.1 == m).foldl (fun acc e => insDir e.2 acc) [(1, 0), (0, 1)])

def mkAtoms (vs : List TView) : List (Int × Int × Int × Int) :=
  (vs.flatMap fun v => v.rhalf.map (markLine v)).foldl
    (fun acc l => if acc.any (fun a => lineEq l a || lineEq l (negLine a)) then acc else acc ++ [l])
    []

/-! ### The checker -/

/-- The header of a tree is the board and avoids the class, and it passes `mkCtx`. -/
def treeHeadOK (b : Board) (q : Nat × Nat × Nat × Nat) (tc : TCert) : Bool :=
  headerOK b q tc.cert &&
  match mkCtx tc.cert with
  | .ok _ => true
  | .error _ => false

/-- Every role mark is a tile of the tree, at the position that `tileOf` gives. -/
def roleOK (marks : List Nat) (tc : TCert) : Bool :=
  match mkCtx tc.cert with
  | .error _ => false
  | .ok ctx =>
    marks.all fun m =>
      decide (tileOf tc.cert m < ctx.tiles.size) && ctx.tiles.getD (tileOf tc.cert m) 0 == m

/-- A pattern is well formed: fifteen pairwise distinct role marks, and every tree has a good
header in which the role marks are tiles. -/
def patShapeOK (b : Board) (q : Nat × Nat × Nat × Nat) (p : PatTrees) : Bool :=
  p.marks.length == 15 && distinctNats p.marks &&
  p.items.all fun t => treeHeadOK b q t.tc && roleOK p.marks t.tc

/-- The tests that do not walk a tree, for given lists of cells and half-planes. -/
def classShapeWith (b : Board) (q : Nat × Nat × Nat × Nat) (D : ClassData)
    (cells : List (Nat × List (Int × Int))) (atoms : List (Int × Int × Int × Int)) : Bool :=
  D.pats.all (patShapeOK b q) && D.excl.all (treeHeadOK b q) && cellsOK cells &&
  coverOK2 cells atoms (D.excl.map viewD) (D.pats.map PatTrees.views)

/-- The tests that do not walk a tree. -/
def classShapeOK2 (b : Board) (q : Nat × Nat × Nat × Nat) (D : ClassData) : Bool :=
  classShapeWith b q D (mkCells D.views) (mkAtoms D.views)

/-- **The checker for a class closed by lemma trees** (reference step function). -/
def classTreesOK2 (b : Board) (q : Nat × Nat × Nat × Nat) (D : ClassData) : Bool :=
  classShapeOK2 b q D && classRunOK2 D

/-- **The checker for a class closed by lemma trees** (cached step function). -/
def classTreesFastOK (b : Board) (q : Nat × Nat × Nat × Nat) (D : ClassData) : Bool :=
  classShapeOK2 b q D && classRunFastOK D

end Sq26.Tree
