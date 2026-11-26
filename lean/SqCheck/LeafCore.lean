/-
SqCheck.LeafCore -- the computable definitions of the containment-leaf checker (agent L5).

Imports nothing (Lean core only): exact arithmetic on `Rat`, no `Float`, no `partial`.  The
proofs about these definitions are in `Sq26Lean/Leaf/*.lean`, which import Mathlib.

The functions that depend on the pattern symmetry and the corner take four booleans:
`sw` (the swap of the pattern symmetry), and `nx`, `ny`, `ne`, which say that the signs
`σx`, `σy`, `ε` of LEAF_SPEC.md Section 2 equal `-1`.
-/

namespace Sq26.Leaf

/-- The smaller of two rationals. -/
def qmin (a b : Rat) : Rat := if a ≤ b then a else b

/-- The larger of two rationals. -/
def qmax (a b : Rat) : Rat := if a ≤ b then b else a

/-- A closed interval with rational end points. -/
structure I where
  lo : Rat
  hi : Rat
  deriving DecidableEq, Repr

namespace I

/-- The one-point interval. -/
def pt (q : Rat) : I := ⟨q, q⟩

def add (a b : I) : I := ⟨a.lo + b.lo, a.hi + b.hi⟩

def neg (a : I) : I := ⟨-a.hi, -a.lo⟩

def sub (a b : I) : I := ⟨a.lo - b.hi, a.hi - b.lo⟩

def mul (a b : I) : I :=
  ⟨qmin (qmin (a.lo * b.lo) (a.lo * b.hi)) (qmin (a.hi * b.lo) (a.hi * b.hi)),
   qmax (qmax (a.lo * b.lo) (a.lo * b.hi)) (qmax (a.hi * b.lo) (a.hi * b.hi))⟩

/-- Interval of the absolute values. -/
def absI (a : I) : I :=
  if 0 ≤ a.lo then a else if a.hi ≤ 0 then a.neg else ⟨0, qmax (-a.lo) a.hi⟩

/-- `1 / 2` as an interval. -/
def half : I := pt (1 / 2)

end I

/-- Enclosure of `1 / √2`. -/
def r2 : I := ⟨7071067811865475 / 10000000000000000, 7071067811865476 / 10000000000000000⟩

/-- Intervals for one square in the frame of a corner: `X`, `Y`, `P = X + Y`, `M = -X + Y`,
`c = cos dev`, `s = sin dev`. -/
structure FDom where
  X : I
  Y : I
  P : I
  M : I
  c : I
  s : I

/-! ### Group 1: hypothesis (H1) -/

def uI (d : FDom) : I := d.P.mul r2

def vI (d : FDom) : I := d.M.mul r2

def apexUI (B : FDom) : I := (uI B).add (B.c.mul r2)

def apexVI (B : FDom) : I := (vI B).add (B.s.mul r2)

def qParI (B S : FDom) : I :=
  (((uI S).sub (apexUI B)).mul S.c).add (((vI S).sub (apexVI B)).mul S.s)

/-- `(c - |s|) / 2`. -/
def wI (c s : I) : I := (c.sub s.absI).mul I.half

/-- Interval test of (H1a), (H1b), (H1c). -/
def h1Check (B T Z : FDom) : Bool :=
  decide (0 < ((apexVI B).sub (vI Z)).lo) &&
  decide (0 < ((wI Z.c Z.s).sub ((apexVI B).sub (vI Z))).lo) &&
  decide (0 < ((wI T.c T.s).sub ((apexVI B).sub (vI T)).absI).lo) &&
  decide (0 < (qParI B T).lo) &&
  decide (0 < (((qParI B Z).mul T.c).sub ((qParI B T).mul Z.c)).lo)

/-! ### Angle intervals with enclosed end-point values -/

/-- Enclosures of the cosine and sine at the two ends of an angle interval `[lo, hi]`. -/
structure ADom where
  cl : I
  sl : I
  ch : I
  sh : I

