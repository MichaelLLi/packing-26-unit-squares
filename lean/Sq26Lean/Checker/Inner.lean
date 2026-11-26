import Sq26Lean.Checker.InnerVert

/-!
Soundness of the checker, part B2 (helper 2): the inner shape of a bin.

If `mkInner` accepts, the inner shape has the properties `InnerOK`.  The main point is `inside`:
a point that satisfies all facet inequalities strictly is `λ p + μ q` for two consecutive vertices
`p`, `q` of the cycle with `λ, μ ≥ 0` and `λ + μ < 1` (the facet offsets are positive and the
vertex set is centrally symmetric, so the cones of consecutive vertices cover the plane), and the
vertices lie in every closed unit square of the bin by `innerVertOk_sound`.
-/

namespace SqCheck

/-! ### Facets of the edges -/

/-- Every edge of the list has its facet in the collected list. -/
theorem collectFacets_mem : ∀ (es : List (Pt × Pt)) (fs : List Facet),
    collectFacets es = some fs → ∀ e ∈ es, ∃ f ∈ fs, edgeFacet e.1 e.2 = some f := by
  intro es
  induction es with
  | nil => intro fs _ e he; cases he
  | cons pq rest ih =>
    intro fs h e he
    obtain ⟨p, q⟩ := pq
    unfold collectFacets at h
    split at h
    · rename_i f fs' hf hrest
      cases h
      rcases List.mem_cons.mp he with rfl | he'
      · exact ⟨f, List.mem_cons_self, hf⟩
      · obtain ⟨f', hf', hef⟩ := ih fs' hrest e he'
        exact ⟨f', List.mem_cons_of_mem _ hf', hef⟩
    · cases h

theorem inner_gcd3_dvd (a b c : ℤ) : gcd3 a b c ∣ a ∧ gcd3 a b c ∣ b ∧ gcd3 a b c ∣ c := by
  unfold gcd3
  rw [Int.ofNat_eq_natCast]
  refine ⟨?_, ?_, ?_⟩
  · exact Int.natCast_dvd.mpr ((Nat.gcd_dvd_left _ _).trans (Nat.gcd_dvd_left _ _))
  · exact Int.natCast_dvd.mpr ((Nat.gcd_dvd_left _ _).trans (Nat.gcd_dvd_right _ _))
  · exact Int.natCast_dvd.mpr (Nat.gcd_dvd_right _ _)

theorem inner_gcd3_pos_of_ne {a b c : ℤ} (h : a ≠ 0 ∨ b ≠ 0) : 0 < gcd3 a b c := by
  unfold gcd3
  rw [Int.ofNat_eq_natCast]
  have : 0 < Nat.gcd (Nat.gcd a.natAbs b.natAbs) c.natAbs := by
    apply Nat.gcd_pos_of_pos_left
    rcases h with h | h
    · exact Nat.gcd_pos_of_pos_left _ (Int.natAbs_pos.mpr h)
    · exact Nat.gcd_pos_of_pos_right _ (Int.natAbs_pos.mpr h)
  exact_mod_cast this

/-- The facet of an edge is a positive multiple `1 / g` of the integer triple of the SPEC. -/
theorem edgeFacet_spec {p q : Pt} {f : Facet} (hp : 0 < p.d) (hf : edgeFacet p q = some f) :
    ∃ g : ℤ, 0 < g ∧
      g * f.nx = (q.y * p.d - p.y * q.d) * p.d ∧
      g * f.ny = (p.x * q.d - q.x * p.d) * p.d ∧
      g * f.h = (q.y * p.d - p.y * q.d) * p.x + (p.x * q.d - q.x * p.d) * p.y := by
  unfold edgeFacet at hf
  simp only at hf
  split at hf
  · cases hf
  · rename_i hne
    cases hf
    obtain ⟨d1, d2, d3⟩ := inner_gcd3_dvd ((q.y * p.d - p.y * q.d) * p.d) ((p.x * q.d - q.x * p.d) * p.d)
      ((q.y * p.d - p.y * q.d) * p.x + (p.x * q.d - q.x * p.d) * p.y)
    refine ⟨_, ?_, Int.mul_ediv_cancel' d1, Int.mul_ediv_cancel' d2, Int.mul_ediv_cancel' d3⟩
    apply inner_gcd3_pos_of_ne
    by_contra hcon
    apply hne
    have ha : (q.y * p.d - p.y * q.d) * p.d = 0 := by_contra fun h => hcon (Or.inl h)
    have hb : (p.x * q.d - q.x * p.d) * p.d = 0 := by_contra fun h => hcon (Or.inr h)
    have ha' : q.y * p.d - p.y * q.d = 0 := (mul_eq_zero.mp ha).resolve_right hp.ne'
    have hb' : p.x * q.d - q.x * p.d = 0 := (mul_eq_zero.mp hb).resolve_right hp.ne'
    rw [Bool.and_eq_true, beq_iff_eq, beq_iff_eq]
    exact ⟨ha', hb'⟩

