/-
SqCheck.Core -- exact, pure building blocks of the exclusion-certificate checker.

Imports nothing (Lean core only).  All decisions are comparisons of `Int`.
No `partial`, no `Float`, no `unsafe`.

Conventions
* A point is `Pt x y d` with `d > 0`; it denotes `(x/d, y/d)`.
* A polygon is a `List Pt`; its meaning is the convex hull of the listed points.
  The order of the list carries no meaning.  `[]` is the empty set.
* A fraction is `Frac n d` with `d > 0`.
* A facet is an integer triple `(nx, ny, h)`; it denotes the closed half-plane
  `nx * x + ny * y <= h` (real coordinates).
-/
namespace SqCheck

/-! ### Points, fractions -/

structure Pt where
  x : Int
  y : Int
  d : Int
deriving Repr, Inhabited

abbrev Poly := List Pt

structure Frac where
  n : Int
  d : Int
deriving Repr, Inhabited

structure Facet where
  nx : Int
  ny : Int
  h : Int
deriving Repr, Inhabited

/-- gcd of three integers, as a non-negative `Int`. -/
def gcd3 (a b c : Int) : Int :=
  Int.ofNat (Nat.gcd (Nat.gcd a.natAbs b.natAbs) c.natAbs)

/-- Divide the homogeneous coordinates by their gcd.  Denotes the same point. -/
def Pt.norm (p : Pt) : Pt :=
  let g := gcd3 p.x p.y p.d
  if g ≤ 1 then p else { x := p.x / g, y := p.y / g, d := p.d / g }

/-- Equality of the denoted points (cross multiplication; needs `d > 0` on both). -/
def Pt.same (p q : Pt) : Bool :=
  p.x * q.d == q.x * p.d && p.y * q.d == q.y * p.d

/-- Strict lexicographic order of the denoted points, first `x` then `y`. -/
def Pt.lexLt (p q : Pt) : Bool :=
  let a := p.x * q.d
  let b := q.x * p.d
  a < b || (a == b && p.y * q.d < q.y * p.d)

/-- Add a point to a vertex list unless the list already contains the same point. -/
def addPt (l : Poly) (p : Pt) : Poly :=
  if l.any (Pt.same p) then l else p :: l

def Frac.lt (a b : Frac) : Bool := a.n * b.d < b.n * a.d
def Frac.le (a b : Frac) : Bool := a.n * b.d ≤ b.n * a.d

/-- Reduce a fraction by the gcd of numerator and denominator. -/
def Frac.reduce (a : Frac) : Frac :=
  let g : Int := Int.ofNat (Nat.gcd a.n.natAbs a.d.natAbs)
  if g ≤ 1 then a else { n := a.n / g, d := a.d / g }

def Frac.sub (a b : Frac) : Frac := { n := a.n * b.d - b.n * a.d, d := a.d * b.d }

/-- `r` quarter turns of an integer vector: `(x, y) -> (-y, x)`. -/
def rot (r : Nat) (v : Int × Int) : Int × Int :=
  match r % 4 with
  | 0 => v
  | 1 => (-v.2, v.1)
  | 2 => (-v.1, -v.2)
  | _ => (v.2, -v.1)

def Pt.rot (r : Nat) (p : Pt) : Pt :=
  let v := SqCheck.rot r (p.x, p.y)
  { x := v.1, y := v.2, d := p.d }

/-! ### Cutting a vertex set by a line (set operation, no order assumed) -/

/-- Sign-correct value of `A x + B y - C/1024` at `p`: the true value times `1024 * p.d`. -/
def cutVal (A B C : Int) (p : Pt) : Int := 1024 * (A * p.x + B * p.y) - C * p.d

/-- Crossing point of the segment `p q` with the line, where `fp = cutVal p < 0 < fq = cutVal q`.
The value is linear in homogeneous coordinates, so `cutVal` of the result is
`fq * fp - fp * fq = 0`; the weights `fq > 0` and `-fp > 0` make it a convex combination. -/
def crossPt (p : Pt) (fp : Int) (q : Pt) (fq : Int) : Pt :=
  { x := p.x * fq - q.x * fp, y := p.y * fq - q.y * fp, d := p.d * fq - q.d * fp }

/-- All crossing points of segments from a vertex with negative value to one with positive value. -/
def crossings (neg pos : List (Pt × Int)) : List Pt :=
  neg.flatMap fun pf => pos.map fun qf => crossPt pf.1 pf.2 qf.1 qf.2

