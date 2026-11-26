import Sq26Lean.Class2.Cover

/-!
A tree that admits the signature of a family has its restriction lines satisfied by the family
(agent L1, helper 20).

The family is given by marks: `dir m` is the unit direction `(cos θ, sin θ)` of the square of mark
`m` (angle reduced to the first quadrant) and `pos m` its centre.  The tree sees it by tile
numbers: `ang i` and `pc i` for the tile `i`, whose mark is `ctx.tiles.getD i 0`.
-/

namespace Sq26.Tree

open SqCheck

/-! ### One bin from two cross products -/

/-- An accepted bin has positive cross product of its end directions. -/
theorem ad_mkInner_pos {ua ub : Int × Int} {ra rb : Int} {I : Inner}
    (h : mkInner ua ub ra rb = .ok I) : 0 < ua.1 * ub.2 - ua.2 * ub.1 := by
  unfold mkInner at h
  dsimp only at h
  split at h
  · cases h
  · rename_i hsc
    have h2 : 0 < ua.1 * ub.2 - ua.2 * ub.1 ∧ 0 < ua.1 * ub.1 + ua.2 * ub.2 := by simpa using hsc
    exact h2.1

/-- Transitivity of the order of directions in the closed first quadrant. -/
theorem ad_trans {a1 a2 b1 b2 c1 c2 : ℝ} (ha1 : 0 ≤ a1) (ha2 : 0 ≤ a2) (hb1 : 0 ≤ b1)
    (hb2 : 0 ≤ b2) (hc1 : 0 ≤ c1) (hc2 : 0 ≤ c2) (hb : b1 ≠ 0 ∨ b2 ≠ 0)
    (hab : 0 ≤ a1 * b2 - a2 * b1) (hbc : 0 ≤ b1 * c2 - b2 * c1) : 0 ≤ a1 * c2 - a2 * c1 := by
  rcases hb with hb | hb
  · have hpos : 0 < b1 := lt_of_le_of_ne hb1 (Ne.symm hb)
    have e : b1 * (a1 * c2 - a2 * c1) = a1 * (b1 * c2 - b2 * c1) + c1 * (a1 * b2 - a2 * b1) := by
      ring
    have h : 0 ≤ b1 * (a1 * c2 - a2 * c1) := by
      rw [e]; exact add_nonneg (mul_nonneg ha1 hbc) (mul_nonneg hc1 hab)
    by_contra hneg
    have := mul_neg_of_pos_of_neg hpos (not_le.mp hneg)
    linarith
  · have hpos : 0 < b2 := lt_of_le_of_ne hb2 (Ne.symm hb)
    have e : b2 * (a1 * c2 - a2 * c1) = a2 * (b1 * c2 - b2 * c1) + c2 * (a1 * b2 - a2 * b1) := by
      ring
    have h : 0 ≤ b2 * (a1 * c2 - a2 * c1) := by
      rw [e]; exact add_nonneg (mul_nonneg ha2 hbc) (mul_nonneg hc2 hab)
    by_contra hneg
    have := mul_neg_of_pos_of_neg hpos (not_le.mp hneg)
    linarith

theorem ad_ne {x : ℤ × ℤ} (h : x ≠ (0, 0)) : (x.1 : ℝ) ≠ 0 ∨ (x.2 : ℝ) ≠ 0 := by
  by_contra hc
  push Not at hc
  apply h
  have h1 : x.1 = 0 := by exact_mod_cast hc.1
  have h2 : x.2 = 0 := by exact_mod_cast hc.2
  exact Prod.ext h1 h2

