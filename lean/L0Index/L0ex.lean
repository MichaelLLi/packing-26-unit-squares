import L0Index.L0ex_0
import L0Index.L0ex_1
import L0Index.L0ex_2
import L0Index.L0ex_3
import L0Index.L0ex_4
import L0Index.L0ex_5
import L0Index.L0ex_6
import L0Index.L0ex_7
import L0Index.L0ex_8
import L0Index.L0ex_9
import L0Index.L0ex_10
import L0Index.L0ex_11
import L0Index.L0ex_12
import L0Index.L0ex_13
import L0Index.L0ex_14
import L0Index.L0ex_15
import L0Index.L0ex_16
import L0Index.L0ex_17
import L0Index.L0ex_18
import L0Index.L0ex_19
import L0Index.L0ex_20
import L0Index.L0ex_21
import L0Index.L0ex_22
import L0Index.L0ex_23
import L0Index.L0ex_24
import L0Index.L0ex_25
import L0Index.L0ex_26
import L0Index.L0ex_27
import L0Index.L0ex_28
import L0Index.L0ex_29
import L0Index.L0ex_30
import L0Index.L0ex_31
import L0Index.L0ex_32
import L0Index.L0ex_33
import L0Index.L0ex_34

/-! Index of the 3500 L0 facts in 35 chunks (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def all : List Quad :=
  chunk0 ++ (chunk1 ++ (chunk2 ++ (chunk3 ++ (chunk4 ++ (chunk5 ++ (chunk6 ++ (chunk7 ++ (chunk8 ++ (chunk9 ++ (chunk10 ++ (chunk11 ++ (chunk12 ++ (chunk13 ++ (chunk14 ++ (chunk15 ++ (chunk16 ++ (chunk17 ++ (chunk18 ++ (chunk19 ++ (chunk20 ++ (chunk21 ++ (chunk22 ++ (chunk23 ++ (chunk24 ++ (chunk25 ++ (chunk26 ++ (chunk27 ++ (chunk28 ++ (chunk29 ++ (chunk30 ++ (chunk31 ++ (chunk32 ++ (chunk33 ++ (chunk34))))))))))))))))))))))))))))))))))

/-- The hypothesis `hrun` of `packs_26_iff_of_runs` for `ex := all`. -/
theorem run : ExternalRun masterBoard all :=
  List.forall_mem_append.2 ⟨chunk0_run,
  List.forall_mem_append.2 ⟨chunk1_run,
  List.forall_mem_append.2 ⟨chunk2_run,
  List.forall_mem_append.2 ⟨chunk3_run,
  List.forall_mem_append.2 ⟨chunk4_run,
  List.forall_mem_append.2 ⟨chunk5_run,
  List.forall_mem_append.2 ⟨chunk6_run,
  List.forall_mem_append.2 ⟨chunk7_run,
  List.forall_mem_append.2 ⟨chunk8_run,
  List.forall_mem_append.2 ⟨chunk9_run,
  List.forall_mem_append.2 ⟨chunk10_run,
  List.forall_mem_append.2 ⟨chunk11_run,
  List.forall_mem_append.2 ⟨chunk12_run,
  List.forall_mem_append.2 ⟨chunk13_run,
  List.forall_mem_append.2 ⟨chunk14_run,
  List.forall_mem_append.2 ⟨chunk15_run,
  List.forall_mem_append.2 ⟨chunk16_run,
  List.forall_mem_append.2 ⟨chunk17_run,
  List.forall_mem_append.2 ⟨chunk18_run,
  List.forall_mem_append.2 ⟨chunk19_run,
  List.forall_mem_append.2 ⟨chunk20_run,
  List.forall_mem_append.2 ⟨chunk21_run,
  List.forall_mem_append.2 ⟨chunk22_run,
  List.forall_mem_append.2 ⟨chunk23_run,
  List.forall_mem_append.2 ⟨chunk24_run,
  List.forall_mem_append.2 ⟨chunk25_run,
  List.forall_mem_append.2 ⟨chunk26_run,
  List.forall_mem_append.2 ⟨chunk27_run,
  List.forall_mem_append.2 ⟨chunk28_run,
  List.forall_mem_append.2 ⟨chunk29_run,
  List.forall_mem_append.2 ⟨chunk30_run,
  List.forall_mem_append.2 ⟨chunk31_run,
  List.forall_mem_append.2 ⟨chunk32_run,
  List.forall_mem_append.2 ⟨chunk33_run,
  chunk34_run⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩⟩

theorem excluded : ∀ q ∈ all, ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ :=
  master_excluded_of_facts run

end Sq26.Facts.L0ex
