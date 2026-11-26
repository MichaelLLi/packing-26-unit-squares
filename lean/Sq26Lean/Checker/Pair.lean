import Sq26Lean.Checker.Defs

/-!
Soundness of the checker, part C (helper 3): reason 4.

If the test `pairBinOk` passes for the 24 facets `pairFacets Ia Ib`, then for every point `ci` of
the hull of `X` and every point `cj` of the hull of `Pb` there is a point `z` such that `z - ci`
satisfies all facet inequalities of `Ia` strictly and `cj - z` satisfies all facet inequalities of
`Ib` strictly.  (Helly's theorem in the plane: the 24 open half-planes have a common point because
any family with at most one half-plane of one of the two shapes has one, a scaled vertex.)
-/

namespace SqCheck

/-! ### The linear functional of a facet -/

/-- The value `nu . x` of the normal of the facet `f` at the real point `x`. -/
def pairDot (f : Facet) (x : ℝ × ℝ) : ℝ := (f.nx : ℝ) * x.1 + (f.ny : ℝ) * x.2

theorem pairDot_isLinear (f : Facet) : IsLinearMap ℝ (pairDot f) :=
  ⟨fun x y => by simp only [pairDot, Prod.fst_add, Prod.snd_add]; ring,
   fun c x => by simp only [pairDot, Prod.smul_fst, Prod.smul_snd, smul_eq_mul]; ring⟩

theorem pairDot_sub (f : Facet) (x y : ℝ × ℝ) : pairDot f (x - y) = pairDot f x - pairDot f y := by
  simp only [pairDot, Prod.fst_sub, Prod.snd_sub]; ring

theorem pairDot_zero (f : Facet) : pairDot f 0 = 0 := by
  simp [pairDot]

theorem pairDot_dotN (f : Facet) (v : Pt) : ((dotN f v : ℤ) : ℝ) / (v.d : ℝ) = pairDot f v.toR := by
  simp only [dotN, pairDot, Pt.toR]; push_cast; ring

