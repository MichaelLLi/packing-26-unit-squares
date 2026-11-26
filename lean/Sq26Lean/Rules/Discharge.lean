import Sq26Lean.Rules.ClassRun
import Sq26Lean.Checker.Main

/-!
The hypotheses `CheckCertSound` and `CheckCertFastSound` of `ClassCert.lean` discharged by agent
L1's theorems `Sq26.checkCert_sound` and `Sq26.checkCertFast_sound` (agent L3).

After this file the statements about one class have no hypothesis except the Boolean fact itself:
`classOK b q cert = true` for some certificate, or `classOKStr b q text = true` for the text of
a certificate file.
-/

namespace Sq26

open SqCheck

theorem checkCertSound : CheckCertSound :=
  fun cert used hok mk A g hmk hA => checkCert_sound cert used hok mk A g hmk hA

theorem checkCertFastSound : CheckCertFastSound :=
  fun cert used hok mk A g hmk hA => checkCertFast_sound cert used hok mk A g hmk hA

/-- Board 28/5: a certificate that passes `classOK` excludes its class. -/
theorem rows560_excluded {q : Quad} {cert : Cert} (h : classOK rowBoard560 q cert = true) :
    ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ :=
  rows560_class checkCertFastSound h

/-- Board 28107/5000: a certificate that passes `classOK` excludes its class. -/
theorem master_excluded {q : Quad} {cert : Cert} (h : classOK masterBoard q cert = true) :
    ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ :=
  master_class checkCertFastSound h

/-- Board 28/5, from the text of a certificate file (the form of the per-class facts). -/
theorem rows560_excluded_of_str {q : Quad} {s : String}
    (h : classOKStr rowBoard560 q s = true) :
    ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ :=
  rows560_class_of_str checkCertFastSound h

/-- Board 28107/5000, from the text of a certificate file. -/
theorem master_excluded_of_str {q : Quad} {s : String}
    (h : classOKStr masterBoard q s = true) :
    ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ :=
  master_class_of_str checkCertFastSound h

/-- Board 1113/200, from the text of a certificate file. -/
theorem rows565_excluded_of_str {q : Quad} {s : String}
    (h : classOKStr board565 q s = true) :
    ClassExcluded (1113 / 200) (boardMarks board565) (99999 / 200000) (quadSet q)ᶜ :=
  rows565_class_of_str checkCertFastSound h

/-- Board 28/5, from the exported form of a per-class fact (`C_a_b_c_d_ex`). -/
theorem rows560_excluded_of_ex {q : Quad}
    (h : ∃ cert : Cert, classOK rowBoard560 q cert = true) :
    ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ :=
  h.elim fun _ hc => rows560_excluded hc

/-- Board 28107/5000, from the exported form of a per-class fact. -/
theorem master_excluded_of_ex {q : Quad}
    (h : ∃ cert : Cert, classOK masterBoard q cert = true) :
    ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ :=
  h.elim fun _ hc => master_excluded hc

/-- Board 1113/200, from the exported form of a per-class fact. -/
theorem rows565_excluded_of_ex {q : Quad}
    (h : ∃ cert : Cert, classOK board565 q cert = true) :
    ClassExcluded (1113 / 200) (boardMarks board565) (99999 / 200000) (quadSet q)ᶜ :=
  h.elim fun _ hc => rows565_class checkCertFastSound hc

/-- Board 28/5: the facts for a list of classes give the hypothesis `hex` of
`not_packs_26_560_of_list`. -/
theorem rows560_excluded_of_facts {cls : List Quad}
    (h : ∀ q ∈ cls, ∃ cert : Cert, classOK rowBoard560 q cert = true) :
    ∀ q ∈ cls, ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ :=
  rows560_classes checkCertFastSound h

/-- Board 28107/5000: the same for `packs_26_iff`. -/
theorem master_excluded_of_facts {cls : List Quad}
    (h : ∀ q ∈ cls, ∃ cert : Cert, classOK masterBoard q cert = true) :
    ∀ q ∈ cls, ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ :=
  master_classes checkCertFastSound h

#print axioms checkCertSound
#print axioms checkCertFastSound
#print axioms rows560_excluded_of_str
#print axioms master_excluded_of_str
#print axioms rows560_excluded_of_facts

end Sq26
