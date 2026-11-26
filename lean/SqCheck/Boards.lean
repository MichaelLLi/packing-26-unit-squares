/-
SqCheck.Boards -- the board data against which the header of a certificate is compared, and the
per-class test `classOK` (agent L3).  Lean core only, so that the same definitions are used by the
compiled checker and by the Lean theorems (`Sq26Lean/Rules/ClassCert.lean`).

The mark lists of `masterBoard` and `rowBoard560` were generated from `Sq26Lean/CP/MarksQ.lean`
(agent L1) by `gen_boards.py`; the theorems `masterBoard_mk30` and `rowBoard560_mk30` prove that
they denote `masterMarks` and `rowMarks`.  `board565` is the header of the sample certificates of
the board of side 1113/200.
-/
import SqCheck.Fast

namespace SqCheck

/-- The data of a board: side, core half-side and marks, as fractions. -/
structure Board where
  L : Frac
  rho : Frac
  marks : List (Frac × Frac)

/-- Two fractions with positive denominators denote the same number. -/
def fracSame (a b : Frac) : Bool :=
  decide (0 < a.d) && (decide (0 < b.d) && decide (a.n * b.d = b.n * a.d))

/-- Two mark lists have the same length and denote the same points, entry by entry. -/
def marksSame : List (Frac × Frac) → List (Frac × Frac) → Bool
  | [], [] => true
  | m :: ms, r :: rs => fracSame m.1 r.1 && (fracSame m.2 r.2 && marksSame ms rs)
  | _, _ => false

/-- The mark index `a` is none of the four unassigned marks of the class `q` (indices mod 30). -/
def notInClass (q : Nat × Nat × Nat × Nat) (a : Int) : Bool :=
  a != ((q.1 % 30 : Nat) : Int) && (a != ((q.2.1 % 30 : Nat) : Int) &&
    (a != ((q.2.2.1 % 30 : Nat) : Int) && a != ((q.2.2.2 % 30 : Nat) : Int)))

/-- The header of the certificate `c` is the board `b`, and no mark of its ASSIGNED list is one of
the four unassigned marks of the class `q`. -/
def headerOK (b : Board) (q : Nat × Nat × Nat × Nat) (c : Cert) : Bool :=
  fracSame c.L b.L && (fracSame c.rho b.rho && (marksSame c.marks b.marks &&
    c.assigned.all (notInClass q)))

/-- The production form of the header test: in addition TILES and ASSIGNED are both exactly the
26 marks outside the class.  The soundness theorem needs `headerOK` only. -/
def headerStrict (b : Board) (q : Nat × Nat × Nat × Nat) (c : Cert) : Bool :=
  headerOK b q c &&
    ((List.range 30).all fun k =>
      notInClass q (k : Int) == c.tiles.contains (k : Int) &&
      notInClass q (k : Int) == c.assigned.contains (k : Int))

/-- The certificate `c` has the header of the board `b` for the class `q` and the cached checker
accepts it. -/
def classOK (b : Board) (q : Nat × Nat × Nat × Nat) (c : Cert) : Bool :=
  headerOK b q c && (match checkCertFast c with | .ok _ => true | .error _ => false)

/-- The same with the reference checker. -/
def classOKRef (b : Board) (q : Nat × Nat × Nat × Nat) (c : Cert) : Bool :=
  headerOK b q c && (match checkCert c with | .ok _ => true | .error _ => false)

/-- The master row set on the board of side 28107/5000. -/
def masterBoard : Board where
  L := ⟨28107, 5000⟩
  rho := ⟨99999, 200000⟩
  marks := [
    (⟨6347, 10000⟩, ⟨4511, 5000⟩), (⟨16337, 10000⟩, ⟨4511, 5000⟩), (⟨26327, 10000⟩, ⟨4511, 5000⟩),
    (⟨36317, 10000⟩, ⟨4511, 5000⟩), (⟨46307, 10000⟩, ⟨4511, 5000⟩), (⟨9907, 10000⟩, ⟨1041, 625⟩),
    (⟨19897, 10000⟩, ⟨1041, 625⟩), (⟨29887, 10000⟩, ⟨1041, 625⟩), (⟨39877, 10000⟩, ⟨1041, 625⟩),
    (⟨49867, 10000⟩, ⟨1041, 625⟩), (⟨6347, 10000⟩, ⟨2429, 1000⟩), (⟨16337, 10000⟩, ⟨2429, 1000⟩),
    (⟨26327, 10000⟩, ⟨2429, 1000⟩), (⟨36317, 10000⟩, ⟨2429, 1000⟩), (⟨46307, 10000⟩, ⟨2429, 1000⟩),
    (⟨9907, 10000⟩, ⟨7981, 2500⟩), (⟨19897, 10000⟩, ⟨7981, 2500⟩), (⟨29887, 10000⟩, ⟨7981, 2500⟩),
    (⟨39877, 10000⟩, ⟨7981, 2500⟩), (⟨49867, 10000⟩, ⟨7981, 2500⟩), (⟨6347, 10000⟩, ⟨19779, 5000⟩),
    (⟨16337, 10000⟩, ⟨19779, 5000⟩), (⟨26327, 10000⟩, ⟨19779, 5000⟩), (⟨36317, 10000⟩, ⟨19779, 5000⟩),
    (⟨46307, 10000⟩, ⟨19779, 5000⟩), (⟨9907, 10000⟩, ⟨5899, 1250⟩), (⟨19897, 10000⟩, ⟨5899, 1250⟩),
    (⟨29887, 10000⟩, ⟨5899, 1250⟩), (⟨39877, 10000⟩, ⟨5899, 1250⟩), (⟨49867, 10000⟩, ⟨5899, 1250⟩)]

