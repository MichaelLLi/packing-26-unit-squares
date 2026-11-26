import Sq26Lean.Framework.Main

/-!
The class theorem with several patterns (agent L1, helper 14).

`SideGE L0 mk ρ A` says that every family that satisfies the class conditions for the assigned
set `A` on the board `L0` has side at least `U` in every axis-parallel square container.  This is
the conclusion that the final theorem needs for a class; it holds

* for an excluded class (`SideGE.of_classExcluded`),
* for a class closed by one pattern (`SideGE.of_patternClosed`),
* for a class with several pieces, each closed by its own pattern or by exclusion
  (`SideGE.of_pieces`): if every family with angles in `[0, π/2)` satisfies the restriction of
  some piece, and a family in a piece satisfies the eight statements of some pattern, then the
  class has `SideGE`.  A piece closed by exclusion holds no family, so it satisfies the second
  condition vacuously.

`FamEight` is the eight statements of a pattern for ONE family, and `FamEight.side_ge` is the
class theorem of LEAF_SPEC.md Section 1 for that family: the hypotheses of the Core Lemma hold
for the fifteen squares named by the pattern, and the Core Lemma does not care which fifteen
squares are used.  The final theorems `packs_26_iff_of_sideGE_list` and
`sInf_packs_26_of_sideGE_list` take one list of classes with `SideGE` for each.
-/

noncomputable section

namespace Sq26

open CoreLemma

variable {ι : Type*}

/-- Every family of the class has side at least `U` in every axis-parallel square container. -/
def SideGE (L0 : ℝ) (mk : ι → Pt) (ρ : ℝ) (A : Finset ι) : Prop :=
  ∀ (c : ι → Pt) (θ : ι → ℝ), ClassFamily L0 mk ρ A c θ →
    ∀ (s : ℝ) (t : Pt), (∀ i ∈ A, unitSquare (c i) (θ i) ⊆ boardAt t s) → U ≤ s

theorem SideGE.of_classExcluded {L0 ρ : ℝ} {mk : ι → Pt} {A : Finset ι}
    (h : ClassExcluded L0 mk ρ A) : SideGE L0 mk ρ A := by
  intro c θ hF
  exact absurd hF (h c θ)

theorem SideGE.of_patternClosed {L0 ρ : ℝ} {mk : ι → Pt} {A : Finset ι}
    (h : PatternClosed L0 mk ρ A) : SideGE L0 mk ρ A := by
  intro c θ hF s t hcont
  exact hF.side_ge_of_patternClosed coreLemmaStatement h hcont

/-- The eight statements of the pattern `(h, r)` for one family `(c, θ)`, with the two
requirements on the role map. -/
structure FamEight (A : Finset ι) (c : ι → Pt) (θ : ι → ℝ) (h : BoardSym) (r : Role → ι) :
    Prop where
  inj : Function.Injective r
  mem : ∀ j, r j ∈ A
  sw1 : LeafStmt1 h .SW (fun j => c (r j)) (fun j => θ (r j))
  sw2 : LeafStmt2W h .SW (fun j => c (r j)) (fun j => θ (r j))
  se1 : LeafStmt1 h .SE (fun j => c (r j)) (fun j => θ (r j))
  se2 : LeafStmt2E h .SE .CSE (fun j => c (r j)) (fun j => θ (r j))
  nw1 : LeafStmt1 h .NW (fun j => c (r j)) (fun j => θ (r j))
  nw2 : LeafStmt2W h .NW (fun j => c (r j)) (fun j => θ (r j))
  ne1 : LeafStmt1 h .NE (fun j => c (r j)) (fun j => θ (r j))
  ne2 : LeafStmt2E h .NE .CNE (fun j => c (r j)) (fun j => θ (r j))