/-- The strict facet inequality of the edge `p q` at `x`, in real coordinates. -/
theorem edgeFacet_real {p q : Pt} {f : Facet} (hp : 0 < p.d) (hq : 0 < q.d)
    (hf : edgeFacet p q = some f) {x : ℝ × ℝ}
    (hx : (f.nx : ℝ) * x.1 + (f.ny : ℝ) * x.2 < (f.h : ℝ)) :
    (p.toR.1 * x.2 - p.toR.2 * x.1) - (q.toR.1 * x.2 - q.toR.2 * x.1)
      < p.toR.1 * q.toR.2 - p.toR.2 * q.toR.1 := by
  obtain ⟨g, hg, e1, e2, e3⟩ := edgeFacet_spec hp hf
  have hpR : (0 : ℝ) < p.d := by exact_mod_cast hp
  have hqR : (0 : ℝ) < q.d := by exact_mod_cast hq
  have hgR : (0 : ℝ) < g := by exact_mod_cast hg
  have e1R : (g : ℝ) * f.nx = ((q.y : ℝ) * p.d - p.y * q.d) * p.d := by exact_mod_cast e1
  have e2R : (g : ℝ) * f.ny = ((p.x : ℝ) * q.d - q.x * p.d) * p.d := by exact_mod_cast e2
  have e3R : (g : ℝ) * f.h
      = ((q.y : ℝ) * p.d - p.y * q.d) * p.x + ((p.x : ℝ) * q.d - q.x * p.d) * p.y := by
    exact_mod_cast e3
  have hx' : (g : ℝ) * (f.nx * x.1 + f.ny * x.2) < g * f.h := mul_lt_mul_of_pos_left hx hgR
  have hpx : (p.x : ℝ) = p.toR.1 * p.d := by simp only [Pt.toR]; field_simp
  have hpy : (p.y : ℝ) = p.toR.2 * p.d := by simp only [Pt.toR]; field_simp
  have hqx : (q.x : ℝ) = q.toR.1 * q.d := by simp only [Pt.toR]; field_simp
  have hqy : (q.y : ℝ) = q.toR.2 * q.d := by simp only [Pt.toR]; field_simp
  rw [hpy, hqy] at e1R
  rw [hpx, hqx] at e2R
  rw [hpx, hpy, hqx, hqy] at e3R
  have hpos : (0 : ℝ) < p.d * p.d * q.d := by positivity
  apply lt_of_mul_lt_mul_left _ hpos.le
  calc (p.d : ℝ) * p.d * q.d * ((p.toR.1 * x.2 - p.toR.2 * x.1) - (q.toR.1 * x.2 - q.toR.2 * x.1))
      = g * (f.nx * x.1 + f.ny * x.2) := by linear_combination (-x.1) * e1R + (-x.2) * e2R
    _ < g * f.h := hx'
    _ = (p.d : ℝ) * p.d * q.d * (p.toR.1 * q.toR.2 - p.toR.2 * q.toR.1) := by
      linear_combination e3R

/-! ### The cycle of edges -/