def lexMin (c : Pt) (cs : List Pt) : Pt := cs.foldl (fun m q => if q.lexLt m then q else m) c
def lexMax (c : Pt) (cs : List Pt) : Pt := cs.foldl (fun m q => if m.lexLt q then q else m) c

/-- `cutPoly A B C P = (X, R)` with
`hull X = hull P ∩ {A x + B y >= C/1024}` and `hull R = hull P ∩ {A x + B y <= C/1024}`.
Kept vertices are those on the right side of the line; of all crossing points only the
lexicographically smallest and largest are added (all crossings lie on one line, so the others
are convex combinations of these two). -/
def cutPoly (A B C : Int) (P : Poly) : Poly × Poly :=
  let fs := P.map fun p => (p, cutVal A B C p)
  let neg := fs.filter fun pf => pf.2 < 0
  let pos := fs.filter fun pf => pf.2 > 0
  let keepX := (fs.filter fun pf => pf.2 ≥ 0).map (·.1)
  let keepR := (fs.filter fun pf => pf.2 ≤ 0).map (·.1)
  match crossings neg pos with
  | [] => (keepX, keepR)
  | c :: cs =>
    let lo := (lexMin c cs).norm
    let hi := (lexMax c cs).norm
    (addPt (addPt keepX lo) hi, addPt (addPt keepR lo) hi)

/-! ### Linear functionals on vertex sets -/

def dotN (f : Facet) (p : Pt) : Int := f.nx * p.x + f.ny * p.y

/-- Maximum over the vertices `p` of `(nx, ny) . p`, as a fraction; `none` for the empty set. -/
def maxDot (f : Facet) : Poly → Option Frac
  | [] => none
  | p :: ps =>
    some (ps.foldl (fun m q => let v := dotN f q; if m.n * q.d < v * m.d then ⟨v, q.d⟩ else m)
      ⟨dotN f p, p.d⟩)

/-- Minimum over the vertices `p` of `(nx, ny) . p`, as a fraction; `none` for the empty set. -/
def minDot (f : Facet) : Poly → Option Frac
  | [] => none
  | p :: ps =>
    some (ps.foldl (fun m q => let v := dotN f q; if v * m.d < m.n * q.d then ⟨v, q.d⟩ else m)
      ⟨dotN f p, p.d⟩)

/-! ### Angle grid and inner shapes (SPEC Section 3) -/

structure Inner where
  verts : List Pt
  facets : List Facet
deriving Inhabited

/-- The twelve vertices of the inner shape of a bin with end directions `ua / ra`, `ub / rb`.
Order: A, B, K, JA, JB, JK, ... (SPEC Section 3).  Needs `ua . ub > 0` for the denominator of K. -/
def innerVerts (ua ub : Int × Int) (ra rb : Int) : List Pt :=
  let s := ua.1 * ub.2 - ua.2 * ub.1
  let c := ua.1 * ub.1 + ua.2 * ub.2
  let w := ra * rb - s
  let A : Pt := { x := ua.1, y := ua.2, d := 2 * ra }
  let B : Pt := { x := ub.1, y := ub.2, d := 2 * rb }
  let K : Pt := { x := ub.1 * c - w * ub.2, y := ub.2 * c + w * ub.1, d := 2 * rb * c }
  let base := [A.norm, B.norm, K.norm]
  base ++ base.map (Pt.rot 1) ++ base.map (Pt.rot 2) ++ base.map (Pt.rot 3)

/-- Test (i) of SPEC Section 3 for one vertex: `p` lies in the unit square of every angle of the bin. -/
def innerVertOk (ua ub : Int × Int) (ra rb : Int) (p : Pt) : Bool :=
  (List.range 4).all fun r =>
    let ea := rot r ua
    let eb := rot r ub
    if ea.1 * p.y - ea.2 * p.x ≥ 0 && p.x * eb.2 - p.y * eb.1 ≥ 0 then
      decide (4 * (p.x * p.x + p.y * p.y) ≤ p.d * p.d)
    else
      decide (2 * (ea.1 * p.x + ea.2 * p.y) ≤ ra * p.d) && decide (2 * (eb.1 * p.x + eb.2 * p.y) ≤ rb * p.d)

