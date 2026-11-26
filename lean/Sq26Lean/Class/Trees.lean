import Sq26Lean.Tree.Inst
import Sq26Lean.Rules.Discharge
import SqCheck.ClassTrees

/-!
A class closed by lemma trees with several pieces and several patterns: the data and the checker
(agent L1).

This is the class certificate of LEAF_SPEC.md Sections 1 and 7 and of
`sq26/h1_open_piece/RESULTS.md`, Part 2.  A class is given by

* one header `cert` (board, marks, grid, tiles, assigned list), shared by all its trees;
* a list of patterns (`PatPiece`): a pattern symmetry, the tile numbers of the fifteen roles, and
  for each of the eight statements (four corners, two groups) a list of statement trees, each
  with its own restriction lines `RBINS` and `RHALF`;
* a list of exclusion trees (`excl`): trees without containment leaf, each with its restriction
  lines; such a tree shows that no family satisfies its restrictions.

The cover condition is tested on signatures, read from the restriction lines of the trees
themselves.  A signature gives one angle bin for every tile that has an `RBINS` line in some tree
(`rtiles`) and one side for every half-plane that occurs in an `RHALF` line (`atoms`; a line and
its opposite `RHALF i -A -B -C` are the two sides of one half-plane).  A tree admits a signature
when all its restriction lines hold for it.  The class passes when every signature is admitted by
an exclusion tree, or by one tree of each of the eight statements of one and the same pattern.
A square whose angle is a breakpoint lies in two bins and a centre on the boundary line lies on
both sides; a family always has at least one signature, which is all the proof needs.

The functions `exclCheck`, `distinctNats`, `negLine`, `lineEq`, `halfAdmit` and `allBits` are
defined in `SqCheck/ClassTrees.lean` (no Mathlib), which also holds the form with one header per
tree.

This file contains definitions only.  The soundness theorem is `classTreesOK_sound` in
`Class/Sound.lean`.
-/

namespace Sq26.Tree

open SqCheck CoreLemma

/-- One tree without its header: the lines `RHALF`, the lines `RBINS`, the proof tree, and the
margin `mu` of the parameter rule (used by the trees of group 2). -/
structure TreeItem where
  rhalf : List (Int × Int × Int × Int)
  rbins : List (Int × Int × Int)
  steps : List TStep
  mu : ℚ

/-- The tree certificate with the header `cert`. -/
def TreeItem.tc (cert : Cert) (t : TreeItem) : TCert := ⟨cert, t.rhalf, t.rbins, t.steps⟩

/-- Position of a corner in the lists of a pattern. -/
def cornerIdx : Corner → Nat
  | .SW => 0
  | .SE => 1
  | .NW => 2
  | .NE => 3

/-- Position of a role in the list `roleTiles` of a pattern: A SW, A SE, A NW, A NE, then B, then
T in the same order of corners, then CSE, CNE, Z. -/
def roleIdx : Role → Nat
  | .A k => cornerIdx k
  | .B k => 4 + cornerIdx k
  | .T k => 8 + cornerIdx k
  | .CSE => 12
  | .CNE => 13
  | .Z => 14

/-- A pattern with its trees: the pattern symmetry `(sw, fx, fy)`, the tile numbers (positions in
the TILES list) of the fifteen roles in the order of `roleIdx`, and the lists of trees of the
eight statements. -/
structure PatPiece where
  sw : Bool
  fx : Bool
  fy : Bool
  roleTiles : List Nat
  sw1 : List TreeItem
  sw2 : List TreeItem
  se1 : List TreeItem
  se2 : List TreeItem
  nw1 : List TreeItem
  nw2 : List TreeItem
  ne1 : List TreeItem
  ne2 : List TreeItem

/-- The tile number of a role in the pattern. -/
def PatPiece.tile (p : PatPiece) (j : Role) : Nat := p.roleTiles.getD (roleIdx j) 0

/-- The corner with the given coordinates. -/
def cornerOf : Bool → Bool → Corner
  | false, false => .SW
  | true, false => .SE
  | false, true => .NW
  | true, true => .NE

/-- The statement of the tree of the pattern at the corner `(east, north)` and the group. -/
def PatPiece.sel (p : PatPiece) (east north : Bool) (group : Nat) (mu : ℚ) : Sel :=
  { sw := p.sw, fx := p.fx, fy := p.fy, east := east, north := north, group := group,
    tB := p.tile (.B (cornerOf east north)), tT := p.tile (.T (cornerOf east north)),
    tZ := p.tile .Z, tA := p.tile (.A (cornerOf east north)),
    tC := p.tile (if north then .CNE else .CSE), mu := mu }

/-- The data of a class closed by lemma trees. -/
structure ClassTrees where
  cert : Cert
  pats : List PatPiece
  excl : List TreeItem
  rtiles : List Nat
  atoms : List (Int × Int × Int × Int)

/-! ### Trees -/

/-- All trees of one statement are accepted. -/
def itemsOK (cert : Cert) (sel : ℚ → Sel) (items : List TreeItem) : Bool :=
  items.all fun t => treeCheck (t.tc cert) (sel t.mu)

