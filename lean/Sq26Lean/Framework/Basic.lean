import Sq26Lean.Framework

/-!
Basic lemmas on squares, boards and packings (agent L2, deliverable 1).

* `packs_mono`: a packing in the board of side `L` is a packing in the board of side `L' ≥ L`.
* `Motion`: a map of the plane, with an action on angles, that carries the own coordinates of
  every square to those of the image square up to sign.  Translations and the eight symmetries of
  the board are motions; `IsPacking` and the class conditions are transported by motions.
* `openSquare_eq_interior`: the open square is the topological interior of the closed square.
* `mem_openSquare_of_ownNorm_lt`: a point with own norm `< 1/2` lies in the open square.
-/

noncomputable section

namespace Sq26

open Topology

/-! ### Membership in squares in terms of the own norm -/

theorem mem_unitSquare_iff {c : Pt} {θ : ℝ} {p : Pt} :
    p ∈ unitSquare c θ ↔ ownNorm c θ p ≤ 1 / 2 := by
  change (|ucoord c θ p| ≤ 1 / 2 ∧ |vcoord c θ p| ≤ 1 / 2) ↔
    max |ucoord c θ p| |vcoord c θ p| ≤ 1 / 2
  exact max_le_iff.symm

theorem mem_openSquare_iff {c : Pt} {θ : ℝ} {p : Pt} :
    p ∈ openSquare c θ ↔ ownNorm c θ p < 1 / 2 := by
  change (|ucoord c θ p| < 1 / 2 ∧ |vcoord c θ p| < 1 / 2) ↔
    max |ucoord c θ p| |vcoord c θ p| < 1 / 2
  exact max_lt_iff.symm

/-- A point (a mark) at own-norm distance less than `1/2` from the centre lies in the open
square. -/
theorem mem_openSquare_of_ownNorm_lt {c : Pt} {θ : ℝ} {p : Pt} {ρ : ℝ}
    (h : ownNorm c θ p ≤ ρ) (hρ : ρ < 1 / 2) : p ∈ openSquare c θ :=
  mem_openSquare_iff.2 (h.trans_lt hρ)

theorem openSquare_subset_unitSquare (c : Pt) (θ : ℝ) : openSquare c θ ⊆ unitSquare c θ :=
  fun _ hp => ⟨hp.1.le, hp.2.le⟩

theorem ownNorm_nonneg (c : Pt) (θ : ℝ) (p : Pt) : 0 ≤ ownNorm c θ p :=
  (abs_nonneg _).trans (le_max_left _ _)

theorem ucoord_self (c : Pt) (θ : ℝ) : ucoord c θ c = 0 := by simp [ucoord]

theorem vcoord_self (c : Pt) (θ : ℝ) : vcoord c θ c = 0 := by simp [vcoord]

theorem center_mem_openSquare (c : Pt) (θ : ℝ) : c ∈ openSquare c θ := by
  change |ucoord c θ c| < 1 / 2 ∧ |vcoord c θ c| < 1 / 2
  rw [ucoord_self, vcoord_self]
  norm_num

theorem center_mem_unitSquare (c : Pt) (θ : ℝ) : c ∈ unitSquare c θ :=
  openSquare_subset_unitSquare c θ (center_mem_openSquare c θ)

/-! ### Boards -/

theorem board_mono {L L' : ℝ} (h : L ≤ L') : board L ⊆ board L' := by
  rintro p ⟨h1, h2, h3, h4⟩
  exact ⟨h1, h2.trans h, h3, h4.trans h⟩

theorem board_eq_boardAt (L : ℝ) : board L = boardAt (0, 0) L := by
  ext p
  simp [board, boardAt]

theorem IsPacking.mono {n : ℕ} {L L' : ℝ} {c : Fin n → Pt} {θ : Fin n → ℝ} (h : L ≤ L')
    (hP : IsPacking n L c θ) : IsPacking n L' c θ :=
  ⟨fun i => (hP.inside i).trans (board_mono h), hP.disjoint⟩

