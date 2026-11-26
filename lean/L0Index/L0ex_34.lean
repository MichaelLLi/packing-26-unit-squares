import Sq26Lean.Rules.Discharge
import Classes_master.C_0_10_13_29
import Classes_master.C_0_10_14_20
import Classes_master.C_0_10_14_28
import Classes_master.C_0_10_18_28
import Classes_master.C_0_10_18_29
import Classes_master.C_0_10_19_20
import Classes_master.C_0_10_20_23
import Classes_master.C_0_10_20_27
import Classes_master.C_0_10_22_24
import Classes_master.C_0_10_22_27
import Classes_master.C_0_10_23_28
import Classes_master.C_0_10_24_27
import Classes_master.C_0_10_24_28
import Classes_master.C_0_11_15_27
import Classes_master.C_0_12_21_25
import Classes_master.C_0_12_24_27
import Classes_master.C_0_12_25_26
import Classes_master.C_0_12_25_27
import Classes_master.C_0_12_25_28
import Classes_master.C_0_12_26_27
import Classes_master.C_0_12_27_28
import Classes_master.C_0_13_14_15
import Classes_master.C_0_13_14_16
import Classes_master.C_0_13_14_20
import Classes_master.C_0_13_14_21
import Classes_master.C_0_13_14_22
import Classes_master.C_0_13_14_25
import Classes_master.C_0_13_14_26
import Classes_master.C_0_13_14_27
import Classes_master.C_0_13_14_28
import Classes_master.C_0_13_14_29
import Classes_master.C_1_9_19_28
import Classes_master.C_1_10_14_20
import Classes_master.C_1_10_18_20
import Classes_master.C_1_12_15_24
import Classes_master.C_2_5_9_19
import Classes_master.C_2_9_15_23
import Classes_master.C_2_9_20_23
import Classes_master.C_2_10_14_20
import Classes_master.C_2_10_18_20
import Classes_master.C_2_13_20_23
import Classes_master.C_2_14_20_23
import Classes_master.C_3_5_9_19
import Classes_master.C_3_9_19_20
import Classes_master.C_3_10_14_20
import Classes_master.C_4_10_20_23
import Classes_master.C_5_6_9_19
import Classes_master.C_5_6_12_14
import Classes_master.C_5_6_20_24
import Classes_master.C_5_8_21_24
import Classes_master.C_5_9_11_19
import Classes_master.C_5_9_11_22
import Classes_master.C_5_9_12_19
import Classes_master.C_5_9_12_20
import Classes_master.C_5_9_12_23
import Classes_master.C_5_9_13_19
import Classes_master.C_5_9_13_23
import Classes_master.C_5_9_15_19
import Classes_master.C_5_9_15_23
import Classes_master.C_5_9_16_19
import Classes_master.C_5_9_17_19
import Classes_master.C_5_9_18_20
import Classes_master.C_5_9_19_22
import Classes_master.C_5_9_20_24
import Classes_master.C_5_10_14_20
import Classes_master.C_5_14_18_20
import Classes_master.C_5_14_18_21
import Classes_master.C_6_12_14_15
import Classes_master.C_6_13_18_20
import Classes_master.C_6_14_15_17
import Classes_master.C_6_14_17_20
import Classes_master.C_7_12_14_20
import Classes_master.C_7_12_17_22
import Classes_master.C_7_13_16_22
import Classes_master.C_7_14_15_20
import Classes_master.C_7_14_20_21
import Classes_master.C_7_15_17_21
import Classes_master.C_7_16_19_20
import Classes_master.C_7_17_18_20
import Classes_master.C_8_9_10_20
import Classes_master.C_8_9_12_15
import Classes_master.C_8_9_15_16
import Classes_master.C_8_9_15_18
import Classes_master.C_9_10_11_19
import Classes_master.C_9_10_12_19
import Classes_master.C_9_10_13_20
import Classes_master.C_9_10_14_20
import Classes_master.C_9_10_16_19
import Classes_master.C_9_11_13_15
import Classes_master.C_9_11_13_16
import Classes_master.C_9_11_13_20
import Classes_master.C_9_11_15_18
import Classes_master.C_9_11_15_19
import Classes_master.C_9_12_15_19
import Classes_master.C_9_15_16_19
import Classes_master.C_9_15_17_19
import Classes_master.C_10_11_14_18
import Classes_master.C_10_11_18_19
import Classes_master.C_10_12_14_16
import Classes_master.C_10_12_17_19

