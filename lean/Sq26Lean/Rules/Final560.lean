import Sq26Lean.Rules.Discharge
import Sq26Lean.Framework.Main

/-!
The lower bound for the board of side 28/5 with the certificates as one hypothesis (agent L3).

`not_packs_26_560_of_run` joins agent L2's `not_packs_26_560_of_orbitReps` (the case split, the
cover of the 13,755 classes and the core property of the board, all proved) with
`rows560_classes` of `ClassCert.lean`.  Two hypotheses remain:

* `hs : CheckCertFastSound`, the statement of agent L1's theorem `checkCertFast_sound`;
* `hrun : ExternalRun rowBoard560 orbitReps`, the outcome of the production run: for each of the
  13,755 classes of `orbitReps` some certificate passes `SqCheck.classOK rowBoard560 q`.
-/

namespace Sq26

open SqCheck

/-- **26 unit squares do not fit in a square of side 28/5**, from the soundness of the cached
checker and a run of it on the certificates of the 13,755 classes. -/
theorem not_packs_26_560_of_run (hs : CheckCertFastSound)
    (hrun : ExternalRun rowBoard560 orbitReps) : ¬ Packs 26 (28 / 5) :=
  not_packs_26_560_of_orbitReps (rows560_classes hs hrun)

#print axioms not_packs_26_560_of_run

/-- The same with agent L1's theorem plugged in: the only hypothesis is the list of facts, one
certificate that passes `SqCheck.classOK rowBoard560 q` for each of the 13,755 classes. -/
theorem not_packs_26_560_of_facts
    (h : ∀ q ∈ orbitReps, ∃ cert : Cert, classOK rowBoard560 q cert = true) :
    ¬ Packs 26 (28 / 5) :=
  not_packs_26_560_of_run checkCertFastSound h

#print axioms not_packs_26_560_of_facts

end Sq26
