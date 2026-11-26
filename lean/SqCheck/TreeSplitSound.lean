import SqCheck.TreeSplit
import SqCheck.TreeShareSound

/-!
Soundness of the check of a statement tree in pieces (agent L5).  Core Lean only.

`treeSplit_imp`: if every piece of a tree `sk` passes `pieceCheckFast` (file
`SqCheck/TreeSplit.lean`) with the first cuts `tc0.steps` and the statement `sel`, then the tree
with the header and the restriction lines of `tc0` and the steps `tc0.steps ++ sk.steps` passes
`treeCheckFast` with `sel`.  The proof goes through the shared walk of one tree
(`treesCheckFast_imp`); it uses that more fuel does not change an accepted walk (`runTF_mono`) and
that an accepted walk of a subtree is not changed by steps that follow it (`runTF_app`).
-/

namespace Sq26.Tree

open SqCheck

/-- More fuel does not change an accepted walk. -/
theorem runTF_mono (env : FEnv) (lf : State → Bool) :
    ∀ (f : Nat) (st : FState) (steps : List TStep) (u : List Nat) (r : List TStep × List Nat),
      runTF env lf f st steps u = .ok r → ∀ k, runTF env lf (f + k) st steps u = .ok r
  | 0, st, steps, u, r, h, k => by simp [runTF] at h
  | f + 1, st, [], u, r, h, k => by simp [runTF] at h
  | f + 1, st, .cut i a A B C rr :: rest, u, r, h, k => by
    have e : f + 1 + k = (f + k) + 1 := by omega
    rw [e]
    simp only [runTF] at h ⊢
    split at h
    · cases h
    · rename_i su hsu
      exact runTF_mono env lf f su.1 rest su.2 r h k
  | f + 1, st, .leaf i :: rest, u, r, h, k => by
    have e : f + 1 + k = (f + k) + 1 := by omega
    rw [e]
    simp only [runTF] at h ⊢
    exact h
  | f + 1, st, .hleaf :: rest, u, r, h, k => by
    have e : f + 1 + k = (f + k) + 1 := by omega
    rw [e]
    simp only [runTF] at h ⊢
    exact h
  | f + 1, st, .split i kind v :: rest, u, r, h, k => by
    have e : f + 1 + k = (f + k) + 1 := by omega
    rw [e]
    simp only [runTF] at h ⊢
    split at h
    · cases h
    · rename_i j hj
      split at h
      · cases h
      · rename_i hk
        simp only [hk]
        split at h
        · cases h
        · rename_i ru hru
          rw [runTF_mono env lf f _ rest u ru hru k]
          exact runTF_mono env lf f _ ru.1 ru.2 r h k

/-- An accepted walk of a subtree is the same walk when further steps `b` follow; they are left
over. -/
theorem runTF_app (env : FEnv) (lf : State → Bool) (b : List TStep) :
    ∀ (f : Nat) (st : FState) (a : List TStep) (u : List Nat) (r : List TStep × List Nat),
      runTF env lf f st a u = .ok r → runTF env lf f st (a ++ b) u = .ok (r.1 ++ b, r.2)
  | 0, st, a, u, r, h => by simp [runTF] at h
  | f + 1, st, [], u, r, h => by simp [runTF] at h
  | f + 1, st, .cut i a A B C rr :: rest, u, r, h => by
    rw [List.cons_append]
    simp only [runTF] at h ⊢
    split at h
    · cases h
    · rename_i su hsu
      exact runTF_app env lf b f su.1 rest su.2 r h
  | f + 1, st, .leaf i :: rest, u, r, h => by
    rw [List.cons_append]
    simp only [runTF] at h ⊢
    split at h
    · cases h
    · rename_i j hj
      split at h
      · rename_i hc
        cases h
        simp only [hc, ↓reduceIte]
      · cases h
  | f + 1, st, .hleaf :: rest, u, r, h => by
    rw [List.cons_append]
    simp only [runTF] at h ⊢
    split at h
    · rename_i hc
      cases h
      simp only [hc, ↓reduceIte]
    · cases h
  | f + 1, st, .split i kind v :: rest, u, r, h => by
    rw [List.cons_append]
    simp only [runTF] at h ⊢
    split at h
    · cases h
    · rename_i j hj
      split at h
      · cases h
      · rename_i hk
        simp only [hk]
        split at h
        · cases h
        · rename_i ru hru
          rw [runTF_app env lf b f _ rest u ru hru]
          exact runTF_app env lf b f _ ru.1 ru.2 r h

