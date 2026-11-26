import Sq26Lean.Framework.Classes

/-!
The cover condition for a list of classes on a board with 30 marks (agent L2).

A class is named by its unassigned set, a set of four of the 30 mark indices, written as a
quadruple `(a, b, c, d)` of natural numbers with `a < b < c < d < 30` (`Quad`, `quadValid`,
`quadSet`).  The half turn of the board acts on the indices by `i ↦ 29 - i` (`Fin.revPerm`) on
both production boards; on quadruples it is `quadRev`.

`coverOK cls` is a Boolean: every quadruple `a < b < c < d < 30` or its half-turn image is an
entry of the list `cls`.  It is computed with a bit set.  The rank
`quadRank (a, b, c, d) = C(a,1) + C(b,2) + C(c,3) + C(d,4)` is a bijection from the valid
quadruples onto the numbers below `27405 = C(30,4)` (`quadRank_lt`, `eq_of_quadRank_eq`).  The
list is folded into one natural number that has, for each valid entry `q`, the bit of `q` and the
bit of `quadRev q`; the cover condition holds when this number is `2 ^ 27405 - 1`.  The kernel
evaluates the fold with its built-in arithmetic on natural numbers, so `decide +kernel` proves
`coverOK cls = true` for a concrete list without `native_decide`.

`coverOK_sound` is the soundness theorem: if `coverOK cls = true`, every set of four marks is the
set of an entry of `cls` or the half-turn image of one.  `classes_of_list` puts it in the form of
the hypothesis `hclasses` of the assembly theorems.

`allQuads` is the list of all valid quadruples and `orbitReps` the list of those that are
lexicographically not larger than their half-turn image, one for each orbit of the half turn.
The kernel computations about them are in `Framework/CoverCheck.lean`.
-/

namespace Sq26

/-- A set of four mark indices, written as a quadruple of natural numbers. -/
abbrev Quad := ℕ × ℕ × ℕ × ℕ

/-- The mark index `a mod 30`. -/
def fin30 (a : ℕ) : Fin 30 := ⟨a % 30, Nat.mod_lt _ (by norm_num)⟩

/-- The set of marks named by a quadruple. -/
def quadSet (q : Quad) : Finset (Fin 30) := {fin30 q.1, fin30 q.2.1, fin30 q.2.2.1, fin30 q.2.2.2}

/-- The quadruple is increasing and its entries are mark indices: `a < b < c < d < 30`. -/
def quadValid (q : Quad) : Bool :=
  decide (q.1 < q.2.1) && (decide (q.2.1 < q.2.2.1) &&
    (decide (q.2.2.1 < q.2.2.2) && decide (q.2.2.2 < 30)))

/-- The binomial coefficient `C(b, 2)`. -/
def tri2 (b : ℕ) : ℕ := b * (b - 1) / 2

/-- The binomial coefficient `C(c, 3)`. -/
def tri3 (c : ℕ) : ℕ := c * (c - 1) * (c - 2) / 6

/-- The binomial coefficient `C(d, 4)`. -/
def tri4 (d : ℕ) : ℕ := d * (d - 1) * (d - 2) * (d - 3) / 24

/-- The rank `C(a,1) + C(b,2) + C(c,3) + C(d,4)` of a quadruple. -/
def quadRank (q : Quad) : ℕ := q.1 + tri2 q.2.1 + tri3 q.2.2.1 + tri4 q.2.2.2

/-- The half-turn image of a quadruple, again in increasing order. -/
def quadRev (q : Quad) : Quad := (29 - q.2.2.2, 29 - q.2.2.1, 29 - q.2.1, 29 - q.1)

/-! ### The rank is a bijection onto the numbers below 27405 -/

theorem tri2_succ : ∀ b, b < 30 → tri2 (b + 1) = tri2 b + b := by decide

theorem tri3_succ : ∀ c, c < 30 → tri3 (c + 1) = tri3 c + tri2 c := by decide

theorem tri4_succ : ∀ d, d < 30 → tri4 (d + 1) = tri4 d + tri3 d := by decide

theorem tri4_thirty : tri4 30 = 27405 := by decide

theorem tri2_mono {x y : ℕ} (hxy : x ≤ y) (hy : y ≤ 30) : tri2 x ≤ tri2 y := by
  induction y, hxy using Nat.le_induction with
  | base => exact le_rfl
  | succ y hxy ih =>
    have h1 := tri2_succ y (by omega)
    have h2 := ih (by omega)
    omega