/-- The row set on the board of side 28/5. -/
def rowBoard560 : Board where
  L := ⟨28, 5⟩
  rho := ⟨99999, 200000⟩
  marks := [
    (⟨61, 100⟩, ⟨9, 10⟩), (⟨1609, 1000⟩, ⟨9, 10⟩), (⟨326, 125⟩, ⟨9, 10⟩),
    (⟨3607, 1000⟩, ⟨9, 10⟩), (⟨2303, 500⟩, ⟨9, 10⟩), (⟨497, 500⟩, ⟨83, 50⟩),
    (⟨1993, 1000⟩, ⟨83, 50⟩), (⟨374, 125⟩, ⟨83, 50⟩), (⟨3991, 1000⟩, ⟨83, 50⟩),
    (⟨499, 100⟩, ⟨83, 50⟩), (⟨61, 100⟩, ⟨121, 50⟩), (⟨1609, 1000⟩, ⟨121, 50⟩),
    (⟨326, 125⟩, ⟨121, 50⟩), (⟨3607, 1000⟩, ⟨121, 50⟩), (⟨2303, 500⟩, ⟨121, 50⟩),
    (⟨497, 500⟩, ⟨159, 50⟩), (⟨1993, 1000⟩, ⟨159, 50⟩), (⟨374, 125⟩, ⟨159, 50⟩),
    (⟨3991, 1000⟩, ⟨159, 50⟩), (⟨499, 100⟩, ⟨159, 50⟩), (⟨61, 100⟩, ⟨197, 50⟩),
    (⟨1609, 1000⟩, ⟨197, 50⟩), (⟨326, 125⟩, ⟨197, 50⟩), (⟨3607, 1000⟩, ⟨197, 50⟩),
    (⟨2303, 500⟩, ⟨197, 50⟩), (⟨497, 500⟩, ⟨47, 10⟩), (⟨1993, 1000⟩, ⟨47, 10⟩),
    (⟨374, 125⟩, ⟨47, 10⟩), (⟨3991, 1000⟩, ⟨47, 10⟩), (⟨499, 100⟩, ⟨47, 10⟩)]

/-- The row set on the board of side 1113/200 (header of the sample certificates). -/
def board565 : Board where
  L := ⟨1113, 200⟩
  rho := ⟨99999, 200000⟩
  marks := [
    (⟨61, 100⟩, ⟨9, 10⟩), (⟨1609, 1000⟩, ⟨9, 10⟩), (⟨326, 125⟩, ⟨9, 10⟩),
    (⟨3607, 1000⟩, ⟨9, 10⟩), (⟨2303, 500⟩, ⟨9, 10⟩), (⟨959, 1000⟩, ⟨1653, 1000⟩),
    (⟨979, 500⟩, ⟨1653, 1000⟩), (⟨2957, 1000⟩, ⟨1653, 1000⟩), (⟨989, 250⟩, ⟨1653, 1000⟩),
    (⟨991, 200⟩, ⟨1653, 1000⟩), (⟨61, 100⟩, ⟨1203, 500⟩), (⟨1609, 1000⟩, ⟨1203, 500⟩),
    (⟨326, 125⟩, ⟨1203, 500⟩), (⟨3607, 1000⟩, ⟨1203, 500⟩), (⟨2303, 500⟩, ⟨1203, 500⟩),
    (⟨959, 1000⟩, ⟨3159, 1000⟩), (⟨979, 500⟩, ⟨3159, 1000⟩), (⟨2957, 1000⟩, ⟨3159, 1000⟩),
    (⟨989, 250⟩, ⟨3159, 1000⟩), (⟨991, 200⟩, ⟨3159, 1000⟩), (⟨61, 100⟩, ⟨489, 125⟩),
    (⟨1609, 1000⟩, ⟨489, 125⟩), (⟨326, 125⟩, ⟨489, 125⟩), (⟨3607, 1000⟩, ⟨489, 125⟩),
    (⟨2303, 500⟩, ⟨489, 125⟩), (⟨959, 1000⟩, ⟨933, 200⟩), (⟨979, 500⟩, ⟨933, 200⟩),
    (⟨2957, 1000⟩, ⟨933, 200⟩), (⟨989, 250⟩, ⟨933, 200⟩), (⟨991, 200⟩, ⟨933, 200⟩)]

end SqCheck
