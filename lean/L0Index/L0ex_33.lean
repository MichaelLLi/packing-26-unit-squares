import Sq26Lean.Rules.Discharge
import Classes_master.C_0_10_13_20
import Classes_master.C_0_10_18_23
import Classes_master.C_0_10_19_28
import Classes_master.C_0_10_21_27
import Classes_master.C_0_10_21_28
import Classes_master.C_0_10_22_28
import Classes_master.C_0_11_16_29
import Classes_master.C_0_12_15_24
import Classes_master.C_0_12_15_25
import Classes_master.C_0_12_16_17
import Classes_master.C_0_12_16_22
import Classes_master.C_0_12_16_24
import Classes_master.C_0_12_16_25
import Classes_master.C_0_12_17_20
import Classes_master.C_0_12_17_21
import Classes_master.C_0_12_17_22
import Classes_master.C_0_12_17_24
import Classes_master.C_0_12_17_25
import Classes_master.C_0_12_17_26
import Classes_master.C_0_12_18_20
import Classes_master.C_0_12_18_21
import Classes_master.C_0_12_18_22
import Classes_master.C_0_12_18_23
import Classes_master.C_0_12_18_24
import Classes_master.C_0_12_18_25
import Classes_master.C_0_12_18_26
import Classes_master.C_0_12_18_27
import Classes_master.C_0_12_19_20
import Classes_master.C_0_12_19_21
import Classes_master.C_0_12_19_22
import Classes_master.C_0_12_19_23
import Classes_master.C_0_12_19_24
import Classes_master.C_0_12_19_25
import Classes_master.C_0_12_19_26
import Classes_master.C_0_12_19_27
import Classes_master.C_0_12_19_28
import Classes_master.C_0_12_20_21
import Classes_master.C_0_12_20_22
import Classes_master.C_0_12_20_24
import Classes_master.C_0_12_20_25
import Classes_master.C_0_12_20_26
import Classes_master.C_0_12_20_28
import Classes_master.C_0_12_21_22
import Classes_master.C_0_12_21_24
import Classes_master.C_0_12_21_26
import Classes_master.C_0_12_22_25
import Classes_master.C_0_12_23_24
import Classes_master.C_0_12_23_25
import Classes_master.C_0_12_23_27
import Classes_master.C_0_12_23_28
import Classes_master.C_0_12_24_25
import Classes_master.C_0_12_24_26
import Classes_master.C_0_12_24_28
import Classes_master.C_0_13_14_17
import Classes_master.C_0_13_14_18
import Classes_master.C_0_13_14_19
import Classes_master.C_0_13_14_23
import Classes_master.C_0_13_14_24
import Classes_master.C_0_13_20_22
import Classes_master.C_0_14_15_22
import Classes_master.C_0_14_15_23
import Classes_master.C_0_15_16_19
import Classes_master.C_0_15_17_19
import Classes_master.C_0_15_18_24
import Classes_master.C_0_15_19_22
import Classes_master.C_0_15_23_24
import Classes_master.C_1_13_15_22
import Classes_master.C_1_13_15_23
import Classes_master.C_1_13_20_23
import Classes_master.C_1_13_20_27
import Classes_master.C_1_14_18_20
import Classes_master.C_2_5_9_18
import Classes_master.C_2_5_9_20
import Classes_master.C_2_9_20_27
import Classes_master.C_2_13_18_20
import Classes_master.C_2_14_15_21
import Classes_master.C_4_10_20_24
import Classes_master.C_5_6_9_18
import Classes_master.C_5_6_21_24
import Classes_master.C_5_8_19_20
import Classes_master.C_5_9_13_20
import Classes_master.C_5_9_14_18
import Classes_master.C_5_9_14_20
import Classes_master.C_5_9_17_24
import Classes_master.C_5_11_12_14
import Classes_master.C_5_14_20_23
import Classes_master.C_6_7_19_20
import Classes_master.C_6_12_14_20
import Classes_master.C_6_13_15_19
import Classes_master.C_6_14_15_22
import Classes_master.C_6_14_15_23
import Classes_master.C_6_14_20_22
import Classes_master.C_7_8_10_13
import Classes_master.C_7_8_10_14
import Classes_master.C_7_8_10_15
import Classes_master.C_7_8_10_16
import Classes_master.C_7_8_10_17
import Classes_master.C_7_8_10_18
import Classes_master.C_7_11_14_20
import Classes_master.C_7_11_15_22

