import Sq26Lean.Rules.Discharge
import Classes_master.C_0_9_17_21
import Classes_master.C_0_9_17_22
import Classes_master.C_0_9_17_23
import Classes_master.C_0_9_17_24
import Classes_master.C_0_9_17_25
import Classes_master.C_0_9_17_26
import Classes_master.C_0_9_17_27
import Classes_master.C_0_9_17_28
import Classes_master.C_0_9_17_29
import Classes_master.C_0_9_18_19
import Classes_master.C_0_9_18_21
import Classes_master.C_0_9_18_22
import Classes_master.C_0_9_18_23
import Classes_master.C_0_9_18_24
import Classes_master.C_0_9_18_25
import Classes_master.C_0_9_20_21
import Classes_master.C_0_11_19_27
import Classes_master.C_0_11_19_28
import Classes_master.C_0_11_20_21
import Classes_master.C_0_13_18_20
import Classes_master.C_0_13_22_23
import Classes_master.C_0_13_22_26
import Classes_master.C_0_13_22_27
import Classes_master.C_0_14_22_28
import Classes_master.C_1_6_22_24
import Classes_master.C_1_7_17_20
import Classes_master.C_1_11_14_20
import Classes_master.C_1_11_14_21
import Classes_master.C_1_11_14_22
import Classes_master.C_1_11_14_23
import Classes_master.C_1_11_14_24
import Classes_master.C_1_11_14_25
import Classes_master.C_1_11_14_26
import Classes_master.C_1_11_14_27
import Classes_master.C_1_11_14_28
import Classes_master.C_1_11_15_16
import Classes_master.C_1_11_15_17
import Classes_master.C_1_11_15_18
import Classes_master.C_1_11_15_19
import Classes_master.C_1_11_15_20
import Classes_master.C_1_11_15_21
import Classes_master.C_1_11_15_22
import Classes_master.C_1_11_15_23
import Classes_master.C_1_11_15_25
import Classes_master.C_1_11_15_26
import Classes_master.C_1_11_16_17
import Classes_master.C_1_11_16_18
import Classes_master.C_1_11_16_19
import Classes_master.C_1_11_16_20
import Classes_master.C_1_11_16_21
import Classes_master.C_1_11_16_22
import Classes_master.C_1_12_16_28
import Classes_master.C_1_13_16_22
import Classes_master.C_1_13_16_28
import Classes_master.C_1_13_17_23
import Classes_master.C_1_14_15_17
import Classes_master.C_2_10_14_16
import Classes_master.C_2_13_22_23
import Classes_master.C_2_14_16_22
import Classes_master.C_2_15_17_19
import Classes_master.C_2_15_19_23
import Classes_master.C_2_15_21_24
import Classes_master.C_2_15_21_25
import Classes_master.C_2_16_17_20
import Classes_master.C_2_16_17_21
import Classes_master.C_2_16_17_22
import Classes_master.C_2_16_18_23
import Classes_master.C_2_16_18_24
import Classes_master.C_2_16_18_25
import Classes_master.C_2_16_18_26
import Classes_master.C_3_15_22_24
import Classes_master.C_4_7_15_21
import Classes_master.C_5_9_14_17
import Classes_master.C_5_11_12_15
import Classes_master.C_5_11_12_16
import Classes_master.C_5_11_12_17
import Classes_master.C_5_11_12_18
import Classes_master.C_5_11_12_19
import Classes_master.C_5_11_12_20
import Classes_master.C_5_11_12_21
import Classes_master.C_5_11_12_22
import Classes_master.C_5_11_12_23
import Classes_master.C_5_11_12_24
import Classes_master.C_5_11_13_15
import Classes_master.C_5_11_13_16
import Classes_master.C_5_11_13_17
import Classes_master.C_5_11_13_18
import Classes_master.C_5_11_13_20
import Classes_master.C_5_11_13_21
import Classes_master.C_5_11_13_22
import Classes_master.C_5_11_13_23
import Classes_master.C_5_11_13_24
import Classes_master.C_5_11_14_15
import Classes_master.C_5_11_14_16
import Classes_master.C_5_11_14_18
import Classes_master.C_5_11_14_19
import Classes_master.C_5_11_14_20
import Classes_master.C_5_14_22_23
import Classes_master.C_6_7_17_20
import Classes_master.C_6_9_12_22