/-- The class theorem for one family: a family of the class that satisfies the eight statements
of some pattern has side at least `U`. -/
theorem FamEight.side_ge {L0 ρ : ℝ} {mk : ι → Pt} {A : Finset ι} {c : ι → Pt} {θ : ι → ℝ}
    (hF : ClassFamily L0 mk ρ A c θ) {h : BoardSym} {r : Role → ι} (hE : FamEight A c θ h r)
    {s : ℝ} {t : Pt} (hcont : ∀ i ∈ A, unitSquare (c i) (θ i) ⊆ boardAt t s) : U ≤ s := by
  -- the eight statements for this family
  obtain ⟨bSW, tSW, zSW, hbSW, htSW, hzSW, h1SW⟩ := hE.sw1
  obtain ⟨bSW', aSW, hbSW', haSW, sSW, s'SW, hsSW, hs'SW, h2SW, hgSW⟩ := hE.sw2
  obtain ⟨bSE, tSE, zSE, hbSE, htSE, hzSE, h1SE⟩ := hE.se1
  obtain ⟨bSE', aSE, cSE, hbSE', haSE, hcSE, sSE, s'SE, hsSE, hs'SE, h2SE, h3SE, hgSE⟩ :=
    hE.se2
  obtain ⟨bNW, tNW, zNW, hbNW, htNW, hzNW, h1NW⟩ := hE.nw1
  obtain ⟨bNW', aNW, hbNW', haNW, sNW, s'NW, hsNW, hs'NW, h2NW, hgNW⟩ := hE.nw2
  obtain ⟨bNE, tNE, zNE, hbNE, htNE, hzNE, h1NE⟩ := hE.ne1
  obtain ⟨bNE', aNE, cNE, hbNE', haNE, hcNE, sNE, s'NE, hsNE, hs'NE, h2NE, h3NE, hgNE⟩ :=
    hE.ne2
  -- one deviation for every role
  have hdev : ∀ j : Role, ∃ d, IsDev j (θ (r j)) d := by
    intro j
    cases j with
    | A k =>
      cases k
      · exact ⟨_, haSW⟩
      · exact ⟨_, haSE⟩
      · exact ⟨_, haNW⟩
      · exact ⟨_, haNE⟩
    | B k =>
      cases k
      · exact ⟨_, hbSW⟩
      · exact ⟨_, hbSE⟩
      · exact ⟨_, hbNW⟩
      · exact ⟨_, hbNE⟩
    | T k =>
      cases k
      · exact ⟨_, htSW⟩
      · exact ⟨_, htSE⟩
      · exact ⟨_, htNW⟩
      · exact ⟨_, htNE⟩
    | CSE => exact ⟨_, hcSE⟩
    | CNE => exact ⟨_, hcNE⟩
    | Z => exact ⟨_, hzSW⟩
  choose dev hdev using hdev
  -- the deviations used by the statements are these
  obtain rfl := hbSW.unique (hdev (.B .SW))
  obtain rfl := htSW.unique (hdev (.T .SW))
  obtain rfl := hzSW.unique (hdev .Z)
  obtain rfl := hbSW'.unique (hdev (.B .SW))
  obtain rfl := haSW.unique (hdev (.A .SW))
  obtain rfl := hbSE.unique (hdev (.B .SE))
  obtain rfl := htSE.unique (hdev (.T .SE))
  obtain rfl := hzSE.unique (hdev .Z)
  obtain rfl := hbSE'.unique (hdev (.B .SE))
  obtain rfl := haSE.unique (hdev (.A .SE))
  obtain rfl := hcSE.unique (hdev .CSE)
  obtain rfl := hbNW.unique (hdev (.B .NW))
  obtain rfl := htNW.unique (hdev (.T .NW))
  obtain rfl := hzNW.unique (hdev .Z)
  obtain rfl := hbNW'.unique (hdev (.B .NW))
  obtain rfl := haNW.unique (hdev (.A .NW))
  obtain rfl := hbNE.unique (hdev (.B .NE))
  obtain rfl := htNE.unique (hdev (.T .NE))
  obtain rfl := hzNE.unique (hdev .Z)
  obtain rfl := hbNE'.unique (hdev (.B .NE))
  obtain rfl := haNE.unique (hdev (.A .NE))
  obtain rfl := hcNE.unique (hdev .CNE)
  have hsq : ∀ j, unitSquare (c (r j)) (coreAngle dev j) = unitSquare (c (r j)) (θ (r j)) := by
    intro j
    rw [coreAngle_eq]
    exact (hdev j).unitSquare_eq _
  have hP : PatternHyp h (fun j => c (r j)) dev :=
    ⟨⟨h1SW, sSW, s'SW, hsSW, hs'SW, h2SW, hgSW⟩,
      ⟨h1SE, sSE, s'SE, hsSE, hs'SE, h2SE, h3SE, hgSE⟩,
      ⟨h1NW, sNW, s'NW, hsNW, hs'NW, h2NW, hgNW⟩,
      ⟨h1NE, sNE, s'NE, hsNE, hs'NE, h2NE, h3NE, hgNE⟩⟩
  -- the images of the role squares under the pattern symmetry
  have hsq1 : ∀ j, unitSquare (h.pt L0 (c (r j))) (coreAngle (fun r => h.esign * dev r) j) =
      unitSquare (h.pt L0 (c (r j))) (h.ang (θ (r j))) := by
    intro j
    calc unitSquare (h.pt L0 (c (r j))) (coreAngle (fun r => h.esign * dev r) j)
        = unitSquare (h.pt L0 (c (r j))) (h.ang (coreAngle dev j)) :=
          (unitSquare_ang_coreAngle h _ dev j).symm
      _ = (h.motion L0).f '' unitSquare (c (r j)) (coreAngle dev j) :=
          ((h.motion L0).image_unitSquare _ _).symm
      _ = (h.motion L0).f '' unitSquare (c (r j)) (θ (r j)) := by rw [hsq j]
      _ = unitSquare (h.pt L0 (c (r j))) (h.ang (θ (r j))) := (h.motion L0).image_unitSquare _ _
  -- the Core Lemma for the container
  refine forcesSideU_coreH coreLemmaStatement s (h.pt (L0 - s) t) (fun j => h.pt L0 (c (r j)))
    (fun j => coreAngle (fun r => h.esign * dev r) j) ?_ ?_
    ⟨fun r => h.esign * dev r, fun _ => rfl, hP.coreHyp L0⟩
  · intro j
    rw [hsq1 j]
    exact (h.motion L0).unitSquare_subset (fun p hp => h.pt_mem_boardAt L0 hp)
      (hcont _ (hE.mem j))
  · intro j k hjk
    rw [openSquare_eq_of_unitSquare_eq (hsq1 j), openSquare_eq_of_unitSquare_eq (hsq1 k)]
    exact (h.motion L0).disjoint_openSquare
      (hF.disjoint _ (hE.mem j) _ (hE.mem k) (hE.inj.ne hjk))

