import Sq26Lean.Rules.ClassRun

/-!
Form (i) on one real certificate (agent L3): the certificate of the class with unassigned marks
1, 8, 15, 26 of the board of side 1113/200 (`certs\s565\class_1_8_15_26.cert.gz`, 82,289 steps,
3.4 MB of text), embedded as a string literal and evaluated by `native_decide`.

`demo565_ok` is the only place where the compiler is trusted: its axiom list shows one axiom
`…native_decide.ax…` next to the three standard ones.  `demo565` then gives `ClassExcluded` for
the class, under the hypothesis `CheckCertFastSound` (agent L1's theorem).
-/

namespace Sq26

open SqCheck

theorem demo565_ok :
    classOKStr board565 (1, 8, 15, 26) (include_str "../../ndtest/certs/real.cert") = true := by
  native_decide

theorem demo565 (hs : CheckCertFastSound) :
    ClassExcluded (1113 / 200) (boardMarks board565) (99999 / 200000)
      (quadSet (1, 8, 15, 26))ᶜ :=
  rows565_class_of_str hs demo565_ok

#print axioms demo565

end Sq26
