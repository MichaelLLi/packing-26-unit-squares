import Sq26Lean.Checker.Defs

/-!
Soundness of the checker, part A (helper 1): normalised points, the cut of a vertex set by a line,
and the wall box.

`cutPoly A B C P = (X, R)`.  Only the two inclusions that the soundness proof uses are stated:
a point of the hull of `P` on the side `A x + B y ≥ C/1024` lies in the hull of `X`, and a point
on the side `≤` lies in the hull of `R`.
-/

namespace SqCheck

/-! ### Normalisation -/

theorem gcd3_dvd (x y d : ℤ) :
    0 ≤ gcd3 x y d ∧ gcd3 x y d ∣ x ∧ gcd3 x y d ∣ y ∧ gcd3 x y d ∣ d := by
  unfold gcd3
  refine ⟨Int.natCast_nonneg _, ?_, ?_, ?_⟩
  · exact Int.natCast_dvd.2 ((Nat.gcd_dvd_left _ _).trans (Nat.gcd_dvd_left _ _))
  · exact Int.natCast_dvd.2 ((Nat.gcd_dvd_left _ _).trans (Nat.gcd_dvd_right _ _))
  · exact Int.natCast_dvd.2 (Nat.gcd_dvd_right _ _)

theorem Pt.norm_eq (p : Pt) :
    p.norm = if gcd3 p.x p.y p.d ≤ 1 then p
      else { x := p.x / gcd3 p.x p.y p.d, y := p.y / gcd3 p.x p.y p.d, d := p.d / gcd3 p.x p.y p.d } :=
  rfl

/-- Normalisation keeps the denominator positive. -/
theorem Pt.norm_d_pos (p : Pt) (hp : 0 < p.d) : 0 < p.norm.d := by
  rw [Pt.norm_eq]
  obtain ⟨h0, -, -, hd⟩ := gcd3_dvd p.x p.y p.d
  split_ifs with h
  · exact hp
  · exact Int.ediv_pos_of_pos_of_dvd hp h0 hd