/-- Enclosure of the sine on the interval (monotonicity). -/
def ADom.sinI (a : ADom) : I := ⟨a.sl.lo, a.sh.hi⟩

/-- Enclosure of the cosine on the interval: at least the smaller end-point value; at most the
value at the end nearer to zero if the interval lies on one side of zero, and at most 1 always. -/
def ADom.cosI (a : ADom) : I :=
  ⟨qmin a.cl.lo a.ch.lo, if 0 ≤ a.sl.lo then a.cl.hi else if a.sh.hi ≤ 0 then a.ch.hi else 1⟩

/-- End-point data of the interval `[lo_b - hi_a, hi_b - lo_a]` of the differences `β - α` with
`β ∈ [lo_b, hi_b]`, `α ∈ [lo_a, hi_a]`, by the addition formulas. -/
def ADom.diff (b a : ADom) : ADom :=
  ⟨(b.cl.mul a.ch).add (b.sl.mul a.sh), (b.sl.mul a.ch).sub (b.cl.mul a.sh),
    (b.ch.mul a.cl).add (b.sh.mul a.sl), (b.sh.mul a.cl).sub (b.ch.mul a.sl)⟩

/-- Test that the interval of the differences lies in `[-π/2, π/2]`: the cosines at its two ends
are certified non-negative. -/
def ADom.diffOk (b a : ADom) : Bool :=
  decide (0 ≤ (b.diff a).cl.lo) && decide (0 ≤ (b.diff a).ch.lo)

/-! ### Group 2: hypotheses (H2), (H3) for a given parameter -/

/-- Interval test of (H2a), (H2b) for the parameter `s`. -/
def h2Check (B A : FDom) (cg sg : I) (s : Rat) : Bool :=
  decide (0 < ((wI cg sg).sub
    (((((B.X.sub A.X).mul B.c).add ((B.Y.sub A.Y).mul B.s)).add I.half).sub (I.pt s)).absI).lo) &&
  decide (0 < ((((B.X.sub A.X).neg.mul A.s).add ((B.Y.sub A.Y).mul A.c)).add
    ((I.half.sub (I.pt s)).mul sg)).lo)

/-- Interval test of (H3a), (H3b) for the parameter `s'`. -/
def h3Check (B C : FDom) (cg sg : I) (s : Rat) : Bool :=
  decide (0 < ((wI cg sg).sub
    (((((B.X.sub C.X).neg.mul B.s).add ((B.Y.sub C.Y).mul B.c)).add I.half).sub
      (I.pt s)).absI).lo) &&
  decide (0 < ((((B.X.sub C.X).mul C.c).add ((B.Y.sub C.Y).mul C.s)).sub
    ((I.half.sub (I.pt s)).mul sg)).lo)

/-- Test of (G) at the upper end, for configurations with `β ≥ 0`: `D = s - s' ≥ 0` and
`M (1 - cos β_hi) ≤ D sin β_hi`. -/
def gPosCheck (a : ADom) (M D : Rat) : Bool :=
  decide (0 ≤ D) && decide (M * (1 - a.ch.lo) ≤ D * a.sh.lo)

/-- Test of (G) at the lower end, for configurations with `β ≤ 0`: `D = s' - s ≥ 0` and
`M (1 - cos β_lo) ≤ -D sin β_lo`. -/
def gNegCheck (a : ADom) (M D : Rat) : Bool :=
  decide (0 ≤ D) && decide (M * (1 - a.cl.lo) ≤ -(D * a.sl.hi))

/-- The two parameter pairs of LEAF_SPEC.md Section 4: `(sP, tP) = (s+, s'+)` for configurations
with `β ≥ 0` and `(sM, tM) = (s-, s'-)` for configurations with `β ≤ 0`. -/
structure SPar where
  sP : Rat
  tP : Rat
  sM : Rat
  tM : Rat

