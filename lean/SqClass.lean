/-
sqclass -- the per-class test of a production run (agent L3).

Usage: sqclass BOARD a b c d file.cert
  BOARD is one of: master (side 28107/5000), rows560 (side 28/5), rows565 (side 1113/200).
  a b c d are the indices of the four unassigned marks of the class.
Prints `CLASSOK BOARD a b c d file` and exits with code 0 exactly when
`SqCheck.classOK board (a, b, c, d) cert = true` for the certificate `cert` parsed from the file:
the header of the certificate is the board, no mark of its ASSIGNED list is one of a, b, c, d, and
the cached checker `SqCheck.checkCertFast` accepts it.  `strict=true` reports in addition that
TILES and ASSIGNED are both exactly the 26 other marks (`SqCheck.headerStrict`).
-/
import SqCli
import SqCheck.Boards

open SqCheck

/-- Parse the text of a certificate file and run the header test and the cached checker.
This is the Boolean of form (i): `classOKStr b q (include_str "file") = true := by native_decide`. -/
def SqCheck.classOKStr (b : Board) (q : Nat × Nat × Nat × Nat) (s : String) : Bool :=
  match Parse.parseCert s.toUTF8 with
  | .ok cert => classOK b q cert
  | .error _ => false

def boardOf : String → Option Board
  | "master" => some masterBoard
  | "rows560" => some rowBoard560
  | "rows565" => some board565
  | _ => none

def classUsage : IO UInt32 := do
  IO.eprintln "usage: sqclass (master|rows560|rows565) a b c d file.cert"
  return 2

def classMain (args : List String) : IO UInt32 := do
  match args with
  | [bname, sa, sb, sc, sd, path] =>
    match boardOf bname, sa.toNat?, sb.toNat?, sc.toNat?, sd.toNat? with
    | some bd, some a, some b, some c, some d =>
      let bytes ← IO.FS.readBinFile path
      match Parse.parseCert bytes with
      | .error (st, msg) =>
        IO.println s!"CLASSFAIL {bname} {a} {b} {c} {d} {path} parse: step {st}: {msg}"
        return 1
      | .ok cert =>
        let q : Nat × Nat × Nat × Nat := (a, b, c, d)
        if !(headerOK bd q cert) then
          IO.println s!"CLASSFAIL {bname} {a} {b} {c} {d} {path} header"
          return 1
        else if classOK bd q cert then
          IO.println s!"CLASSOK {bname} {a} {b} {c} {d} {path} strict={headerStrict bd q cert} steps={cert.steps.length}"
          return 0
        else
          IO.println s!"CLASSFAIL {bname} {a} {b} {c} {d} {path} checker"
          return 1
    | _, _, _, _, _ => classUsage
  | _ => classUsage
