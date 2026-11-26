import Sq26Lean.Rules.Discharge
import Classes_master.C_0_5_9_14
import Classes_master.C_0_5_9_15
import Classes_master.C_0_5_9_16
import Classes_master.C_0_5_9_17
import Classes_master.C_0_5_9_28
import Classes_master.C_0_5_9_29
import Classes_master.C_0_5_10_11
import Classes_master.C_0_5_10_12
import Classes_master.C_0_5_10_13
import Classes_master.C_0_5_10_14
import Classes_master.C_0_5_10_15
import Classes_master.C_0_5_10_16
import Classes_master.C_0_5_10_28
import Classes_master.C_0_5_11_12
import Classes_master.C_0_5_11_13
import Classes_master.C_0_5_11_14
import Classes_master.C_0_5_11_15
import Classes_master.C_0_5_11_16
import Classes_master.C_0_5_11_17
import Classes_master.C_0_5_11_18
import Classes_master.C_0_5_11_19
import Classes_master.C_0_5_11_20
import Classes_master.C_0_5_11_21
import Classes_master.C_0_5_11_26
import Classes_master.C_0_5_11_27
import Classes_master.C_0_5_11_28
import Classes_master.C_0_5_12_13
import Classes_master.C_0_5_12_14
import Classes_master.C_0_5_12_15
import Classes_master.C_0_5_12_16
import Classes_master.C_0_5_12_17
import Classes_master.C_0_5_12_18
import Classes_master.C_0_5_12_19
import Classes_master.C_0_5_12_20
import Classes_master.C_0_5_12_21
import Classes_master.C_0_5_12_22
import Classes_master.C_0_5_12_26
import Classes_master.C_0_5_12_27
import Classes_master.C_0_5_12_29
import Classes_master.C_0_5_13_14
import Classes_master.C_0_5_13_15
import Classes_master.C_0_5_13_16
import Classes_master.C_0_5_13_17
import Classes_master.C_0_5_13_18
import Classes_master.C_0_5_13_19
import Classes_master.C_0_5_13_27
import Classes_master.C_0_5_13_28
import Classes_master.C_0_5_13_29
import Classes_master.C_0_5_14_15
import Classes_master.C_0_5_14_16
import Classes_master.C_0_5_14_17
import Classes_master.C_0_5_14_18
import Classes_master.C_0_5_14_19
import Classes_master.C_0_5_14_28
import Classes_master.C_0_5_14_29
import Classes_master.C_0_5_15_16
import Classes_master.C_0_5_15_17
import Classes_master.C_0_5_15_18
import Classes_master.C_0_5_15_19
import Classes_master.C_0_5_15_20
import Classes_master.C_0_5_15_21
import Classes_master.C_0_5_15_22
import Classes_master.C_0_5_15_23
import Classes_master.C_0_5_16_24
import Classes_master.C_0_5_16_25
import Classes_master.C_0_5_16_26
import Classes_master.C_0_5_16_27
import Classes_master.C_0_5_16_28
import Classes_master.C_0_5_16_29
import Classes_master.C_0_5_17_18
import Classes_master.C_0_5_17_19
import Classes_master.C_0_5_18_21
import Classes_master.C_0_5_18_22
import Classes_master.C_0_5_18_23
import Classes_master.C_0_5_18_24
import Classes_master.C_0_5_18_25
import Classes_master.C_0_5_18_26
import Classes_master.C_0_5_18_27
import Classes_master.C_0_5_18_28
import Classes_master.C_0_5_18_29
import Classes_master.C_0_5_19_27
import Classes_master.C_0_5_19_28
import Classes_master.C_0_5_20_21
import Classes_master.C_0_5_20_22
import Classes_master.C_0_5_20_23
import Classes_master.C_0_5_20_29
import Classes_master.C_0_5_21_22
import Classes_master.C_0_5_21_23
import Classes_master.C_0_5_21_24
import Classes_master.C_0_5_21_25
import Classes_master.C_0_5_21_26
import Classes_master.C_0_5_21_27
import Classes_master.C_0_5_21_28
import Classes_master.C_0_5_21_29
import Classes_master.C_0_5_22_23
import Classes_master.C_0_5_23_27
import Classes_master.C_0_5_23_28
import Classes_master.C_0_5_23_29
import Classes_master.C_0_5_24_25
import Classes_master.C_0_5_24_26