/-- The part `[max 0 lo, hi]` of an angle interval `[lo, hi]`: the interval itself if `sin lo ≥ 0`
is certified, and `[0, hi]` otherwise. -/
def ADom.pos (a : ADom) : ADom := if 0 ≤ a.sl.lo then a else ⟨I.pt 1, I.pt 0, a.ch, a.sh⟩

/-- The part `[lo, min 0 hi]` of an angle interval `[lo, hi]`: the interval itself if
`sin hi ≤ 0` is certified, and `[lo, 0]` otherwise. -/
def ADom.nonpos (a : ADom) : ADom := if a.sh.hi ≤ 0 then a else ⟨a.cl, a.sl, I.pt 1, I.pt 0⟩

/-- The frame domain `d` with the enclosures of cosine and sine replaced by those of the angle
interval `a`. -/
def FDom.withAng (d : FDom) (a : ADom) : FDom := ⟨d.X, d.Y, d.P, d.M, a.cosI, a.sinI⟩

/-- (H2) for the parameter `s` on the part `aB` of the interval of `β`: the difference
`β - β_A` runs over the interval `aB.diff aA`, which must lie in `[-π/2, π/2]`. -/
def h2Part (B A : FDom) (aB aA : ADom) (s : Rat) : Bool :=
  aB.diffOk aA && h2Check (B.withAng aB) A (aB.diff aA).cosI (aB.diff aA).sinI s

/-- (H3) for the parameter `s'` on the part `aB` of the interval of `β`. -/
def h3Part (B C : FDom) (aB aC : ADom) (s : Rat) : Bool :=
  aB.diffOk aC && h3Check (B.withAng aB) C (aB.diff aC).cosI (aB.diff aC).sinI s

/-- Test of statement (k, 2) at a west corner.  `aB`, `aA` describe the intervals of the frame
deviations `β` of the inner square and `β_A` of the corner square.  The pair `(sP, tP)` serves the
configurations with `β ≥ 0`: (H2) is tested with `β` restricted to `[max 0 β_lo, β_hi]` and (G) at
`β_hi`.  The pair `(sM, tM)` serves the configurations with `β ≤ 0`: (H2) is tested on
`[β_lo, min 0 β_hi]` and (G) at `β_lo`.  The branch for `β ≥ 0` may be skipped only if
`sin β_hi < 0` is certified, and the branch for `β ≤ 0` only if `sin β_lo > 0` is certified. -/
def g2WestCheck (B A : FDom) (aB aA : ADom) (p : SPar) : Bool :=
  (decide (aB.sh.hi < 0) ||
    (decide (0 < p.sP) && decide (p.sP < 1) && decide (0 ≤ p.tP) && decide (p.tP ≤ 1) &&
      h2Part B A aB.pos aA p.sP && gPosCheck aB 3 (p.sP - p.tP))) &&
  (decide (0 < aB.sl.lo) ||
    (decide (0 < p.sM) && decide (p.sM < 1) && decide (0 ≤ p.tM) && decide (p.tM ≤ 1) &&
      h2Part B A aB.nonpos aA p.sM && gNegCheck aB 3 (p.tM - p.sM)))

/-- Test of statement (k, 2) at an east corner, with the same sign split. -/
def g2EastCheck (B A C : FDom) (aB aA aC : ADom) (p : SPar) : Bool :=
  (decide (aB.sh.hi < 0) ||
    (decide (0 < p.sP) && decide (p.sP < 1) && decide (0 < p.tP) && decide (p.tP < 1) &&
      h2Part B A aB.pos aA p.sP && h3Part B C aB.pos aC p.tP &&
      gPosCheck aB 4 (p.sP - p.tP))) &&
  (decide (0 < aB.sl.lo) ||
    (decide (0 < p.sM) && decide (p.sM < 1) && decide (0 < p.tM) && decide (p.tM < 1) &&
      h2Part B A aB.nonpos aA p.sM && h3Part B C aB.nonpos aC p.tM &&
      gNegCheck aB 4 (p.tM - p.sM)))

/-! ### Octagons -/

