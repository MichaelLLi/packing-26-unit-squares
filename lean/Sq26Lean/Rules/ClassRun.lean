import Sq26Lean.Rules.ClassCert
import SqClass

/-!
The per-class test on the text of a certificate file (agent L3).

`SqCheck.classOKStr b q s` (file `SqClass.lean`, Lean core only) parses the text `s` of a
certificate file with the parser of the command-line checker (`Parse.parseCert`, file
`SqCli.lean`) and evaluates `SqCheck.classOK b q` on the result.
The parser needs no proof: if `classOKStr b q s = true`, then SOME certificate satisfies
`classOK b q`, and that is all the soundness theorem uses.  Whether the certificate is a faithful
reading of the file plays no role.

Two ways to obtain the fact `classOKStr b q s = true`:

* form (i): `by native_decide`, with the file embedded as a string literal by `include_str`
  (see `Sq26Lean/Rules/Demo565.lean`);
* form (ii): a run of the compiled program on the file; the facts for all classes of a board
  then enter as the single hypothesis `ExternalRun b cls` of `ClassCert.lean`.
-/

namespace Sq26

open SqCheck

/-- If the text passes `classOKStr`, some certificate passes `classOK`. -/
theorem exists_cert_of_classOKStr {b : Board} {q : Quad} {s : String}
    (h : classOKStr b q s = true) : ∃ cert : Cert, classOK b q cert = true := by
  unfold SqCheck.classOKStr at h
  cases hp : Parse.parseCert s.toUTF8 with
  | error e => rw [hp] at h; cases h
  | ok cert => rw [hp] at h; exact ⟨cert, h⟩

/-- Board 28/5, one class, from the text of its certificate. -/
theorem rows560_class_of_str (hs : CheckCertFastSound) {q : Quad} {s : String}
    (h : classOKStr rowBoard560 q s = true) :
    ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ := by
  obtain ⟨cert, hc⟩ := exists_cert_of_classOKStr h
  exact rows560_class hs hc

/-- Board 28107/5000, one class, from the text of its certificate. -/
theorem master_class_of_str (hs : CheckCertFastSound) {q : Quad} {s : String}
    (h : classOKStr masterBoard q s = true) :
    ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ := by
  obtain ⟨cert, hc⟩ := exists_cert_of_classOKStr h
  exact master_class hs hc

/-- Board 1113/200, one class, from the text of its certificate. -/
theorem rows565_class_of_str (hs : CheckCertFastSound) {q : Quad} {s : String}
    (h : classOKStr board565 q s = true) :
    ClassExcluded (1113 / 200) (boardMarks board565) (99999 / 200000) (quadSet q)ᶜ := by
  obtain ⟨cert, hc⟩ := exists_cert_of_classOKStr h
  exact rows565_class hs hc

end Sq26
