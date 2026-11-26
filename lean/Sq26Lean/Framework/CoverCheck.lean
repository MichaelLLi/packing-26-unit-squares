import Sq26Lean.Framework.Cover

/-!
Kernel computations about the orbits of the half turn (agent L2).

The theorems `allQuads_lenStrict`, `orbitReps_lenStrict` and `coverOK_orbitReps` are proved by
`decide +kernel`: the kernel evaluates a Boolean with its built-in arithmetic on natural numbers.
No `native_decide` is used.

* `allQuads_length`: there are 27,405 sets of four of the 30 marks.
* `orbitReps_length`, `coverOK_orbitReps`: the list of the quadruples that are lexicographically
  not larger than their half-turn image has 13,755 entries and satisfies the cover condition.
  Hence 13,755 classes suffice for a board, one for each orbit of the half turn.
-/

namespace Sq26

theorem allQuads_lenStrict : lenStrict 0 allQuads = 27405 := by decide +kernel

theorem orbitReps_lenStrict : lenStrict 0 orbitReps = 13755 := by decide +kernel

/-- There are 27,405 sets of four of the 30 marks. -/
theorem allQuads_length : allQuads.length = 27405 := by
  have h := allQuads_lenStrict
  rw [lenStrict_eq] at h
  omega

/-- The half turn has 13,755 orbits on them: `orbitReps` has one entry for each orbit. -/
theorem orbitReps_length : orbitReps.length = 13755 := by
  have h := orbitReps_lenStrict
  rw [lenStrict_eq] at h
  omega

/-- The 13,755 orbit representatives satisfy the cover condition. -/
theorem coverOK_orbitReps : coverOK orbitReps = true := by decide +kernel

end Sq26

#print axioms Sq26.allQuads_length
#print axioms Sq26.orbitReps_length
#print axioms Sq26.coverOK_orbitReps
