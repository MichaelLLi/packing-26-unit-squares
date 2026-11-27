import Sq26Lean.Rules.Discharge
import Classes_master.C_1_2_3_14
import Classes_master.C_1_2_3_15
import Classes_master.C_1_2_3_16
import Classes_master.C_1_2_3_17
import Classes_master.C_1_2_3_20
import Classes_master.C_1_2_3_21
import Classes_master.C_1_2_3_22
import Classes_master.C_1_2_3_23
import Classes_master.C_1_2_3_24
import Classes_master.C_1_2_3_28
import Classes_master.C_1_2_4_5
import Classes_master.C_1_2_4_6
import Classes_master.C_1_2_4_7
import Classes_master.C_1_2_4_8
import Classes_master.C_1_2_4_9
import Classes_master.C_1_2_4_12
import Classes_master.C_1_2_4_13
import Classes_master.C_1_2_4_14
import Classes_master.C_1_2_4_15
import Classes_master.C_1_2_4_16
import Classes_master.C_1_2_4_19
import Classes_master.C_1_2_4_20
import Classes_master.C_1_2_4_21
import Classes_master.C_1_2_4_22
import Classes_master.C_1_2_4_23
import Classes_master.C_1_2_4_27
import Classes_master.C_1_2_4_28
import Classes_master.C_1_2_5_6
import Classes_master.C_1_2_5_7
import Classes_master.C_1_2_5_8
import Classes_master.C_1_2_5_12
import Classes_master.C_1_2_5_13
import Classes_master.C_1_2_5_14
import Classes_master.C_1_2_5_15
import Classes_master.C_1_2_5_16
import Classes_master.C_1_2_5_19
import Classes_master.C_1_2_5_20
import Classes_master.C_1_2_5_21
import Classes_master.C_1_2_5_22
import Classes_master.C_1_2_5_24
import Classes_master.C_1_2_5_25
import Classes_master.C_1_2_5_26
import Classes_master.C_1_2_5_27
import Classes_master.C_1_2_6_9
import Classes_master.C_1_2_6_10
import Classes_master.C_1_2_6_11
import Classes_master.C_1_2_6_12
import Classes_master.C_1_2_6_17
import Classes_master.C_1_2_6_18
import Classes_master.C_1_2_6_19
import Classes_master.C_1_2_6_24
import Classes_master.C_1_2_6_25
import Classes_master.C_1_2_6_26
import Classes_master.C_1_2_7_10
import Classes_master.C_1_2_7_11
import Classes_master.C_1_2_7_12
import Classes_master.C_1_2_7_13
import Classes_master.C_1_2_7_18
import Classes_master.C_1_2_7_19
import Classes_master.C_1_2_7_20
import Classes_master.C_1_2_7_25
import Classes_master.C_1_2_7_26
import Classes_master.C_1_2_7_27
import Classes_master.C_1_2_8_13
import Classes_master.C_1_2_8_14
import Classes_master.C_1_2_8_15
import Classes_master.C_1_2_8_21
import Classes_master.C_1_2_8_22
import Classes_master.C_1_2_9_10
import Classes_master.C_1_2_9_11
import Classes_master.C_1_2_9_17
import Classes_master.C_1_2_9_18
import Classes_master.C_1_2_9_23
import Classes_master.C_1_2_9_24
import Classes_master.C_1_2_10_12
import Classes_master.C_1_2_10_13
import Classes_master.C_1_2_10_19
import Classes_master.C_1_2_10_21
import Classes_master.C_1_2_10_27
import Classes_master.C_1_2_11_17
import Classes_master.C_1_2_11_23
import Classes_master.C_1_2_12_14
import Classes_master.C_1_2_12_21
import Classes_master.C_1_8_16_28
import Classes_master.C_1_8_17_27
import Classes_master.C_1_11_13_23
import Classes_master.C_1_11_16_27
import Classes_master.C_1_11_17_27
import Classes_master.C_1_12_21_27
import Classes_master.C_2_5_16_23
import Classes_master.C_2_8_17_27
import Classes_master.C_2_11_13_23
import Classes_master.C_2_11_22_23
import Classes_master.C_2_12_22_23
import Classes_master.C_2_12_23_26
import Classes_master.C_5_8_11_13
import Classes_master.C_5_8_13_16
import Classes_master.C_5_11_13_14
import Classes_master.C_5_13_14_16
import Classes_master.C_6_8_16_22

