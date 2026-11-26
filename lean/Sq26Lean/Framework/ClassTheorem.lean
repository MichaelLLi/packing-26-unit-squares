import Sq26Lean.Framework.Classes
import Sq26Lean.LeafInterface

/-!
The class theorem (agent L2, deliverable 4): LEAF_SPEC.md Section 1.

Part A is abstract.  `ForcesSideU H` says that a hypothesis `H` on the poses of some role squares
forces every axis-parallel square container to have side at least `U`.  If a class is
`LemmaClosed` for `H` (a pattern exists such that every family of the class satisfies `H` after the
pattern symmetry), then every family of the class that lies in an axis-parallel square of side `s`
has `U ≤ s` (`ClassFamily.side_ge_of_lemmaClosed`).  The lemma is applied to the container of the
family, not to the board.

Part B instantiates `H` with the hypotheses of the Core Lemma of agent L1.  The Core Lemma enters
as the proposition `CoreLemmaStatement`, which is the statement of `Sq26.core_lemma`; nothing in
this file uses the theorem `core_lemma` itself.  The hypotheses are invariant under translation
(`coreHyp_translate`), so the lemma holds for containers in any position (`forcesSideU_coreH`).

Part C is the form in which the lemma trees deliver the hypotheses: the eight statements of
LEAF_SPEC.md Section 3 in the frame coordinates of Section 2 for a pattern symmetry `h`
(`PatternHyp`, defined in `Sq26Lean/LeafInterface.lean`).  `PatternHyp.coreHyp` proves that these are the hypotheses of the Core Lemma for
the images of the role squares under `h`, and `PatternClosed.lemmaClosed` concludes.
-/

noncomputable section

namespace Sq26

variable {ι : Type*}

/-! ### Part A: the abstract class theorem -/

/-- Class theorem (LEAF_SPEC.md Section 1), abstract form.  Let the class with assigned set `A`
be closed by a lemma with hypothesis `H` that forces side `U`.  Then every family that satisfies
the class conditions on the board `L0` and lies in an axis-parallel square of side `s` (the
container of the packing, in any position) has `U ≤ s`. -/
theorem ClassFamily.side_ge_of_lemmaClosed {R : Type*} {H : (R → Pt) → (R → ℝ) → Prop}
    (hH : ForcesSideU H) {L0 ρ : ℝ} {mk : ι → Pt} {A : Finset ι}
    (hcl : LemmaClosed H L0 mk ρ A) {c : ι → Pt} {θ : ι → ℝ} (hF : ClassFamily L0 mk ρ A c θ)
    {s : ℝ} {t : Pt} (hcont : ∀ i ∈ A, unitSquare (c i) (θ i) ⊆ boardAt t s) : U ≤ s := by
  obtain ⟨h, r, hr, hrA, hpat⟩ := hcl
  obtain ⟨c₁, θ₁, hsq, hH1⟩ := hpat c θ hF
  refine hH s (h.pt (L0 - s) t) c₁ θ₁ ?_ ?_ hH1
  · intro j
    rw [hsq j]
    exact (h.motion L0).unitSquare_subset (fun p hp => h.pt_mem_boardAt L0 hp) (hcont _ (hrA j))
  · intro j k hjk
    rw [openSquare_eq_of_unitSquare_eq (hsq j), openSquare_eq_of_unitSquare_eq (hsq k)]
    exact (h.motion L0).disjoint_openSquare (hF.disjoint _ (hrA j) _ (hrA k) (hr.ne hjk))