/-- A packing in a square of side `L` is a packing in a square of side `L' ≥ L`. -/
theorem packs_mono {n : ℕ} {L L' : ℝ} (h : L ≤ L') : Packs n L → Packs n L' := by
  rintro ⟨c, θ, hP⟩
  exact ⟨c, θ, hP.mono h⟩

/-! ### The open square is the interior of the closed square -/

theorem continuous_ucoord (c : Pt) (θ : ℝ) : Continuous (fun p : Pt => ucoord c θ p) := by
  unfold ucoord
  fun_prop

theorem continuous_vcoord (c : Pt) (θ : ℝ) : Continuous (fun p : Pt => vcoord c θ p) := by
  unfold vcoord
  fun_prop

theorem isOpen_openSquare (c : Pt) (θ : ℝ) : IsOpen (openSquare c θ) := by
  have h1 : IsOpen {p : Pt | |ucoord c θ p| < 1 / 2} :=
    isOpen_lt (continuous_abs.comp (continuous_ucoord c θ)) continuous_const
  have h2 : IsOpen {p : Pt | |vcoord c θ p| < 1 / 2} :=
    isOpen_lt (continuous_abs.comp (continuous_vcoord c θ)) continuous_const
  exact h1.inter h2

theorem isClosed_unitSquare (c : Pt) (θ : ℝ) : IsClosed (unitSquare c θ) := by
  have h1 : IsClosed {p : Pt | |ucoord c θ p| ≤ 1 / 2} :=
    isClosed_le (continuous_abs.comp (continuous_ucoord c θ)) continuous_const
  have h2 : IsClosed {p : Pt | |vcoord c θ p| ≤ 1 / 2} :=
    isClosed_le (continuous_abs.comp (continuous_vcoord c θ)) continuous_const
  exact h1.inter h2

/-- Moving `p` by `ε` along the first axis of the square adds `ε` to the first own coordinate. -/
theorem ucoord_add_u (c : Pt) (θ : ℝ) (p : Pt) (ε : ℝ) :
    ucoord c θ (p.1 + ε * Real.cos θ, p.2 + ε * Real.sin θ) = ucoord c θ p + ε := by
  simp only [ucoord]
  linear_combination ε * Real.cos_sq_add_sin_sq θ

/-- Moving `p` by `ε` along the second axis of the square adds `ε` to the second own
coordinate. -/
theorem vcoord_add_v (c : Pt) (θ : ℝ) (p : Pt) (ε : ℝ) :
    vcoord c θ (p.1 - ε * Real.sin θ, p.2 + ε * Real.cos θ) = vcoord c θ p + ε := by
  simp only [vcoord]
  linear_combination ε * Real.cos_sq_add_sin_sq θ

/-- If a set is a neighbourhood of `p` and `φ` is a continuous path through `p` at time `0`, the
path stays in the set at two times `δ` and `-δ` with `δ > 0`. -/
theorem exists_pos_mem_of_mem_nhds {S : Set Pt} {p : Pt} (hS : S ∈ 𝓝 p) (φ : ℝ → Pt)
    (hφ : Continuous φ) (h0 : φ 0 = p) : ∃ δ > 0, φ δ ∈ S ∧ φ (-δ) ∈ S := by
  have h1 : φ ⁻¹' S ∈ 𝓝 (0 : ℝ) := hφ.continuousAt.preimage_mem_nhds (by rwa [h0])
  obtain ⟨δ, hδ, hball⟩ := Metric.mem_nhds_iff.mp h1
  have hδ2 : 0 < δ / 2 := by positivity
  refine ⟨δ / 2, hδ2, hball ?_, hball ?_⟩
  · rw [Metric.mem_ball, dist_zero_right, Real.norm_eq_abs, abs_of_pos hδ2]
    linarith
  · rw [Metric.mem_ball, dist_zero_right, Real.norm_eq_abs, abs_neg, abs_of_pos hδ2]
    linarith