/-- Facet of the edge from `p` to `q` of a counter-clockwise cycle.
SPEC normal `nu = (q.y - p.y, p.x - q.x)` (real coordinates), offset `nu . p`.
Integer form: `N0 = p.d * q.d * nu`; the triple `(N0x * p.d, N0y * p.d, N0 . (p.x, p.y))` is
`p.d^2 * q.d * (nu, nu . p)`; it is divided by the gcd of its three entries.
`none` if the edge is degenerate. -/
def edgeFacet (p q : Pt) : Option Facet :=
  let nx := q.y * p.d - p.y * q.d
  let ny := p.x * q.d - q.x * p.d
  if nx == 0 && ny == 0 then none
  else
    let a := nx * p.d
    let b := ny * p.d
    let h := nx * p.x + ny * p.y
    let g := gcd3 a b h
    some { nx := a / g, ny := b / g, h := h / g }

/-- Every vertex satisfies the facet inequality `nu . v <= h`. -/
def facetHolds (verts : List Pt) (f : Facet) : Bool :=
  verts.all fun v => decide (dotN f v ≤ f.h * v.d)

/-- The vertex set is centrally symmetric. -/
def centrallySymmetric (verts : List Pt) : Bool :=
  verts.all fun v => verts.any fun w => w.x * v.d == -(v.x * w.d) && w.y * v.d == -(v.y * w.d)

/-- Consecutive pairs of a cycle. -/
def cycEdges (verts : List Pt) : List (Pt × Pt) :=
  verts.zip (verts.drop 1 ++ verts.take 1)

def collectFacets : List (Pt × Pt) → Option (List Facet)
  | [] => some []
  | (p, q) :: rest =>
    match edgeFacet p q, collectFacets rest with
    | some f, some fs => some (f :: fs)
    | _, _ => none

/-- Build and verify the inner shape of one bin. -/
def mkInner (ua ub : Int × Int) (ra rb : Int) : Except String Inner :=
  let s := ua.1 * ub.2 - ua.2 * ub.1
  let c := ua.1 * ub.1 + ua.2 * ub.2
  if !(s > 0 && c > 0) then .error "bin wider than a quarter turn"
  else
    let verts := innerVerts ua ub ra rb
    if !(verts.all fun p => decide (p.d > 0)) then .error "inner vertex denominator"
    else if !(verts.all (innerVertOk ua ub ra rb)) then .error "inner vertex outside the square"
    else
      match collectFacets (cycEdges verts) with
      | none => .error "degenerate inner edge"
      | some fs =>
        if !(fs.all (facetHolds verts)) then .error "inner shape not convex"
        else if !(fs.all fun f => decide (f.h > 0)) then .error "inner facet offset not positive"
        else if !(centrallySymmetric verts) then .error "inner shape not centrally symmetric"
        else .ok { verts := verts, facets := fs }

structure Geo where
  K : Nat
  U : Array (Int × Int)
  R : Array Int
  inner : Array Inner

/-- `p1/q1 < p2/q2` for non-zero `q1`, `q2` of any sign (both sides times `q1^2 q2^2`). -/
def tLt (a b : Int × Int) : Bool := a.1 * a.2 * (b.2 * b.2) < b.1 * b.2 * (a.2 * a.2)

def increasing : List (Int × Int) → Bool
  | a :: b :: rest => tLt a b && increasing (b :: rest)
  | _ => true

def mkInners (U : Array (Int × Int)) (R : Array Int) : Nat → Nat → Except String (List Inner)
  | 0, _ => .ok []
  | n + 1, a =>
    match mkInner (U.getD a (1, 0)) (U.getD (a + 1) (1, 0)) (R.getD a 1) (R.getD (a + 1) 1) with
    | .error e => .error e
    | .ok i =>
      match mkInners U R n (a + 1) with
      | .error e => .error e
      | .ok is => .ok (i :: is)

/-- cluster checks of `checker.py` and construction of all inner shapes. -/
def mkGeo (grid : List (Int × Int)) : Except String Geo :=
  if grid.length < 2 then .error "grid"
  else if !(grid.all fun g => g.2 != 0) then .error "grid denominator"
  else
    match grid.head?, grid.getLast? with
    | some g0, some gK =>
      if !(g0.1 == 0 && gK.1 == gK.2) then .error "grid must run from t=0 to t=1"
      else if !(increasing grid) then .error "grid not increasing"
      else
        let U := (grid.map fun g => (g.2 * g.2 - g.1 * g.1, 2 * g.1 * g.2)).toArray
        let R := (grid.map fun g => g.2 * g.2 + g.1 * g.1).toArray
        let K := grid.length - 1
        match mkInners U R K 0 with
        | .error e => .error e
        | .ok is => .ok { K := K, U := U, R := R, inner := is.toArray }
    | _, _ => .error "grid"

