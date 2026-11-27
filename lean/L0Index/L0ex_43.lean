import Sq26Lean.Rules.Discharge
import Classes_master.C_1_2_20_26
import Classes_master.C_1_2_20_27
import Classes_master.C_1_2_20_28
import Classes_master.C_1_2_21_22
import Classes_master.C_1_2_21_25
import Classes_master.C_1_2_21_26
import Classes_master.C_1_2_21_27
import Classes_master.C_1_2_21_28
import Classes_master.C_1_2_22_23
import Classes_master.C_1_2_22_25
import Classes_master.C_1_2_22_26
import Classes_master.C_1_2_22_27
import Classes_master.C_1_2_22_28
import Classes_master.C_1_2_23_26
import Classes_master.C_1_2_23_27
import Classes_master.C_1_2_23_28
import Classes_master.C_1_2_24_25
import Classes_master.C_1_2_24_28
import Classes_master.C_1_2_25_26
import Classes_master.C_1_2_25_27
import Classes_master.C_1_2_25_28
import Classes_master.C_1_3_4_6
import Classes_master.C_1_3_4_7
import Classes_master.C_1_3_4_8
import Classes_master.C_1_3_4_9
import Classes_master.C_1_3_4_14
import Classes_master.C_1_3_4_15
import Classes_master.C_1_3_4_16
import Classes_master.C_1_3_4_17
import Classes_master.C_1_3_4_21
import Classes_master.C_1_3_4_22
import Classes_master.C_1_3_5_6
import Classes_master.C_1_3_5_7
import Classes_master.C_1_3_5_8
import Classes_master.C_1_3_5_14
import Classes_master.C_1_3_5_15
import Classes_master.C_1_3_5_16
import Classes_master.C_1_3_5_18
import Classes_master.C_1_3_5_19
import Classes_master.C_1_3_5_24
import Classes_master.C_1_3_5_25
import Classes_master.C_1_3_6_11
import Classes_master.C_1_3_6_12
import Classes_master.C_1_3_6_13
import Classes_master.C_1_3_6_18
import Classes_master.C_1_3_6_19
import Classes_master.C_1_3_6_24
import Classes_master.C_1_3_6_25
import Classes_master.C_1_3_6_26
import Classes_master.C_1_3_7_9
import Classes_master.C_1_3_7_10
import Classes_master.C_1_3_7_11
import Classes_master.C_1_3_7_17
import Classes_master.C_1_3_7_18
import Classes_master.C_1_3_7_19
import Classes_master.C_1_3_7_24
import Classes_master.C_1_3_7_25
import Classes_master.C_1_3_7_26
import Classes_master.C_1_3_8_12
import Classes_master.C_1_3_8_13
import Classes_master.C_1_3_8_20
import Classes_master.C_1_3_8_28
import Classes_master.C_1_3_9_10
import Classes_master.C_1_3_9_16
import Classes_master.C_1_3_9_17
import Classes_master.C_1_3_9_22
import Classes_master.C_1_3_9_23
import Classes_master.C_1_3_10_11
import Classes_master.C_1_3_10_12
import Classes_master.C_1_3_10_18
import Classes_master.C_1_3_10_23
import Classes_master.C_1_3_11_13
import Classes_master.C_1_3_11_20
import Classes_master.C_1_8_17_28
import Classes_master.C_1_11_22_23
import Classes_master.C_1_12_14_21
import Classes_master.C_1_12_14_22
import Classes_master.C_1_12_14_26
import Classes_master.C_1_12_14_27
import Classes_master.C_1_12_14_28
import Classes_master.C_1_12_15_18
import Classes_master.C_1_12_16_17
import Classes_master.C_1_12_16_18
import Classes_master.C_1_12_16_19
import Classes_master.C_1_12_16_25
import Classes_master.C_1_12_16_26
import Classes_master.C_1_12_17_22
import Classes_master.C_1_12_17_26
import Classes_master.C_1_12_18_19
import Classes_master.C_2_5_12_23
import Classes_master.C_2_7_18_27
import Classes_master.C_2_8_16_22
import Classes_master.C_2_11_12_27
import Classes_master.C_7_8_15_18
import Classes_master.C_7_8_21_22
import Classes_master.C_7_11_15_17
import Classes_master.C_7_16_19_21
import Classes_master.C_8_11_13_15
import Classes_master.C_8_11_13_16
import Classes_master.C_8_13_15_16

