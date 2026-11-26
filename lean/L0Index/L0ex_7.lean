import Sq26Lean.Rules.Discharge
import Classes_master.C_0_5_8_24
import Classes_master.C_0_5_8_25
import Classes_master.C_0_5_8_26
import Classes_master.C_0_5_8_27
import Classes_master.C_0_5_8_28
import Classes_master.C_0_5_9_18
import Classes_master.C_0_5_9_20
import Classes_master.C_0_5_9_21
import Classes_master.C_0_5_9_22
import Classes_master.C_0_5_9_23
import Classes_master.C_0_5_9_24
import Classes_master.C_0_5_9_25
import Classes_master.C_0_5_9_26
import Classes_master.C_0_5_9_27
import Classes_master.C_0_5_10_17
import Classes_master.C_0_5_10_18
import Classes_master.C_0_5_10_19
import Classes_master.C_0_5_10_20
import Classes_master.C_0_5_10_21
import Classes_master.C_0_5_10_22
import Classes_master.C_0_5_10_23
import Classes_master.C_0_5_10_24
import Classes_master.C_0_5_10_25
import Classes_master.C_0_5_10_26
import Classes_master.C_0_5_10_27
import Classes_master.C_0_5_11_22
import Classes_master.C_0_5_11_23
import Classes_master.C_0_5_11_24
import Classes_master.C_0_5_11_25
import Classes_master.C_0_5_12_23
import Classes_master.C_0_5_12_24
import Classes_master.C_0_5_12_25
import Classes_master.C_0_5_13_20
import Classes_master.C_0_5_13_21
import Classes_master.C_0_5_13_22
import Classes_master.C_0_5_13_24
import Classes_master.C_0_5_13_25
import Classes_master.C_0_5_13_26
import Classes_master.C_0_5_14_20
import Classes_master.C_0_5_14_21
import Classes_master.C_0_5_14_22
import Classes_master.C_0_5_14_23
import Classes_master.C_0_5_14_24
import Classes_master.C_0_5_14_25
import Classes_master.C_0_5_14_26
import Classes_master.C_0_5_14_27
import Classes_master.C_0_5_15_24
import Classes_master.C_0_5_15_25
import Classes_master.C_0_5_15_26
import Classes_master.C_0_5_15_27
import Classes_master.C_0_5_15_28
import Classes_master.C_0_5_15_29
import Classes_master.C_0_5_16_17
import Classes_master.C_0_5_16_18
import Classes_master.C_0_5_16_19
import Classes_master.C_0_5_16_20
import Classes_master.C_0_5_16_21
import Classes_master.C_0_5_16_22
import Classes_master.C_0_5_16_23
import Classes_master.C_0_5_17_20
import Classes_master.C_0_5_17_21
import Classes_master.C_0_5_17_22
import Classes_master.C_0_5_17_23
import Classes_master.C_0_5_17_24
import Classes_master.C_0_5_17_25
import Classes_master.C_0_5_17_26
import Classes_master.C_0_5_17_27
import Classes_master.C_0_5_17_28
import Classes_master.C_0_5_17_29
import Classes_master.C_0_5_18_19
import Classes_master.C_0_5_18_20
import Classes_master.C_0_5_19_20
import Classes_master.C_0_5_19_21
import Classes_master.C_0_5_19_22
import Classes_master.C_0_5_19_23
import Classes_master.C_0_5_19_24
import Classes_master.C_0_5_19_25
import Classes_master.C_0_5_19_26
import Classes_master.C_0_5_20_24
import Classes_master.C_0_5_20_25
import Classes_master.C_0_5_20_26
import Classes_master.C_0_5_20_27
import Classes_master.C_0_5_20_28
import Classes_master.C_0_5_22_24
import Classes_master.C_0_5_22_25
import Classes_master.C_0_5_22_26
import Classes_master.C_0_5_22_27
import Classes_master.C_0_5_22_28
import Classes_master.C_0_5_22_29
import Classes_master.C_0_5_23_24
import Classes_master.C_0_5_23_25
import Classes_master.C_0_5_23_26
import Classes_master.C_0_5_24_28
import Classes_master.C_0_5_24_29
import Classes_master.C_0_5_25_26
import Classes_master.C_0_5_25_27
import Classes_master.C_0_5_25_28
import Classes_master.C_0_5_26_27
import Classes_master.C_0_5_26_28
import Classes_master.C_0_6_7_22

