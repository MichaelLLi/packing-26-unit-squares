import Sq26Lean.Checker.Defs

/-!
Soundness of the checker, part E (helper 5): the angle grid.

If `mkGeo grid = .ok geo`, the grid lines `t = p/q` run from 0 to 1 and increase, so the
directions `U = (q² - p², 2pq)` with `R = q² + p²` are unit vectors `U/R` in the closed first
quadrant, from `(1, 0)` to `(0, 1)`, every bin has an accepted inner shape, and every unit vector
of the closed first quadrant lies in a bin.
-/

namespace SqCheck

/-- What the soundness proof needs from the grid data. -/
structure GeoOK (geo : Geo) : Prop where
  inner_size : geo.inner.size = geo.K
  R_pos : ∀ a, a ≤ geo.K → 0 < geo.R.getD a 1
  U_nonneg : ∀ a, a ≤ geo.K → 0 ≤ (geo.U.getD a (1, 0)).1 ∧ 0 ≤ (geo.U.getD a (1, 0)).2
  U_norm : ∀ a, a ≤ geo.K →
    (geo.U.getD a (1, 0)).1 * (geo.U.getD a (1, 0)).1
      + (geo.U.getD a (1, 0)).2 * (geo.U.getD a (1, 0)).2 = geo.R.getD a 1 * geo.R.getD a 1
  inner : ∀ a, a < geo.K →
    mkInner (geo.U.getD a (1, 0)) (geo.U.getD (a + 1) (1, 0)) (geo.R.getD a 1)
      (geo.R.getD (a + 1) 1) = .ok (geo.inner.getD a default)
  cover : ∀ C S : ℝ, 0 ≤ C → 0 ≤ S → C * C + S * S = 1 →
    ∃ a, a < geo.K ∧
      InBin (geo.U.getD a (1, 0)) (geo.U.getD (a + 1) (1, 0)) (geo.R.getD a 1)
        (geo.R.getD (a + 1) 1) C S

/-! ### `mkInner` and `mkInners` -/

/-- An accepted bin has positive cross and dot product of its end directions. -/
private theorem grid_mkInner_pos {ua ub : Int × Int} {ra rb : Int} {I : Inner}
    (h : mkInner ua ub ra rb = .ok I) :
    0 < ua.1 * ub.2 - ua.2 * ub.1 ∧ 0 < ua.1 * ub.1 + ua.2 * ub.2 := by
  unfold mkInner at h
  dsimp only at h
  split at h
  · cases h
  · rename_i hsc
    simpa using hsc

