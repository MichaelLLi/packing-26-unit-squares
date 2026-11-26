import Sq26Lean.CP.Concentric

/-!
The core property of the two production boards (agent L1), proved version of the interface file.

The mark sets `masterMarksL`, `rowMarksL` (lists of rational pairs) are in `Sq26Lean/CP/MarksQ.lean`,
`marksOfList`, `masterMarks`, `rowMarks` in `Sq26Lean/CP/Marks.lean`, and the theorems
`Sq26.cp_master_L0`, `Sq26.cp_rows_560` are proved in `Sq26Lean/CP/Main.lean` without `sorry` and
without `native_decide`.  `Sq26.cp_master_concentric` (file `CP/Concentric.lean`) is the core
property of every smaller concentric board of the master family.  This file replaces the earlier
`CPStatement.lean`, which stated the two theorems with `sorry`; the definitions and the statements
are unchanged, so files that import `Sq26Lean.CPStatement` compile as before.
-/
