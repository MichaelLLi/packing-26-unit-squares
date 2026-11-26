import Sq26Lean.CPStatement
import Sq26Lean.Framework.Cover

/-!
The two production boards (agent L2).

The mark sets are those of `Sq26Lean/CPStatement.lean` (agent L1): `rowMarks` on the board of side
`28/5` and `masterMarks` on the board of side `L0 = 28107/5000`, both read from the configuration
files of agent c1 as exact rational numbers, with core half-side `ρ = 99999/200000`.  I compared
the two lists with the JSON files by a script; they agree entry by entry.

This file proves that the half turn of the board maps each mark set onto itself and acts on the
indices by `i ↦ 29 - i`, so that `Fin.revPerm` is a symmetry of both marked boards
(`rowMarks_isMarkSym`, `masterMarks_isMarkSym`).  Nothing here uses the two theorems of
`CPStatement.lean`.
-/

namespace Sq26

theorem rowMarksL_length : rowMarksL.length = 30 := by decide

theorem masterMarksL_length : masterMarksL.length = 30 := by decide

/-- The half turn of the board of side `28/5` maps the mark `i` of the row set to the mark
`29 - i`; statement about the rational coordinates. -/
theorem rowMarksL_halfTurn : ∀ i : Fin 30, rowMarksL.getD (Fin.rev i).val (0, 0) =
    (28 / 5 - (rowMarksL.getD i.val (0, 0)).1, 28 / 5 - (rowMarksL.getD i.val (0, 0)).2) := by
  decide +kernel

/-- The half turn of the board of side `28107/5000` maps the mark `i` of the master set to the
mark `29 - i`; statement about the rational coordinates. -/
theorem masterMarksL_halfTurn : ∀ i : Fin 30, masterMarksL.getD (Fin.rev i).val (0, 0) =
    (28107 / 5000 - (masterMarksL.getD i.val (0, 0)).1,
      28107 / 5000 - (masterMarksL.getD i.val (0, 0)).2) := by
  decide +kernel

theorem rowMarks_halfTurn (i : Fin 30) :
    rowMarks (Fin.rev i) = (28 / 5 - (rowMarks i).1, 28 / 5 - (rowMarks i).2) := by
  have h := rowMarksL_halfTurn i
  simp only [rowMarks, marksOfList, h]
  refine Prod.ext ?_ ?_ <;> simp

theorem masterMarks_halfTurn (i : Fin 30) :
    masterMarks (Fin.rev i) =
      (28107 / 5000 - (masterMarks i).1, 28107 / 5000 - (masterMarks i).2) := by
  have h := masterMarksL_halfTurn i
  simp only [masterMarks, marksOfList, h]
  refine Prod.ext ?_ ?_ <;> simp

/-- The half turn is a symmetry of the marked board of side `28/5` with the row set. -/
theorem rowMarks_isMarkSym : IsMarkSym (28 / 5) rowMarks Fin.revPerm :=
  isMarkSym_halfTurn (σ := Fin.revPerm) (fun i => rowMarks_halfTurn i)

/-- The half turn is a symmetry of the marked board of side `28107/5000` with the master set. -/
theorem masterMarks_isMarkSym : IsMarkSym (28107 / 5000) masterMarks Fin.revPerm :=
  isMarkSym_halfTurn (σ := Fin.revPerm) (fun i => masterMarks_halfTurn i)

end Sq26
