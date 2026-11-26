import Sq26Lean.Defs
import Sq26Lean.CP.MarksQ

/-!
The concrete mark sets of the two production boards (agent L1).

* `masterMarks`: the 30 marks of the master row set on the board of side `L0 = 28107/5000`.
* `rowMarks`: the 30 marks of the row set on the board of side `28/5`.

The mark with index `i : Fin 30` is the `i`-th element of the list `masterMarksL` or `rowMarksL`
of `MarksQ.lean`, cast to `ℝ`.  The core half-side of both boards is `ρ = 99999/200000`.
-/

namespace Sq26

/-- The points of the plane whose rational coordinates are the first `n` elements of `l`. -/
noncomputable def marksOfList (n : ℕ) (l : List (ℚ × ℚ)) : Fin n → Pt :=
  fun i => (((l.getD i.val (0, 0)).1 : ℝ), ((l.getD i.val (0, 0)).2 : ℝ))

/-- The 30 marks of the master row set on the board of side `28107/5000`. -/
noncomputable def masterMarks : Fin 30 → Pt := marksOfList 30 masterMarksL

/-- The 30 marks of the row set on the board of side `28/5`. -/
noncomputable def rowMarks : Fin 30 → Pt := marksOfList 30 rowMarksL

end Sq26
