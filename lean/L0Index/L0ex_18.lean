import Sq26Lean.Rules.Discharge
import Classes_master.C_0_6_19_22
import Classes_master.C_0_6_19_23
import Classes_master.C_0_6_19_24
import Classes_master.C_0_6_19_25
import Classes_master.C_0_6_19_26
import Classes_master.C_0_6_20_21
import Classes_master.C_0_6_20_22
import Classes_master.C_0_6_20_23
import Classes_master.C_0_6_20_24
import Classes_master.C_0_6_20_25
import Classes_master.C_0_6_20_26
import Classes_master.C_0_6_20_27
import Classes_master.C_0_6_20_28
import Classes_master.C_0_6_20_29
import Classes_master.C_0_6_21_22
import Classes_master.C_0_6_21_23
import Classes_master.C_0_6_21_24
import Classes_master.C_0_6_21_25
import Classes_master.C_0_6_21_26
import Classes_master.C_0_6_21_27
import Classes_master.C_0_6_21_28
import Classes_master.C_0_6_21_29
import Classes_master.C_0_6_22_23
import Classes_master.C_0_6_22_25
import Classes_master.C_0_6_22_26
import Classes_master.C_0_6_22_27
import Classes_master.C_0_6_22_28
import Classes_master.C_0_6_23_24
import Classes_master.C_0_6_23_25
import Classes_master.C_0_6_23_26
import Classes_master.C_0_6_23_27
import Classes_master.C_0_6_23_28
import Classes_master.C_0_6_23_29
import Classes_master.C_0_6_24_25
import Classes_master.C_0_6_24_26
import Classes_master.C_0_6_24_27
import Classes_master.C_0_6_24_28
import Classes_master.C_0_6_25_26
import Classes_master.C_0_6_25_27
import Classes_master.C_0_6_25_28
import Classes_master.C_0_6_26_27
import Classes_master.C_0_6_26_28
import Classes_master.C_0_6_27_28
import Classes_master.C_0_7_8_9
import Classes_master.C_0_7_8_10
import Classes_master.C_0_7_8_11
import Classes_master.C_0_7_8_12
import Classes_master.C_0_7_8_13
import Classes_master.C_0_7_8_14
import Classes_master.C_0_7_8_15
import Classes_master.C_0_7_8_16
import Classes_master.C_0_7_8_17
import Classes_master.C_0_7_8_18
import Classes_master.C_0_7_8_19
import Classes_master.C_0_7_8_20
import Classes_master.C_0_7_8_21
import Classes_master.C_0_7_8_22
import Classes_master.C_0_7_8_23
import Classes_master.C_0_7_8_24
import Classes_master.C_0_7_8_25
import Classes_master.C_0_7_8_26
import Classes_master.C_0_7_8_27
import Classes_master.C_0_7_8_28
import Classes_master.C_0_7_8_29
import Classes_master.C_0_7_9_10
import Classes_master.C_0_7_9_11
import Classes_master.C_0_7_9_12
import Classes_master.C_0_7_9_13
import Classes_master.C_0_7_9_14
import Classes_master.C_0_7_9_15
import Classes_master.C_0_7_9_16
import Classes_master.C_0_7_9_17
import Classes_master.C_0_7_9_18
import Classes_master.C_0_7_9_19
import Classes_master.C_0_7_9_20
import Classes_master.C_0_7_9_21
import Classes_master.C_0_7_9_22
import Classes_master.C_0_7_9_23
import Classes_master.C_0_7_9_24
import Classes_master.C_0_7_9_25
import Classes_master.C_0_7_9_26
import Classes_master.C_0_7_9_27
import Classes_master.C_0_7_9_28
import Classes_master.C_0_7_9_29
import Classes_master.C_0_7_10_11
import Classes_master.C_0_7_10_12
import Classes_master.C_0_7_10_13
import Classes_master.C_0_7_10_14
import Classes_master.C_0_7_10_15
import Classes_master.C_0_7_10_16
import Classes_master.C_0_7_10_17
import Classes_master.C_0_7_10_18
import Classes_master.C_0_7_10_21
import Classes_master.C_0_7_10_22
import Classes_master.C_0_7_10_23
import Classes_master.C_0_7_10_24
import Classes_master.C_0_7_10_25
import Classes_master.C_0_7_10_26
import Classes_master.C_0_7_10_27
import Classes_master.C_0_7_11_12

