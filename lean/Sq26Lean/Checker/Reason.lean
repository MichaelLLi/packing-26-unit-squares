import Sq26Lean.Checker.SoundDefs

/-!
Soundness of the checker: the reason of a cut (helper 9).

If the reason of a cut is accepted on the removed piece `X` of tile `i` and bin `a`, then no
admissible family in the region of the state has the angle of tile `i` in bin `a` and its centre
in the hull of `X`.
-/

namespace SqCheck

open Sq26

/-- The inner shape of bin `a` satisfies `InnerOK`. -/
private theorem rs_inner {env : Env} (henv : EnvOK env) {a : ℕ} (ha : a < env.ctx.geo.K) :
    InnerOK (env.ctx.geo.U.getD a (1, 0)) (env.ctx.geo.U.getD (a + 1) (1, 0))
      (env.ctx.geo.R.getD a 1) (env.ctx.geo.R.getD (a + 1) 1)
      (env.ctx.geo.inner.getD a default) :=
  mkInner_ok (henv.geo.R_pos a (le_of_lt ha)) (henv.geo.R_pos (a + 1) ha)
    (henv.geo.U_norm a (le_of_lt ha)) (henv.geo.U_norm (a + 1) ha) (henv.geo.inner a ha)

private theorem rs_cos_sin (θ : ℝ) : Real.cos θ * Real.cos θ + Real.sin θ * Real.sin θ = 1 := by
  have := Real.cos_sq_add_sin_sq θ
  nlinarith [this]

