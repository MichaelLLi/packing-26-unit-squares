# Status of the proof framework in Lean (agent L2)

Written on 26 November 2026 at 11:30 (PC clock). Project copy: `<local path>`, Lean 4.36 with Mathlib. Copies of my files are in `<local path>` (`Framework.lean`, `LeafInterface.lean`, `Framework\`). The full `lake build` of the copy completed at 11:27.

## Question and answer

The question is to which facts the hypotheses of the final Lean theorems are reduced, and whether everything else is proved in Lean.

The final theorems `not_packs_26_560_of_list` and `packs_26_iff_of_list_eight` (file `Framework\Production.lean`) have three kinds of hypotheses only. The first is a cover condition `coverOK cls = true`, which the kernel decides for a concrete list. The second is `ClassExcluded` for every class of a list (agent L3). The third is `EightStatements` for every class closed by lemma trees (agents L3 and L5). Everything else is proved: the Core Lemma (agent L1), the known packing (agent L4), the core property of the two boards (agent L1), and the framework (mine). Both theorems print the axioms `propext`, `Classical.choice`, `Quot.sound` and nothing else. No file of the copy contains `sorry` or `native_decide`.

I found no step of the written argument that is false or needs an extra hypothesis.

## Setup

The shared definitions of `Sq26Lean\Defs.lean` are used unchanged. The marks are a family `mk : ι → Pt` (`Fin 30` in production), a class is named by its assigned set `A : Finset ι`, and a family of squares is a pair `c : ι → Pt`, `θ : ι → ℝ` that is constrained only on `A`. In the production theorems a class is an entry `(a, b, c, d)` of a list, the indices of its four unassigned marks in increasing order, and its assigned set is `(quadSet (a, b, c, d))ᶜ`.

The concrete mark sets are `rowMarks` (board 28/5) and `masterMarks` (board 28107/5000) of agent L1 (`Sq26Lean\CP\MarksQ.lean`, `Marks.lean`). I did not define a second copy. I compared both lists with the configuration files of agent c1 by a script; they agree entry by entry.

The inputs of the other agents were brought in as follows. The Core Lemma (`Sq26Lean\CoreLemma\`) and the known packing (`Sq26Lean\Known\Packs26.lean`) were compiled in my copy from their sources. The core property (`Sq26Lean\CP\`, 40 kernel computations of about 9 minutes each) was not recompiled: I copied the sources and the build products of agent L1's copy, together with L1's build products of the five framework files they import, and Lake accepted them as up to date. The sources of those five files are identical in both copies.

## Files and theorems

| file | content |
|---|---|
| `Framework.lean` | definitions: `CP`, `ClassFamily`, `ClassExcluded`, `BoardSym`, `IsMarkSym`, `marksAt`, `boardAt`, `ForcesSideU`, `LemmaClosed` |
| `LeafInterface.lean` | definitions for the lemma trees: `IsDev`, `leafPose`, `LeafStmt1`, `LeafStmt2W`, `LeafStmt2E`, `TreeStmt`, `EightStatements`, `PatternHyp`, `PatternClosed` |
| `Framework\Basic.lean` | `packs_mono`, `openSquare_eq_interior`, `Motion`, invariance of `IsPacking` under translations and the eight board symmetries |
| `Framework\Classes.lean` | `IsPacking.exists_classFamily`, `ClassExcluded.of_markSym`, `no_packing_of_classes_excluded` |
| `Framework\Concentric.lean` | SPEC.md Section 8: `CP.concentric`, `ClassExcluded.concentric`, `no_packing_concentric` |
| `Framework\AngleReduction.lean` | `ClassExcluded.of_reduced`: angles in [0, π/2) suffice |
| `Framework\ClassTheorem.lean` | the class theorem of LEAF_SPEC.md Section 1; `coreHyp_translate`; `PatternHyp.coreHyp` (the frames of LEAF_SPEC.md Section 2 are exact) |
| `Framework\LeafBridge.lean` | `IsDev.unique`; `EightStatements.patternClosed` (the eight statements give `PatternClosed`); `TreeStmt.of_pieces` (cover rule for split trees) |
| `Framework\Attainment.lean` | `isClosed_setOf_packs`, `packs_sInf` (the minimum is attained), `lt_sInf_of_not_packs` (written by my helper) |
| `Framework\Rotated.lean` | `packs_of_squareAt`: a packing in a square container in any position and orientation gives one in the board of the same side (written by my helper) |
| `Framework\Assembly.lean` | the assembly for an abstract board; `U_le_28107_div_5000`, `rho_lt_half` |
| `Framework\Cover.lean` | `coverOK`, its soundness `coverOK_sound`, `classes_of_list`; `quadRank_injective`; `allQuads`, `orbitReps` |
| `Framework\CoverCheck.lean` | `allQuads_length` (27,405), `orbitReps_length` (13,755), `coverOK_orbitReps`, by `decide +kernel` |
| `Framework\Boards.lean` | `rowMarks_isMarkSym`, `masterMarks_isMarkSym`: the half turn is the index map `i ↦ 29 - i` on both boards |
| `Framework\Production.lean` | `not_packs_26_560_of_list`, `lt_sInf_packs_26_560_of_list`, `packs_26_iff_of_list` (with `PatternClosed`), `packs_26_iff_of_list_eight` (with `EightStatements`), `sInf_packs_26_of_list_eight` |
| `Framework\Main.lean` | `not_packs_26_560_of_orbitReps`, `packs_26_of_U_le`, `sInf_packs_26_le`, `lt_sInf_packs_26_of_computed_facts`; the `#print axioms` list |

## The production theorems

```
theorem not_packs_26_560_of_list (cls : List Quad) (hcover : coverOK cls = true)
    (hex : ∀ q ∈ cls, ClassExcluded (28 / 5) rowMarks (99999 / 200000) (quadSet q)ᶜ) :
    ¬ Packs 26 (28 / 5)

theorem packs_26_iff_of_list_eight (ex pc : List Quad) (hcover : coverOK (ex ++ pc) = true)
    (hex : ∀ q ∈ ex, ClassExcluded (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ)
    (hpc : ∀ q ∈ pc, ∃ (h : BoardSym) (r : Role → Fin 30),
      EightStatements (28107 / 5000) masterMarks (99999 / 200000) (quadSet q)ᶜ h r) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L
```

`not_packs_26_560_of_orbitReps` is the first theorem for the list `orbitReps`, with no cover hypothesis left. `lt_sInf_packs_26_560_of_list` gives the strict bound 28/5 < sInf {L | Packs 26 L}. `packs_26_iff_of_list` is the second theorem with `PatternClosed` in place of `EightStatements`, and `sInf_packs_26_of_list_eight` is its form sInf {L | Packs 26 L} = U.

## The cover condition

`coverOK cls` says that every quadruple a < b < c < d < 30 or its half-turn image is an entry of `cls`. The rank C(a,1) + C(b,2) + C(c,3) + C(d,4) maps the valid quadruples bijectively onto the numbers below 27,405; this is proved by hand (`quadRank_lt`, `quadRank_injective`). The list is folded into one natural number that has the bit of each valid entry and the bit of its half-turn image, and the condition is that this number equals 2^27405 - 1. The fold inspects its accumulator at every step (`foldStrict`), because the kernel would otherwise build a term as deep as the list is long.

The tactic is `decide +kernel`: the kernel evaluates the Boolean with its built-in arithmetic on natural numbers. No `native_decide` is involved. Measured times are in the build record.

The orbit count is stated in computational form. The list `allQuads` of all increasing quadruples has 27,405 entries, the list `orbitReps` of those that are lexicographically not larger than their half-turn image has 13,755 entries, and `orbitReps` satisfies the cover condition. A statement about the quotient of the four-subsets by the half turn is not formalised.

## The interface for the lemma trees

An accepted statement tree for a corner k and a group proves `TreeStmt L0 mk ρ A r S`, with `S` one of `LeafStmt1 h k`, `LeafStmt2W h k`, `LeafStmt2E h k C`. These predicates are the statements of LEAF_SPEC.md Section 3 in the frames of Section 2, built from agent L1's `HypH1`, `HypH2`, `HypH3`, `HypG`. A statement speaks about a deviation d of each square with |d| < π/4 (`IsDev`). The bound makes the deviation unique, so the eight trees speak about the same deviations, and `EightStatements.patternClosed` follows. Agent L5's leaf checker (`lean_shared\LeafCheckStatement.lean`) concludes with these predicates.

## Observations on the written argument

The assignment needs no rule for ties. The core property of the board L0 implies the core property of every concentric smaller board with the shifted marks. The hypotheses of the Core Lemma are invariant under translation, which the class theorem needs because the lemma is applied to the image of the container and not to the board.

## What remains

1. `ClassExcluded` for the listed classes (agent L3) and `EightStatements` for the classes closed by lemma trees (agents L3 and L5) are hypotheses. What connects a tree certificate to `TreeStmt` is the soundness of the tree rules together with agent L5's leaf theorems.
2. The orbit count as a statement about a quotient is not formalised.
3. A user who writes a list of 13,755 classes as a literal pays for its elaboration, see the build record. The list `orbitReps` avoids this cost.

## Build record

- 11:21. `lake build Sq26Lean` completed in the copy. `Framework\CoverCheck.lean` took 262 s for its three kernel computations (two lengths and the cover condition of the 13,755 orbit representatives, each of which enumerates the 27,405 quadruples); the process used about 5.5 GB. All other files of mine take 14 to 19 s each, most of it loading Mathlib.
- 11:27. Rebuild after the last change of the production theorems. `#print axioms` for `not_packs_26_560_of_list`, `not_packs_26_560_of_orbitReps`, `lt_sInf_packs_26_560_of_list`, `packs_26_iff_of_list`, `packs_26_iff_of_list_eight`, `sInf_packs_26_of_list_eight`, `core_lemma`, `packs_26_U`, `cp_rows_560`, `cp_master_L0`: `[propext, Classical.choice, Quot.sound]`. For `coverOK_orbitReps`: `[propext]`.
- 11:31. Cover condition for an explicit list literal of 13,755 classes (`Framework\CoverTest.lean`, an example that the library does not import): `decide +kernel` took 109 s of kernel time, the elaboration of the literal took 34 s, and the whole file took 2 min 48 s on the loaded PC. A first run, with the PC more heavily loaded, took 142 s and 48 s. The literal must be declared `noncomputable` and elaborated with `maxHeartbeats 0`; otherwise Lean stops at the heartbeat limit or fails when it compiles the list to code. `#print axioms` for the example: `[propext]`.
