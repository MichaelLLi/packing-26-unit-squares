import Sq26Lean.Checker.Run
import Sq26Lean.Checker.Fast
import Sq26Lean.Framework.AngleReduction

/-!
Soundness of the exclusion-certificate checkers (agent L1 with helpers).

`checkCert_sound`: if the reference checker `SqCheck.checkCert` accepts a certificate, then the
class is excluded: no family of unit squares satisfies the class conditions (W), (C), (N), (A),
(D) for an assigned set `A` that contains every mark of the ASSIGNED list of the certificate.
`checkCertFast_sound` is the same statement for the cached checker `SqCheck.checkCertFast`.

Reading of the hypotheses.  The certificate lists its marks as pairs of fractions; `g k` is the
index in `ι` of the mark number `k` of the certificate, and `mk (g k)` is that mark as a point of
the plane.  The board side and the core half-side are the fractions `cert.L` and `cert.rho`.
The USED list returned by the checker is not needed: every mark that reason 2 uses is in the
ASSIGNED list (the checker tests it), and `hA` puts the whole ASSIGNED list into `A`.
-/

namespace SqCheck

open Sq26

/-- The centre of a unit square in the board of side `L` has both coordinates between
`(cos θ + sin θ)/2` and `L - (cos θ + sin θ)/2`. -/
private theorem main_centre_bounds {L : ℝ} {c : ℝ × ℝ} {θ : ℝ} (hin : unitSquare c θ ⊆ board L) :
    (Real.cos θ + Real.sin θ) / 2 ≤ c.1 ∧ c.1 ≤ L - (Real.cos θ + Real.sin θ) / 2 ∧
      (Real.cos θ + Real.sin θ) / 2 ≤ c.2 ∧ c.2 ≤ L - (Real.cos θ + Real.sin θ) / 2 := by
  have key : ∀ x y : ℝ, |x| ≤ 1 / 2 → |y| ≤ 1 / 2 →
      (0 ≤ c.1 + x * Real.cos θ - y * Real.sin θ ∧ c.1 + x * Real.cos θ - y * Real.sin θ ≤ L) ∧
      (0 ≤ c.2 + x * Real.sin θ + y * Real.cos θ ∧ c.2 + x * Real.sin θ + y * Real.cos θ ≤ L) := by
    intro x y hx hy
    have hmem : ((c.1 + x * Real.cos θ - y * Real.sin θ, c.2 + x * Real.sin θ + y * Real.cos θ) :
        ℝ × ℝ) ∈ unitSquare c θ := by
      have hu : ucoord c θ
          (c.1 + x * Real.cos θ - y * Real.sin θ, c.2 + x * Real.sin θ + y * Real.cos θ) = x := by
        simp only [ucoord]
        linear_combination x * Real.cos_sq_add_sin_sq θ
      have hv : vcoord c θ
          (c.1 + x * Real.cos θ - y * Real.sin θ, c.2 + x * Real.sin θ + y * Real.cos θ) = y := by
        simp only [vcoord]
        linear_combination y * Real.cos_sq_add_sin_sq θ
      show |ucoord c θ _| ≤ 1 / 2 ∧ |vcoord c θ _| ≤ 1 / 2
      rw [hu, hv]
      exact ⟨hx, hy⟩
    have hb := hin hmem
    simp only [board, Set.mem_ofPred_eq] at hb
    exact ⟨⟨hb.1, hb.2.1⟩, hb.2.2.1, hb.2.2.2⟩
  have a1 : |(-1 / 2 : ℝ)| ≤ 1 / 2 := by rw [abs_le]; constructor <;> norm_num
  have a2 : |(1 / 2 : ℝ)| ≤ 1 / 2 := by rw [abs_le]; constructor <;> norm_num
  have k1 := key (-1 / 2) (1 / 2) a1 a2
  have k2 := key (1 / 2) (-1 / 2) a2 a1
  have k3 := key (-1 / 2) (-1 / 2) a1 a1
  have k4 := key (1 / 2) (1 / 2) a2 a2
  refine ⟨by linarith [k1.1.1], by linarith [k2.1.2], by linarith [k3.2.1], by linarith [k4.2.2]⟩

