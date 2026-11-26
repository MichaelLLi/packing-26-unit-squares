import Sq26Lean.Class2.Admit
import Sq26Lean.Class2.Conv
import Sq26Lean.Checker.TreeFastSound
import Sq26Lean.Class.Sound

/-!
Soundness of the class checker with one header per tree (agent L1, helper 22).

If `classTreesOK2 b q D = true` (or `classTreesFastOK b q D = true`), every family of the class
`q` of the board `b` has side at least `U` in every container: `SideGE`.

Proof.  A family of the class, with its angles reduced to the first quadrant, has for every mark a
direction with non-negative coordinates and a centre.  By `coverOK2_spec` an assignment of cells
that contains its directions is admitted, together with the sides `famBits 30 pos atoms` of its
centres.  If an exclusion tree admits it, `viewAdmit_sound` gives the restriction lines of the
tree for the family seen through the header of that tree, and `exclCheck_sound_tileFam` gives a
contradiction.  Otherwise one pattern has, for each of the eight statements, an accepted tree that
admits it; `treeCheck_sound_tileFam` gives the statement of each tree, `conv1`, `conv2W`, `conv2E`
turn the eight statements into `FamEight`, and `FamEight.side_ge` applies.
-/

namespace Sq26.Tree

open SqCheck CoreLemma

/-! ### Auxiliary lemmas -/

private theorem c2_distinct_nodup : ∀ l : List ℕ, distinctNats l = true → l.Nodup
  | [], _ => List.nodup_nil
  | a :: l, h => by
    simp only [distinctNats, Bool.and_eq_true, Bool.not_eq_true', List.contains_eq_mem,
      decide_eq_false_iff_not] at h
    exact List.nodup_cons.2 ⟨h.1, c2_distinct_nodup l h.2⟩

private theorem c2_roleIdx_lt (j : Role) : roleIdx j < 15 := by
  rcases j with k | k | k | _ | _ | _ <;> (try cases k) <;> decide

