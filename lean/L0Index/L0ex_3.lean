import Sq26Lean.Rules.Discharge
import Classes_master.C_0_2_13_16
import Classes_master.C_0_2_13_27
import Classes_master.C_0_2_13_28
import Classes_master.C_0_2_13_29
import Classes_master.C_0_2_14_15
import Classes_master.C_0_2_14_16
import Classes_master.C_0_2_14_17
import Classes_master.C_0_2_14_18
import Classes_master.C_0_2_14_19
import Classes_master.C_0_2_14_28
import Classes_master.C_0_2_14_29
import Classes_master.C_0_2_15_16
import Classes_master.C_0_2_15_17
import Classes_master.C_0_2_15_18
import Classes_master.C_0_2_16_17
import Classes_master.C_0_2_16_18
import Classes_master.C_0_2_16_19
import Classes_master.C_0_2_16_20
import Classes_master.C_0_2_16_21
import Classes_master.C_0_2_16_22
import Classes_master.C_0_2_16_29
import Classes_master.C_0_2_17_18
import Classes_master.C_0_2_17_19
import Classes_master.C_0_2_17_20
import Classes_master.C_0_2_17_21
import Classes_master.C_0_2_17_22
import Classes_master.C_0_2_17_27
import Classes_master.C_0_2_17_28
import Classes_master.C_0_2_17_29
import Classes_master.C_0_2_18_19
import Classes_master.C_0_2_18_27
import Classes_master.C_0_2_18_28
import Classes_master.C_0_2_18_29
import Classes_master.C_0_2_19_20
import Classes_master.C_0_2_19_21
import Classes_master.C_0_2_19_22
import Classes_master.C_0_2_20_22
import Classes_master.C_0_2_20_23
import Classes_master.C_0_2_20_24
import Classes_master.C_0_2_20_25
import Classes_master.C_0_2_20_26
import Classes_master.C_0_2_20_27
import Classes_master.C_0_2_21_28
import Classes_master.C_0_2_21_29
import Classes_master.C_0_2_22_23
import Classes_master.C_0_2_23_26
import Classes_master.C_0_2_23_27
import Classes_master.C_0_2_23_28
import Classes_master.C_0_2_23_29
import Classes_master.C_0_2_24_25
import Classes_master.C_0_2_24_26
import Classes_master.C_0_2_26_27
import Classes_master.C_0_2_26_28
import Classes_master.C_0_2_26_29
import Classes_master.C_0_2_27_28
import Classes_master.C_0_2_27_29
import Classes_master.C_0_3_4_5
import Classes_master.C_0_3_4_6
import Classes_master.C_0_3_4_7
import Classes_master.C_0_3_4_8
import Classes_master.C_0_3_4_9
import Classes_master.C_0_3_4_22
import Classes_master.C_0_3_4_23
import Classes_master.C_0_3_4_24
import Classes_master.C_0_3_4_25
import Classes_master.C_0_3_4_26
import Classes_master.C_0_3_4_27
import Classes_master.C_0_3_4_28
import Classes_master.C_0_3_4_29
import Classes_master.C_0_3_5_6
import Classes_master.C_0_3_5_7
import Classes_master.C_0_3_5_8
import Classes_master.C_0_3_5_9
import Classes_master.C_0_3_5_10
import Classes_master.C_0_3_5_11
import Classes_master.C_0_3_5_12
import Classes_master.C_0_3_5_13
import Classes_master.C_0_3_5_24
import Classes_master.C_0_3_5_25
import Classes_master.C_0_3_5_26
import Classes_master.C_0_3_5_27
import Classes_master.C_0_3_5_28
import Classes_master.C_0_3_5_29
import Classes_master.C_0_3_6_7
import Classes_master.C_0_3_6_8
import Classes_master.C_0_3_6_9
import Classes_master.C_0_3_6_10
import Classes_master.C_0_3_6_11
import Classes_master.C_0_3_6_12
import Classes_master.C_0_3_6_25
import Classes_master.C_0_3_6_26
import Classes_master.C_0_3_6_27
import Classes_master.C_0_3_6_28
import Classes_master.C_0_3_6_29
import Classes_master.C_0_3_7_8
import Classes_master.C_0_3_7_9
import Classes_master.C_0_3_7_10
import Classes_master.C_0_3_7_11
import Classes_master.C_0_3_7_12
import Classes_master.C_0_3_7_13

