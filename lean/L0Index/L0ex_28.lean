import Sq26Lean.Rules.Discharge
import Classes_master.C_0_6_19_29
import Classes_master.C_0_9_16_28
import Classes_master.C_0_9_18_26
import Classes_master.C_0_9_18_27
import Classes_master.C_0_9_19_21
import Classes_master.C_0_9_19_23
import Classes_master.C_0_9_19_24
import Classes_master.C_0_9_19_25
import Classes_master.C_0_9_19_26
import Classes_master.C_0_9_19_27
import Classes_master.C_0_9_20_22
import Classes_master.C_0_9_20_23
import Classes_master.C_0_9_20_24
import Classes_master.C_0_9_20_25
import Classes_master.C_0_9_20_26
import Classes_master.C_0_9_20_27
import Classes_master.C_0_9_20_28
import Classes_master.C_0_9_20_29
import Classes_master.C_0_9_21_22
import Classes_master.C_0_9_21_23
import Classes_master.C_0_9_21_24
import Classes_master.C_0_9_21_25
import Classes_master.C_0_9_21_26
import Classes_master.C_0_9_21_27
import Classes_master.C_0_9_21_28
import Classes_master.C_0_9_22_23
import Classes_master.C_0_9_22_24
import Classes_master.C_0_9_22_25
import Classes_master.C_0_9_22_26
import Classes_master.C_0_9_22_27
import Classes_master.C_0_9_22_28
import Classes_master.C_0_9_23_24
import Classes_master.C_0_9_23_25
import Classes_master.C_0_9_23_26
import Classes_master.C_0_9_23_27
import Classes_master.C_0_9_23_28
import Classes_master.C_0_9_24_25
import Classes_master.C_0_9_24_26
import Classes_master.C_0_9_24_27
import Classes_master.C_0_9_24_28
import Classes_master.C_0_9_25_26
import Classes_master.C_0_9_25_27
import Classes_master.C_0_9_25_28
import Classes_master.C_0_9_26_27
import Classes_master.C_0_9_26_28
import Classes_master.C_0_9_27_28
import Classes_master.C_0_10_11_12
import Classes_master.C_0_10_11_13
import Classes_master.C_0_10_11_14
import Classes_master.C_0_10_11_15
import Classes_master.C_0_10_11_16
import Classes_master.C_0_10_11_17
import Classes_master.C_0_10_11_18
import Classes_master.C_0_10_11_19
import Classes_master.C_0_10_11_20
import Classes_master.C_0_10_11_21
import Classes_master.C_0_10_11_22
import Classes_master.C_0_10_11_23
import Classes_master.C_0_10_11_24
import Classes_master.C_0_10_11_25
import Classes_master.C_0_10_11_26
import Classes_master.C_0_10_11_27
import Classes_master.C_0_10_11_28
import Classes_master.C_0_10_12_13
import Classes_master.C_0_10_12_15
import Classes_master.C_0_10_12_16
import Classes_master.C_0_10_12_17
import Classes_master.C_0_10_12_20
import Classes_master.C_0_10_12_21
import Classes_master.C_0_10_12_22
import Classes_master.C_0_10_12_25
import Classes_master.C_0_10_12_26
import Classes_master.C_0_10_13_14
import Classes_master.C_0_10_13_15
import Classes_master.C_0_10_13_17
import Classes_master.C_0_10_13_19
import Classes_master.C_0_10_13_24
import Classes_master.C_0_10_13_27
import Classes_master.C_0_10_13_28
import Classes_master.C_0_10_14_18
import Classes_master.C_0_10_14_19
import Classes_master.C_0_10_14_25
import Classes_master.C_0_10_14_26
import Classes_master.C_0_10_14_27
import Classes_master.C_0_10_15_16
import Classes_master.C_0_10_15_18
import Classes_master.C_0_10_15_19
import Classes_master.C_0_10_15_20
import Classes_master.C_0_10_15_21
import Classes_master.C_0_10_15_22
import Classes_master.C_0_10_15_23
import Classes_master.C_0_10_15_26
import Classes_master.C_0_10_15_27
import Classes_master.C_0_10_15_28
import Classes_master.C_0_10_16_17
import Classes_master.C_0_10_16_20
import Classes_master.C_0_10_16_21
import Classes_master.C_0_10_16_25
import Classes_master.C_0_10_16_26
import Classes_master.C_0_10_17_18