/-! Chunk 43 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk43 : List Quad :=
  [(1, 2, 20, 26),
   (1, 2, 20, 27),
   (1, 2, 20, 28),
   (1, 2, 21, 22),
   (1, 2, 21, 25),
   (1, 2, 21, 26),
   (1, 2, 21, 27),
   (1, 2, 21, 28),
   (1, 2, 22, 23),
   (1, 2, 22, 25),
   (1, 2, 22, 26),
   (1, 2, 22, 27),
   (1, 2, 22, 28),
   (1, 2, 23, 26),
   (1, 2, 23, 27),
   (1, 2, 23, 28),
   (1, 2, 24, 25),
   (1, 2, 24, 28),
   (1, 2, 25, 26),
   (1, 2, 25, 27),
   (1, 2, 25, 28),
   (1, 3, 4, 6),
   (1, 3, 4, 7),
   (1, 3, 4, 8),
   (1, 3, 4, 9),
   (1, 3, 4, 14),
   (1, 3, 4, 15),
   (1, 3, 4, 16),
   (1, 3, 4, 17),
   (1, 3, 4, 21),
   (1, 3, 4, 22),
   (1, 3, 5, 6),
   (1, 3, 5, 7),
   (1, 3, 5, 8),
   (1, 3, 5, 14),
   (1, 3, 5, 15),
   (1, 3, 5, 16),
   (1, 3, 5, 18),
   (1, 3, 5, 19),
   (1, 3, 5, 24),
   (1, 3, 5, 25),
   (1, 3, 6, 11),
   (1, 3, 6, 12),
   (1, 3, 6, 13),
   (1, 3, 6, 18),
   (1, 3, 6, 19),
   (1, 3, 6, 24),
   (1, 3, 6, 25),
   (1, 3, 6, 26),
   (1, 3, 7, 9),
   (1, 3, 7, 10),
   (1, 3, 7, 11),
   (1, 3, 7, 17),
   (1, 3, 7, 18),
   (1, 3, 7, 19),
   (1, 3, 7, 24),
   (1, 3, 7, 25),
   (1, 3, 7, 26),
   (1, 3, 8, 12),
   (1, 3, 8, 13),
   (1, 3, 8, 20),
   (1, 3, 8, 28),
   (1, 3, 9, 10),
   (1, 3, 9, 16),
   (1, 3, 9, 17),
   (1, 3, 9, 22),
   (1, 3, 9, 23),
   (1, 3, 10, 11),
   (1, 3, 10, 12),
   (1, 3, 10, 18),
   (1, 3, 10, 23),
   (1, 3, 11, 13),
   (1, 3, 11, 20),
   (1, 8, 17, 28),
   (1, 11, 22, 23),
   (1, 12, 14, 21),
   (1, 12, 14, 22),
   (1, 12, 14, 26),
   (1, 12, 14, 27),
   (1, 12, 14, 28),
   (1, 12, 15, 18),
   (1, 12, 16, 17),
   (1, 12, 16, 18),
   (1, 12, 16, 19),
   (1, 12, 16, 25),
   (1, 12, 16, 26),
   (1, 12, 17, 22),
   (1, 12, 17, 26),
   (1, 12, 18, 19),
   (2, 5, 12, 23),
   (2, 7, 18, 27),
   (2, 8, 16, 22),
   (2, 11, 12, 27),
   (7, 8, 15, 18),
   (7, 8, 21, 22),
   (7, 11, 15, 17),
   (7, 16, 19, 21),
   (8, 11, 13, 15),
   (8, 11, 13, 16),
   (8, 13, 15, 16)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk43`. -/
theorem chunk43_run : ∀ q ∈ chunk43, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_20_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_20_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_20_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_21_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_21_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_21_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_21_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_21_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_22_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_22_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_22_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_22_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_23_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_23_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_23_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_24_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_24_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_25_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_25_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_2_25_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_4_6_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_4_7_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_4_8_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_4_9_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_4_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_4_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_4_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_4_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_4_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_4_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_5_6_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_5_7_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_5_8_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_5_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_5_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_5_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_5_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_5_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_5_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_5_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_6_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_6_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_6_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_6_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_6_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_6_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_6_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_6_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_7_9_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_7_10_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_7_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_7_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_7_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_7_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_7_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_7_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_7_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_8_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_8_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_8_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_8_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_9_10_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_9_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_9_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_9_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_9_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_10_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_10_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_10_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_10_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_11_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_3_11_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_8_17_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_11_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_14_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_14_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_14_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_14_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_14_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_15_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_16_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_16_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_16_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_16_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_16_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_17_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_17_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_18_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_5_12_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_7_18_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_8_16_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_11_12_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_8_15_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_8_21_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_11_15_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_16_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_11_13_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_11_13_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_13_15_16_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