/-! Chunk 16 of the index of L0 facts: 100 classes (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def chunk16 : List Quad :=
  [(0, 5, 9, 14),
   (0, 5, 9, 15),
   (0, 5, 9, 16),
   (0, 5, 9, 17),
   (0, 5, 9, 28),
   (0, 5, 9, 29),
   (0, 5, 10, 11),
   (0, 5, 10, 12),
   (0, 5, 10, 13),
   (0, 5, 10, 14),
   (0, 5, 10, 15),
   (0, 5, 10, 16),
   (0, 5, 10, 28),
   (0, 5, 11, 12),
   (0, 5, 11, 13),
   (0, 5, 11, 14),
   (0, 5, 11, 15),
   (0, 5, 11, 16),
   (0, 5, 11, 17),
   (0, 5, 11, 18),
   (0, 5, 11, 19),
   (0, 5, 11, 20),
   (0, 5, 11, 21),
   (0, 5, 11, 26),
   (0, 5, 11, 27),
   (0, 5, 11, 28),
   (0, 5, 12, 13),
   (0, 5, 12, 14),
   (0, 5, 12, 15),
   (0, 5, 12, 16),
   (0, 5, 12, 17),
   (0, 5, 12, 18),
   (0, 5, 12, 19),
   (0, 5, 12, 20),
   (0, 5, 12, 21),
   (0, 5, 12, 22),
   (0, 5, 12, 26),
   (0, 5, 12, 27),
   (0, 5, 12, 29),
   (0, 5, 13, 14),
   (0, 5, 13, 15),
   (0, 5, 13, 16),
   (0, 5, 13, 17),
   (0, 5, 13, 18),
   (0, 5, 13, 19),
   (0, 5, 13, 27),
   (0, 5, 13, 28),
   (0, 5, 13, 29),
   (0, 5, 14, 15),
   (0, 5, 14, 16),
   (0, 5, 14, 17),
   (0, 5, 14, 18),
   (0, 5, 14, 19),
   (0, 5, 14, 28),
   (0, 5, 14, 29),
   (0, 5, 15, 16),
   (0, 5, 15, 17),
   (0, 5, 15, 18),
   (0, 5, 15, 19),
   (0, 5, 15, 20),
   (0, 5, 15, 21),
   (0, 5, 15, 22),
   (0, 5, 15, 23),
   (0, 5, 16, 24),
   (0, 5, 16, 25),
   (0, 5, 16, 26),
   (0, 5, 16, 27),
   (0, 5, 16, 28),
   (0, 5, 16, 29),
   (0, 5, 17, 18),
   (0, 5, 17, 19),
   (0, 5, 18, 21),
   (0, 5, 18, 22),
   (0, 5, 18, 23),
   (0, 5, 18, 24),
   (0, 5, 18, 25),
   (0, 5, 18, 26),
   (0, 5, 18, 27),
   (0, 5, 18, 28),
   (0, 5, 18, 29),
   (0, 5, 19, 27),
   (0, 5, 19, 28),
   (0, 5, 20, 21),
   (0, 5, 20, 22),
   (0, 5, 20, 23),
   (0, 5, 20, 29),
   (0, 5, 21, 22),
   (0, 5, 21, 23),
   (0, 5, 21, 24),
   (0, 5, 21, 25),
   (0, 5, 21, 26),
   (0, 5, 21, 27),
   (0, 5, 21, 28),
   (0, 5, 21, 29),
   (0, 5, 22, 23),
   (0, 5, 23, 27),
   (0, 5, 23, 28),
   (0, 5, 23, 29),
   (0, 5, 24, 25),
   (0, 5, 24, 26)]

/-- The run hypothesis for this chunk: `ExternalRun masterBoard chunk16`. -/
theorem chunk16_run : ∀ q ∈ chunk16, ∃ cert : Cert, classOK masterBoard q cert = true :=
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_9_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_11_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_10_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_12_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_11_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_13_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_12_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_14_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_13_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_15_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_14_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_16_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_17_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_20_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_15_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_16_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_18_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_17_19_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_18_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_18_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_18_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_18_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_18_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_18_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_18_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_18_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_18_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_19_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_19_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_20_21_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_20_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_20_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_20_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_21_22_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_21_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_21_24_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_21_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_21_26_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_21_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_21_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_21_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_22_23_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_23_27_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_23_28_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_23_29_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_24_25_ex,
  List.forall_mem_cons.2 ⟨SqCheck.Classes_master.C_0_5_24_26_ex,
  fun _ h => absurd h List.not_mem_nil⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

end Sq26.Facts.L0ex