/-- The open square (strict inequalities) is the topological interior of the closed unit square.
Hence the condition `disjoint` of `IsPacking` says that the interiors are disjoint. -/
theorem openSquare_eq_interior (c : Pt) (θ : ℝ) : openSquare c θ = interior (unitSquare c θ) := by
  apply Set.Subset.antisymm
  · exact interior_maximal (openSquare_subset_unitSquare c θ) (isOpen_openSquare c θ)
  · intro p hp
    rw [mem_interior_iff_mem_nhds] at hp
    constructor
    · obtain ⟨δ, hδ, h1, h2⟩ := exists_pos_mem_of_mem_nhds hp
        (fun ε : ℝ => ((p.1 + ε * Real.cos θ, p.2 + ε * Real.sin θ) : Pt)) (by fun_prop)
        (by simp)
      have hu1 : |ucoord c θ (p.1 + δ * Real.cos θ, p.2 + δ * Real.sin θ)| ≤ 1 / 2 := h1.1
      have hu2 : |ucoord c θ (p.1 + -δ * Real.cos θ, p.2 + -δ * Real.sin θ)| ≤ 1 / 2 := h2.1
      rw [ucoord_add_u] at hu1 hu2
      rw [abs_le] at hu1 hu2
      rw [abs_lt]
      constructor <;> linarith [hu1.1, hu1.2, hu2.1, hu2.2]
    · obtain ⟨δ, hδ, h1, h2⟩ := exists_pos_mem_of_mem_nhds hp
        (fun ε : ℝ => ((p.1 - ε * Real.sin θ, p.2 + ε * Real.cos θ) : Pt)) (by fun_prop)
        (by simp)
      have hv1 : |vcoord c θ (p.1 - δ * Real.sin θ, p.2 + δ * Real.cos θ)| ≤ 1 / 2 := h1.2
      have hv2 : |vcoord c θ (p.1 - -δ * Real.sin θ, p.2 + -δ * Real.cos θ)| ≤ 1 / 2 := h2.2
      rw [vcoord_add_v] at hv1 hv2
      rw [abs_le] at hv1 hv2
      rw [abs_lt]
      constructor <;> linarith [hv1.1, hv1.2, hv2.1, hv2.2]

/-- Two poses with the same closed square have the same open square. -/
theorem openSquare_eq_of_unitSquare_eq {c c' : Pt} {θ θ' : ℝ}
    (h : unitSquare c θ = unitSquare c' θ') : openSquare c θ = openSquare c' θ' := by
  rw [openSquare_eq_interior, openSquare_eq_interior, h]

/-- The disjointness condition of `IsPacking` is disjointness of the interiors. -/
theorem isPacking_iff_interior {n : ℕ} {L : ℝ} {c : Fin n → Pt} {θ : Fin n → ℝ} :
    IsPacking n L c θ ↔ (∀ i, unitSquare (c i) (θ i) ⊆ board L) ∧
      ∀ i j, i ≠ j →
        Disjoint (interior (unitSquare (c i) (θ i))) (interior (unitSquare (c j) (θ j))) := by
  constructor
  · rintro ⟨h1, h2⟩
    refine ⟨h1, fun i j hij => ?_⟩
    rw [← openSquare_eq_interior, ← openSquare_eq_interior]
    exact h2 i j hij
  · rintro ⟨h1, h2⟩
    refine ⟨h1, fun i j hij => ?_⟩
    rw [openSquare_eq_interior, openSquare_eq_interior]
    exact h2 i j hij

/-! ### Own coordinates under translations, reflections and quarter turns -/

theorem ucoord_translate (t c : Pt) (θ : ℝ) (p : Pt) :
    ucoord (c.1 + t.1, c.2 + t.2) θ (p.1 + t.1, p.2 + t.2) = ucoord c θ p := by
  simp only [ucoord]
  ring

theorem vcoord_translate (t c : Pt) (θ : ℝ) (p : Pt) :
    vcoord (c.1 + t.1, c.2 + t.2) θ (p.1 + t.1, p.2 + t.2) = vcoord c θ p := by
  simp only [vcoord]
  ring

theorem ucoord_swap (c : Pt) (θ : ℝ) (p : Pt) :
    ucoord (c.2, c.1) (Real.pi / 2 - θ) (p.2, p.1) = ucoord c θ p := by
  simp only [ucoord, Real.cos_pi_div_two_sub, Real.sin_pi_div_two_sub]
  ring