/-- Normalisation does not change the denoted point. -/
theorem Pt.norm_toR (p : Pt) (hp : 0 < p.d) : p.norm.toR = p.toR := by
  have _ := hp
  rw [Pt.norm_eq]
  obtain ⟨h0, hx, hy, hd⟩ := gcd3_dvd p.x p.y p.d
  split_ifs with h
  · rfl
  · have hg : gcd3 p.x p.y p.d ≠ 0 := by omega
    have hgR : ((gcd3 p.x p.y p.d : ℤ) : ℝ) ≠ 0 := by exact_mod_cast hg
    obtain ⟨x', hx'⟩ := hx
    obtain ⟨y', hy'⟩ := hy
    obtain ⟨d', hd'⟩ := hd
    have e1 : p.x / gcd3 p.x p.y p.d = x' := Int.ediv_eq_of_eq_mul_right hg hx'
    have e2 : p.y / gcd3 p.x p.y p.d = y' := Int.ediv_eq_of_eq_mul_right hg hy'
    have e3 : p.d / gcd3 p.x p.y p.d = d' := Int.ediv_eq_of_eq_mul_right hg hd'
    have rx : (p.x : ℝ) = (gcd3 p.x p.y p.d : ℝ) * (x' : ℝ) := by exact_mod_cast hx'
    have ry : (p.y : ℝ) = (gcd3 p.x p.y p.d : ℝ) * (y' : ℝ) := by exact_mod_cast hy'
    have rd : (p.d : ℝ) = (gcd3 p.x p.y p.d : ℝ) * (d' : ℝ) := by exact_mod_cast hd'
    simp only [Pt.toR, e1, e2, e3]
    rw [rx, ry, rd, mul_div_mul_left _ _ hgR, mul_div_mul_left _ _ hgR]

/-! ### Real geometry: cutting a convex hull by a line -/

/-- The point of the line through `u`, `v` at which a functional with values `gu` at `u` and `gv`
at `v` vanishes. -/
noncomputable def crossR (gu gv : ℝ) (u v : ℝ × ℝ) : ℝ × ℝ :=
  (gv / (gv - gu)) • u + (-gu / (gv - gu)) • v

theorem crossR_fst (gu gv : ℝ) (u v : ℝ × ℝ) :
    (crossR gu gv u v).1 = gv / (gv - gu) * u.1 + (-gu / (gv - gu)) * v.1 := by
  simp [crossR]

theorem crossR_snd (gu gv : ℝ) (u v : ℝ × ℝ) :
    (crossR gu gv u v).2 = gv / (gv - gu) * u.2 + (-gu / (gv - gu)) * v.2 := by
  simp [crossR]

theorem crossR_symm (gu gv : ℝ) (u v : ℝ × ℝ) : crossR gu gv u v = crossR (-gv) (-gu) v u := by
  have e : -gu - -gv = gv - gu := by ring
  unfold crossR
  rw [e, neg_neg, add_comm]

private theorem cross_alg (g0 g1 g2 α β u v1 v2 : ℝ) (h1 : g1 - g0 ≠ 0) (h2 : g2 - g0 ≠ 0)
    (hD : α * g1 + β * g2 - g0 ≠ 0) :
    (α * g1 + β * g2) / (α * g1 + β * g2 - g0) * u
        + (-g0 / (α * g1 + β * g2 - g0)) * (α * v1 + β * v2)
      = (α * (g1 - g0) / (α * g1 + β * g2 - g0)) * (g1 / (g1 - g0) * u + (-g0 / (g1 - g0)) * v1)
        + (β * (g2 - g0) / (α * g1 + β * g2 - g0))
          * (g2 / (g2 - g0) * u + (-g0 / (g2 - g0)) * v2) := by
  field_simp
  ring

private theorem cross_alg2 (gu gv α β u v : ℝ) (h1 : gv ≠ 0) (h2 : gv - gu ≠ 0) :
    α * u + β * v
      = (α * (gv - gu) / gv) * (gv / (gv - gu) * u + (-gu / (gv - gu)) * v)
        + ((α * gu + β * gv) / gv) * v := by
  field_simp
  ring

theorem convex_cross (G : ℝ × ℝ → ℝ)
    (hG : ∀ (α β : ℝ) (x y : ℝ × ℝ), α + β = 1 → G (α • x + β • y) = α * G x + β * G y)
    {H : Set (ℝ × ℝ)} (hH : Convex ℝ H) (u : ℝ × ℝ) (g0 : ℝ) :
    Convex ℝ {v | 0 < G v - g0 ∧ crossR g0 (G v) u v ∈ H} := by
  intro v1 hv1 v2 hv2 α β hα hβ hαβ
  obtain ⟨h1, m1⟩ := hv1
  obtain ⟨h2, m2⟩ := hv2
  have hGv := hG α β v1 v2 hαβ
  have hD : 0 < α * G v1 + β * G v2 - g0 := by
    have e : α * G v1 + β * G v2 - g0 = α * (G v1 - g0) + β * (G v2 - g0) := by
      linear_combination g0 * hαβ
    rw [e]
    rcases hα.eq_or_lt with h | h
    · have hb : β = 1 := by linarith
      rw [← h, hb]; linarith
    · have := mul_pos h h1
      have := mul_nonneg hβ h2.le
      linarith
  refine ⟨by rw [hGv]; exact hD, ?_⟩
  show crossR g0 (G (α • v1 + β • v2)) u (α • v1 + β • v2) ∈ H
  rw [hGv]
  have key : crossR g0 (α * G v1 + β * G v2) u (α • v1 + β • v2)
      = (α * (G v1 - g0) / (α * G v1 + β * G v2 - g0)) • crossR g0 (G v1) u v1
        + (β * (G v2 - g0) / (α * G v1 + β * G v2 - g0)) • crossR g0 (G v2) u v2 := by
    apply Prod.ext
    · simp only [crossR_fst, Prod.fst_add, Prod.smul_fst, smul_eq_mul]
      exact cross_alg _ _ _ _ _ _ _ _ h1.ne' h2.ne' hD.ne'
    · simp only [crossR_snd, Prod.snd_add, Prod.smul_snd, smul_eq_mul]
      exact cross_alg _ _ _ _ _ _ _ _ h1.ne' h2.ne' hD.ne'
  rw [key]
  refine hH m1 m2 (div_nonneg (mul_nonneg hα h1.le) hD.le) (div_nonneg (mul_nonneg hβ h2.le) hD.le) ?_
  field_simp
  linear_combination (-g0) * hαβ

/-- Cutting a convex hull by the half-plane `0 ≤ G`: the part on the non-negative side lies in
any convex set that contains the generators with `0 ≤ G` and the crossing points of the segments
between a generator with `G < 0` and a generator with `0 < G`. -/
theorem hull_cut_real (G : ℝ × ℝ → ℝ)
    (hG : ∀ (α β : ℝ) (x y : ℝ × ℝ), α + β = 1 → G (α • x + β • y) = α * G x + β * G y)
    {s H : Set (ℝ × ℝ)} (hH : Convex ℝ H)
    (h0 : ∀ q ∈ s, 0 ≤ G q → q ∈ H)
    (hx : ∀ p ∈ s, ∀ q ∈ s, G p < 0 → 0 < G q → crossR (G p) (G q) p q ∈ H)
    {c : ℝ × ℝ} (hc : c ∈ convexHull ℝ s) (hGc : 0 ≤ G c) : c ∈ H := by
  have hs : s = {p | p ∈ s ∧ G p < 0} ∪ {q | q ∈ s ∧ 0 ≤ G q} := by
    ext x
    constructor
    · intro hxs
      rcases lt_or_ge (G x) 0 with h | h
      · exact Or.inl ⟨hxs, h⟩
      · exact Or.inr ⟨hxs, h⟩
    · rintro (h | h) <;> exact h.1
  have hconvn : Convex ℝ {x | G x < 0} := by
    intro x hxx y hy α β hα hβ hαβ
    show G (α • x + β • y) < 0
    rw [hG α β x y hαβ]
    have hxx' : G x < 0 := hxx
    have hy' : G y < 0 := hy
    rcases hα.eq_or_lt with h | h
    · have hb : β = 1 := by linarith
      rw [← h, hb]; linarith
    · have := mul_pos h (neg_pos.2 hxx')
      have := mul_nonneg hβ (neg_nonneg.2 hy'.le)
      linarith
  have hconvp : Convex ℝ {x | 0 ≤ G x} := by
    intro x hxx y hy α β hα hβ hαβ
    show 0 ≤ G (α • x + β • y)
    rw [hG α β x y hαβ]
    have hxx' : 0 ≤ G x := hxx
    have hy' : 0 ≤ G y := hy
    have := mul_nonneg hα hxx'
    have := mul_nonneg hβ hy'
    linarith
  have hn_sub : convexHull ℝ {p | p ∈ s ∧ G p < 0} ⊆ {x | G x < 0} :=
    convexHull_min (fun x hxx => hxx.2) hconvn
  have hp_sub : convexHull ℝ {q | q ∈ s ∧ 0 ≤ G q} ⊆ {x | 0 ≤ G x} :=
    convexHull_min (fun x hxx => hxx.2) hconvp
  have hp_subH : convexHull ℝ {q | q ∈ s ∧ 0 ≤ G q} ⊆ H :=
    convexHull_min (fun x hxx => h0 x hxx.1 hxx.2) hH
  rcases Set.eq_empty_or_nonempty {p | p ∈ s ∧ G p < 0} with hne | hne
  · rw [hs, hne, Set.empty_union] at hc
    exact hp_subH hc
  rcases Set.eq_empty_or_nonempty {q | q ∈ s ∧ 0 ≤ G q} with hpe | hpe
  · rw [hs, hpe, Set.union_empty] at hc
    have h : G c < 0 := hn_sub hc
    linarith
  rw [hs, convexHull_union hne hpe, mem_convexJoin] at hc
  obtain ⟨u, hu, v, hv, hcuv⟩ := hc
  have hgu : G u < 0 := hn_sub hu
  have hgv : 0 ≤ G v := hp_sub hv
  have hvH : v ∈ H := hp_subH hv
  have step1 : ∀ p ∈ {p | p ∈ s ∧ G p < 0},
      convexHull ℝ {q | q ∈ s ∧ 0 ≤ G q} ⊆ {v | 0 < G v - G p ∧ crossR (G p) (G v) p v ∈ H} := by
    intro p hp
    have hp2 : G p < 0 := hp.2
    refine convexHull_min ?_ (convex_cross G hG hH p (G p))
    intro q hq
    have hq2 : 0 ≤ G q := hq.2
    refine ⟨by linarith, ?_⟩
    rcases hq2.eq_or_lt with h | h
    · rw [← h]
      have e : crossR (G p) 0 p q = q := by
        apply Prod.ext
        · rw [crossR_fst]; field_simp; simp
        · rw [crossR_snd]; field_simp; simp
      rw [e]
      exact h0 q hq.1 hq.2
    · exact hx p hp.1 q hq.1 hp2 h
  have step2 : convexHull ℝ {p | p ∈ s ∧ G p < 0}
      ⊆ {u | 0 < -G u - -G v ∧ crossR (-G v) (-G u) v u ∈ H} := by
    refine convexHull_min ?_ (convex_cross (fun x => -G x) ?_ hH v (-G v))
    · intro p hp
      have h := step1 p hp hv
      refine ⟨by linarith [h.1], ?_⟩
      rw [← crossR_symm]
      exact h.2
    · intro α β x y h
      show -G (α • x + β • y) = α * -G x + β * -G y
      rw [hG α β x y h]; ring
  obtain ⟨-, hz⟩ := step2 hu
  rw [← crossR_symm] at hz
  obtain ⟨α, β, hα, hβ, hαβ, rfl⟩ := hcuv
  rw [hG α β u v hαβ] at hGc
  rcases hgv.eq_or_lt with h | h
  · have hα0 : α = 0 := by
      rw [← h] at hGc
      by_contra hne0
      have hαpos : 0 < α := lt_of_le_of_ne hα (Ne.symm hne0)
      have := mul_pos hαpos (neg_pos.2 hgu)
      linarith
    have hβ1 : β = 1 := by linarith
    rw [hα0, hβ1, zero_smul, one_smul, zero_add]
    exact hvH
  · have hd : 0 < G v - G u := by linarith
    have key : α • u + β • v = (α * (G v - G u) / G v) • crossR (G u) (G v) u v
        + ((α * G u + β * G v) / G v) • v := by
      apply Prod.ext
      · simp only [crossR_fst, Prod.fst_add, Prod.smul_fst, smul_eq_mul]
        exact cross_alg2 _ _ _ _ _ _ h.ne' hd.ne'
      · simp only [crossR_snd, Prod.snd_add, Prod.smul_snd, smul_eq_mul]
        exact cross_alg2 _ _ _ _ _ _ h.ne' hd.ne'
    rw [key]
    refine hH hz hvH (div_nonneg (mul_nonneg hα hd.le) h.le) (div_nonneg hGc h.le) ?_
    field_simp
    linear_combination G v * hαβ

/-- Points on a line (not the whole plane) that are lexicographically between two points of
the line lie on the segment between them. -/
theorem lex_between_segment (a b k : ℝ) (hab : a ≠ 0 ∨ b ≠ 0) {lo z hi : ℝ × ℝ}
    (hlo : a * lo.1 + b * lo.2 = k) (hz : a * z.1 + b * z.2 = k) (hhi : a * hi.1 + b * hi.2 = k)
    (h1 : toLex lo ≤ toLex z) (h2 : toLex z ≤ toLex hi) : z ∈ segment ℝ lo hi := by
  rw [Prod.Lex.toLex_le_toLex] at h1 h2
  have hx1 : lo.1 ≤ z.1 := by rcases h1 with h | h; exact h.le; exact h.1.le
  have hx2 : z.1 ≤ hi.1 := by rcases h2 with h | h; exact h.le; exact h.1.le
  by_cases hb : b = 0
  · have ha : a ≠ 0 := by
      rcases hab with h | h
      · exact h
      · exact absurd hb h
    subst hb
    have e1 : lo.1 = z.1 := by
      apply mul_left_cancel₀ ha; linarith
    have e2 : z.1 = hi.1 := by
      apply mul_left_cancel₀ ha; linarith
    have hy1 : lo.2 ≤ z.2 := by
      rcases h1 with h | h
      · exact absurd e1 h.ne
      · exact h.2
    have hy2 : z.2 ≤ hi.2 := by
      rcases h2 with h | h
      · exact absurd e2 h.ne
      · exact h.2
    rcases hy1.eq_or_lt with h | h
    · have : z = lo := Prod.ext e1.symm h.symm
      rw [this]; exact left_mem_segment ℝ lo hi
    · have hd : 0 < hi.2 - lo.2 := by linarith
      refine ⟨1 - (z.2 - lo.2) / (hi.2 - lo.2), (z.2 - lo.2) / (hi.2 - lo.2), ?_, ?_, ?_, ?_⟩
      · rw [sub_nonneg, div_le_one hd]; linarith
      · exact div_nonneg (by linarith) hd.le
      · ring
      · apply Prod.ext
        · simp only [Prod.fst_add, Prod.smul_fst, smul_eq_mul]
          rw [← e2, ← e1]; ring
        · simp only [Prod.snd_add, Prod.smul_snd, smul_eq_mul]
          field_simp
          ring
  · rcases hx1.eq_or_lt with h | h
    · have hzy : z.2 = lo.2 := by
        apply mul_left_cancel₀ hb
        rw [← h] at hz; linarith
      have : z = lo := Prod.ext h.symm hzy
      rw [this]; exact left_mem_segment ℝ lo hi
    · have hd : 0 < hi.1 - lo.1 := by linarith
      refine ⟨1 - (z.1 - lo.1) / (hi.1 - lo.1), (z.1 - lo.1) / (hi.1 - lo.1), ?_, ?_, ?_, ?_⟩
      · rw [sub_nonneg, div_le_one hd]; linarith
      · exact div_nonneg (by linarith) hd.le
      · ring
      · apply Prod.ext
        · simp only [Prod.fst_add, Prod.smul_fst, smul_eq_mul]
          field_simp
          ring
        · simp only [Prod.snd_add, Prod.smul_snd, smul_eq_mul]
          apply mul_left_cancel₀ hb
          have hl2 : b * lo.2 = k - a * lo.1 := by linarith
          have hh2 : b * hi.2 = k - a * hi.1 := by linarith
          have hz2 : b * z.2 = k - a * z.1 := by linarith
          have e : b * ((1 - (z.1 - lo.1) / (hi.1 - lo.1)) * lo.2
              + (z.1 - lo.1) / (hi.1 - lo.1) * hi.2)
              = (1 - (z.1 - lo.1) / (hi.1 - lo.1)) * (b * lo.2)
                + (z.1 - lo.1) / (hi.1 - lo.1) * (b * hi.2) := by ring
          rw [e, hl2, hh2, hz2]
          field_simp
          ring

/-- A point of a rectangle lies in every convex set that contains the four corners. -/
theorem rect_mem {H : Set (ℝ × ℝ)} (hH : Convex ℝ H) {x1 x2 y1 y2 : ℝ}
    (h11 : (x1, y1) ∈ H) (h21 : (x2, y1) ∈ H) (h22 : (x2, y2) ∈ H) (h12 : (x1, y2) ∈ H)
    {c : ℝ × ℝ} (hx1 : x1 ≤ c.1) (hx2 : c.1 ≤ x2) (hy1 : y1 ≤ c.2) (hy2 : c.2 ≤ y2) : c ∈ H := by
  have hx : x1 ≤ x2 := hx1.trans hx2
  have hy : y1 ≤ y2 := hy1.trans hy2
  have hb : (c.1, y1) ∈ H := by
    apply hH.segment_subset h11 h21
    rw [← Prod.image_mk_segment_left, segment_eq_Icc hx]
    exact ⟨c.1, ⟨hx1, hx2⟩, rfl⟩
  have ht : (c.1, y2) ∈ H := by
    apply hH.segment_subset h12 h22
    rw [← Prod.image_mk_segment_left, segment_eq_Icc hx]
    exact ⟨c.1, ⟨hx1, hx2⟩, rfl⟩
  have e : c = (c.1, c.2) := rfl
  rw [e]
  apply hH.segment_subset hb ht
  rw [← Prod.image_mk_segment_right, segment_eq_Icc hy]
  exact ⟨c.2, ⟨hy1, hy2⟩, rfl⟩

/-! ### Vertex lists -/

theorem convex_hullR (P : Poly) : Convex ℝ (hullR P) := convex_convexHull ℝ _

theorem toR_mem_hullR {P : Poly} {p : Pt} (h : p ∈ P) : p.toR ∈ hullR P :=
  subset_convexHull ℝ _ ⟨p, h, rfl⟩

theorem subset_addPt (l : Poly) (p : Pt) {q : Pt} (h : q ∈ l) : q ∈ addPt l p := by
  unfold addPt
  split_ifs
  · exact h
  · exact List.mem_cons_of_mem _ h

theorem posPoly_addPt {l : Poly} (hl : PosPoly l) {p : Pt} (hp : 0 < p.d) :
    PosPoly (addPt l p) := by
  unfold addPt
  split_ifs
  · exact hl
  · intro q hq
    rcases List.mem_cons.1 hq with rfl | h
    · exact hp
    · exact hl q h

theorem same_toR {p q : Pt} (hp : 0 < p.d) (hq : 0 < q.d) (h : Pt.same p q = true) :
    q.toR = p.toR := by
  simp only [Pt.same, Bool.and_eq_true, beq_iff_eq] at h
  have hpd : (p.d : ℝ) ≠ 0 := by exact_mod_cast hp.ne'
  have hqd : (q.d : ℝ) ≠ 0 := by exact_mod_cast hq.ne'
  have h1 : (p.x : ℝ) * q.d = q.x * p.d := by exact_mod_cast h.1
  have h2 : (p.y : ℝ) * q.d = q.y * p.d := by exact_mod_cast h.2
  apply Prod.ext
  · show (q.x : ℝ) / q.d = (p.x : ℝ) / p.d
    rw [div_eq_div_iff hqd hpd]; exact h1.symm
  · show (q.y : ℝ) / q.d = (p.y : ℝ) / p.d
    rw [div_eq_div_iff hqd hpd]; exact h2.symm

theorem exists_mem_addPt {l : Poly} (hl : PosPoly l) {p : Pt} (hp : 0 < p.d) :
    ∃ q ∈ addPt l p, q.toR = p.toR := by
  unfold addPt
  split_ifs with h
  · obtain ⟨q, hq, hs⟩ := List.any_eq_true.1 h
    exact ⟨q, hq, same_toR hp (hl q hq) hs⟩
  · exact ⟨p, by simp, rfl⟩

theorem toR_mem_hullR_addPt {l : Poly} (hl : PosPoly l) {p : Pt} (hp : 0 < p.d) :
    p.toR ∈ hullR (addPt l p) := by
  obtain ⟨q, hq, e⟩ := exists_mem_addPt hl hp
  rw [← e]; exact toR_mem_hullR hq

theorem hullR_subset_addPt (l : Poly) (p : Pt) : hullR l ⊆ hullR (addPt l p) := by
  apply convexHull_mono
  rintro _ ⟨q, hq, rfl⟩
  exact ⟨q, subset_addPt l p hq, rfl⟩

theorem hull_add2 {K : Poly} (hK : PosPoly K) {lo hi : Pt} (hlo : 0 < lo.d) (hhi : 0 < hi.d) :
    hullR K ⊆ hullR (addPt (addPt K lo.norm) hi.norm) ∧
    segment ℝ lo.toR hi.toR ⊆ hullR (addPt (addPt K lo.norm) hi.norm) := by
  have h1 : PosPoly (addPt K lo.norm) := posPoly_addPt hK (Pt.norm_d_pos lo hlo)
  refine ⟨(hullR_subset_addPt _ _).trans (hullR_subset_addPt _ _), ?_⟩
  apply (convex_hullR _).segment_subset
  · rw [← Pt.norm_toR lo hlo]
    exact hullR_subset_addPt _ _ (toR_mem_hullR_addPt hK (Pt.norm_d_pos lo hlo))
  · rw [← Pt.norm_toR hi hhi]
    exact toR_mem_hullR_addPt h1 (Pt.norm_d_pos hi hhi)

/-! ### The cut functional -/

/-- The real functional of the cut. -/
noncomputable def gR (A B C : ℤ) (c : ℝ × ℝ) : ℝ :=
  (A : ℝ) * c.1 + (B : ℝ) * c.2 - (C : ℝ) / 1024

theorem gR_comb (A B C : ℤ) (α β : ℝ) (x y : ℝ × ℝ) (h : α + β = 1) :
    gR A B C (α • x + β • y) = α * gR A B C x + β * gR A B C y := by
  simp only [gR, Prod.fst_add, Prod.smul_fst, Prod.snd_add, Prod.smul_snd, smul_eq_mul]
  linear_combination ((C : ℝ) / 1024) * h

theorem gR_toR (A B C : ℤ) (p : Pt) (hp : 0 < p.d) :
    gR A B C p.toR = (cutVal A B C p : ℝ) / (1024 * (p.d : ℝ)) := by
  have hpd : (p.d : ℝ) ≠ 0 := by exact_mod_cast hp.ne'
  simp only [gR, Pt.toR, cutVal]
  push_cast
  field_simp

theorem gR_sign (A B C : ℤ) (p : Pt) (hp : 0 < p.d) :
    (gR A B C p.toR < 0 ↔ cutVal A B C p < 0) ∧ (0 < gR A B C p.toR ↔ 0 < cutVal A B C p) ∧
    (0 ≤ gR A B C p.toR ↔ 0 ≤ cutVal A B C p) ∧ (gR A B C p.toR ≤ 0 ↔ cutVal A B C p ≤ 0) := by
  have hpd : (0 : ℝ) < 1024 * (p.d : ℝ) := by
    have : (0 : ℝ) < p.d := by exact_mod_cast hp
    positivity
  rw [gR_toR A B C p hp]
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [div_lt_iff₀ hpd, zero_mul]; norm_cast
  · rw [lt_div_iff₀ hpd, zero_mul]; norm_cast
  · rw [le_div_iff₀ hpd, zero_mul]; norm_cast
  · rw [div_le_iff₀ hpd, zero_mul]; norm_cast

theorem crossPt_toR (A B C : ℤ) {p q : Pt} (hp : 0 < p.d) (hq : 0 < q.d)
    (hneg : cutVal A B C p < 0) (hpos : 0 < cutVal A B C q) :
    (crossPt p (cutVal A B C p) q (cutVal A B C q)).toR
      = crossR (gR A B C p.toR) (gR A B C q.toR) p.toR q.toR := by
  have hpd : (0 : ℝ) < p.d := by exact_mod_cast hp
  have hqd : (0 : ℝ) < q.d := by exact_mod_cast hq
  have hfp : (cutVal A B C p : ℝ) < 0 := by exact_mod_cast hneg
  have hfq : (0 : ℝ) < (cutVal A B C q : ℝ) := by exact_mod_cast hpos
  have hD : (0 : ℝ) < (p.d : ℝ) * (cutVal A B C q : ℝ) - (q.d : ℝ) * (cutVal A B C p : ℝ) := by
    have := mul_pos hpd hfq
    have := mul_pos hqd (neg_pos.2 hfp)
    linarith
  have hpd' := hpd.ne'
  have hqd' := hqd.ne'
  have hD' := hD.ne'
  rw [gR_toR A B C p hp, gR_toR A B C q hq]
  have h3 : (cutVal A B C q : ℝ) / (1024 * (q.d : ℝ)) - (cutVal A B C p : ℝ) / (1024 * (p.d : ℝ))
      = ((p.d : ℝ) * (cutVal A B C q : ℝ) - (q.d : ℝ) * (cutVal A B C p : ℝ))
        / (1024 * p.d * q.d) := by
    field_simp
  apply Prod.ext
  · rw [crossR_fst, h3]
    simp only [Pt.toR, crossPt]
    push_cast
    field_simp
    ring
  · rw [crossR_snd, h3]
    simp only [Pt.toR, crossPt]
    push_cast
    field_simp
    ring

/-! ### The pieces of `cutPoly` -/

/-- The vertices kept in the removed piece. -/
def keepXL (A B C : ℤ) (P : Poly) : Poly :=
  ((P.map fun p => (p, cutVal A B C p)).filter fun pf => pf.2 ≥ 0).map (·.1)

/-- The vertices kept in the new polygon. -/
def keepRL (A B C : ℤ) (P : Poly) : Poly :=
  ((P.map fun p => (p, cutVal A B C p)).filter fun pf => pf.2 ≤ 0).map (·.1)

/-- All crossing points. -/
def crossL (A B C : ℤ) (P : Poly) : List Pt :=
  crossings ((P.map fun p => (p, cutVal A B C p)).filter fun pf => pf.2 < 0)
    ((P.map fun p => (p, cutVal A B C p)).filter fun pf => pf.2 > 0)

theorem cutPoly_eq (A B C : ℤ) (P : Poly) : cutPoly A B C P =
    match crossL A B C P with
    | [] => (keepXL A B C P, keepRL A B C P)
    | c :: cs => (addPt (addPt (keepXL A B C P) (lexMin c cs).norm) (lexMax c cs).norm,
        addPt (addPt (keepRL A B C P) (lexMin c cs).norm) (lexMax c cs).norm) := rfl

theorem mem_keepXL {A B C : ℤ} {P : Poly} {p : Pt} :
    p ∈ keepXL A B C P ↔ p ∈ P ∧ 0 ≤ cutVal A B C p := by
  simp only [keepXL, List.mem_map, List.mem_filter, decide_eq_true_eq]
  constructor
  · rintro ⟨pf, ⟨⟨q, hq, rfl⟩, h⟩, rfl⟩
    exact ⟨hq, h⟩
  · rintro ⟨hp, h⟩
    exact ⟨(p, _), ⟨⟨p, hp, rfl⟩, h⟩, rfl⟩

theorem mem_keepRL {A B C : ℤ} {P : Poly} {p : Pt} :
    p ∈ keepRL A B C P ↔ p ∈ P ∧ cutVal A B C p ≤ 0 := by
  simp only [keepRL, List.mem_map, List.mem_filter, decide_eq_true_eq]
  constructor
  · rintro ⟨pf, ⟨⟨q, hq, rfl⟩, h⟩, rfl⟩
    exact ⟨hq, h⟩
  · rintro ⟨hp, h⟩
    exact ⟨(p, _), ⟨⟨p, hp, rfl⟩, h⟩, rfl⟩

theorem mem_crossL {A B C : ℤ} {P : Poly} {e : Pt} :
    e ∈ crossL A B C P ↔ ∃ p ∈ P, ∃ q ∈ P, cutVal A B C p < 0 ∧ 0 < cutVal A B C q ∧
      crossPt p (cutVal A B C p) q (cutVal A B C q) = e := by
  simp only [crossL, crossings, List.mem_flatMap, List.mem_map, List.mem_filter,
    decide_eq_true_eq]
  constructor
  · rintro ⟨pf, ⟨⟨p, hp, rfl⟩, hneg⟩, qf, ⟨⟨q, hq, rfl⟩, hpos⟩, rfl⟩
    exact ⟨p, hp, q, hq, hneg, hpos, rfl⟩
  · rintro ⟨p, hp, q, hq, hneg, hpos, rfl⟩
    exact ⟨(p, _), ⟨⟨p, hp, rfl⟩, hneg⟩, (q, _), ⟨⟨q, hq, rfl⟩, hpos⟩, rfl⟩

theorem posPoly_keepXL (A B C : ℤ) {P : Poly} (hP : PosPoly P) : PosPoly (keepXL A B C P) :=
  fun p hp => hP p (mem_keepXL.1 hp).1

theorem posPoly_keepRL (A B C : ℤ) {P : Poly} (hP : PosPoly P) : PosPoly (keepRL A B C P) :=
  fun p hp => hP p (mem_keepRL.1 hp).1

theorem crossL_prop {A B C : ℤ} {P : Poly} (hP : PosPoly P) {e : Pt} (he : e ∈ crossL A B C P) :
    0 < e.d ∧ cutVal A B C e = 0 := by
  obtain ⟨p, hp, q, hq, hneg, hpos, rfl⟩ := mem_crossL.1 he
  have hpd := hP p hp
  have hqd := hP q hq
  constructor
  · show 0 < p.d * cutVal A B C q - q.d * cutVal A B C p
    have := mul_pos hpd hpos
    have := mul_pos hqd (neg_pos.2 hneg)
    linarith
  · simp only [cutVal, crossPt]; ring

/-! ### Lexicographic extremes -/

theorem lexLt_iff {p q : Pt} (hp : 0 < p.d) (hq : 0 < q.d) :
    p.lexLt q = true ↔ toLex p.toR < toLex q.toR := by
  rw [Prod.Lex.toLex_lt_toLex]
  have hpd : (0 : ℝ) < p.d := by exact_mod_cast hp
  have hqd : (0 : ℝ) < q.d := by exact_mod_cast hq
  simp only [Pt.lexLt, Pt.toR, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
  rw [div_lt_div_iff₀ hpd hqd, div_eq_div_iff hpd.ne' hqd.ne', div_lt_div_iff₀ hpd hqd]
  norm_cast

theorem lexMin_spec : ∀ (cs : List Pt) (c : Pt), (∀ e ∈ c :: cs, 0 < e.d) →
    lexMin c cs ∈ c :: cs ∧ ∀ e ∈ c :: cs, toLex (lexMin c cs).toR ≤ toLex e.toR
  | [], c, _ => by
    refine ⟨by simp [lexMin], ?_⟩
    intro e he
    have : e = c := by simpa using he
    subst this
    exact le_refl _
  | q :: cs, c, h => by
    have hc : 0 < c.d := h c (by simp)
    have hq : 0 < q.d := h q (by simp)
    have hfold : lexMin c (q :: cs) = lexMin (if q.lexLt c then q else c) cs := rfl
    rw [hfold]
    obtain ⟨c', hc'⟩ : ∃ c', c' = if q.lexLt c then q else c := ⟨_, rfl⟩
    rw [← hc']
    have hfacts : (c' = c ∨ c' = q) ∧ toLex c'.toR ≤ toLex c.toR ∧ toLex c'.toR ≤ toLex q.toR := by
      by_cases hlt : q.lexLt c = true
      · simp only [hlt, ↓reduceIte] at hc'
        subst hc'
        exact ⟨Or.inr rfl, ((lexLt_iff hq hc).1 hlt).le, le_refl _⟩
      · simp only [hlt] at hc'
        subst hc'
        exact ⟨Or.inl rfl, le_refl _, not_lt.1 (fun h' => hlt ((lexLt_iff hq hc).2 h'))⟩
    obtain ⟨hmem', hle1, hle2⟩ := hfacts
    have hpos' : ∀ e ∈ c' :: cs, 0 < e.d := by
      intro e he
      rcases List.mem_cons.1 he with h1 | h1
      · rw [h1]; rcases hmem' with h2 | h2 <;> rw [h2] <;> assumption
      · exact h e (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ h1))
    obtain ⟨hm, hle⟩ := lexMin_spec cs c' hpos'
    refine ⟨?_, ?_⟩
    · rcases List.mem_cons.1 hm with h1 | h1
      · rw [h1]; rcases hmem' with h2 | h2 <;> rw [h2] <;> simp
      · exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ h1)
    · intro e he
      rcases List.mem_cons.1 he with h1 | h1
      · rw [h1]; exact (hle c' (by simp)).trans hle1
      · rcases List.mem_cons.1 h1 with h2 | h2
        · rw [h2]; exact (hle c' (by simp)).trans hle2
        · exact hle e (List.mem_cons_of_mem _ h2)

theorem lexMax_spec : ∀ (cs : List Pt) (c : Pt), (∀ e ∈ c :: cs, 0 < e.d) →
    lexMax c cs ∈ c :: cs ∧ ∀ e ∈ c :: cs, toLex e.toR ≤ toLex (lexMax c cs).toR
  | [], c, _ => by
    refine ⟨by simp [lexMax], ?_⟩
    intro e he
    have : e = c := by simpa using he
    subst this
    exact le_refl _
  | q :: cs, c, h => by
    have hc : 0 < c.d := h c (by simp)
    have hq : 0 < q.d := h q (by simp)
    have hfold : lexMax c (q :: cs) = lexMax (if c.lexLt q then q else c) cs := rfl
    rw [hfold]
    obtain ⟨c', hc'⟩ : ∃ c', c' = if c.lexLt q then q else c := ⟨_, rfl⟩
    rw [← hc']
    have hfacts : (c' = c ∨ c' = q) ∧ toLex c.toR ≤ toLex c'.toR ∧ toLex q.toR ≤ toLex c'.toR := by
      by_cases hlt : c.lexLt q = true
      · simp only [hlt, ↓reduceIte] at hc'
        subst hc'
        exact ⟨Or.inr rfl, ((lexLt_iff hc hq).1 hlt).le, le_refl _⟩
      · simp only [hlt] at hc'
        subst hc'
        exact ⟨Or.inl rfl, le_refl _, not_lt.1 (fun h' => hlt ((lexLt_iff hc hq).2 h'))⟩
    obtain ⟨hmem', hle1, hle2⟩ := hfacts
    have hpos' : ∀ e ∈ c' :: cs, 0 < e.d := by
      intro e he
      rcases List.mem_cons.1 he with h1 | h1
      · rw [h1]; rcases hmem' with h2 | h2 <;> rw [h2] <;> assumption
      · exact h e (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ h1))
    obtain ⟨hm, hle⟩ := lexMax_spec cs c' hpos'
    refine ⟨?_, ?_⟩
    · rcases List.mem_cons.1 hm with h1 | h1
      · rw [h1]; rcases hmem' with h2 | h2 <;> rw [h2] <;> simp
      · exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ h1)
    · intro e he
      rcases List.mem_cons.1 he with h1 | h1
      · rw [h1]; exact hle1.trans (hle c' (by simp))
      · rcases List.mem_cons.1 h1 with h2 | h2
        · rw [h2]; exact hle2.trans (hle c' (by simp))
        · exact hle e (List.mem_cons_of_mem _ h2)

/-- Every crossing point lies on the segment between the two extreme crossing points. -/
theorem cross_toR_mem (A B C : ℤ) {P : Poly} (hP : PosPoly P) {p q : Pt} (hp : p ∈ P)
    (hq : q ∈ P) (hneg : cutVal A B C p < 0) (hpos : 0 < cutVal A B C q) :
    ∃ c cs, crossL A B C P = c :: cs ∧ 0 < (lexMin c cs).d ∧ 0 < (lexMax c cs).d ∧
      (crossPt p (cutVal A B C p) q (cutVal A B C q)).toR
        ∈ segment ℝ (lexMin c cs).toR (lexMax c cs).toR := by
  have hmem : crossPt p (cutVal A B C p) q (cutVal A B C q) ∈ crossL A B C P :=
    mem_crossL.2 ⟨p, hp, q, hq, hneg, hpos, rfl⟩
  have hprop : ∀ e ∈ crossL A B C P, 0 < e.d ∧ cutVal A B C e = 0 := fun e he => crossL_prop hP he
  rcases hL : crossL A B C P with _ | ⟨c, cs⟩
  · rw [hL] at hmem; simp at hmem
  · rw [hL] at hmem hprop
    have hpos' : ∀ e ∈ c :: cs, 0 < e.d := fun e he => (hprop e he).1
    have hline : ∀ e ∈ c :: cs, (A : ℝ) * e.toR.1 + (B : ℝ) * e.toR.2 = (C : ℝ) / 1024 := by
      intro e he
      obtain ⟨hd, h0⟩ := hprop e he
      have h := gR_toR A B C e hd
      rw [h0] at h
      simp only [gR, Int.cast_zero, zero_div] at h
      linarith
    obtain ⟨hm1, hm2⟩ := lexMin_spec cs c hpos'
    obtain ⟨hM1, hM2⟩ := lexMax_spec cs c hpos'
    refine ⟨c, cs, rfl, hpos' _ hm1, hpos' _ hM1, ?_⟩
    have hab : (A : ℝ) ≠ 0 ∨ (B : ℝ) ≠ 0 := by
      by_contra hcon
      obtain ⟨hA, hB⟩ := not_or.1 hcon
      have hA' : A = 0 := by exact_mod_cast not_not.1 hA
      have hB' : B = 0 := by exact_mod_cast not_not.1 hB
      simp only [cutVal, hA', hB'] at hneg hpos
      have hpd := hP p hp
      have hqd := hP q hq
      rcases le_or_gt C 0 with h | h
      · have := mul_nonneg (neg_nonneg.2 h) hpd.le
        linarith
      · have := mul_pos h hqd
        linarith
    exact lex_between_segment (A : ℝ) (B : ℝ) ((C : ℝ) / 1024) hab (hline _ hm1) (hline _ hmem)
      (hline _ hM1) (hm2 _ hmem) (hM2 _ hmem)

/-! ### The theorems on `cutPoly` -/

theorem posPoly_cutPoly_fst (A B C : ℤ) {P : Poly} (hP : PosPoly P) :
    PosPoly (cutPoly A B C P).1 := by
  rw [cutPoly_eq]
  have hprop : ∀ e ∈ crossL A B C P, 0 < e.d ∧ cutVal A B C e = 0 := fun e he => crossL_prop hP he
  rcases hL : crossL A B C P with _ | ⟨c, cs⟩
  · exact posPoly_keepXL A B C hP
  · rw [hL] at hprop
    have hpos' : ∀ e ∈ c :: cs, 0 < e.d := fun e he => (hprop e he).1
    exact posPoly_addPt (posPoly_addPt (posPoly_keepXL A B C hP)
      (Pt.norm_d_pos _ (hpos' _ (lexMin_spec cs c hpos').1)))
      (Pt.norm_d_pos _ (hpos' _ (lexMax_spec cs c hpos').1))

theorem posPoly_cutPoly_snd (A B C : ℤ) {P : Poly} (hP : PosPoly P) :
    PosPoly (cutPoly A B C P).2 := by
  rw [cutPoly_eq]
  have hprop : ∀ e ∈ crossL A B C P, 0 < e.d ∧ cutVal A B C e = 0 := fun e he => crossL_prop hP he
  rcases hL : crossL A B C P with _ | ⟨c, cs⟩
  · exact posPoly_keepRL A B C hP
  · rw [hL] at hprop
    have hpos' : ∀ e ∈ c :: cs, 0 < e.d := fun e he => (hprop e he).1
    exact posPoly_addPt (posPoly_addPt (posPoly_keepRL A B C hP)
      (Pt.norm_d_pos _ (hpos' _ (lexMin_spec cs c hpos').1)))
      (Pt.norm_d_pos _ (hpos' _ (lexMax_spec cs c hpos').1))

theorem keep_fst_sub (A B C : ℤ) {P : Poly} (hP : PosPoly P) :
    hullR (keepXL A B C P) ⊆ hullR (cutPoly A B C P).1 := by
  rw [cutPoly_eq]
  have hprop : ∀ e ∈ crossL A B C P, 0 < e.d ∧ cutVal A B C e = 0 := fun e he => crossL_prop hP he
  rcases hL : crossL A B C P with _ | ⟨c, cs⟩
  · exact subset_rfl
  · rw [hL] at hprop
    have hpos' : ∀ e ∈ c :: cs, 0 < e.d := fun e he => (hprop e he).1
    exact (hull_add2 (posPoly_keepXL A B C hP) (hpos' _ (lexMin_spec cs c hpos').1)
      (hpos' _ (lexMax_spec cs c hpos').1)).1