/-! Chunk 40 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk40 : List Quad :=
  [(1, 2, 3, 14),
   (1, 2, 3, 15),
   (1, 2, 3, 16),
   (1, 2, 3, 17),
   (1, 2, 3, 20),
   (1, 2, 3, 21),
   (1, 2, 3, 22),
   (1, 2, 3, 23),
   (1, 2, 3, 24),
   (1, 2, 3, 28),
   (1, 2, 4, 5),
   (1, 2, 4, 6),
   (1, 2, 4, 7),
   (1, 2, 4, 8),
   (1, 2, 4, 9),
   (1, 2, 4, 12),
   (1, 2, 4, 13),
   (1, 2, 4, 14),
   (1, 2, 4, 15),
   (1, 2, 4, 16),
   (1, 2, 4, 19),
   (1, 2, 4, 20),
   (1, 2, 4, 21),
   (1, 2, 4, 22),
   (1, 2, 4, 23),
   (1, 2, 4, 27),
   (1, 2, 4, 28),
   (1, 2, 5, 6),
   (1, 2, 5, 7),
   (1, 2, 5, 8),
   (1, 2, 5, 12),
   (1, 2, 5, 13),
   (1, 2, 5, 14),
   (1, 2, 5, 15),
   (1, 2, 5, 16),
   (1, 2, 5, 19),
   (1, 2, 5, 20),
   (1, 2, 5, 21),
   (1, 2, 5, 22),
   (1, 2, 5, 24),
   (1, 2, 5, 25),
   (1, 2, 5, 26),
   (1, 2, 5, 27),
   (1, 2, 6, 9),
   (1, 2, 6, 10),
   (1, 2, 6, 11),
   (1, 2, 6, 12),
   (1, 2, 6, 17),
   (1, 2, 6, 18),
   (1, 2, 6, 19),
   (1, 2, 6, 24),
   (1, 2, 6, 25),
   (1, 2, 6, 26),
   (1, 2, 7, 10),
   (1, 2, 7, 11),
   (1, 2, 7, 12),
   (1, 2, 7, 13),
   (1, 2, 7, 18),
   (1, 2, 7, 19),
   (1, 2, 7, 20),
   (1, 2, 7, 25),
   (1, 2, 7, 26),
   (1, 2, 7, 27),
   (1, 2, 8, 13),
   (1, 2, 8, 14),
   (1, 2, 8, 15),
   (1, 2, 8, 21),
   (1, 2, 8, 22),
   (1, 2, 9, 10),
   (1, 2, 9, 11),
   (1, 2, 9, 17),
   (1, 2, 9, 18),
   (1, 2, 9, 23),
   (1, 2, 9, 24),
   (1, 2, 10, 12),
   (1, 2, 10, 13),
   (1, 2, 10, 19),
   (1, 2, 10, 21),
   (1, 2, 10, 27),
   (1, 2, 11, 17),
   (1, 2, 11, 23),
   (1, 2, 12, 14),
   (1, 2, 12, 21),
   (1, 8, 16, 28),
   (1, 8, 17, 27),
   (1, 11, 13, 23),
   (1, 11, 16, 27),
   (1, 11, 17, 27),
   (1, 12, 21, 27),
   (2, 5, 16, 23),
   (2, 8, 17, 27),
   (2, 11, 13, 23),
   (2, 11, 22, 23),
   (2, 12, 22, 23),
   (2, 12, 23, 26),
   (5, 8, 11, 13),
   (5, 8, 13, 16),
   (5, 11, 13, 14),
   (5, 13, 14, 16),
   (6, 8, 16, 22)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk40`. -/
theorem chunk40_run : ∀ q ∈ chunk40, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_3_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_3_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_3_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_3_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_3_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_3_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_3_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_3_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_3_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_3_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_5_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_6_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_7_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_8_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_9_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_4_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_6_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_7_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_8_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_5_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_6_9_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_6_10_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_6_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_6_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_6_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_6_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_6_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_6_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_6_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_6_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_7_10_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_7_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_7_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_7_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_7_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_7_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_7_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_7_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_7_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_7_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_8_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_8_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_8_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_8_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_8_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_9_10_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_9_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_9_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_9_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_9_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_9_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_10_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_10_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_10_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_10_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_10_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_11_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_11_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_12_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_12_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_8_16_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_8_17_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_13_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_16_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_17_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_21_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_5_16_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_8_17_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_11_13_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_11_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_12_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_12_23_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_8_11_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_8_13_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_13_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_13_14_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_8_16_22_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