theorem pairDot_vert_le {f : Facet} {v : Pt} (hd : 0 < v.d)
    (h : f.nx * v.x + f.ny * v.y ≤ f.h * v.d) : pairDot f v.toR ≤ (f.h : ℝ) := by
  have hd' : (0 : ℝ) < v.d := by exact_mod_cast hd
  have h' : (f.nx : ℝ) * v.x + f.ny * v.y ≤ f.h * v.d := by exact_mod_cast h
  have e : pairDot f v.toR = ((f.nx : ℝ) * v.x + f.ny * v.y) / v.d := by
    simp only [pairDot, Pt.toR]; ring
  rw [e, div_le_iff₀ hd']; exact h'

/-! ### Step 1a: `maxDot` and `minDot` over the reals -/

/-- One step of the fold of `maxDot`. -/
def pairMaxStep (f : Facet) (m : Frac) (q : Pt) : Frac :=
  if m.n * q.d < dotN f q * m.d then ⟨dotN f q, q.d⟩ else m

/-- One step of the fold of `minDot`. -/
def pairMinStep (f : Facet) (m : Frac) (q : Pt) : Frac :=
  if dotN f q * m.d < m.n * q.d then ⟨dotN f q, q.d⟩ else m

theorem pair_maxDot_cons (f : Facet) (p : Pt) (ps : List Pt) :
    maxDot f (p :: ps) = some (ps.foldl (pairMaxStep f) ⟨dotN f p, p.d⟩) := rfl

theorem pair_minDot_cons (f : Facet) (p : Pt) (ps : List Pt) :
    minDot f (p :: ps) = some (ps.foldl (pairMinStep f) ⟨dotN f p, p.d⟩) := rfl

theorem pair_maxFold_spec (f : Facet) : ∀ (ps : List Pt) (m : Frac), 0 < m.d →
    (∀ q ∈ ps, 0 < q.d) →
    0 < (ps.foldl (pairMaxStep f) m).d ∧
    (m.n : ℝ) / m.d ≤ ((ps.foldl (pairMaxStep f) m).n : ℝ) / (ps.foldl (pairMaxStep f) m).d ∧
    (∀ q ∈ ps, pairDot f q.toR ≤
      ((ps.foldl (pairMaxStep f) m).n : ℝ) / (ps.foldl (pairMaxStep f) m).d) ∧
    (ps.foldl (pairMaxStep f) m = m ∨ ∃ q ∈ ps,
      ((ps.foldl (pairMaxStep f) m).n : ℝ) / (ps.foldl (pairMaxStep f) m).d = pairDot f q.toR) := by
  intro ps
  induction ps with
  | nil => intro m hm _; exact ⟨hm, le_refl _, by simp, Or.inl rfl⟩
  | cons q ps ih =>
    intro m hm hps
    have hq : 0 < q.d := hps q List.mem_cons_self
    have hps' : ∀ q' ∈ ps, 0 < q'.d := fun q' h => hps q' (List.mem_cons_of_mem _ h)
    have hstep : 0 < (pairMaxStep f m q).d ∧
        (m.n : ℝ) / m.d ≤ ((pairMaxStep f m q).n : ℝ) / (pairMaxStep f m q).d ∧
        pairDot f q.toR ≤ ((pairMaxStep f m q).n : ℝ) / (pairMaxStep f m q).d ∧
        (pairMaxStep f m q = m ∨
          ((pairMaxStep f m q).n : ℝ) / (pairMaxStep f m q).d = pairDot f q.toR) := by
      have hmr : (0 : ℝ) < m.d := by exact_mod_cast hm
      have hqr : (0 : ℝ) < q.d := by exact_mod_cast hq
      have e : pairDot f q.toR = ((dotN f q : ℤ) : ℝ) / q.d := (pairDot_dotN f q).symm
      unfold pairMaxStep
      by_cases hc : m.n * q.d < dotN f q * m.d
      · rw [ite_eq_left hc]
        have hc' : (m.n : ℝ) * q.d < dotN f q * m.d := by exact_mod_cast hc
        refine ⟨hq, ?_, e.le, Or.inr e.symm⟩
        show (m.n : ℝ) / m.d ≤ ((dotN f q : ℤ) : ℝ) / q.d
        rw [div_le_div_iff₀ hmr hqr]; exact hc'.le
      · rw [ite_eq_right hc]
        have hc' : ((dotN f q : ℤ) : ℝ) * m.d ≤ m.n * q.d := by exact_mod_cast not_lt.mp hc
        refine ⟨hm, le_refl _, ?_, Or.inl rfl⟩
        rw [e, div_le_div_iff₀ hqr hmr]; exact hc'
    obtain ⟨s1, s2, s3, s4⟩ := hstep
    obtain ⟨h1, h2, h3, h4⟩ := ih (pairMaxStep f m q) s1 hps'
    rw [List.foldl_cons]
    refine ⟨h1, s2.trans h2, ?_, ?_⟩
    · intro q' hq'
      rcases List.mem_cons.mp hq' with rfl | hq'
      · exact s3.trans h2
      · exact h3 q' hq'
    · rcases h4 with h4 | ⟨q', hq', h4⟩
      · rcases s4 with s4 | s4
        · left; rw [h4, s4]
        · right; exact ⟨q, List.mem_cons_self, by rw [h4]; exact s4⟩
      · right; exact ⟨q', List.mem_cons_of_mem _ hq', h4⟩

theorem pair_minFold_spec (f : Facet) : ∀ (ps : List Pt) (m : Frac), 0 < m.d →
    (∀ q ∈ ps, 0 < q.d) →
    0 < (ps.foldl (pairMinStep f) m).d ∧
    ((ps.foldl (pairMinStep f) m).n : ℝ) / (ps.foldl (pairMinStep f) m).d ≤ (m.n : ℝ) / m.d ∧
    (∀ q ∈ ps, ((ps.foldl (pairMinStep f) m).n : ℝ) / (ps.foldl (pairMinStep f) m).d ≤
      pairDot f q.toR) := by
  intro ps
  induction ps with
  | nil => intro m hm _; exact ⟨hm, le_refl _, by simp⟩
  | cons q ps ih =>
    intro m hm hps
    have hq : 0 < q.d := hps q List.mem_cons_self
    have hps' : ∀ q' ∈ ps, 0 < q'.d := fun q' h => hps q' (List.mem_cons_of_mem _ h)
    have hstep : 0 < (pairMinStep f m q).d ∧
        ((pairMinStep f m q).n : ℝ) / (pairMinStep f m q).d ≤ (m.n : ℝ) / m.d ∧
        ((pairMinStep f m q).n : ℝ) / (pairMinStep f m q).d ≤ pairDot f q.toR := by
      have hmr : (0 : ℝ) < m.d := by exact_mod_cast hm
      have hqr : (0 : ℝ) < q.d := by exact_mod_cast hq
      have e : pairDot f q.toR = ((dotN f q : ℤ) : ℝ) / q.d := (pairDot_dotN f q).symm
      unfold pairMinStep
      by_cases hc : dotN f q * m.d < m.n * q.d
      · rw [ite_eq_left hc]
        have hc' : ((dotN f q : ℤ) : ℝ) * m.d < m.n * q.d := by exact_mod_cast hc
        refine ⟨hq, ?_, e.ge⟩
        show ((dotN f q : ℤ) : ℝ) / q.d ≤ (m.n : ℝ) / m.d
        rw [div_le_div_iff₀ hqr hmr]; exact hc'.le
      · rw [ite_eq_right hc]
        have hc' : (m.n : ℝ) * q.d ≤ dotN f q * m.d := by exact_mod_cast not_lt.mp hc
        refine ⟨hm, le_refl _, ?_⟩
        rw [e, div_le_div_iff₀ hmr hqr]; exact hc'
    obtain ⟨s1, s2, s3⟩ := hstep
    obtain ⟨h1, h2, h3⟩ := ih (pairMinStep f m q) s1 hps'
    rw [List.foldl_cons]
    refine ⟨h1, h2.trans s2, ?_⟩
    intro q' hq'
    rcases List.mem_cons.mp hq' with rfl | hq'
    · exact h2.trans s3
    · exact h3 q' hq'

/-- `maxDot` over the reals: positive denominator, attained at a vertex, an upper bound. -/
theorem pair_maxDot_spec {f : Facet} {V : List Pt} {s : Frac} (hV : PosPoly V)
    (h : maxDot f V = some s) :
    0 < s.d ∧ (∃ v ∈ V, (s.n : ℝ) / s.d = pairDot f v.toR) ∧
      ∀ w ∈ V, pairDot f w.toR ≤ (s.n : ℝ) / s.d := by
  cases V with
  | nil => simp [maxDot] at h
  | cons p ps =>
    rw [pair_maxDot_cons] at h
    have hs := Option.some.inj h
    subst hs
    have hp : 0 < p.d := hV p List.mem_cons_self
    obtain ⟨h1, h2, h3, h4⟩ := pair_maxFold_spec f ps ⟨dotN f p, p.d⟩ hp
      (fun q hq => hV q (List.mem_cons_of_mem _ hq))
    have e : pairDot f p.toR = ((dotN f p : ℤ) : ℝ) / p.d := (pairDot_dotN f p).symm
    refine ⟨h1, ?_, ?_⟩
    · rcases h4 with h4 | ⟨q, hq, h4⟩
      · exact ⟨p, List.mem_cons_self, by rw [h4, e]⟩
      · exact ⟨q, List.mem_cons_of_mem _ hq, h4⟩
    · intro w hw
      rcases List.mem_cons.mp hw with rfl | hw
      · rw [e]; exact h2
      · exact h3 w hw

/-- `minDot` over the reals: positive denominator, a lower bound. -/
theorem pair_minDot_spec {f : Facet} {V : List Pt} {s : Frac} (hV : PosPoly V)
    (h : minDot f V = some s) :
    0 < s.d ∧ ∀ w ∈ V, (s.n : ℝ) / s.d ≤ pairDot f w.toR := by
  cases V with
  | nil => simp [minDot] at h
  | cons p ps =>
    rw [pair_minDot_cons] at h
    have hs := Option.some.inj h
    subst hs
    have hp : 0 < p.d := hV p List.mem_cons_self
    obtain ⟨h1, h2, h3⟩ := pair_minFold_spec f ps ⟨dotN f p, p.d⟩ hp
      (fun q hq => hV q (List.mem_cons_of_mem _ hq))
    have e : pairDot f p.toR = ((dotN f p : ℤ) : ℝ) / p.d := (pairDot_dotN f p).symm
    refine ⟨h1, ?_⟩
    intro w hw
    rcases List.mem_cons.mp hw with rfl | hw
    · rw [e]; exact h2
    · exact h3 w hw

/-! ### Step 1b: the test of `pairBinOk` on one facet -/

/-- A passing test gives the strict inequality for every pair of vertices. -/
theorem pairBinOk_facet {fs : List Facet} {Pb X : Poly} (hPb : PosPoly Pb) (hX : PosPoly X)
    (hchk : pairBinOk fs Pb X = true) {g : Facet} (hg : g ∈ fs) {p w : Pt} (hp : p ∈ Pb)
    (hw : w ∈ X) : pairDot g p.toR - pairDot g w.toR < (g.h : ℝ) := by
  unfold pairBinOk at hchk
  rw [List.all_eq_true] at hchk
  have h := hchk g hg
  obtain ⟨mx, hmx⟩ : ∃ mx, maxDot g Pb = some mx := by
    cases Pb with
    | nil => simp at hp
    | cons a as => exact ⟨_, rfl⟩
  obtain ⟨mn, hmn⟩ : ∃ mn, minDot g X = some mn := by
    cases X with
    | nil => simp at hw
    | cons a as => exact ⟨_, rfl⟩
  simp only [hmx, hmn, decide_eq_true_eq] at h
  obtain ⟨hmxd, -, hmxle⟩ := pair_maxDot_spec hPb hmx
  obtain ⟨hmnd, hmnle⟩ := pair_minDot_spec hX hmn
  have hmxd' : (0 : ℝ) < mx.d := by exact_mod_cast hmxd
  have hmnd' : (0 : ℝ) < mn.d := by exact_mod_cast hmnd
  have hr : (mx.n : ℝ) * mn.d - mn.n * mx.d < g.h * (mx.d * mn.d) := by exact_mod_cast h
  have key : (mx.n : ℝ) / mx.d - (mn.n : ℝ) / mn.d < g.h := by
    rw [div_sub_div _ _ hmxd'.ne' hmnd'.ne', div_lt_iff₀ (mul_pos hmxd' hmnd')]
    linarith
  linarith [hmxle p hp, hmnle w hw]

/-- The gcd of three integers is non-negative and divides each of them. -/
theorem pair_gcd3_spec (a b c : ℤ) :
    0 ≤ gcd3 a b c ∧ gcd3 a b c ∣ a ∧ gcd3 a b c ∣ b ∧ gcd3 a b c ∣ c := by
  unfold gcd3
  refine ⟨Int.natCast_nonneg _, ?_, ?_, ?_⟩
  · exact Int.natCast_dvd.mpr ((Nat.gcd_dvd_left _ _).trans (Nat.gcd_dvd_left _ _))
  · exact Int.natCast_dvd.mpr ((Nat.gcd_dvd_left _ _).trans (Nat.gcd_dvd_right _ _))
  · exact Int.natCast_dvd.mpr (Nat.gcd_dvd_right _ _)

/-- A strict inequality for a triple divided by a common divisor holds for the triple itself. -/
theorem pair_scaled_lt {a b h G : ℤ} (hG : 0 ≤ G) (ha : G ∣ a) (hb : G ∣ b) (hh : G ∣ h)
    {x y : ℝ} (hx : ((a / G : ℤ) : ℝ) * x + ((b / G : ℤ) : ℝ) * y < ((h / G : ℤ) : ℝ)) :
    (a : ℝ) * x + (b : ℝ) * y < (h : ℝ) := by
  rcases hG.eq_or_lt with h0 | hpos
  · subst h0
    simp at hx
  · have ea : ((a / G : ℤ) : ℝ) * (G : ℝ) = (a : ℝ) := by exact_mod_cast Int.ediv_mul_cancel ha
    have eb : ((b / G : ℤ) : ℝ) * (G : ℝ) = (b : ℝ) := by exact_mod_cast Int.ediv_mul_cancel hb
    have eh : ((h / G : ℤ) : ℝ) * (G : ℝ) = (h : ℝ) := by exact_mod_cast Int.ediv_mul_cancel hh
    have hGr : (0 : ℝ) < G := by exact_mod_cast hpos
    have key := mul_lt_mul_of_pos_right hx hGr
    rw [← ea, ← eb, ← eh]
    linarith

theorem pair_addSupp_some {other : List Pt} {f : Facet} {s : Frac} (hs : maxDot f other = some s) :
    addSupp other f =
      ⟨f.nx * s.d / gcd3 (f.nx * s.d) (f.ny * s.d) (f.h * s.d + s.n),
       f.ny * s.d / gcd3 (f.nx * s.d) (f.ny * s.d) (f.h * s.d + s.n),
       (f.h * s.d + s.n) / gcd3 (f.nx * s.d) (f.ny * s.d) (f.h * s.d + s.n)⟩ := by
  unfold addSupp
  rw [hs]

/-- The facet `addSupp other f`: a strict inequality for it gives the strict inequality for `f`
with the offset enlarged by the value of `f` at a vertex of `other`. -/
theorem pair_addSupp_spec {other : List Pt} (f : Facet) (hpos : PosPoly other) (hne : other ≠ []) :
    ∃ v ∈ other, ∀ x : ℝ × ℝ, pairDot (addSupp other f) x < ((addSupp other f).h : ℝ) →
      pairDot f x < (f.h : ℝ) + pairDot f v.toR := by
  obtain ⟨s, hs⟩ : ∃ s, maxDot f other = some s := by
    cases other with
    | nil => exact absurd rfl hne
    | cons p ps => exact ⟨_, rfl⟩
  obtain ⟨hsd, ⟨v, hv, hsv⟩, -⟩ := pair_maxDot_spec hpos hs
  refine ⟨v, hv, fun x hx => ?_⟩
  have hsd' : (0 : ℝ) < s.d := by exact_mod_cast hsd
  obtain ⟨hG, ha, hb, hh⟩ := pair_gcd3_spec (f.nx * s.d) (f.ny * s.d) (f.h * s.d + s.n)
  rw [pair_addSupp_some hs] at hx
  have key := pair_scaled_lt hG ha hb hh hx
  push_cast at key
  rw [← hsv]
  have h2 : (s.d : ℝ) * pairDot f x < s.d * ((f.h : ℝ) + (s.n : ℝ) / s.d) := by
    have e : (s.d : ℝ) * ((f.h : ℝ) + (s.n : ℝ) / s.d) = f.h * s.d + s.n := by field_simp
    rw [e]; simp only [pairDot]; linarith
  exact lt_of_mul_lt_mul_left h2 hsd'.le

/-! ### Step 1c: from the vertices to the hulls -/

theorem pair_hull_lt {f : Facet} {P Q : Poly} {c : ℝ}
    (h : ∀ p ∈ P, ∀ w ∈ Q, pairDot f p.toR - pairDot f w.toR < c) {x y : ℝ × ℝ}
    (hx : x ∈ hullR P) (hy : y ∈ hullR Q) : pairDot f x - pairDot f y < c := by
  have h1 : ∀ w ∈ Q, pairDot f x - c < pairDot f w.toR := by
    intro w hw
    have hconv : Convex ℝ {u : ℝ × ℝ | pairDot f u < c + pairDot f w.toR} :=
      convex_halfSpace_lt (pairDot_isLinear f) _
    have hsub : {u : ℝ × ℝ | ∃ p ∈ P, p.toR = u} ⊆
        {u : ℝ × ℝ | pairDot f u < c + pairDot f w.toR} := by
      rintro u ⟨p, hp, rfl⟩
      have := h p hp w hw
      show pairDot f p.toR < c + pairDot f w.toR
      linarith
    have hm : pairDot f x < c + pairDot f w.toR := convexHull_min hsub hconv hx
    linarith
  have hconv : Convex ℝ {u : ℝ × ℝ | pairDot f x - c < pairDot f u} :=
    convex_halfSpace_gt (pairDot_isLinear f) _
  have hsub : {u : ℝ × ℝ | ∃ p ∈ Q, p.toR = u} ⊆ {u : ℝ × ℝ | pairDot f x - c < pairDot f u} := by
    rintro u ⟨w, hw, rfl⟩
    exact h1 w hw
  have hm : pairDot f x - c < pairDot f y := convexHull_min hsub hconv hy
  linarith

/-- Step 1 for one facet `f` whose enlarged copy `addSupp other f` is tested. -/
theorem pair_supp_facet {other : List Pt} {fs : List Facet} {Pb X : Poly} (hpos : PosPoly other)
    (hne : other ≠ []) (hPb : PosPoly Pb) (hX : PosPoly X) (hchk : pairBinOk fs Pb X = true)
    {f : Facet} (hf : addSupp other f ∈ fs) {ci cj : ℝ × ℝ} (hci : ci ∈ hullR X)
    (hcj : cj ∈ hullR Pb) :
    ∃ v ∈ other, pairDot f (cj - ci) < (f.h : ℝ) + pairDot f v.toR := by
  obtain ⟨v, hv, hvx⟩ := pair_addSupp_spec f hpos hne
  refine ⟨v, hv, hvx _ ?_⟩
  rw [pairDot_sub]
  exact pair_hull_lt (fun p hp w hw => pairBinOk_facet hPb hX hchk hf hp hw) hcj hci

/-! ### Step 2: Helly -/

/-- All constraints of one shape and one constraint of the other have a common point:
a scaled vertex of the first shape. -/
theorem pair_one_side {FA : List Facet} {VA : List Pt} (d : ℝ × ℝ) (hpos : ∀ f ∈ FA, 0 < f.h)
    (hv : ∀ f ∈ FA, ∀ v ∈ VA, pairDot f v.toR ≤ (f.h : ℝ)) (f' : Facet) {v : Pt} (hvm : v ∈ VA)
    (hs : pairDot f' d < (f'.h : ℝ) + pairDot f' v.toR) :
    ∃ y : ℝ × ℝ, (∀ f ∈ FA, pairDot f y < (f.h : ℝ)) ∧ pairDot f' (d - y) < (f'.h : ℝ) := by
  by_cases hD : pairDot f' d < (f'.h : ℝ)
  · refine ⟨0, fun f hf => ?_, ?_⟩
    · have : (0 : ℝ) < f.h := by exact_mod_cast hpos f hf
      rw [pairDot_zero]; exact this
    · rw [sub_zero]; exact hD
  · have hD' : (f'.h : ℝ) ≤ pairDot f' d := not_lt.mp hD
    have hσpos : 0 < pairDot f' v.toR := by linarith
    have hq0 : 0 ≤ (pairDot f' d - f'.h) / pairDot f' v.toR :=
      div_nonneg (by linarith) hσpos.le
    have hq1 : (pairDot f' d - f'.h) / pairDot f' v.toR < 1 := by
      rw [div_lt_one hσpos]; linarith
    obtain ⟨τ, hτ⟩ : ∃ τ : ℝ, τ = ((pairDot f' d - f'.h) / pairDot f' v.toR + 1) / 2 := ⟨_, rfl⟩
    have hτ0 : 0 ≤ τ := by rw [hτ]; linarith
    have hτ1 : τ < 1 := by rw [hτ]; linarith
    have hτσ : τ * pairDot f' v.toR = (pairDot f' d - f'.h + pairDot f' v.toR) / 2 := by
      rw [hτ]; field_simp
    refine ⟨(τ * v.toR.1, τ * v.toR.2), fun f hf => ?_, ?_⟩
    · have h1 : (0 : ℝ) < f.h := by exact_mod_cast hpos f hf
      have h2 := hv f hf v hvm
      have e : pairDot f (τ * v.toR.1, τ * v.toR.2) = τ * pairDot f v.toR := by
        simp only [pairDot]; ring
      rw [e]
      have h3 : τ * pairDot f v.toR ≤ τ * f.h := mul_le_mul_of_nonneg_left h2 hτ0
      have h4 : τ * (f.h : ℝ) < 1 * f.h := mul_lt_mul_of_pos_right hτ1 h1
      linarith
    · have e : pairDot f' (d - (τ * v.toR.1, τ * v.toR.2)) =
          pairDot f' d - τ * pairDot f' v.toR := by
        simp only [pairDot, Prod.fst_sub, Prod.snd_sub]; ring
      rw [e, hτσ]; linarith