theorem keep_snd_sub (A B C : ℤ) {P : Poly} (hP : PosPoly P) :
    hullR (keepRL A B C P) ⊆ hullR (cutPoly A B C P).2 := by
  rw [cutPoly_eq]
  have hprop : ∀ e ∈ crossL A B C P, 0 < e.d ∧ cutVal A B C e = 0 := fun e he => crossL_prop hP he
  rcases hL : crossL A B C P with _ | ⟨c, cs⟩
  · exact subset_rfl
  · rw [hL] at hprop
    have hpos' : ∀ e ∈ c :: cs, 0 < e.d := fun e he => (hprop e he).1
    exact (hull_add2 (posPoly_keepRL A B C hP) (hpos' _ (lexMin_spec cs c hpos').1)
      (hpos' _ (lexMax_spec cs c hpos').1)).1

theorem cross_fst_mem (A B C : ℤ) {P : Poly} (hP : PosPoly P) {p q : Pt} (hp : p ∈ P)
    (hq : q ∈ P) (hneg : cutVal A B C p < 0) (hpos : 0 < cutVal A B C q) :
    (crossPt p (cutVal A B C p) q (cutVal A B C q)).toR ∈ hullR (cutPoly A B C P).1 := by
  obtain ⟨c, cs, hL, hlo, hhi, hseg⟩ := cross_toR_mem A B C hP hp hq hneg hpos
  rw [cutPoly_eq, hL]
  exact (hull_add2 (posPoly_keepXL A B C hP) hlo hhi).2 hseg