theorem vcoord_swap (c : Pt) (θ : ℝ) (p : Pt) :
    vcoord (c.2, c.1) (Real.pi / 2 - θ) (p.2, p.1) = -vcoord c θ p := by
  simp only [vcoord, Real.cos_pi_div_two_sub, Real.sin_pi_div_two_sub]
  ring

theorem ucoord_flipX (L : ℝ) (c : Pt) (θ : ℝ) (p : Pt) :
    ucoord (L - c.1, c.2) (-θ) (L - p.1, p.2) = -ucoord c θ p := by
  simp only [ucoord, Real.cos_neg, Real.sin_neg]
  ring

theorem vcoord_flipX (L : ℝ) (c : Pt) (θ : ℝ) (p : Pt) :
    vcoord (L - c.1, c.2) (-θ) (L - p.1, p.2) = vcoord c θ p := by
  simp only [vcoord, Real.cos_neg, Real.sin_neg]
  ring

theorem ucoord_flipY (L : ℝ) (c : Pt) (θ : ℝ) (p : Pt) :
    ucoord (c.1, L - c.2) (-θ) (p.1, L - p.2) = ucoord c θ p := by
  simp only [ucoord, Real.cos_neg, Real.sin_neg]
  ring

theorem vcoord_flipY (L : ℝ) (c : Pt) (θ : ℝ) (p : Pt) :
    vcoord (c.1, L - c.2) (-θ) (p.1, L - p.2) = -vcoord c θ p := by
  simp only [vcoord, Real.cos_neg, Real.sin_neg]
  ring

/-- A quarter turn of the frame exchanges the own coordinates. -/
theorem ucoord_add_pi_div_two (c : Pt) (θ : ℝ) (p : Pt) :
    ucoord c (θ + Real.pi / 2) p = vcoord c θ p := by
  simp only [ucoord, vcoord, Real.cos_add_pi_div_two, Real.sin_add_pi_div_two]
  ring

theorem vcoord_add_pi_div_two (c : Pt) (θ : ℝ) (p : Pt) :
    vcoord c (θ + Real.pi / 2) p = -ucoord c θ p := by
  simp only [ucoord, vcoord, Real.cos_add_pi_div_two, Real.sin_add_pi_div_two]
  ring

/-- The closed square is invariant under a quarter turn of its frame. -/
theorem unitSquare_add_pi_div_two (c : Pt) (θ : ℝ) :
    unitSquare c (θ + Real.pi / 2) = unitSquare c θ := by
  ext p
  change (|ucoord c (θ + Real.pi / 2) p| ≤ 1 / 2 ∧ |vcoord c (θ + Real.pi / 2) p| ≤ 1 / 2) ↔
    (|ucoord c θ p| ≤ 1 / 2 ∧ |vcoord c θ p| ≤ 1 / 2)
  rw [ucoord_add_pi_div_two, vcoord_add_pi_div_two, abs_neg]
  exact and_comm

/-- The open square is invariant under a quarter turn of its frame. -/
theorem openSquare_add_pi_div_two (c : Pt) (θ : ℝ) :
    openSquare c (θ + Real.pi / 2) = openSquare c θ := by
  ext p
  change (|ucoord c (θ + Real.pi / 2) p| < 1 / 2 ∧ |vcoord c (θ + Real.pi / 2) p| < 1 / 2) ↔
    (|ucoord c θ p| < 1 / 2 ∧ |vcoord c θ p| < 1 / 2)
  rw [ucoord_add_pi_div_two, vcoord_add_pi_div_two, abs_neg]
  exact and_comm

/-- The own norm is invariant under a quarter turn of the frame. -/
theorem ownNorm_add_pi_div_two (c : Pt) (θ : ℝ) (p : Pt) :
    ownNorm c (θ + Real.pi / 2) p = ownNorm c θ p := by
  simp only [ownNorm]
  rw [ucoord_add_pi_div_two, vcoord_add_pi_div_two, abs_neg]
  exact max_comm _ _