/-- **The class theorem with several pieces and patterns.** -/
theorem SideGE.of_pieces {L0 ρ : ℝ} {mk : ι → Pt} {A : Finset ι} {P : Type*}
    (R : P → (ι → Pt) → (ι → ℝ) → Prop)
    (hcover : ∀ c θ, ClassFamily L0 mk ρ A c θ → (∀ i, 0 ≤ θ i ∧ θ i < Real.pi / 2) →
      ∃ p, R p c θ)
    (hpiece : ∀ p c θ, ClassFamily L0 mk ρ A c θ → (∀ i, 0 ≤ θ i ∧ θ i < Real.pi / 2) →
      R p c θ → ∃ (h : BoardSym) (r : Role → ι), FamEight A c θ h r) :
    SideGE L0 mk ρ A := by
  intro c θ hF s t hcont
  have hF' := hF.redAngle
  have hang : ∀ i, 0 ≤ redAngle (θ i) ∧ redAngle (θ i) < Real.pi / 2 :=
    fun i => ⟨redAngle_nonneg _, redAngle_lt _⟩
  obtain ⟨p, hp⟩ := hcover c _ hF' hang
  obtain ⟨h, r, hE⟩ := hpiece p c _ hF' hang hp
  refine hE.side_ge hF' (s := s) (t := t) ?_
  intro i hi
  rw [unitSquare_redAngle]
  exact hcont i hi

