import Sq26Lean.Framework.AngleReduction

/-!
Attainment of the smallest side (helper agent L2a).

The set of sides `L` such that `n` unit squares can be packed into the board of side `L` is closed
(`isClosed_setOf_packs`).  Consequently its infimum is attained (`packs_sInf`), and one excluded
board gives a strict lower bound on the smallest side (`lt_sInf_of_not_packs`).

The proof has two parts.  First, the set of triples `(L, c, θ)` with `IsPacking n L c θ` is
closed (`isClosed_setOf_isPacking`): the condition `inside` is an intersection of closed
conditions, one for each point of the square given by its own coordinates, and the failure of
`disjoint` is a union of open conditions, one for each common interior point.  Second, along a
convergent sequence of sides the centres stay in a bounded box and the angles can be taken in
`[0, π/2]`, so a subsequence of the packings converges.
-/

noncomputable section

namespace Sq26

open Filter Topology

/-! ### Points of a square given by their own coordinates -/

/-- The point with own coordinates `(u, v)` in the frame of the square `(c, θ)`. -/
def ownPt (c : Pt) (θ u v : ℝ) : Pt :=
  (c.1 + u * Real.cos θ - v * Real.sin θ, c.2 + u * Real.sin θ + v * Real.cos θ)

theorem ucoord_ownPt (c : Pt) (θ u v : ℝ) : ucoord c θ (ownPt c θ u v) = u := by
  simp only [ucoord, ownPt]
  linear_combination u * Real.cos_sq_add_sin_sq θ

theorem vcoord_ownPt (c : Pt) (θ u v : ℝ) : vcoord c θ (ownPt c θ u v) = v := by
  simp only [vcoord, ownPt]
  linear_combination v * Real.cos_sq_add_sin_sq θ

/-- Every point is recovered from its own coordinates. -/
theorem ownPt_coords (c : Pt) (θ : ℝ) (p : Pt) : ownPt c θ (ucoord c θ p) (vcoord c θ p) = p := by
  apply Prod.ext
  · simp only [ucoord, vcoord, ownPt]
    linear_combination (p.1 - c.1) * Real.cos_sq_add_sin_sq θ
  · simp only [ucoord, vcoord, ownPt]
    linear_combination (p.2 - c.2) * Real.cos_sq_add_sin_sq θ

/-- A square lies in the board if and only if every point with own coordinates in
`[-1/2, 1/2]²` does. -/
theorem unitSquare_subset_board_iff (c : Pt) (θ L : ℝ) :
    unitSquare c θ ⊆ board L ↔
      ∀ u v : ℝ, |u| ≤ 1 / 2 → |v| ≤ 1 / 2 → ownPt c θ u v ∈ board L := by
  constructor
  · intro h u v hu hv
    apply h
    change |ucoord c θ (ownPt c θ u v)| ≤ 1 / 2 ∧ |vcoord c θ (ownPt c θ u v)| ≤ 1 / 2
    rw [ucoord_ownPt, vcoord_ownPt]
    exact ⟨hu, hv⟩
  · intro h p hp
    have h1 := h (ucoord c θ p) (vcoord c θ p) hp.1 hp.2
    rwa [ownPt_coords] at h1

/-- `IsPacking` as a conjunction of conditions that are closed in `(L, c, θ)`. -/
theorem isPacking_iff_forall {n : ℕ} {L : ℝ} {c : Fin n → Pt} {θ : Fin n → ℝ} :
    IsPacking n L c θ ↔
      (∀ (i : Fin n) (u v : ℝ), |u| ≤ 1 / 2 → |v| ≤ 1 / 2 → ownPt (c i) (θ i) u v ∈ board L) ∧
      (∀ (i j : Fin n), i ≠ j → ∀ q : Pt,
        ¬ (q ∈ openSquare (c i) (θ i) ∧ q ∈ openSquare (c j) (θ j))) := by
  constructor
  · rintro ⟨h1, h2⟩
    refine ⟨fun i => (unitSquare_subset_board_iff _ _ _).1 (h1 i), fun i j hij q hq => ?_⟩
    exact Set.disjoint_left.1 (h2 i j hij) hq.1 hq.2
  · rintro ⟨h1, h2⟩
    refine ⟨fun i => (unitSquare_subset_board_iff _ _ _).2 (h1 i), fun i j hij => ?_⟩
    exact Set.disjoint_left.2 fun q hq1 hq2 => h2 i j hij q ⟨hq1, hq2⟩