private theorem grid_mkInners (U : Array (Int × Int)) (R : Array Int) :
    ∀ (n a : Nat) (is : List Inner), mkInners U R n a = .ok is →
      is.length = n ∧ ∀ j, j < n →
        mkInner (U.getD (a + j) (1, 0)) (U.getD (a + j + 1) (1, 0)) (R.getD (a + j) 1)
          (R.getD (a + j + 1) 1) = .ok (is.toArray.getD j default) := by
  intro n
  induction n with
  | zero =>
    intro a is h
    rw [mkInners] at h
    cases h
    exact ⟨rfl, fun j hj => absurd hj (Nat.not_lt_zero j)⟩
  | succ n ih =>
    intro a is h
    rw [mkInners] at h
    split at h
    · cases h
    · rename_i i hi
      split at h
      · cases h
      · rename_i is' his'
        cases h
        obtain ⟨hl, hj⟩ := ih (a + 1) is' his'
        refine ⟨by simp [hl], ?_⟩
        intro j hj'
        cases j with
        | zero => simpa using hi
        | succ j =>
          have := hj j (Nat.lt_of_succ_lt_succ hj')
          have e1 : a + (j + 1) = a + 1 + j := by omega
          rw [e1]
          simpa using this

/-! ### The list of grid lines -/

private theorem grid_tLt {a b : Int × Int} (ha : a.2 ≠ 0) (hb : b.2 ≠ 0) (h : tLt a b = true) :
    (a.1 : ℝ) / (a.2 : ℝ) < (b.1 : ℝ) / (b.2 : ℝ) := by
  have h' : a.1 * a.2 * (b.2 * b.2) < b.1 * b.2 * (a.2 * a.2) := by simpa [tLt] using h
  have hr : (a.1 : ℝ) * a.2 * (b.2 * b.2) < b.1 * b.2 * (a.2 * a.2) := by exact_mod_cast h'
  have ha' : (a.2 : ℝ) ≠ 0 := by exact_mod_cast ha
  have hb' : (b.2 : ℝ) ≠ 0 := by exact_mod_cast hb
  have hpos : 0 < (a.2 : ℝ) * a.2 * (b.2 * b.2) :=
    mul_pos (mul_self_pos.mpr ha') (mul_self_pos.mpr hb')
  have key : ((b.1 : ℝ) / b.2 - a.1 / a.2) * (a.2 * a.2 * (b.2 * b.2))
      = b.1 * b.2 * (a.2 * a.2) - a.1 * a.2 * (b.2 * b.2) := by
    field_simp
  have h2 : 0 < ((b.1 : ℝ) / b.2 - a.1 / a.2) * (a.2 * a.2 * (b.2 * b.2)) := by
    rw [key]; linarith
  have h3 : 0 < (b.1 : ℝ) / b.2 - a.1 / a.2 := by
    by_contra hneg
    have := mul_nonpos_of_nonpos_of_nonneg (not_lt.mp hneg) hpos.le
    linarith
  linarith

private theorem grid_pairwise : ∀ (l : List (Int × Int)), increasing l = true →
    (∀ g ∈ l, g.2 ≠ 0) →
    l.Pairwise (fun a b => (a.1 : ℝ) / (a.2 : ℝ) < (b.1 : ℝ) / (b.2 : ℝ))
  | [], _, _ => List.Pairwise.nil
  | [_], _, _ => List.pairwise_singleton _ _
  | a :: b :: rest, h, hd => by
    have h' : tLt a b = true ∧ increasing (b :: rest) = true := by
      simpa [increasing] using h
    have ih := grid_pairwise (b :: rest) h'.2 (fun g hg => hd g (List.mem_cons_of_mem _ hg))
    have hab := grid_tLt (hd a (by simp)) (hd b (by simp)) h'.1
    refine List.Pairwise.cons ?_ ih
    intro c hc
    rcases List.mem_cons.mp hc with rfl | hc
    · exact hab
    · exact lt_trans hab (List.rel_of_pairwise_cons ih hc)

private theorem grid_ends {grid : List (Int × Int)} {g0 gK : Int × Int}
    (hg0 : grid.head? = some g0) (hgK : grid.getLast? = some gK) :
    ∃ (_ : 0 < grid.length), grid[0]? = some g0 ∧ grid[grid.length - 1]? = some gK := by
  have h1 : grid[0]? = some g0 := by rw [← List.head?_eq_getElem?]; exact hg0
  have h2 : grid[grid.length - 1]? = some gK := by rw [← List.getLast?_eq_getElem?]; exact hgK
  obtain ⟨hpos, -⟩ := List.getElem?_eq_some_iff.mp h1
  exact ⟨hpos, h1, h2⟩

/-- Every grid line lies in `[0, 1]`. -/
private theorem grid_entry {grid : List (Int × Int)} (hden : ∀ g ∈ grid, g.2 ≠ 0)
    (hinc : increasing grid = true) {g0 gK : Int × Int}
    (hg0 : grid.head? = some g0) (hgK : grid.getLast? = some gK)
    (h0 : g0.1 = 0) (hK : gK.1 = gK.2) (a : Nat) (ha : a < grid.length) :
    0 ≤ ((grid[a]).1 : ℝ) / ((grid[a]).2 : ℝ) ∧ ((grid[a]).1 : ℝ) / ((grid[a]).2 : ℝ) ≤ 1 := by
  have hpw := List.pairwise_iff_getElem.mp (grid_pairwise grid hinc hden)
  obtain ⟨hpos, e0, eK⟩ := grid_ends hg0 hgK
  obtain ⟨_, e0⟩ := List.getElem?_eq_some_iff.mp e0
  obtain ⟨hK', eK⟩ := List.getElem?_eq_some_iff.mp eK
  have t0 : ((grid[0]).1 : ℝ) / ((grid[0]).2 : ℝ) = 0 := by rw [e0, h0]; simp
  have tK : ((grid[grid.length - 1]).1 : ℝ) / ((grid[grid.length - 1]).2 : ℝ) = 1 := by
    have hne : (gK.2 : ℝ) ≠ 0 := by
      have := hden gK (eK ▸ List.getElem_mem hK')
      exact_mod_cast this
    rw [eK, hK]
    exact div_self hne
  constructor
  · rcases Nat.eq_zero_or_pos a with rfl | hapos
    · exact t0.ge
    · have : ((grid[0]).1 : ℝ) / ((grid[0]).2 : ℝ) < ((grid[a]).1 : ℝ) / ((grid[a]).2 : ℝ) :=
        hpw 0 a hpos ha hapos
      linarith
  · rcases Nat.lt_or_ge a (grid.length - 1) with hlt | hge
    · have : ((grid[a]).1 : ℝ) / ((grid[a]).2 : ℝ)
          < ((grid[grid.length - 1]).1 : ℝ) / ((grid[grid.length - 1]).2 : ℝ) :=
        hpw a (grid.length - 1) ha hK' hlt
      linarith
    · have e : a = grid.length - 1 := by omega
      subst e
      exact tK.le

private theorem grid_getD {α β : Type} (f : α → β) (l : List α) (d : β) (a : Nat)
    (ha : a < l.length) : (l.map f).toArray.getD a d = f l[a] := by
  simp [Array.getD, ha]

private theorem grid_nonneg {p q : ℤ} (hq : q ≠ 0) (h0 : 0 ≤ (p : ℝ) / (q : ℝ))
    (h1 : (p : ℝ) / (q : ℝ) ≤ 1) : 0 ≤ q * q - p * p ∧ 0 ≤ 2 * p * q := by
  have hq' : (q : ℝ) ≠ 0 := by exact_mod_cast hq
  obtain ⟨t, ht, ht0, ht1⟩ : ∃ t : ℝ, (p : ℝ) = t * q ∧ 0 ≤ t ∧ t ≤ 1 :=
    ⟨(p : ℝ) / q, (div_mul_cancel₀ _ hq').symm, h0, h1⟩
  have hqq : 0 ≤ (q : ℝ) * q := mul_self_nonneg _
  have htt : 0 ≤ 1 - t * t := by
    have := mul_nonneg ht0 (sub_nonneg.mpr ht1)
    linarith
  constructor
  · have e1 : (q : ℝ) * q - p * p = (q * q) * (1 - t * t) := by rw [ht]; ring
    have : (0 : ℝ) ≤ (q : ℝ) * q - p * p := by rw [e1]; exact mul_nonneg hqq htt
    exact_mod_cast this
  · have e1 : 2 * (p : ℝ) * q = 2 * t * (q * q) := by rw [ht]; ring
    have : (0 : ℝ) ≤ 2 * (p : ℝ) * q := by
      rw [e1]; exact mul_nonneg (mul_nonneg (by norm_num) ht0) hqq
    exact_mod_cast this

/-! ### Real arithmetic of one bin -/

private theorem grid_ivt (c : ℕ → ℝ) (C : ℝ) : ∀ n : ℕ, C ≤ c 0 → c (n + 1) ≤ C →
    ∃ a, a < n + 1 ∧ c (a + 1) ≤ C ∧ C ≤ c a := by
  intro n
  induction n with
  | zero => intro h0 h1; exact ⟨0, Nat.zero_lt_one, h1, h0⟩
  | succ n ih =>
    intro h0 h1
    by_cases hn : c (n + 1) ≤ C
    · obtain ⟨a, ha, h⟩ := ih h0 hn
      exact ⟨a, Nat.lt_succ_of_lt ha, h⟩
    · exact ⟨n + 1, Nat.lt_succ_self _, h1, (not_le.mp hn).le⟩

private theorem grid_bin {ca sa cb sb C S : ℝ} (hca : 0 ≤ ca) (hsa : 0 ≤ sa) (hcb : 0 ≤ cb)
    (hsb : 0 ≤ sb) (ha : ca * ca + sa * sa = 1) (hb : cb * cb + sb * sb = 1)
    (hC : 0 ≤ C) (hS : 0 ≤ S) (hCS : C * C + S * S = 1)
    (h1 : cb ≤ C) (h2 : C ≤ ca) (hd : 0 < ca * sb - sa * cb) :
    ∃ α β : ℝ, 0 ≤ α ∧ 0 ≤ β ∧ 1 ≤ α + β ∧ C = α * ca + β * cb ∧ S = α * sa + β * sb := by
  have hsaS : sa ≤ S := by
    by_contra hlt
    have hlt := not_le.mp hlt
    have := mul_pos (sub_pos.mpr hlt) (by linarith : 0 < sa + S)
    have := mul_nonneg (sub_nonneg.mpr h2) (add_nonneg hC hca)
    linarith
  have hSsb : S ≤ sb := by
    by_contra hlt
    have hlt := not_le.mp hlt
    have := mul_pos (sub_pos.mpr hlt) (by linarith : 0 < S + sb)
    have := mul_nonneg (sub_nonneg.mpr h1) (add_nonneg hC hcb)
    linarith
  have hd' : ca * sb - sa * cb ≠ 0 := ne_of_gt hd
  have hnα : 0 ≤ C * sb - S * cb := by
    have e1 := mul_le_mul_of_nonneg_right h1 hsb
    have e2 := mul_le_mul_of_nonneg_left hSsb hcb
    linarith
  have hnβ : 0 ≤ ca * S - sa * C := by
    have e1 := mul_le_mul_of_nonneg_left hsaS hca
    have e2 := mul_le_mul_of_nonneg_right h2 hsa
    linarith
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

private theorem grid_cover_seq (K : ℕ) (c s : ℕ → ℝ) (hK : 1 ≤ K)
    (hc : ∀ a, a ≤ K → 0 ≤ c a) (hs : ∀ a, a ≤ K → 0 ≤ s a)
    (hu : ∀ a, a ≤ K → c a * c a + s a * s a = 1)
    (h0 : c 0 = 1) (hKc : c K = 0)
    (hd : ∀ a, a < K → 0 < c a * s (a + 1) - s a * c (a + 1))
    (C S : ℝ) (hC : 0 ≤ C) (hS : 0 ≤ S) (hCS : C * C + S * S = 1) :
    ∃ a, a < K ∧ ∃ α β : ℝ, 0 ≤ α ∧ 0 ≤ β ∧ 1 ≤ α + β ∧
      C = α * c a + β * c (a + 1) ∧ S = α * s a + β * s (a + 1) := by
  obtain ⟨n, rfl⟩ : ∃ n, K = n + 1 := ⟨K - 1, by omega⟩
  have hC1 : C ≤ 1 := by
    by_contra hlt
    have hlt := not_le.mp hlt
    have := mul_pos (sub_pos.mpr hlt) (sub_pos.mpr hlt)
    have := mul_self_nonneg S
    linarith
  obtain ⟨a, ha, h1, h2⟩ := grid_ivt c C n (by rw [h0]; exact hC1) (by rw [hKc]; exact hC)
  exact ⟨a, ha, grid_bin (hc a (by omega)) (hs a (by omega)) (hc (a + 1) (by omega))
    (hs (a + 1) (by omega)) (hu a (by omega)) (hu (a + 1) (by omega)) hC hS hCS h1 h2 (hd a ha)⟩

private theorem grid_unit {u1 u2 r : ℤ} (hr : 0 < r) (hn : u1 * u1 + u2 * u2 = r * r) :
    (u1 : ℝ) / (r : ℝ) * ((u1 : ℝ) / (r : ℝ)) + (u2 : ℝ) / (r : ℝ) * ((u2 : ℝ) / (r : ℝ)) = 1 := by
  have hr' : (0 : ℝ) < (r : ℝ) := by exact_mod_cast hr
  have hn' : (u1 : ℝ) * u1 + (u2 : ℝ) * u2 = (r : ℝ) * r := by exact_mod_cast hn
  have e : (u1 : ℝ) / (r : ℝ) * ((u1 : ℝ) / (r : ℝ)) + (u2 : ℝ) / (r : ℝ) * ((u2 : ℝ) / (r : ℝ))
      = ((u1 : ℝ) * u1 + (u2 : ℝ) * u2) / ((r : ℝ) * r) := by
    field_simp
  rw [e, hn']
  exact div_self (mul_pos hr' hr').ne'

private theorem grid_cross {u1 u2 v1 v2 ra rb : ℤ} (hra : 0 < ra) (hrb : 0 < rb)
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

/-! ### Assembly -/

private theorem grid_geoOK (K : ℕ) (U : Array (Int × Int)) (R : Array Int) (is : List Inner)
    (hK : 1 ≤ K)
    (hE : ∀ a, a ≤ K → ∃ p q : ℤ, q ≠ 0 ∧ 0 ≤ (p : ℝ) / (q : ℝ) ∧ (p : ℝ) / (q : ℝ) ≤ 1 ∧
      U.getD a (1, 0) = (q * q - p * p, 2 * p * q) ∧ R.getD a 1 = q * q + p * p)
    (h0 : (U.getD 0 (1, 0)).1 = R.getD 0 1) (hKz : (U.getD K (1, 0)).1 = 0)
    (his : mkInners U R K 0 = .ok is) :
    GeoOK { K := K, U := U, R := R, inner := is.toArray } := by
  have hRpos : ∀ a, a ≤ K → 0 < R.getD a 1 := by
    intro a ha
    obtain ⟨p, q, hq, -, -, -, eR⟩ := hE a ha
    rw [eR]
    have := mul_self_pos.mpr hq
    have := mul_self_nonneg p
    linarith
  have hUnn : ∀ a, a ≤ K → 0 ≤ (U.getD a (1, 0)).1 ∧ 0 ≤ (U.getD a (1, 0)).2 := by
    intro a ha
    obtain ⟨p, q, hq, ht0, ht1, eU, -⟩ := hE a ha
    rw [eU]
    exact grid_nonneg hq ht0 ht1
  have hUnorm : ∀ a, a ≤ K →
      (U.getD a (1, 0)).1 * (U.getD a (1, 0)).1 + (U.getD a (1, 0)).2 * (U.getD a (1, 0)).2
        = R.getD a 1 * R.getD a 1 := by
    intro a ha
    obtain ⟨p, q, -, -, -, eU, eR⟩ := hE a ha
    rw [eU, eR]
    show (q * q - p * p) * (q * q - p * p) + 2 * p * q * (2 * p * q)
      = (q * q + p * p) * (q * q + p * p)
    ring
  obtain ⟨hlen, hin⟩ := grid_mkInners U R K 0 is his
  have hin' : ∀ a, a < K → mkInner (U.getD a (1, 0)) (U.getD (a + 1) (1, 0)) (R.getD a 1)
      (R.getD (a + 1) 1) = .ok (is.toArray.getD a default) := by
    intro a ha
    have := hin a ha
    rw [Nat.zero_add] at this
    exact this
  have hRr : ∀ a, a ≤ K → (0 : ℝ) < ((R.getD a 1 : ℤ) : ℝ) := by
    intro a ha
    exact_mod_cast hRpos a ha
  refine ⟨?_, hRpos, hUnn, hUnorm, hin', ?_⟩
  · show is.toArray.size = K
    rw [List.size_toArray]; exact hlen
  · intro C S hC hS hCS
    show ∃ a, a < K ∧ InBin (U.getD a (1, 0)) (U.getD (a + 1) (1, 0)) (R.getD a 1)
      (R.getD (a + 1) 1) C S
    obtain ⟨a, ha, α, β, hα, hβ, hsum, eC, eS⟩ := grid_cover_seq K
      (fun a => ((U.getD a (1, 0)).1 : ℝ) / ((R.getD a 1 : ℤ) : ℝ))
      (fun a => ((U.getD a (1, 0)).2 : ℝ) / ((R.getD a 1 : ℤ) : ℝ)) hK
      (fun a ha => div_nonneg (by exact_mod_cast (hUnn a ha).1) (hRr a ha).le)
      (fun a ha => div_nonneg (by exact_mod_cast (hUnn a ha).2) (hRr a ha).le)
      (fun a ha => grid_unit (hRpos a ha) (hUnorm a ha))
      (by
        show ((U.getD 0 (1, 0)).1 : ℝ) / ((R.getD 0 1 : ℤ) : ℝ) = 1
        rw [h0]; exact div_self (hRr 0 (Nat.zero_le _)).ne')
      (by
        show ((U.getD K (1, 0)).1 : ℝ) / ((R.getD K 1 : ℤ) : ℝ) = 0
        rw [hKz]; simp)
      (fun a ha => grid_cross (hRpos a (by omega)) (hRpos (a + 1) (by omega))
        (grid_mkInner_pos (hin' a ha)).1)
      C S hC hS hCS
    refine ⟨a, ha, ?_⟩
    unfold InBin
    exact ⟨α, β, hα, hβ, hsum, eC, eS⟩

theorem mkGeo_ok {grid : List (Int × Int)} {geo : Geo} (h : mkGeo grid = .ok geo) : GeoOK geo := by
  unfold mkGeo at h
  split at h
  · cases h
  rename_i hlen
  split at h
  · cases h
  rename_i hden
  split at h
  · rename_i g0 gK hg0 hgK
    split at h
    · cases h
    rename_i h01
    split at h
    · cases h
    rename_i hinc
    dsimp only at h
    split at h
    · cases h
    rename_i is his
    cases h
    have hlen' : 2 ≤ grid.length := Nat.le_of_not_lt hlen
    have hall : (grid.all fun g => g.2 != 0) = true := by
      cases hb : (grid.all fun g => g.2 != 0) with
      | true => rfl
      | false => rw [hb] at hden; exact absurd rfl hden
    have hden' : ∀ g ∈ grid, g.2 ≠ 0 := by
      intro g hg
      have := List.all_eq_true.mp hall g hg
      simpa using this
    have h01' : g0.1 = 0 ∧ gK.1 = gK.2 := by simpa using h01
    have hinc' : increasing grid = true := by simpa using hinc
    have hent := grid_entry hden' hinc' hg0 hgK h01'.1 h01'.2
    obtain ⟨hpos, e0, eK⟩ := grid_ends hg0 hgK
    obtain ⟨_, e0⟩ := List.getElem?_eq_some_iff.mp e0
    obtain ⟨hK', eK⟩ := List.getElem?_eq_some_iff.mp eK
    refine grid_geoOK (grid.length - 1) _ _ is (by omega) ?_ ?_ ?_ his
    · intro a ha
      have ha' : a < grid.length := by omega
      exact ⟨(grid[a]).1, (grid[a]).2, hden' _ (List.getElem_mem ha'), (hent a ha').1,
        (hent a ha').2, grid_getD _ grid _ a ha', grid_getD _ grid _ a ha'⟩
    · rw [grid_getD _ grid _ 0 hpos, grid_getD _ grid _ 0 hpos, e0]
      show g0.2 * g0.2 - g0.1 * g0.1 = g0.2 * g0.2 + g0.1 * g0.1
      rw [h01'.1]; ring
    · rw [grid_getD _ grid _ (grid.length - 1) hK', eK]
      show gK.2 * gK.2 - gK.1 * gK.1 = 0
      rw [h01'.2]; ring
  · cases h

end SqCheck
