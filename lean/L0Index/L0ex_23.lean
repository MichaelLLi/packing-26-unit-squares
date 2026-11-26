import Sq26Lean.Rules.Discharge
import Classes_master.C_0_8_17_19
import Classes_master.C_0_8_17_20
import Classes_master.C_0_8_17_21
import Classes_master.C_0_8_17_22
import Classes_master.C_0_8_17_23
import Classes_master.C_0_8_17_24
import Classes_master.C_0_8_17_25
import Classes_master.C_0_8_17_26
import Classes_master.C_0_8_17_28
import Classes_master.C_0_8_18_19
import Classes_master.C_0_8_18_20
import Classes_master.C_0_8_18_21
import Classes_master.C_0_8_18_22
import Classes_master.C_0_8_18_23
import Classes_master.C_0_8_18_24
import Classes_master.C_0_8_18_25
import Classes_master.C_0_8_18_26
import Classes_master.C_0_8_18_27
import Classes_master.C_0_8_18_28
import Classes_master.C_0_8_18_29
import Classes_master.C_0_8_19_20
import Classes_master.C_0_8_19_21
import Classes_master.C_0_8_19_22
import Classes_master.C_0_8_19_23
import Classes_master.C_0_8_19_24
import Classes_master.C_0_8_19_25
import Classes_master.C_0_8_19_26
import Classes_master.C_0_8_19_27
import Classes_master.C_0_8_19_28
import Classes_master.C_0_8_20_21
import Classes_master.C_0_8_20_22
import Classes_master.C_0_8_20_23
import Classes_master.C_0_8_20_24
import Classes_master.C_0_8_20_25
import Classes_master.C_0_8_20_26
import Classes_master.C_0_8_20_27
import Classes_master.C_0_8_20_28
import Classes_master.C_0_8_20_29
import Classes_master.C_0_8_21_22
import Classes_master.C_0_8_21_23
import Classes_master.C_0_8_21_24
import Classes_master.C_0_8_21_25
import Classes_master.C_0_8_21_26
import Classes_master.C_0_8_21_27
import Classes_master.C_0_8_21_28
import Classes_master.C_0_8_21_29
import Classes_master.C_0_8_22_23
import Classes_master.C_0_8_22_24
import Classes_master.C_0_8_22_25
import Classes_master.C_0_8_22_26
import Classes_master.C_0_8_22_27
import Classes_master.C_0_8_23_24
import Classes_master.C_0_8_23_26
import Classes_master.C_0_8_23_27
import Classes_master.C_0_8_23_28
import Classes_master.C_0_8_24_25
import Classes_master.C_0_8_24_27
import Classes_master.C_0_8_25_26
import Classes_master.C_0_8_25_27
import Classes_master.C_0_8_25_28
import Classes_master.C_0_8_26_27
import Classes_master.C_0_8_26_28
import Classes_master.C_0_8_27_28
import Classes_master.C_0_9_10_11
import Classes_master.C_0_9_10_12
import Classes_master.C_0_9_10_13
import Classes_master.C_0_9_10_14
import Classes_master.C_0_9_10_15
import Classes_master.C_0_9_10_16
import Classes_master.C_0_9_10_21
import Classes_master.C_0_9_11_14
import Classes_master.C_0_9_11_20
import Classes_master.C_0_9_11_26
import Classes_master.C_0_9_11_28
import Classes_master.C_0_9_12_16
import Classes_master.C_0_9_12_24
import Classes_master.C_0_9_13_18
import Classes_master.C_0_11_16_20
import Classes_master.C_0_11_16_21
import Classes_master.C_0_11_17_21
import Classes_master.C_0_11_17_22
import Classes_master.C_0_11_17_23
import Classes_master.C_0_11_17_28
import Classes_master.C_0_11_17_29
import Classes_master.C_0_11_18_20
import Classes_master.C_0_11_19_20
import Classes_master.C_0_11_19_21
import Classes_master.C_0_11_19_23
import Classes_master.C_0_11_19_24
import Classes_master.C_0_11_19_25
import Classes_master.C_0_11_19_26
import Classes_master.C_0_11_20_24
import Classes_master.C_0_11_20_25
import Classes_master.C_0_11_20_26
import Classes_master.C_0_13_17_28
import Classes_master.C_1_10_14_15
import Classes_master.C_1_10_14_16
import Classes_master.C_1_10_14_17
import Classes_master.C_1_10_14_18
import Classes_master.C_1_10_14_19

