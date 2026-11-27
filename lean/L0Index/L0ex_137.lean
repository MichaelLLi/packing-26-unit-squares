import Sq26Lean.Rules.Discharge
import Classes_master.C_6_9_19_20
import Classes_master.C_8_10_19_20
import Classes_master.C_8_13_15_17
import Classes_master.C_9_10_19_20

/-! Chunk 137 of the index of L0 facts: 4 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk137 : List Quad :=
  [(6, 9, 19, 20),
   (8, 10, 19, 20),
   (8, 13, 15, 17),
   (9, 10, 19, 20)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk137`. -/
theorem chunk137_run : ∀ q ∈ chunk137, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_9_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_10_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_13_15_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_10_19_20_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩

end Sq26.Facts.L0ex
