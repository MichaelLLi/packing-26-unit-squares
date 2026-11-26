/-
SqCheck.Fast -- the same checker as `SqCheck.Ref`, with cheaper arithmetic for reason 4.

Pure, no `partial`.  The caches are `Thunk`s stored next to the polygons; a thunk is a pure value
(`Thunk.get ⟨f⟩ = f ()`), the runtime only remembers its result.

Every inequality of reason 4 that `checkCert` tests is tested here too, with the same exact
value on both sides.  The differences are in how the two sides are computed:

1. Common denominator.  A vertex list is rescaled to one denominator (`toCommon`), so that the
   maximum or minimum of `nu.p` over its vertices is a maximum or minimum of integers.
2. Quarter turns.  The 12 facets of an inner shape are 3 base facets and their images under the
   quarter turn `(nx, ny, h) -> (-ny, nx, h)` (this is verified on the integer triples by
   `rotOk`, not assumed).  For a base normal `n` and a vertex `p`, `a = n.p` and `b = (Jn).p`
   give the four values `a, b, -a, -b` of the four rotated normals (`extOf`, `max12`, `min12`).
3. `Cell.own`: for a polygon of bin b, the maxima of the 12 facet normals of I_b over its vertices,
   computed once per polygon instead of once per cut that looks at it.
4. `Tile.phi[a]`: for the 12 facet normals nu of I_a,
   `phi(nu) = max over non-empty bins b of (max over P[j][b] of nu.p - support of I_b in nu)`,
   computed once per state of tile j.  The test
   `max_p nu.p - min_w nu.w < h_a(nu) + supp_b(nu)` for every b  is  `phi(nu) - min_w nu.w < h_a(nu)`.
5. The supports of the inner shapes in each other's facet normals are tabulated once (`supA`, `hsum`).
-/
import SqCheck.Ref

namespace SqCheck

/-- Quarter turn of a facet: the half-plane turned by `J`. -/
def Facet.rot (f : Facet) : Facet := ⟨-f.ny, f.nx, f.h⟩

def facetEq (f g : Facet) : Bool := f.nx == g.nx && f.ny == g.ny && f.h == g.h

def facetsEq : List Facet → List Facet → Bool
  | [], [] => true
  | f :: fs, g :: gs => facetEq f g && facetsEq fs gs
  | _, _ => false

/-- The 12 facets are the first 3 followed by their three successive quarter turns. -/
def rotOk (facets : List Facet) : Bool :=
  let b0 := facets.take 3
  let b1 := b0.map Facet.rot
  let b2 := b1.map Facet.rot
  let b3 := b2.map Facet.rot
  b0.length == 3 && facetsEq facets (b0 ++ b1 ++ b2 ++ b3)

/-- A vertex list on one denominator: the points are `(p.x / den, p.y / den)` (`p.d` is not used). -/
structure CPoly where
  den : Int
  pts : List Pt

def commonDen (P : Poly) : Int :=
  P.foldl (fun D p => D / (Int.ofNat (Int.gcd D p.d)) * p.d) 1

def toCommon (P : Poly) : CPoly :=
  let D := commonDen P
  { den := D, pts := P.map fun p => let k := D / p.d; ⟨p.x * k, p.y * k, D⟩ }

/-- Extreme values over a vertex list of `a = n.p` and `b = (Jn).p` (numerators over the common denominator). -/
structure Ext where
  amax : Int
  amin : Int
  bmax : Int
  bmin : Int

def extOf (f : Facet) : List Pt → Ext
  | [] => ⟨0, 0, 0, 0⟩
  | p :: ps =>
    let a := f.nx * p.x + f.ny * p.y
    let b := f.nx * p.y - f.ny * p.x
    ps.foldl (fun e q =>
      let a := f.nx * q.x + f.ny * q.y
      let b := f.nx * q.y - f.ny * q.x
      ⟨if e.amax < a then a else e.amax, if a < e.amin then a else e.amin,
       if e.bmax < b then b else e.bmax, if b < e.bmin then b else e.bmin⟩) ⟨a, a, b, b⟩

/-- For a non-empty vertex list: maxima of the 12 facet normals `base, J base, J^2 base, J^3 base`. -/
def max12 (base : List Facet) (c : CPoly) : List Frac :=
  let es := base.map fun f => extOf f c.pts
  es.map (fun e => ⟨e.amax, c.den⟩) ++ es.map (fun e => ⟨e.bmax, c.den⟩)
    ++ es.map (fun e => ⟨-e.amin, c.den⟩) ++ es.map (fun e => ⟨-e.bmin, c.den⟩)