/-! Chunk 27 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk27 : List Quad :=
  [(0, 9, 17, 21),
   (0, 9, 17, 22),
   (0, 9, 17, 23),
   (0, 9, 17, 24),
   (0, 9, 17, 25),
   (0, 9, 17, 26),
   (0, 9, 17, 27),
   (0, 9, 17, 28),
   (0, 9, 17, 29),
   (0, 9, 18, 19),
   (0, 9, 18, 21),
   (0, 9, 18, 22),
   (0, 9, 18, 23),
   (0, 9, 18, 24),
   (0, 9, 18, 25),
   (0, 9, 20, 21),
   (0, 11, 19, 27),
   (0, 11, 19, 28),
   (0, 11, 20, 21),
   (0, 13, 18, 20),
   (0, 13, 22, 23),
   (0, 13, 22, 26),
   (0, 13, 22, 27),
   (0, 14, 22, 28),
   (1, 6, 22, 24),
   (1, 7, 17, 20),
   (1, 11, 14, 20),
   (1, 11, 14, 21),
   (1, 11, 14, 22),
   (1, 11, 14, 23),
   (1, 11, 14, 24),
   (1, 11, 14, 25),
   (1, 11, 14, 26),
   (1, 11, 14, 27),
   (1, 11, 14, 28),
   (1, 11, 15, 16),
   (1, 11, 15, 17),
   (1, 11, 15, 18),
   (1, 11, 15, 19),
   (1, 11, 15, 20),
   (1, 11, 15, 21),
   (1, 11, 15, 22),
   (1, 11, 15, 23),
   (1, 11, 15, 25),
   (1, 11, 15, 26),
   (1, 11, 16, 17),
   (1, 11, 16, 18),
   (1, 11, 16, 19),
   (1, 11, 16, 20),
   (1, 11, 16, 21),
   (1, 11, 16, 22),
   (1, 12, 16, 28),
   (1, 13, 16, 22),
   (1, 13, 16, 28),
   (1, 13, 17, 23),
   (1, 14, 15, 17),
   (2, 10, 14, 16),
   (2, 13, 22, 23),
   (2, 14, 16, 22),
   (2, 15, 17, 19),
   (2, 15, 19, 23),
   (2, 15, 21, 24),
   (2, 15, 21, 25),
   (2, 16, 17, 20),
   (2, 16, 17, 21),
   (2, 16, 17, 22),
   (2, 16, 18, 23),
   (2, 16, 18, 24),
   (2, 16, 18, 25),
   (2, 16, 18, 26),
   (3, 15, 22, 24),
   (4, 7, 15, 21),
   (5, 9, 14, 17),
   (5, 11, 12, 15),
   (5, 11, 12, 16),
   (5, 11, 12, 17),
   (5, 11, 12, 18),
   (5, 11, 12, 19),
   (5, 11, 12, 20),
   (5, 11, 12, 21),
   (5, 11, 12, 22),
   (5, 11, 12, 23),
   (5, 11, 12, 24),
   (5, 11, 13, 15),
   (5, 11, 13, 16),
   (5, 11, 13, 17),
   (5, 11, 13, 18),
   (5, 11, 13, 20),
   (5, 11, 13, 21),
   (5, 11, 13, 22),
   (5, 11, 13, 23),
   (5, 11, 13, 24),
   (5, 11, 14, 15),
   (5, 11, 14, 16),
   (5, 11, 14, 18),
   (5, 11, 14, 19),
   (5, 11, 14, 20),
   (5, 14, 22, 23),
   (6, 7, 17, 20),
   (6, 9, 12, 22)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk27`. -/
theorem chunk27_run : ∀ q ∈ chunk27, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_17_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_17_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_17_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_17_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_17_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_17_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_17_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_17_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_17_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_18_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_18_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_18_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_18_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_18_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_18_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_20_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_19_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_19_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_20_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_22_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_22_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_14_22_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_6_22_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_7_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_14_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_14_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_14_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_14_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_14_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_14_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_14_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_14_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_15_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_15_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_15_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_15_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_15_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_15_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_15_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_15_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_15_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_15_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_16_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_16_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_16_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_16_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_16_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_16_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_16_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_13_16_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_13_16_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_13_17_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_14_15_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_10_14_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_13_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_14_16_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_15_17_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_15_19_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_15_21_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_15_21_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_16_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_16_17_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_16_17_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_16_18_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_16_18_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_16_18_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_16_18_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_3_15_22_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_4_7_15_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_14_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_12_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_12_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_12_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_12_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_12_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_12_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_12_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_12_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_12_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_12_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_13_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_13_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_13_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_13_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_13_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_13_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_13_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_13_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_13_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_14_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_14_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_14_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_14_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_14_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_7_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_9_12_22_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