/-- The class theorem for a board: if every set of `n` marks is, after a symmetry of the marked
board, the assigned set of a class with `SideGE`, every packing of `n` unit squares in a square
of side `s ≤ L0` has `U ≤ s`. -/
theorem side_ge_of_sideGE_assigned [Finite ι] {n : ℕ} {L0 ρ : ℝ} {mk : ι → Pt}
    (hρ : ρ < 1 / 2) (hCP : CP L0 mk ρ)
    (hcl : ∀ A : Finset ι, A.card = n → ∃ σ : Equiv.Perm ι, IsMarkSym L0 mk σ ∧
      SideGE L0 mk ρ (A.map σ.toEmbedding))
    {s : ℝ} (hs : s ≤ L0) (hpack : Packs n s) : U ≤ s := by
  classical
  obtain ⟨c, θ, hP⟩ := hpack
  -- the packing lies in the board `L0`, in the corner position
  obtain ⟨a, c', θ', hinj, -, hc, hθ, hF⟩ := (hP.mono hs).exists_classFamily hρ hCP
  have hcard : (Finset.univ.image a).card = n := by
    rw [Finset.card_image_of_injective _ hinj, Finset.card_univ, Fintype.card_fin]
  obtain ⟨σ, ⟨h, hh⟩, hsg⟩ := hcl _ hcard
  -- apply the symmetry of the marked board
  have hF' := hF.markSym h hh
  refine hsg _ _ hF' s (h.pt (L0 - s) (0, 0)) ?_
  intro j hj
  have hj' : σ.symm j ∈ Finset.univ.image a := Finset.mem_map_equiv.1 hj
  obtain ⟨k, -, hk⟩ := Finset.mem_image.1 hj'
  refine (h.motion L0).unitSquare_subset (fun p hp => h.pt_mem_boardAt L0 hp) ?_
  rw [← hk, hc, hθ, ← board_eq_boardAt]
  exact hP.inside k

/-- Determination of the smallest side from classes with `SideGE`, in terms of unassigned sets. -/
theorem packs_26_iff_of_sideGE [Fintype ι] [DecidableEq ι] (hpack : Packs 26 U) {L0 ρ : ℝ}
    {mk : ι → Pt} (hρ : ρ < 1 / 2) (hUL0 : U ≤ L0) (hCP : CP L0 mk ρ)
    (hclasses : ∀ Un : Finset ι, Un.card = Fintype.card ι - 26 →
      ∃ σ : Equiv.Perm ι, IsMarkSym L0 mk σ ∧ SideGE L0 mk ρ (Un.map σ.toEmbedding)ᶜ) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L := by
  intro L
  constructor
  · intro hL
    by_cases h : L ≤ L0
    · exact side_ge_of_sideGE_assigned hρ hCP
        (assigned_of_unassigned (Q := fun A => SideGE L0 mk ρ A) hclasses) h hL
    · exact hUL0.trans (not_le.1 h).le
  · intro hL
    exact packs_mono hL hpack

/-- Determination of the smallest side from a list of classes of the board of side
`28107/5000`, each with `SideGE`. -/
theorem packs_26_iff_of_sideGE_list (cls : List Quad) (hcover : coverOK cls = true)
    (h : ∀ q ∈ cls, SideGE (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L := by
  exact packs_26_iff_of_sideGE packs_26_U rho_lt_half U_le_28107_div_5000 cp_master_L0
    (classes_of_list (P := fun A => SideGE (28107 / 5000) masterMarks (99999 / 200000) A)
      masterMarks_isMarkSym hcover h)

/-- The same in the form `s(26) = U`. -/
theorem sInf_packs_26_of_sideGE_list (cls : List Quad) (hcover : coverOK cls = true)
    (h : ∀ q ∈ cls, SideGE (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ) :
    sInf {L : ℝ | Packs 26 L} = U := by
  exact sInf_packs_26_of_iff (packs_26_iff_of_sideGE_list cls hcover h)

end Sq26
