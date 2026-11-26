import Sq26Lean.Class.SideGE
import Sq26Lean.Class.Excl
import Sq26Lean.Class.CoverSig

/-!
Soundness of the checker for a class closed by lemma trees (agent L1, helper 17).

If the shape tests and the trees of a class pass, every family of the class has side at least
`U` (`SideGE`).  For a family with angles in `[0, π/2)` the proof takes the tile poses of the
family (`tileFam_of_classFamily`), a bin for the angle of every tile (`GeoOK.cover`) and the
sides of the half-planes; the cover test gives an exclusion tree, which is impossible
(`exclCheck_sound_tileFam`), or a pattern with one admitting tree for each of the eight
statements, whose statements hold for the family (`treeCheck_sound_tileFam`), and then
`FamEight.side_ge` applies.
-/

namespace Sq26.Tree

open SqCheck CoreLemma

/-! ### Auxiliary lemmas -/

private theorem ct_distinct_nodup : ∀ l : List ℕ, distinctNats l = true → l.Nodup
  | [], _ => List.nodup_nil
  | a :: l, h => by
    simp only [distinctNats, Bool.and_eq_true, Bool.not_eq_true', List.contains_eq_mem,
      decide_eq_false_iff_not] at h
    exact List.nodup_cons.2 ⟨h.1, ct_distinct_nodup l h.2⟩

private theorem ct_roleIdx_lt (j : Role) : roleIdx j < 15 := by
  rcases j with k | k | k | _ | _ | _ <;> (try cases k) <;> decide

