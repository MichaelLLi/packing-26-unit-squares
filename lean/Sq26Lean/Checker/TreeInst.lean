import Sq26Lean.Checker.Main
import Sq26Lean.Tree.Needs

/-!
Soundness of the checker: the instance of `Sq26.Tree.TreeNeeds` for agent L5 (helper 13).

`TileFam env L` is a family of poses of the tiles that satisfies the conditions (C), (N), (A),
(D) (`Admissible`) and the wall condition (W) on the board of side `L`.  The invariant of a state
is `TileInv`: positive denominators and the union form `Region`.  `treeNeeds_tileFam` supplies the
six fields that the soundness of the tree checker needs, and `tileFam_of_classFamily` builds a
`TileFam` from a family that satisfies the class conditions of the framework.
-/

namespace SqCheck

open Sq26 Sq26.Tree

/-- A family of poses of the tiles that satisfies (C), (N), (A), (D) and (W). -/
structure TileFam (env : Env) (L : ℝ) where
  pc : ℕ → ℝ × ℝ
  pθ : ℕ → ℝ
  adm : Admissible env pc pθ
  wall : ∀ i, i < env.ctx.tiles.size → unitSquare (pc i) (pθ i) ⊆ board L

/-- The invariant of a state for a family: positive denominators and the union form. -/
def TileInv (env : Env) (L : ℝ) (st : State) (F : TileFam env L) : Prop :=
  StatePos env st ∧ Region env F.pc F.pθ st

/-- The environment that `checkCert` builds from an accepted header satisfies `EnvOK`. -/
theorem envOK_of_mkCtx {cert : Cert} {ctx : Ctx} (hctx : mkCtx cert = .ok ctx) :
    EnvOK { ctx := ctx, pairTab := mkPairTab ctx.geo.inner } := by
  have hc := mkCtx_ok hctx
  have hgeo : GeoOK ctx.geo := mkGeo_ok hc.geo
  exact
    { geo := hgeo
      rho_n_pos := by
        show 0 < ctx.rho.n
        rw [hc.rho_eq]
        exact hc.rho_n_pos
      rho_d_pos := by
        show 0 < ctx.rho.d
        rw [hc.rho_eq]
        exact hc.rho_d_pos
      mark_pos := fun k hk => hc.mark_pos k (by rw [← hc.marks_size]; exact hk)
      tile_lt := fun i hi => by
        show ctx.tiles.getD i 0 < ctx.marks.size
        rw [hc.marks_size]
        exact hc.tile_lt i hi
      pairTab := rfl }