private theorem c2_roleIdx_inj : Function.Injective roleIdx := by
  intro j j' h
  rcases j with k | k | k | _ | _ | _ <;> rcases j' with k' | k' | k' | _ | _ | _ <;>
    (try cases k) <;> (try cases k') <;>
    first
      | rfl
      | exact absurd h (by decide)

private theorem c2_fin30_inj {a b : ℕ} (ha : a < 30) (hb : b < 30) (h : fin30 a = fin30 b) :
    a = b := by
  have hv := congrArg Fin.val h
  simp only [fin30] at hv
  rwa [Nat.mod_eq_of_lt ha, Nat.mod_eq_of_lt hb] at hv

private theorem c2_items_imp {p : PatTrees} {east north : Bool} {group : Nat}
    {items : List TItem} (h : itemsFastOK p east north group items = true) :
    itemsOK2 p east north group items = true := by
  unfold itemsFastOK at h
  unfold itemsOK2
  exact List.all_eq_true.mpr fun t ht => treeCheckFast_imp (List.all_eq_true.mp h t ht)

theorem classRunFastOK_imp {D : ClassData} (h : classRunFastOK D = true) :
    classRunOK2 D = true := by
  unfold classRunFastOK at h
  unfold classRunOK2
  rw [Bool.and_eq_true] at h ⊢
  obtain ⟨hp, he⟩ := h
  refine ⟨List.all_eq_true.mpr fun p hpm => ?_,
    List.all_eq_true.mpr fun t ht => exclCheckFast_imp (List.all_eq_true.mp he t ht)⟩
  have h1 := List.all_eq_true.mp hp p hpm
  simp only [patTreesFastOK, Bool.and_eq_true] at h1
  obtain ⟨⟨⟨⟨⟨⟨⟨t1, t2⟩, t3⟩, t4⟩, t5⟩, t6⟩, t7⟩, t8⟩ := h1
  simp only [patTreesOK, Bool.and_eq_true]
  exact ⟨⟨⟨⟨⟨⟨⟨c2_items_imp t1, c2_items_imp t2⟩, c2_items_imp t3⟩, c2_items_imp t4⟩,
    c2_items_imp t5⟩, c2_items_imp t6⟩, c2_items_imp t7⟩, c2_items_imp t8⟩

/-- A tree with a good header that admits the signature of a family: the family seen through the
header of the tree is a family of tile poses that satisfies the restriction lines of the tree. -/
private theorem c2_tree {b : Board} (hb : b.marks.length = 30) {q : Quad}
    {c : Fin 30 → ℝ × ℝ} {θ' : Fin 30 → ℝ}
    (hF' : ClassFamily b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ c θ')
    (hθ' : ∀ i, 0 ≤ θ' i ∧ θ' i < Real.pi / 2)
    {atoms : List (Int × Int × Int × Int)} {asg : List (Nat × (Int × Int) × (Int × Int))}
    (hasg : ∀ e ∈ asg, CellHas e.2.1 e.2.2
      (Real.cos (θ' (fin30 e.1)), Real.sin (θ' (fin30 e.1))))
    {tc : TCert} (hhead : treeHeadOK b q tc = true)
    (hadm : viewAdmit atoms (famBits 30 (fun m => c (fin30 m)) atoms) asg (viewD tc) = true) :
    ∃ ctx : Ctx, ∃ _ : mkCtx tc.cert = .ok ctx,
      ∃ F : TileFam ⟨ctx, mkPairTab ctx.geo.inner⟩ tc.cert.L.toR,
      F.pc = (fun i => c (fin30 (ctx.tiles.getD i 0))) ∧
      F.pθ = (fun i => θ' (fin30 (ctx.tiles.getD i 0))) ∧
      BinsOK ctx.geo ctx.tiles.size tc.rbins F.pθ ∧
      HalfOK ctx.tiles.size tc.rhalf F.pc ∧
      ∀ i, i < ctx.tiles.size →
        ctx.tiles.getD i 0 < 30 ∧ fin30 (ctx.tiles.getD i 0) ∈ (quadSet q)ᶜ := by
  unfold treeHeadOK at hhead
  rw [Bool.and_eq_true] at hhead
  obtain ⟨hh, hm⟩ := hhead
  obtain ⟨ctx, hctx⟩ : ∃ ctx, mkCtx tc.cert = .ok ctx := by
    cases h : mkCtx tc.cert with
    | error e => simp [h] at hm
    | ok ctx => exact ⟨ctx, rfl⟩
  have hc := mkCtx_ok hctx
  obtain ⟨hL, hρ, hmk, hA⟩ := header_hyps hb hh
  have h30 : tc.cert.marks.length = 30 := by
    have hh' := hh
    simp only [headerOK, Bool.and_eq_true] at hh'
    exact (marksSame_get _ _ hh'.2.2.1).1.trans hb
  have hF'' : ClassFamily tc.cert.L.toR (boardMarks b) tc.cert.rho.toR (quadSet q)ᶜ c θ' := by
    rw [hL, hρ]
    exact hF'
  obtain ⟨F, hpc, hpθ⟩ :=
    tileFam_of_classFamily hctx (boardMarks b) (quadSet q)ᶜ fin30 hmk hA hF''
  have hlt : ∀ i, i < ctx.tiles.size → ctx.tiles.getD i 0 < 30 := by
    intro i hi
    have := hc.tile_lt i hi
    rwa [h30] at this
  have hdir : ∀ m : ℕ, 0 ≤ Real.cos (θ' (fin30 m)) ∧ 0 ≤ Real.sin (θ' (fin30 m)) ∧
      Real.cos (θ' (fin30 m)) * Real.cos (θ' (fin30 m)) +
        Real.sin (θ' (fin30 m)) * Real.sin (θ' (fin30 m)) = 1 := by
    intro m
    obtain ⟨h0, h1⟩ := hθ' (fin30 m)
    refine ⟨Real.cos_nonneg_of_mem_Icc ⟨by linarith, h1.le⟩,
      Real.sin_nonneg_of_nonneg_of_le_pi h0 (by linarith [Real.pi_pos]), ?_⟩
    have h2 := Real.cos_sq_add_sin_sq (θ' (fin30 m))
    nlinarith [h2]
  have hang : ∀ i, i < ctx.tiles.size → (Real.cos (F.pθ i), Real.sin (F.pθ i)) =
      (fun m : ℕ => (Real.cos (θ' (fin30 m)), Real.sin (θ' (fin30 m))))
        (ctx.tiles.getD i 0) := by
    intro i _
    rw [hpθ]
  have hpc' : ∀ i, i < ctx.tiles.size →
      F.pc i = (fun m : ℕ => c (fin30 m)) (ctx.tiles.getD i 0) := by
    intro i _
    rw [hpc]
  obtain ⟨hbins, hhalf⟩ := viewAdmit_sound hctx
    (dir := fun m : ℕ => (Real.cos (θ' (fin30 m)), Real.sin (θ' (fin30 m))))
    (pos := fun m : ℕ => c (fin30 m)) hdir hasg hadm hang hpc' hlt
  exact ⟨ctx, hctx, F, hpc, hpθ, hbins, hhalf,
    fun i hi => ⟨hlt i hi, hA _ (hc.tile_lt i hi) (hc.tile_assigned i hi)⟩⟩

/-- One admitting tree of an accepted list of trees of a pattern gives the statement of the list,
for tile poses that are the poses of the marks of the roles. -/
private theorem c2_item {b : Board} (hb : b.marks.length = 30) {q : Quad}
    {c : Fin 30 → ℝ × ℝ} {θ' : Fin 30 → ℝ}
    (hF' : ClassFamily b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ c θ')
    (hθ' : ∀ i, 0 ≤ θ' i ∧ θ' i < Real.pi / 2)
    {atoms : List (Int × Int × Int × Int)} {asg : List (Nat × (Int × Int) × (Int × Int))}
    (hasg : ∀ e ∈ asg, CellHas e.2.1 e.2.2
      (Real.cos (θ' (fin30 e.1)), Real.sin (θ' (fin30 e.1))))
    {p : PatTrees} {east north : Bool} {group : ℕ} {items : List TItem}
    (hhead : ∀ t ∈ items, treeHeadOK b q t.tc = true ∧ roleOK p.marks t.tc = true)
    (hok : itemsOK2 p east north group items = true)
    (hadm : (items.map fun t => viewD t.tc).any
      (viewAdmit atoms (famBits 30 (fun m => c (fin30 m)) atoms) asg) = true) :
    ∃ (cert : Cert) (mu : ℚ) (pc : ℕ → ℝ × ℝ) (pθ : ℕ → ℝ),
      (∀ m ∈ p.marks, pc (tileOf cert m) = c (fin30 m) ∧ pθ (tileOf cert m) = θ' (fin30 m) ∧
        m < 30 ∧ fin30 m ∈ (quadSet q)ᶜ) ∧
      (p.sel cert east north group mu).Stmt
        (fun j => pc ((p.sel cert east north group mu).roleTile j))
        (fun j => pθ ((p.sel cert east north group mu).roleTile j)) := by
  obtain ⟨v, hv, hadm'⟩ := List.any_eq_true.mp hadm
  obtain ⟨t, ht, rfl⟩ := List.mem_map.mp hv
  obtain ⟨hh, hrole⟩ := hhead t ht
  obtain ⟨ctx, hctx, F, hpc, hpθ, hbins, hhalf, hlast⟩ := c2_tree hb hF' hθ' hasg hh hadm'
  have hacc : treeCheck t.tc (p.sel t.tc.cert east north group t.mu) = true := by
    unfold itemsOK2 at hok
    exact List.all_eq_true.mp hok t ht
  have hs := treeCheck_sound_tileFam hctx hacc F hbins hhalf
  unfold roleOK at hrole
  rw [hctx] at hrole
  simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hrole
  refine ⟨t.tc.cert, t.mu, F.pc, F.pθ, fun m hm => ?_, hs⟩
  obtain ⟨h1, h2⟩ := hrole m hm
  obtain ⟨h3, h4⟩ := hlast _ h1
  rw [h2] at h3 h4
  have e1 : F.pc (tileOf t.tc.cert m) = c (fin30 (ctx.tiles.getD (tileOf t.tc.cert m) 0)) :=
    congrFun hpc _
  have e2 : F.pθ (tileOf t.tc.cert m) = θ' (fin30 (ctx.tiles.getD (tileOf t.tc.cert m) 0)) :=
    congrFun hpθ _
  rw [h2] at e1 e2
  exact ⟨e1, e2, h3, h4⟩

/-! ### The class theorem -/

/-- The class theorem for given lists of cells and half-planes. -/
theorem sideGE_of_trees2 {b : Board} (hb : b.marks.length = 30) {q : Quad} {D : ClassData}
    {cells : List (Nat × List (Int × Int))} {atoms : List (Int × Int × Int × Int)}
    (hshape : classShapeWith b q D cells atoms = true) (hrun : classRunOK2 D = true) :
    SideGE b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ := by
  unfold classShapeWith at hshape
  rw [Bool.and_eq_true, Bool.and_eq_true, Bool.and_eq_true] at hshape
  obtain ⟨⟨⟨hpats, hexh⟩, hcells⟩, hcov⟩ := hshape
  unfold classRunOK2 at hrun
  rw [Bool.and_eq_true] at hrun
  obtain ⟨hrunp, hrune⟩ := hrun
  intro c θ hF s t hcont
  have hF' : ClassFamily b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ c
      (fun i => redAngle (θ i)) := hF.redAngle
  have hθ' : ∀ i : Fin 30, 0 ≤ (fun i => redAngle (θ i)) i ∧
      (fun i => redAngle (θ i)) i < Real.pi / 2 :=
    fun i => ⟨redAngle_nonneg _, redAngle_lt _⟩
  have hdir0 : ∀ m : ℕ,
      0 ≤ ((fun m : ℕ => (Real.cos (redAngle (θ (fin30 m))),
        Real.sin (redAngle (θ (fin30 m))))) m).1 ∧
      0 ≤ ((fun m : ℕ => (Real.cos (redAngle (θ (fin30 m))),
        Real.sin (redAngle (θ (fin30 m))))) m).2 := by
    intro m
    have h0 := redAngle_nonneg (θ (fin30 m))
    have h1 := redAngle_lt (θ (fin30 m))
    exact ⟨Real.cos_nonneg_of_mem_Icc ⟨by linarith, h1.le⟩,
      Real.sin_nonneg_of_nonneg_of_le_pi h0 (by linarith [Real.pi_pos])⟩
  obtain ⟨asg, hasg, hsig⟩ := coverOK2_spec hcells hcov
    (fun m : ℕ => (Real.cos (redAngle (θ (fin30 m))), Real.sin (redAngle (θ (fin30 m)))))
    hdir0 (famBits 30 (fun m => c (fin30 m)) atoms) (famBits_length _ _ _)
  unfold sigOK2 at hsig
  rw [Bool.or_eq_true] at hsig
  rcases hsig with hex | hpat
  · -- an exclusion tree admits the signature: impossible
    obtain ⟨v, hv, hadm⟩ := List.any_eq_true.mp hex
    obtain ⟨tc, htc, rfl⟩ := List.mem_map.mp hv
    obtain ⟨ctx, hctx, F, -, -, hbins, hhalf, -⟩ :=
      c2_tree hb hF' hθ' hasg (List.all_eq_true.mp hexh tc htc) hadm
    exact (exclCheck_sound_tileFam hctx (List.all_eq_true.mp hrune tc htc) F hbins hhalf).elim
  · -- a pattern admits the signature
    obtain ⟨pv, hpv, hadm⟩ := List.any_eq_true.mp hpat
    obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hpv
    have hpp := List.all_eq_true.mp hpats p hp
    unfold patShapeOK at hpp
    rw [Bool.and_eq_true, Bool.and_eq_true, beq_iff_eq] at hpp
    obtain ⟨⟨hlen, hd⟩, hitems0⟩ := hpp
    have hitems : ∀ t ∈ p.items, treeHeadOK b q t.tc = true ∧ roleOK p.marks t.tc = true :=
      fun t ht => (Bool.and_eq_true _ _).mp (List.all_eq_true.mp hitems0 t ht)
    have hnd := c2_distinct_nodup _ hd
    have hget : ∀ j : Role, ∃ hj : roleIdx j < p.marks.length,
        p.mark (roleIdx j) = p.marks[roleIdx j] := by
      intro j
      have hj : roleIdx j < p.marks.length := by rw [hlen]; exact c2_roleIdx_lt j
      exact ⟨hj, by unfold PatTrees.mark; exact List.getD_eq_getElem _ _ hj⟩
    have hmem : ∀ j : Role, p.mark (roleIdx j) ∈ p.marks := by
      intro j
      obtain ⟨hj, ej⟩ := hget j
      rw [ej]
      exact List.getElem_mem hj
    have htrees := List.all_eq_true.mp hrunp p hp
    simp only [patTreesOK, Bool.and_eq_true] at htrees
    obtain ⟨⟨⟨⟨⟨⟨⟨t1, t2⟩, t3⟩, t4⟩, t5⟩, t6⟩, t7⟩, t8⟩ := htrees
    simp only [patAdmit, Bool.and_eq_true] at hadm
    obtain ⟨⟨⟨⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩, a6⟩, a7⟩, a8⟩ := hadm
    obtain ⟨cert1, m1, pc1, pθ1, hm1, s1⟩ := c2_item hb hF' hθ' hasg
      (fun t ht => hitems t (by simp [PatTrees.items, ht])) t1 a1
    obtain ⟨cert2, m2, pc2, pθ2, hm2, s2⟩ := c2_item hb hF' hθ' hasg
      (fun t ht => hitems t (by simp [PatTrees.items, ht])) t2 a2
    obtain ⟨cert3, m3, pc3, pθ3, hm3, s3⟩ := c2_item hb hF' hθ' hasg
      (fun t ht => hitems t (by simp [PatTrees.items, ht])) t3 a3
    obtain ⟨cert4, m4, pc4, pθ4, hm4, s4⟩ := c2_item hb hF' hθ' hasg
      (fun t ht => hitems t (by simp [PatTrees.items, ht])) t4 a4
    obtain ⟨cert5, m5, pc5, pθ5, hm5, s5⟩ := c2_item hb hF' hθ' hasg
      (fun t ht => hitems t (by simp [PatTrees.items, ht])) t5 a5
    obtain ⟨cert6, m6, pc6, pθ6, hm6, s6⟩ := c2_item hb hF' hθ' hasg
      (fun t ht => hitems t (by simp [PatTrees.items, ht])) t6 a6
    obtain ⟨cert7, m7, pc7, pθ7, hm7, s7⟩ := c2_item hb hF' hθ' hasg
      (fun t ht => hitems t (by simp [PatTrees.items, ht])) t7 a7
    obtain ⟨cert8, m8, pc8, pθ8, hm8, s8⟩ := c2_item hb hF' hθ' hasg
      (fun t ht => hitems t (by simp [PatTrees.items, ht])) t8 a8
    have c1 := conv1 (c := fun j => c (fin30 (p.mark (roleIdx j))))
      (θ := fun j => redAngle (θ (fin30 (p.mark (roleIdx j)))))
      (fun j => (hm1 _ (hmem j)).1) (fun j => (hm1 _ (hmem j)).2.1) s1
    have c2 := conv2W (c := fun j => c (fin30 (p.mark (roleIdx j))))
      (θ := fun j => redAngle (θ (fin30 (p.mark (roleIdx j)))))
      (fun j => (hm2 _ (hmem j)).1) (fun j => (hm2 _ (hmem j)).2.1) s2
    have c3 := conv1 (c := fun j => c (fin30 (p.mark (roleIdx j))))
      (θ := fun j => redAngle (θ (fin30 (p.mark (roleIdx j)))))
      (fun j => (hm3 _ (hmem j)).1) (fun j => (hm3 _ (hmem j)).2.1) s3
    have c4 := conv2E (c := fun j => c (fin30 (p.mark (roleIdx j))))
      (θ := fun j => redAngle (θ (fin30 (p.mark (roleIdx j)))))
      (fun j => (hm4 _ (hmem j)).1) (fun j => (hm4 _ (hmem j)).2.1) s4
    have c5 := conv1 (c := fun j => c (fin30 (p.mark (roleIdx j))))
      (θ := fun j => redAngle (θ (fin30 (p.mark (roleIdx j)))))
      (fun j => (hm5 _ (hmem j)).1) (fun j => (hm5 _ (hmem j)).2.1) s5
    have c6 := conv2W (c := fun j => c (fin30 (p.mark (roleIdx j))))
      (θ := fun j => redAngle (θ (fin30 (p.mark (roleIdx j)))))
      (fun j => (hm6 _ (hmem j)).1) (fun j => (hm6 _ (hmem j)).2.1) s6
    have c7 := conv1 (c := fun j => c (fin30 (p.mark (roleIdx j))))
      (θ := fun j => redAngle (θ (fin30 (p.mark (roleIdx j)))))
      (fun j => (hm7 _ (hmem j)).1) (fun j => (hm7 _ (hmem j)).2.1) s7
    have c8 := conv2E (c := fun j => c (fin30 (p.mark (roleIdx j))))
      (θ := fun j => redAngle (θ (fin30 (p.mark (roleIdx j)))))
      (fun j => (hm8 _ (hmem j)).1) (fun j => (hm8 _ (hmem j)).2.1) s8
    have hE : FamEight (quadSet q)ᶜ c (fun i => redAngle (θ i)) ⟨p.sw, p.fx, p.fy⟩
        (fun j => fin30 (p.mark (roleIdx j))) := by
      refine ⟨?_, ?_, c1, c2, c3, c4, c5, c6, c7, c8⟩
      · intro j j' h
        have e := c2_fin30_inj (hm1 _ (hmem j)).2.2.1 (hm1 _ (hmem j')).2.2.1 h
        obtain ⟨hj, ej⟩ := hget j
        obtain ⟨hj', ej'⟩ := hget j'
        rw [ej, ej'] at e
        exact c2_roleIdx_inj ((List.Nodup.getElem_inj_iff hnd).mp e)
      · intro j
        exact (hm1 _ (hmem j)).2.2.2
    refine FamEight.side_ge (t := t) hF' hE (fun i hi => ?_)
    show unitSquare (c i) (redAngle (θ i)) ⊆ boardAt t s
    rw [unitSquare_redAngle]
    exact hcont i hi

/-- **Soundness of the class checker** (reference step function). -/
theorem classTreesOK2_sound {b : Board} (hb : b.marks.length = 30) {q : Quad} {D : ClassData}
    (h : classTreesOK2 b q D = true) :
    SideGE b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ := by
  unfold classTreesOK2 at h
  rw [Bool.and_eq_true] at h
  exact sideGE_of_trees2 hb h.1 h.2

/-- **Soundness of the class checker** (cached step function). -/
theorem classTreesFastOK_sound {b : Board} (hb : b.marks.length = 30) {q : Quad} {D : ClassData}
    (h : classTreesFastOK b q D = true) :
    SideGE b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ := by
  unfold classTreesFastOK at h
  rw [Bool.and_eq_true] at h
  exact sideGE_of_trees2 hb h.1 (classRunFastOK_imp h.2)

end Sq26.Tree