theorem cross_snd_mem (A B C : ℤ) {P : Poly} (hP : PosPoly P) {p q : Pt} (hp : p ∈ P)
    (hq : q ∈ P) (hneg : cutVal A B C p < 0) (hpos : 0 < cutVal A B C q) :
    (crossPt p (cutVal A B C p) q (cutVal A B C q)).toR ∈ hullR (cutPoly A B C P).2 := by
  obtain ⟨c, cs, hL, hlo, hhi, hseg⟩ := cross_toR_mem A B C hP hp hq hneg hpos
  rw [cutPoly_eq, hL]
  exact (hull_add2 (posPoly_keepRL A B C hP) hlo hhi).2 hseg

/-- A point of the hull of `P` with `A x + B y ≥ C/1024` lies in the hull of the removed piece. -/
theorem mem_hullR_cutPoly_fst (A B C : ℤ) {P : Poly} (hP : PosPoly P) {c : ℝ × ℝ}
    (hc : c ∈ hullR P) (h : (C : ℝ) / 1024 ≤ (A : ℝ) * c.1 + (B : ℝ) * c.2) :
    c ∈ hullR (cutPoly A B C P).1 := by
  refine hull_cut_real (gR A B C) (gR_comb A B C) (s := {x | ∃ p ∈ P, p.toR = x})
    (convex_hullR _) ?_ ?_ hc (by simp only [gR]; linarith)
  · rintro _ ⟨p, hp, rfl⟩ hg
    have hF : 0 ≤ cutVal A B C p := (gR_sign A B C p (hP p hp)).2.2.1.1 hg
    exact keep_fst_sub A B C hP (toR_mem_hullR (mem_keepXL.2 ⟨hp, hF⟩))
  · rintro _ ⟨p, hp, rfl⟩ _ ⟨q, hq, rfl⟩ hgp hgq
    have hfp : cutVal A B C p < 0 := (gR_sign A B C p (hP p hp)).1.1 hgp
    have hfq : 0 < cutVal A B C q := (gR_sign A B C q (hP q hq)).2.1.1 hgq
    rw [← crossPt_toR A B C (hP p hp) (hP q hq) hfp hfq]
    exact cross_fst_mem A B C hP hp hq hfp hfq

