/-
SqCheck.Ref -- reference checker `checkCert`: a direct transcription of SPEC Sections 4 and 9
for the production step types (cut with reasons 0, 1, 2, 4; split kinds 0, 1, 2; leaf E).

Pure, no `partial` (the proof tree is consumed by structural recursion on a fuel counter),
no caches in the state.  The only table is `pairTab`, a function of the grid alone.
-/
import SqCheck.Core

namespace SqCheck

/-- Facet `(nu, h)` of one shape turned into `(nu, h + support of the other shape in nu)`,
again as an integer triple (scaled by the denominator of the support, then divided by the gcd).
If the other shape had no vertex the result is `(0, 0, 0)`, on which `pairBinOk` fails. -/
def addSupp (other : List Pt) (f : Facet) : Facet :=
  match maxDot f other with
  | none => ⟨0, 0, 0⟩
  | some s =>
    let a := f.nx * s.d
    let b := f.ny * s.d
    let h := f.h * s.d + s.n
    let g := gcd3 a b h
    ⟨a / g, b / g, h / g⟩

/-- The 24 facets `(nu, support of I_a in nu + support of I_b in nu)`, `nu` a facet normal of I_a or I_b. -/
def pairFacets (Ia Ib : Inner) : List Facet :=
  Ia.facets.map (addSupp Ib.verts) ++ Ib.facets.map (addSupp Ia.verts)

/-- `pairTab[a][b] = pairFacets I_a I_b`. -/
def mkPairTab (inner : Array Inner) : Array (Array (List Facet)) :=
  inner.map fun Ia => inner.map fun Ib => pairFacets Ia Ib

/-- Reason 4 for one bin `b` of the other tile: for every listed facet `(nu, H)`,
`max over Pb of nu.p - min over X of nu.w < H`.  Vacuous if one of the sets is empty. -/
def pairBinOk (fs : List Facet) (Pb X : Poly) : Bool :=
  fs.all fun f =>
    match maxDot f Pb, minDot f X with
    | some mx, some mn => decide (mx.n * mn.d - mn.n * mx.d < f.h * (mx.d * mn.d))
    | _, _ => true

abbrev State := Array (Array Poly)       -- [tile][bin]

structure Env where
  ctx : Ctx
  pairTab : Array (Array (List Facet))

def getPoly (st : State) (i a : Nat) : Poly := (st.getD i #[]).getD a []

/-- Verify the reason of a cut on the non-empty removed piece `X` of tile `i`, bin `a`.
Returns the USED list (reason 2 adds its mark). -/
def checkReason (env : Env) (st : State) (used : List Nat) (i a : Nat) (X : Poly) :
    Reason → Except String (List Nat)
  | .pair x =>
    let c := env.ctx
    match idx? x c.tiles.size with
    | none => .error "pair tile"
    | some j =>
      if j == i then .error "pair tile"
      else
        let row := st.getD j #[]
        let tab := env.pairTab.getD a #[]
        if (List.range c.geo.K).all fun b => pairBinOk (tab.getD b []) (row.getD b []) X
        then .ok used else .error "pair cut"
  | r => checkLocal env.ctx used i a X r

/-- One cut step. -/
def stepCut (env : Env) (st : State) (used : List Nat) (i a A B C : Int) (r : Reason) :
    Except String (State × List Nat) :=
  match idx? i env.ctx.tiles.size, idx? a env.ctx.geo.K with
  | some i, some a =>
    if A == 0 && B == 0 && !(C < 0) then .error "bad empty cut"
    else
      let XR := cutPoly A B C (getPoly st i a)
      if XR.1.isEmpty then .ok (st.modify i (fun row => row.set! a XR.2), used)
      else
        match checkReason env st used i a XR.1 r with
        | .error e => .error e
        | .ok used' => .ok (st.modify i (fun row => row.set! a XR.2), used')
  | _, _ => .error "cut index"

/-- Child `side` (0 or 1) of a split of tile `i`. -/
def splitRow (kind v : Int) (side : Nat) (row : Array Poly) : Array Poly :=
  row.mapIdx fun a P => splitPoly kind v side a P

/-- Consume one subtree of the proof.  On success returns the remaining steps and the USED list.
An error carries the number of steps that follow the failing step. -/
def run (env : Env) : Nat → State → List Step → List Nat → Except (Nat × String) (List Step × List Nat)
  | 0, _, steps, _ => .error (steps.length, "out of fuel")
  | fuel + 1, st, steps, used =>
    match steps with
    | [] => .error (0, "unexpected end of proof")
    | .cut i a A B C r :: rest =>
      match stepCut env st used i a A B C r with
      | .error e => .error (rest.length, e)
      | .ok su => run env fuel su.1 rest su.2
    | .leaf i :: rest =>
      match idx? i env.ctx.tiles.size with
      | none => .error (rest.length, "E index")
      | some i =>
        if (st.getD i #[]).all (·.isEmpty) then .ok (rest, used)
        else .error (rest.length, "tile not empty at E")
    | .split i kind v :: rest =>
      match idx? i env.ctx.tiles.size with
      | none => .error (rest.length, "split")
      | some i =>
        if !(kind == 0 || kind == 1 || kind == 2) then .error (rest.length, "split")
        else
          match run env fuel (st.modify i (splitRow kind v 0)) rest used with
          | .error e => .error e
          | .ok ru => run env fuel (st.modify i (splitRow kind v 1)) ru.1 ru.2

def rootState (L : Frac) (geo : Geo) (ntiles : Nat) : State :=
  let row := (Array.range geo.K).map (wallBox L geo)
  Array.replicate ntiles row

/-- The reference checker.  `.ok used`: the certificate is accepted and `used` is the USED set.
`.error (k, msg)`: rejected; `k` is the number of proof steps after the failing one
(`steps.length + 1` is used for header errors). -/
def checkCert (c : Cert) : Except (Nat × String) (List Nat) :=
  match mkCtx c with
  | .error e => .error (c.steps.length + 1, e)
  | .ok ctx =>
    let env : Env := { ctx := ctx, pairTab := mkPairTab ctx.geo.inner }
    let used0 := ctx.tiles.toList.foldl addUsed []
    match run env (c.steps.length + 1) (rootState c.L ctx.geo ctx.tiles.size) c.steps used0 with
    | .error e => .error e
    | .ok (rest, used) =>
      if rest.isEmpty then .ok used else .error (rest.length - 1, "trailing lines")

end SqCheck