theorem unitSquare_sub_pi_div_two (c : Pt) (θ : ℝ) :
    unitSquare c (θ - Real.pi / 2) = unitSquare c θ := by
  have h := unitSquare_add_pi_div_two c (θ - Real.pi / 2)
  rw [sub_add_cancel] at h
  exact h.symm

/-! ### Motions -/

/-- A motion: a surjective map `f` of the plane with an action `τ` on angles such that the own
coordinates of `f p` in the square `(f c, τ θ)` are those of `p` in the square `(c, θ)` up to
sign.  Consequently `f` maps the square `(c, θ)` onto the square `(f c, τ θ)` and preserves the
own norm. -/
structure Motion where
  f : Pt → Pt
  τ : ℝ → ℝ
  surj : Function.Surjective f
  abs_u : ∀ c θ p, |ucoord (f c) (τ θ) (f p)| = |ucoord c θ p|
  abs_v : ∀ c θ p, |vcoord (f c) (τ θ) (f p)| = |vcoord c θ p|

namespace Motion

variable (g : Motion)

theorem ownNorm_eq (c : Pt) (θ : ℝ) (p : Pt) :
    ownNorm (g.f c) (g.τ θ) (g.f p) = ownNorm c θ p := by
  simp only [ownNorm, g.abs_u, g.abs_v]

theorem mem_unitSquare_iff (c : Pt) (θ : ℝ) (p : Pt) :
    g.f p ∈ unitSquare (g.f c) (g.τ θ) ↔ p ∈ unitSquare c θ := by
  rw [Sq26.mem_unitSquare_iff, Sq26.mem_unitSquare_iff, g.ownNorm_eq]

theorem mem_openSquare_iff (c : Pt) (θ : ℝ) (p : Pt) :
    g.f p ∈ openSquare (g.f c) (g.τ θ) ↔ p ∈ openSquare c θ := by
  rw [Sq26.mem_openSquare_iff, Sq26.mem_openSquare_iff, g.ownNorm_eq]

/-- A motion maps the closed square `(c, θ)` onto the closed square `(f c, τ θ)`. -/
theorem image_unitSquare (c : Pt) (θ : ℝ) :
    g.f '' unitSquare c θ = unitSquare (g.f c) (g.τ θ) := by
  ext q
  constructor
  · rintro ⟨p, hp, rfl⟩
    exact (g.mem_unitSquare_iff c θ p).2 hp
  · intro hq
    obtain ⟨p, rfl⟩ := g.surj q
    exact ⟨p, (g.mem_unitSquare_iff c θ p).1 hq, rfl⟩

/-- A motion maps the open square `(c, θ)` onto the open square `(f c, τ θ)`. -/
theorem image_openSquare (c : Pt) (θ : ℝ) :
    g.f '' openSquare c θ = openSquare (g.f c) (g.τ θ) := by
  ext q
  constructor
  · rintro ⟨p, hp, rfl⟩
    exact (g.mem_openSquare_iff c θ p).2 hp
  · intro hq
    obtain ⟨p, rfl⟩ := g.surj q
    exact ⟨p, (g.mem_openSquare_iff c θ p).1 hq, rfl⟩

theorem unitSquare_subset {c : Pt} {θ : ℝ} {R R' : Set Pt} (hR : ∀ p ∈ R, g.f p ∈ R')
    (h : unitSquare c θ ⊆ R) : unitSquare (g.f c) (g.τ θ) ⊆ R' := by
  intro q hq
  obtain ⟨p, rfl⟩ := g.surj q
  exact hR p (h ((g.mem_unitSquare_iff c θ p).1 hq))

theorem disjoint_openSquare {c₁ c₂ : Pt} {θ₁ θ₂ : ℝ}
    (h : Disjoint (openSquare c₁ θ₁) (openSquare c₂ θ₂)) :
    Disjoint (openSquare (g.f c₁) (g.τ θ₁)) (openSquare (g.f c₂) (g.τ θ₂)) := by
  rw [Set.disjoint_left] at h ⊢
  intro q hq1 hq2
  obtain ⟨p, rfl⟩ := g.surj q
  exact h ((g.mem_openSquare_iff _ _ _).1 hq1) ((g.mem_openSquare_iff _ _ _).1 hq2)