/-- A point of the hull of `P` with `A x + B y ≤ C/1024` lies in the hull of the new polygon. -/
theorem mem_hullR_cutPoly_snd (A B C : ℤ) {P : Poly} (hP : PosPoly P) {c : ℝ × ℝ}
    (hc : c ∈ hullR P) (h : (A : ℝ) * c.1 + (B : ℝ) * c.2 ≤ (C : ℝ) / 1024) :
    c ∈ hullR (cutPoly A B C P).2 := by
  refine hull_cut_real (fun x => -gR A B C x) ?_ (s := {x | ∃ p ∈ P, p.toR = x})
    (convex_hullR _) ?_ ?_ hc (by simp only [gR]; linarith)
  · intro α β x y hαβ
    show -gR A B C (α • x + β • y) = α * -gR A B C x + β * -gR A B C y
    rw [gR_comb A B C α β x y hαβ]; ring
  · rintro _ ⟨p, hp, rfl⟩ hg
    have hg' : 0 ≤ -gR A B C p.toR := hg
    have hF : cutVal A B C p ≤ 0 := (gR_sign A B C p (hP p hp)).2.2.2.1 (by linarith)
    exact keep_snd_sub A B C hP (toR_mem_hullR (mem_keepRL.2 ⟨hp, hF⟩))
  · rintro _ ⟨p, hp, rfl⟩ _ ⟨q, hq, rfl⟩ hgp hgq
    have hgp' : -gR A B C p.toR < 0 := hgp
    have hgq' : 0 < -gR A B C q.toR := hgq
    have hfp : 0 < cutVal A B C p := (gR_sign A B C p (hP p hp)).2.1.1 (by linarith)
    have hfq : cutVal A B C q < 0 := (gR_sign A B C q (hP q hq)).1.1 (by linarith)
    show crossR (-gR A B C p.toR) (-gR A B C q.toR) p.toR q.toR ∈ _
    rw [← crossR_symm (gR A B C q.toR) (gR A B C p.toR) q.toR p.toR,
      ← crossPt_toR A B C (hP q hq) (hP p hp) hfq hfp]
    exact cross_snd_mem A B C hP hq hp hfq hfp