/-- Eight bounds: the maxima of `x, -x, y, -y, x + y, -x - y, -x + y, x - y`. -/
structure Oct where
  q0 : Rat
  q1 : Rat
  q2 : Rat
  q3 : Rat
  q4 : Rat
  q5 : Rat
  q6 : Rat
  q7 : Rat

/-- Image under `(x, y) ↦ (y, x)`. -/
def Oct.swap (o : Oct) : Oct := ⟨o.q2, o.q3, o.q0, o.q1, o.q4, o.q5, o.q7, o.q6⟩

/-- Image under `(x, y) ↦ (-x, y)`. -/
def Oct.negX (o : Oct) : Oct := ⟨o.q1, o.q0, o.q2, o.q3, o.q6, o.q7, o.q4, o.q5⟩

/-- Image under `(x, y) ↦ (x, -y)`. -/
def Oct.negY (o : Oct) : Oct := ⟨o.q0, o.q1, o.q3, o.q2, o.q7, o.q6, o.q5, o.q4⟩

def Oct.cswap : Bool → Oct → Oct
  | true, o => o.swap
  | false, o => o

def Oct.cnegX : Bool → Oct → Oct
  | true, o => o.negX
  | false, o => o

def Oct.cnegY : Bool → Oct → Oct
  | true, o => o.negY
  | false, o => o

/-- The octagon in frame coordinates `X = ±a`, `Y = ±b`, `(a, b) = (y, x)` or `(x, y)`. -/
def Oct.frame (sw nx ny : Bool) (o : Oct) : Oct :=
  Oct.cnegY ny (Oct.cnegX nx (Oct.cswap sw o))

def Oct.xI (o : Oct) : I := ⟨-o.q1, o.q0⟩

def Oct.yI (o : Oct) : I := ⟨-o.q3, o.q2⟩

def Oct.pI (o : Oct) : I := ⟨-o.q5, o.q4⟩

def Oct.mI (o : Oct) : I := ⟨-o.q7, o.q6⟩

/-! ### End points of angle intervals -/

/-- The offset subtracted from the grid angle: `0` (axis-parallel role, angle below `π/4`),
`π/4` (tilted role) or `π/2` (axis-parallel role, angle above `π/4`). -/
inductive Off
  | zero
  | quarter
  | half
  deriving DecidableEq, Repr

/-- An end point `± (2 arctan t - off)`. -/
structure EndPt where
  t : Rat
  off : Off
  neg : Bool

/-- `0 ≤ t ≤ 1`, so that the grid angle `2 arctan t` lies in `[0, π/2]`. -/
def EndPt.ok (e : EndPt) : Bool := decide (0 ≤ e.t) && decide (e.t ≤ 1)

/-- `cos (2 arctan t)`. -/
def EndPt.c0 (e : EndPt) : Rat := (1 - e.t * e.t) / (1 + e.t * e.t)

/-- `sin (2 arctan t)`. -/
def EndPt.s0 (e : EndPt) : Rat := 2 * e.t / (1 + e.t * e.t)

/-- Enclosure of the cosine of the end point (exact for the offsets `0` and `π/2`). -/
def EndPt.cosI (e : EndPt) : I :=
  match e.off with
  | .zero => I.pt e.c0
  | .quarter => (I.pt (e.c0 + e.s0)).mul r2
  | .half => I.pt e.s0

def EndPt.sinI0 (e : EndPt) : I :=
  match e.off with
  | .zero => I.pt e.s0
  | .quarter => (I.pt (e.s0 - e.c0)).mul r2
  | .half => I.pt (-e.c0)

/-- Enclosure of the sine of the end point. -/
def EndPt.sinI (e : EndPt) : I :=
  match e.neg with
  | true => e.sinI0.neg
  | false => e.sinI0

/-- The end point with the opposite sign. -/
def EndPt.flip (e : EndPt) : EndPt := ⟨e.t, e.off, !e.neg⟩

/-! ### Tile domains -/