theorem tri3_mono {x y : ℕ} (hxy : x ≤ y) (hy : y ≤ 30) : tri3 x ≤ tri3 y := by
  induction y, hxy using Nat.le_induction with
  | base => exact le_rfl
  | succ y hxy ih =>
    have h1 := tri3_succ y (by omega)
    have h2 := ih (by omega)
    omega

theorem tri4_mono {x y : ℕ} (hxy : x ≤ y) (hy : y ≤ 30) : tri4 x ≤ tri4 y := by
  induction y, hxy using Nat.le_induction with
  | base => exact le_rfl
  | succ y hxy ih =>
    have h1 := tri4_succ y (by omega)
    have h2 := ih (by omega)
    omega

theorem quadValid_iff {a b c d : ℕ} :
    quadValid (a, b, c, d) = true ↔ a < b ∧ b < c ∧ c < d ∧ d < 30 := by
  simp only [quadValid, Bool.and_eq_true, decide_eq_true_eq]

theorem quadRank_mk (a b c d : ℕ) : quadRank (a, b, c, d) = a + tri2 b + tri3 c + tri4 d := rfl

/-- For `a < b < c`: `a + C(b,2) < C(c,2)`. -/
theorem rank2_lt {a b c : ℕ} (hab : a < b) (hbc : b < c) (hc : c ≤ 30) :
    a + tri2 b < tri2 c := by
  have h1 := tri2_succ b (by omega)
  have h2 := tri2_mono (x := b + 1) (y := c) (by omega) hc
  omega

/-- For `a < b < c < d`: `a + C(b,2) + C(c,3) < C(d,3)`. -/
theorem rank3_lt {a b c d : ℕ} (hab : a < b) (hbc : b < c) (hcd : c < d) (hd : d ≤ 30) :
    a + tri2 b + tri3 c < tri3 d := by
  have h0 := rank2_lt hab hbc (by omega)
  have h1 := tri3_succ c (by omega)
  have h2 := tri3_mono (x := c + 1) (y := d) (by omega) hd
  omega

/-- The rank of a valid quadruple is below `C(d + 1, 4)`. -/
theorem rank4_lt {a b c d : ℕ} (hab : a < b) (hbc : b < c) (hcd : c < d) (hd : d < 30) :
    quadRank (a, b, c, d) < tri4 (d + 1) := by
  have h0 := rank3_lt hab hbc hcd (by omega)
  have h1 := tri4_succ d hd
  rw [quadRank_mk]
  omega

/-- The rank of a valid quadruple is below `27405 = C(30, 4)`. -/
theorem quadRank_lt {a b c d : ℕ} (hab : a < b) (hbc : b < c) (hcd : c < d) (hd : d < 30) :
    quadRank (a, b, c, d) < 27405 := by
  have h0 := rank4_lt hab hbc hcd hd
  have h1 := tri4_mono (x := d + 1) (y := 30) (by omega) le_rfl
  rw [tri4_thirty] at h1
  omega