/-! ### The set of packings is closed -/

/-- The space of triples `(L, c, θ)`. -/
abbrev Conf (n : ℕ) : Type := ℝ × (Fin n → Pt) × (Fin n → ℝ)

theorem isClosed_ownPt_mem_board {n : ℕ} (i : Fin n) (u v : ℝ) :
    IsClosed {x : Conf n | ownPt (x.2.1 i) (x.2.2 i) u v ∈ board x.1} := by
  have h1 : Continuous fun x : Conf n =>
      (x.2.1 i).1 + u * Real.cos (x.2.2 i) - v * Real.sin (x.2.2 i) := by
    fun_prop
  have h2 : Continuous fun x : Conf n =>
      (x.2.1 i).2 + u * Real.sin (x.2.2 i) + v * Real.cos (x.2.2 i) := by
    fun_prop
  have hL : Continuous fun x : Conf n => x.1 := continuous_fst
  exact (isClosed_le continuous_const h1).inter ((isClosed_le h1 hL).inter
    ((isClosed_le continuous_const h2).inter (isClosed_le h2 hL)))

theorem isOpen_mem_openSquare {n : ℕ} (i : Fin n) (q : Pt) :
    IsOpen {x : Conf n | q ∈ openSquare (x.2.1 i) (x.2.2 i)} := by
  have h1 : Continuous fun x : Conf n => ucoord (x.2.1 i) (x.2.2 i) q := by
    unfold ucoord
    fun_prop
  have h2 : Continuous fun x : Conf n => vcoord (x.2.1 i) (x.2.2 i) q := by
    unfold vcoord
    fun_prop
  exact (isOpen_lt (continuous_abs.comp h1) continuous_const).inter
    (isOpen_lt (continuous_abs.comp h2) continuous_const)

/-- The set of triples `(L, c, θ)` such that `(c, θ)` is a packing in the board of side `L` is
closed. -/
theorem isClosed_setOf_isPacking (n : ℕ) :
    IsClosed {x : Conf n | IsPacking n x.1 x.2.1 x.2.2} := by
  have h : {x : Conf n | IsPacking n x.1 x.2.1 x.2.2} =
      (⋂ (i : Fin n) (u : ℝ) (v : ℝ) (_ : |u| ≤ 1 / 2) (_ : |v| ≤ 1 / 2),
        {x : Conf n | ownPt (x.2.1 i) (x.2.2 i) u v ∈ board x.1}) ∩
      (⋂ (i : Fin n) (j : Fin n) (_ : i ≠ j) (q : Pt),
        ({x : Conf n | q ∈ openSquare (x.2.1 i) (x.2.2 i)} ∩
          {x : Conf n | q ∈ openSquare (x.2.1 j) (x.2.2 j)})ᶜ) := by
    ext x
    simp only [Set.mem_ofPred_eq, Set.mem_inter_iff, Set.mem_iInter, Set.mem_compl_iff]
    exact isPacking_iff_forall
  rw [h]
  refine IsClosed.inter ?_ ?_
  · exact isClosed_iInter fun i => isClosed_iInter fun u => isClosed_iInter fun v =>
      isClosed_iInter fun _ => isClosed_iInter fun _ => isClosed_ownPt_mem_board i u v
  · exact isClosed_iInter fun i => isClosed_iInter fun j => isClosed_iInter fun _ =>
      isClosed_iInter fun q =>
        ((isOpen_mem_openSquare i q).inter (isOpen_mem_openSquare j q)).isClosed_compl

/-! ### The set of feasible sides is closed -/

/-- A packing stays a packing when every angle is replaced by its representative in
`[0, π/2)`. -/
theorem IsPacking.redAngle {n : ℕ} {L : ℝ} {c : Fin n → Pt} {θ : Fin n → ℝ}
    (hP : IsPacking n L c θ) : IsPacking n L c (fun i => redAngle (θ i)) := by
  refine ⟨fun i => ?_, fun i j hij => ?_⟩
  · rw [unitSquare_redAngle]
    exact hP.inside i
  · rw [openSquare_redAngle, openSquare_redAngle]
    exact hP.disjoint i j hij