private theorem rs_ite {b : Bool} {u u' : List ℕ} {e : String}
    (h : (if b = true then (Except.ok u : Except String (List ℕ)) else Except.error e) = .ok u') :
    b = true := by
  cases b
  · simp at h
  · rfl

private theorem rs_ite_err {b : Bool} {y : Except String (List ℕ)} {u' : List ℕ} {e : String}
    (h : (if b = true then Except.error e else y) = .ok u') : b = false ∧ y = .ok u' := by
  cases b
  · exact ⟨rfl, by simpa using h⟩
  · simp at h

/-- Reason 0. -/
private theorem rs_core {env : Env} (henv : EnvOK env) {pc : ℕ → ℝ × ℝ} {pθ : ℕ → ℝ}
    (hadm : Admissible env pc pθ) {used used' : List ℕ} {i a : ℕ}
    (hi : i < env.ctx.tiles.size) (ha : a < env.ctx.geo.K) {X : Poly} (hX : PosPoly X) {e : ℕ}
    (h : checkLocal env.ctx used i a X (.core e) = .ok used')
    (hbin : InBinA env.ctx.geo a (pθ i)) (hc : pc i ∈ hullR X) : False := by
  simp only [checkLocal] at h
  have hb := rs_ite h
  rw [Bool.and_eq_true] at hb
  have hm := henv.mark_pos _ (henv.tile_lt i hi)
  have key := core_rule (henv.geo.R_pos a (le_of_lt ha)) (henv.geo.R_pos (a + 1) ha)
    henv.rho_d_pos henv.rho_n_pos hm e hX hb.1 hb.2 hbin hc
  exact absurd (hadm.core i hi) (not_le.mpr key)

/-- Reason 1. -/
private theorem rs_near {env : Env} (henv : EnvOK env) {pc : ℕ → ℝ × ℝ} {pθ : ℕ → ℝ}
    (hadm : Admissible env pc pθ) {used used' : List ℕ} {i a : ℕ}
    (hi : i < env.ctx.tiles.size) (ha : a < env.ctx.geo.K) {X : Poly} (hX : PosPoly X)
    {x : ℤ} {e : ℕ}
    (h : checkLocal env.ctx used i a X (.near x e) = .ok used')
    (hbin : InBinA env.ctx.geo a (pθ i)) (hc : pc i ∈ hullR X) : False := by
  simp only [checkLocal] at h
  cases hx : idx? x env.ctx.marks.size with
  | none => rw [hx] at h; cases h
  | some xn =>
    rw [hx] at h
    obtain ⟨-, hxn⟩ := idx?_some hx
    simp only at h
    obtain ⟨-, h⟩ := rs_ite_err h
    have hb := rs_ite h
    rw [Bool.and_eq_true] at hb
    have hm := henv.mark_pos _ (henv.tile_lt i hi)
    have hq := henv.mark_pos _ hxn
    have key := near_rule (henv.geo.R_pos a (le_of_lt ha)) (henv.geo.R_pos (a + 1) ha)
      hm hq e hX hb.1 hb.2 hbin hc
    exact absurd (hadm.nearest i hi xn hxn) (not_le.mpr key)

/-- Reason 2. -/
private theorem rs_avoid {env : Env} (henv : EnvOK env) {pc : ℕ → ℝ × ℝ} {pθ : ℕ → ℝ}
    (hadm : Admissible env pc pθ) {used used' : List ℕ} {i a : ℕ}
    (hi : i < env.ctx.tiles.size) (ha : a < env.ctx.geo.K) {X : Poly} (hX : PosPoly X)
    {x : ℤ}
    (h : checkLocal env.ctx used i a X (.avoid x) = .ok used')
    (hbin : InBinA env.ctx.geo a (pθ i)) (hc : pc i ∈ hullR X) : False := by
  simp only [checkLocal] at h
  cases hx : idx? x env.ctx.marks.size with
  | none => rw [hx] at h; cases h
  | some xn =>
    rw [hx] at h
    obtain ⟨hxx, hxn⟩ := idx?_some hx
    simp only at h
    obtain ⟨hb, h⟩ := rs_ite_err h
    rw [Bool.or_eq_false_iff] at hb
    have hmem : x ∈ env.ctx.assigned := by
      have := hb.1
      simpa using this
    have hne : xn ≠ env.ctx.tiles.getD i 0 := by
      have := hb.2
      simpa using this
    have hav := rs_ite h
    have hq := henv.mark_pos _ hxn
    have key := avoid_rule (rs_inner henv ha) hq hX hav hbin hc
    exact hadm.noAssigned i hi xn hxn (by rw [hxx]; exact hmem) hne key

/-- Reason 4. -/
private theorem rs_pair {env : Env} (henv : EnvOK env) {pc : ℕ → ℝ × ℝ} {pθ : ℕ → ℝ}
    (hadm : Admissible env pc pθ) {st : State} (hpos : StatePos env st)
    (hreg : Region env pc pθ st) {used used' : List ℕ} {i a : ℕ}
    (hi : i < env.ctx.tiles.size) (ha : a < env.ctx.geo.K) {X : Poly} (hX : PosPoly X)
    {x : ℤ} (h : checkReason env st used i a X (.pair x) = .ok used')
    (hbin : InBinA env.ctx.geo a (pθ i)) (hc : pc i ∈ hullR X) : False := by
  simp only [checkReason] at h
  cases hx : idx? x env.ctx.tiles.size with
  | none => rw [hx] at h; cases h
  | some j =>
    rw [hx] at h
    obtain ⟨-, hj⟩ := idx?_some hx
    simp only at h
    obtain ⟨hji, h⟩ := rs_ite_err h
    have hne : i ≠ j := by
      intro hij
      subst hij
      simp at hji
    have hall := rs_ite h
    rw [List.all_eq_true] at hall
    obtain ⟨b, hb, hbinb, hcj⟩ := hreg j hj
    have hchk := hall b (List.mem_range.mpr hb)
    have htab : (env.pairTab.getD a #[]).getD b [] =
        pairFacets (env.ctx.geo.inner.getD a default) (env.ctx.geo.inner.getD b default) := by
      rw [henv.pairTab]
      exact pairTab_get _ a b (by rw [henv.geo.inner_size]; exact ha)
        (by rw [henv.geo.inner_size]; exact hb)
    rw [htab] at hchk
    have hA := rs_inner henv ha
    have hB := rs_inner henv hb
    obtain ⟨z, hzA, hzB⟩ := pair_rule hA hB (hpos j hj b hb) hX hchk hc hcj
    have h1 := hA.inside (z.1 - (pc i).1, z.2 - (pc i).2) hzA (Real.cos (pθ i))
      (Real.sin (pθ i)) (rs_cos_sin _) hbin
    have h2 := hB.inside ((pc j).1 - z.1, (pc j).2 - z.2) hzB (Real.cos (pθ j))
      (Real.sin (pθ j)) (rs_cos_sin _) hbinb
    have hzi : z ∈ openSquare (pc i) (pθ i) := h1
    have hzj : z ∈ openSquare (pc j) (pθ j) := by
      have e1 : ucoord (pc j) (pθ j) z =
          -(((pc j).1 - z.1) * Real.cos (pθ j) + ((pc j).2 - z.2) * Real.sin (pθ j)) := by
        unfold ucoord; ring
      have e2 : vcoord (pc j) (pθ j) z =
          -(-((pc j).1 - z.1) * Real.sin (pθ j) + ((pc j).2 - z.2) * Real.cos (pθ j)) := by
        unfold vcoord; ring
      show |ucoord (pc j) (pθ j) z| < 1 / 2 ∧ |vcoord (pc j) (pθ j) z| < 1 / 2
      rw [e1, e2, abs_neg, abs_neg]
      exact h2
    exact Set.disjoint_left.mp (hadm.disjoint i hi j hj hne) hzi hzj

theorem checkReason_sound {env : Env} (henv : EnvOK env) {pc : ℕ → ℝ × ℝ} {pθ : ℕ → ℝ}
    (hadm : Admissible env pc pθ) {st : State} (hpos : StatePos env st)
    (hreg : Region env pc pθ st) {used used' : List ℕ} {i a : ℕ}
    (hi : i < env.ctx.tiles.size) (ha : a < env.ctx.geo.K) {X : Poly} (hX : PosPoly X)
    {r : Reason} (h : checkReason env st used i a X r = .ok used')
    (hbin : InBinA env.ctx.geo a (pθ i)) (hc : pc i ∈ hullR X) : False := by
  cases r with
  | core e => exact rs_core henv hadm hi ha hX (by simpa only [checkReason] using h) hbin hc
  | near x e => exact rs_near henv hadm hi ha hX (by simpa only [checkReason] using h) hbin hc
  | avoid x => exact rs_avoid henv hadm hi ha hX (by simpa only [checkReason] using h) hbin hc
  | pair x => exact rs_pair henv hadm hpos hreg hi ha hX h hbin hc

end SqCheck
