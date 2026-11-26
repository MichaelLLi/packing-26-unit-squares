/-
SqCheck.ClassFacts -- from facts on trees to the fact of a class (agent L1).  Core Lean only.

A class closed by lemma trees needs these facts, each a Boolean computation (`native_decide`):

* for every group of statement trees with a common header, common restriction lines and common
  first cuts: `treesCheckFast tc0 items = true` (shared walk of agent L5, `SqCheck/TreeShare.lean`),
  which gives `treeCheckFast` for every tree of the group (`treesCheckFast_imp`);
  or for a single tree `treeCheckFast tc sel = true`;
* for every exclusion tree: `exclCheckFast tc = true`;
* for the class: `classShapeOK2 b q D = true` (headers, role marks, cover test; walks no tree).

The lemmas below assemble them into `classTreesFastOK b q D = true`, the hypothesis of
`Sq26.Tree.classTreesFastOK_sound` (`Sq26Lean/Class2/Sound.lean`).
-/
import SqCheck.ClassTrees
import SqCheck.TreeShareSound

namespace Sq26.Tree

open SqCheck

/-- The tree number `i` of an accepted shared walk. -/
theorem treesCheckFast_get {tc0 : TCert} {items : List (List TStep × Sel)}
    (h : treesCheckFast tc0 items = true) (i : Nat) (hi : i < items.length) :
    treeCheckFast ⟨tc0.cert, tc0.rhalf, tc0.rbins, tc0.steps ++ (items[i]).1⟩ (items[i]).2
      = true :=
  treesCheckFast_imp h _ (List.getElem_mem hi)

theorem itemsFastOK_nil (p : PatTrees) (east north : Bool) (group : Nat) :
    itemsFastOK p east north group [] = true := rfl

theorem itemsFastOK_cons {p : PatTrees} {east north : Bool} {group : Nat} {t : TItem}
    {ts : List TItem} (h : treeCheckFast t.tc (p.sel t.tc.cert east north group t.mu) = true)
    (hs : itemsFastOK p east north group ts = true) :
    itemsFastOK p east north group (t :: ts) = true := by
  unfold itemsFastOK at hs ⊢
  rw [List.all_cons, Bool.and_eq_true]
  exact ⟨h, hs⟩

theorem patTreesFastOK_intro {p : PatTrees}
    (hsw1 : itemsFastOK p false false 1 p.sw1 = true)
    (hsw2 : itemsFastOK p false false 2 p.sw2 = true)
    (hse1 : itemsFastOK p true false 1 p.se1 = true)
    (hse2 : itemsFastOK p true false 2 p.se2 = true)
    (hnw1 : itemsFastOK p false true 1 p.nw1 = true)
    (hnw2 : itemsFastOK p false true 2 p.nw2 = true)
    (hne1 : itemsFastOK p true true 1 p.ne1 = true)
    (hne2 : itemsFastOK p true true 2 p.ne2 = true) : patTreesFastOK p = true := by
  unfold patTreesFastOK
  rw [hsw1, hsw2, hse1, hse2, hnw1, hnw2, hne1, hne2]
  rfl

theorem classRunFastOK_intro {D : ClassData} (hp : ∀ p ∈ D.pats, patTreesFastOK p = true)
    (he : ∀ t ∈ D.excl, exclCheckFast t = true) : classRunFastOK D = true := by
  unfold classRunFastOK
  rw [Bool.and_eq_true, List.all_eq_true, List.all_eq_true]
  exact ⟨hp, he⟩

theorem classTreesFastOK_intro {b : Board} {q : Nat × Nat × Nat × Nat} {D : ClassData}
    (hs : classShapeOK2 b q D = true) (hr : classRunFastOK D = true) :
    classTreesFastOK b q D = true := by
  unfold classTreesFastOK
  rw [hs, hr]
  rfl

end Sq26.Tree
