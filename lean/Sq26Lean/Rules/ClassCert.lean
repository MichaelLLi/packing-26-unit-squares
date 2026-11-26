import Sq26Lean.Checker.Defs
import Sq26Lean.Framework.Cover
import Sq26Lean.CP.Marks
import SqCheck.Boards

/-!
From an accepted certificate to the hypothesis of the production theorems (agent L3).

Agent L2's theorems `not_packs_26_560` and `packs_26_iff` need
`ClassExcluded L marks ρ (quadSet q)ᶜ` for every class `q` of a list, with `marks = rowMarks`
or `masterMarks`.  Agent L1's theorem `Sq26.checkCert_sound` (`Sq26Lean/Checker/Main.lean`) gives
`ClassExcluded cert.L.toR mk cert.rho.toR A` for an accepted certificate `cert`, for any marks
`mk` that agree with the header of `cert` and any `A` that contains its ASSIGNED list.

This file joins the two.  The test `SqCheck.headerOK b q cert` (file `SqCheck/Boards.lean`,
Lean core only, evaluated by the compiled checker) says that the board side, the core half-side
and the marks of the header of `cert` are those of the board `b`, and that no mark of the ASSIGNED
list is one of the four unassigned marks of the class `q`.  Then

* `classExcluded_of_headerOK`: `checkCert cert = .ok used` and `headerOK b q cert = true` give
  `ClassExcluded b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ`;
* `classExcluded_of_classOK`: the same from the single Boolean `classOK b q cert = true`
  (header test and cached checker);
* `rows560_class`, `master_class`, `rows565_class`: the three boards, with the marks and
  numbers in the form of the production theorems.

Until L1's theorems land they enter as the hypotheses `CheckCertSound` and
`CheckCertFastSound`, which are the statements of `Sq26.checkCert_sound` and
`Sq26.checkCertFast_sound` for the index type `Fin 30`.

The USED list of the checker is not needed: the checker adds a mark to USED only if it is in the
ASSIGNED list, and `headerOK` keeps the whole ASSIGNED list outside the class.  The equalities
TILES = ASSIGNED = complement of the class are not needed either (`SqCheck.headerStrict` tests
them for the production run).
-/

namespace Sq26

open SqCheck

/-! ### The theorems of agent L1, as hypotheses -/

/-- The statement of `Sq26.checkCert_sound` (agent L1) for the index type `Fin 30`. -/
def CheckCertSound : Prop :=
  ∀ (cert : SqCheck.Cert) (used : List ℕ), SqCheck.checkCert cert = .ok used →
    ∀ (mk : Fin 30 → Pt) (A : Finset (Fin 30)) (g : ℕ → Fin 30),
      (∀ (k : ℕ) (hk : k < cert.marks.length),
        mk (g k) = ((cert.marks[k]).1.toR, (cert.marks[k]).2.toR)) →
      (∀ k, k < cert.marks.length → (k : ℤ) ∈ cert.assigned → g k ∈ A) →
      ClassExcluded cert.L.toR mk cert.rho.toR A

/-- The statement of `Sq26.checkCertFast_sound` (agent L1) for the index type `Fin 30`. -/
def CheckCertFastSound : Prop :=
  ∀ (cert : SqCheck.Cert) (used : List ℕ), SqCheck.checkCertFast cert = .ok used →
    ∀ (mk : Fin 30 → Pt) (A : Finset (Fin 30)) (g : ℕ → Fin 30),
      (∀ (k : ℕ) (hk : k < cert.marks.length),
        mk (g k) = ((cert.marks[k]).1.toR, (cert.marks[k]).2.toR)) →
      (∀ k, k < cert.marks.length → (k : ℤ) ∈ cert.assigned → g k ∈ A) →
      ClassExcluded cert.L.toR mk cert.rho.toR A

/-! ### The marks of a board as points -/

/-- The marks of a board as points of the plane, indexed by `Fin 30`. -/
noncomputable def boardMarks (b : SqCheck.Board) : Fin 30 → Pt :=
  fun i => ((b.marks.getD i.val default).1.toR, (b.marks.getD i.val default).2.toR)