/-! ### The wall box -/

/-- The box `[h, L - h]²` as built by `wallBox`. -/
def boxOf (h L : Frac) : Poly :=
  if L.n * h.d - h.n * L.d ≥ h.n * L.d then
    [Pt.norm ⟨h.n * L.d, h.n * L.d, h.d * L.d⟩,
      Pt.norm ⟨L.n * h.d - h.n * L.d, h.n * L.d, h.d * L.d⟩,
      Pt.norm ⟨L.n * h.d - h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩,
      Pt.norm ⟨h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩].foldl addPt []
  else []

/-- The fraction chosen by `wallBox`. -/
def wallH (geo : Geo) (a : ℕ) : Frac :=
  if Frac.lt ⟨(geo.U.getD (a + 1) (1, 0)).1 + (geo.U.getD (a + 1) (1, 0)).2,
        2 * geo.R.getD (a + 1) 1⟩
      ⟨(geo.U.getD a (1, 0)).1 + (geo.U.getD a (1, 0)).2, 2 * geo.R.getD a 1⟩
  then ⟨(geo.U.getD (a + 1) (1, 0)).1 + (geo.U.getD (a + 1) (1, 0)).2, 2 * geo.R.getD (a + 1) 1⟩
  else ⟨(geo.U.getD a (1, 0)).1 + (geo.U.getD a (1, 0)).2, 2 * geo.R.getD a 1⟩

