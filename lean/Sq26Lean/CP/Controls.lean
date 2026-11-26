import Sq26Lean.CP.Cert
import Sq26Lean.CP.MarksQ

/-!
Controls of the checker (agent L1); not used by the theorems.

The test of the first angle bin of the master board passes with the 30 marks and fails when the
first mark is removed, when the core half-side is `9/20`, and when the board is larger by `1/100`.
All four statements are kernel computations.
-/

namespace Sq26

namespace CPCheck

set_option maxRecDepth 100000 in
theorem control_pass :
    binOKt (28107 / 5000) (99999 / 200000) masterMarksL 0 (1 / 1024) = true := by
  decide +kernel

set_option maxRecDepth 100000 in
theorem control_mark_removed :
    binOKt (28107 / 5000) (99999 / 200000) masterMarksL.tail 0 (1 / 1024) = false := by
  decide +kernel

set_option maxRecDepth 100000 in
theorem control_small_rho :
    binOKt (28107 / 5000) (9 / 20) masterMarksL 0 (1 / 1024) = false := by
  decide +kernel

set_option maxRecDepth 100000 in
theorem control_large_board :
    binOKt (28107 / 5000 + 1 / 100) (99999 / 200000) masterMarksL 0 (1 / 1024) = false := by
  decide +kernel

end CPCheck

end Sq26
