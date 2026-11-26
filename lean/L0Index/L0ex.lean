import L0Index.L0ex_0
import L0Index.L0ex_1
import L0Index.L0ex_2
import L0Index.L0ex_3
import L0Index.L0ex_4
import L0Index.L0ex_5
import L0Index.L0ex_6
import L0Index.L0ex_7
import L0Index.L0ex_8

/-! Index of the 900 L0 facts in 9 chunks (written by build_index.py). -/

namespace Sq26.Facts.L0ex

open SqCheck

def all : List Quad :=
  chunk0 ++ (chunk1 ++ (chunk2 ++ (chunk3 ++ (chunk4 ++ (chunk5 ++ (chunk6 ++ (chunk7 ++ (chunk8))))))))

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
  chunk8_run⟩⟩⟩⟩⟩⟩⟩⟩

theorem excluded : ∀ q ∈ all, ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ :=
  master_excluded_of_facts run

end Sq26.Facts.L0ex