/-- A unit vector between two unit vectors (two cross products) is a combination of them with
non-negative coefficients of sum at least one. -/
theorem ad_bin {ca sa cb sb C S : ℝ} (ha : ca * ca + sa * sa = 1) (hb : cb * cb + sb * sb = 1)
    (hCS : C * C + S * S = 1) (hd : 0 < ca * sb - sa * cb)
    (hnα : 0 ≤ C * sb - S * cb) (hnβ : 0 ≤ ca * S - sa * C) :
    ∃ α β : ℝ, 0 ≤ α ∧ 0 ≤ β ∧ 1 ≤ α + β ∧ C = α * ca + β * cb ∧ S = α * sa + β * sb := by
  have hd' : ca * sb - sa * cb ≠ 0 := ne_of_gt hd
  obtain ⟨α, hα⟩ : ∃ α : ℝ, α = (C * sb - S * cb) / (ca * sb - sa * cb) := ⟨_, rfl⟩
  obtain ⟨β, hβ⟩ : ∃ β : ℝ, β = (ca * S - sa * C) / (ca * sb - sa * cb) := ⟨_, rfl⟩
  have hα0 : 0 ≤ α := by rw [hα]; exact div_nonneg hnα hd.le
  have hβ0 : 0 ≤ β := by rw [hβ]; exact div_nonneg hnβ hd.le
  have hαd : α * (ca * sb - sa * cb) = C * sb - S * cb := by
    rw [hα]; exact div_mul_cancel₀ _ hd'
  have hβd : β * (ca * sb - sa * cb) = ca * S - sa * C := by
    rw [hβ]; exact div_mul_cancel₀ _ hd'
  have eC : C = α * ca + β * cb := by
    apply mul_right_cancel₀ hd'
    linear_combination (-ca) * hαd - cb * hβd
  have eS : S = α * sa + β * sb := by
    apply mul_right_cancel₀ hd'
    linear_combination (-sa) * hαd - sb * hβd
  have hdot : ca * cb + sa * sb ≤ 1 := by
    have := mul_self_nonneg (ca - cb)
    have := mul_self_nonneg (sa - sb)
    linarith
  have hexp : α * α + β * β + 2 * (α * β) * (ca * cb + sa * sb) = 1 := by
    have h3 : (α * ca + β * cb) * (α * ca + β * cb) + (α * sa + β * sb) * (α * sa + β * sb) = 1 := by
      rw [← eC, ← eS]; exact hCS
    linear_combination h3 - α * α * ha - β * β * hb
  have hsum : 1 ≤ α + β := by
    by_contra hlt
    have hlt := not_le.mp hlt
    have h3 : 0 ≤ (α * β) * (1 - (ca * cb + sa * sb)) :=
      mul_nonneg (mul_nonneg hα0 hβ0) (sub_nonneg.mpr hdot)
    have h5 : 0 ≤ (α + β) * (1 - (α + β)) :=
      mul_nonneg (add_nonneg hα0 hβ0) (sub_pos.mpr hlt).le
    linarith
  exact ⟨α, β, hα0, hβ0, hsum, eC, eS⟩