/-! Chunk 18 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk18 : List Quad :=
  [(0, 6, 19, 22),
   (0, 6, 19, 23),
   (0, 6, 19, 24),
   (0, 6, 19, 25),
   (0, 6, 19, 26),
   (0, 6, 20, 21),
   (0, 6, 20, 22),
   (0, 6, 20, 23),
   (0, 6, 20, 24),
   (0, 6, 20, 25),
   (0, 6, 20, 26),
   (0, 6, 20, 27),
   (0, 6, 20, 28),
   (0, 6, 20, 29),
   (0, 6, 21, 22),
   (0, 6, 21, 23),
   (0, 6, 21, 24),
   (0, 6, 21, 25),
   (0, 6, 21, 26),
   (0, 6, 21, 27),
   (0, 6, 21, 28),
   (0, 6, 21, 29),
   (0, 6, 22, 23),
   (0, 6, 22, 25),
   (0, 6, 22, 26),
   (0, 6, 22, 27),
   (0, 6, 22, 28),
   (0, 6, 23, 24),
   (0, 6, 23, 25),
   (0, 6, 23, 26),
   (0, 6, 23, 27),
   (0, 6, 23, 28),
   (0, 6, 23, 29),
   (0, 6, 24, 25),
   (0, 6, 24, 26),
   (0, 6, 24, 27),
   (0, 6, 24, 28),
   (0, 6, 25, 26),
   (0, 6, 25, 27),
   (0, 6, 25, 28),
   (0, 6, 26, 27),
   (0, 6, 26, 28),
   (0, 6, 27, 28),
   (0, 7, 8, 9),
   (0, 7, 8, 10),
   (0, 7, 8, 11),
   (0, 7, 8, 12),
   (0, 7, 8, 13),
   (0, 7, 8, 14),
   (0, 7, 8, 15),
   (0, 7, 8, 16),
   (0, 7, 8, 17),
   (0, 7, 8, 18),
   (0, 7, 8, 19),
   (0, 7, 8, 20),
   (0, 7, 8, 21),
   (0, 7, 8, 22),
   (0, 7, 8, 23),
   (0, 7, 8, 24),
   (0, 7, 8, 25),
   (0, 7, 8, 26),
   (0, 7, 8, 27),
   (0, 7, 8, 28),
   (0, 7, 8, 29),
   (0, 7, 9, 10),
   (0, 7, 9, 11),
   (0, 7, 9, 12),
   (0, 7, 9, 13),
   (0, 7, 9, 14),
   (0, 7, 9, 15),
   (0, 7, 9, 16),
   (0, 7, 9, 17),
   (0, 7, 9, 18),
   (0, 7, 9, 19),
   (0, 7, 9, 20),
   (0, 7, 9, 21),
   (0, 7, 9, 22),
   (0, 7, 9, 23),
   (0, 7, 9, 24),
   (0, 7, 9, 25),
   (0, 7, 9, 26),
   (0, 7, 9, 27),
   (0, 7, 9, 28),
   (0, 7, 9, 29),
   (0, 7, 10, 11),
   (0, 7, 10, 12),
   (0, 7, 10, 13),
   (0, 7, 10, 14),
   (0, 7, 10, 15),
   (0, 7, 10, 16),
   (0, 7, 10, 17),
   (0, 7, 10, 18),
   (0, 7, 10, 21),
   (0, 7, 10, 22),
   (0, 7, 10, 23),
   (0, 7, 10, 24),
   (0, 7, 10, 25),
   (0, 7, 10, 26),
   (0, 7, 10, 27),
   (0, 7, 11, 12)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk18`. -/
theorem chunk18_run : ∀ q ∈ chunk18, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_19_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_19_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_19_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_19_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_19_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_20_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_20_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_20_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_20_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_20_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_20_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_20_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_21_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_21_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_21_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_21_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_21_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_21_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_21_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_21_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_22_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_22_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_22_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_22_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_23_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_23_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_23_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_23_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_23_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_23_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_24_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_24_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_24_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_24_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_25_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_25_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_25_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_26_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_26_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_27_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_9_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_10_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_8_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_10_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_9_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_10_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_7_11_12_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