/-- One step of the walk at a split step that the walk accepts. -/
theorem runTF_split (env : FEnv) (lf : State → Bool) (f : Nat) (st : FState) (i kind v : Int)
    (j : Nat) (rest : List TStep) (u : List Nat) (hj : idx? i env.ctx.tiles.size = some j)
    (hk : ¬ (!(kind == 0 || kind == 1 || kind == 2)) = true) :
    runTF env lf (f + 1) st (TStep.split i kind v :: rest) u =
      match runTF env lf f (st.modify j (splitTile env kind v 0)) rest u with
      | .error e => .error e
      | .ok ru => runTF env lf f (st.modify j (splitTile env kind v 1)) ru.1 ru.2 := by
  simp only [runTF, hj]
  simp only [hk]
  cases runTF env lf f (st.modify j (splitTile env kind v 0)) rest u <;> rfl

/-- A tree has a piece. -/
theorem Skel.exists_piece : ∀ sk : Skel, ∃ p, p ∈ sk.pieces
  | .piece sub => ⟨([], sub), by simp [Skel.pieces]⟩
  | .node cuts i kind v l r => by
    obtain ⟨p, hp⟩ := Skel.exists_piece l
    refine ⟨(Seg.mk cuts i kind v 0 :: p.1, p.2), ?_⟩
    simp only [Skel.pieces, List.mem_append, List.mem_map]
    exact Or.inl ⟨p, hp, rfl⟩

