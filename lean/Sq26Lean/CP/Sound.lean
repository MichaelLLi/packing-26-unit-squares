import Sq26Lean.Framework.AngleReduction
import Sq26Lean.CP.CheckDefs
import Sq26Lean.CP.Marks

/-!
Soundness of the checker of `CheckDefs.lean` for the core property (agent L1).

`cp_of_chain`: if the bins between the consecutive parameters of a list from 0 to 1 all pass the
test `binOKt`, then `CP L mk ρ` holds.  The angle is reduced to `[0, π/2)` with the lemmas of
agent L2 (`Framework/AngleReduction.lean`); the rest is elementary.
-/

namespace Sq26

namespace CPCheck

/-! ### Soundness: lists -/

theorem mem_insertBy {α : Type} (lt : α → α → Bool) (a : α) :
    ∀ (l : List α) (x : α), x ∈ insertBy lt a l → x = a ∨ x ∈ l
  | [], x, h => by
      simp only [insertBy, List.mem_singleton] at h
      exact Or.inl h
  | b :: l, x, h => by
      simp only [insertBy] at h
      split at h
      · rcases List.mem_cons.mp h with h' | h'
        · exact Or.inr (List.mem_cons.mpr (Or.inl h'))
        · rcases mem_insertBy lt a l x h' with h1 | h1
          · exact Or.inl h1
          · exact Or.inr (List.mem_cons.mpr (Or.inr h1))
      · rcases List.mem_cons.mp h with h' | h'
        · exact Or.inl h'
        · exact Or.inr h'

theorem mem_isort {α : Type} (lt : α → α → Bool) :
    ∀ (l : List α) (x : α), x ∈ isort lt l → x ∈ l
  | [], x, h => by
      simp only [isort] at h
      exact h
  | a :: l, x, h => by
      simp only [isort] at h
      rcases mem_insertBy lt a _ x h with h' | h'
      · exact List.mem_cons.mpr (Or.inl h')
      · exact List.mem_cons.mpr (Or.inr (mem_isort lt l x h'))

/-- Every point above the start and up to the reach of the sweep lies in an interval. -/
theorem sweep_cover : ∀ (ivs : List (ℚ × ℚ)) (r : ℚ) (η : ℝ), (r : ℝ) < η →
    η ≤ ((sweep r ivs : ℚ) : ℝ) → ∃ iv ∈ ivs, ((iv.1 : ℚ) : ℝ) ≤ η ∧ η ≤ ((iv.2 : ℚ) : ℝ)
  | [], r, η, h1, h2 => by
      simp only [sweep] at h2
      exact absurd h2 (not_le.mpr h1)
  | iv :: rest, r, η, h1, h2 => by
      simp only [sweep] at h2
      by_cases hc : iv.1 ≤ r
      · rw [if_pos hc] at h2
        by_cases hη : η ≤ ((max r iv.2 : ℚ) : ℝ)
        · refine ⟨iv, List.mem_cons.mpr (Or.inl rfl), ?_, ?_⟩
          · have hc' : ((iv.1 : ℚ) : ℝ) ≤ (r : ℝ) := by exact_mod_cast hc
            linarith
          · rw [Rat.cast_max] at hη
            rcases le_max_iff.mp hη with h | h
            · exact absurd h (not_le.mpr h1)
            · exact h
        · obtain ⟨iv', hmem, h3⟩ := sweep_cover rest _ η (not_le.mp hη) h2
          exact ⟨iv', List.mem_cons.mpr (Or.inr hmem), h3⟩
      · rw [if_neg hc] at h2
        obtain ⟨iv', hmem, h3⟩ := sweep_cover rest r η h1 h2
        exact ⟨iv', List.mem_cons.mpr (Or.inr hmem), h3⟩

/-- If the sweep moved, its starting point lies in an interval. -/
theorem sweep_start : ∀ (ivs : List (ℚ × ℚ)) (r : ℚ), r < sweep r ivs →
    ∃ iv ∈ ivs, iv.1 ≤ r ∧ r ≤ iv.2
  | [], r, h => by
      simp only [sweep] at h
      exact absurd h (lt_irrefl _)
  | iv :: rest, r, h => by
      simp only [sweep] at h
      by_cases hc : iv.1 ≤ r
      · rw [if_pos hc] at h
        by_cases h2 : r ≤ iv.2
        · exact ⟨iv, List.mem_cons.mpr (Or.inl rfl), hc, h2⟩
        · rw [max_eq_left (not_le.mp h2).le] at h
          obtain ⟨iv', hmem, h3⟩ := sweep_start rest r h
          exact ⟨iv', List.mem_cons.mpr (Or.inr hmem), h3⟩
      · rw [if_neg hc] at h
        obtain ⟨iv', hmem, h3⟩ := sweep_start rest r h
        exact ⟨iv', List.mem_cons.mpr (Or.inr hmem), h3⟩

/-- Discrete intermediate value: if `g` is at most `ξ` at the first element and at least `ξ` at
the last element of a list with at least two elements, then two consecutive elements `x, y` have
`g x ≤ ξ ≤ g y`. -/
theorem chain_ivt (f : ℚ → ℚ → Bool) (g : ℚ → ℝ) : ∀ (l : List ℚ) (a : ℚ) (ξ : ℝ), l ≠ [] →
    chainAll f a l = true → g a ≤ ξ → ξ ≤ g (lastOf a l) →
    ∃ x y : ℚ, f x y = true ∧ g x ≤ ξ ∧ ξ ≤ g y
  | [], _, _, hl, _, _, _ => absurd rfl hl
  | b :: rest, a, ξ, _, h, h1, h2 => by
      simp only [chainAll, Bool.and_eq_true] at h
      by_cases hb : ξ ≤ g b
      · exact ⟨a, b, h.1, h1, hb⟩
      · cases rest with
        | nil =>
            simp only [lastOf] at h2
            exact absurd h2 hb
        | cons b' rest' =>
            exact chain_ivt f g (b' :: rest') b ξ (List.cons_ne_nil _ _) h.2 (not_le.mp hb).le h2

/-! ### Soundness: geometry -/

open Real

/-- The point with own coordinates `(x, y)` in the square `(c, θ)` belongs to the square when
`|x|, |y| ≤ 1/2`. -/
theorem own_point_mem (c : Pt) (θ x y : ℝ) (hx : |x| ≤ 1 / 2) (hy : |y| ≤ 1 / 2) :
    ((c.1 + x * cos θ - y * sin θ, c.2 + x * sin θ + y * cos θ) : Pt) ∈ unitSquare c θ := by
  have hu : ucoord c θ (c.1 + x * cos θ - y * sin θ, c.2 + x * sin θ + y * cos θ) = x := by
    simp only [ucoord]
    linear_combination x * cos_sq_add_sin_sq θ
  have hv : vcoord c θ (c.1 + x * cos θ - y * sin θ, c.2 + x * sin θ + y * cos θ) = y := by
    simp only [vcoord]
    linear_combination y * cos_sq_add_sin_sq θ
  exact ⟨by rw [hu]; exact hx, by rw [hv]; exact hy⟩

/-- The centre of a unit square in the board lies in `[h, L - h]²`, `h = (cos θ + sin θ)/2`. -/
theorem center_bounds {c : Pt} {θ L : ℝ} (hin : unitSquare c θ ⊆ board L) :
    (cos θ + sin θ) / 2 ≤ c.1 ∧ c.1 ≤ L - (cos θ + sin θ) / 2 ∧
      (cos θ + sin θ) / 2 ≤ c.2 ∧ c.2 ≤ L - (cos θ + sin θ) / 2 := by
  have hp : |(1 / 2 : ℝ)| ≤ 1 / 2 := by rw [abs_of_pos (by norm_num)]
  have hn : |(-(1 / 2) : ℝ)| ≤ 1 / 2 := by rw [abs_neg]; exact hp
  have b1 : 0 ≤ c.1 + -(1 / 2) * cos θ - 1 / 2 * sin θ :=
    (hin (own_point_mem c θ (-(1 / 2)) (1 / 2) hn hp)).1
  have b2 : c.1 + 1 / 2 * cos θ - -(1 / 2) * sin θ ≤ L :=
    (hin (own_point_mem c θ (1 / 2) (-(1 / 2)) hp hn)).2.1
  have b3 : 0 ≤ c.2 + -(1 / 2) * sin θ + -(1 / 2) * cos θ :=
    (hin (own_point_mem c θ (-(1 / 2)) (-(1 / 2)) hn hn)).2.2.1
  have b4 : c.2 + 1 / 2 * sin θ + 1 / 2 * cos θ ≤ L :=
    (hin (own_point_mem c θ (1 / 2) (1 / 2) hp hp)).2.2.2
  refine ⟨by linarith, by linarith, by linarith, by linarith⟩

/-- Comparison of the own norms of two frames.  `(C, S)` and `(cm, sm)` are unit vectors,
`δ` bounds the sine of the angle between them and the cosine is not negative.  If the vector
`p` has own norm at most `ρ'` in the frame `(cm, sm)` and `(1 + δ) ρ' ≤ ρ`, then it has own norm
at most `ρ` in the frame `(C, S)`. -/
theorem ownNorm_le_of_mid {C S cm sm δ ρ' ρ p1 p2 : ℝ} (hCS : C * C + S * S = 1)
    (hm : cm * cm + sm * sm = 1) (ha0 : 0 ≤ C * cm + S * sm) (hb : |S * cm - C * sm| ≤ δ)
    (hρ : (1 + δ) * ρ' ≤ ρ) (hξ : |p1 * cm + p2 * sm| ≤ ρ') (hη : |-p1 * sm + p2 * cm| ≤ ρ') :
    |p1 * C + p2 * S| ≤ ρ ∧ |-p1 * S + p2 * C| ≤ ρ := by
  have hab : (C * cm + S * sm) * (C * cm + S * sm) + (S * cm - C * sm) * (S * cm - C * sm) = 1 := by
    linear_combination (cm * cm + sm * sm) * hCS + hm
  have ha1 : C * cm + S * sm ≤ 1 := by
    nlinarith [mul_self_nonneg (S * cm - C * sm)]
  have hδ : 0 ≤ δ := le_trans (abs_nonneg _) hb
  have hρ' : 0 ≤ ρ' := le_trans (abs_nonneg _) hξ
  have e1 : p1 * C + p2 * S =
      (C * cm + S * sm) * (p1 * cm + p2 * sm) + (S * cm - C * sm) * (-p1 * sm + p2 * cm) := by
    linear_combination -(p1 * C + p2 * S) * hm
  have e2 : -p1 * S + p2 * C =
      -(S * cm - C * sm) * (p1 * cm + p2 * sm) + (C * cm + S * sm) * (-p1 * sm + p2 * cm) := by
    linear_combination (p1 * S - p2 * C) * hm
  have h1 : |(C * cm + S * sm) * (p1 * cm + p2 * sm)| ≤ ρ' := by
    rw [abs_mul, abs_of_nonneg ha0]
    nlinarith [mul_nonneg (sub_nonneg.mpr ha1) (abs_nonneg (p1 * cm + p2 * sm)),
      abs_nonneg (p1 * cm + p2 * sm)]
  have h2 : |(S * cm - C * sm) * (-p1 * sm + p2 * cm)| ≤ δ * ρ' := by
    rw [abs_mul]
    exact mul_le_mul hb hη (abs_nonneg _) hδ
  have h3 : |(C * cm + S * sm) * (-p1 * sm + p2 * cm)| ≤ ρ' := by
    rw [abs_mul, abs_of_nonneg ha0]
    nlinarith [mul_nonneg (sub_nonneg.mpr ha1) (abs_nonneg (-p1 * sm + p2 * cm)),
      abs_nonneg (-p1 * sm + p2 * cm)]
  have h4 : |(S * cm - C * sm) * (p1 * cm + p2 * sm)| ≤ δ * ρ' := by
    rw [abs_mul]
    exact mul_le_mul hb hξ (abs_nonneg _) hδ
  obtain ⟨h1l, h1u⟩ := abs_le.mp h1
  obtain ⟨h2l, h2u⟩ := abs_le.mp h2
  obtain ⟨h3l, h3u⟩ := abs_le.mp h3
  obtain ⟨h4l, h4u⟩ := abs_le.mp h4
  constructor
  · rw [e1, abs_le]
    constructor <;> linarith
  · rw [e2, abs_le]
    constructor <;> linarith

/-! ### Soundness: the checker -/

theorem stripOK_sound {L h0 cm sm ρ' xa xb : ℚ} {pts : List (ℚ × ℚ)} (hcm : 0 < cm)
    (hsm : 0 < sm) (hum : cm * cm + sm * sm = 1)
    (h : stripOK L h0 cm sm ρ' pts xa xb = true) {ξ η : ℝ}
    (hξ1 : (xa : ℝ) ≤ ξ) (hξ2 : ξ ≤ (xb : ℝ))
    (hB1 : (h0 : ℝ) ≤ ξ * cm - η * sm) (hB2 : ξ * cm - η * sm ≤ (L : ℝ) - h0)
    (hB3 : (h0 : ℝ) ≤ ξ * sm + η * cm) (hB4 : ξ * sm + η * cm ≤ (L : ℝ) - h0) :
    ∃ p ∈ pts, |((p.1 : ℚ) : ℝ) - ξ| ≤ (ρ' : ℝ) ∧ |((p.2 : ℚ) : ℝ) - η| ≤ (ρ' : ℝ) := by
  have hcm' : (0 : ℝ) < (cm : ℝ) := by exact_mod_cast hcm
  have hsm' : (0 : ℝ) < (sm : ℝ) := by exact_mod_cast hsm
  have m1 := mul_le_mul_of_nonneg_right hξ1 hcm'.le
  have m2 := mul_le_mul_of_nonneg_right hξ2 hcm'.le
  have m3 := mul_le_mul_of_nonneg_right hξ1 hsm'.le
  have m4 := mul_le_mul_of_nonneg_right hξ2 hsm'.le
  have hum' : (cm : ℝ) * cm + (sm : ℝ) * sm = 1 := by exact_mod_cast hum
  have heta : η = -(ξ * cm - η * sm) * sm + (ξ * sm + η * cm) * cm := by
    linear_combination (-η) * hum'
  have n1 := mul_le_mul_of_nonneg_right hB1 hsm'.le
  have n2 := mul_le_mul_of_nonneg_right hB2 hsm'.le
  have n3 := mul_le_mul_of_nonneg_right hB3 hcm'.le
  have n4 := mul_le_mul_of_nonneg_right hB4 hcm'.le
  have hlo : ((etaLo L h0 cm sm xa xb : ℚ) : ℝ) ≤ η := by
    unfold etaLo
    rw [Rat.cast_max, Rat.cast_max]
    apply max_le
    · apply max_le
      · push_cast
        rw [div_le_iff₀ hsm']
        linarith
      · push_cast
        rw [div_le_iff₀ hcm']
        linarith
    · push_cast
      linarith
  have hhi : η ≤ ((etaHi L h0 cm sm xa xb : ℚ) : ℝ) := by
    unfold etaHi
    rw [Rat.cast_min, Rat.cast_min]
    apply le_min
    · apply le_min
      · push_cast
        rw [le_div_iff₀ hsm']
        linarith
      · push_cast
        rw [le_div_iff₀ hcm']
        linarith
    · push_cast
      linarith
  simp only [stripOK, stripFinal, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  have hiv : ∃ iv ∈ ivsOf pts ρ' xa xb, ((iv.1 : ℚ) : ℝ) ≤ η ∧ η ≤ ((iv.2 : ℚ) : ℝ) := by
    rcases h with h | ⟨h1, h2⟩
    · have h' : ((etaHi L h0 cm sm xa xb : ℚ) : ℝ) < ((etaLo L h0 cm sm xa xb : ℚ) : ℝ) := by
        exact_mod_cast h
      linarith
    · have h2' : ((etaHi L h0 cm sm xa xb : ℚ) : ℝ) ≤
          ((sweep (etaLo L h0 cm sm xa xb) (ivsOf pts ρ' xa xb) : ℚ) : ℝ) := by
        exact_mod_cast h2
      by_cases hη : ((etaLo L h0 cm sm xa xb : ℚ) : ℝ) < η
      · exact sweep_cover _ _ η hη (le_trans hhi h2')
      · obtain ⟨iv, hmem, h3, h4⟩ := sweep_start _ _ h1
        have heq : η = ((etaLo L h0 cm sm xa xb : ℚ) : ℝ) := le_antisymm (not_lt.mp hη) hlo
        refine ⟨iv, hmem, ?_, ?_⟩
        · rw [heq]
          exact_mod_cast h3
        · rw [heq]
          exact_mod_cast h4
  obtain ⟨iv, hmem, h3, h4⟩ := hiv
  simp only [ivsOf, List.mem_map, List.mem_filter, Bool.and_eq_true, decide_eq_true_eq] at hmem
  obtain ⟨p, ⟨hp, hpa, hpb⟩, rfl⟩ := hmem
  have hpa' : ((p.1 : ℚ) : ℝ) - (ρ' : ℝ) ≤ (xa : ℝ) := by exact_mod_cast hpa
  have hpb' : (xb : ℝ) ≤ ((p.1 : ℚ) : ℝ) + (ρ' : ℝ) := by exact_mod_cast hpb
  have h3' : ((p.2 : ℚ) : ℝ) - (ρ' : ℝ) ≤ η := by
    have := h3
    push_cast at this
    exact this
  have h4' : η ≤ ((p.2 : ℚ) : ℝ) + (ρ' : ℝ) := by
    have := h4
    push_cast at this
    exact this
  refine ⟨p, hp, ?_, ?_⟩
  · rw [abs_le]
    constructor <;> linarith
  · rw [abs_le]
    constructor <;> linarith

theorem stripsOK_sound {L h0 cm sm ρ' : ℚ} {pts : List (ℚ × ℚ)} :
    ∀ {xs : List ℚ}, stripsOK L h0 cm sm ρ' pts xs = true → ∀ ξ : ℝ,
      (h0 : ℝ) * ((cm : ℝ) + sm) ≤ ξ → ξ ≤ ((L : ℝ) - h0) * ((cm : ℝ) + sm) →
      ∃ xa xb : ℚ, stripOK L h0 cm sm ρ' pts xa xb = true ∧ (xa : ℝ) ≤ ξ ∧ ξ ≤ (xb : ℝ)
  | [], h => by simp [stripsOK] at h
  | [_], h => by simp [stripsOK] at h
  | x0 :: x1 :: rest, h => by
      intro ξ h1 h2
      simp only [stripsOK, Bool.and_eq_true, decide_eq_true_eq] at h
      obtain ⟨⟨ha, hb⟩, hc⟩ := h
      have ha' : (x0 : ℝ) ≤ (h0 : ℝ) * ((cm : ℝ) + sm) := by exact_mod_cast ha
      have hb' : ((L : ℝ) - h0) * ((cm : ℝ) + sm) ≤ ((lastOf x1 rest : ℚ) : ℝ) := by
        exact_mod_cast hb
      exact chain_ivt _ (fun q => (q : ℝ)) (x1 :: rest) x0 ξ (List.cons_ne_nil _ _) hc
        (le_trans ha' h1) (le_trans h2 hb')

theorem binCore_sound {L ρ : ℚ} {marks : List (ℚ × ℚ)} {c0 s0 c1 s1 cm sm δ ρ' h0 : ℚ}
    (hδ1 : s1 * cm - c1 * sm ≤ δ) (hδ2 : c0 * sm - s0 * cm ≤ δ) (hh0 : h0 ≤ (c1 + s0) / 2)
    (h : binCore L ρ marks c0 s0 c1 s1 cm sm δ ρ' h0 = true)
    {c : Pt} {θ : ℝ} (hC0 : 0 ≤ cos θ) (hS0 : 0 ≤ sin θ)
    (hC1 : (c1 : ℝ) ≤ cos θ) (hC2 : cos θ ≤ (c0 : ℝ))
    (hin : unitSquare c θ ⊆ board (L : ℝ)) :
    ∃ m ∈ marks, ownNorm c θ (((m.1 : ℚ) : ℝ), ((m.2 : ℚ) : ℝ)) ≤ (ρ : ℝ) := by
  simp only [binCore, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨hu0, hu1⟩, hc1⟩, hs1⟩, hum⟩, hcm⟩, hsm⟩, hρ⟩, hstrips⟩ := h
  have hu0' : (c0 : ℝ) * c0 + (s0 : ℝ) * s0 = 1 := by exact_mod_cast hu0
  have hu1' : (c1 : ℝ) * c1 + (s1 : ℝ) * s1 = 1 := by exact_mod_cast hu1
  have hc1' : (0 : ℝ) ≤ (c1 : ℝ) := by exact_mod_cast hc1
  have hs1' : (0 : ℝ) ≤ (s1 : ℝ) := by exact_mod_cast hs1
  have hum' : (cm : ℝ) * cm + (sm : ℝ) * sm = 1 := by exact_mod_cast hum
  have hcm' : (0 : ℝ) < (cm : ℝ) := by exact_mod_cast hcm
  have hsm' : (0 : ℝ) < (sm : ℝ) := by exact_mod_cast hsm
  have hρ' : (1 + (δ : ℝ)) * (ρ' : ℝ) ≤ (ρ : ℝ) := by exact_mod_cast hρ
  have hδ1' : (s1 : ℝ) * cm - (c1 : ℝ) * sm ≤ (δ : ℝ) := by exact_mod_cast hδ1
  have hδ2' : (c0 : ℝ) * sm - (s0 : ℝ) * cm ≤ (δ : ℝ) := by exact_mod_cast hδ2
  have hh0' : (h0 : ℝ) ≤ ((c1 : ℝ) + s0) / 2 := by exact_mod_cast hh0
  have hCS : cos θ * cos θ + sin θ * sin θ = 1 := by
    rw [← pow_two, ← pow_two]
    exact cos_sq_add_sin_sq θ
  -- the sine lies between the sines of the ends of the bin
  have hSlo : (s0 : ℝ) ≤ sin θ := by
    by_contra hcon
    have hlt := not_le.mp hcon
    have h1 := mul_lt_mul'' hlt hlt hS0 hS0
    have h2 := mul_le_mul hC2 hC2 hC0 (le_trans hC0 hC2)
    linarith
  have hShi : sin θ ≤ (s1 : ℝ) := by
    by_contra hcon
    have hlt := not_le.mp hcon
    have h1 := mul_lt_mul'' hlt hlt hs1' hs1'
    have h2 := mul_le_mul hC1 hC1 hc1' (le_trans hc1' hC1)
    linarith
  -- the centre lies in the box
  obtain ⟨b1, b2, b3, b4⟩ := center_bounds hin
  have hh : (h0 : ℝ) ≤ (cos θ + sin θ) / 2 := by linarith
  -- coordinates of the centre in the middle frame
  have e1 : (c.1 * cm + c.2 * sm) * cm - (-c.1 * sm + c.2 * cm) * sm = c.1 := by
    linear_combination c.1 * hum'
  have e2 : (c.1 * cm + c.2 * sm) * sm + (-c.1 * sm + c.2 * cm) * cm = c.2 := by
    linear_combination c.2 * hum'
  have hξlo : (h0 : ℝ) * ((cm : ℝ) + sm) ≤ c.1 * cm + c.2 * sm := by
    linarith [mul_le_mul_of_nonneg_right (le_trans hh b1) hcm'.le,
      mul_le_mul_of_nonneg_right (le_trans hh b3) hsm'.le]
  have hξhi : c.1 * cm + c.2 * sm ≤ ((L : ℝ) - h0) * ((cm : ℝ) + sm) := by
    linarith [mul_le_mul_of_nonneg_right (show c.1 ≤ (L : ℝ) - h0 by linarith) hcm'.le,
      mul_le_mul_of_nonneg_right (show c.2 ≤ (L : ℝ) - h0 by linarith) hsm'.le]
  obtain ⟨xa, xb, hstrip, hx1, hx2⟩ := stripsOK_sound hstrips _ hξlo hξhi
  obtain ⟨p, hp, hpξ, hpη⟩ := stripOK_sound hcm hsm hum hstrip hx1 hx2
    (η := -c.1 * sm + c.2 * cm) (by rw [e1]; linarith) (by rw [e1]; linarith)
    (by rw [e2]; linarith) (by rw [e2]; linarith)
  have hp' := mem_isort _ _ _ hp
  simp only [midPts, List.mem_map] at hp'
  obtain ⟨m, hm, rfl⟩ := hp'
  refine ⟨m, hm, ?_⟩
  push_cast at hpξ hpη
  have hξ' : |(((m.1 : ℚ) : ℝ) - c.1) * cm + (((m.2 : ℚ) : ℝ) - c.2) * sm| ≤ (ρ' : ℝ) := by
    have e : (((m.1 : ℚ) : ℝ) - c.1) * cm + (((m.2 : ℚ) : ℝ) - c.2) * sm =
        ((m.1 : ℚ) : ℝ) * cm + ((m.2 : ℚ) : ℝ) * sm - (c.1 * cm + c.2 * sm) := by ring
    rw [e]
    exact hpξ
  have hη' : |-(((m.1 : ℚ) : ℝ) - c.1) * sm + (((m.2 : ℚ) : ℝ) - c.2) * cm| ≤ (ρ' : ℝ) := by
    have e : -(((m.1 : ℚ) : ℝ) - c.1) * sm + (((m.2 : ℚ) : ℝ) - c.2) * cm =
        -((m.1 : ℚ) : ℝ) * sm + ((m.2 : ℚ) : ℝ) * cm - (-c.1 * sm + c.2 * cm) := by ring
    rw [e]
    exact hpη
  have hb : |sin θ * cm - cos θ * sm| ≤ (δ : ℝ) := by
    rw [abs_le]
    constructor
    · linarith [mul_le_mul_of_nonneg_right hSlo hcm'.le, mul_le_mul_of_nonneg_right hC2 hsm'.le]
    · linarith [mul_le_mul_of_nonneg_right hShi hcm'.le, mul_le_mul_of_nonneg_right hC1 hsm'.le]
  have key := ownNorm_le_of_mid hCS hum'
    (add_nonneg (mul_nonneg hC0 hcm'.le) (mul_nonneg hS0 hsm'.le)) hb hρ' hξ' hη'
  exact max_le key.1 key.2

theorem binOK_sound {L ρ : ℚ} {marks : List (ℚ × ℚ)} {c0 s0 c1 s1 cm sm : ℚ}
    (h : binOK L ρ marks c0 s0 c1 s1 cm sm = true)
    {c : Pt} {θ : ℝ} (hC0 : 0 ≤ cos θ) (hS0 : 0 ≤ sin θ)
    (hC1 : (c1 : ℝ) ≤ cos θ) (hC2 : cos θ ≤ (c0 : ℝ))
    (hin : unitSquare c θ ⊆ board (L : ℝ)) :
    ∃ m ∈ marks, ownNorm c θ (((m.1 : ℚ) : ℝ), ((m.2 : ℚ) : ℝ)) ≤ (ρ : ℝ) :=
  binCore_sound (le_max_left _ _) (le_max_right _ _) le_rfl h hC0 hS0 hC1 hC2 hin

/-- Soundness for a chain of bins: if the list `0 :: l` of parameters ends at 1 and every bin
between consecutive parameters passes, then the core property holds. -/
theorem cp_of_chain {ι : Type*} {L ρ : ℚ} {marks : List (ℚ × ℚ)} {mk : ι → Pt}
    (hmk : ∀ m ∈ marks, ∃ i, mk i = (((m.1 : ℚ) : ℝ), ((m.2 : ℚ) : ℝ)))
    {l : List ℚ} (hl : l ≠ []) (hlast : lastOf 0 l = 1)
    (hchain : chainAll (binOKt L ρ marks) 0 l = true) : CP (L : ℝ) mk (ρ : ℝ) := by
  intro c θ hin
  rw [← unitSquare_redAngle] at hin
  have hθ0 := redAngle_nonneg θ
  have hθ1 := redAngle_lt θ
  have hC0 : 0 ≤ cos (redAngle θ) :=
    cos_nonneg_of_mem_Icc ⟨by linarith [pi_pos], hθ1.le⟩
  have hS0 : 0 ≤ sin (redAngle θ) :=
    sin_nonneg_of_nonneg_of_le_pi hθ0 (by linarith [pi_pos])
  have hC1 : cos (redAngle θ) ≤ 1 := cos_le_one _
  have g0 : -((cosT 0 : ℚ) : ℝ) ≤ -cos (redAngle θ) := by
    norm_num [cosT]
    exact hC1
  have g1 : -cos (redAngle θ) ≤ -((cosT (lastOf 0 l) : ℚ) : ℝ) := by
    rw [hlast]
    norm_num [cosT]
    exact hC0
  obtain ⟨ta, tb, hbin, hta, htb⟩ := chain_ivt _ (fun t => -((cosT t : ℚ) : ℝ)) l 0
    (-cos (redAngle θ)) hl hchain g0 g1
  obtain ⟨m, hm, hn⟩ :=
    binOK_sound hbin hC0 hS0 (neg_le_neg_iff.mp htb) (neg_le_neg_iff.mp hta) hin
  obtain ⟨i, hi⟩ := hmk m hm
  exact ⟨i, by rw [hi, ← ownNorm_redAngle]; exact hn⟩

/-- **Soundness of the checker.**  If `cpCheck L ρ marks ts = true` and every element of `marks`
is a mark of the family `mk`, then the core property `CP L mk ρ` holds. -/
theorem cp_of_check {ι : Type*} {L ρ : ℚ} {marks : List (ℚ × ℚ)} {ts : List ℚ} {mk : ι → Pt}
    (hmk : ∀ m ∈ marks, ∃ i, mk i = (((m.1 : ℚ) : ℝ), ((m.2 : ℚ) : ℝ)))
    (h : cpCheck L ρ marks ts = true) : CP (L : ℝ) mk (ρ : ℝ) := by
  rcases ts with _ | ⟨t0, _ | ⟨t1, rest⟩⟩
  · simp [cpCheck] at h
  · simp [cpCheck] at h
  · simp only [cpCheck, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨⟨ht0, hlast⟩, hchain⟩ := h
    subst ht0
    exact cp_of_chain hmk (List.cons_ne_nil _ _) hlast hchain

/-! ### Chains in pieces

The computation is cut into pieces of consecutive bins so that each piece is one kernel
computation. -/

theorem chainAll_append (f : ℚ → ℚ → Bool) : ∀ (l1 : List ℚ) (a : ℚ) (l2 : List ℚ),
    chainAll f a (l1 ++ l2) = (chainAll f a l1 && chainAll f (lastOf a l1) l2)
  | [], a, l2 => by simp [chainAll, lastOf]
  | b :: l1, a, l2 => by
      simp only [List.cons_append, chainAll, lastOf, chainAll_append f l1 b l2, Bool.and_assoc]

theorem chainAll_append_of {f : ℚ → ℚ → Bool} {a : ℚ} {l1 l2 : List ℚ}
    (h1 : chainAll f a l1 = true) (h2 : chainAll f (lastOf a l1) l2 = true) :
    chainAll f a (l1 ++ l2) = true := by
  rw [chainAll_append, h1, h2]
  rfl

/-- The marks of `marksOfList n l` are the elements of `l` when `l` has length `n`. -/
theorem marksOfList_mem {n : ℕ} {l : List (ℚ × ℚ)} (hl : l.length = n) :
    ∀ m ∈ l, ∃ i : Fin n, marksOfList n l i = (((m.1 : ℚ) : ℝ), ((m.2 : ℚ) : ℝ)) := by
  intro m hm
  obtain ⟨i, hi, rfl⟩ := List.mem_iff_getElem.mp hm
  refine ⟨⟨i, hl ▸ hi⟩, ?_⟩
  simp [marksOfList, hi]

end CPCheck

end Sq26