/-- Lower bound from classes.  Assume the core property of the board `L0` and a lemma with
hypothesis `H` that forces side `U`.  If every set `A` of `n` marks is, after a symmetry of the
marked board, the assigned set of a class that is excluded on the board `L0` or closed by the
lemma, then every packing of `n` unit squares in a square of side `s ≤ L0` has `U ≤ s`. -/
theorem side_ge_of_classes [Finite ι] {R : Type*} {H : (R → Pt) → (R → ℝ) → Prop}
    (hH : ForcesSideU H) {n : ℕ} {L0 ρ : ℝ} {mk : ι → Pt} (hρ : ρ < 1 / 2) (hCP : CP L0 mk ρ)
    (hcl : ∀ A : Finset ι, A.card = n → ∃ σ : Equiv.Perm ι, IsMarkSym L0 mk σ ∧
      (ClassExcluded L0 mk ρ (A.map σ.toEmbedding) ∨
        LemmaClosed H L0 mk ρ (A.map σ.toEmbedding)))
    {s : ℝ} (hs : s ≤ L0) (hpack : Packs n s) : U ≤ s := by
  classical
  obtain ⟨c, θ, hP⟩ := hpack
  -- the packing lies in the board `L0`, in the corner position
  obtain ⟨a, c', θ', hinj, -, hc, hθ, hF⟩ := (hP.mono hs).exists_classFamily hρ hCP
  have hcard : (Finset.univ.image a).card = n := by
    rw [Finset.card_image_of_injective _ hinj, Finset.card_univ, Fintype.card_fin]
  obtain ⟨σ, ⟨h, hh⟩, hcase⟩ := hcl _ hcard
  -- apply the symmetry of the marked board
  have hF' := hF.markSym h hh
  rcases hcase with hex | hlc
  · exact absurd hF' (hex _ _)
  · refine hF'.side_ge_of_lemmaClosed hH hlc (s := s) (t := h.pt (L0 - s) (0, 0)) ?_
    intro j hj
    have hj' : σ.symm j ∈ Finset.univ.image a := Finset.mem_map_equiv.1 hj
    obtain ⟨k, -, hk⟩ := Finset.mem_image.1 hj'
    refine (h.motion L0).unitSquare_subset (fun p hp => h.pt_mem_boardAt L0 hp) ?_
    rw [← hk, hc, hθ, ← board_eq_boardAt]
    exact hP.inside k

/-! ### Part B: the Core Lemma as a lemma that forces side `U` -/

open CoreLemma

/-- The statement of the Core Lemma (the theorem `Sq26.core_lemma` of agent L1) as a
proposition. -/
def CoreLemmaStatement : Prop :=
  ∀ (L : ℝ) (c : Role → Pt) (dev : Role → ℝ),
    CoreInBoard L c dev → CoreDisjoint c dev → CoreHyp c dev → U ≤ L

namespace CoreLemma

theorem FPose.ext' {p q : FPose} (hX : p.X = q.X) (hY : p.Y = q.Y) (hd : p.dev = q.dev) :
    p = q := by
  cases p
  cases q
  simp only [FPose.mk.injEq]
  exact ⟨hX, hY, hd⟩

/-- A frame pose with the centre shifted by `(a, b)`. -/
def FPose.shift (q : FPose) (a b : ℝ) : FPose := ⟨q.X + a, q.Y + b, q.dev⟩

@[simp] theorem FPose.shift_dev (q : FPose) (a b : ℝ) : (q.shift a b).dev = q.dev := rfl

theorem FPose.shift_X_sub (p q : FPose) (a b : ℝ) :
    (p.shift a b).X - (q.shift a b).X = p.X - q.X := by
  simp only [FPose.shift]
  ring

theorem FPose.shift_Y_sub (p q : FPose) (a b : ℝ) :
    (p.shift a b).Y - (q.shift a b).Y = p.Y - q.Y := by
  simp only [FPose.shift]
  ring

theorem apexV_shift_sub (B Z : FPose) (a b : ℝ) :
    apexV (B.shift a b) - (Z.shift a b).V = apexV B - Z.V := by
  simp only [apexV, FPose.V, FPose.shift]
  ring

theorem qPar_shift (B S : FPose) (a b : ℝ) : qPar (B.shift a b) (S.shift a b) = qPar B S := by
  simp only [qPar, apexU, apexV, FPose.U, FPose.V, FPose.shift]
  ring