/-! Chunk 3 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk3 : List Quad :=
  [(0, 2, 13, 16),
   (0, 2, 13, 27),
   (0, 2, 13, 28),
   (0, 2, 13, 29),
   (0, 2, 14, 15),
   (0, 2, 14, 16),
   (0, 2, 14, 17),
   (0, 2, 14, 18),
   (0, 2, 14, 19),
   (0, 2, 14, 28),
   (0, 2, 14, 29),
   (0, 2, 15, 16),
   (0, 2, 15, 17),
   (0, 2, 15, 18),
   (0, 2, 16, 17),
   (0, 2, 16, 18),
   (0, 2, 16, 19),
   (0, 2, 16, 20),
   (0, 2, 16, 21),
   (0, 2, 16, 22),
   (0, 2, 16, 29),
   (0, 2, 17, 18),
   (0, 2, 17, 19),
   (0, 2, 17, 20),
   (0, 2, 17, 21),
   (0, 2, 17, 22),
   (0, 2, 17, 27),
   (0, 2, 17, 28),
   (0, 2, 17, 29),
   (0, 2, 18, 19),
   (0, 2, 18, 27),
   (0, 2, 18, 28),
   (0, 2, 18, 29),
   (0, 2, 19, 20),
   (0, 2, 19, 21),
   (0, 2, 19, 22),
   (0, 2, 20, 22),
   (0, 2, 20, 23),
   (0, 2, 20, 24),
   (0, 2, 20, 25),
   (0, 2, 20, 26),
   (0, 2, 20, 27),
   (0, 2, 21, 28),
   (0, 2, 21, 29),
   (0, 2, 22, 23),
   (0, 2, 23, 26),
   (0, 2, 23, 27),
   (0, 2, 23, 28),
   (0, 2, 23, 29),
   (0, 2, 24, 25),
   (0, 2, 24, 26),
   (0, 2, 26, 27),
   (0, 2, 26, 28),
   (0, 2, 26, 29),
   (0, 2, 27, 28),
   (0, 2, 27, 29),
   (0, 3, 4, 5),
   (0, 3, 4, 6),
   (0, 3, 4, 7),
   (0, 3, 4, 8),
   (0, 3, 4, 9),
   (0, 3, 4, 22),
   (0, 3, 4, 23),
   (0, 3, 4, 24),
   (0, 3, 4, 25),
   (0, 3, 4, 26),
   (0, 3, 4, 27),
   (0, 3, 4, 28),
   (0, 3, 4, 29),
   (0, 3, 5, 6),
   (0, 3, 5, 7),
   (0, 3, 5, 8),
   (0, 3, 5, 9),
   (0, 3, 5, 10),
   (0, 3, 5, 11),
   (0, 3, 5, 12),
   (0, 3, 5, 13),
   (0, 3, 5, 24),
   (0, 3, 5, 25),
   (0, 3, 5, 26),
   (0, 3, 5, 27),
   (0, 3, 5, 28),
   (0, 3, 5, 29),
   (0, 3, 6, 7),
   (0, 3, 6, 8),
   (0, 3, 6, 9),
   (0, 3, 6, 10),
   (0, 3, 6, 11),
   (0, 3, 6, 12),
   (0, 3, 6, 25),
   (0, 3, 6, 26),
   (0, 3, 6, 27),
   (0, 3, 6, 28),
   (0, 3, 6, 29),
   (0, 3, 7, 8),
   (0, 3, 7, 9),
   (0, 3, 7, 10),
   (0, 3, 7, 11),
   (0, 3, 7, 12),
   (0, 3, 7, 13)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk3`. -/
theorem chunk3_run : ∀ q ∈ chunk3, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_13_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_13_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_13_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_13_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_14_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_14_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_14_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_14_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_14_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_14_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_14_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_15_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_15_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_15_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_16_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_16_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_16_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_16_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_16_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_16_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_16_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_17_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_17_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_17_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_17_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_17_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_17_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_17_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_18_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_18_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_18_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_18_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_19_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_20_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_20_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_20_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_20_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_21_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_21_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_23_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_23_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_23_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_23_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_24_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_24_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_26_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_26_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_26_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_27_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_2_27_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_5_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_6_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_7_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_8_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_9_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_4_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_6_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_7_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_8_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_9_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_10_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_5_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_6_7_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_6_8_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_6_9_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_6_10_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_6_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_6_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_6_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_6_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_6_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_6_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_6_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_7_8_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_7_9_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_7_10_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_7_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_7_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_3_7_13_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