private theorem ct_roleIdx_inj : Function.Injective roleIdx := by
  intro j j' h
  rcases j with k | k | k | _ | _ | _ <;> rcases j' with k' | k' | k' | _ | _ | _ <;>
    (try cases k) <;> (try cases k') <;>
    first
      | rfl
      | exact absurd h (by decide)

/-- The tile numbers of the roles of a well formed pattern are pairwise distinct and below `n`. -/
private theorem ct_tile_spec {n : ℕ} {p : PatPiece} (h : patWellFormed n p = true) :
    Function.Injective p.tile ∧ ∀ j, p.tile j < n := by
  simp only [patWellFormed, Bool.and_eq_true, beq_iff_eq, List.all_eq_true,
    decide_eq_true_eq] at h
  obtain ⟨⟨hlen, hd⟩, hlt⟩ := h
  have hnd := ct_distinct_nodup _ hd
  have hget : ∀ j, ∃ hj : roleIdx j < p.roleTiles.length,
      p.tile j = p.roleTiles[roleIdx j] := by
    intro j
    have hj : roleIdx j < p.roleTiles.length := by rw [hlen]; exact ct_roleIdx_lt j
    exact ⟨hj, by unfold PatPiece.tile; exact List.getD_eq_getElem _ _ hj⟩
  constructor
  · intro j j' h
    obtain ⟨hj, ej⟩ := hget j
    obtain ⟨hj', ej'⟩ := hget j'
    rw [ej, ej'] at h
    exact ct_roleIdx_inj ((List.Nodup.getElem_inj_iff hnd).mp h)
  · intro j
    obtain ⟨hj, ej⟩ := hget j
    rw [ej]
    exact hlt _ (List.getElem_mem hj)

private theorem ct_fin30_inj {a b : ℕ} (ha : a < 30) (hb : b < 30) (h : fin30 a = fin30 b) :
    a = b := by
  have hv := congrArg Fin.val h
  simp only [fin30] at hv
  rwa [Nat.mod_eq_of_lt ha, Nat.mod_eq_of_lt hb] at hv

/-- One admitting tree of an accepted list of trees gives the statement of the list. -/
private theorem ct_stmt_of_items {D : ClassTrees} {ctx : Ctx} (hctx : mkCtx D.cert = .ok ctx)
    (F : TileFam ⟨ctx, mkPairTab ctx.geo.inner⟩ D.cert.L.toR) {a : ℕ → ℕ}
    (ha : ∀ i, i < ctx.tiles.size → a i < ctx.geo.K ∧
      InBin (ctx.geo.U.getD (a i) (1, 0)) (ctx.geo.U.getD (a i + 1) (1, 0))
        (ctx.geo.R.getD (a i) 1) (ctx.geo.R.getD (a i + 1) 1)
        (Real.cos (F.pθ i)) (Real.sin (F.pθ i)))
    {sel : ℚ → Sel} {items : List TreeItem}
    (hin : ∀ t ∈ items, rbinsInTiles D.rtiles t.rbins = true)
    (hok : itemsOK D.cert sel items = true)
    (hadm : items.any (itemAdmit D.atoms (famBits ctx.tiles.size F.pc D.atoms)
      (D.rtiles.map fun i => (i, a i))) = true) :
    ∃ mu, (sel mu).Stmt (fun j => F.pc ((sel mu).roleTile j))
      (fun j => F.pθ ((sel mu).roleTile j)) := by
  obtain ⟨t, ht, hadm'⟩ := List.any_eq_true.mp hadm
  obtain ⟨hbins, hhalf⟩ := itemAdmit_sound (geo := ctx.geo) (hin t ht) hadm' ha
  have hacc : treeCheck (t.tc D.cert) (sel t.mu) = true := List.all_eq_true.mp hok t ht
  exact ⟨t.mu, treeCheck_sound_tileFam (tc := t.tc D.cert) hctx hacc F hbins hhalf⟩

/-- The statement of a tree of group 1 in the form of `FamEight`. -/
private theorem ct_conv1 {p : PatPiece} {east north : Bool} {mu : ℚ} {pc : ℕ → ℝ × ℝ}
    {pθ : ℕ → ℝ}
    (h : (p.sel east north 1 mu).Stmt (fun j => pc ((p.sel east north 1 mu).roleTile j))
      (fun j => pθ ((p.sel east north 1 mu).roleTile j))) :
    LeafStmt1 ⟨p.sw, p.fx, p.fy⟩ (cornerOf east north) (fun j => pc (p.tile j))
      (fun j => pθ (p.tile j)) := by
  unfold Sel.Stmt at h
  rw [ite_eq_left (show (p.sel east north 1 mu).group = 1 from rfl)] at h
  unfold LeafStmt1 at h ⊢
  cases east <;> cases north <;> exact h

/-- The statement of a tree of group 2 at a west corner in the form of `FamEight`. -/
private theorem ct_conv2W {p : PatPiece} {north : Bool} {mu : ℚ} {pc : ℕ → ℝ × ℝ}
    {pθ : ℕ → ℝ}
    (h : (p.sel false north 2 mu).Stmt (fun j => pc ((p.sel false north 2 mu).roleTile j))
      (fun j => pθ ((p.sel false north 2 mu).roleTile j))) :
    LeafStmt2W ⟨p.sw, p.fx, p.fy⟩ (cornerOf false north) (fun j => pc (p.tile j))
      (fun j => pθ (p.tile j)) := by
  unfold Sel.Stmt at h
  rw [ite_eq_right (show ¬ (p.sel false north 2 mu).group = 1 from by simp [PatPiece.sel]),
    ite_eq_right (show ¬ (p.sel false north 2 mu).east = true from by simp [PatPiece.sel])] at h
  unfold LeafStmt2W at h ⊢
  cases north <;> exact h

/-- The statement of a tree of group 2 at an east corner in the form of `FamEight`. -/
private theorem ct_conv2E {p : PatPiece} {north : Bool} {mu : ℚ} {pc : ℕ → ℝ × ℝ}
    {pθ : ℕ → ℝ}
    (h : (p.sel true north 2 mu).Stmt (fun j => pc ((p.sel true north 2 mu).roleTile j))
      (fun j => pθ ((p.sel true north 2 mu).roleTile j))) :
    LeafStmt2E ⟨p.sw, p.fx, p.fy⟩ (cornerOf true north) (cond north Role.CNE Role.CSE)
      (fun j => pc (p.tile j)) (fun j => pθ (p.tile j)) := by
  unfold Sel.Stmt at h
  rw [ite_eq_right (show ¬ (p.sel true north 2 mu).group = 1 from by simp [PatPiece.sel]),
    ite_eq_left (show (p.sel true north 2 mu).east = true from rfl)] at h
  unfold LeafStmt2E at h ⊢
  cases north <;> exact h

/-! ### The class theorem -/

/-- The class theorem from the two parts of the test: the shape tests and the trees. -/
theorem sideGE_of_trees {b : Board} (hb : b.marks.length = 30) {q : Quad} {D : ClassTrees}
    (hshape : classShapeOK b q D = true) (hrun : classRunOK D = true) :
    SideGE b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ := by
  unfold classShapeOK at hshape
  rw [Bool.and_eq_true] at hshape
  obtain ⟨hhead, hrest⟩ := hshape
  unfold classRunOK at hrun
  rw [Bool.and_eq_true] at hrun
  obtain ⟨hrunp, hrune⟩ := hrun
  cases hctx : mkCtx D.cert with
  | error e => simp [hctx] at hrest
  | ok ctx =>
  rw [hctx] at hrest
  dsimp only at hrest
  rw [Bool.and_eq_true, Bool.and_eq_true] at hrest
  obtain ⟨⟨hpats, hexin⟩, hcov⟩ := hrest
  have hc := mkCtx_ok hctx
  have hgeo : GeoOK ctx.geo := mkGeo_ok hc.geo
  obtain ⟨hL, hρ, hmk, hA⟩ := header_hyps hb hhead
  have h30 : D.cert.marks.length = 30 := by
    have hh := hhead
    simp only [headerOK, Bool.and_eq_true] at hh
    exact (marksSame_get _ _ hh.2.2.1).1.trans hb
  intro c θ hF s t hcont
  have hF' : ClassFamily D.cert.L.toR (boardMarks b) D.cert.rho.toR (quadSet q)ᶜ c
      (fun i => redAngle (θ i)) := by
    rw [hL, hρ]
    exact hF.redAngle
  obtain ⟨F, hpc, hpθ⟩ :=
    tileFam_of_classFamily hctx (boardMarks b) (quadSet q)ᶜ fin30 hmk hA hF'
  -- a bin for the angle of every tile
  have hbin : ∀ i, ∃ a, a < ctx.geo.K ∧
      InBin (ctx.geo.U.getD a (1, 0)) (ctx.geo.U.getD (a + 1) (1, 0)) (ctx.geo.R.getD a 1)
        (ctx.geo.R.getD (a + 1) 1) (Real.cos (F.pθ i)) (Real.sin (F.pθ i)) := by
    intro i
    have h0 : 0 ≤ F.pθ i := by rw [hpθ]; exact redAngle_nonneg _
    have h1 : F.pθ i < Real.pi / 2 := by rw [hpθ]; exact redAngle_lt _
    refine hgeo.cover _ _ (Real.cos_nonneg_of_mem_Icc ⟨by linarith, h1.le⟩)
      (Real.sin_nonneg_of_nonneg_of_le_pi h0 (by linarith [Real.pi_pos])) ?_
    have h2 := Real.cos_sq_add_sin_sq (F.pθ i)
    nlinarith [h2]
  choose a ha hInBin using hbin
  have haI : ∀ i, i < ctx.tiles.size → a i < ctx.geo.K ∧
      InBin (ctx.geo.U.getD (a i) (1, 0)) (ctx.geo.U.getD (a i + 1) (1, 0))
        (ctx.geo.R.getD (a i) 1) (ctx.geo.R.getD (a i + 1) 1)
        (Real.cos (F.pθ i)) (Real.sin (F.pθ i)) := fun i _ => ⟨ha i, hInBin i⟩
  -- the signature of the family is admitted
  have hsig := coverSigOK_spec hcov a ha ctx.tiles.size F.pc
  unfold sigOK at hsig
  rw [Bool.or_eq_true] at hsig
  rcases hsig with hex | hpat
  · -- an exclusion tree admits the signature: impossible
    obtain ⟨t', ht, hadm⟩ := List.any_eq_true.mp hex
    obtain ⟨hbins, hhalf⟩ := itemAdmit_sound (geo := ctx.geo)
      (List.all_eq_true.mp hexin t' ht) hadm haI
    exact (exclCheck_sound_tileFam (tc := t'.tc D.cert) hctx
      (List.all_eq_true.mp hrune t' ht) F hbins hhalf).elim
  · -- a pattern admits the signature
    obtain ⟨p, hp, hadm⟩ := List.any_eq_true.mp hpat
    have hpp := List.all_eq_true.mp hpats p hp
    rw [Bool.and_eq_true] at hpp
    obtain ⟨hwf, hin⟩ := hpp
    obtain ⟨htinj, htlt⟩ := ct_tile_spec hwf
    have hinall : ∀ t ∈ p.sw1 ++ p.sw2 ++ p.se1 ++ p.se2 ++ p.nw1 ++ p.nw2 ++ p.ne1 ++ p.ne2,
        rbinsInTiles D.rtiles t.rbins = true := List.all_eq_true.mp hin
    have htrees := List.all_eq_true.mp hrunp p hp
    simp only [pieceTreesOK, Bool.and_eq_true] at htrees
    obtain ⟨⟨⟨⟨⟨⟨⟨t1, t2⟩, t3⟩, t4⟩, t5⟩, t6⟩, t7⟩, t8⟩ := htrees
    simp only [pieceAdmit, Bool.and_eq_true] at hadm
    obtain ⟨⟨⟨⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩, a6⟩, a7⟩, a8⟩ := hadm
    obtain ⟨m1, s1⟩ := ct_stmt_of_items hctx F haI
      (fun t ht => hinall t (by simp [ht])) t1 a1
    obtain ⟨m2, s2⟩ := ct_stmt_of_items hctx F haI
      (fun t ht => hinall t (by simp [ht])) t2 a2
    obtain ⟨m3, s3⟩ := ct_stmt_of_items hctx F haI
      (fun t ht => hinall t (by simp [ht])) t3 a3
    obtain ⟨m4, s4⟩ := ct_stmt_of_items hctx F haI
      (fun t ht => hinall t (by simp [ht])) t4 a4
    obtain ⟨m5, s5⟩ := ct_stmt_of_items hctx F haI
      (fun t ht => hinall t (by simp [ht])) t5 a5
    obtain ⟨m6, s6⟩ := ct_stmt_of_items hctx F haI
      (fun t ht => hinall t (by simp [ht])) t6 a6
    obtain ⟨m7, s7⟩ := ct_stmt_of_items hctx F haI
      (fun t ht => hinall t (by simp [ht])) t7 a7
    obtain ⟨m8, s8⟩ := ct_stmt_of_items hctx F haI
      (fun t ht => hinall t (by simp [ht])) t8 a8
    have c1 := ct_conv1 (pc := F.pc) (pθ := F.pθ) s1
    have c2 := ct_conv2W (pc := F.pc) (pθ := F.pθ) s2
    have c3 := ct_conv1 (pc := F.pc) (pθ := F.pθ) s3
    have c4 := ct_conv2E (pc := F.pc) (pθ := F.pθ) s4
    have c5 := ct_conv1 (pc := F.pc) (pθ := F.pθ) s5
    have c6 := ct_conv2W (pc := F.pc) (pθ := F.pθ) s6
    have c7 := ct_conv1 (pc := F.pc) (pθ := F.pθ) s7
    have c8 := ct_conv2E (pc := F.pc) (pθ := F.pθ) s8
    rw [hpc, hpθ] at c1 c2 c3 c4 c5 c6 c7 c8
    have hE : FamEight (quadSet q)ᶜ c (fun i => redAngle (θ i)) ⟨p.sw, p.fx, p.fy⟩
        (fun j => fin30 (ctx.tiles.getD (p.tile j) 0)) := by
      refine ⟨?_, ?_, c1, c2, c3, c4, c5, c6, c7, c8⟩
      · intro j j' h
        have hj := hc.tile_lt _ (htlt j)
        have hj' := hc.tile_lt _ (htlt j')
        rw [h30] at hj hj'
        have e := ct_fin30_inj hj hj' h
        by_contra hne
        exact hc.tile_inj _ (htlt j) _ (htlt j') (fun h' => hne (htinj h')) e
      · intro j
        exact hA _ (hc.tile_lt _ (htlt j)) (hc.tile_assigned _ (htlt j))
    refine FamEight.side_ge (t := t) hF' hE (fun i hi => ?_)
    show unitSquare (c i) (redAngle (θ i)) ⊆ boardAt t s
    rw [unitSquare_redAngle]
    exact hcont i hi

/-- **Soundness of the checker for a class closed by lemma trees.** -/
theorem classTreesOK_sound {b : Board} (hb : b.marks.length = 30) {q : Quad} {D : ClassTrees}
    (h : classTreesOK b q D = true) :
    SideGE b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ := by
  unfold classTreesOK at h
  rw [Bool.and_eq_true] at h
  exact sideGE_of_trees hb h.1 h.2

end Sq26.Tree