/-- For a non-empty vertex list: minima of the same 12 facet normals. -/
def min12 (base : List Facet) (c : CPoly) : List Frac :=
  let es := base.map fun f => extOf f c.pts
  es.map (fun e => ⟨e.amin, c.den⟩) ++ es.map (fun e => ⟨e.bmin, c.den⟩)
    ++ es.map (fun e => ⟨-e.amax, c.den⟩) ++ es.map (fun e => ⟨-e.bmax, c.den⟩)

structure Cell where
  poly : Poly
  cp : Thunk CPoly
  own : Thunk (List Frac)

structure Tile where
  cells : Array Cell
  phi : Thunk (Array (Thunk (List (Option Frac))))

structure FEnv where
  ctx : Ctx
  /-- `base[a]`: the first 3 facets of I_a. -/
  base : Array (List Facet)
  /-- `supA[a]`: for each of the 12 facets `f` of I_a, the array over b of the support of I_b in `f`. -/
  supA : Array (List (Array Frac))
  /-- `hsum[a][b]`: for each of the 12 facets `f` of I_b, `h_f + support of I_a in f`. -/
  hsum : Array (Array (List Frac))

def suppOf (verts : List Pt) (f : Facet) : Frac := ((maxDot f verts).getD ⟨0, 1⟩).reduce

def mkSupA (inner : Array Inner) : Array (List (Array Frac)) :=
  inner.map fun Ia => Ia.facets.map fun f => inner.map fun Ib => suppOf Ib.verts f

def mkHsum (inner : Array Inner) : Array (Array (List Frac)) :=
  inner.map fun Ia => inner.map fun Ib => Ib.facets.map fun f =>
    let s := suppOf Ia.verts f
    Frac.reduce ⟨f.h * s.d + s.n, s.d⟩

def mkFEnv (ctx : Ctx) : Except String FEnv :=
  if !(ctx.geo.inner.all fun I => rotOk I.facets) then .error "inner facets are not quarter turns of three"
  else .ok { ctx := ctx, base := ctx.geo.inner.map fun I => I.facets.take 3,
             supA := mkSupA ctx.geo.inner, hsum := mkHsum ctx.geo.inner }

def emptyCell : Cell := ⟨[], Thunk.pure ⟨1, []⟩, Thunk.pure []⟩

def mkCell (base : List Facet) (P : Poly) : Cell :=
  let cp : Thunk CPoly := Thunk.mk fun _ => toCommon P
  { poly := P, cp := cp, own := Thunk.mk fun _ => max12 base cp.get }

/-- One bin b in the maximum that defines `phi`: `acc[s] := max(acc[s], mx[s] - sup[s][b])`. -/
def phiStep (b : Nat) : List (Option Frac) → List Frac → List (Array Frac) → List (Option Frac)
  | acc :: accs, m :: ms, s :: ss =>
    let v := m.sub (s.getD b ⟨0, 1⟩)
    (match acc with
      | none => some v
      | some w => if w.lt v then some v else some w) :: phiStep b accs ms ss
  | _, _, _ => []

/-- `phi` for the 12 facets of I_a (base facets `base`, supports `sup`) and the polygons of one tile. -/
def phiList (cells : Array Cell) (base : List Facet) (sup : List (Array Frac)) : List (Option Frac) :=
  (List.range cells.size).foldl (fun acc b =>
    let c := cells.getD b emptyCell
    if c.poly.isEmpty then acc else phiStep b acc (max12 base c.cp.get) sup) (sup.map fun _ => none)

def mkTile (env : FEnv) (cells : Array Cell) : Tile :=
  { cells := cells,
    phi := Thunk.mk fun _ => (Array.range env.ctx.geo.K).map fun a =>
      Thunk.mk fun _ => phiList cells (env.base.getD a []) (env.supA.getD a []) }

/-- Reason 4, the 12 facet normals of I_a:  `phi(nu) - min over X of nu.w < h_a(nu)`.
Arguments: the facets of I_a, `phi`, the minima over X.  `false` if the lists are too short. -/
def pairOwnOk : List Facet → List (Option Frac) → List Frac → Bool
  | f :: fs, ph :: phs, mn :: mns =>
    (match ph with
      | some p => decide (p.n * mn.d - mn.n * p.d < f.h * (p.d * mn.d))
      | none => true) && pairOwnOk fs phs mns
  | [], _, _ => true
  | _ :: _, _, _ => false

/-- Reason 4, the 12 facet normals of I_b for one non-empty bin b:
`max over P[j][b] of nu.p - min over X of nu.w < h_b(nu) + supp_a(nu)`.
Arguments: the right sides, the maxima over P[j][b], the minima over X. -/
def pairPartnerOk : List Frac → List Frac → List Frac → Bool
  | H :: Hs, mx :: mxs, mn :: mns =>
    decide ((mx.n * mn.d - mn.n * mx.d) * H.d < H.n * (mx.d * mn.d)) && pairPartnerOk Hs mxs mns
  | [], _, _ => true
  | _ :: _, _, _ => false