theorem ad_unit {u1 u2 r : ℤ} (hr : 0 < r) (hn : u1 * u1 + u2 * u2 = r * r) :
    (u1 : ℝ) / (r : ℝ) * ((u1 : ℝ) / (r : ℝ)) + (u2 : ℝ) / (r : ℝ) * ((u2 : ℝ) / (r : ℝ)) = 1 := by
  have hr' : (0 : ℝ) < (r : ℝ) := by exact_mod_cast hr
  have hn' : (u1 : ℝ) * u1 + (u2 : ℝ) * u2 = (r : ℝ) * r := by exact_mod_cast hn
  have e : (u1 : ℝ) / (r : ℝ) * ((u1 : ℝ) / (r : ℝ)) + (u2 : ℝ) / (r : ℝ) * ((u2 : ℝ) / (r : ℝ))
      = ((u1 : ℝ) * u1 + (u2 : ℝ) * u2) / ((r : ℝ) * r) := by
    field_simp
  rw [e, hn']
  exact div_self (mul_pos hr' hr').ne'

theorem ad_cross {u1 u2 v1 v2 ra rb : ℤ} (hra : 0 < ra) (hrb : 0 < rb)
    (h : 0 < u1 * v2 - u2 * v1) :
    0 < (u1 : ℝ) / (ra : ℝ) * ((v2 : ℝ) / (rb : ℝ)) - (u2 : ℝ) / (ra : ℝ) * ((v1 : ℝ) / (rb : ℝ)) := by
  have hra' : (0 : ℝ) < (ra : ℝ) := by exact_mod_cast hra
  have hrb' : (0 : ℝ) < (rb : ℝ) := by exact_mod_cast hrb
  have h' : (0 : ℝ) < (u1 : ℝ) * v2 - (u2 : ℝ) * v1 := by exact_mod_cast h
  have e : (u1 : ℝ) / (ra : ℝ) * ((v2 : ℝ) / (rb : ℝ)) - (u2 : ℝ) / (ra : ℝ) * ((v1 : ℝ) / (rb : ℝ))
      = ((u1 : ℝ) * v2 - (u2 : ℝ) * v1) / ((ra : ℝ) * rb) := by
    field_simp
  rw [e]
  exact div_pos h' (mul_pos hra' hrb')

/-- `InBin` from the two cross products with the end directions of the bin. -/
theorem ad_inBin {ua ub : ℤ × ℤ} {ra rb : ℤ} {C S : ℝ} (hra : 0 < ra) (hrb : 0 < rb)
    (hna : ua.1 * ua.1 + ua.2 * ua.2 = ra * ra) (hnb : ub.1 * ub.1 + ub.2 * ub.2 = rb * rb)
    (hx : 0 < ua.1 * ub.2 - ua.2 * ub.1) (hCS : C * C + S * S = 1)
    (h1 : 0 ≤ (ua.1 : ℝ) * S - (ua.2 : ℝ) * C) (h2 : 0 ≤ C * (ub.2 : ℝ) - S * (ub.1 : ℝ)) :
    InBin ua ub ra rb C S := by
  have hra' : (0 : ℝ) < (ra : ℝ) := by exact_mod_cast hra
  have hrb' : (0 : ℝ) < (rb : ℝ) := by exact_mod_cast hrb
  unfold InBin
  refine ad_bin (ad_unit hra hna) (ad_unit hrb hnb) hCS (ad_cross hra hrb hx) ?_ ?_
  · have e : C * ((ub.2 : ℝ) / (rb : ℝ)) - S * ((ub.1 : ℝ) / (rb : ℝ))
        = (C * (ub.2 : ℝ) - S * (ub.1 : ℝ)) / (rb : ℝ) := by ring
    rw [e]; exact div_nonneg h2 hrb'.le
  · have e : (ua.1 : ℝ) / (ra : ℝ) * S - (ua.2 : ℝ) / (ra : ℝ) * C
        = ((ua.1 : ℝ) * S - (ua.2 : ℝ) * C) / (ra : ℝ) := by ring
    rw [e]; exact div_nonneg h1 hra'.le

/-! ### A range of bins of the grid -/

/-- One bin of the grid from the two cross products. -/
theorem ad_one {geo : Geo} (hG : GeoOK geo) {C S : ℝ} (hCS : C * C + S * S = 1) {a : ℕ}
    (ha : a < geo.K)
    (h1 : 0 ≤ ((geo.U.getD a (1, 0)).1 : ℝ) * S - ((geo.U.getD a (1, 0)).2 : ℝ) * C)
    (h2 : 0 ≤ C * ((geo.U.getD (a + 1) (1, 0)).2 : ℝ) - S * ((geo.U.getD (a + 1) (1, 0)).1 : ℝ)) :
    InBin (geo.U.getD a (1, 0)) (geo.U.getD (a + 1) (1, 0)) (geo.R.getD a 1)
      (geo.R.getD (a + 1) 1) C S :=
  ad_inBin (hG.R_pos a (by omega)) (hG.R_pos (a + 1) (by omega)) (hG.U_norm a (by omega))
    (hG.U_norm (a + 1) (by omega)) (ad_mkInner_pos (hG.inner a ha)) hCS h1 h2

/-- A unit vector between the directions `lo` and `lo + n + 1` of the grid lies in one of the
bins `lo, ..., lo + n`. -/
theorem ad_range {geo : Geo} (hG : GeoOK geo) {C S : ℝ} (hCS : C * C + S * S = 1) :
    ∀ (n lo : ℕ), lo + n < geo.K →
      0 ≤ ((geo.U.getD lo (1, 0)).1 : ℝ) * S - ((geo.U.getD lo (1, 0)).2 : ℝ) * C →
      0 ≤ C * ((geo.U.getD (lo + n + 1) (1, 0)).2 : ℝ)
        - S * ((geo.U.getD (lo + n + 1) (1, 0)).1 : ℝ) →
      ∃ a, lo ≤ a ∧ a ≤ lo + n ∧
        InBin (geo.U.getD a (1, 0)) (geo.U.getD (a + 1) (1, 0)) (geo.R.getD a 1)
          (geo.R.getD (a + 1) 1) C S := by
  intro n
  induction n with
  | zero =>
    intro lo hlo h1 h2
    exact ⟨lo, le_rfl, le_rfl, ad_one hG hCS (by omega) h1 h2⟩
  | succ n ih =>
    intro lo hlo h1 h2
    by_cases h : 0 ≤ C * ((geo.U.getD (lo + 1) (1, 0)).2 : ℝ)
        - S * ((geo.U.getD (lo + 1) (1, 0)).1 : ℝ)
    · exact ⟨lo, le_rfl, by omega, ad_one hG hCS (by omega) h1 h⟩
    · have h' : 0 ≤ ((geo.U.getD (lo + 1) (1, 0)).1 : ℝ) * S
          - ((geo.U.getD (lo + 1) (1, 0)).2 : ℝ) * C := by
        have := not_le.mp h
        linarith
      have e : lo + 1 + n + 1 = lo + (n + 1) + 1 := by omega
      obtain ⟨a, ha1, ha2, hin⟩ := ih (lo + 1) (by omega) h' (by rw [e]; exact h2)
      exact ⟨a, by omega, by omega, hin⟩

/-! ### The lines `RBINS` -/

/-- The tile `i` keeps a bin that contains its direction. -/
theorem ad_bins {geo : Geo} (hG : GeoOK geo) {tiles : Array Nat}
    {rbins : List (Int × Int × Int)} {rhalf : List (Int × Int × Int × Int)}
    {asg : List (Nat × (Int × Int) × (Int × Int))} {dir : ℕ → ℝ × ℝ}
    (hasg : ∀ e ∈ asg, CellHas e.2.1 e.2.2 (dir e.1))
    (hb : binsAdmit2 ⟨geo.K, geo.U, tiles, rbins, rhalf⟩ asg = true)
    {i : ℕ} {C S : ℝ} (hC : 0 ≤ C) (hS : 0 ≤ S) (hCS : C * C + S * S = 1)
    (hd : (C, S) = dir (tiles.getD i 0)) :
    ∃ a, a < geo.K ∧ keepBin rbins i a = true ∧
      InBin (geo.U.getD a (1, 0)) (geo.U.getD (a + 1) (1, 0)) (geo.R.getD a 1)
        (geo.R.getD (a + 1) 1) C S := by
  by_cases hany : (rbins.any fun r => r.1 == (i : Int)) = true
  · rw [List.any_eq_true] at hany
    obtain ⟨r, hr, hri⟩ := hany
    have hri' : r.1 = (i : Int) := by simpa using hri
    unfold binsAdmit2 at hb
    rw [List.all_eq_true] at hb
    have hbr := hb r hr
    dsimp only at hbr
    split at hbr
    · cases hbr
    · rename_i e hfind
      have hemem : e ∈ asg := List.mem_of_find?_eq_some hfind
      have he1 : e.1 = tiles.getD i 0 := by
        have h0 := List.find?_some hfind
        have h' : e.1 = tiles.getD r.1.toNat 0 := by simpa using h0
        rw [h', hri']
        rfl
      rw [List.any_eq_true] at hbr
      obtain ⟨r', hr', hrr⟩ := hbr
      rw [Bool.and_eq_true] at hrr
      obtain ⟨hr1, hrange⟩ := hrr
      have hr1' : r'.1 = (i : Int) := by
        rw [← hri']
        simpa using hr1
      unfold rangeHas at hrange
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hrange
      obtain ⟨⟨⟨⟨hlo0, hlohi⟩, hhiK⟩, hx⟩, hy⟩ := hrange
      have hhiK' : r'.2.2 < (geo.K : ℤ) := hhiK
      have hcell := hasg e hemem
      rw [he1, ← hd] at hcell
      unfold CellHas at hcell
      obtain ⟨hx1, hx2, hxne, hy1, hy2, hyne, hcx, hcy⟩ := hcell
      dsimp only at hcx hcy
      -- natural numbers for the range
      obtain ⟨lo, hlo⟩ : ∃ lo : ℕ, r'.2.1 = (lo : ℤ) := ⟨r'.2.1.toNat, by omega⟩
      obtain ⟨hi, hhi⟩ : ∃ hi : ℕ, r'.2.2 = (hi : ℤ) := ⟨r'.2.2.toNat, by omega⟩
      have elo : r'.2.1.toNat = lo := by omega
      have ehi : r'.2.2.toNat = hi := by omega
      rw [elo] at hx
      rw [ehi] at hy
      have hlohi' : lo ≤ hi := by omega
      have hhiK'' : hi < geo.K := by omega
      have hUlo := hG.U_nonneg lo (by omega)
      have hUhi := hG.U_nonneg (hi + 1) (by omega)
      have hxr : (0 : ℝ) ≤ ((geo.U.getD lo (1, 0)).1 : ℝ) * (e.2.1.2 : ℝ)
          - ((geo.U.getD lo (1, 0)).2 : ℝ) * (e.2.1.1 : ℝ) := by
        have h0 := hx
        unfold crossI at h0
        exact_mod_cast h0
      have hyr : (0 : ℝ) ≤ (e.2.2.1 : ℝ) * ((geo.U.getD (hi + 1) (1, 0)).2 : ℝ)
          - (e.2.2.2 : ℝ) * ((geo.U.getD (hi + 1) (1, 0)).1 : ℝ) := by
        have h0 := hy
        unfold crossI at h0
        exact_mod_cast h0
      have h1 : 0 ≤ ((geo.U.getD lo (1, 0)).1 : ℝ) * S - ((geo.U.getD lo (1, 0)).2 : ℝ) * C :=
        ad_trans (by exact_mod_cast hUlo.1) (by exact_mod_cast hUlo.2) (by exact_mod_cast hx1)
          (by exact_mod_cast hx2) hC hS (ad_ne hxne) hxr hcx
      have h2 : 0 ≤ C * ((geo.U.getD (hi + 1) (1, 0)).2 : ℝ)
          - S * ((geo.U.getD (hi + 1) (1, 0)).1 : ℝ) :=
        ad_trans hC hS (by exact_mod_cast hy1) (by exact_mod_cast hy2)
          (by exact_mod_cast hUhi.1) (by exact_mod_cast hUhi.2) (ad_ne hyne) hcy hyr
      have e2 : lo + (hi - lo) + 1 = hi + 1 := by omega
      obtain ⟨a, ha1, ha2, hin⟩ := ad_range hG hCS (hi - lo) lo (by omega) h1
        (by rw [e2]; exact h2)
      refine ⟨a, by omega, ?_, hin⟩
      unfold keepBin
      rw [Bool.or_eq_true]
      right
      rw [List.any_eq_true]
      refine ⟨r', hr', ?_⟩
      simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq]
      exact ⟨⟨hr1', by omega⟩, by omega⟩
  · have hno : (rbins.any fun r => r.1 == (i : Int)) = false := (Bool.not_eq_true _).mp hany
    obtain ⟨a, ha, hin⟩ := hG.cover C S hC hS hCS
    refine ⟨a, ha, ?_, hin⟩
    unfold keepBin
    rw [hno]
    rfl

/-! ### The lines `RHALF` -/

theorem ad_idx {m n : ℕ} (h : m < n) : idx? (Int.ofNat m) n = some m := by
  unfold idx?
  have h1 : (decide (0 ≤ Int.ofNat m) && decide (Int.ofNat m < (n : Int))) = true := by
    rw [Bool.and_eq_true, decide_eq_true_eq, decide_eq_true_eq]
    exact ⟨Int.natCast_nonneg m, Int.ofNat_lt.mpr h⟩
  rw [h1]
  rfl

theorem viewAdmit_sound {tc : TCert} {ctx : Ctx} (hctx : mkCtx tc.cert = .ok ctx)
    {atoms : List (Int × Int × Int × Int)} {asg : List (Nat × (Int × Int) × (Int × Int))}
    {dir : ℕ → ℝ × ℝ} {pos : ℕ → ℝ × ℝ}
    (hdir : ∀ m, 0 ≤ (dir m).1 ∧ 0 ≤ (dir m).2 ∧
      (dir m).1 * (dir m).1 + (dir m).2 * (dir m).2 = 1)
    (hasg : ∀ e ∈ asg, CellHas e.2.1 e.2.2 (dir e.1))
    (hadm : viewAdmit atoms (famBits 30 pos atoms) asg (viewD tc) = true)
    {ang : ℕ → ℝ} {pc : ℕ → ℝ × ℝ}
    (hang : ∀ i, i < ctx.tiles.size →
      (Real.cos (ang i), Real.sin (ang i)) = dir (ctx.tiles.getD i 0))
    (hpc : ∀ i, i < ctx.tiles.size → pc i = pos (ctx.tiles.getD i 0))
    (hlt : ∀ i, i < ctx.tiles.size → ctx.tiles.getD i 0 < 30) :
    BinsOK ctx.geo ctx.tiles.size tc.rbins ang ∧ HalfOK ctx.tiles.size tc.rhalf pc := by
  have hv : viewD tc = ⟨ctx.geo.K, ctx.geo.U, ctx.tiles, tc.rbins, tc.rhalf⟩ := by
    unfold viewD
    rw [hctx]
  have hG : GeoOK ctx.geo := mkGeo_ok (mkCtx_ok hctx).geo
  unfold viewAdmit at hadm
  rw [Bool.and_eq_true] at hadm
  obtain ⟨hb, hh⟩ := hadm
  rw [hv] at hb hh
  refine ⟨?_, ?_⟩
  · intro i hi
    obtain ⟨hC, hS, hCS⟩ := hdir (ctx.tiles.getD i 0)
    rw [← hang i hi] at hC hS hCS
    exact ad_bins hG hasg hb (C := Real.cos (ang i)) (S := Real.sin (ang i)) hC hS hCS
      (hang i hi)
  · intro r hr i hidx
    rw [List.all_eq_true] at hh
    have h1 : HalfLineOK 30 pos _ := halfAdmit_famBits atoms _ (hh r hr)
    unfold idx? at hidx
    split at hidx
    · rename_i hc
      have hi' : r.1.toNat = i := Option.some.inj hidx
      have hc' : 0 ≤ r.1 ∧ r.1 < (ctx.tiles.size : ℤ) := by simpa using hc
      have hilt : i < ctx.tiles.size := by omega
      have h2 := h1 (ctx.tiles.getD i 0) (by
        show idx? (Int.ofNat (ctx.tiles.getD r.1.toNat 0)) 30 = some (ctx.tiles.getD i 0)
        rw [hi']
        exact ad_idx (hlt i hilt))
      rw [hpc i hilt]
      exact h2
    · cases hidx

end Sq26.Tree