/-- The centre of every square of a packing lies in the board. -/
theorem IsPacking.center_mem_board {n : ℕ} {L : ℝ} {c : Fin n → Pt} {θ : Fin n → ℝ}
    (hP : IsPacking n L c θ) (i : Fin n) : c i ∈ board L :=
  hP.inside i (center_mem_unitSquare _ _)

/-- The set of sides that admit a packing of `n` unit squares is closed. -/
theorem isClosed_setOf_packs (n : ℕ) : IsClosed {L : ℝ | Packs n L} := by
  rw [← isSeqClosed_iff_isClosed]
  intro Ls L hLs hlim
  choose c θ hP using hLs
  obtain ⟨B, hB⟩ : ∃ B, ∀ k, Ls k ≤ B := by
    obtain ⟨B, hB⟩ := hlim.bddAbove_range
    exact ⟨B, fun k => hB (Set.mem_range_self k)⟩
  -- the compact box that contains all the centres and all the reduced angles
  let K : Set ((Fin n → Pt) × (Fin n → ℝ)) :=
    (Set.univ.pi fun _ : Fin n => Set.Icc (0 : ℝ) B ×ˢ Set.Icc (0 : ℝ) B) ×ˢ
      (Set.univ.pi fun _ : Fin n => Set.Icc (0 : ℝ) (Real.pi / 2))
  have hK : IsCompact K :=
    (isCompact_univ_pi fun _ => isCompact_Icc.prod isCompact_Icc).prod
      (isCompact_univ_pi fun _ => isCompact_Icc)
  have hx : ∀ k, ((c k, fun i => redAngle (θ k i)) : (Fin n → Pt) × (Fin n → ℝ)) ∈ K := by
    intro k
    refine ⟨fun i _ => ?_, fun i _ => ⟨redAngle_nonneg _, (redAngle_lt _).le⟩⟩
    obtain ⟨h1, h2, h3, h4⟩ := (hP k).center_mem_board i
    exact ⟨⟨h1, h2.trans (hB k)⟩, ⟨h3, h4.trans (hB k)⟩⟩
  obtain ⟨a, -, φ, hφ, ha⟩ := hK.tendsto_subseq hx
  have hlim2 : Tendsto (fun k => ((Ls (φ k), (c (φ k), fun i => redAngle (θ (φ k) i))) : Conf n))
      atTop (𝓝 (L, a)) :=
    (hlim.comp hφ.tendsto_atTop).prodMk_nhds ha
  have hmem : ((L, a) : Conf n) ∈ {x : Conf n | IsPacking n x.1 x.2.1 x.2.2} :=
    (isClosed_setOf_isPacking n).mem_of_tendsto hlim2
      (Eventually.of_forall fun k => (hP (φ k)).redAngle)
  exact ⟨a.1, a.2, hmem⟩

/-! ### The smallest side is attained -/

/-- The empty family of squares is a packing in every board. -/
theorem packs_zero (L : ℝ) : Packs 0 L :=
  ⟨fun i => i.elim0, fun i => i.elim0, ⟨fun i => i.elim0, fun i => i.elim0⟩⟩

/-- A board that contains at least one square has a nonnegative side. -/
theorem nonneg_of_packs {n : ℕ} (hn : 0 < n) {L : ℝ} (h : Packs n L) : 0 ≤ L := by
  obtain ⟨c, θ, hP⟩ := h
  obtain ⟨h1, h2, -, -⟩ := hP.center_mem_board ⟨0, hn⟩
  exact h1.trans h2

/-- The infimum of the sides that admit a packing is attained. -/
theorem packs_sInf {n : ℕ} (h : ∃ L, Packs n L) : Packs n (sInf {L : ℝ | Packs n L}) := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · exact packs_zero _
  · exact (isClosed_setOf_packs n).csInf_mem h ⟨0, fun L hL => nonneg_of_packs hn hL⟩

/-- If `n` squares do not fit in side `L` (and fit in some side), the smallest side exceeds
`L`. -/
theorem lt_sInf_of_not_packs {n : ℕ} {L : ℝ} (h : ∃ L', Packs n L') (hL : ¬ Packs n L) :
    L < sInf {L' : ℝ | Packs n L'} := by
  by_contra hlt
  exact hL (packs_mono (not_lt.mp hlt) (packs_sInf h))

end Sq26

#print axioms Sq26.isClosed_setOf_packs
#print axioms Sq26.packs_sInf
#print axioms Sq26.lt_sInf_of_not_packs
