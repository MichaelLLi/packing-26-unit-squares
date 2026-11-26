import Sq26Lean.Framework.ClassTheorem
import Sq26Lean.Framework.AngleReduction

/-!
The bridge for the lemma trees (agent L2): the eight statements of a class give `PatternClosed`.

The eight statements (`EightStatements`, file `Sq26Lean/LeafInterface.lean`) are proved by eight
separate trees.  Each tree speaks about the deviations of the squares it uses.  A deviation is
determined by the square: two numbers `d`, `d'` with `|d|, |d'| < π/4` that represent the same
angle modulo a quarter turn are equal (`IsDev.unique`).  Hence the eight statements hold with one
common deviation for every role, which is the predicate `PatternHyp`, and the class is
`PatternClosed` (`EightStatements.patternClosed`).

`TreeStmt.of_pieces` is the cover rule of LEAF_SPEC.md Section 7 for split trees.
-/

noncomputable section

namespace Sq26

open CoreLemma

variable {ι : Type*}

/-- The angle of a role square is the catalogue angle of the role plus the deviation. -/
theorem coreAngle_eq (dev : Role → ℝ) (j : Role) : coreAngle dev j = roleBase j + dev j := by
  cases j <;> simp [coreAngle, roleBase]

/-- The deviation of a square is unique: it is the representative in `(-π/4, π/4)` of the angle
minus the catalogue angle, modulo a quarter turn. -/
theorem IsDev.unique {j : Role} {θ d d' : ℝ} (h : IsDev j θ d) (h' : IsDev j θ d') : d = d' := by
  obtain ⟨hd, n, hn⟩ := h
  obtain ⟨hd', n', hn'⟩ := h'
  have hpi := Real.pi_pos
  rw [abs_lt] at hd hd'
  have key : d - d' = ((n' - n : ℤ) : ℝ) * (Real.pi / 2) := by
    push_cast
    linarith
  have hz : n' - n = 0 := by
    by_contra hne
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · have h0 : n' - n ≤ -1 := by omega
      have h1 : ((n' - n : ℤ) : ℝ) ≤ -1 := by exact_mod_cast h0
      have h2 := mul_le_mul_of_nonneg_right h1 (half_pos hpi).le
      linarith
    · have h0 : 1 ≤ n' - n := by omega
      have h1 : (1 : ℝ) ≤ ((n' - n : ℤ) : ℝ) := by exact_mod_cast h0
      have h2 := mul_le_mul_of_nonneg_right h1 (half_pos hpi).le
      linarith
  rw [hz] at key
  simp only [Int.cast_zero, zero_mul] at key
  linarith

/-- The square with the catalogue angle plus the deviation is the square with the angle `θ`. -/
theorem IsDev.unitSquare_eq {j : Role} {θ d : ℝ} (h : IsDev j θ d) (p : Pt) :
    unitSquare p (roleBase j + d) = unitSquare p θ := by
  obtain ⟨-, n, hn⟩ := h
  ext q
  rw [mem_unitSquare_iff, mem_unitSquare_iff, hn, ownNorm_add_int_mul_pi_div_two]

/-- Cover rule for split trees (LEAF_SPEC.md Section 7): if the statement is proved for the
families that satisfy a restriction `R p`, for each piece `p`, and every family of the class
satisfies the restriction of some piece, the statement is proved for the class. -/
theorem TreeStmt.of_pieces {L0 ρ : ℝ} {mk : ι → Pt} {A : Finset ι} {r : Role → ι}
    {S : (Role → Pt) → (Role → ℝ) → Prop} {P : Type*} (R : P → (ι → Pt) → (ι → ℝ) → Prop)
    (hcover : ∀ c θ, ClassFamily L0 mk ρ A c θ → ∃ p, R p c θ)
    (hpiece : ∀ p c θ, ClassFamily L0 mk ρ A c θ → R p c θ →
      S (fun j => c (r j)) (fun j => θ (r j))) :
    TreeStmt L0 mk ρ A r S := by
  intro c θ hF
  obtain ⟨p, hp⟩ := hcover c θ hF
  exact hpiece p c θ hF hp

/-- The bridge.  The eight statements of a class with the pattern `(h, r)` give
`PatternClosed`. -/
theorem EightStatements.patternClosed {L0 ρ : ℝ} {mk : ι → Pt} {A : Finset ι} {h : BoardSym}
    {r : Role → ι} (hE : EightStatements L0 mk ρ A h r) : PatternClosed L0 mk ρ A := by
  refine ⟨h, r, hE.inj, hE.mem, fun c θ hF => ?_⟩
  -- the eight statements for this family
  obtain ⟨bSW, tSW, zSW, hbSW, htSW, hzSW, h1SW⟩ := hE.sw1 c θ hF
  obtain ⟨bSW', aSW, hbSW', haSW, sSW, s'SW, hsSW, hs'SW, h2SW, hgSW⟩ := hE.sw2 c θ hF
  obtain ⟨bSE, tSE, zSE, hbSE, htSE, hzSE, h1SE⟩ := hE.se1 c θ hF
  obtain ⟨bSE', aSE, cSE, hbSE', haSE, hcSE, sSE, s'SE, hsSE, hs'SE, h2SE, h3SE, hgSE⟩ :=
    hE.se2 c θ hF
  obtain ⟨bNW, tNW, zNW, hbNW, htNW, hzNW, h1NW⟩ := hE.nw1 c θ hF
  obtain ⟨bNW', aNW, hbNW', haNW, sNW, s'NW, hsNW, hs'NW, h2NW, hgNW⟩ := hE.nw2 c θ hF
  obtain ⟨bNE, tNE, zNE, hbNE, htNE, hzNE, h1NE⟩ := hE.ne1 c θ hF
  obtain ⟨bNE', aNE, cNE, hbNE', haNE, hcNE, sNE, s'NE, hsNE, hs'NE, h2NE, h3NE, hgNE⟩ :=
    hE.ne2 c θ hF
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
  -- the deviations used by the trees are these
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
  refine ⟨dev, fun j => ?_, ?_⟩
  · rw [coreAngle_eq]
    exact (hdev j).unitSquare_eq _
  · exact ⟨⟨h1SW, sSW, s'SW, hsSW, hs'SW, h2SW, hgSW⟩,
      ⟨h1SE, sSE, s'SE, hsSE, hs'SE, h2SE, h3SE, hgSE⟩,
      ⟨h1NW, sNW, s'NW, hsNW, hs'NW, h2NW, hgNW⟩,
      ⟨h1NE, sNE, s'NE, hsNE, hs'NE, h2NE, h3NE, hgNE⟩⟩

end Sq26
