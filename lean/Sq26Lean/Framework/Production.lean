import Sq26Lean.Framework.Assembly
import Sq26Lean.Framework.LeafBridge
import Sq26Lean.Framework.Boards
import Sq26Lean.Framework.Attainment
import Sq26Lean.Framework.Rotated
import Sq26Lean.Known.Packs26

/-!
The two production theorems (agent L2).

The hypotheses are reduced to a cover condition and to facts about the classes of an explicit
finite list.  Everything else is proved: the Core Lemma and the core property of the two boards
(agent L1), the known packing (agent L4), and the framework.

* `not_packs_26_560_of_list`: the board of side `28/5` with the row set.  Hypotheses: a list
  `cls` of classes with `coverOK cls = true` (decided by the kernel, `decide +kernel`), and
  `ClassExcluded` for every class of the list (agent L3).  Conclusion: `¬ Packs 26 (28/5)`; with
  the attainment of the minimum, `28/5 < sInf {L | Packs 26 L}` (`lt_sInf_packs_26_560_of_list`).
* `packs_26_iff_of_list`: the board of side `L0 = 28107/5000` with the master set.  Hypotheses:
  two lists `ex` and `pc` with `coverOK (ex ++ pc) = true`, `ClassExcluded` for every class of
  `ex` (agent L3) and `PatternClosed` for every class of `pc`.  Conclusion: `Packs 26 L ↔ U ≤ L`
  for all `L`.
* `packs_26_iff_of_list_eight`: the same with the eight statements of the lemma trees
  (`EightStatements` of `Sq26Lean/LeafInterface.lean`; agents L3 and L5) for every class of `pc`,
  in place of `PatternClosed`.  `sInf_packs_26_of_list_eight` is the form `s(26) = U`.

A class is an entry `(a, b, c, d)` of a list, `a < b < c < d < 30` being the indices of its four
unassigned marks; its assigned set is `(quadSet (a, b, c, d))ᶜ`.

The variant `not_packs_26_560_of_orbitReps` of `Framework/Main.lean` takes the list of the 13,755
orbit representatives, for which the cover condition is proved once (`coverOK_orbitReps`).
-/

noncomputable section

namespace Sq26

open CoreLemma

/-! ### The board of side 28/5 -/

/-- Lower bound 5.6 from a list of excluded classes on the board of side `28/5`. -/
theorem not_packs_26_560_of_list (cls : List Quad) (hcover : coverOK cls = true)
    (hex : ∀ q ∈ cls, ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ) :
    ¬ Packs 26 (28 / 5) :=
  not_packs_26_of_computed_facts rho_lt_half cp_rows_560
    (classes_of_list (P := fun A => ClassExcluded (28 / 5) rowMarks (99999 / 200000) A)
      rowMarks_isMarkSym hcover hex)

/-- The strict bound `s(26) > 28/5`, by the attainment of the minimum. -/
theorem lt_sInf_packs_26_560_of_list (cls : List Quad) (hcover : coverOK cls = true)
    (hex : ∀ q ∈ cls, ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ) :
    28 / 5 < sInf {L : ℝ | Packs 26 L} :=
  lt_sInf_of_not_packs ⟨U, packs_26_U⟩ (not_packs_26_560_of_list cls hcover hex)

/-! ### The board of side 28107/5000 -/

/-- The Core Lemma of agent L1 in the form used by the assembly. -/
theorem coreLemmaStatement : CoreLemmaStatement :=
  fun L c dev hW hD hH => core_lemma L c dev hW hD hH

/-- Determination of `s(26)` from two lists of classes on the board of side `28107/5000`: the
classes of `ex` are excluded and the classes of `pc` are closed by lemma trees, in the form
`PatternClosed`. -/
theorem packs_26_iff_of_list (ex pc : List Quad) (hcover : coverOK (ex ++ pc) = true)
    (hex : ∀ q ∈ ex, ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ)
    (hpc : ∀ q ∈ pc, PatternClosed (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L := by
  refine packs_26_iff_of_computed_facts coreLemmaStatement packs_26_U rho_lt_half
    U_le_28107_div_5000 cp_master_L0 ?_
  refine classes_of_list (P := fun A => ClassExcluded (28107 / 5000) masterMarks
    (99999 / 200000) A ∨ PatternClosed (28107 / 5000) masterMarks (99999 / 200000) A)
    masterMarks_isMarkSym hcover ?_
  intro q hq
  rcases List.mem_append.1 hq with h | h
  · exact Or.inl (hex q h)
  · exact Or.inr (hpc q h)

/-- Determination of `s(26)` from two lists of classes on the board of side `28107/5000`: the
classes of `ex` are excluded and every class of `pc` has a pattern for which the eight statements
of the lemma trees hold. -/
theorem packs_26_iff_of_list_eight (ex pc : List Quad)
    (hcover : coverOK (ex ++ pc) = true)
    (hex : ∀ q ∈ ex, ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ)
    (hpc : ∀ q ∈ pc, ∃ (h : BoardSym) (r : Role → Fin 30),
      EightStatements (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ h r) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L :=
  packs_26_iff_of_list ex pc hcover hex (fun q hq => by
    obtain ⟨h, r, hE⟩ := hpc q hq
    exact hE.patternClosed)

/-- The same in the form `s(26) = U`. -/
theorem sInf_packs_26_of_list_eight (ex pc : List Quad)
    (hcover : coverOK (ex ++ pc) = true)
    (hex : ∀ q ∈ ex, ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ)
    (hpc : ∀ q ∈ pc, ∃ (h : BoardSym) (r : Role → Fin 30),
      EightStatements (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ h r) :
    sInf {L : ℝ | Packs 26 L} = U :=
  sInf_packs_26_of_iff (packs_26_iff_of_list_eight ex pc hcover hex hpc)

end Sq26