/-- (H1) contains only differences of positions. -/
theorem hypH1_shift (B T Z : FPose) (a b : ℝ) :
    HypH1 (B.shift a b) (T.shift a b) (Z.shift a b) ↔ HypH1 B T Z := by
  simp only [HypH1, apexV_shift_sub, qPar_shift, FPose.shift_dev]

/-- (H2) contains only differences of positions. -/
theorem hypH2_shift (B A : FPose) (s a b : ℝ) :
    HypH2 (B.shift a b) (A.shift a b) s ↔ HypH2 B A s := by
  simp only [HypH2, FPose.shift_X_sub, FPose.shift_Y_sub, FPose.shift_dev]

/-- (H3) contains only differences of positions. -/
theorem hypH3_shift (B C : FPose) (s' a b : ℝ) :
    HypH3 (B.shift a b) (C.shift a b) s' ↔ HypH3 B C s' := by
  simp only [HypH3, FPose.shift_X_sub, FPose.shift_Y_sub, FPose.shift_dev]

/-- (G) contains no position. -/
theorem hypG_shift (m : ℝ) (B : FPose) (s s' a b : ℝ) :
    HypG m (B.shift a b) s s' ↔ HypG m B s s' := by
  simp only [HypG, FPose.shift_dev]

theorem westHyp_shift (B A T Z : FPose) (a b : ℝ) :
    WestHyp (B.shift a b) (A.shift a b) (T.shift a b) (Z.shift a b) ↔ WestHyp B A T Z := by
  simp only [WestHyp, hypH1_shift, hypH2_shift, hypG_shift]

theorem eastHyp_shift (B A C T Z : FPose) (a b : ℝ) :
    EastHyp (B.shift a b) (A.shift a b) (C.shift a b) (T.shift a b) (Z.shift a b) ↔
      EastHyp B A C T Z := by
  simp only [EastHyp, hypH1_shift, hypH2_shift, hypH3_shift, hypG_shift]

/-- A translation of all squares shifts every corner pose by the same vector. -/
theorem cornerPose_translate (c : Role → Pt) (dev : Role → ℝ) (a b : ℝ) (k : Corner) (r : Role) :
    cornerPose (fun r => ((c r).1 + a, (c r).2 + b)) dev k r =
      (cornerPose c dev k r).shift (k.sx * a) (k.sy * b) := by
  apply FPose.ext' <;> simp only [cornerPose, framePose, FPose.shift] <;> ring

/-- The hypotheses of the Core Lemma are invariant under translation: they contain only relative
positions and angles, and no side of a container. -/
theorem coreHyp_translate (c : Role → Pt) (dev : Role → ℝ) (a b : ℝ) :
    CoreHyp (fun r => ((c r).1 + a, (c r).2 + b)) dev ↔ CoreHyp c dev := by
  constructor
  · rintro ⟨h1, h2, h3, h4⟩
    refine ⟨?_, ?_, ?_, ?_⟩
    · simpa only [cornerPose_translate, westHyp_shift] using h1
    · simpa only [cornerPose_translate, eastHyp_shift] using h2
    · simpa only [cornerPose_translate, westHyp_shift] using h3
    · simpa only [cornerPose_translate, eastHyp_shift] using h4
  · rintro ⟨h1, h2, h3, h4⟩
    refine ⟨?_, ?_, ?_, ?_⟩
    · simpa only [cornerPose_translate, westHyp_shift] using h1
    · simpa only [cornerPose_translate, eastHyp_shift] using h2
    · simpa only [cornerPose_translate, westHyp_shift] using h3
    · simpa only [cornerPose_translate, eastHyp_shift] using h4

end CoreLemma

/-- The hypothesis of the Core Lemma for fifteen poses `(c r, θ r)`: the angles are
`coreAngle dev r` for some deviations `dev` that satisfy `CoreHyp`. -/
def CoreH (c : Role → Pt) (θ : Role → ℝ) : Prop :=
  ∃ dev : Role → ℝ, (∀ r, θ r = coreAngle dev r) ∧ CoreHyp c dev

/-- The Core Lemma forces side `U` for containers in any position: the lemma is applied to the
container translated so that its lower left corner is the origin. -/
theorem forcesSideU_coreH (hcore : CoreLemmaStatement) : ForcesSideU CoreH := by
  rintro s t c θ hin hdis ⟨dev, hθ, hH⟩
  set g := Motion.translate (-t.1, -t.2) with hg
  have hboard : ∀ p ∈ boardAt t s, g.f p ∈ board s := by
    rintro p ⟨h1, h2, h3, h4⟩
    refine ⟨?_, ?_, ?_, ?_⟩
    · change 0 ≤ p.1 + -t.1
      linarith
    · change p.1 + -t.1 ≤ s
      linarith
    · change 0 ≤ p.2 + -t.2
      linarith
    · change p.2 + -t.2 ≤ s
      linarith
  have hin' : ∀ r, coreSq (fun r => ((c r).1 + -t.1, (c r).2 + -t.2)) dev r ⊆ board s := by
    intro r
    have h := g.unitSquare_subset hboard (hin r)
    rw [hθ r] at h
    exact h
  have hdis' : ∀ r r', r ≠ r' →
      Disjoint (coreOpenSq (fun r => ((c r).1 + -t.1, (c r).2 + -t.2)) dev r)
        (coreOpenSq (fun r => ((c r).1 + -t.1, (c r).2 + -t.2)) dev r') := by
    intro r r' hrr
    have h := g.disjoint_openSquare (hdis r r' hrr)
    rw [hθ r, hθ r'] at h
    exact h
  refine hcore s (fun r => ((c r).1 + -t.1, (c r).2 + -t.2)) dev ?_ ?_ ?_
  · exact ⟨fun k => hin' _, hin' _, hin' _, hin' _, hin' _⟩
  · exact ⟨fun k => hdis' _ _ (by simp), fun k => hdis' _ _ (by simp),
      fun k => hdis' _ _ (by simp), hdis' _ _ (by simp), hdis' _ _ (by simp)⟩
  · exact (coreHyp_translate c dev (-t.1) (-t.2)).2 hH

/-! ### Part C: patterns (LEAF_SPEC.md Sections 1 to 3) -/

/-- The offset `L` of a reflection, if `b`. -/
def boff : Bool → ℝ → ℝ
  | true, L => L
  | false, _ => 0

/-- The frames of LEAF_SPEC.md Section 2 are right: the corner pose of the image of a square
under the board symmetry `h` is the pattern pose of the square, up to a shift that is the same for
all squares. -/
theorem cornerPose_boardSym (h : BoardSym) (L : ℝ) (c : Role → Pt) (dev : Role → ℝ) (k : Corner)
    (r : Role) :
    cornerPose (fun r => h.pt L (c r)) (fun r => h.esign * dev r) k r =
      (patternPose h c dev k r).shift (k.sx * boff h.fx L) (k.sy * boff h.fy L) := by
  rcases h with ⟨_ | _, _ | _, _ | _⟩ <;> apply FPose.ext' <;>
    simp only [cornerPose, patternPose, leafPose, framePose, FPose.shift, BoardSym.pt, BoardSym.esign,
      swapIf, flipXIf, flipYIf, bsign, boff] <;> ring

/-- The eight statements for the pattern symmetry `h` are the hypotheses of the Core Lemma for
the images of the role squares under `h`, with the deviations multiplied by the sign of `h`. -/
theorem PatternHyp.coreHyp {h : BoardSym} {c : Role → Pt} {dev : Role → ℝ}
    (hp : PatternHyp h c dev) (L : ℝ) :
    CoreHyp (fun r => h.pt L (c r)) (fun r => h.esign * dev r) := by
  obtain ⟨h1, h2, h3, h4⟩ := hp
  refine ⟨?_, ?_, ?_, ?_⟩
  · simpa only [cornerPose_boardSym, westHyp_shift] using h1
  · simpa only [cornerPose_boardSym, eastHyp_shift] using h2
  · simpa only [cornerPose_boardSym, westHyp_shift] using h3
  · simpa only [cornerPose_boardSym, eastHyp_shift] using h4

/-- Two angles that are equal or differ by a quarter turn give the same closed square. -/
theorem unitSquare_congr_quarter (q : Pt) {α β : ℝ}
    (h : α = β ∨ α = β + Real.pi / 2 ∨ α = β - Real.pi / 2) :
    unitSquare q α = unitSquare q β := by
  rcases h with h | h | h
  · rw [h]
  · rw [h, unitSquare_add_pi_div_two]
  · rw [h, unitSquare_sub_pi_div_two]

/-- The image under `h` of the square with deviation `dev` is the square with deviation
`h.esign * dev`: the angle `h.ang (coreAngle dev r)` and the angle `coreAngle (h.esign * dev) r`
are equal or differ by a quarter turn. -/
theorem unitSquare_ang_coreAngle (h : BoardSym) (q : Pt) (dev : Role → ℝ) (r : Role) :
    unitSquare q (h.ang (coreAngle dev r)) =
      unitSquare q (coreAngle (fun r => h.esign * dev r) r) := by
  apply unitSquare_congr_quarter
  rcases h with ⟨_ | _, _ | _, _ | _⟩ <;> cases r <;>
    simp only [BoardSym.ang, BoardSym.esign, swapAngIf, negAngIf, coreAngle, bsign] <;>
    first
      | (left; ring1)
      | (right; left; ring1)
      | (right; right; ring1)

/-- A class closed by lemma trees is closed by the Core Lemma in the sense of `LemmaClosed`. -/
theorem PatternClosed.lemmaClosed {L0 ρ : ℝ} {mk : ι → Pt} {A : Finset ι}
    (hpc : PatternClosed L0 mk ρ A) : LemmaClosed CoreH L0 mk ρ A := by
  obtain ⟨h, r, hr, hrA, hpat⟩ := hpc
  refine ⟨h, r, hr, hrA, fun c θ hF => ?_⟩
  obtain ⟨dev, hsq, hP⟩ := hpat c θ hF
  refine ⟨fun j => h.pt L0 (c (r j)), fun j => coreAngle (fun r => h.esign * dev r) j, ?_,
    ⟨fun r => h.esign * dev r, fun _ => rfl, hP.coreHyp L0⟩⟩
  intro j
  calc unitSquare (h.pt L0 (c (r j))) (coreAngle (fun r => h.esign * dev r) j)
      = unitSquare (h.pt L0 (c (r j))) (h.ang (coreAngle dev j)) :=
        (unitSquare_ang_coreAngle h _ dev j).symm
    _ = (h.motion L0).f '' unitSquare (c (r j)) (coreAngle dev j) :=
        ((h.motion L0).image_unitSquare _ _).symm
    _ = (h.motion L0).f '' unitSquare (c (r j)) (θ (r j)) := by rw [hsq j]
    _ = unitSquare (h.pt L0 (c (r j))) (h.ang (θ (r j))) := (h.motion L0).image_unitSquare _ _

/-- Class theorem (LEAF_SPEC.md Section 1).  Assume the Core Lemma.  If the class with assigned
set `A` is closed by lemma trees on the board `L0`, then every family that satisfies the class
conditions on the board `L0` and lies in an axis-parallel square of side `s` has `U ≤ s`. -/
theorem ClassFamily.side_ge_of_patternClosed (hcore : CoreLemmaStatement) {L0 ρ : ℝ}
    {mk : ι → Pt} {A : Finset ι} (hpc : PatternClosed L0 mk ρ A) {c : ι → Pt} {θ : ι → ℝ}
    (hF : ClassFamily L0 mk ρ A c θ) {s : ℝ} {t : Pt}
    (hcont : ∀ i ∈ A, unitSquare (c i) (θ i) ⊆ boardAt t s) : U ≤ s :=
  hF.side_ge_of_lemmaClosed (forcesSideU_coreH hcore) hpc.lemmaClosed hcont

end Sq26