/-- Wall box of bin `a` (SPEC Section 3): `[h, L - h]^2` with
`h = min((Ua.x + Ua.y)/(2 Ra), (Ub.x + Ub.y)/(2 Rb))`; empty if `L - h < h`. -/
def wallBox (L : Frac) (geo : Geo) (a : Nat) : Poly :=
  let ua := geo.U.getD a (1, 0)
  let ub := geo.U.getD (a + 1) (1, 0)
  let h1 : Frac := ⟨ua.1 + ua.2, 2 * geo.R.getD a 1⟩
  let h2 : Frac := ⟨ub.1 + ub.2, 2 * geo.R.getD (a + 1) 1⟩
  let h := if h2.lt h1 then h2 else h1
  let lo := h.n * L.d
  let hi := L.n * h.d - h.n * L.d
  let D := h.d * L.d
  if hi ≥ lo then
    [Pt.norm ⟨lo, lo, D⟩, Pt.norm ⟨hi, lo, D⟩, Pt.norm ⟨hi, hi, D⟩, Pt.norm ⟨lo, hi, D⟩].foldl addPt []
  else []

/-! ### Reasons 0, 1, 2 (SPEC Section 4); `X` is the removed piece, `m` the mark of the tile -/

/-- Reason 0 at one endpoint `k` of the bin: `E_k . (m - w) > rho R_k` for every vertex `w`. -/
def coreOk (U : Int × Int) (R : Int) (rho : Frac) (m : Pt) (e : Nat) (X : Poly) : Bool :=
  let ev := rot e U
  X.all fun w =>
    decide ((ev.1 * (m.x * w.d - w.x * m.d) + ev.2 * (m.y * w.d - w.y * m.d)) * rho.d
      > rho.n * R * (m.d * w.d))

/-- Reason 1 at one endpoint: `E_k . (m - w) > g . (q - w)` for the four rotations `g` of `E_k`. -/
def nearOk (U : Int × Int) (m q : Pt) (e : Nat) (X : Poly) : Bool :=
  let ev := rot e U
  X.all fun w =>
    let lhs := (ev.1 * (m.x * w.d - w.x * m.d) + ev.2 * (m.y * w.d - w.y * m.d)) * q.d
    let dx := q.x * w.d - w.x * q.d
    let dy := q.y * w.d - w.y * q.d
    (List.range 4).all fun s =>
      let g := rot s ev
      decide (lhs > (g.1 * dx + g.2 * dy) * m.d)

/-- Reason 2: `nu . (q - w) < h` for every facet of the inner shape and every vertex `w`. -/
def avoidOk (fs : List Facet) (q : Pt) (X : Poly) : Bool :=
  X.all fun w =>
    let dx := q.x * w.d - w.x * q.d
    let dy := q.y * w.d - w.y * q.d
    let qw := q.d * w.d
    fs.all fun f => decide (f.nx * dx + f.ny * dy < f.h * qw)

/-! ### Certificate data -/

inductive Reason where
  | core (e : Nat)                 -- reason 0, axis `J^e u`
  | near (mark : Int) (e : Nat)    -- reason 1
  | avoid (mark : Int)             -- reason 2
  | pair (tile : Int)              -- reason 4
deriving Repr, Inhabited

inductive Step where
  | cut (i a : Int) (A B C : Int) (r : Reason)
  | split (i kind v : Int)
  | leaf (i : Int)
deriving Repr, Inhabited

structure Cert where
  L : Frac
  rho : Frac
  marks : List (Frac × Frac)
  grid : List (Int × Int)
  tiles : List Int
  assigned : List Int
  steps : List Step

/-- Index test `0 <= i < n`. -/
def idx? (i : Int) (n : Nat) : Option Nat :=
  if 0 ≤ i && i < (n : Int) then some i.toNat else none

def distinctPts : List Pt → Bool
  | [] => true
  | p :: ps => !(ps.any (Pt.same p)) && distinctPts ps

def distinctInts : List Int → Bool
  | [] => true
  | p :: ps => !(ps.contains p) && distinctInts ps