/-! Chunk 34 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk34 : List Quad :=
  [(0, 10, 13, 29),
   (0, 10, 14, 20),
   (0, 10, 14, 28),
   (0, 10, 18, 28),
   (0, 10, 18, 29),
   (0, 10, 19, 20),
   (0, 10, 20, 23),
   (0, 10, 20, 27),
   (0, 10, 22, 24),
   (0, 10, 22, 27),
   (0, 10, 23, 28),
   (0, 10, 24, 27),
   (0, 10, 24, 28),
   (0, 11, 15, 27),
   (0, 12, 21, 25),
   (0, 12, 24, 27),
   (0, 12, 25, 26),
   (0, 12, 25, 27),
   (0, 12, 25, 28),
   (0, 12, 26, 27),
   (0, 12, 27, 28),
   (0, 13, 14, 15),
   (0, 13, 14, 16),
   (0, 13, 14, 20),
   (0, 13, 14, 21),
   (0, 13, 14, 22),
   (0, 13, 14, 25),
   (0, 13, 14, 26),
   (0, 13, 14, 27),
   (0, 13, 14, 28),
   (0, 13, 14, 29),
   (1, 9, 19, 28),
   (1, 10, 14, 20),
   (1, 10, 18, 20),
   (1, 12, 15, 24),
   (2, 5, 9, 19),
   (2, 9, 15, 23),
   (2, 9, 20, 23),
   (2, 10, 14, 20),
   (2, 10, 18, 20),
   (2, 13, 20, 23),
   (2, 14, 20, 23),
   (3, 5, 9, 19),
   (3, 9, 19, 20),
   (3, 10, 14, 20),
   (4, 10, 20, 23),
   (5, 6, 9, 19),
   (5, 6, 12, 14),
   (5, 6, 20, 24),
   (5, 8, 21, 24),
   (5, 9, 11, 19),
   (5, 9, 11, 22),
   (5, 9, 12, 19),
   (5, 9, 12, 20),
   (5, 9, 12, 23),
   (5, 9, 13, 19),
   (5, 9, 13, 23),
   (5, 9, 15, 19),
   (5, 9, 15, 23),
   (5, 9, 16, 19),
   (5, 9, 17, 19),
   (5, 9, 18, 20),
   (5, 9, 19, 22),
   (5, 9, 20, 24),
   (5, 10, 14, 20),
   (5, 14, 18, 20),
   (5, 14, 18, 21),
   (6, 12, 14, 15),
   (6, 13, 18, 20),
   (6, 14, 15, 17),
   (6, 14, 17, 20),
   (7, 12, 14, 20),
   (7, 12, 17, 22),
   (7, 13, 16, 22),
   (7, 14, 15, 20),
   (7, 14, 20, 21),
   (7, 15, 17, 21),
   (7, 16, 19, 20),
   (7, 17, 18, 20),
   (8, 9, 10, 20),
   (8, 9, 12, 15),
   (8, 9, 15, 16),
   (8, 9, 15, 18),
   (9, 10, 11, 19),
   (9, 10, 12, 19),
   (9, 10, 13, 20),
   (9, 10, 14, 20),
   (9, 10, 16, 19),
   (9, 11, 13, 15),
   (9, 11, 13, 16),
   (9, 11, 13, 20),
   (9, 11, 15, 18),
   (9, 11, 15, 19),
   (9, 12, 15, 19),
   (9, 15, 16, 19),
   (9, 15, 17, 19),
   (10, 11, 14, 18),
   (10, 11, 18, 19),
   (10, 12, 14, 16),
   (10, 12, 17, 19)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk34`. -/
theorem chunk34_run : ∀ q ∈ chunk34, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_13_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_14_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_18_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_18_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_20_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_22_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_22_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_23_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_24_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_10_24_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_11_15_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_21_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_24_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_25_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_25_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_25_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_26_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_12_27_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_13_14_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_9_19_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_10_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_10_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_12_15_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_5_9_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_9_15_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_9_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_10_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_10_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_13_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_14_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_3_5_9_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_3_9_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_3_10_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_4_10_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_6_9_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_6_12_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_6_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_8_21_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_11_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_11_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_12_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_12_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_12_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_13_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_13_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_15_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_15_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_16_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_17_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_19_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_10_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_14_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_14_18_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_12_14_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_13_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_14_15_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_14_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_12_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_12_17_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_13_16_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_14_15_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_14_20_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_15_17_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_16_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_17_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_9_10_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_9_12_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_9_15_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_9_15_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_10_11_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_10_12_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_10_13_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_10_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_10_16_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_11_13_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_11_13_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_11_13_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_11_15_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_11_15_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_12_15_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_15_16_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_15_17_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_10_11_14_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_10_11_18_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_10_12_14_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_10_12_17_19_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