/-- All trees of the eight statements of a pattern are accepted. -/
def pieceTreesOK (cert : Cert) (p : PatPiece) : Bool :=
  itemsOK cert (p.sel false false 1) p.sw1 && itemsOK cert (p.sel false false 2) p.sw2 &&
  itemsOK cert (p.sel true false 1) p.se1 && itemsOK cert (p.sel true false 2) p.se2 &&
  itemsOK cert (p.sel false true 1) p.nw1 && itemsOK cert (p.sel false true 2) p.nw2 &&
  itemsOK cert (p.sel true true 1) p.ne1 && itemsOK cert (p.sel true true 2) p.ne2

/-- The role map of a pattern is well formed: fifteen pairwise distinct tile numbers below the
number `n` of tiles. -/
def patWellFormed (n : Nat) (p : PatPiece) : Bool :=
  p.roleTiles.length == 15 && distinctNats p.roleTiles && p.roleTiles.all fun i => decide (i < n)

/-! ### Signatures and the cover test -/

/-- The lines `RBINS` keep the bin of every tile of the assignment. -/
def binsAdmit (rbins : List (Int × Int × Int)) (asg : List (Nat × Nat)) : Bool :=
  asg.all fun ia => keepBin rbins ia.1 ia.2

/-- Every line `RBINS` names a tile of the list `rt`. -/
def rbinsInTiles (rt : List Nat) (rbins : List (Int × Int × Int)) : Bool :=
  rbins.all fun r => rt.any fun i => r.1 == (i : Int)

/-- The tree admits the signature. -/
def itemAdmit (atoms : List (Int × Int × Int × Int)) (bits : List Bool) (asg : List (Nat × Nat))
    (t : TreeItem) : Bool :=
  binsAdmit t.rbins asg && t.rhalf.all (halfAdmit atoms bits)

/-- The pattern admits the signature: one tree of each of the eight statements admits it. -/
def pieceAdmit (atoms : List (Int × Int × Int × Int)) (bits : List Bool)
    (asg : List (Nat × Nat)) (p : PatPiece) : Bool :=
  p.sw1.any (itemAdmit atoms bits asg) && p.sw2.any (itemAdmit atoms bits asg) &&
  p.se1.any (itemAdmit atoms bits asg) && p.se2.any (itemAdmit atoms bits asg) &&
  p.nw1.any (itemAdmit atoms bits asg) && p.nw2.any (itemAdmit atoms bits asg) &&
  p.ne1.any (itemAdmit atoms bits asg) && p.ne2.any (itemAdmit atoms bits asg)

/-- The signature is admitted by an exclusion tree or by a pattern. -/
def sigOK (D : ClassTrees) (asg : List (Nat × Nat)) (bits : List Bool) : Bool :=
  D.excl.any (itemAdmit D.atoms bits asg) || D.pats.any (pieceAdmit D.atoms bits asg)

/-- All assignments of a bin below `K` to the tiles of the list. -/
def allAssign (K : Nat) : List Nat → List (List (Nat × Nat))
  | [] => [[]]
  | i :: rt => (List.range K).flatMap fun a => (allAssign K rt).map fun asg => (i, a) :: asg

/-- The cover test: every signature is admitted. -/
def coverSigOK (K : Nat) (D : ClassTrees) : Bool :=
  (allAssign K D.rtiles).all fun asg => (allBits D.atoms.length).all fun bits => sigOK D asg bits

/-- Every line `RBINS` of every tree of the pattern names a tile of the list `rt`. -/
def pieceRbinsIn (rt : List Nat) (p : PatPiece) : Bool :=
  (p.sw1 ++ p.sw2 ++ p.se1 ++ p.se2 ++ p.nw1 ++ p.nw2 ++ p.ne1 ++ p.ne2).all fun t =>
    rbinsInTiles rt t.rbins

/-- The tests that do not run a tree: the header is the board and avoids the class, the patterns
are well formed, the restricted tiles are listed, and the cover test passes. -/
def classShapeOK (b : Board) (q : Nat × Nat × Nat × Nat) (D : ClassTrees) : Bool :=
  headerOK b q D.cert &&
  match mkCtx D.cert with
  | .error _ => false
  | .ok ctx =>
    D.pats.all (fun p => patWellFormed ctx.tiles.size p && pieceRbinsIn D.rtiles p) &&
    D.excl.all (fun t => rbinsInTiles D.rtiles t.rbins) &&
    coverSigOK ctx.geo.K D

/-- All trees of the class are accepted. -/
def classRunOK (D : ClassTrees) : Bool :=
  D.pats.all (pieceTreesOK D.cert) && D.excl.all fun t => exclCheck (t.tc D.cert)

/-- **The checker for a class closed by lemma trees.** -/
def classTreesOK (b : Board) (q : Nat × Nat × Nat × Nat) (D : ClassTrees) : Bool :=
  classShapeOK b q D && classRunOK D

end Sq26.Tree
