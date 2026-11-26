import Sq26Lean.Class.Final

/-!
From facts on single trees to the run hypothesis `ExternalTreeRun` (agent L1).

A class closed by lemma trees needs three kinds of facts.

* One fact per statement tree: `treeCheck (t.tc cert) (p.sel east north group t.mu) = true`.
* One fact per exclusion tree: `exclCheck (t.tc cert) = true`.
* One fact per class on the restriction lines only: `classShapeOK b q D = true`.

`itemsOK_nil`, `itemsOK_cons`, `pieceTreesOK_intro`, `classRunOK_intro` and `classTreesOK_intro`
assemble them into `classTreesOK b q D = true`, and `ExternalTreeRun.cons` adds the class to the
run hypothesis of `packs_26_iff_of_runs`.
-/

namespace Sq26.Tree

open SqCheck

theorem itemsOK_nil (cert : Cert) (sel : ℚ → Sel) : itemsOK cert sel [] = true := rfl

theorem itemsOK_cons {cert : Cert} {sel : ℚ → Sel} {t : TreeItem} {ts : List TreeItem}
    (h : treeCheck (t.tc cert) (sel t.mu) = true) (hs : itemsOK cert sel ts = true) :
    itemsOK cert sel (t :: ts) = true := by
  unfold itemsOK at hs ⊢
  rw [List.all_cons, Bool.and_eq_true]
  exact ⟨h, hs⟩

theorem pieceTreesOK_intro {cert : Cert} {p : PatPiece}
    (hsw1 : itemsOK cert (p.sel false false 1) p.sw1 = true)
    (hsw2 : itemsOK cert (p.sel false false 2) p.sw2 = true)
    (hse1 : itemsOK cert (p.sel true false 1) p.se1 = true)
    (hse2 : itemsOK cert (p.sel true false 2) p.se2 = true)
    (hnw1 : itemsOK cert (p.sel false true 1) p.nw1 = true)
    (hnw2 : itemsOK cert (p.sel false true 2) p.nw2 = true)
    (hne1 : itemsOK cert (p.sel true true 1) p.ne1 = true)
    (hne2 : itemsOK cert (p.sel true true 2) p.ne2 = true) :
    pieceTreesOK cert p = true := by
  unfold pieceTreesOK
  rw [hsw1, hsw2, hse1, hse2, hnw1, hnw2, hne1, hne2]
  rfl

theorem classRunOK_intro {D : ClassTrees} (hp : ∀ p ∈ D.pats, pieceTreesOK D.cert p = true)
    (he : ∀ t ∈ D.excl, exclCheck (t.tc D.cert) = true) : classRunOK D = true := by
  unfold classRunOK
  rw [Bool.and_eq_true, List.all_eq_true, List.all_eq_true]
  exact ⟨hp, he⟩

theorem classTreesOK_intro {b : Board} {q : Nat × Nat × Nat × Nat} {D : ClassTrees}
    (hs : classShapeOK b q D = true) (hr : classRunOK D = true) : classTreesOK b q D = true := by
  unfold classTreesOK
  rw [hs, hr]
  rfl

end Sq26.Tree

namespace Sq26

open SqCheck Sq26.Tree

theorem ExternalTreeRun.nil (b : Board) : ExternalTreeRun b [] :=
  fun _ h => absurd h List.not_mem_nil

theorem ExternalTreeRun.cons {b : Board} {q : Quad} {D : ClassTrees} {pc : List Quad}
    (h : classTreesOK b q D = true) (hs : ExternalTreeRun b pc) :
    ExternalTreeRun b (q :: pc) := by
  intro q' hq'
  rcases List.mem_cons.1 hq' with rfl | h'
  · exact ⟨D, h⟩
  · exact hs q' h'

theorem ExternalTreeRun.append {b : Board} {pc pc' : List Quad} (h : ExternalTreeRun b pc)
    (h' : ExternalTreeRun b pc') : ExternalTreeRun b (pc ++ pc') := by
  intro q hq
  rcases List.mem_append.1 hq with h1 | h1
  · exact h q h1
  · exact h' q h1

/-! ### The cover test on synthetic restriction lines

The three shapes of the test classes, with empty trees (the cover test reads the restriction lines
only). -/

private def demoCert : Cert := ⟨⟨0, 1⟩, ⟨0, 1⟩, [], [], [], [], []⟩

/-- A pattern in which every statement has the one tree `t`. -/
private def demoPat (t : TreeItem) : PatPiece :=
  ⟨true, false, false, [], [t], [t], [t], [t], [t], [t], [t], [t]⟩

/-- One pattern, eight whole trees, no restriction line (the shape of class (7,10,13,17)): one
signature, admitted. -/
example :
    coverSigOK 270 ⟨demoCert, [demoPat ⟨[], [], [], 0⟩], [], [], []⟩ = true := by decide +kernel

/-- Two patterns split by the bins of tile 3 (the shape of class (10,13,14,16)): bins 0 to 67 and
202 to 269 against bins 68 to 201; 270 signatures, all admitted. -/
example :
    coverSigOK 270 ⟨demoCert, [demoPat ⟨[], [(3, 0, 67), (3, 202, 269)], [], 0⟩,
      demoPat ⟨[], [(3, 68, 201)], [], 0⟩], [], [3], []⟩ = true := by decide +kernel

/-- The same with bin 201 left out: the test fails. -/
example :
    coverSigOK 270 ⟨demoCert, [demoPat ⟨[], [(3, 0, 67), (3, 202, 269)], [], 0⟩,
      demoPat ⟨[], [(3, 68, 200)], [], 0⟩], [], [3], []⟩ = false := by decide +kernel

/-- A half-plane of tile 5 and its opposite, one side closed by a pattern and the other by an
exclusion tree: two signatures, both admitted. -/
example :
    coverSigOK 270 ⟨demoCert, [demoPat ⟨[(5, 3, -2, 1024)], [], [], 0⟩],
      [⟨[(5, -3, 2, -1024)], [], [], 0⟩], [], [(5, 3, -2, 1024)]⟩ = true := by decide +kernel

end Sq26