/-! Chunk 23 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk23 : List Quad :=
  [(0, 8, 17, 19),
   (0, 8, 17, 20),
   (0, 8, 17, 21),
   (0, 8, 17, 22),
   (0, 8, 17, 23),
   (0, 8, 17, 24),
   (0, 8, 17, 25),
   (0, 8, 17, 26),
   (0, 8, 17, 28),
   (0, 8, 18, 19),
   (0, 8, 18, 20),
   (0, 8, 18, 21),
   (0, 8, 18, 22),
   (0, 8, 18, 23),
   (0, 8, 18, 24),
   (0, 8, 18, 25),
   (0, 8, 18, 26),
   (0, 8, 18, 27),
   (0, 8, 18, 28),
   (0, 8, 18, 29),
   (0, 8, 19, 20),
   (0, 8, 19, 21),
   (0, 8, 19, 22),
   (0, 8, 19, 23),
   (0, 8, 19, 24),
   (0, 8, 19, 25),
   (0, 8, 19, 26),
   (0, 8, 19, 27),
   (0, 8, 19, 28),
   (0, 8, 20, 21),
   (0, 8, 20, 22),
   (0, 8, 20, 23),
   (0, 8, 20, 24),
   (0, 8, 20, 25),
   (0, 8, 20, 26),
   (0, 8, 20, 27),
   (0, 8, 20, 28),
   (0, 8, 20, 29),
   (0, 8, 21, 22),
   (0, 8, 21, 23),
   (0, 8, 21, 24),
   (0, 8, 21, 25),
   (0, 8, 21, 26),
   (0, 8, 21, 27),
   (0, 8, 21, 28),
   (0, 8, 21, 29),
   (0, 8, 22, 23),
   (0, 8, 22, 24),
   (0, 8, 22, 25),
   (0, 8, 22, 26),
   (0, 8, 22, 27),
   (0, 8, 23, 24),
   (0, 8, 23, 26),
   (0, 8, 23, 27),
   (0, 8, 23, 28),
   (0, 8, 24, 25),
   (0, 8, 24, 27),
   (0, 8, 25, 26),
   (0, 8, 25, 27),
   (0, 8, 25, 28),
   (0, 8, 26, 27),
   (0, 8, 26, 28),
   (0, 8, 27, 28),
   (0, 9, 10, 11),
   (0, 9, 10, 12),
   (0, 9, 10, 13),
   (0, 9, 10, 14),
   (0, 9, 10, 15),
   (0, 9, 10, 16),
   (0, 9, 10, 21),
   (0, 9, 11, 14),
   (0, 9, 11, 20),
   (0, 9, 11, 26),
   (0, 9, 11, 28),
   (0, 9, 12, 16),
   (0, 9, 12, 24),
   (0, 9, 13, 18),
   (0, 11, 16, 20),
   (0, 11, 16, 21),
   (0, 11, 17, 21),
   (0, 11, 17, 22),
   (0, 11, 17, 23),
   (0, 11, 17, 28),
   (0, 11, 17, 29),
   (0, 11, 18, 20),
   (0, 11, 19, 20),
   (0, 11, 19, 21),
   (0, 11, 19, 23),
   (0, 11, 19, 24),
   (0, 11, 19, 25),
   (0, 11, 19, 26),
   (0, 11, 20, 24),
   (0, 11, 20, 25),
   (0, 11, 20, 26),
   (0, 13, 17, 28),
   (1, 10, 14, 15),
   (1, 10, 14, 16),
   (1, 10, 14, 17),
   (1, 10, 14, 18),
   (1, 10, 14, 19)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk23`. -/
theorem chunk23_run : ∀ q ∈ chunk23, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_17_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_17_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_17_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_17_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_17_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_17_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_17_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_17_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_18_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_18_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_18_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_18_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_18_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_18_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_18_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_18_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_18_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_18_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_19_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_19_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_19_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_19_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_19_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_19_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_19_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_20_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_20_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_20_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_20_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_20_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_20_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_20_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_21_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_21_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_21_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_21_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_21_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_21_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_21_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_21_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_22_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_22_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_22_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_22_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_23_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_23_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_23_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_23_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_24_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_24_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_25_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_25_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_25_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_26_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_26_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_8_27_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_10_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_10_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_10_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_10_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_10_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_10_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_10_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_11_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_11_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_11_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_11_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_12_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_12_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_13_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_16_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_16_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_17_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_17_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_17_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_17_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_17_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_19_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_19_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_19_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_19_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_20_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_20_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_17_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_10_14_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_10_14_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_10_14_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_10_14_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_10_14_19_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
