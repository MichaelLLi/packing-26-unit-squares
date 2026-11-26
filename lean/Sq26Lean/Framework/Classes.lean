import Sq26Lean.Framework.Basic

/-!
The case split (agent L2, deliverable 2): SPEC.md Section 1.

* `IsPacking.exists_classFamily`: under the core property, a packing of `n` squares in the board
  has an injective assignment of nearest marks, and the squares, indexed by their marks, satisfy
  the class conditions for the assigned set.
* `ClassFamily.map_motion`, `ClassExcluded.of_markSym`: a symmetry of the marked board maps the
  families of one class to the families of the image class.
* `no_packing_of_classes_excluded`: the theorem for a board.
-/

noncomputable section

namespace Sq26

variable {ι : Type*}

/-! ### Transport of the class conditions by a motion -/

/-- Transport of a class family by a motion `g` and a permutation `σ` of the mark indices, where
`g` maps the board `L` into the board `L'` and the mark `i` of `mk` to the mark `σ i` of `mk'`. -/
theorem ClassFamily.map_motion {L L' ρ : ℝ} {mk mk' : ι → Pt} {A : Finset ι} {c : ι → Pt}
    {θ : ι → ℝ} (g : Motion) (σ : Equiv.Perm ι) (hb : ∀ p ∈ board L, g.f p ∈ board L')
    (hmk : ∀ i, mk' (σ i) = g.f (mk i)) (hF : ClassFamily L mk ρ A c θ) :
    ClassFamily L' mk' ρ (A.map σ.toEmbedding) (fun j => g.f (c (σ.symm j)))
      (fun j => g.τ (θ (σ.symm j))) := by
  have hmem : ∀ {j}, j ∈ A.map σ.toEmbedding → σ.symm j ∈ A := fun hj =>
    Finset.mem_map_equiv.1 hj
  have hmk' : ∀ j, mk' j = g.f (mk (σ.symm j)) := fun j => by
    rw [← hmk, Equiv.apply_symm_apply]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro j hj
    exact g.unitSquare_subset hb (hF.wall _ (hmem hj))
  · intro j hj
    change ownNorm (g.f (c (σ.symm j))) (g.τ (θ (σ.symm j))) (mk' j) ≤ ρ
    rw [hmk' j, g.ownNorm_eq]
    exact hF.core _ (hmem hj)
  · intro j hj k
    show ownNorm (g.f (c (σ.symm j))) (g.τ (θ (σ.symm j))) (mk' j) ≤
      ownNorm (g.f (c (σ.symm j))) (g.τ (θ (σ.symm j))) (mk' k)
    rw [hmk' j, hmk' k, g.ownNorm_eq, g.ownNorm_eq]
    exact hF.nearest _ (hmem hj) _
  · intro j hj k hk hkj hin
    have hin' : mk' k ∈ openSquare (g.f (c (σ.symm j))) (g.τ (θ (σ.symm j))) := hin
    rw [hmk' k, g.mem_openSquare_iff] at hin'
    exact hF.noAssigned _ (hmem hj) _ (hmem hk) (fun h => hkj (σ.symm.injective h)) hin'
  · intro j hj k hk hjk
    exact g.disjoint_openSquare
      (hF.disjoint _ (hmem hj) _ (hmem hk) (fun h => hjk (σ.symm.injective h)))

/-- Transport of a class family by a motion that keeps the indexing of the marks. -/
theorem ClassFamily.motion {L L' ρ : ℝ} {mk mk' : ι → Pt} {A : Finset ι} {c : ι → Pt}
    {θ : ι → ℝ} (g : Motion) (hb : ∀ p ∈ board L, g.f p ∈ board L')
    (hmk : ∀ i, mk' i = g.f (mk i)) (hF : ClassFamily L mk ρ A c θ) :
    ClassFamily L' mk' ρ A (fun j => g.f (c j)) (fun j => g.τ (θ j)) := by
  have h := hF.map_motion g (Equiv.refl ι) hb hmk
  simpa using h

/-- Symmetry (SPEC.md Section 1): if `σ` is induced by a board symmetry that preserves the marks,
a family of the class with assigned set `A` is mapped to a family of the class with assigned set
`σ(A)`. -/
theorem ClassFamily.markSym {L ρ : ℝ} {mk : ι → Pt} {A : Finset ι} {c : ι → Pt} {θ : ι → ℝ}
    {σ : Equiv.Perm ι} (h : BoardSym) (hσ : ∀ i, mk (σ i) = h.pt L (mk i))
    (hF : ClassFamily L mk ρ A c θ) :
    ClassFamily L mk ρ (A.map σ.toEmbedding) (fun j => h.pt L (c (σ.symm j)))
      (fun j => h.ang (θ (σ.symm j))) :=
  hF.map_motion (h.motion L) σ (fun _ hp => h.pt_mem_board hp) hσ

/-- One excluded representative per orbit suffices: if the class `σ(A)` is excluded and `σ` is a
symmetry of the marked board, the class `A` is excluded. -/
theorem ClassExcluded.of_markSym {L ρ : ℝ} {mk : ι → Pt} {A : Finset ι} {σ : Equiv.Perm ι}
    (hσ : IsMarkSym L mk σ) (hex : ClassExcluded L mk ρ (A.map σ.toEmbedding)) :
    ClassExcluded L mk ρ A := by
  obtain ⟨h, hh⟩ := hσ
  intro c θ hF
  exact hex _ _ (hF.markSym h hh)

/-! ### The assignment of a packing -/

/-- Assignment (SPEC.md Section 1).  Assume the core property with `ρ < 1/2`.  For a packing of
`n` squares in the board there are an injective map `a` from the squares to the marks, with `a k`
a nearest mark of the square `k`, and a family indexed by the marks that extends the packing
(`c' (a k) = c k`, `θ' (a k) = θ k`) and satisfies the class conditions for the assigned set
`a(Fin n)`. -/
theorem IsPacking.exists_classFamily [Finite ι] [DecidableEq ι] {n : ℕ} {L ρ : ℝ} {mk : ι → Pt}
    (hρ : ρ < 1 / 2) (hCP : CP L mk ρ) {c : Fin n → Pt} {θ : Fin n → ℝ}
    (hP : IsPacking n L c θ) :
    ∃ (a : Fin n → ι) (c' : ι → Pt) (θ' : ι → ℝ), Function.Injective a ∧
      (∀ k, IsNearestMark mk (c k) (θ k) (a k)) ∧
      (∀ k, c' (a k) = c k) ∧ (∀ k, θ' (a k) = θ k) ∧
      ClassFamily L mk ρ (Finset.univ.image a) c' θ' := by
  -- a nearest mark exists for every square
  have hex : ∀ k, ∃ i, IsNearestMark mk (c k) (θ k) i := by
    intro k
    obtain ⟨i0, _⟩ := hCP (c k) (θ k) (hP.inside k)
    have : Nonempty ι := ⟨i0⟩
    exact Finite.exists_min (fun i => ownNorm (c k) (θ k) (mk i))
  choose a ha using hex
  -- by CP it is within `ρ`, hence in the open square
  have hcore : ∀ k, ownNorm (c k) (θ k) (mk (a k)) ≤ ρ := by
    intro k
    obtain ⟨i0, hi0⟩ := hCP (c k) (θ k) (hP.inside k)
    exact (ha k i0).trans hi0
  have hopen : ∀ k, mk (a k) ∈ openSquare (c k) (θ k) := fun k =>
    mem_openSquare_of_ownNorm_lt (hcore k) hρ
  -- the assignment is injective because the open squares are disjoint
  have hinj : Function.Injective a := by
    intro k k' hkk
    by_contra hne
    have h2 : mk (a k) ∈ openSquare (c k') (θ k') := by
      rw [hkk]
      exact hopen k'
    exact Set.disjoint_left.1 (hP.disjoint k k' hne) (hopen k) h2
  have hc : ∀ k, Function.extend a c (fun _ => (0 : Pt)) (a k) = c k := fun k =>
    hinj.extend_apply _ _ k
  have hθ : ∀ k, Function.extend a θ (fun _ => (0 : ℝ)) (a k) = θ k := fun k =>
    hinj.extend_apply _ _ k
  refine ⟨a, Function.extend a c (fun _ => 0), Function.extend a θ (fun _ => 0), hinj, ha, hc, hθ,
    ?_, ?_, ?_, ?_, ?_⟩
  · intro i hi
    obtain ⟨k, -, rfl⟩ := Finset.mem_image.1 hi
    rw [hc, hθ]
    exact hP.inside k
  · intro i hi
    obtain ⟨k, -, rfl⟩ := Finset.mem_image.1 hi
    rw [hc, hθ]
    exact hcore k
  · intro i hi j
    obtain ⟨k, -, rfl⟩ := Finset.mem_image.1 hi
    rw [hc, hθ]
    exact ha k j
  · intro i hi j hj hji
    obtain ⟨k, -, rfl⟩ := Finset.mem_image.1 hi
    obtain ⟨k', -, rfl⟩ := Finset.mem_image.1 hj
    rw [hc, hθ]
    intro hin
    have hkk : k' ≠ k := fun h => hji (by rw [h])
    exact Set.disjoint_left.1 (hP.disjoint k' k hkk) (hopen k') hin
  · intro i hi j hj hij
    obtain ⟨k, -, rfl⟩ := Finset.mem_image.1 hi
    obtain ⟨k', -, rfl⟩ := Finset.mem_image.1 hj
    rw [hc, hθ, hc, hθ]
    exact hP.disjoint k k' (fun h => hij (by rw [h]))

/-! ### The theorem for a board -/

/-- Theorem for a board, stated with assigned sets.  If the core property holds and every set `A`
of `n` marks is, after a symmetry of the marked board, the assigned set of an excluded class,
then `n` unit squares do not fit in the board of side `L`. -/
theorem no_packing_of_assigned_excluded [Finite ι] {n : ℕ} {L ρ : ℝ}
    {mk : ι → Pt} (hρ : ρ < 1 / 2) (hCP : CP L mk ρ)
    (hex : ∀ A : Finset ι, A.card = n →
      ∃ σ : Equiv.Perm ι, IsMarkSym L mk σ ∧ ClassExcluded L mk ρ (A.map σ.toEmbedding)) :
    ¬ Packs n L := by
  classical
  rintro ⟨c, θ, hP⟩
  obtain ⟨a, c', θ', hinj, -, -, -, hF⟩ := hP.exists_classFamily hρ hCP
  have hcard : (Finset.univ.image a).card = n := by
    rw [Finset.card_image_of_injective _ hinj, Finset.card_univ, Fintype.card_fin]
  obtain ⟨σ, hσ, hexcl⟩ := hex _ hcard
  exact ClassExcluded.of_markSym hσ hexcl c' θ' hF

/-- Passage from unassigned sets to assigned sets: a statement about all sets `Un` of `|M| - n`
marks, in which the class is named by the complement of `σ(Un)`, gives the same statement about
all sets `A` of `n` marks, with the class named by `σ(A)`. -/
theorem assigned_of_unassigned [Fintype ι] [DecidableEq ι] {n : ℕ} {S : Equiv.Perm ι → Prop}
    {Q : Finset ι → Prop}
    (h : ∀ Un : Finset ι, Un.card = Fintype.card ι - n →
      ∃ σ : Equiv.Perm ι, S σ ∧ Q (Un.map σ.toEmbedding)ᶜ) :
    ∀ A : Finset ι, A.card = n → ∃ σ : Equiv.Perm ι, S σ ∧ Q (A.map σ.toEmbedding) := by
  intro A hA
  obtain ⟨σ, hσ, hQ⟩ := h Aᶜ (by rw [Finset.card_compl, hA])
  refine ⟨σ, hσ, ?_⟩
  have hset : (Aᶜ.map σ.toEmbedding)ᶜ = A.map σ.toEmbedding := by
    ext j
    simp [Finset.mem_map_equiv]
  rwa [hset] at hQ

/-- Theorem for a board (SPEC.md Section 1), stated with unassigned sets.  If the core property
holds and every set `Un` of `|M| - n` marks is, after a symmetry of the marked board, the
unassigned set of an excluded class, then `n` unit squares do not fit in the board of side `L`. -/
theorem no_packing_of_classes_excluded [Fintype ι] [DecidableEq ι] {n : ℕ} {L ρ : ℝ}
    {mk : ι → Pt} (hρ : ρ < 1 / 2) (hCP : CP L mk ρ)
    (hex : ∀ Un : Finset ι, Un.card = Fintype.card ι - n →
      ∃ σ : Equiv.Perm ι, IsMarkSym L mk σ ∧ ClassExcluded L mk ρ (Un.map σ.toEmbedding)ᶜ) :
    ¬ Packs n L :=
  no_packing_of_assigned_excluded hρ hCP (assigned_of_unassigned hex)

/-- The identity is a symmetry of every marked board. -/
theorem isMarkSym_refl (L : ℝ) (mk : ι → Pt) : IsMarkSym L mk (Equiv.refl ι) :=
  ⟨⟨false, false, false⟩, fun _ => rfl⟩

/-- A permutation `σ` of the marks with `mk (σ i) = (L - x_i, L - y_i)` is the symmetry induced
by the half turn of the board. -/
theorem isMarkSym_halfTurn {L : ℝ} {mk : ι → Pt} {σ : Equiv.Perm ι}
    (h : ∀ i, mk (σ i) = (L - (mk i).1, L - (mk i).2)) : IsMarkSym L mk σ :=
  ⟨BoardSym.halfTurn, fun i => (h i).trans rfl⟩

end Sq26