/-- Composition of motions (`g₁` first). -/
def comp (g₂ g₁ : Motion) : Motion where
  f := fun p => g₂.f (g₁.f p)
  τ := fun θ => g₂.τ (g₁.τ θ)
  surj := g₂.surj.comp g₁.surj
  abs_u := fun c θ p => by rw [g₂.abs_u, g₁.abs_u]
  abs_v := fun c θ p => by rw [g₂.abs_v, g₁.abs_v]

/-- The translation by `t`. -/
def translate (t : Pt) : Motion where
  f := fun p => (p.1 + t.1, p.2 + t.2)
  τ := fun θ => θ
  surj := fun q => ⟨(q.1 - t.1, q.2 - t.2), by simp⟩
  abs_u := fun c θ p => by rw [ucoord_translate]
  abs_v := fun c θ p => by rw [vcoord_translate]

/-- The swap of the coordinates (if `b`), with `θ ↦ π/2 - θ`. -/
def swapIf (b : Bool) : Motion where
  f := Sq26.swapIf b
  τ := swapAngIf b
  surj := fun q => ⟨Sq26.swapIf b q, by cases b <;> rfl⟩
  abs_u := fun c θ p => by
    cases b
    · rfl
    · simp only [Sq26.swapIf, swapAngIf]
      rw [ucoord_swap]
  abs_v := fun c θ p => by
    cases b
    · rfl
    · simp only [Sq26.swapIf, swapAngIf]
      rw [vcoord_swap, abs_neg]

/-- The reflection `x ↦ L - x` (if `b`), with `θ ↦ -θ`. -/
def flipXIf (L : ℝ) (b : Bool) : Motion where
  f := Sq26.flipXIf L b
  τ := negAngIf b
  surj := fun q => ⟨Sq26.flipXIf L b q, by cases b <;> simp [Sq26.flipXIf]⟩
  abs_u := fun c θ p => by
    cases b
    · rfl
    · simp only [Sq26.flipXIf, negAngIf]
      rw [ucoord_flipX, abs_neg]
  abs_v := fun c θ p => by
    cases b
    · rfl
    · simp only [Sq26.flipXIf, negAngIf]
      rw [vcoord_flipX]

/-- The reflection `y ↦ L - y` (if `b`), with `θ ↦ -θ`. -/
def flipYIf (L : ℝ) (b : Bool) : Motion where
  f := Sq26.flipYIf L b
  τ := negAngIf b
  surj := fun q => ⟨Sq26.flipYIf L b q, by cases b <;> simp [Sq26.flipYIf]⟩
  abs_u := fun c θ p => by
    cases b
    · rfl
    · simp only [Sq26.flipYIf, negAngIf]
      rw [ucoord_flipY]
  abs_v := fun c θ p => by
    cases b
    · rfl
    · simp only [Sq26.flipYIf, negAngIf]
      rw [vcoord_flipY, abs_neg]

end Motion

/-- The motion of a board symmetry of the board of side `L`. -/
def BoardSym.motion (h : BoardSym) (L : ℝ) : Motion :=
  (Motion.flipYIf L h.fy).comp ((Motion.flipXIf L h.fx).comp (Motion.swapIf h.sw))

@[simp] theorem BoardSym.motion_f (h : BoardSym) (L : ℝ) : (h.motion L).f = h.pt L := rfl

@[simp] theorem BoardSym.motion_τ (h : BoardSym) (L : ℝ) : (h.motion L).τ = h.ang := rfl

/-! ### Board symmetries and axis-parallel containers -/

theorem swapIf_mem_boardAt (b : Bool) {t p : Pt} {s : ℝ} (hp : p ∈ boardAt t s) :
    swapIf b p ∈ boardAt (swapIf b t) s := by
  obtain ⟨h1, h2, h3, h4⟩ := hp
  cases b
  · exact ⟨h1, h2, h3, h4⟩
  · exact ⟨h3, h4, h1, h2⟩