/-- If every piece of a tree is accepted from the state `st`, the walk accepts the tree from
`st`, consumes it exactly and leaves the USED list as it is. -/
theorem skel_walk (env : FEnv) (lf : State → Bool) (u : List Nat) :
    ∀ (sk : Skel) (st : FState),
      (∀ p ∈ sk.pieces, pieceOK env lf u st p = true) →
      runTF env lf (sk.steps.length + 1) st sk.steps u = .ok ([], u)
  | .piece sub, st, h => by
    have h1 := h ([], sub) (by simp [Skel.pieces])
    simp only [pieceOK, descend, subOK] at h1
    simp only [Skel.steps]
    split at h1
    · rename_i res hres
      rw [hres]
      rw [Bool.and_eq_true] at h1
      have e1 : res.1 = [] := List.isEmpty_iff.1 h1.1
      have e2 : res.2 = u := eq_of_beq h1.2
      rw [← e1, ← e2]
    · cases h1
  | .node cuts i kind v l r, st, h => by
    have memL : ∀ q ∈ l.pieces, (Seg.mk cuts i kind v 0 :: q.1, q.2) ∈ (Skel.node cuts i kind v l r).pieces := by
      intro q hq
      simp only [Skel.pieces, List.mem_append, List.mem_map]
      exact Or.inl ⟨q, hq, rfl⟩
    have memR : ∀ q ∈ r.pieces, (Seg.mk cuts i kind v 1 :: q.1, q.2) ∈ (Skel.node cuts i kind v l r).pieces := by
      intro q hq
      simp only [Skel.pieces, List.mem_append, List.mem_map]
      exact Or.inr ⟨q, hq, rfl⟩
    obtain ⟨p, hp⟩ := Skel.exists_piece l
    have hp' := h _ (memL p hp)
    simp only [pieceOK, descend] at hp'
    split at hp'
    · cases hp'
    · rename_i s0 hs0
      split at hs0
      · cases hs0
      · rename_i su hsu
        split at hs0
        · cases hs0
        · rename_i hu
          split at hs0
          · cases hs0
          · rename_i j hj
            split at hs0
            · cases hs0
            · rename_i hk
              have eu : su.2 = u := by
                have : (su.2 == u) = true := by simpa using hu
                exact eq_of_beq this
              have hl : ∀ q ∈ l.pieces,
                  pieceOK env lf u (su.1.modify j (splitTile env kind v 0)) q = true := by
                intro q hq
                have hq' := h _ (memL q hq)
                simp only [pieceOK, descend, hsu, hu, hj, hk] at hq'
                simpa [pieceOK] using hq'
              have hr : ∀ q ∈ r.pieces,
                  pieceOK env lf u (su.1.modify j (splitTile env kind v 1)) q = true := by
                intro q hq
                have hq' := h _ (memR q hq)
                simp only [pieceOK, descend, hsu, hu, hj, hk] at hq'
                simpa [pieceOK] using hq'
              have wl := skel_walk env lf u l _ hl
              have wr := skel_walk env lf u r _ hr
              have wl' := runTF_app env lf r.steps _ _ _ _ _
                (runTF_mono env lf _ _ _ _ _ wl r.steps.length)
              have wr' := runTF_mono env lf _ _ _ _ _ wr l.steps.length
              have hlen : (cuts ++ (TStep.split i kind v :: (l.steps ++ r.steps))).length + 1
                  = cuts.length + ((l.steps.length + 1 + r.steps.length) + 1) := by
                simp only [List.length_append, List.length_cons]
                omega
              have hfr : r.steps.length + 1 + l.steps.length
                  = l.steps.length + 1 + r.steps.length := by omega
              rw [hfr] at wr'
              simp only [List.nil_append] at wl'
              simp only [Skel.steps]
              rw [hlen, runTF_append env lf cuts st u su hsu, eu,
                runTF_split env lf _ _ i kind v j _ u hj hk, wl']
              exact wr'

/-- The shared walk of the one tree `sk` is accepted if every piece of `sk` passes its check. -/
theorem treeSplit_shared {tc0 : TCert} {sel : Sel} {sk : Skel}
    (h : ∀ p ∈ sk.pieces, pieceCheckFast tc0 sel p = true) :
    treesCheckFast tc0 [(sk.steps, sel)] = true := by
  obtain ⟨p0, hp0⟩ := Skel.exists_piece sk
  have h0 := h p0 hp0
  unfold pieceCheckFast at h0
  split at h0
  · cases h0
  · rename_i ctx hctx
    split at h0
    · cases h0
    · rename_i env henv
      split at h0
      · cases h0
      · rename_i st0 hst0
        split at h0
        · cases h0
        · rename_i hpos
          split at h0
          · cases h0
          · rename_i su hsu
            have hall : ∀ p ∈ sk.pieces,
                pieceOK env (leafOk ctx.geo ctx.tiles.size sel) su.2 su.1 p = true := by
              intro p hp
              have hp' := h p hp
              unfold pieceCheckFast at hp'
              simp only [hctx, henv, hst0, hpos, hsu] at hp'
              exact hp'
            have hw := skel_walk env (leafOk ctx.geo ctx.tiles.size sel) su.2 sk su.1 hall
            unfold treesCheckFast
            simp only [hctx, henv, hst0, hpos, hsu, List.all_cons, List.all_nil, Bool.and_true,
              restOK, hw]
            rfl

/-- **A statement tree checked in pieces.**  If every piece of the tree `sk` passes
`pieceCheckFast` with the first cuts `tc0.steps` and the statement `sel`, then the tree with the
header and the restriction lines of `tc0` and the steps `tc0.steps ++ sk.steps` passes
`treeCheckFast` with `sel`. -/
theorem treeSplit_imp {tc0 : TCert} {sel : Sel} {sk : Skel}
    (h : ∀ p ∈ sk.pieces, pieceCheckFast tc0 sel p = true) :
    treeCheckFast ⟨tc0.cert, tc0.rhalf, tc0.rbins, tc0.steps ++ sk.steps⟩ sel = true :=
  treesCheckFast_imp (treeSplit_shared h) (sk.steps, sel) (by simp)

end Sq26.Tree

#print axioms Sq26.Tree.treeSplit_imp