/-- The root lemma: the centre of a unit square in the board lies in the wall box of every bin
that contains its angle. -/
theorem mem_wallBox_of_inBinA {L : Frac} (hL : 0 < L.d) {geo : Geo} (hgeo : GeoOK geo) {a : ℕ}
    (ha : a < geo.K) {c : ℝ × ℝ} {θ : ℝ} (hin : unitSquare c θ ⊆ board L.toR)
    (hbin : InBinA geo a θ) : c ∈ hullR (wallBox L geo a) := by
  obtain ⟨b1, b2, b3, b4⟩ := main_centre_bounds hin
  obtain ⟨α, β, hα, hβ, hsum, hC, hS⟩ := hbin
  have hRa := hgeo.R_pos a (le_of_lt ha)
  have hRb := hgeo.R_pos (a + 1) ha
  obtain ⟨hUa1, hUa2⟩ := hgeo.U_nonneg a (le_of_lt ha)
  obtain ⟨hUb1, hUb2⟩ := hgeo.U_nonneg (a + 1) ha
  have hRa' : (0 : ℝ) < (geo.R.getD a 1 : ℝ) := by exact_mod_cast hRa
  have hRb' : (0 : ℝ) < (geo.R.getD (a + 1) 1 : ℝ) := by exact_mod_cast hRb
  have hUa1' : (0 : ℝ) ≤ ((geo.U.getD a (1, 0)).1 : ℝ) := by exact_mod_cast hUa1
  have hUa2' : (0 : ℝ) ≤ ((geo.U.getD a (1, 0)).2 : ℝ) := by exact_mod_cast hUa2
  have hUb1' : (0 : ℝ) ≤ ((geo.U.getD (a + 1) (1, 0)).1 : ℝ) := by exact_mod_cast hUb1
  have hUb2' : (0 : ℝ) ≤ ((geo.U.getD (a + 1) (1, 0)).2 : ℝ) := by exact_mod_cast hUb2
  have hA0 : 0 ≤ (((geo.U.getD a (1, 0)).1 : ℝ) + ((geo.U.getD a (1, 0)).2 : ℝ))
      / (2 * (geo.R.getD a 1 : ℝ)) := div_nonneg (by linarith) (by linarith)
  have hB0 : 0 ≤ (((geo.U.getD (a + 1) (1, 0)).1 : ℝ) + ((geo.U.getD (a + 1) (1, 0)).2 : ℝ))
      / (2 * (geo.R.getD (a + 1) 1 : ℝ)) := div_nonneg (by linarith) (by linarith)
  have e : (Real.cos θ + Real.sin θ) / 2 =
      α * ((((geo.U.getD a (1, 0)).1 : ℝ) + ((geo.U.getD a (1, 0)).2 : ℝ))
        / (2 * (geo.R.getD a 1 : ℝ)))
      + β * ((((geo.U.getD (a + 1) (1, 0)).1 : ℝ) + ((geo.U.getD (a + 1) (1, 0)).2 : ℝ))
        / (2 * (geo.R.getD (a + 1) 1 : ℝ))) := by
    rw [hC, hS]
    field_simp
    ring
  have hge : min ((((geo.U.getD a (1, 0)).1 : ℝ) + ((geo.U.getD a (1, 0)).2 : ℝ))
        / (2 * (geo.R.getD a 1 : ℝ)))
      ((((geo.U.getD (a + 1) (1, 0)).1 : ℝ) + ((geo.U.getD (a + 1) (1, 0)).2 : ℝ))
        / (2 * (geo.R.getD (a + 1) 1 : ℝ))) ≤ (Real.cos θ + Real.sin θ) / 2 := by
    rw [e]
    generalize (((geo.U.getD a (1, 0)).1 : ℝ) + ((geo.U.getD a (1, 0)).2 : ℝ))
      / (2 * (geo.R.getD a 1 : ℝ)) = h_a at hA0 ⊢
    generalize (((geo.U.getD (a + 1) (1, 0)).1 : ℝ) + ((geo.U.getD (a + 1) (1, 0)).2 : ℝ))
      / (2 * (geo.R.getD (a + 1) 1 : ℝ)) = h_b at hB0 ⊢
    have hm0 : 0 ≤ min h_a h_b := le_min hA0 hB0
    nlinarith [mul_nonneg hα (sub_nonneg.2 (min_le_left h_a h_b)),
      mul_nonneg hβ (sub_nonneg.2 (min_le_right h_a h_b)),
      mul_nonneg (sub_nonneg.2 hsum) hm0]
  exact mem_hullR_wallBox L geo a hL hRa hRb rfl (by linarith) (by linarith)
    (by linarith) (by linarith)