/-- Helly's theorem for the two families of open half-planes. -/
theorem pair_helly {FA FB : List Facet} {VA VB : List Pt} (d : ℝ × ℝ)
    (hApos : ∀ f ∈ FA, 0 < f.h) (hAv : ∀ f ∈ FA, ∀ v ∈ VA, pairDot f v.toR ≤ (f.h : ℝ))
    (hBpos : ∀ f ∈ FB, 0 < f.h) (hBv : ∀ f ∈ FB, ∀ v ∈ VB, pairDot f v.toR ≤ (f.h : ℝ))
    (hAs : ∀ f ∈ FA, ∃ w ∈ VB, pairDot f d < (f.h : ℝ) + pairDot f w.toR)
    (<INSTITUTION> : ∀ f ∈ FB, ∃ v ∈ VA, pairDot f d < (f.h : ℝ) + pairDot f v.toR) :
    ∃ y : ℝ × ℝ, (∀ f ∈ FA, pairDot f y < (f.h : ℝ)) ∧
      (∀ f ∈ FB, pairDot f (d - y) < (f.h : ℝ)) := by
  classical
  let F : Fin FA.length ⊕ Fin FB.length → Set (ℝ × ℝ) :=
    Sum.elim (fun i => {y : ℝ × ℝ | pairDot (FA.get i) y < ((FA.get i).h : ℝ)})
      (fun j => {y : ℝ × ℝ | pairDot (FB.get j) (d - y) < ((FB.get j).h : ℝ)})
  have hconv : ∀ i ∈ (Finset.univ : Finset (Fin FA.length ⊕ Fin FB.length)),
      Convex ℝ (F i) := by
    rintro (i | j) -
    · exact convex_halfSpace_lt (pairDot_isLinear _) _
    · have e : F (Sum.inr j) =
          {y : ℝ × ℝ | pairDot (FB.get j) d - ((FB.get j).h : ℝ) < pairDot (FB.get j) y} := by
        ext y
        show pairDot (FB.get j) (d - y) < ((FB.get j).h : ℝ) ↔
          pairDot (FB.get j) d - ((FB.get j).h : ℝ) < pairDot (FB.get j) y
        rw [pairDot_sub]
        constructor <;> intro h <;> linarith
      rw [e]
      exact convex_halfSpace_gt (pairDot_isLinear _) _
  have hint : ∀ I ⊆ (Finset.univ : Finset (Fin FA.length ⊕ Fin FB.length)),
      I.card ≤ Module.finrank ℝ (ℝ × ℝ) + 1 → (⋂ i ∈ I, F i).Nonempty := by
    intro I _ hcard
    have hfr : Module.finrank ℝ (ℝ × ℝ) = 2 := by simp
    rw [hfr] at hcard
    have hsplit := Finset.card_filter_add_card_filter_not (s := I)
      (fun i : Fin FA.length ⊕ Fin FB.length => i.isLeft = true)
    have hcases : (I.filter (fun i => i.isLeft = true)).card ≤ 1 ∨
        (I.filter (fun i => ¬ i.isLeft = true)).card ≤ 1 := by omega
    rcases hcases with hL | hR
    · -- at most one constraint of the first kind
      have huniq : ∀ i i' : Fin FA.length, Sum.inl i ∈ I → Sum.inl i' ∈ I → i = i' := by
        intro i i' hi hi'
        have := Finset.card_le_one.mp hL (Sum.inl i) (by simp [hi]) (Sum.inl i') (by simp [hi'])
        exact Sum.inl.inj this
      obtain ⟨y, hyA, hyB⟩ : ∃ y : ℝ × ℝ,
          (∀ i : Fin FA.length, Sum.inl i ∈ I → pairDot (FA.get i) y < ((FA.get i).h : ℝ)) ∧
          (∀ f ∈ FB, pairDot f (d - y) < (f.h : ℝ)) := by
        by_cases hex : ∃ i0 : Fin FA.length, Sum.inl i0 ∈ I
        · obtain ⟨i0, hi0⟩ := hex
          obtain ⟨w, hw, hs⟩ := hAs (FA.get i0) (List.get_mem _ _)
          obtain ⟨y', hy1, hy2⟩ := pair_one_side d hBpos hBv (FA.get i0) hw hs
          refine ⟨d - y', fun i hi => ?_, fun f hf => ?_⟩
          · rw [huniq i i0 hi hi0]; exact hy2
          · rw [sub_sub_cancel]; exact hy1 f hf
        · refine ⟨d, fun i hi => absurd ⟨i, hi⟩ hex, fun f hf => ?_⟩
          have : (0 : ℝ) < f.h := by exact_mod_cast hBpos f hf
          rw [sub_self, pairDot_zero]; exact this
      refine ⟨y, ?_⟩
      simp only [Set.mem_iInter]
      rintro (i | j) hi
      · exact hyA i hi
      · exact hyB _ (List.get_mem _ _)
    · -- at most one constraint of the second kind
      have huniq : ∀ j j' : Fin FB.length, Sum.inr j ∈ I → Sum.inr j' ∈ I → j = j' := by
        intro j j' hj hj'
        have := Finset.card_le_one.mp hR (Sum.inr j) (by simp [hj]) (Sum.inr j') (by simp [hj'])
        exact Sum.inr.inj this
      obtain ⟨y, hyA, hyB⟩ : ∃ y : ℝ × ℝ, (∀ f ∈ FA, pairDot f y < (f.h : ℝ)) ∧
          (∀ j : Fin FB.length, Sum.inr j ∈ I →
            pairDot (FB.get j) (d - y) < ((FB.get j).h : ℝ)) := by
        by_cases hex : ∃ j0 : Fin FB.length, Sum.inr j0 ∈ I
        · obtain ⟨j0, hj0⟩ := hex
          obtain ⟨v, hv, hs⟩ := <INSTITUTION> (FB.get j0) (List.get_mem _ _)
          obtain ⟨y, hy1, hy2⟩ := pair_one_side d hApos hAv (FB.get j0) hv hs
          refine ⟨y, hy1, fun j hj => ?_⟩
          rw [huniq j j0 hj hj0]; exact hy2
        · refine ⟨0, fun f hf => ?_, fun j hj => absurd ⟨j, hj⟩ hex⟩
          have : (0 : ℝ) < f.h := by exact_mod_cast hApos f hf
          rw [pairDot_zero]; exact this
      refine ⟨y, ?_⟩
      simp only [Set.mem_iInter]
      rintro (i | j) hj
      · exact hyA _ (List.get_mem _ _)
      · exact hyB j hj
  obtain ⟨y, hy⟩ := Convex.helly_theorem' hconv hint
  simp only [Set.mem_iInter] at hy
  refine ⟨y, fun f hf => ?_, fun f hf => ?_⟩
  · obtain ⟨i, rfl⟩ := List.mem_iff_get.mp hf
    exact hy (Sum.inl i) (Finset.mem_univ _)
  · obtain ⟨j, rfl⟩ := List.mem_iff_get.mp hf
    exact hy (Sum.inr j) (Finset.mem_univ _)