/-! Chunk 28 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk28 : List Quad :=
  [(0, 6, 19, 29),
   (0, 9, 16, 28),
   (0, 9, 18, 26),
   (0, 9, 18, 27),
   (0, 9, 19, 21),
   (0, 9, 19, 23),
   (0, 9, 19, 24),
   (0, 9, 19, 25),
   (0, 9, 19, 26),
   (0, 9, 19, 27),
   (0, 9, 20, 22),
   (0, 9, 20, 23),
   (0, 9, 20, 24),
   (0, 9, 20, 25),
   (0, 9, 20, 26),
   (0, 9, 20, 27),
   (0, 9, 20, 28),
   (0, 9, 20, 29),
   (0, 9, 21, 22),
   (0, 9, 21, 23),
   (0, 9, 21, 24),
   (0, 9, 21, 25),
   (0, 9, 21, 26),
   (0, 9, 21, 27),
   (0, 9, 21, 28),
   (0, 9, 22, 23),
   (0, 9, 22, 24),
   (0, 9, 22, 25),
   (0, 9, 22, 26),
   (0, 9, 22, 27),
   (0, 9, 22, 28),
   (0, 9, 23, 24),
   (0, 9, 23, 25),
   (0, 9, 23, 26),
   (0, 9, 23, 27),
   (0, 9, 23, 28),
   (0, 9, 24, 25),
   (0, 9, 24, 26),
   (0, 9, 24, 27),
   (0, 9, 24, 28),
   (0, 9, 25, 26),
   (0, 9, 25, 27),
   (0, 9, 25, 28),
   (0, 9, 26, 27),
   (0, 9, 26, 28),
   (0, 9, 27, 28),
   (0, 10, 11, 12),
   (0, 10, 11, 13),
   (0, 10, 11, 14),
   (0, 10, 11, 15),
   (0, 10, 11, 16),
   (0, 10, 11, 17),
   (0, 10, 11, 18),
   (0, 10, 11, 19),
   (0, 10, 11, 20),
   (0, 10, 11, 21),
   (0, 10, 11, 22),
   (0, 10, 11, 23),
   (0, 10, 11, 24),
   (0, 10, 11, 25),
   (0, 10, 11, 26),
   (0, 10, 11, 27),
   (0, 10, 11, 28),
   (0, 10, 12, 13),
   (0, 10, 12, 15),
   (0, 10, 12, 16),
   (0, 10, 12, 17),
   (0, 10, 12, 20),
   (0, 10, 12, 21),
   (0, 10, 12, 22),
   (0, 10, 12, 25),
   (0, 10, 12, 26),
   (0, 10, 13, 14),
   (0, 10, 13, 15),
   (0, 10, 13, 17),
   (0, 10, 13, 19),
   (0, 10, 13, 24),
   (0, 10, 13, 27),
   (0, 10, 13, 28),
   (0, 10, 14, 18),
   (0, 10, 14, 19),
   (0, 10, 14, 25),
   (0, 10, 14, 26),
   (0, 10, 14, 27),
   (0, 10, 15, 16),
   (0, 10, 15, 18),
   (0, 10, 15, 19),
   (0, 10, 15, 20),
   (0, 10, 15, 21),
   (0, 10, 15, 22),
   (0, 10, 15, 23),
   (0, 10, 15, 26),
   (0, 10, 15, 27),
   (0, 10, 15, 28),
   (0, 10, 16, 17),
   (0, 10, 16, 20),
   (0, 10, 16, 21),
   (0, 10, 16, 25),
   (0, 10, 16, 26),
   (0, 10, 17, 18)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk28`. -/
theorem chunk28_run : ∀ q ∈ chunk28, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_19_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_16_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_18_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_18_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_19_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_19_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_19_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_19_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_19_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_20_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_20_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_20_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_20_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_20_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_20_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_21_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_21_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_21_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_21_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_21_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_21_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_21_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_22_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_22_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_22_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_22_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_22_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_23_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_23_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_23_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_23_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_23_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_24_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_24_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_24_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_24_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_25_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_25_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_25_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_26_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_26_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_27_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_11_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_12_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_12_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_12_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_12_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_12_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_12_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_12_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_12_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_12_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_13_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_13_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_13_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_13_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_13_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_13_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_13_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_14_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_14_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_14_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_14_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_14_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_15_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_15_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_15_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_15_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_15_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_15_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_15_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_15_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_15_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_15_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_16_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_16_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_16_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_16_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_16_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_17_18_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