/-- The domain of one square at a leaf: an octagon of centres (board coordinates) times the
interval `[lo.val, hi.val]` of deviations (board coordinates). -/
structure Tile where
  oct : Oct
  lo : EndPt
  hi : EndPt

def Tile.ok (t : Tile) : Bool := t.lo.ok && t.hi.ok

/-- Lower end of the frame deviation `ε * dev`; `ne` says that `ε = -1`. -/
def Tile.flo (t : Tile) : Bool → EndPt
  | true => t.hi.flip
  | false => t.lo

/-- Upper end of the frame deviation. -/
def Tile.fhi (t : Tile) : Bool → EndPt
  | true => t.lo.flip
  | false => t.hi

/-- End-point data of the interval of the frame deviation. -/
def Tile.adom (t : Tile) (ne : Bool) : ADom :=
  ⟨(t.flo ne).cosI, (t.flo ne).sinI, (t.fhi ne).cosI, (t.fhi ne).sinI⟩

/-- The frame domain of a tile domain: `sw` is the swap of the pattern symmetry, `nx`, `ny`, `ne`
say that `σx`, `σy`, `ε` of LEAF_SPEC.md Section 2 equal `-1`. -/
def Tile.fdom (t : Tile) (sw nx ny ne : Bool) : FDom :=
  ⟨(t.oct.frame sw nx ny).xI, (t.oct.frame sw nx ny).yI, (t.oct.frame sw nx ny).pI,
    (t.oct.frame sw nx ny).mI, (t.adom ne).cosI, (t.adom ne).sinI⟩

/-! ### Leaf checks on intervals of deviations -/

/-- Leaf domain for statement (k, 1): the tile domains of `B_k`, `T_k` and `Z`. -/
structure Leaf1 where
  B : Tile
  T : Tile
  Z : Tile

/-- Leaf domain for statement (k, 2) at a west corner, with the parameters carried by the
certificate. -/
structure Leaf2W where
  B : Tile
  A : Tile
  p : SPar

/-- Leaf domain for statement (k, 2) at an east corner. -/
structure Leaf2E where
  B : Tile
  A : Tile
  C : Tile
  p : SPar

/-- Leaf check for statement (k, 1). -/
def leafCheck1B (sw nx ny ne : Bool) (l : Leaf1) : Bool :=
  l.B.ok && l.T.ok && l.Z.ok &&
    h1Check (l.B.fdom sw nx ny ne) (l.T.fdom sw nx ny ne) (l.Z.fdom sw nx ny ne)

/-- Leaf check for statement (k, 2) at a west corner. -/
def leafCheck2WB (sw nx ny ne : Bool) (l : Leaf2W) : Bool :=
  l.B.ok && l.A.ok &&
    g2WestCheck (l.B.fdom sw nx ny ne) (l.A.fdom sw nx ny ne) (l.B.adom ne) (l.A.adom ne) l.p

/-- Leaf check for statement (k, 2) at an east corner. -/
def leafCheck2EB (sw nx ny ne : Bool) (l : Leaf2E) : Bool :=
  l.B.ok && l.A.ok && l.C.ok &&
    g2EastCheck (l.B.fdom sw nx ny ne) (l.A.fdom sw nx ny ne) (l.C.fdom sw nx ny ne) (l.B.adom ne)
      (l.A.adom ne) (l.C.adom ne) l.p

/-- `(s+, s-)` from the frame domains and the enclosures `cg`, `sg` of `cos (β - β_A)`,
`sin (β - β_A)`. -/
def autoS (B A : FDom) (cg sg : I) (mu : Rat) : Rat × Rat :=
  let d := ((B.X.sub A.X).mul B.c).add ((B.Y.sub A.Y).mul B.s)
  let w := wI cg sg
  (qmin 1 (d.lo + 1 / 2 + w.lo) - mu, qmax 0 (d.hi + 1 / 2 - w.lo) + mu)