/-- `distinctPts` certifies that no two entries of the list pass the test `Pt.same`. -/
private theorem main_distinctPts : ∀ (l : List Pt), distinctPts l = true →
    ∀ (k j : ℕ) (_ : k < j) (hj : j < l.length), Pt.same (l[k]'(by omega)) l[j] = false
  | [], _, k, j, _, hj => by simp at hj
  | p :: ps, h, k, j, hk, hj => by
    simp only [distinctPts, Bool.and_eq_true, Bool.not_eq_true'] at h
    obtain ⟨h1, h2⟩ := h
    cases j with
    | zero => omega
    | succ j =>
      cases k with
      | zero =>
        simp only [List.getElem_cons_zero, List.getElem_cons_succ]
        rw [List.any_eq_false] at h1
        have hj' : j < ps.length := by simpa using hj
        have h3 := h1 ps[j] (List.getElem_mem hj')
        simpa using h3
      | succ k =>
        simp only [List.getElem_cons_succ]
        exact main_distinctPts ps h2 k j (by omega) (by simpa using hj)

/-- Two triples with positive denominators that denote the same point pass the test `Pt.same`. -/
private theorem main_same_of_toR {p q : Pt} (hp : 0 < p.d) (hq : 0 < q.d) (h : p.toR = q.toR) :
    Pt.same p q = true := by
  have hp' : (p.d : ℝ) ≠ 0 := by exact_mod_cast hp.ne'
  have hq' : (q.d : ℝ) ≠ 0 := by exact_mod_cast hq.ne'
  simp only [Pt.toR, Prod.mk.injEq] at h
  obtain ⟨h1, h2⟩ := h
  rw [div_eq_div_iff hp' hq'] at h1 h2
  simp only [Pt.same, Bool.and_eq_true, beq_iff_eq]
  exact ⟨by exact_mod_cast h1, by exact_mod_cast h2⟩

/-- The marks of an accepted header are pairwise different points of the plane. -/
theorem main_marks_distinct {cert : Cert} {ctx : Ctx} (h : mkCtx cert = .ok ctx) :
    ∀ k l (hk : k < cert.marks.length) (hl : l < cert.marks.length), k ≠ l →
      (((cert.marks[k]).1.toR, (cert.marks[k]).2.toR) : ℝ × ℝ) ≠
        ((cert.marks[l]).1.toR, (cert.marks[l]).2.toR) := by
  unfold mkCtx at h
  split_ifs at h with h1 h2 h3 h4 h5 h6
  dsimp only at h
  split_ifs at h with h7
  simp only [Bool.not_eq_true', Bool.not_eq_false, Bool.and_eq_true, decide_eq_true_eq,
    List.all_eq_true, gt_iff_lt] at h3 h7
  have hmark : ∀ k (hk : k < cert.marks.length),
      0 < (cert.marks[k]).1.d ∧ 0 < (cert.marks[k]).2.d :=
    fun k hk => h3 _ (List.getElem_mem hk)
  have key : ∀ k l (hk : k < cert.marks.length) (hl : l < cert.marks.length), k < l →
      (((cert.marks[k]).1.toR, (cert.marks[k]).2.toR) : ℝ × ℝ) ≠
        ((cert.marks[l]).1.toR, (cert.marks[l]).2.toR) := by
    intro k l hk hl hkl heq
    have hd := main_distinctPts _ h7 k l hkl (by simpa using hl)
    simp only [List.getElem_map] at hd
    obtain ⟨pk, ek⟩ := hdr_markPt cert.marks[k] (hmark k hk).1 (hmark k hk).2
    obtain ⟨pl, el⟩ := hdr_markPt cert.marks[l] (hmark l hl).1 (hmark l hl).2
    have hs := main_same_of_toR pk pl (by rw [ek, el, heq])
    rw [hs] at hd
    cases hd
  intro k l hk hl hkl
  rcases Nat.lt_or_gt_of_ne hkl with hlt | hgt
  · exact key k l hk hl hlt
  · exact fun heq => key l k hl hk hgt heq.symm

end SqCheck

namespace Sq26

open SqCheck

/-- Soundness of the reference checker, with the extra hypothesis `hg` that different marks of
the certificate have different indices. -/
theorem checkCert_sound_of_inj {ι : Type*} (cert : SqCheck.Cert) (used : List ℕ)
    (hok : SqCheck.checkCert cert = .ok used) (mk : ι → Pt) (A : Finset ι) (g : ℕ → ι)
    (hmk : ∀ (k : ℕ) (hk : k < cert.marks.length),
      mk (g k) = ((cert.marks[k]).1.toR, (cert.marks[k]).2.toR))
    (hg : ∀ k, k < cert.marks.length → ∀ l, l < cert.marks.length → k ≠ l → g k ≠ g l)
    (hA : ∀ k, k < cert.marks.length → (k : ℤ) ∈ cert.assigned → g k ∈ A) :
    ClassExcluded cert.L.toR mk cert.rho.toR A := by
  unfold checkCert at hok
  split at hok
  · cases hok
  rename_i ctx hctx
  dsimp only at hok
  split at hok
  · cases hok
  rename_i rest used' hrun
  clear hok
  have hc := mkCtx_ok hctx
  have hgeo : GeoOK ctx.geo := mkGeo_ok hc.geo
  have henv : EnvOK { ctx := ctx, pairTab := mkPairTab ctx.geo.inner } :=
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
  apply ClassExcluded.of_reduced
  intro c θ hθ hF
  have hmark : ∀ k, k < cert.marks.length → (ctx.marks.getD k default).toR = mk (g k) := by
    intro k hk
    rw [hc.mark_toR k hk, hmk k hk]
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
  have hpos : StatePos { ctx := ctx, pairTab := mkPairTab ctx.geo.inner }
      (rootState cert.L ctx.geo ctx.tiles.size) := by
    intro i hi a ha
    rw [getPoly_rootState _ _ _ _ _ hi ha]
    exact posPoly_wallBox _ _ _ hc.L_d_pos (hgeo.R_pos a (le_of_lt ha)) (hgeo.R_pos (a + 1) ha)
  have hreg : Region { ctx := ctx, pairTab := mkPairTab ctx.geo.inner }
      (fun i => c (g (ctx.tiles.getD i 0))) (fun i => θ (g (ctx.tiles.getD i 0)))
      (rootState cert.L ctx.geo ctx.tiles.size) := by
    intro i hi
    obtain ⟨h0, h1⟩ := hθ (g (ctx.tiles.getD i 0))
    have hcos : 0 ≤ Real.cos (θ (g (ctx.tiles.getD i 0))) :=
      Real.cos_nonneg_of_mem_Icc ⟨by linarith [Real.pi_pos], by linarith⟩
    have hsin : 0 ≤ Real.sin (θ (g (ctx.tiles.getD i 0))) :=
      Real.sin_nonneg_of_nonneg_of_le_pi h0 (by linarith [Real.pi_pos])
    have hsq : Real.cos (θ (g (ctx.tiles.getD i 0))) * Real.cos (θ (g (ctx.tiles.getD i 0)))
        + Real.sin (θ (g (ctx.tiles.getD i 0))) * Real.sin (θ (g (ctx.tiles.getD i 0))) = 1 := by
      rw [← sq, ← sq]
      exact Real.cos_sq_add_sin_sq _
    obtain ⟨a, ha, hbin⟩ := hgeo.cover _ _ hcos hsin hsq
    refine ⟨a, ha, hbin, ?_⟩
    show c (g (ctx.tiles.getD i 0)) ∈ hullR (getPoly (rootState cert.L ctx.geo ctx.tiles.size) i a)
    rw [getPoly_rootState _ _ _ _ _ hi ha]
    exact mem_wallBox_of_inBinA hc.L_d_pos hgeo ha (hF.wall _ (htA i hi)) hbin
  exact run_sound henv hadm _ _ _ _ _ hrun hpos hreg

/-- **Soundness of the reference checker.** -/
theorem checkCert_sound {ι : Type*} (cert : SqCheck.Cert) (used : List ℕ)
    (hok : SqCheck.checkCert cert = .ok used) (mk : ι → Pt) (A : Finset ι) (g : ℕ → ι)
    (hmk : ∀ (k : ℕ) (hk : k < cert.marks.length),
      mk (g k) = ((cert.marks[k]).1.toR, (cert.marks[k]).2.toR))
    (hA : ∀ k, k < cert.marks.length → (k : ℤ) ∈ cert.assigned → g k ∈ A) :
    ClassExcluded cert.L.toR mk cert.rho.toR A := by
  have hctx : ∃ ctx, mkCtx cert = .ok ctx := by
    unfold checkCert at hok
    split at hok
    · cases hok
    · rename_i ctx hctx
      exact ⟨ctx, hctx⟩
  obtain ⟨ctx, hctx⟩ := hctx
  refine checkCert_sound_of_inj cert used hok mk A g hmk ?_ hA
  intro k hk l hl hkl heq
  apply main_marks_distinct hctx k l hk hl hkl
  rw [← hmk k hk, ← hmk l hl, heq]

/-- **Soundness of the cached checker.** -/
theorem checkCertFast_sound {ι : Type*} (cert : SqCheck.Cert) (used : List ℕ)
    (hok : SqCheck.checkCertFast cert = .ok used) (mk : ι → Pt) (A : Finset ι) (g : ℕ → ι)
    (hmk : ∀ (k : ℕ) (hk : k < cert.marks.length),
      mk (g k) = ((cert.marks[k]).1.toR, (cert.marks[k]).2.toR))
    (hA : ∀ k, k < cert.marks.length → (k : ℤ) ∈ cert.assigned → g k ∈ A) :
    ClassExcluded cert.L.toR mk cert.rho.toR A :=
  checkCert_sound cert used (checkCertFast_eq_checkCert cert used hok) mk A g hmk hA

end Sq26