theorem wallBox_eq (L : Frac) (geo : Geo) (a : ℕ) : wallBox L geo a = boxOf (wallH geo a) L :=
  rfl

theorem posPoly_boxOf (h L : Frac) (hh : 0 < h.d) (hL : 0 < L.d) : PosPoly (boxOf h L) := by
  have hD : 0 < h.d * L.d := mul_pos hh hL
  have h0 : PosPoly [] := fun p hp => by simp at hp
  unfold boxOf
  split_ifs
  · simp only [List.foldl_cons, List.foldl_nil]
    exact posPoly_addPt (posPoly_addPt (posPoly_addPt (posPoly_addPt h0
      (Pt.norm_d_pos _ hD)) (Pt.norm_d_pos _ hD)) (Pt.norm_d_pos _ hD)) (Pt.norm_d_pos _ hD)
  · exact h0

theorem mem_hullR_boxOf (h L : Frac) (hh : 0 < h.d) (hL : 0 < L.d) {c : ℝ × ℝ}
    (h1 : h.toR ≤ c.1) (h2 : c.1 ≤ L.toR - h.toR) (h3 : h.toR ≤ c.2)
    (h4 : c.2 ≤ L.toR - h.toR) : c ∈ hullR (boxOf h L) := by
  have hD : 0 < h.d * L.d := mul_pos hh hL
  have hhR : (0 : ℝ) < h.d := by exact_mod_cast hh
  have hLR : (0 : ℝ) < L.d := by exact_mod_cast hL
  have hDR : (0 : ℝ) < ((h.d * L.d : ℤ) : ℝ) := by exact_mod_cast hD
  have e1 : ((h.n * L.d : ℤ) : ℝ) / ((h.d * L.d : ℤ) : ℝ) = h.toR := by
    simp only [Frac.toR]; push_cast; field_simp
  have e2 : ((L.n * h.d - h.n * L.d : ℤ) : ℝ) / ((h.d * L.d : ℤ) : ℝ) = L.toR - h.toR := by
    simp only [Frac.toR]; push_cast; field_simp
  have hge : L.n * h.d - h.n * L.d ≥ h.n * L.d := by
    have hle : ((h.n * L.d : ℤ) : ℝ) / ((h.d * L.d : ℤ) : ℝ)
        ≤ ((L.n * h.d - h.n * L.d : ℤ) : ℝ) / ((h.d * L.d : ℤ) : ℝ) := by
      rw [e1, e2]; exact h1.trans h2
    rw [div_le_div_iff_of_pos_right hDR] at hle
    exact_mod_cast hle
  have h0 : PosPoly [] := fun p hp => by simp at hp
  simp only [boxOf, hge, ↓reduceIte, List.foldl_cons, List.foldl_nil]
  have q1 := posPoly_addPt h0 (Pt.norm_d_pos ⟨h.n * L.d, h.n * L.d, h.d * L.d⟩ hD)
  have q2 := posPoly_addPt q1 (Pt.norm_d_pos ⟨L.n * h.d - h.n * L.d, h.n * L.d, h.d * L.d⟩ hD)
  have q3 := posPoly_addPt q2
    (Pt.norm_d_pos ⟨L.n * h.d - h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩ hD)
  have m1 := hullR_subset_addPt _ (Pt.norm ⟨h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩)
    (hullR_subset_addPt _ (Pt.norm ⟨L.n * h.d - h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩)
    (hullR_subset_addPt _ (Pt.norm ⟨L.n * h.d - h.n * L.d, h.n * L.d, h.d * L.d⟩)
    (toR_mem_hullR_addPt h0 (Pt.norm_d_pos ⟨h.n * L.d, h.n * L.d, h.d * L.d⟩ hD))))
  have m2 := hullR_subset_addPt _ (Pt.norm ⟨h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩)
    (hullR_subset_addPt _ (Pt.norm ⟨L.n * h.d - h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩)
    (toR_mem_hullR_addPt q1 (Pt.norm_d_pos ⟨L.n * h.d - h.n * L.d, h.n * L.d, h.d * L.d⟩ hD)))
  have m3 := hullR_subset_addPt _ (Pt.norm ⟨h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩)
    (toR_mem_hullR_addPt q2
      (Pt.norm_d_pos ⟨L.n * h.d - h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩ hD))
  have m4 := toR_mem_hullR_addPt q3
    (Pt.norm_d_pos ⟨h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩ hD)
  rw [Pt.norm_toR _ hD] at m1 m2 m3 m4
  have t1 : (⟨h.n * L.d, h.n * L.d, h.d * L.d⟩ : Pt).toR = (h.toR, h.toR) := Prod.ext e1 e1
  have t2 : (⟨L.n * h.d - h.n * L.d, h.n * L.d, h.d * L.d⟩ : Pt).toR = (L.toR - h.toR, h.toR) :=
    Prod.ext e2 e1
  have t3 : (⟨L.n * h.d - h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩ : Pt).toR
      = (L.toR - h.toR, L.toR - h.toR) := Prod.ext e2 e2
  have t4 : (⟨h.n * L.d, L.n * h.d - h.n * L.d, h.d * L.d⟩ : Pt).toR = (h.toR, L.toR - h.toR) :=
    Prod.ext e1 e2
  rw [t1] at m1
  rw [t2] at m2
  rw [t3] at m3
  rw [t4] at m4
  exact rect_mem (convex_hullR _) m1 m2 m3 m4 h1 h2 h3 h4