/-- The rank is injective on the valid quadruples. -/
theorem quadRank_injective {a b c d a' b' c' d' : ℕ} (hab : a < b) (hbc : b < c) (hcd : c < d)
    (hd : d < 30) (hab' : a' < b') (hbc' : b' < c') (hcd' : c' < d') (hd' : d' < 30)
    (h : quadRank (a, b, c, d) = quadRank (a', b', c', d')) :
    a = a' ∧ b = b' ∧ c = c' ∧ d = d' := by
  have hr := rank4_lt hab hbc hcd hd
  have hr' := rank4_lt hab' hbc' hcd' hd'
  simp only [quadRank_mk] at h hr hr'
  -- the last entries agree
  have hdd : d = d' := by
    by_contra hne
    rcases Nat.lt_or_gt_of_ne hne with hlt | hgt
    · have h1 := tri4_mono (x := d + 1) (y := d') (by omega) (by omega)
      omega
    · have h1 := tri4_mono (x := d' + 1) (y := d) (by omega) (by omega)
      omega
  subst hdd
  have h3 := rank3_lt hab hbc (d := c + 1) (by omega) (by omega)
  have h3' := rank3_lt hab' hbc' (d := c' + 1) (by omega) (by omega)
  have hcc : c = c' := by
    by_contra hne
    rcases Nat.lt_or_gt_of_ne hne with hlt | hgt
    · have h1 := tri3_mono (x := c + 1) (y := c') (by omega) (by omega)
      omega
    · have h1 := tri3_mono (x := c' + 1) (y := c) (by omega) (by omega)
      omega
  subst hcc
  have h2 := rank2_lt hab (c := b + 1) (by omega) (by omega)
  have h2' := rank2_lt hab' (c := b' + 1) (by omega) (by omega)
  have hbb : b = b' := by
    by_contra hne
    rcases Nat.lt_or_gt_of_ne hne with hlt | hgt
    · have h1 := tri2_mono (x := b + 1) (y := b') (by omega) (by omega)
      omega
    · have h1 := tri2_mono (x := b' + 1) (y := b) (by omega) (by omega)
      omega
  subst hbb
  exact ⟨by omega, rfl, rfl, rfl⟩

theorem eq_of_quadRank_eq {q : Quad} {a b c d : ℕ} (hv : quadValid q = true) (hab : a < b)
    (hbc : b < c) (hcd : c < d) (hd : d < 30) (h : quadRank q = quadRank (a, b, c, d)) :
    q = (a, b, c, d) := by
  obtain ⟨q1, q2, q3, q4⟩ := q
  obtain ⟨h1, h2, h3, h4⟩ := quadValid_iff.1 hv
  obtain ⟨e1, e2, e3, e4⟩ := quadRank_injective h1 h2 h3 h4 hab hbc hcd hd h
  rw [e1, e2, e3, e4]

/-! ### Evaluation by the kernel

The kernel evaluates a term lazily.  A fold over a long list with an accumulator would build a
nested term as deep as the list is long before computing anything.  The functions below inspect
the accumulator at every step, so that the kernel computes with numerals. -/

/-- A left fold with values in the natural numbers that inspects the accumulator at every step.
It equals `List.foldl` (`foldStrict_eq`). -/
def foldStrict {α : Type} (f : ℕ → α → ℕ) : ℕ → List α → ℕ
  | B, [] => B
  | B, q :: l =>
    match f B q with
    | 0 => foldStrict f 0 l
    | n + 1 => foldStrict f (n + 1) l

theorem foldStrict_eq {α : Type} (f : ℕ → α → ℕ) (B : ℕ) (l : List α) :
    foldStrict f B l = l.foldl f B := by
  induction l generalizing B with
  | nil => rfl
  | cons q l ih =>
    rw [List.foldl_cons, ← ih]
    change (match f B q with
      | 0 => foldStrict f 0 l
      | n + 1 => foldStrict f (n + 1) l) = foldStrict f (f B q) l
    cases f B q <;> rfl

/-- The length of a list plus `n`, computed with an accumulator that is inspected at every
step. -/
def lenStrict {α : Type} : ℕ → List α → ℕ
  | n, [] => n
  | n, _ :: l =>
    match n + 1 with
    | 0 => lenStrict 0 l
    | m + 1 => lenStrict (m + 1) l

theorem lenStrict_eq {α : Type} (n : ℕ) (l : List α) : lenStrict n l = n + l.length := by
  induction l generalizing n with
  | nil => rfl
  | cons q l ih =>
    change lenStrict (n + 1) l = n + (l.length + 1)
    rw [ih]
    omega

/-! ### The bit set of a list and the cover condition -/

/-- One step of the fold that builds the bit set of a list: a valid entry `q` contributes the bit
of `q` and the bit of its half-turn image. -/
def quadBitStep (B : ℕ) (q : Quad) : ℕ :=
  if quadValid q then (B ||| (1 <<< quadRank q)) ||| (1 <<< quadRank (quadRev q)) else B

/-- The bit set of a list of quadruples. -/
def quadBits (cls : List Quad) : ℕ := cls.foldl quadBitStep 0

/-- The cover condition for a list of classes: every set of four marks, or its half-turn image,
is an entry of the list.  In terms of the bit set: all 27,405 bits are set. -/
def coverOK (cls : List Quad) : Bool := Nat.beq (foldStrict quadBitStep 0 cls) (2 ^ 27405 - 1)

theorem quadBits_eq_of_coverOK {cls : List Quad} (h : coverOK cls = true) :
    quadBits cls = 2 ^ 27405 - 1 := by
  rw [quadBits, ← foldStrict_eq]
  exact Nat.eq_of_beq_eq_true h

/-! ### Soundness -/

theorem testBit_foldl_quadBitStep (cls : List Quad) (B k : ℕ)
    (h : (cls.foldl quadBitStep B).testBit k = true) :
    B.testBit k = true ∨
      ∃ q ∈ cls, quadValid q = true ∧ (quadRank q = k ∨ quadRank (quadRev q) = k) := by
  induction cls generalizing B with
  | nil => exact Or.inl h
  | cons q l ih =>
    rw [List.foldl_cons] at h
    rcases ih _ h with h1 | ⟨q', hq', hv, hc⟩
    · by_cases hv : quadValid q = true
      · rw [quadBitStep, if_pos hv, Nat.testBit_or, Bool.or_eq_true, Nat.testBit_or,
          Bool.or_eq_true] at h1
        rcases h1 with (h1 | h1) | h1
        · exact Or.inl h1
        · refine Or.inr ⟨q, List.mem_cons_self, hv, Or.inl ?_⟩
          rw [Nat.one_shiftLeft, Nat.testBit_two_pow] at h1
          exact of_decide_eq_true h1
        · refine Or.inr ⟨q, List.mem_cons_self, hv, Or.inr ?_⟩
          rw [Nat.one_shiftLeft, Nat.testBit_two_pow] at h1
          exact of_decide_eq_true h1
      · rw [quadBitStep, if_neg hv] at h1
        exact Or.inl h1
    · exact Or.inr ⟨q', List.mem_cons_of_mem _ hq', hv, hc⟩

/-- A bit of the bit set of a list comes from a valid entry of the list or from the half-turn
image of one. -/
theorem exists_of_testBit_quadBits {cls : List Quad} {k : ℕ}
    (h : (quadBits cls).testBit k = true) :
    ∃ q ∈ cls, quadValid q = true ∧ (quadRank q = k ∨ quadRank (quadRev q) = k) := by
  rcases testBit_foldl_quadBitStep cls 0 k h with h0 | h1
  · simp at h0
  · exact h1

theorem fin30_val (a : Fin 30) : fin30 a.val = a := by
  apply Fin.ext
  simp only [fin30]
  exact Nat.mod_eq_of_lt a.isLt

theorem fin30_rev (a : Fin 30) : fin30 (29 - a.val) = Fin.rev a := by
  apply Fin.ext
  simp only [fin30, Fin.val_rev]
  have := a.isLt
  omega

/-- A set of four mark indices is `{a, b, c, d}` with `a < b < c < d`. -/
theorem exists_quad_of_card_eq_four (Un : Finset (Fin 30)) (hUn : Un.card = 4) :
    ∃ a b c d : Fin 30, a < b ∧ b < c ∧ c < d ∧ Un = {a, b, c, d} := by
  let f := Un.orderEmbOfFin hUn
  refine ⟨f 0, f 1, f 2, f 3, f.strictMono (by decide), f.strictMono (by decide),
    f.strictMono (by decide), ?_⟩
  ext x
  have hr : x ∈ Un ↔ x ∈ Set.range f := by
    rw [Finset.range_orderEmbOfFin]
    exact Iff.rfl
  rw [hr]
  simp only [Set.mem_range, Finset.mem_insert, Finset.mem_singleton]
  constructor
  · rintro ⟨i, rfl⟩
    fin_cases i
    · exact Or.inl rfl
    · exact Or.inr (Or.inl rfl)
    · exact Or.inr (Or.inr (Or.inl rfl))
    · exact Or.inr (Or.inr (Or.inr rfl))
  · rintro (h | h | h | h)
    · exact ⟨0, h.symm⟩
    · exact ⟨1, h.symm⟩
    · exact ⟨2, h.symm⟩
    · exact ⟨3, h.symm⟩

/-- The half-turn image of the set `{a, b, c, d}`. -/
theorem map_rev_quad (a b c d : Fin 30) :
    ({a, b, c, d} : Finset (Fin 30)).map Fin.revPerm.toEmbedding =
      {Fin.rev d, Fin.rev c, Fin.rev b, Fin.rev a} := by
  ext x
  simp only [Finset.mem_insert, Finset.mem_singleton, Finset.mem_map_equiv, Fin.revPerm_symm,
    Fin.revPerm_apply]
  constructor
  · rintro (h | h | h | h)
    · exact Or.inr (Or.inr (Or.inr (Fin.rev_eq_iff.1 h)))
    · exact Or.inr (Or.inr (Or.inl (Fin.rev_eq_iff.1 h)))
    · exact Or.inr (Or.inl (Fin.rev_eq_iff.1 h))
    · exact Or.inl (Fin.rev_eq_iff.1 h)
  · rintro (h | h | h | h)
    · exact Or.inr (Or.inr (Or.inr (Fin.rev_eq_iff.2 h)))
    · exact Or.inr (Or.inr (Or.inl (Fin.rev_eq_iff.2 h)))
    · exact Or.inr (Or.inl (Fin.rev_eq_iff.2 h))
    · exact Or.inl (Fin.rev_eq_iff.2 h)

/-- Soundness of the cover check.  If `coverOK cls = true`, every set of four marks is the set of
an entry of the list, or its half-turn image is. -/
theorem coverOK_sound {cls : List Quad} (h : coverOK cls = true) (Un : Finset (Fin 30))
    (hUn : Un.card = 4) :
    ∃ q ∈ cls, quadSet q = Un ∨ quadSet q = Un.map Fin.revPerm.toEmbedding := by
  have hB := quadBits_eq_of_coverOK h
  obtain ⟨a, b, c, d, hab, hbc, hcd, rfl⟩ := exists_quad_of_card_eq_four Un hUn
  have ha := a.isLt
  have hb := b.isLt
  have hc := c.isLt
  have hd := d.isLt
  have hab' : a.val < b.val := hab
  have hbc' : b.val < c.val := hbc
  have hcd' : c.val < d.val := hcd
  have hlt := quadRank_lt hab' hbc' hcd' hd
  have hbit : (quadBits cls).testBit (quadRank (a.val, b.val, c.val, d.val)) = true := by
    rw [hB, Nat.testBit_two_pow_sub_one]
    exact decide_eq_true hlt
  obtain ⟨q, hq, hv, hrank | hrank⟩ := exists_of_testBit_quadBits hbit
  · have hqe := eq_of_quadRank_eq hv hab' hbc' hcd' hd hrank
    refine ⟨q, hq, Or.inl ?_⟩
    rw [hqe]
    simp only [quadSet, fin30_val]
  · obtain ⟨q1, q2, q3, q4⟩ := q
    obtain ⟨h1, h2, h3, h4⟩ := quadValid_iff.1 hv
    have hv' : quadValid (quadRev (q1, q2, q3, q4)) = true := by
      simp only [quadRev]
      exact quadValid_iff.2 ⟨by omega, by omega, by omega, by omega⟩
    have hqe := eq_of_quadRank_eq hv' hab' hbc' hcd' hd hrank
    simp only [quadRev, Prod.mk.injEq] at hqe
    obtain ⟨e1, e2, e3, e4⟩ := hqe
    have f1 : q1 = 29 - d.val := by omega
    have f2 : q2 = 29 - c.val := by omega
    have f3 : q3 = 29 - b.val := by omega
    have f4 : q4 = 29 - a.val := by omega
    refine ⟨_, hq, Or.inr ?_⟩
    rw [map_rev_quad, f1, f2, f3, f4]
    simp only [quadSet, fin30_rev]

/-- From a list of classes to the hypothesis `hclasses` of the assembly theorems.  If the list
satisfies the cover condition, the half turn is a symmetry of the marked board, and `P` holds for
the assigned set of every entry, then every set `Un` of `30 - 26` marks is, after a symmetry of
the marked board, the unassigned set of a class with `P`. -/
theorem classes_of_list {P : Finset (Fin 30) → Prop} {L : ℝ} {mk : Fin 30 → Pt}
    (hsym : IsMarkSym L mk Fin.revPerm) {cls : List Quad} (hcover : coverOK cls = true)
    (hP : ∀ q ∈ cls, P (quadSet q)ᶜ) :
    ∀ Un : Finset (Fin 30), Un.card = Fintype.card (Fin 30) - 26 →
      ∃ σ : Equiv.Perm (Fin 30), IsMarkSym L mk σ ∧ P (Un.map σ.toEmbedding)ᶜ := by
  intro Un hUn
  have hUn4 : Un.card = 4 := by simpa using hUn
  obtain ⟨q, hq, h | h⟩ := coverOK_sound hcover Un hUn4
  · refine ⟨Equiv.refl _, isMarkSym_refl L mk, ?_⟩
    have hmap : Un.map (Equiv.refl (Fin 30)).toEmbedding = Un := by
      ext x
      simp
    rw [hmap, ← h]
    exact hP q hq
  · refine ⟨Fin.revPerm, hsym, ?_⟩
    rw [← h]
    exact hP q hq

/-! ### The orbits of the half turn on the sets of four marks -/

/-- All quadruples `a < b < c < d < 30`, in lexicographic order. -/
def allQuads : List Quad :=
  (List.range 30).flatMap fun a => (List.range 30).flatMap fun b =>
    if a < b then (List.range 30).flatMap fun c =>
      if b < c then (List.range 30).filterMap fun d => if c < d then some (a, b, c, d) else none
      else []
    else []

/-- The key of the lexicographic order of quadruples. -/
def quadLex (q : Quad) : ℕ := ((q.1 * 30 + q.2.1) * 30 + q.2.2.1) * 30 + q.2.2.2

/-- One representative of each orbit of the half turn: the quadruples that are lexicographically
not larger than their half-turn image. -/
def orbitReps : List Quad := allQuads.filter fun q => decide (quadLex q ≤ quadLex (quadRev q))

end Sq26