/-- `(s'+, s'-)` from the frame domains and the enclosures `cg`, `sg` of `cos (β - β_C)`,
`sin (β - β_C)`. -/
def autoT (B C : FDom) (cg sg : I) (mu : Rat) : Rat × Rat :=
  let d := ((B.X.sub C.X).neg.mul B.s).add ((B.Y.sub C.Y).mul B.c)
  let w := wI cg sg
  (qmax 0 (d.hi + 1 / 2 - w.lo) + mu, qmin 1 (d.lo + 1 / 2 + w.lo) - mu)

/-- West leaf with the parameters of f1's rule (`s'+ = 0`, `s'- = 1`). -/
def autoLeaf2WB (sw nx ny ne : Bool) (B A : Tile) (mu : Rat) : Leaf2W :=
  let aB := B.adom ne
  let aA := A.adom ne
  let gP := aB.pos.diff aA
  let gM := aB.nonpos.diff aA
  let sP := autoS ((B.fdom sw nx ny ne).withAng aB.pos) (A.fdom sw nx ny ne) gP.cosI gP.sinI mu
  let sM := autoS ((B.fdom sw nx ny ne).withAng aB.nonpos) (A.fdom sw nx ny ne) gM.cosI gM.sinI mu
  ⟨B, A, ⟨sP.1, 0, sM.2, 1⟩⟩

/-- East leaf with the parameters of f1's rule. -/
def autoLeaf2EB (sw nx ny ne : Bool) (B A C : Tile) (mu : Rat) : Leaf2E :=
  let aB := B.adom ne
  let aA := A.adom ne
  let aC := C.adom ne
  let gP := aB.pos.diff aA
  let gM := aB.nonpos.diff aA
  let gP' := aB.pos.diff aC
  let gM' := aB.nonpos.diff aC
  let sP := autoS ((B.fdom sw nx ny ne).withAng aB.pos) (A.fdom sw nx ny ne) gP.cosI gP.sinI mu
  let sM := autoS ((B.fdom sw nx ny ne).withAng aB.nonpos) (A.fdom sw nx ny ne) gM.cosI gM.sinI mu
  let tP := autoT ((B.fdom sw nx ny ne).withAng aB.pos) (C.fdom sw nx ny ne) gP'.cosI gP'.sinI mu
  let tM := autoT ((B.fdom sw nx ny ne).withAng aB.nonpos) (C.fdom sw nx ny ne) gM'.cosI gM'.sinI
    mu
  ⟨B, A, C, ⟨sP.1, tP.1, sM.2, tM.2⟩⟩

/-- Leaf domain for statement (k, 2) at a west corner: the tile domains of `B_k` and `A_k`. -/
structure Dom2W where
  B : Tile
  A : Tile

/-- Leaf domain for statement (k, 2) at an east corner: the tile domains of `B_k`, `A_k` and
`C_k`. -/
structure Dom2E where
  B : Tile
  A : Tile
  C : Tile

/-- Leaf check for statement (k, 2) at a west corner with the parameters of f1's rule for the
margin `mu`. -/
def leafCheck2WAutoB (sw nx ny ne : Bool) (mu : Rat) (d : Dom2W) : Bool :=
  leafCheck2WB sw nx ny ne (autoLeaf2WB sw nx ny ne d.B d.A mu)

/-- Leaf check for statement (k, 2) at an east corner with the parameters of f1's rule for the
margin `mu`. -/
def leafCheck2EAutoB (sw nx ny ne : Bool) (mu : Rat) (d : Dom2E) : Bool :=
  leafCheck2EB sw nx ny ne (autoLeaf2EB sw nx ny ne d.B d.A d.C mu)

/-! ### Leaf checks on leaf domains with runs of bins -/

/-- A sufficient test for `e1.val ≤ e2.val`: both end points are unsigned, and either they have the
same offset and `t1 ≤ t2`, or `e1` has the offset `π/2` and `e2` the offset `0` (then
`e1.val ≤ 0 ≤ e2.val`). -/
def EndPt.le (e1 e2 : EndPt) : Bool :=
  !e1.neg && !e2.neg &&
    ((decide (e1.off = e2.off) && decide (e1.t ≤ e2.t)) ||
      (decide (e1.off = Off.half) && decide (e2.off = Off.zero) && decide (e1.t ≤ 1) &&
        decide (0 ≤ e2.t)))