theorem wallH_pos (geo : Geo) (a : ℕ) (hRa : 0 < geo.R.getD a 1)
    (hRb : 0 < geo.R.getD (a + 1) 1) : 0 < (wallH geo a).d := by
  unfold wallH
  split_ifs
  · show 0 < 2 * geo.R.getD (a + 1) 1
    omega
  · show 0 < 2 * geo.R.getD a 1
    omega

theorem wallH_toR (geo : Geo) (a : ℕ) (hRa : 0 < geo.R.getD a 1)
    (hRb : 0 < geo.R.getD (a + 1) 1) :
    (wallH geo a).toR = min
      ((((geo.U.getD a (1, 0)).1 : ℝ) + ((geo.U.getD a (1, 0)).2 : ℝ)) / (2 * (geo.R.getD a 1 : ℝ)))
      ((((geo.U.getD (a + 1) (1, 0)).1 : ℝ) + ((geo.U.getD (a + 1) (1, 0)).2 : ℝ))
        / (2 * (geo.R.getD (a + 1) 1 : ℝ))) := by
  have hRa' : (0 : ℝ) < 2 * (geo.R.getD a 1 : ℝ) := by
    have : (0 : ℝ) < (geo.R.getD a 1 : ℝ) := by exact_mod_cast hRa
    linarith
  have hRb' : (0 : ℝ) < 2 * (geo.R.getD (a + 1) 1 : ℝ) := by
    have : (0 : ℝ) < (geo.R.getD (a + 1) 1 : ℝ) := by exact_mod_cast hRb
    linarith
  unfold wallH
  split_ifs with hlt
  · simp only [Frac.lt, decide_eq_true_eq] at hlt
    have hlt' : (((geo.U.getD (a + 1) (1, 0)).1 : ℝ) + ((geo.U.getD (a + 1) (1, 0)).2 : ℝ))
        * (2 * (geo.R.getD a 1 : ℝ))
        < (((geo.U.getD a (1, 0)).1 : ℝ) + ((geo.U.getD a (1, 0)).2 : ℝ))
          * (2 * (geo.R.getD (a + 1) 1 : ℝ)) := by exact_mod_cast hlt
    rw [min_eq_right ((div_le_div_iff₀ hRb' hRa').2 hlt'.le)]
    simp only [Frac.toR]
    push_cast
    rfl
  · simp only [Frac.lt, decide_eq_true_eq, not_lt] at hlt
    have hlt' : (((geo.U.getD a (1, 0)).1 : ℝ) + ((geo.U.getD a (1, 0)).2 : ℝ))
          * (2 * (geo.R.getD (a + 1) 1 : ℝ))
        ≤ (((geo.U.getD (a + 1) (1, 0)).1 : ℝ) + ((geo.U.getD (a + 1) (1, 0)).2 : ℝ))
        * (2 * (geo.R.getD a 1 : ℝ)) := by exact_mod_cast hlt
    rw [min_eq_left ((div_le_div_iff₀ hRa' hRb').2 hlt')]
    simp only [Frac.toR]
    push_cast
    rfl

theorem posPoly_wallBox (L : Frac) (geo : Geo) (a : ℕ) (hL : 0 < L.d)
    (hRa : 0 < geo.R.getD a 1) (hRb : 0 < geo.R.getD (a + 1) 1) :
    PosPoly (wallBox L geo a) := by
  rw [wallBox_eq]
  exact posPoly_boxOf _ _ (wallH_pos geo a hRa hRb) hL

/-- The wall box of bin `a` contains the square `[h, L - h]²`, where `h` is the smaller of the
two numbers `(U.x + U.y)/(2 R)` at the ends of the bin. -/
theorem mem_hullR_wallBox (L : Frac) (geo : Geo) (a : ℕ) (hL : 0 < L.d)
    (hRa : 0 < geo.R.getD a 1) (hRb : 0 < geo.R.getD (a + 1) 1) {c : ℝ × ℝ} {h : ℝ}
    (hh : h = min
      ((((geo.U.getD a (1, 0)).1 : ℝ) + ((geo.U.getD a (1, 0)).2 : ℝ)) / (2 * (geo.R.getD a 1 : ℝ)))
      ((((geo.U.getD (a + 1) (1, 0)).1 : ℝ) + ((geo.U.getD (a + 1) (1, 0)).2 : ℝ))
        / (2 * (geo.R.getD (a + 1) 1 : ℝ))))
    (h1 : h ≤ c.1) (h2 : c.1 ≤ L.toR - h) (h3 : h ≤ c.2) (h4 : c.2 ≤ L.toR - h) :
    c ∈ hullR (wallBox L geo a) := by
  rw [← wallH_toR geo a hRa hRb] at hh
  subst hh
  rw [wallBox_eq]
  exact mem_hullR_boxOf _ _ (wallH_pos geo a hRa hRb) hL h1 h2 h3 h4

end SqCheck