/-! ### The rule -/

theorem pair_rule {ua ub : ℤ × ℤ} {ra rb : ℤ} {ua' ub' : ℤ × ℤ} {ra' rb' : ℤ} {Ia Ib : Inner}
    (hA : InnerOK ua ub ra rb Ia) (hB : InnerOK ua' ub' ra' rb' Ib) {Pb X : Poly}
    (hPb : PosPoly Pb) (hX : PosPoly X) (hchk : pairBinOk (pairFacets Ia Ib) Pb X = true)
    {ci cj : ℝ × ℝ} (hci : ci ∈ hullR X) (hcj : cj ∈ hullR Pb) :
    ∃ z : ℝ × ℝ,
      (∀ f ∈ Ia.facets, (f.nx : ℝ) * (z.1 - ci.1) + (f.ny : ℝ) * (z.2 - ci.2) < (f.h : ℝ)) ∧
      (∀ f ∈ Ib.facets, (f.nx : ℝ) * (cj.1 - z.1) + (f.ny : ℝ) * (cj.2 - z.2) < (f.h : ℝ)) := by
  have hAs : ∀ f ∈ Ia.facets, ∃ w ∈ Ib.verts,
      pairDot f (cj - ci) < (f.h : ℝ) + pairDot f w.toR := fun f hf =>
    pair_supp_facet hB.vert_pos hB.verts_ne hPb hX hchk
      (List.mem_append.mpr (Or.inl (List.mem_map.mpr ⟨f, hf, rfl⟩))) hci hcj
  have <INSTITUTION> : ∀ f ∈ Ib.facets, ∃ v ∈ Ia.verts,
      pairDot f (cj - ci) < (f.h : ℝ) + pairDot f v.toR := fun f hf =>
    pair_supp_facet hA.vert_pos hA.verts_ne hPb hX hchk
      (List.mem_append.mpr (Or.inr (List.mem_map.mpr ⟨f, hf, rfl⟩))) hci hcj
  obtain ⟨y, hyA, hyB⟩ := pair_helly (cj - ci) hA.facet_pos
    (fun f hf v hv => pairDot_vert_le (hA.vert_pos v hv) (hA.vert_facet f hf v hv))
    hB.facet_pos
    (fun f hf v hv => pairDot_vert_le (hB.vert_pos v hv) (hB.vert_facet f hf v hv)) hAs <INSTITUTION>
  refine ⟨ci + y, fun f hf => ?_, fun f hf => ?_⟩
  · have h := hyA f hf
    simp only [pairDot] at h
    simp only [Prod.fst_add, Prod.snd_add]
    linarith
  · have h := hyB f hf
    simp only [pairDot, Prod.fst_sub, Prod.snd_sub] at h
    simp only [Prod.fst_add, Prod.snd_add]
    linarith

end SqCheck
