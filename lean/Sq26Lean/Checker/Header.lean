import Sq26Lean.Checker.Cut

/-!
Soundness of the checker, part G (helper 7): the header checks of `mkCtx`.
-/

namespace SqCheck

/-- What the soundness proof needs from the context that `mkCtx` builds from the header. -/
structure CtxOK (cert : Cert) (ctx : Ctx) : Prop where
  rho_eq : ctx.rho = cert.rho
  rho_n_pos : 0 < cert.rho.n
  rho_d_pos : 0 < cert.rho.d
  L_d_pos : 0 < cert.L.d
  marks_size : ctx.marks.size = cert.marks.length
  mark_pos : ∀ k, k < cert.marks.length → 0 < (ctx.marks.getD k default).d
  mark_toR : ∀ k (hk : k < cert.marks.length),
    (ctx.marks.getD k default).toR = ((cert.marks[k]).1.toR, (cert.marks[k]).2.toR)
  tile_lt : ∀ i, i < ctx.tiles.size → ctx.tiles.getD i 0 < cert.marks.length
  tile_assigned : ∀ i, i < ctx.tiles.size → ((ctx.tiles.getD i 0 : ℕ) : ℤ) ∈ cert.assigned
  tile_inj : ∀ i, i < ctx.tiles.size → ∀ j, j < ctx.tiles.size → i ≠ j →
    ctx.tiles.getD i 0 ≠ ctx.tiles.getD j 0
  assigned_eq : ctx.assigned = cert.assigned
  geo : mkGeo cert.grid = .ok ctx.geo

/-- `distinctInts` certifies that the list has no repeated entry. -/
theorem hdr_distinctInts_nodup : ∀ l : List Int, distinctInts l = true → l.Nodup
  | [], _ => List.nodup_nil
  | p :: ps, h => by
    simp only [distinctInts, Bool.and_eq_true, Bool.not_eq_true', List.contains_eq_mem,
      decide_eq_false_iff_not] at h
    exact List.nodup_cons.2 ⟨h.1, hdr_distinctInts_nodup ps h.2⟩

/-- The point built from a mark has a positive denominator and denotes the mark. -/
theorem hdr_markPt (m : Frac × Frac) (h1 : 0 < m.1.d) (h2 : 0 < m.2.d) :
    0 < (markPt m).d ∧ (markPt m).toR = (m.1.toR, m.2.toR) := by
  have hD : 0 < m.1.d * m.2.d := mul_pos h1 h2
  refine ⟨Pt.norm_d_pos ⟨m.1.n * m.2.d, m.2.n * m.1.d, m.1.d * m.2.d⟩ hD, ?_⟩
  have h1' : (m.1.d : ℝ) ≠ 0 := by exact_mod_cast h1.ne'
  have h2' : (m.2.d : ℝ) ≠ 0 := by exact_mod_cast h2.ne'
  unfold markPt
  rw [Pt.norm_toR _ hD]
  simp only [Pt.toR, Frac.toR, Prod.mk.injEq]
  push_cast
  constructor
  · field_simp
  · field_simp

/-- Reading entry `k` of the array of a mapped list. -/
theorem hdr_getD_map {α β : Type} (f : α → β) (l : List α) (k : Nat) (hk : k < l.length)
    (d : β) : (l.map f).toArray.getD k d = f l[k] := by
  simp [Array.getD, hk]

/-- The index test `idx?` succeeds only on `0 ≤ i < n`. -/
theorem hdr_idx_isSome {i : Int} {n : Nat} (h : (idx? i n).isSome = true) :
    0 ≤ i ∧ i < (n : Int) := by
  unfold idx? at h
  split_ifs at h with hc
  · simpa using hc
  · simp at h

theorem mkCtx_ok {cert : Cert} {ctx : Ctx} (h : mkCtx cert = .ok ctx) : CtxOK cert ctx := by
  unfold mkCtx at h
  split_ifs at h with h1 h2 h3 h4 h5 h6
  dsimp only at h
  split_ifs at h with h7
  split at h
  · cases h
  rename_i geo hgeo
  injection h with h
  subst h
  simp only [Bool.not_eq_true', Bool.not_eq_false, Bool.and_eq_true, decide_eq_true_eq,
    List.all_eq_true, gt_iff_lt, List.contains_eq_mem] at h1 h2 h3 h4 h5 h6
  have hnd := hdr_distinctInts_nodup _ h4
  have hidx : ∀ i (hi : i < cert.tiles.length),
      0 ≤ cert.tiles[i] ∧ cert.tiles[i] < (cert.marks.length : Int) :=
    fun i hi => hdr_idx_isSome (h5 _ (List.getElem_mem hi))
  have hmark : ∀ k (hk : k < cert.marks.length),
      0 < (cert.marks[k]).1.d ∧ 0 < (cert.marks[k]).2.d :=
    fun k hk => h3 _ (List.getElem_mem hk)
  refine
    { rho_eq := rfl
      rho_n_pos := h1.1.2
      rho_d_pos := h1.1.1
      L_d_pos := h2
      marks_size := by simp
      mark_pos := ?_
      mark_toR := ?_
      tile_lt := ?_
      tile_assigned := ?_
      tile_inj := ?_
      assigned_eq := rfl
      geo := hgeo }
  · intro k hk
    show 0 < ((cert.marks.map markPt).toArray.getD k default).d
    rw [hdr_getD_map markPt cert.marks k hk]
    exact (hdr_markPt _ (hmark k hk).1 (hmark k hk).2).1
  · intro k hk
    show ((cert.marks.map markPt).toArray.getD k default).toR = _
    rw [hdr_getD_map markPt cert.marks k hk]
    exact (hdr_markPt _ (hmark k hk).1 (hmark k hk).2).2
  · intro i hi
    have hi' : i < cert.tiles.length := by simpa using hi
    show (cert.tiles.map Int.toNat).toArray.getD i 0 < _
    rw [hdr_getD_map Int.toNat cert.tiles i hi']
    have := hidx i hi'
    omega
  · intro i hi
    have hi' : i < cert.tiles.length := by simpa using hi
    show (((cert.tiles.map Int.toNat).toArray.getD i 0 : ℕ) : ℤ) ∈ _
    rw [hdr_getD_map Int.toNat cert.tiles i hi', Int.toNat_of_nonneg (hidx i hi').1]
    exact h6 _ (List.getElem_mem hi')
  · intro i hi j hj hij heq
    have hi' : i < cert.tiles.length := by simpa using hi
    have hj' : j < cert.tiles.length := by simpa using hj
    change (cert.tiles.map Int.toNat).toArray.getD i 0
      = (cert.tiles.map Int.toNat).toArray.getD j 0 at heq
    rw [hdr_getD_map Int.toNat cert.tiles i hi', hdr_getD_map Int.toNat cert.tiles j hj'] at heq
    have hI := hidx i hi'
    have hJ := hidx j hj'
    have hE : cert.tiles[i] = cert.tiles[j] := by omega
    exact hij ((List.Nodup.getElem_inj_iff hnd).1 hE)

end SqCheck