abbrev FState := Array Tile

def emptyTile : Tile := ⟨#[], Thunk.pure #[]⟩

def checkReasonF (env : FEnv) (st : FState) (used : List Nat) (i a : Nat) (X : Poly) :
    Reason → Except String (List Nat)
  | .pair x =>
    let c := env.ctx
    match idx? x c.tiles.size with
    | none => .error "pair tile"
    | some j =>
      if j == i then .error "pair tile"
      else
        let tile := st.getD j emptyTile
        let Xc := toCommon X
        let phi := (tile.phi.get.getD a (Thunk.pure [])).get
        if !(pairOwnOk (c.geo.inner.getD a default).facets phi (min12 (env.base.getD a []) Xc))
        then .error "pair cut"
        else
          let hs := env.hsum.getD a #[]
          if (List.range c.geo.K).all fun b =>
              let cell := tile.cells.getD b emptyCell
              cell.poly.isEmpty ||
                pairPartnerOk (hs.getD b []) cell.own.get (min12 (env.base.getD b []) Xc)
          then .ok used else .error "pair cut"
  | r => checkLocal env.ctx used i a X r

def setCell (env : FEnv) (a : Nat) (R : Poly) (t : Tile) : Tile :=
  mkTile env (t.cells.set! a (mkCell (env.base.getD a []) R))

def stepCutF (env : FEnv) (st : FState) (used : List Nat) (i a A B C : Int) (r : Reason) :
    Except String (FState × List Nat) :=
  match idx? i env.ctx.tiles.size, idx? a env.ctx.geo.K with
  | some i, some a =>
    if A == 0 && B == 0 && !(C < 0) then .error "bad empty cut"
    else
      let XR := cutPoly A B C ((st.getD i emptyTile).cells.getD a emptyCell).poly
      if XR.1.isEmpty then .ok (st.modify i (setCell env a XR.2), used)
      else
        match checkReasonF env st used i a XR.1 r with
        | .error e => .error e
        | .ok used' => .ok (st.modify i (setCell env a XR.2), used')
  | _, _ => .error "cut index"

def splitTile (env : FEnv) (kind v : Int) (side : Nat) (t : Tile) : Tile :=
  mkTile env (t.cells.mapIdx fun a c => mkCell (env.base.getD a []) (splitPoly kind v side a c.poly))

def runF (env : FEnv) : Nat → FState → List Step → List Nat → Except (Nat × String) (List Step × List Nat)
  | 0, _, steps, _ => .error (steps.length, "out of fuel")
  | fuel + 1, st, steps, used =>
    match steps with
    | [] => .error (0, "unexpected end of proof")
    | .cut i a A B C r :: rest =>
      match stepCutF env st used i a A B C r with
      | .error e => .error (rest.length, e)
      | .ok su => runF env fuel su.1 rest su.2
    | .leaf i :: rest =>
      match idx? i env.ctx.tiles.size with
      | none => .error (rest.length, "E index")
      | some i =>
        if (st.getD i emptyTile).cells.all (·.poly.isEmpty) then .ok (rest, used)
        else .error (rest.length, "tile not empty at E")
    | .split i kind v :: rest =>
      match idx? i env.ctx.tiles.size with
      | none => .error (rest.length, "split")
      | some i =>
        if !(kind == 0 || kind == 1 || kind == 2) then .error (rest.length, "split")
        else
          match runF env fuel (st.modify i (splitTile env kind v 0)) rest used with
          | .error e => .error e
          | .ok ru => runF env fuel (st.modify i (splitTile env kind v 1)) ru.1 ru.2

def rootStateF (env : FEnv) (L : Frac) : FState :=
  let geo := env.ctx.geo
  let cells := (Array.range geo.K).map fun a => mkCell (env.base.getD a []) (wallBox L geo a)
  Array.replicate env.ctx.tiles.size (mkTile env cells)

/-- The cached checker.  Same result convention as `checkCert`. -/
def checkCertFast (c : Cert) : Except (Nat × String) (List Nat) :=
  match mkCtx c with
  | .error e => .error (c.steps.length + 1, e)
  | .ok ctx =>
    match mkFEnv ctx with
    | .error e => .error (c.steps.length + 1, e)
    | .ok env =>
      let used0 := ctx.tiles.toList.foldl addUsed []
      match runF env (c.steps.length + 1) (rootStateF env c.L) c.steps used0 with
      | .error e => .error e
      | .ok (rest, used) =>
        if rest.isEmpty then .ok used else .error (rest.length - 1, "trailing lines")

end SqCheck
