import Sq26Lean.Rules.Discharge
import Classes_master.C_0_4_10_20
import Classes_master.C_0_5_9_19
import Classes_master.C_0_9_10_20
import Classes_master.C_0_9_10_29
import Classes_master.C_0_9_15_19
import Classes_master.C_1_4_10_20
import Classes_master.C_1_5_9_19
import Classes_master.C_1_10_20_24
import Classes_master.C_2_9_18_20
import Classes_master.C_2_10_19_20
import Classes_master.C_2_10_20_24
import Classes_master.C_3_10_20_24
import Classes_master.C_4_8_10_20
import Classes_master.C_4_9_19_20
import Classes_master.C_5_6_18_24
import Classes_master.C_5_7_17_18
import Classes_master.C_5_8_11_14
import Classes_master.C_5_8_14_17
import Classes_master.C_5_8_14_22
import Classes_master.C_5_8_16_22
import Classes_master.C_5_9_10_19
import Classes_master.C_5_11_14_23
import Classes_master.C_5_12_17_24
import Classes_master.C_5_14_16_22
import Classes_master.C_5_16_19_22
import Classes_master.C_6_9_10_19
import Classes_master.C_6_9_15_19
import Classes_master.C_6_9_15_23
import Classes_master.C_6_9_17_20
import Classes_master.C_6_10_12_19
import Classes_master.C_6_10_16_19
import Classes_master.C_6_11_15_22
import Classes_master.C_6_11_15_23
import Classes_master.C_6_11_16_17
import Classes_master.C_6_11_16_18
import Classes_master.C_6_11_16_19
import Classes_master.C_6_11_16_20
import Classes_master.C_6_11_16_21
import Classes_master.C_6_11_16_22
import Classes_master.C_6_11_16_23
import Classes_master.C_6_11_17_18
import Classes_master.C_6_11_17_19
import Classes_master.C_6_11_17_20
import Classes_master.C_6_11_17_21
import Classes_master.C_6_11_17_22
import Classes_master.C_6_11_17_23
import Classes_master.C_6_11_18_19
import Classes_master.C_6_11_18_20
import Classes_master.C_6_11_18_21
import Classes_master.C_6_11_18_22
import Classes_master.C_6_11_18_23
import Classes_master.C_6_11_19_20
import Classes_master.C_6_11_19_21
import Classes_master.C_6_12_15_19
import Classes_master.C_6_12_19_21
import Classes_master.C_6_14_15_16
import Classes_master.C_6_15_16_19
import Classes_master.C_6_16_19_21
import Classes_master.C_7_9_10_20
import Classes_master.C_7_9_10_21
import Classes_master.C_7_9_11_15
import Classes_master.C_7_9_15_16
import Classes_master.C_7_10_13_14
import Classes_master.C_7_10_13_19
import Classes_master.C_7_10_14_20
import Classes_master.C_7_10_14_21
import Classes_master.C_7_11_14_15
import Classes_master.C_7_13_14_15
import Classes_master.C_7_13_14_21
import Classes_master.C_7_13_15_19
import Classes_master.C_7_13_19_21
import Classes_master.C_7_14_15_17
import Classes_master.C_7_14_15_21
import Classes_master.C_7_15_19_21
import Classes_master.C_7_16_17_20
import Classes_master.C_8_10_11_14
import Classes_master.C_8_10_14_16
import Classes_master.C_8_10_14_20
import Classes_master.C_8_10_19_21
import Classes_master.C_8_11_14_15
import Classes_master.C_8_11_14_16
import Classes_master.C_8_11_17_20
import Classes_master.C_8_11_19_20
import Classes_master.C_8_13_15_18
import Classes_master.C_8_14_15_16
import Classes_master.C_8_14_15_18
import Classes_master.C_8_16_17_20
import Classes_master.C_9_10_11_18
import Classes_master.C_9_10_12_13
import Classes_master.C_9_10_12_18
import Classes_master.C_9_10_13_16
import Classes_master.C_9_12_13_15
import Classes_master.C_9_12_15_18
import Classes_master.C_9_13_15_16
import Classes_master.C_12_13_14_17
import Classes_master.C_12_13_15_16
import Classes_master.C_12_13_15_17
import Classes_master.C_12_13_16_17
import Classes_master.C_12_14_15_16
import Classes_master.C_12_14_15_17