/-- `fracSame` certifies that two fractions denote the same real number. -/
theorem fracSame_toR {a b : Frac} (h : fracSame a b = true) : a.toR = b.toR := by
  simp only [fracSame, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨ha, hb, he⟩ := h
  have ha' : (a.d : ℝ) ≠ 0 := by exact_mod_cast ha.ne'
  have hb' : (b.d : ℝ) ≠ 0 := by exact_mod_cast hb.ne'
  unfold Frac.toR
  rw [div_eq_div_iff ha' hb']
  exact_mod_cast he

/-- `marksSame` certifies equal lengths and equal points, entry by entry. -/
theorem marksSame_get : ∀ (ms rs : List (Frac × Frac)), marksSame ms rs = true →
    ms.length = rs.length ∧ ∀ (k : ℕ) (hk : k < ms.length),
      ((ms[k]).1.toR, (ms[k]).2.toR) = ((rs.getD k default).1.toR, (rs.getD k default).2.toR)
  | [], [], _ => ⟨rfl, fun k hk => absurd hk (Nat.not_lt_zero k)⟩
  | m :: ms, r :: rs, h => by
    simp only [marksSame, Bool.and_eq_true] at h
    obtain ⟨h1, h2, h3⟩ := h
    obtain ⟨hl, hg⟩ := marksSame_get ms rs h3
    refine ⟨by simp [hl], ?_⟩
    intro k hk
    cases k with
    | zero => simp [fracSame_toR h1, fracSame_toR h2]
    | succ k =>
      have hk' : k < ms.length := by simpa using hk
      simpa using hg k hk'
  | [], _ :: _, h => by simp [marksSame] at h
  | _ :: _, [], h => by simp [marksSame] at h

/-- A mark index that passes `notInClass q` lies in the complement of the class. -/
theorem notInClass_mem {q : Quad} {k : ℕ} (hk : k < 30) (h : notInClass q (k : ℤ) = true) :
    fin30 k ∈ (quadSet q)ᶜ := by
  simp only [notInClass, Bool.and_eq_true, bne_iff_ne, ne_eq] at h
  obtain ⟨h1, h2, h3, h4⟩ := h
  have e : ∀ a : ℕ, ¬ (k : ℤ) = ((a % 30 : ℕ) : ℤ) → fin30 k ≠ fin30 a := by
    intro a ha hc
    apply ha
    have hv := congrArg Fin.val hc
    simp only [fin30] at hv
    rw [Nat.mod_eq_of_lt hk] at hv
    exact_mod_cast hv
  simp only [quadSet, Finset.mem_compl, Finset.mem_insert, Finset.mem_singleton, not_or]
  exact ⟨e _ h1, e _ h2, e _ h3, e _ h4⟩

/-! ### From an accepted certificate to `ClassExcluded` -/

/-- The two hypotheses of L1's theorem that concern the header, from `headerOK`. -/
theorem header_hyps {b : Board} (hb : b.marks.length = 30) {q : Quad} {cert : Cert}
    (hh : headerOK b q cert = true) :
    cert.L.toR = b.L.toR ∧ cert.rho.toR = b.rho.toR ∧
    (∀ (k : ℕ) (hk : k < cert.marks.length),
      boardMarks b (fin30 k) = ((cert.marks[k]).1.toR, (cert.marks[k]).2.toR)) ∧
    (∀ k, k < cert.marks.length → (k : ℤ) ∈ cert.assigned → fin30 k ∈ (quadSet q)ᶜ) := by
  simp only [headerOK, Bool.and_eq_true] at hh
  obtain ⟨hL, hρ, hm, ha⟩ := hh
  obtain ⟨hlen, hget⟩ := marksSame_get _ _ hm
  have h30 : cert.marks.length = 30 := hlen.trans hb
  refine ⟨fracSame_toR hL, fracSame_toR hρ, ?_, ?_⟩
  · intro k hk
    have hk30 : k < 30 := h30 ▸ hk
    rw [hget k hk]
    simp only [boardMarks, fin30, Nat.mod_eq_of_lt hk30]
  · intro k hk hmem
    have hk30 : k < 30 := h30 ▸ hk
    exact notInClass_mem hk30 (List.all_eq_true.mp ha _ hmem)

/-- **Reference checker.**  An accepted certificate whose header is the board `b` and whose
ASSIGNED list avoids the class `q` excludes the class. -/
theorem classExcluded_of_headerOK (hs : CheckCertSound) {b : Board} (hb : b.marks.length = 30)
    {q : Quad} {cert : Cert} {used : List ℕ} (hok : SqCheck.checkCert cert = .ok used)
    (hh : headerOK b q cert = true) :
    ClassExcluded b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ := by
  obtain ⟨hL, hρ, hmk, hA⟩ := header_hyps hb hh
  have h := hs cert used hok (boardMarks b) (quadSet q)ᶜ fin30 hmk hA
  rwa [hL, hρ] at h

/-- **Cached checker.**  The same for `checkCertFast`. -/
theorem classExcluded_of_headerOK_fast (hs : CheckCertFastSound) {b : Board}
    (hb : b.marks.length = 30) {q : Quad} {cert : Cert} {used : List ℕ}
    (hok : SqCheck.checkCertFast cert = .ok used) (hh : headerOK b q cert = true) :
    ClassExcluded b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ := by
  obtain ⟨hL, hρ, hmk, hA⟩ := header_hyps hb hh
  have h := hs cert used hok (boardMarks b) (quadSet q)ᶜ fin30 hmk hA
  rwa [hL, hρ] at h

/-- The single Boolean that the production run evaluates: header test and cached checker. -/
theorem classExcluded_of_classOK (hs : CheckCertFastSound) {b : Board}
    (hb : b.marks.length = 30) {q : Quad} {cert : Cert} (h : classOK b q cert = true) :
    ClassExcluded b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ := by
  simp only [classOK, Bool.and_eq_true] at h
  obtain ⟨hh, hc⟩ := h
  cases hcc : SqCheck.checkCertFast cert with
  | error e => rw [hcc] at hc; cases hc
  | ok used => exact classExcluded_of_headerOK_fast hs hb hcc hh

/-- The same with the reference checker. -/
theorem classExcluded_of_classOKRef (hs : CheckCertSound) {b : Board}
    (hb : b.marks.length = 30) {q : Quad} {cert : Cert} (h : classOKRef b q cert = true) :
    ClassExcluded b.L.toR (boardMarks b) b.rho.toR (quadSet q)ᶜ := by
  simp only [classOKRef, Bool.and_eq_true] at h
  obtain ⟨hh, hc⟩ := h
  cases hcc : SqCheck.checkCert cert with
  | error e => rw [hcc] at hc; cases hc
  | ok used => exact classExcluded_of_headerOK hs hb hcc hh

/-! ### The boards -/

/-- If the fractions of a board denote the rational numbers of a list, the marks of the board
are the marks `marksOfList 30` of that list. -/
theorem boardMarks_eq {b : Board} {l : List (ℚ × ℚ)} (hb : b.marks.length = 30)
    (h : b.marks.map (fun m => (m.1.toR, m.2.toR)) = l.map (fun r => ((r.1 : ℝ), (r.2 : ℝ)))) :
    boardMarks b = marksOfList 30 l := by
  funext i
  have hl : l.length = 30 := by
    have := congrArg List.length h
    simp only [List.length_map] at this
    omega
  have h1 : i.val < b.marks.length := by rw [hb]; exact i.isLt
  have h2 : i.val < l.length := by rw [hl]; exact i.isLt
  have h3 := congrArg (fun L => L[i.val]?) h
  simp only [List.getElem?_map, List.getElem?_eq_getElem h1, List.getElem?_eq_getElem h2,
    Option.map_some, Option.some.injEq] at h3
  simp only [boardMarks, marksOfList, List.getD_eq_getElem _ _ h1, List.getD_eq_getElem _ _ h2]
  exact h3

theorem rowBoard560_marks : boardMarks rowBoard560 = rowMarks := by
  apply boardMarks_eq (by rfl)
  simp only [rowBoard560, rowMarksL, List.map_cons, List.map_nil, Frac.toR]
  norm_num

theorem masterBoard_marks : boardMarks masterBoard = masterMarks := by
  apply boardMarks_eq (by rfl)
  simp only [masterBoard, masterMarksL, List.map_cons, List.map_nil, Frac.toR]
  norm_num

theorem rowBoard560_L : rowBoard560.L.toR = 28 / 5 := by
  simp only [rowBoard560, Frac.toR]; norm_num

theorem masterBoard_L : masterBoard.L.toR = 28107 / 5000 := by
  simp only [masterBoard, Frac.toR]; norm_num

theorem board565_L : board565.L.toR = 1113 / 200 := by
  simp only [board565, Frac.toR]; norm_num

theorem rowBoard560_rho : rowBoard560.rho.toR = 99999 / 200000 := by
  simp only [rowBoard560, Frac.toR]; norm_num

theorem masterBoard_rho : masterBoard.rho.toR = 99999 / 200000 := by
  simp only [masterBoard, Frac.toR]; norm_num

theorem board565_rho : board565.rho.toR = 99999 / 200000 := by
  simp only [board565, Frac.toR]; norm_num

/-- **Board 28/5.**  One accepted certificate with the header of the row set gives the
hypothesis `hex` of `not_packs_26_560` for its class. -/
theorem rows560_class (hs : CheckCertFastSound) {q : Quad} {cert : Cert}
    (h : classOK rowBoard560 q cert = true) :
    ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ := by
  have := classExcluded_of_classOK hs (by rfl) h
  rwa [rowBoard560_L, rowBoard560_rho, rowBoard560_marks] at this

/-- **Board 28107/5000.**  One accepted certificate with the header of the master row set gives
the hypothesis `hex` of `packs_26_iff` for its class. -/
theorem master_class (hs : CheckCertFastSound) {q : Quad} {cert : Cert}
    (h : classOK masterBoard q cert = true) :
    ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ := by
  have := classExcluded_of_classOK hs (by rfl) h
  rwa [masterBoard_L, masterBoard_rho, masterBoard_marks] at this

/-- **Board 1113/200** (the board of the sample certificates). -/
theorem rows565_class (hs : CheckCertFastSound) {q : Quad} {cert : Cert}
    (h : classOK board565 q cert = true) :
    ClassExcluded (1113 / 200) (boardMarks board565) (99999 / 200000) (quadSet q)ᶜ := by
  have := classExcluded_of_classOK hs (by rfl) h
  rwa [board565_L, board565_rho] at this

/-- The same three statements for the reference checker. -/
theorem rows560_class_ref (hs : CheckCertSound) {q : Quad} {cert : Cert}
    (h : classOKRef rowBoard560 q cert = true) :
    ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ := by
  have := classExcluded_of_classOKRef hs (by rfl) h
  rwa [rowBoard560_L, rowBoard560_rho, rowBoard560_marks] at this

theorem master_class_ref (hs : CheckCertSound) {q : Quad} {cert : Cert}
    (h : classOKRef masterBoard q cert = true) :
    ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ := by
  have := classExcluded_of_classOKRef hs (by rfl) h
  rwa [masterBoard_L, masterBoard_rho, masterBoard_marks] at this

/-! ### A production run as one hypothesis -/

/-- The outcome of a run of the compiled checker on the certificates of the classes `cls` of the
board `b`: for every class there is a certificate on which `classOK` is `true`.  A run of the
binary on the certificate files is the evidence for this statement; it is not checked by the
kernel. -/
def ExternalRun (b : Board) (cls : List Quad) : Prop :=
  ∀ q ∈ cls, ∃ cert : Cert, classOK b q cert = true

/-- Board 28/5: a run gives the hypothesis `hex` of `not_packs_26_560`. -/
theorem rows560_classes (hs : CheckCertFastSound) {cls : List Quad}
    (hrun : ExternalRun rowBoard560 cls) :
    ∀ q ∈ cls, ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ := by
  intro q hq
  obtain ⟨cert, h⟩ := hrun q hq
  exact rows560_class hs h

/-- Board 28107/5000: a run gives the hypothesis `hex` of `packs_26_iff`. -/
theorem master_classes (hs : CheckCertFastSound) {cls : List Quad}
    (hrun : ExternalRun masterBoard cls) :
    ∀ q ∈ cls, ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ := by
  intro q hq
  obtain ⟨cert, h⟩ := hrun q hq
  exact master_class hs h

end Sq26