theorem cycEdges_mem {l : List Pt} {i : ℕ} {a b : Pt} (ha : l[i]? = some a)
    (hb : l[(i + 1) % l.length]? = some b) : (a, b) ∈ cycEdges l := by
  have hi : i < l.length := by
    by_contra hcon
    rw [List.getElem?_eq_none (not_lt.mp hcon)] at ha
    cases ha
  unfold cycEdges
  rw [List.mem_iff_getElem?]
  refine ⟨i, ?_⟩
  rw [List.getElem?_zip_eq_some]
  refine ⟨ha, ?_⟩
  show (l.drop 1 ++ l.take 1)[i]? = some b
  by_cases h1 : i + 1 < l.length
  · rw [Nat.mod_eq_of_lt h1] at hb
    rw [List.getElem?_append_left (by rw [List.length_drop]; omega), List.getElem?_drop,
      Nat.add_comm]
    exact hb
  · have h2 : i + 1 = l.length := by omega
    rw [h2, Nat.mod_self] at hb
    rw [List.getElem?_append_right (by rw [List.length_drop]; omega)]
    have e : i - (List.drop 1 l).length = 0 := by rw [List.length_drop]; omega
    rw [e, List.getElem?_take_of_lt Nat.one_pos]
    exact hb

/-- If some vertex has `φ ≥ 0` and some vertex has `φ ≤ 0`, then some edge of the cycle goes from
a vertex with `φ ≥ 0` to a vertex with `φ ≤ 0`. -/
theorem cyc_cone {l : List Pt} (φ : Pt → ℝ) {a b : Pt} (ha : a ∈ l) (hb : b ∈ l)
    (hφa : 0 ≤ φ a) (hφb : φ b ≤ 0) :
    ∃ e ∈ cycEdges l, 0 ≤ φ e.1 ∧ φ e.2 ≤ 0 := by
  by_contra hcon
  have H : ∀ e ∈ cycEdges l, 0 ≤ φ e.1 → 0 < φ e.2 := by
    intro e he h1
    by_contra h2
    exact hcon ⟨e, he, h1, not_lt.mp h2⟩
  obtain ⟨i, hi⟩ := List.mem_iff_getElem?.mp ha
  obtain ⟨j, hj⟩ := List.mem_iff_getElem?.mp hb
  have hil : i < l.length := by
    by_contra hc
    rw [List.getElem?_eq_none (not_lt.mp hc)] at hi
    cases hi
  have hjl : j < l.length := by
    by_contra hc
    rw [List.getElem?_eq_none (not_lt.mp hc)] at hj
    cases hj
  have hn : 0 < l.length := by omega
  have claim : ∀ k : ℕ, ∀ x : Pt, l[(i + k + 1) % l.length]? = some x → 0 < φ x := by
    intro k
    induction k with
    | zero =>
      intro x hx
      exact H (a, x) (cycEdges_mem hi hx) hφa
    | succ k ih =>
      intro x hx
      have hm : (i + k + 1) % l.length < l.length := Nat.mod_lt _ hn
      have hy : l[(i + k + 1) % l.length]? = some (l[(i + k + 1) % l.length]'hm) :=
        List.getElem?_eq_getElem hm
      have hx' : l[((i + k + 1) % l.length + 1) % l.length]? = some x := by
        rw [Nat.mod_add_mod]; exact hx
      exact H (_, x) (cycEdges_mem hy hx') (ih _ hy).le
  have hb0 : 0 < φ b := by
    apply claim (j + (l.length - i - 1)) b
    have e : i + (j + (l.length - i - 1)) + 1 = j + l.length := by omega
    rw [e, Nat.add_mod_right, Nat.mod_eq_of_lt hjl]
    exact hj
  linarith

/-! ### A point of the cone of an edge -/

theorem cone_bound {P1 P2 Q1 Q2 x1 x2 a b : ℝ}
    (hp : 0 ≤ P1 * x2 - P2 * x1) (hq : Q1 * x2 - Q2 * x1 ≤ 0)
    (hlt : (P1 * x2 - P2 * x1) - (Q1 * x2 - Q2 * x1) < P1 * Q2 - P2 * Q1)
    (hP : |P1 * a + P2 * b| ≤ 1 / 2) (hQ : |Q1 * a + Q2 * b| ≤ 1 / 2) :
    |x1 * a + x2 * b| < 1 / 2 := by
  have hD : 0 < P1 * Q2 - P2 * Q1 := by linarith
  have key : (P1 * Q2 - P2 * Q1) * (x1 * a + x2 * b)
      = -(Q1 * x2 - Q2 * x1) * (P1 * a + P2 * b)
        + (P1 * x2 - P2 * x1) * (Q1 * a + Q2 * b) := by ring
  obtain ⟨hP1, hP2⟩ := abs_le.mp hP
  obtain ⟨hQ1, hQ2⟩ := abs_le.mp hQ
  have hl : 0 ≤ -(Q1 * x2 - Q2 * x1) := by linarith
  have u1 := mul_le_mul_of_nonneg_left hP2 hl
  have u2 := mul_le_mul_of_nonneg_left hQ2 hp
  have l1 := mul_le_mul_of_nonneg_left hP1 hl
  have l2 := mul_le_mul_of_nonneg_left hQ1 hp
  rw [abs_lt]
  constructor
  · apply lt_of_mul_lt_mul_left _ hD.le
    rw [key]; linarith
  · apply lt_of_mul_lt_mul_left _ hD.le
    rw [key]; linarith

/-! ### The field `inside` -/

theorem inner_inside {ua ub : ℤ × ℤ} {ra rb : ℤ} (hbin : BinOK ua ub ra rb) {verts : List Pt}
    {fs : List Facet} (hne : verts ≠ [])
    (hd : ∀ p ∈ verts, 0 < p.d) (hv : ∀ p ∈ verts, innerVertOk ua ub ra rb p = true)
    (hfs : collectFacets (cycEdges verts) = some fs)
    (hsym : centrallySymmetric verts = true)
    (x : ℝ × ℝ) (hx : ∀ f ∈ fs, (f.nx : ℝ) * x.1 + (f.ny : ℝ) * x.2 < (f.h : ℝ))
    (C S : ℝ) (hCS : C * C + S * S = 1) (hin : InBin ua ub ra rb C S) :
    |x.1 * C + x.2 * S| < 1 / 2 ∧ |-x.1 * S + x.2 * C| < 1 / 2 := by
  -- the antipode of a vertex
  have hsym' : ∀ v ∈ verts, ∃ w ∈ verts,
      w.toR.1 * x.2 - w.toR.2 * x.1 = -(v.toR.1 * x.2 - v.toR.2 * x.1) := by
    intro v hvm
    unfold centrallySymmetric at hsym
    have h1 := List.all_eq_true.mp hsym v hvm
    obtain ⟨w, hw, hwe⟩ := List.any_eq_true.mp h1
    rw [Bool.and_eq_true, beq_iff_eq, beq_iff_eq] at hwe
    obtain ⟨e1, e2⟩ := hwe
    refine ⟨w, hw, ?_⟩
    have hvd : (0 : ℝ) < v.d := by exact_mod_cast hd v hvm
    have hwd : (0 : ℝ) < w.d := by exact_mod_cast hd w hw
    have e1R : (w.x : ℝ) * v.d = -(v.x * w.d) := by exact_mod_cast e1
    have e2R : (w.y : ℝ) * v.d = -(v.y * w.d) := by exact_mod_cast e2
    have h1 : (w.x : ℝ) / w.d = -((v.x : ℝ) / v.d) := by
      rw [← neg_div, div_eq_div_iff hwd.ne' hvd.ne']; linarith
    have h2 : (w.y : ℝ) / w.d = -((v.y : ℝ) / v.d) := by
      rw [← neg_div, div_eq_div_iff hwd.ne' hvd.ne']; linarith
    simp only [Pt.toR]
    rw [h1, h2]; ring
  obtain ⟨v0, hv0⟩ := List.exists_mem_of_ne_nil verts hne
  obtain ⟨w0, hw0, hw0e⟩ := hsym' v0 hv0
  obtain ⟨a, ha, hφa, b, hb, hφb⟩ : ∃ a ∈ verts, 0 ≤ a.toR.1 * x.2 - a.toR.2 * x.1 ∧
      ∃ b ∈ verts, b.toR.1 * x.2 - b.toR.2 * x.1 ≤ 0 := by
    rcases le_total 0 (v0.toR.1 * x.2 - v0.toR.2 * x.1) with h0 | h0
    · exact ⟨v0, hv0, h0, w0, hw0, by linarith⟩
    · exact ⟨w0, hw0, by linarith, v0, hv0, h0⟩
  obtain ⟨⟨p, q⟩, he, hp0', hq0'⟩ :=
    cyc_cone (fun v : Pt => v.toR.1 * x.2 - v.toR.2 * x.1) ha hb hφa hφb
  have hp0 : 0 ≤ p.toR.1 * x.2 - p.toR.2 * x.1 := hp0'
  have hq0 : q.toR.1 * x.2 - q.toR.2 * x.1 ≤ 0 := hq0'
  have hpq := List.of_mem_zip he
  have hpm : p ∈ verts := hpq.1
  have hqm : q ∈ verts := by
    rcases List.mem_append.mp hpq.2 with h | h
    · exact List.mem_of_mem_drop h
    · exact List.mem_of_mem_take h
  obtain ⟨f, hf, hef⟩ := collectFacets_mem _ _ hfs (p, q) he
  have hlt := edgeFacet_real (hd p hpm) (hd q hqm) hef (hx f hf)
  have sp := innerVertOk_sound hbin (hd p hpm) (hv p hpm) hCS hin
  have sq := innerVertOk_sound hbin (hd q hqm) (hv q hqm) hCS hin
  constructor
  · exact cone_bound hp0 hq0 hlt sp.1 sq.1
  · have e1 : p.toR.1 * (-S) + p.toR.2 * C = -p.toR.1 * S + p.toR.2 * C := by ring
    have e2 : q.toR.1 * (-S) + q.toR.2 * C = -q.toR.1 * S + q.toR.2 * C := by ring
    have e3 : -x.1 * S + x.2 * C = x.1 * (-S) + x.2 * C := by ring
    rw [e3]
    exact cone_bound hp0 hq0 hlt (by rw [e1]; exact sp.2) (by rw [e2]; exact sq.2)

/-! ### The theorem -/

private theorem of_not_not_true {b : Bool} (h : ¬ ((!b) = true)) : b = true := by
  cases b
  · exact absurd rfl h
  · rfl

theorem mkInner_ok {ua ub : ℤ × ℤ} {ra rb : ℤ} {I : Inner} (hra : 0 < ra) (hrb : 0 < rb)
    (hna : ua.1 * ua.1 + ua.2 * ua.2 = ra * ra) (hnb : ub.1 * ub.1 + ub.2 * ub.2 = rb * rb)
    (h : mkInner ua ub ra rb = .ok I) : InnerOK ua ub ra rb I := by
  unfold mkInner at h
  simp only at h
  split at h
  · cases h
  rename_i h1
  split at h
  · cases h
  rename_i h2
  split at h
  · cases h
  rename_i h3
  split at h
  · cases h
  rename_i fs hfs
  split at h
  · cases h
  rename_i h4
  split at h
  · cases h
  rename_i h5
  split at h
  · cases h
  rename_i h6
  cases h
  have h1' := of_not_not_true h1
  rw [Bool.and_eq_true, decide_eq_true_eq, decide_eq_true_eq] at h1'
  have hbin : BinOK ua ub ra rb := ⟨hra, hrb, hna, hnb, h1'.1, h1'.2⟩
  have hd : ∀ p ∈ innerVerts ua ub ra rb, 0 < p.d := fun p hp =>
    of_decide_eq_true (List.all_eq_true.mp (of_not_not_true h2) p hp)
  have hv : ∀ p ∈ innerVerts ua ub ra rb, innerVertOk ua ub ra rb p = true :=
    List.all_eq_true.mp (of_not_not_true h3)
  have hfh : ∀ f ∈ fs, ∀ v ∈ innerVerts ua ub ra rb, f.nx * v.x + f.ny * v.y ≤ f.h * v.d :=
    fun f hf v hvm => of_decide_eq_true
      (List.all_eq_true.mp (List.all_eq_true.mp (of_not_not_true h4) f hf) v hvm)
  have hpos : ∀ f ∈ fs, 0 < f.h := fun f hf =>
    of_decide_eq_true (List.all_eq_true.mp (of_not_not_true h5) f hf)
  have hsym : centrallySymmetric (innerVerts ua ub ra rb) = true := of_not_not_true h6
  have hne : innerVerts ua ub ra rb ≠ [] := by simp [innerVerts]
  exact ⟨hpos, hd, hfh, hne, fun x hx C S hCS hin =>
    inner_inside hbin hne hd hv hfs hsym x hx C S hCS hin⟩

end SqCheck