/-- Data derived from the header after all header checks. -/
structure Ctx where
  rho : Frac
  marks : Array Pt
  tiles : Array Nat
  assigned : List Int
  geo : Geo

def markPt (m : Frac × Frac) : Pt := Pt.norm ⟨m.1.n * m.2.d, m.2.n * m.1.d, m.1.d * m.2.d⟩

/-- Header checks (as `checker.py`, except the seed rule, see `seedRuleOk`). -/
def mkCtx (c : Cert) : Except String Ctx :=
  if !(c.rho.d > 0 && c.rho.n > 0 && 2 * c.rho.n < c.rho.d) then .error "rho"
  else if !(c.L.d > 0) then .error "L denominator"
  else if !(c.marks.all fun m => m.1.d > 0 && m.2.d > 0) then .error "mark denominator"
  else if !(distinctInts c.tiles) then .error "tiles not distinct"
  else if !(c.tiles.all fun t => (idx? t c.marks.length).isSome) then .error "tile index"
  else if !(c.tiles.all fun t => c.assigned.contains t) then .error "tiles must be assigned marks"
  else
    let marks := c.marks.map markPt
    if !(distinctPts marks) then .error "marks not distinct"
    else
      match mkGeo c.grid with
      | .error e => .error e
      | .ok geo =>
        .ok { rho := c.rho, marks := marks.toArray, tiles := (c.tiles.map Int.toNat).toArray,
              assigned := c.assigned, geo := geo }

/-- Extra header rule of `checker.py` (`rho + 2^-22 <= 1/2`).  It is needed only for the step types
G, M and reason 3, which this checker rejects; it is kept so that verdicts agree with `checker.py`. -/
def seedRuleOk (rho : Frac) : Bool :=
  decide (2 * (rho.n * 4194304 + rho.d) ≤ rho.d * 4194304)

/-- Add a mark index to the USED list. -/
def addUsed (used : List Nat) (x : Nat) : List Nat := if used.contains x then used else x :: used

/-- Reasons 0, 1, 2 on the non-empty removed piece `X` of tile `i`, bin `a`.
Returns the USED list (reason 2 adds its mark).  Reason 4 needs the state and is handled by the
callers; here it is an error. -/
def checkLocal (c : Ctx) (used : List Nat) (i a : Nat) (X : Poly) : Reason → Except String (List Nat)
  | .core e =>
    let m := c.marks.getD (c.tiles.getD i 0) default
    if coreOk (c.geo.U.getD a (1, 0)) (c.geo.R.getD a 1) c.rho m e X
        && coreOk (c.geo.U.getD (a + 1) (1, 0)) (c.geo.R.getD (a + 1) 1) c.rho m e X
    then .ok used else .error "core cut"
  | .near x e =>
    let t := c.tiles.getD i 0
    match idx? x c.marks.size with
    | none => .error "near mark"
    | some xn =>
      if xn == t then .error "near mark"
      else
        let m := c.marks.getD t default
        let q := c.marks.getD xn default
        if nearOk (c.geo.U.getD a (1, 0)) m q e X && nearOk (c.geo.U.getD (a + 1) (1, 0)) m q e X
        then .ok used else .error "near cut"
  | .avoid x =>
    let t := c.tiles.getD i 0
    match idx? x c.marks.size with
    | none => .error "avoid mark index"
    | some xn =>
      if !(c.assigned.contains x) || xn == t then .error "avoid mark not assigned"
      else if avoidOk (c.geo.inner.getD a default).facets (c.marks.getD xn default) X
      then .ok (addUsed used xn) else .error "avoid cut"
  | .pair _ => .error "internal: reason 4 passed to checkLocal"

/-- Child `side` (0 or 1) of a split applied to the polygon of bin `a`.
kind 0: `x <= v/1024` and `x >= v/1024`; kind 1: the same for `y`;
kind 2: side 0 keeps the bins `a < v`, side 1 keeps the bins `a >= v`. -/
def splitPoly (kind v : Int) (side : Nat) (a : Nat) (P : Poly) : Poly :=
  if kind == 2 then
    if side == 0 then (if (a : Int) ≥ v then [] else P) else (if (a : Int) < v then [] else P)
  else
    let XR := if kind == 0 then cutPoly 1 0 v P else cutPoly 0 1 v P
    if side == 0 then XR.2 else XR.1

end SqCheck
