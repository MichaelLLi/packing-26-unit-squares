import Sq26Lean.CP.Main
import Sq26Lean.Framework.Concentric

/-!
The core property of every board of the master family (agent L1).

By `CP.concentric` of agent L2, the core property of the board of side `L0 = 28107/5000` gives the
core property of every concentric smaller board with the shifted marks, so the one computation
for `L0` covers all boards of the master set.
-/

namespace Sq26

/-- The core property of the board of side `L ≤ 28107/5000` with the marks of the master row set
shifted by `(d, d)`, `d = (28107/5000 - L)/2`. -/
theorem cp_master_concentric {L : ℝ} (hL : L ≤ 28107 / 5000) :
    CP L (marksAt (28107 / 5000) L masterMarks) (99999 / 200000) :=
  CP.concentric hL cp_master_L0

end Sq26