/-! Chunk 33 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk33 : List Quad :=
  [(0, 10, 13, 20),
   (0, 10, 18, 23),
   (0, 10, 19, 28),
   (0, 10, 21, 27),
   (0, 10, 21, 28),
   (0, 10, 22, 28),
   (0, 11, 16, 29),
   (0, 12, 15, 24),
   (0, 12, 15, 25),
   (0, 12, 16, 17),
   (0, 12, 16, 22),
   (0, 12, 16, 24),
   (0, 12, 16, 25),
   (0, 12, 17, 20),
   (0, 12, 17, 21),
   (0, 12, 17, 22),
   (0, 12, 17, 24),
   (0, 12, 17, 25),
   (0, 12, 17, 26),
   (0, 12, 18, 20),
   (0, 12, 18, 21),
   (0, 12, 18, 22),
   (0, 12, 18, 23),
   (0, 12, 18, 24),
   (0, 12, 18, 25),
   (0, 12, 18, 26),
   (0, 12, 18, 27),
   (0, 12, 19, 20),
   (0, 12, 19, 21),
   (0, 12, 19, 22),
   (0, 12, 19, 23),
   (0, 12, 19, 24),
   (0, 12, 19, 25),
   (0, 12, 19, 26),
   (0, 12, 19, 27),
   (0, 12, 19, 28),
   (0, 12, 20, 21),
   (0, 12, 20, 22),
   (0, 12, 20, 24),
   (0, 12, 20, 25),
   (0, 12, 20, 26),
   (0, 12, 20, 28),
   (0, 12, 21, 22),
   (0, 12, 21, 24),
   (0, 12, 21, 26),
   (0, 12, 22, 25),
   (0, 12, 23, 24),
   (0, 12, 23, 25),
   (0, 12, 23, 27),
   (0, 12, 23, 28),
   (0, 12, 24, 25),
   (0, 12, 24, 26),
   (0, 12, 24, 28),
   (0, 13, 14, 17),
   (0, 13, 14, 18),
   (0, 13, 14, 19),
   (0, 13, 14, 23),
   (0, 13, 14, 24),
   (0, 13, 20, 22),
   (0, 14, 15, 22),
   (0, 14, 15, 23),
   (0, 15, 16, 19),
   (0, 15, 17, 19),
   (0, 15, 18, 24),
   (0, 15, 19, 22),
   (0, 15, 23, 24),
   (1, 13, 15, 22),
   (1, 13, 15, 23),
   (1, 13, 20, 23),
   (1, 13, 20, 27),
   (1, 14, 18, 20),
   (2, 5, 9, 18),
   (2, 5, 9, 20),
   (2, 9, 20, 27),
   (2, 13, 18, 20),
   (2, 14, 15, 21),
   (4, 10, 20, 24),
   (5, 6, 9, 18),
   (5, 6, 21, 24),
   (5, 8, 19, 20),
   (5, 9, 13, 20),
   (5, 9, 14, 18),
   (5, 9, 14, 20),
   (5, 9, 17, 24),
   (5, 11, 12, 14),
   (5, 14, 20, 23),
   (6, 7, 19, 20),
   (6, 12, 14, 20),
   (6, 13, 15, 19),
   (6, 14, 15, 22),
   (6, 14, 15, 23),
   (6, 14, 20, 22),
   (7, 8, 10, 13),
   (7, 8, 10, 14),
   (7, 8, 10, 15),
   (7, 8, 10, 16),
   (7, 8, 10, 17),
   (7, 8, 10, 18),
   (7, 11, 14, 20),
   (7, 11, 15, 22)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk33`. -/
theorem chunk33_run : ∀ q ∈ chunk33, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_13_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_18_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_19_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_21_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_21_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_22_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_16_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_15_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_15_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_16_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_16_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_16_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_16_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_17_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_17_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_17_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_17_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_17_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_18_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_18_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_18_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_18_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_18_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_18_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_18_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_19_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_19_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_19_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_19_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_19_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_19_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_19_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_20_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_20_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_20_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_20_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_20_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_21_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_21_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_21_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_22_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_23_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_23_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_23_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_23_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_24_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_24_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_24_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_20_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_14_15_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_14_15_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_15_16_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_15_17_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_15_18_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_15_19_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_15_23_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_13_15_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_13_15_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_13_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_13_20_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_14_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_5_9_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_5_9_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_9_20_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_13_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_14_15_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_4_10_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_6_9_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_6_21_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_8_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_13_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_14_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_17_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_12_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_14_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_7_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_12_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_13_15_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_14_15_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_14_15_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_14_20_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_8_10_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_8_10_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_8_10_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_8_10_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_8_10_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_8_10_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_11_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_11_15_22_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