/-- A family that satisfies the class conditions gives a `TileFam`: the pose of tile `i` is the
pose of its mark. -/
theorem tileFam_of_classFamily {ι : Type*} {cert : Cert} {ctx : Ctx} (hctx : mkCtx cert = .ok ctx)
    (mk : ι → ℝ × ℝ) (A : Finset ι) (g : ℕ → ι)
    (hmk : ∀ (k : ℕ) (hk : k < cert.marks.length),
      mk (g k) = ((cert.marks[k]).1.toR, (cert.marks[k]).2.toR))
    (hA : ∀ k, k < cert.marks.length → (k : ℤ) ∈ cert.assigned → g k ∈ A)
    {c : ι → ℝ × ℝ} {θ : ι → ℝ} (hF : ClassFamily cert.L.toR mk cert.rho.toR A c θ) :
    ∃ F : TileFam { ctx := ctx, pairTab := mkPairTab ctx.geo.inner } cert.L.toR,
      F.pc = (fun i => c (g (ctx.tiles.getD i 0))) ∧
      F.pθ = (fun i => θ (g (ctx.tiles.getD i 0))) := by
  have hc := mkCtx_ok hctx
  have hmark : ∀ k, k < cert.marks.length → (ctx.marks.getD k default).toR = mk (g k) := by
    intro k hk
    rw [hc.mark_toR k hk, hmk k hk]
  have hg : ∀ k, k < cert.marks.length → ∀ l, l < cert.marks.length → k ≠ l → g k ≠ g l := by
    intro k hk l hl hkl heq
    apply main_marks_distinct hctx k l hk hl hkl
    rw [← hmk k hk, ← hmk l hl, heq]
  have htA : ∀ i, i < ctx.tiles.size → g (ctx.tiles.getD i 0) ∈ A :=
    fun i hi => hA _ (hc.tile_lt i hi) (hc.tile_assigned i hi)
  have hadm : Admissible { ctx := ctx, pairTab := mkPairTab ctx.geo.inner }
      (fun i => c (g (ctx.tiles.getD i 0))) (fun i => θ (g (ctx.tiles.getD i 0))) :=
    { core := by
        intro i hi
        show ownNorm (c (g (ctx.tiles.getD i 0))) (θ (g (ctx.tiles.getD i 0)))
          (ctx.marks.getD (ctx.tiles.getD i 0) default).toR ≤ ctx.rho.toR
        rw [hmark _ (hc.tile_lt i hi), hc.rho_eq]
        exact hF.core _ (htA i hi)
      nearest := by
        intro i hi x hx
        have hx' : x < cert.marks.length := by rw [← hc.marks_size]; exact hx
        show ownNorm (c (g (ctx.tiles.getD i 0))) (θ (g (ctx.tiles.getD i 0)))
            (ctx.marks.getD (ctx.tiles.getD i 0) default).toR ≤
          ownNorm (c (g (ctx.tiles.getD i 0))) (θ (g (ctx.tiles.getD i 0)))
            (ctx.marks.getD x default).toR
        rw [hmark _ (hc.tile_lt i hi), hmark x hx']
        exact hF.nearest _ (htA i hi) _
      noAssigned := by
        intro i hi x hx hxa hne
        have hx' : x < cert.marks.length := by rw [← hc.marks_size]; exact hx
        have hxa' : (x : ℤ) ∈ cert.assigned := by rw [← hc.assigned_eq]; exact hxa
        show (ctx.marks.getD x default).toR ∉
          openSquare (c (g (ctx.tiles.getD i 0))) (θ (g (ctx.tiles.getD i 0)))
        rw [hmark x hx']
        exact hF.noAssigned _ (htA i hi) _ (hA x hx' hxa') (hg x hx' _ (hc.tile_lt i hi) hne)
      disjoint := by
        intro i hi j hj hij
        exact hF.disjoint _ (htA i hi) _ (htA j hj)
          (hg _ (hc.tile_lt i hi) _ (hc.tile_lt j hj) (hc.tile_inj i hi j hj hij)) }
  exact ⟨⟨_, _, hadm, fun i hi => hF.wall _ (htA i hi)⟩, rfl, rfl⟩

private theorem ti_cutPoly_nil (A B C : ℤ) : cutPoly A B C [] = ([], []) := rfl

private theorem ti_posPoly_nil : PosPoly [] := fun p hp => by simp at hp

/-- The cells of tile `i` after `halfRow` are the kept parts of the old cells. -/
theorem ti_getPoly_half (st : State) (i : ℕ) (A B C : ℤ) (i' a' : ℕ) :
    getPoly (st.modify i (halfRow A B C)) i' a' =
      if i' = i then (cutPoly A B C (getPoly st i' a')).2 else getPoly st i' a' := by
  unfold getPoly halfRow
  simp only [Array.getD_eq_getD_getElem?, Array.getElem?_modify]
  by_cases hi : i = i'
  · subst hi
    simp only [ite_true]
    rcases hrow : st[i]? with _ | row
    · simp [ti_cutPoly_nil]
    · simp only [Option.map_some, Option.getD_some, Array.getElem?_map]
      rcases row[a']? with _ | P
      · simp [ti_cutPoly_nil]
      · simp
  · have hi' : ¬ i' = i := fun h => hi h.symm
    simp [hi, hi']

/-- The cells of the state with restricted bins. -/
theorem ti_getPoly_restrict (rbins : List (Int × Int × Int)) (st : State) (i a : ℕ) :
    getPoly (restrictBins rbins st) i a =
      if keepBin rbins i a = true then getPoly st i a else [] := by
  unfold getPoly restrictBins
  simp only [Array.getD_eq_getD_getElem?, Array.getElem?_mapIdx]
  rcases st[i]? with _ | row
  · simp
  · simp only [Option.map_some, Option.getD_some, Array.getElem?_mapIdx]
    rcases row[a]? with _ | P
    · simp
    · simp

/-- The six fields of `TreeNeeds` for the invariant `TileInv`. -/
theorem treeNeeds_tileFam {env : Env} (henv : EnvOK env) {L : Frac} (hL : 0 < L.d) :
    TreeNeeds env (rootState L env.ctx.geo env.ctx.tiles.size)
      (fun F : TileFam env L.toR => F.pc) (fun F : TileFam env L.toR => F.pθ)
      (TileInv env L.toR) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- pose
    intro st F hinv i hi
    obtain ⟨a, ha, hbin, hc⟩ := hinv.2 i hi
    exact ⟨a, ha, hc, hbin⟩
  · -- cut
    intro st used i a A B C r su h F hinv
    exact stepCut_sound henv F.adm hinv.1 hinv.2 h
  · -- split
    intro st i kind v _ hk F hinv
    obtain ⟨⟨hp0, hp1⟩, hr⟩ := split_sound hinv.1 hinv.2 i v hk
    rcases hr with hr | hr
    · exact Or.inl ⟨hp0, hr⟩
    · exact Or.inr ⟨hp1, hr⟩
  · -- leafE
    intro st i hi h F hinv
    exact leaf_sound hi h hinv.2
  · -- half
    intro st i A B C hi F hinv hle
    obtain ⟨hpos, hreg⟩ := hinv
    refine ⟨?_, ?_⟩
    · intro j hj b hb
      rw [ti_getPoly_half]
      split_ifs
      · exact posPoly_cutPoly_snd _ _ _ (hpos j hj b hb)
      · exact hpos j hj b hb
    · intro j hj
      obtain ⟨b, hb, hbin, hc⟩ := hreg j hj
      refine ⟨b, hb, hbin, ?_⟩
      rw [ti_getPoly_half]
      split_ifs with hji
      · subst hji
        exact mem_hullR_cutPoly_snd A B C (hpos j hj b hb) hc hle
      · exact hc
  · -- root
    intro rbins F hbins
    refine ⟨?_, ?_⟩
    · intro i hi a ha
      rw [ti_getPoly_restrict]
      split_ifs
      · rw [getPoly_rootState _ _ _ _ _ hi ha]
        exact posPoly_wallBox _ _ _ hL (henv.geo.R_pos a (le_of_lt ha)) (henv.geo.R_pos (a + 1) ha)
      · exact ti_posPoly_nil
    · intro i hi
      obtain ⟨a, ha, hkeep, hbin⟩ := hbins i hi
      refine ⟨a, ha, hbin, ?_⟩
      rw [ti_getPoly_restrict]
      simp only [hkeep, ↓reduceIte]
      rw [getPoly_rootState _ _ _ _ _ hi ha]
      exact mem_wallBox_of_inBinA hL henv.geo ha (F.wall i hi) hbin

end SqCheck
