import Sq26Lean.Checker.Defs

/-!
Soundness of the checker, part D (helper 4): reasons 0, 1 and 2.

`c` is the centre and `θ` the angle of the square of the tile, `X` the removed piece, and
`(cos θ, sin θ)` lies in the bin.
-/

namespace SqCheck

/-- The four quarter turns. -/
private theorem loc_rot_cases (r : ℕ) :
    (∀ v, rot r v = v) ∨ (∀ v, rot r v = (-v.2, v.1)) ∨ (∀ v, rot r v = (-v.1, -v.2)) ∨
      (∀ v, rot r v = (v.2, -v.1)) := by
  have h4 : r % 4 = 0 ∨ r % 4 = 1 ∨ r % 4 = 2 ∨ r % 4 = 3 := by omega
  rcases h4 with h | h | h | h
  · left; intro v; simp [rot, h]
  · right; left; intro v; simp [rot, h]
  · right; right; left; intro v; simp [rot, h]
  · right; right; right; intro v; simp [rot, h]

/-- A strict linear inequality that holds at every listed vertex holds on the hull. -/
private theorem loc_hull {X : Poly} {a b k : ℝ} (h : ∀ w ∈ X, a * w.toR.1 + b * w.toR.2 < k)
    {c : ℝ × ℝ} (hc : c ∈ hullR X) : a * c.1 + b * c.2 < k := by
  have hconv : Convex ℝ {x : ℝ × ℝ | a * x.1 + b * x.2 < k} := by
    intro x hx y hy s t hs ht hst
    have hx' : a * x.1 + b * x.2 < k := hx
    have hy' : a * y.1 + b * y.2 < k := hy
    show a * (s • x + t • y).1 + b * (s • x + t • y).2 < k
    simp only [Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd, smul_eq_mul]
    have e : a * (s * x.1 + t * y.1) + b * (s * x.2 + t * y.2) =
        s * (a * x.1 + b * x.2) + t * (a * y.1 + b * y.2) := by ring
    rw [e]
    have hk : s * k + t * k = k := by rw [← add_mul, hst, one_mul]
    by_cases hs0 : 0 < s
    · have t1 := mul_lt_mul_of_pos_left hx' hs0
      have t2 := mul_le_mul_of_nonneg_left hy'.le ht
      linarith
    · have hs0' : s = 0 := le_antisymm (not_lt.mp hs0) hs
      have ht1 : t = 1 := by linarith
      rw [hs0', ht1]
      linarith
  unfold hullR at hc
  refine convexHull_min ?_ hconv hc
  intro x hx
  obtain ⟨p, hp, rfl⟩ := hx
  exact h p hp

/-- Combination of the two ends of the bin. -/
private theorem loc_comb {α β x1 x2 t1 t2 : ℝ} (hα : 0 ≤ α) (hβ : 0 ≤ β) (hαβ : 1 ≤ α + β)
    (h1 : x1 < t1) (h2 : x2 < t2) : α * x1 + β * x2 < α * t1 + β * t2 := by
  by_cases hα0 : 0 < α
  · have t1 := mul_lt_mul_of_pos_left h1 hα0
    have t2 := mul_le_mul_of_nonneg_left h2.le hβ
    linarith
  · have hα0' : α = 0 := le_antisymm (not_lt.mp hα0) hα
    have hβ0 : 0 < β := by linarith
    have t2 := mul_lt_mul_of_pos_left h2 hβ0
    rw [hα0']
    linarith

/-- The axis `J^e (cos θ, sin θ)` written with the two ends of the bin. -/
private theorem loc_rotE (e : ℕ) {ua ub : ℤ × ℤ} {ra rb : ℤ} {α β θ : ℝ}
    (hC : Real.cos θ = α * ((ua.1 : ℝ) / (ra : ℝ)) + β * ((ub.1 : ℝ) / (rb : ℝ)))
    (hS : Real.sin θ = α * ((ua.2 : ℝ) / (ra : ℝ)) + β * ((ub.2 : ℝ) / (rb : ℝ))) :
    (α * (((rot e ua).1 : ℝ) / ra) + β * (((rot e ub).1 : ℝ) / rb) = Real.cos θ ∧
      α * (((rot e ua).2 : ℝ) / ra) + β * (((rot e ub).2 : ℝ) / rb) = Real.sin θ) ∨
    (α * (((rot e ua).1 : ℝ) / ra) + β * (((rot e ub).1 : ℝ) / rb) = -Real.sin θ ∧
      α * (((rot e ua).2 : ℝ) / ra) + β * (((rot e ub).2 : ℝ) / rb) = Real.cos θ) ∨
    (α * (((rot e ua).1 : ℝ) / ra) + β * (((rot e ub).1 : ℝ) / rb) = -Real.cos θ ∧
      α * (((rot e ua).2 : ℝ) / ra) + β * (((rot e ub).2 : ℝ) / rb) = -Real.sin θ) ∨
    (α * (((rot e ua).1 : ℝ) / ra) + β * (((rot e ub).1 : ℝ) / rb) = Real.sin θ ∧
      α * (((rot e ua).2 : ℝ) / ra) + β * (((rot e ub).2 : ℝ) / rb) = -Real.cos θ) := by
  rcases loc_rot_cases e with h | h | h | h
  · left
    rw [h, h]
    exact ⟨hC.symm, hS.symm⟩
  · right; left
    rw [h, h, hC, hS]
    constructor <;> (push_cast; ring)
  · right; right; left
    rw [h, h, hC, hS]
    constructor <;> (push_cast; ring)
  · right; right; right
    rw [h, h, hC, hS]
    constructor <;> (push_cast; ring)

/-- The value along any of the four signed axes is at most the own norm. -/
private theorem loc_own_ge {θ E1 E2 : ℝ}
    (hE : (E1 = Real.cos θ ∧ E2 = Real.sin θ) ∨ (E1 = -Real.sin θ ∧ E2 = Real.cos θ) ∨
      (E1 = -Real.cos θ ∧ E2 = -Real.sin θ) ∨ (E1 = Real.sin θ ∧ E2 = -Real.cos θ))
    (c p : ℝ × ℝ) : E1 * (p.1 - c.1) + E2 * (p.2 - c.2) ≤ Sq26.ownNorm c θ p := by
  unfold Sq26.ownNorm Sq26.ucoord Sq26.vcoord
  rcases hE with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · exact le_trans (le_of_eq (by ring)) (le_trans (le_abs_self _) (le_max_left _ _))
  · exact le_trans (le_of_eq (by ring)) (le_trans (le_abs_self _) (le_max_right _ _))
  · exact le_trans (le_of_eq (by ring)) (le_trans (neg_le_abs _) (le_max_left _ _))
  · exact le_trans (le_of_eq (by ring)) (le_trans (neg_le_abs _) (le_max_right _ _))

/-- If the values along the four signed axes are below `V`, so is the own norm. -/
private theorem loc_own_lt {θ E1 E2 V : ℝ}
    (hE : (E1 = Real.cos θ ∧ E2 = Real.sin θ) ∨ (E1 = -Real.sin θ ∧ E2 = Real.cos θ) ∨
      (E1 = -Real.cos θ ∧ E2 = -Real.sin θ) ∨ (E1 = Real.sin θ ∧ E2 = -Real.cos θ))
    (c q : ℝ × ℝ) (h0 : E1 * (q.1 - c.1) + E2 * (q.2 - c.2) < V)
    (h1 : -E2 * (q.1 - c.1) + E1 * (q.2 - c.2) < V)
    (h2 : -(E1 * (q.1 - c.1) + E2 * (q.2 - c.2)) < V)
    (h3 : -(-E2 * (q.1 - c.1) + E1 * (q.2 - c.2)) < V) : Sq26.ownNorm c θ q < V := by
  unfold Sq26.ownNorm Sq26.ucoord Sq26.vcoord
  rw [max_lt_iff, abs_lt, abs_lt]
  rcases hE with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;>
    refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> linarith

/-- Reason 0 at one end of the bin, on the hull. -/
private theorem loc_core_pt {U : ℤ × ℤ} {R : ℤ} (hR : 0 < R) {rho : Frac} (hρd : 0 < rho.d)
    {m : Pt} (hm : 0 < m.d) (e : ℕ) {X : Poly} (hX : PosPoly X)
    (h : coreOk U R rho m e X = true) {c : ℝ × ℝ} (hc : c ∈ hullR X) :
    rho.toR < ((rot e U).1 : ℝ) / R * (m.toR.1 - c.1) +
      ((rot e U).2 : ℝ) / R * (m.toR.2 - c.2) := by
  simp only [coreOk, List.all_eq_true, decide_eq_true_eq] at h
  generalize rot e U = F at h ⊢
  have hRR : (0 : ℝ) < R := by exact_mod_cast hR
  have hρR : (0 : ℝ) < rho.d := by exact_mod_cast hρd
  have hmR : (0 : ℝ) < m.d := by exact_mod_cast hm
  have key : ∀ w ∈ X, ((F.1 : ℝ) / R) * w.toR.1 + ((F.2 : ℝ) / R) * w.toR.2 <
      (F.1 : ℝ) / R * m.toR.1 + (F.2 : ℝ) / R * m.toR.2 - rho.toR := by
    intro w hw
    have hwR : (0 : ℝ) < w.d := by exact_mod_cast hX w hw
    have hi := h w hw
    have hiR : (rho.n : ℝ) * R * (m.d * w.d) <
        ((F.1 : ℝ) * (m.x * w.d - w.x * m.d) + F.2 * (m.y * w.d - w.y * m.d)) * rho.d := by
      exact_mod_cast hi
    show ((F.1 : ℝ) / R) * ((w.x : ℝ) / w.d) + ((F.2 : ℝ) / R) * ((w.y : ℝ) / w.d) <
      (F.1 : ℝ) / R * ((m.x : ℝ) / m.d) + (F.2 : ℝ) / R * ((m.y : ℝ) / m.d) - (rho.n : ℝ) / rho.d
    have e1 : ((F.1 : ℝ) / R * ((m.x : ℝ) / m.d) + (F.2 : ℝ) / R * ((m.y : ℝ) / m.d) -
          (rho.n : ℝ) / rho.d) -
        (((F.1 : ℝ) / R) * ((w.x : ℝ) / w.d) + ((F.2 : ℝ) / R) * ((w.y : ℝ) / w.d)) =
        (((F.1 : ℝ) * (m.x * w.d - w.x * m.d) + F.2 * (m.y * w.d - w.y * m.d)) * rho.d -
          (rho.n : ℝ) * R * (m.d * w.d)) / (R * m.d * w.d * rho.d) := by
      field_simp; ring
    have hpos : 0 < (((F.1 : ℝ) * (m.x * w.d - w.x * m.d) + F.2 * (m.y * w.d - w.y * m.d)) * rho.d -
          (rho.n : ℝ) * R * (m.d * w.d)) / (R * m.d * w.d * rho.d) :=
      div_pos (by linarith) (mul_pos (mul_pos (mul_pos hRR hmR) hwR) hρR)
    rw [← e1] at hpos
    linarith
  have := loc_hull key hc
  linarith

/-- Reason 1 at one end of the bin, on the hull: the four signed axes. -/
private theorem loc_near_pt {U : ℤ × ℤ} {R : ℤ} (hR : 0 < R) {m q : Pt} (hm : 0 < m.d)
    (hq : 0 < q.d) (e : ℕ) {X : Poly} (hX : PosPoly X) (h : nearOk U m q e X = true)
    {c : ℝ × ℝ} (hc : c ∈ hullR X) :
    (((rot e U).1 : ℝ) / R * (q.toR.1 - c.1) + ((rot e U).2 : ℝ) / R * (q.toR.2 - c.2) <
      ((rot e U).1 : ℝ) / R * (m.toR.1 - c.1) + ((rot e U).2 : ℝ) / R * (m.toR.2 - c.2)) ∧
    (-(((rot e U).2 : ℝ) / R) * (q.toR.1 - c.1) + ((rot e U).1 : ℝ) / R * (q.toR.2 - c.2) <
      ((rot e U).1 : ℝ) / R * (m.toR.1 - c.1) + ((rot e U).2 : ℝ) / R * (m.toR.2 - c.2)) ∧
    (-(((rot e U).1 : ℝ) / R * (q.toR.1 - c.1) + ((rot e U).2 : ℝ) / R * (q.toR.2 - c.2)) <
      ((rot e U).1 : ℝ) / R * (m.toR.1 - c.1) + ((rot e U).2 : ℝ) / R * (m.toR.2 - c.2)) ∧
    (-(-(((rot e U).2 : ℝ) / R) * (q.toR.1 - c.1) + ((rot e U).1 : ℝ) / R * (q.toR.2 - c.2)) <
      ((rot e U).1 : ℝ) / R * (m.toR.1 - c.1) + ((rot e U).2 : ℝ) / R * (m.toR.2 - c.2)) := by
  simp only [nearOk, List.all_eq_true, decide_eq_true_eq, List.mem_range] at h
  generalize rot e U = F at h ⊢
  have hRR : (0 : ℝ) < R := by exact_mod_cast hR
  have hqR : (0 : ℝ) < q.d := by exact_mod_cast hq
  have hmR : (0 : ℝ) < m.d := by exact_mod_cast hm
  have gen : ∀ g1 g2 : ℤ,
      (∀ w ∈ X, (F.1 * (m.x * w.d - w.x * m.d) + F.2 * (m.y * w.d - w.y * m.d)) * q.d >
        (g1 * (q.x * w.d - w.x * q.d) + g2 * (q.y * w.d - w.y * q.d)) * m.d) →
      (g1 : ℝ) / R * (q.toR.1 - c.1) + (g2 : ℝ) / R * (q.toR.2 - c.2) <
        (F.1 : ℝ) / R * (m.toR.1 - c.1) + (F.2 : ℝ) / R * (m.toR.2 - c.2) := by
    intro g1 g2 hg
    have key : ∀ w ∈ X, ((F.1 : ℝ) / R - (g1 : ℝ) / R) * w.toR.1 +
        ((F.2 : ℝ) / R - (g2 : ℝ) / R) * w.toR.2 <
        (F.1 : ℝ) / R * m.toR.1 + (F.2 : ℝ) / R * m.toR.2 -
          ((g1 : ℝ) / R * q.toR.1 + (g2 : ℝ) / R * q.toR.2) := by
      intro w hw
      have hwR : (0 : ℝ) < w.d := by exact_mod_cast hX w hw
      have hi := hg w hw
      have hiR : ((g1 : ℝ) * (q.x * w.d - w.x * q.d) + g2 * (q.y * w.d - w.y * q.d)) * m.d <
          ((F.1 : ℝ) * (m.x * w.d - w.x * m.d) + F.2 * (m.y * w.d - w.y * m.d)) * q.d := by
        exact_mod_cast hi
      show ((F.1 : ℝ) / R - (g1 : ℝ) / R) * ((w.x : ℝ) / w.d) +
        ((F.2 : ℝ) / R - (g2 : ℝ) / R) * ((w.y : ℝ) / w.d) <
        (F.1 : ℝ) / R * ((m.x : ℝ) / m.d) + (F.2 : ℝ) / R * ((m.y : ℝ) / m.d) -
          ((g1 : ℝ) / R * ((q.x : ℝ) / q.d) + (g2 : ℝ) / R * ((q.y : ℝ) / q.d))
      have e1 : ((F.1 : ℝ) / R * ((m.x : ℝ) / m.d) + (F.2 : ℝ) / R * ((m.y : ℝ) / m.d) -
            ((g1 : ℝ) / R * ((q.x : ℝ) / q.d) + (g2 : ℝ) / R * ((q.y : ℝ) / q.d))) -
          (((F.1 : ℝ) / R - (g1 : ℝ) / R) * ((w.x : ℝ) / w.d) +
            ((F.2 : ℝ) / R - (g2 : ℝ) / R) * ((w.y : ℝ) / w.d)) =
          (((F.1 : ℝ) * (m.x * w.d - w.x * m.d) + F.2 * (m.y * w.d - w.y * m.d)) * q.d -
            ((g1 : ℝ) * (q.x * w.d - w.x * q.d) + g2 * (q.y * w.d - w.y * q.d)) * m.d) /
            (R * m.d * q.d * w.d) := by
        field_simp; ring
      have hpos : 0 < (((F.1 : ℝ) * (m.x * w.d - w.x * m.d) + F.2 * (m.y * w.d - w.y * m.d)) * q.d -
            ((g1 : ℝ) * (q.x * w.d - w.x * q.d) + g2 * (q.y * w.d - w.y * q.d)) * m.d) /
            (R * m.d * q.d * w.d) :=
        div_pos (by linarith) (mul_pos (mul_pos (mul_pos hRR hmR) hqR) hwR)
      rw [← e1] at hpos
      linarith
    have := loc_hull key hc
    linarith
  have g0 := gen F.1 F.2 (fun w hw => h w hw 0 (by norm_num))
  have g1 := gen (-F.2) F.1 (fun w hw => h w hw 1 (by norm_num))
  have g2 := gen (-F.1) (-F.2) (fun w hw => h w hw 2 (by norm_num))
  have g3 := gen F.2 (-F.1) (fun w hw => h w hw 3 (by norm_num))
  simp only [Int.cast_neg, neg_div] at g1 g2 g3
  refine ⟨g0, ?_, ?_, ?_⟩ <;> linarith

/-- Reason 0: the mark of the tile is farther than `rho` from the centre in the own norm. -/
theorem core_rule {ua ub : ℤ × ℤ} {ra rb : ℤ} (hra : 0 < ra) (hrb : 0 < rb) {rho : Frac}
    (hρd : 0 < rho.d) (hρn : 0 < rho.n) {m : Pt} (hm : 0 < m.d) (e : ℕ) {X : Poly}
    (hX : PosPoly X) (h1 : coreOk ua ra rho m e X = true) (h2 : coreOk ub rb rho m e X = true)
    {θ : ℝ} (hbin : InBin ua ub ra rb (Real.cos θ) (Real.sin θ)) {c : ℝ × ℝ}
    (hc : c ∈ hullR X) : rho.toR < Sq26.ownNorm c θ m.toR := by
  obtain ⟨α, β, hα, hβ, hαβ, hC, hS⟩ := hbin
  have ga := loc_core_pt hra hρd hm e hX h1 hc
  have gb := loc_core_pt hrb hρd hm e hX h2 hc
  have hρ : 0 < rho.toR :=
    div_pos (by exact_mod_cast hρn) (by exact_mod_cast hρd)
  have cmb := loc_comb hα hβ hαβ ga gb
  have hρ' : 1 * rho.toR ≤ (α + β) * rho.toR := mul_le_mul_of_nonneg_right hαβ hρ.le
  refine lt_of_lt_of_le ?_ (loc_own_ge (loc_rotE e hC hS) c m.toR)
  linarith

/-- Reason 1: the mark `q` is nearer to the centre than the mark `m` of the tile. -/
theorem near_rule {ua ub : ℤ × ℤ} {ra rb : ℤ} (hra : 0 < ra) (hrb : 0 < rb) {m q : Pt}
    (hm : 0 < m.d) (hq : 0 < q.d) (e : ℕ) {X : Poly} (hX : PosPoly X)
    (h1 : nearOk ua m q e X = true) (h2 : nearOk ub m q e X = true)
    {θ : ℝ} (hbin : InBin ua ub ra rb (Real.cos θ) (Real.sin θ)) {c : ℝ × ℝ}
    (hc : c ∈ hullR X) : Sq26.ownNorm c θ q.toR < Sq26.ownNorm c θ m.toR := by
  obtain ⟨α, β, hα, hβ, hαβ, hC, hS⟩ := hbin
  obtain ⟨a0, a1, a2, a3⟩ := loc_near_pt hra hm hq e hX h1 hc
  obtain ⟨b0, b1, b2, b3⟩ := loc_near_pt hrb hm hq e hX h2 hc
  have c0 := loc_comb hα hβ hαβ a0 b0
  have c1 := loc_comb hα hβ hαβ a1 b1
  have c2 := loc_comb hα hβ hαβ a2 b2
  have c3 := loc_comb hα hβ hαβ a3 b3
  have hE := loc_rotE e hC hS
  refine lt_of_lt_of_le (loc_own_lt hE c q.toR ?_ ?_ ?_ ?_) (loc_own_ge hE c m.toR) <;> linarith

/-- Reason 2: the mark `q` lies in the open square. -/
theorem avoid_rule {ua ub : ℤ × ℤ} {ra rb : ℤ} {I : Inner} (hI : InnerOK ua ub ra rb I) {q : Pt}
    (hq : 0 < q.d) {X : Poly} (hX : PosPoly X) (h : avoidOk I.facets q X = true)
    {θ : ℝ} (hbin : InBin ua ub ra rb (Real.cos θ) (Real.sin θ)) {c : ℝ × ℝ}
    (hc : c ∈ hullR X) : q.toR ∈ Sq26.openSquare c θ := by
  simp only [avoidOk, List.all_eq_true, decide_eq_true_eq] at h
  have hqR : (0 : ℝ) < q.d := by exact_mod_cast hq
  have hfac : ∀ f ∈ I.facets,
      (f.nx : ℝ) * (q.toR.1 - c.1) + (f.ny : ℝ) * (q.toR.2 - c.2) < (f.h : ℝ) := by
    intro f hf
    have key : ∀ w ∈ X, (-(f.nx : ℝ)) * w.toR.1 + (-(f.ny : ℝ)) * w.toR.2 <
        (f.h : ℝ) - ((f.nx : ℝ) * q.toR.1 + (f.ny : ℝ) * q.toR.2) := by
      intro w hw
      have hwR : (0 : ℝ) < w.d := by exact_mod_cast hX w hw
      have hi := h w hw f hf
      have hiR : (f.nx : ℝ) * (q.x * w.d - w.x * q.d) + f.ny * (q.y * w.d - w.y * q.d) <
          f.h * (q.d * w.d) := by
        exact_mod_cast hi
      show (-(f.nx : ℝ)) * ((w.x : ℝ) / w.d) + (-(f.ny : ℝ)) * ((w.y : ℝ) / w.d) <
        (f.h : ℝ) - ((f.nx : ℝ) * ((q.x : ℝ) / q.d) + (f.ny : ℝ) * ((q.y : ℝ) / q.d))
      have e1 : ((f.h : ℝ) - ((f.nx : ℝ) * ((q.x : ℝ) / q.d) + (f.ny : ℝ) * ((q.y : ℝ) / q.d))) -
          ((-(f.nx : ℝ)) * ((w.x : ℝ) / w.d) + (-(f.ny : ℝ)) * ((w.y : ℝ) / w.d)) =
          ((f.h : ℝ) * (q.d * w.d) -
            ((f.nx : ℝ) * (q.x * w.d - w.x * q.d) + f.ny * (q.y * w.d - w.y * q.d))) /
            (q.d * w.d) := by
        field_simp; ring
      have hpos : 0 < ((f.h : ℝ) * (q.d * w.d) -
            ((f.nx : ℝ) * (q.x * w.d - w.x * q.d) + f.ny * (q.y * w.d - w.y * q.d))) /
            (q.d * w.d) :=
        div_pos (by linarith) (mul_pos hqR hwR)
      rw [← e1] at hpos
      linarith
    have := loc_hull key hc
    linarith
  have hCS : Real.cos θ * Real.cos θ + Real.sin θ * Real.sin θ = 1 := by
    have := Real.cos_sq_add_sin_sq θ
    nlinarith
  exact hI.inside (q.toR.1 - c.1, q.toR.2 - c.2) hfac _ _ hCS hbin

end SqCheck