/-! Chunk 7 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk7 : List Quad :=
  [(0, 5, 8, 24),
   (0, 5, 8, 25),
   (0, 5, 8, 26),
   (0, 5, 8, 27),
   (0, 5, 8, 28),
   (0, 5, 9, 18),
   (0, 5, 9, 20),
   (0, 5, 9, 21),
   (0, 5, 9, 22),
   (0, 5, 9, 23),
   (0, 5, 9, 24),
   (0, 5, 9, 25),
   (0, 5, 9, 26),
   (0, 5, 9, 27),
   (0, 5, 10, 17),
   (0, 5, 10, 18),
   (0, 5, 10, 19),
   (0, 5, 10, 20),
   (0, 5, 10, 21),
   (0, 5, 10, 22),
   (0, 5, 10, 23),
   (0, 5, 10, 24),
   (0, 5, 10, 25),
   (0, 5, 10, 26),
   (0, 5, 10, 27),
   (0, 5, 11, 22),
   (0, 5, 11, 23),
   (0, 5, 11, 24),
   (0, 5, 11, 25),
   (0, 5, 12, 23),
   (0, 5, 12, 24),
   (0, 5, 12, 25),
   (0, 5, 13, 20),
   (0, 5, 13, 21),
   (0, 5, 13, 22),
   (0, 5, 13, 24),
   (0, 5, 13, 25),
   (0, 5, 13, 26),
   (0, 5, 14, 20),
   (0, 5, 14, 21),
   (0, 5, 14, 22),
   (0, 5, 14, 23),
   (0, 5, 14, 24),
   (0, 5, 14, 25),
   (0, 5, 14, 26),
   (0, 5, 14, 27),
   (0, 5, 15, 24),
   (0, 5, 15, 25),
   (0, 5, 15, 26),
   (0, 5, 15, 27),
   (0, 5, 15, 28),
   (0, 5, 15, 29),
   (0, 5, 16, 17),
   (0, 5, 16, 18),
   (0, 5, 16, 19),
   (0, 5, 16, 20),
   (0, 5, 16, 21),
   (0, 5, 16, 22),
   (0, 5, 16, 23),
   (0, 5, 17, 20),
   (0, 5, 17, 21),
   (0, 5, 17, 22),
   (0, 5, 17, 23),
   (0, 5, 17, 24),
   (0, 5, 17, 25),
   (0, 5, 17, 26),
   (0, 5, 17, 27),
   (0, 5, 17, 28),
   (0, 5, 17, 29),
   (0, 5, 18, 19),
   (0, 5, 18, 20),
   (0, 5, 19, 20),
   (0, 5, 19, 21),
   (0, 5, 19, 22),
   (0, 5, 19, 23),
   (0, 5, 19, 24),
   (0, 5, 19, 25),
   (0, 5, 19, 26),
   (0, 5, 20, 24),
   (0, 5, 20, 25),
   (0, 5, 20, 26),
   (0, 5, 20, 27),
   (0, 5, 20, 28),
   (0, 5, 22, 24),
   (0, 5, 22, 25),
   (0, 5, 22, 26),
   (0, 5, 22, 27),
   (0, 5, 22, 28),
   (0, 5, 22, 29),
   (0, 5, 23, 24),
   (0, 5, 23, 25),
   (0, 5, 23, 26),
   (0, 5, 24, 28),
   (0, 5, 24, 29),
   (0, 5, 25, 26),
   (0, 5, 25, 27),
   (0, 5, 25, 28),
   (0, 5, 26, 27),
   (0, 5, 26, 28),
   (0, 6, 7, 22)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk7`. -/
theorem chunk7_run : ∀ q ∈ chunk7, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_8_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_8_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_8_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_8_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_8_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_18_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_18_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_19_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_19_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_19_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_19_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_19_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_19_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_19_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_20_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_20_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_20_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_20_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_20_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_22_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_22_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_22_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_22_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_22_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_22_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_23_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_23_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_23_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_24_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_24_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_25_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_25_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_25_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_26_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_26_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_6_7_22_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