/-! Chunk 136 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk136 : List Quad :=
  [(0, 4, 10, 20),
   (0, 5, 9, 19),
   (0, 9, 10, 20),
   (0, 9, 10, 29),
   (0, 9, 15, 19),
   (1, 4, 10, 20),
   (1, 5, 9, 19),
   (1, 10, 20, 24),
   (2, 9, 18, 20),
   (2, 10, 19, 20),
   (2, 10, 20, 24),
   (3, 10, 20, 24),
   (4, 8, 10, 20),
   (4, 9, 19, 20),
   (5, 6, 18, 24),
   (5, 7, 17, 18),
   (5, 8, 11, 14),
   (5, 8, 14, 17),
   (5, 8, 14, 22),
   (5, 8, 16, 22),
   (5, 9, 10, 19),
   (5, 11, 14, 23),
   (5, 12, 17, 24),
   (5, 14, 16, 22),
   (5, 16, 19, 22),
   (6, 9, 10, 19),
   (6, 9, 15, 19),
   (6, 9, 15, 23),
   (6, 9, 17, 20),
   (6, 10, 12, 19),
   (6, 10, 16, 19),
   (6, 11, 15, 22),
   (6, 11, 15, 23),
   (6, 11, 16, 17),
   (6, 11, 16, 18),
   (6, 11, 16, 19),
   (6, 11, 16, 20),
   (6, 11, 16, 21),
   (6, 11, 16, 22),
   (6, 11, 16, 23),
   (6, 11, 17, 18),
   (6, 11, 17, 19),
   (6, 11, 17, 20),
   (6, 11, 17, 21),
   (6, 11, 17, 22),
   (6, 11, 17, 23),
   (6, 11, 18, 19),
   (6, 11, 18, 20),
   (6, 11, 18, 21),
   (6, 11, 18, 22),
   (6, 11, 18, 23),
   (6, 11, 19, 20),
   (6, 11, 19, 21),
   (6, 12, 15, 19),
   (6, 12, 19, 21),
   (6, 14, 15, 16),
   (6, 15, 16, 19),
   (6, 16, 19, 21),
   (7, 9, 10, 20),
   (7, 9, 10, 21),
   (7, 9, 11, 15),
   (7, 9, 15, 16),
   (7, 10, 13, 14),
   (7, 10, 13, 19),
   (7, 10, 14, 20),
   (7, 10, 14, 21),
   (7, 11, 14, 15),
   (7, 13, 14, 15),
   (7, 13, 14, 21),
   (7, 13, 15, 19),
   (7, 13, 19, 21),
   (7, 14, 15, 17),
   (7, 14, 15, 21),
   (7, 15, 19, 21),
   (7, 16, 17, 20),
   (8, 10, 11, 14),
   (8, 10, 14, 16),
   (8, 10, 14, 20),
   (8, 10, 19, 21),
   (8, 11, 14, 15),
   (8, 11, 14, 16),
   (8, 11, 17, 20),
   (8, 11, 19, 20),
   (8, 13, 15, 18),
   (8, 14, 15, 16),
   (8, 14, 15, 18),
   (8, 16, 17, 20),
   (9, 10, 11, 18),
   (9, 10, 12, 13),
   (9, 10, 12, 18),
   (9, 10, 13, 16),
   (9, 12, 13, 15),
   (9, 12, 15, 18),
   (9, 13, 15, 16),
   (12, 13, 14, 17),
   (12, 13, 15, 16),
   (12, 13, 15, 17),
   (12, 13, 16, 17),
   (12, 14, 15, 16),
   (12, 14, 15, 17)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk136`. -/
theorem chunk136_run : ∀ q ∈ chunk136, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_4_10_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_10_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_10_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_9_15_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_4_10_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_5_9_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_1_10_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_9_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_10_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_2_10_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_3_10_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_4_8_10_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_4_9_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_6_18_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_7_17_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_8_11_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_8_14_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_8_14_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_8_16_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_9_10_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_11_14_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_12_17_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_14_16_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_5_16_19_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_9_10_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_9_15_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_9_15_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_9_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_10_12_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_10_16_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_15_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_15_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_16_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_16_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_16_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_16_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_16_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_16_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_16_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_17_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_17_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_17_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_17_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_17_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_18_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_18_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_18_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_18_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_11_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_12_15_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_12_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_14_15_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_15_16_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_6_16_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_9_10_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_9_10_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_9_11_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_9_15_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_10_13_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_10_13_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_10_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_10_14_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_11_14_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_13_14_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_13_14_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_13_15_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_13_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_14_15_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_14_15_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_15_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_7_16_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_10_11_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_10_14_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_10_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_10_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_11_14_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_11_14_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_11_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_11_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_13_15_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_14_15_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_14_15_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_8_16_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_10_11_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_10_12_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_10_12_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_10_13_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_12_13_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_12_15_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_9_13_15_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_12_13_14_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_12_13_15_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_12_13_15_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_12_13_16_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_12_14_15_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_12_14_15_17_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
