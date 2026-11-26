import Sq26Lean.Final

/-!
Plugging in facts about single classes (integration, agent L1).

A fact module, produced elsewhere, proves for one class `q` of a board `b`

  `SqCheck.classOKStr b q (include_str "<certificate file>") = true`

by `native_decide` (form (i) of `Rules/ClassRun.lean` of agent L3).  The lemmas below turn a list
of such facts into the hypothesis `ExternalRun b cls` of the final theorems: `ExternalRun.cons`
adds one fact, `ExternalRun.append` joins the lists of two modules, and `ExternalRun.of_eq`
replaces the list by an equal one (the equality of two concrete lists is a kernel computation).
The naming of the modules is described in `lean_shared/FinalInterface.md`, and the index modules
are written by `tools/gen_facts_index.py`.
-/

namespace Sq26

open SqCheck

theorem ExternalRun.nil (b : Board) : ExternalRun b [] := by
  intro q hq
  cases hq

/-- One class with a certificate object. -/
theorem ExternalRun.cons_cert {b : Board} {q : Quad} {cls : List Quad} {cert : Cert}
    (h : classOK b q cert = true) (ht : ExternalRun b cls) : ExternalRun b (q :: cls) := by
  intro q' hq'
  rcases List.mem_cons.mp hq' with rfl | h'
  · exact ⟨cert, h⟩
  · exact ht q' h'

/-- One class with the text of its certificate file. -/
theorem ExternalRun.cons {b : Board} {q : Quad} {cls : List Quad} {s : String}
    (h : classOKStr b q s = true) (ht : ExternalRun b cls) : ExternalRun b (q :: cls) := by
  obtain ⟨cert, hc⟩ := exists_cert_of_classOKStr h
  exact ExternalRun.cons_cert hc ht

theorem ExternalRun.append {b : Board} {l1 l2 : List Quad} (h1 : ExternalRun b l1)
    (h2 : ExternalRun b l2) : ExternalRun b (l1 ++ l2) := by
  intro q hq
  rcases List.mem_append.mp hq with h | h
  · exact h1 q h
  · exact h2 q h

theorem ExternalRun.of_eq {b : Board} {l l' : List Quad} (h : ExternalRun b l) (e : l' = l) :
    ExternalRun b l' := e ▸ h

theorem ExternalRun.of_subset {b : Board} {l l' : List Quad} (h : ExternalRun b l)
    (hsub : ∀ q ∈ l', q ∈ l) : ExternalRun b l' :=
  fun q hq => h q (hsub q hq)

end Sq26