/-- Test of `|e.val| < π/4`: the enclosure of `|sin|` lies below the enclosure of `cos`. -/
def EndPt.quarterOk (e : EndPt) : Bool := decide (e.sinI.absI.hi < e.cosI.lo)

/-- A run of angle bins: the side angles `θ` with `2 arctan tlo ≤ θ ≤ 2 arctan thi`, and the
offset `off` of the deviation `d = θ - off` on this run. -/
structure Run where
  tlo : Rat
  thi : Rat
  off : Off

/-- The domain of one square at a leaf, as in the leaf-domain files: an octagon of centres times
a union of runs of side angles.  The fields `lo`, `hi` are the ends of the hull of the deviation
intervals; they are data for the checker and do not enter the domain. -/
structure RTile where
  oct : Oct
  runs : List Run
  lo : EndPt
  hi : EndPt

/-- The tile domain in terms of deviations: the octagon times the hull `[lo, hi]`. -/
def RTile.tile (t : RTile) : Tile := ⟨t.oct, t.lo, t.hi⟩

/-- The offsets admitted for a role: `π/4` for a tilted role (T, Z), `0` or `π/2` for an
axis-parallel role (A, B, C). -/
def offOk : Bool → Off → Bool
  | true, .quarter => true
  | false, .zero => true
  | false, .half => true
  | _, _ => false

/-- Test of the angle data of a tile domain for a role that is tilted or not: the ends of the
hull are of the admitted form and lie in `(-π/4, π/4)`, and every run has an admitted offset and
lies in the hull. -/
def RTile.ok (tilted : Bool) (t : RTile) : Bool :=
  t.lo.ok && t.hi.ok && t.lo.quarterOk && t.hi.quarterOk &&
    t.runs.all (fun r => offOk tilted r.off && EndPt.le t.lo ⟨r.tlo, r.off, false⟩ &&
      EndPt.le ⟨r.thi, r.off, false⟩ t.hi)

/-- Leaf domain for statement (k, 1): the tile domains of `B_k`, `T_k`, `Z`. -/
structure RLeaf1 where
  B : RTile
  T : RTile
  Z : RTile

/-- Leaf domain for statement (k, 2) at a west corner: the tile domains of `B_k`, `A_k`. -/
structure RLeaf2W where
  B : RTile
  A : RTile

/-- Leaf domain for statement (k, 2) at an east corner: the tile domains of `B_k`, `A_k`,
`C_k`. -/
structure RLeaf2E where
  B : RTile
  A : RTile
  C : RTile

/-- Leaf checker, group 1. -/
def rleafCheck1B (sw nx ny ne : Bool) (l : RLeaf1) : Bool :=
  l.B.ok false && l.T.ok true && l.Z.ok true &&
    leafCheck1B sw nx ny ne ⟨l.B.tile, l.T.tile, l.Z.tile⟩

/-- Leaf checker, group 2, west corner, with the parameters of f1's rule for the margin `mu`. -/
def rleafCheck2WB (sw nx ny ne : Bool) (mu : Rat) (l : RLeaf2W) : Bool :=
  l.B.ok false && l.A.ok false && leafCheck2WAutoB sw nx ny ne mu ⟨l.B.tile, l.A.tile⟩

/-- Leaf checker, group 2, east corner, with the parameters of f1's rule for the margin `mu`. -/
def rleafCheck2EB (sw nx ny ne : Bool) (mu : Rat) (l : RLeaf2E) : Bool :=
  l.B.ok false && l.A.ok false && l.C.ok false &&
    leafCheck2EAutoB sw nx ny ne mu ⟨l.B.tile, l.A.tile, l.C.tile⟩

end Sq26.Leaf
