import Sq26Lean.Leaf.Check

/-! Diagnostics (not part of any proof): the margins of the group 2 checks as floats. -/

namespace Sq26.Leaf

open CoreLemma

def qf (q : ℚ) : Float := Float.ofInt q.num / Float.ofNat q.den

def h2Margins (B A : FDom) (aB aA : ADom) (s : ℚ) : List Float :=
  let B := B.withAng aB
  let g := aB.diff aA
  [qf ((wI g.cosI g.sinI).sub
    (((((B.X.sub A.X).mul B.c).add ((B.Y.sub A.Y).mul B.s)).add I.half).sub (I.pt s)).absI).lo,
   qf ((((B.X.sub A.X).neg.mul A.s).add ((B.Y.sub A.Y).mul A.c)).add
    ((I.half.sub (I.pt s)).mul g.sinI)).lo, if aB.diffOk aA then 1 else 0]

def h3Margins (B C : FDom) (aB aC : ADom) (s : ℚ) : List Float :=
  let B := B.withAng aB
  let g := aB.diff aC
  [qf ((wI g.cosI g.sinI).sub
    (((((B.X.sub C.X).neg.mul B.s).add ((B.Y.sub C.Y).mul B.c)).add I.half).sub
      (I.pt s)).absI).lo,
   qf ((((B.X.sub C.X).mul C.c).add ((B.Y.sub C.Y).mul C.s)).sub
    ((I.half.sub (I.pt s)).mul g.sinI)).lo, if aB.diffOk aC then 1 else 0]

def diag2E (h : BoardSym) (k : Corner) (mu : ℚ) (d : Dom2E) : List (String × List Float) :=
  let l := autoLeaf2E h k d.B d.A d.C mu
  let B := l.B.fd h k
  let A := l.A.fd h k
  let C := l.C.fd h k
  let a := l.B.adom (negE h k)
  let aA := l.A.adom (negE h k)
  let aC := l.C.adom (negE h k)
  [("s", [qf l.p.sP, qf l.p.tP, qf l.p.sM, qf l.p.tM]),
   ("sinB lo hi, cosB lo hi", [qf a.sl.lo, qf a.sh.hi, qf B.c.lo, qf B.c.hi]),
   ("sinA lo hi, sinC lo hi", [qf A.s.lo, qf A.s.hi, qf C.s.lo, qf C.s.hi]),
   ("H2 P", h2Margins B A a.pos aA l.p.sP), ("H3 P", h3Margins B C a.pos aC l.p.tP),
   ("G P", [qf ((l.p.sP - l.p.tP) * a.sh.lo - 4 * (1 - a.ch.lo)), qf (l.p.sP - l.p.tP)]),
   ("H2 M", h2Margins B A a.nonpos aA l.p.sM), ("H3 M", h3Margins B C a.nonpos aC l.p.tM),
   ("G M", [qf (-((l.p.tM - l.p.sM) * a.sl.hi) - 4 * (1 - a.cl.lo)), qf (l.p.tM - l.p.sM)])]

def diag2W (h : BoardSym) (k : Corner) (mu : ℚ) (d : Dom2W) : List (String × List Float) :=
  let l := autoLeaf2W h k d.B d.A mu
  let B := l.B.fd h k
  let A := l.A.fd h k
  let a := l.B.adom (negE h k)
  let aA := l.A.adom (negE h k)
  [("s", [qf l.p.sP, qf l.p.tP, qf l.p.sM, qf l.p.tM]),
   ("sinB lo hi, cosB lo hi", [qf a.sl.lo, qf a.sh.hi, qf B.c.lo, qf B.c.hi]),
   ("sinA lo hi", [qf A.s.lo, qf A.s.hi]),
   ("dX lo hi dY lo hi", [qf (B.X.sub A.X).lo, qf (B.X.sub A.X).hi, qf (B.Y.sub A.Y).lo,
      qf (B.Y.sub A.Y).hi]),
   ("H2 P", h2Margins B A a.pos aA l.p.sP),
   ("G P", [qf ((l.p.sP - l.p.tP) * a.sh.lo - 3 * (1 - a.ch.lo)), qf (l.p.sP - l.p.tP)]),
   ("H2 M", h2Margins B A a.nonpos aA l.p.sM),
   ("G M", [qf (-((l.p.tM - l.p.sM) * a.sl.hi) - 3 * (1 - a.cl.lo)), qf (l.p.tM - l.p.sM)])]

end Sq26.Leaf