theorem flipXIf_mem_boardAt (L : ℝ) (b : Bool) {t p : Pt} {s : ℝ} (hp : p ∈ boardAt t s) :
    flipXIf L b p ∈ boardAt (flipXIf (L - s) b t) s := by
  obtain ⟨h1, h2, h3, h4⟩ := hp
  cases b
  · exact ⟨h1, h2, h3, h4⟩
  · refine ⟨?_, ?_, h3, h4⟩
    · change L - s - t.1 ≤ L - p.1
      linarith
    · change L - p.1 ≤ L - s - t.1 + s
      linarith

theorem flipYIf_mem_boardAt (L : ℝ) (b : Bool) {t p : Pt} {s : ℝ} (hp : p ∈ boardAt t s) :
    flipYIf L b p ∈ boardAt (flipYIf (L - s) b t) s := by
  obtain ⟨h1, h2, h3, h4⟩ := hp
  cases b
  · exact ⟨h1, h2, h3, h4⟩
  · refine ⟨h1, h2, ?_, ?_⟩
    · change L - s - t.2 ≤ L - p.2
      linarith
    · change L - p.2 ≤ L - s - t.2 + s
      linarith

/-- A board symmetry of the board of side `L` maps the axis-parallel square of side `s` with
corner `t` into the axis-parallel square of side `s` with corner `h.pt (L - s) t`. -/
theorem BoardSym.pt_mem_boardAt (h : BoardSym) (L : ℝ) {t p : Pt} {s : ℝ} (hp : p ∈ boardAt t s) :
    h.pt L p ∈ boardAt (h.pt (L - s) t) s :=
  flipYIf_mem_boardAt L h.fy (flipXIf_mem_boardAt L h.fx (swapIf_mem_boardAt h.sw hp))

theorem BoardSym.pt_zero (h : BoardSym) : h.pt 0 (0, 0) = (0, 0) := by
  rcases h with ⟨_ | _, _ | _, _ | _⟩ <;> simp [BoardSym.pt, swapIf, flipXIf, flipYIf]

/-- A board symmetry maps the board into itself. -/
theorem BoardSym.pt_mem_board (h : BoardSym) {L : ℝ} {p : Pt} (hp : p ∈ board L) :
    h.pt L p ∈ board L := by
  rw [board_eq_boardAt] at hp ⊢
  have := h.pt_mem_boardAt L hp
  rwa [sub_self, h.pt_zero] at this

/-! ### Invariance of `IsPacking` -/

/-- A motion that maps the board of side `L` into the board of side `L'` maps a packing in the
first board to a packing in the second. -/
theorem IsPacking.motion (g : Motion) {n : ℕ} {L L' : ℝ} {c : Fin n → Pt} {θ : Fin n → ℝ}
    (hb : ∀ p ∈ board L, g.f p ∈ board L') (hP : IsPacking n L c θ) :
    IsPacking n L' (fun i => g.f (c i)) (fun i => g.τ (θ i)) :=
  ⟨fun i => g.unitSquare_subset hb (hP.inside i),
    fun i j hij => g.disjoint_openSquare (hP.disjoint i j hij)⟩

/-- Invariance under translation: the translate of a packing has pairwise disjoint interiors, and
it is a packing in every board that contains the translate of the first board. -/
theorem IsPacking.translate {n : ℕ} {L L' : ℝ} {c : Fin n → Pt} {θ : Fin n → ℝ} (t : Pt)
    (hb : ∀ p ∈ board L, ((p.1 + t.1, p.2 + t.2) : Pt) ∈ board L') (hP : IsPacking n L c θ) :
    IsPacking n L' (fun i => ((c i).1 + t.1, (c i).2 + t.2)) θ :=
  hP.motion (Motion.translate t) hb

/-- Invariance under the eight symmetries of the board. -/
theorem IsPacking.boardSym (h : BoardSym) {n : ℕ} {L : ℝ} {c : Fin n → Pt} {θ : Fin n → ℝ}
    (hP : IsPacking n L c θ) :
    IsPacking n L (fun i => h.pt L (c i)) (fun i => h.ang (θ i)) :=
  hP.motion (h.motion L) (fun _ hp => h.pt_mem_board hp)

end Sq26
