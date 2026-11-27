import Sq26Lean.Class2.Assemble
import L0Index.L0ex
import TreeClass.C_5_8_11_17
import TreeClass.C_5_8_16_17
import TreeClass.C_5_8_17_22
import TreeClass.C_5_11_14_17
import TreeClass.C_5_11_17_19
import TreeClass.C_5_13_14_22
import TreeClass.C_5_14_16_17
import TreeClass.C_5_14_17_22
import TreeClass.C_5_16_17_19
import TreeClass.C_5_17_19_22
import TreeClass.C_7_10_12_14
import TreeClass.C_7_10_12_19
import TreeClass.C_7_10_13_17
import TreeClass.C_7_10_13_18
import TreeClass.C_7_10_14_18
import TreeClass.C_7_10_16_19
import TreeClass.C_7_12_14_15
import TreeClass.C_7_12_14_21
import TreeClass.C_7_12_15_19
import TreeClass.C_7_12_19_21
import TreeClass.C_7_13_15_17
import TreeClass.C_7_13_15_18
import TreeClass.C_7_14_15_16
import TreeClass.C_7_14_15_18
import TreeClass.C_7_15_16_19
import TreeClass.C_8_10_11_17
import TreeClass.C_8_10_13_17
import TreeClass.C_8_10_13_18
import TreeClass.C_8_10_14_17
import TreeClass.C_8_10_14_18
import TreeClass.C_8_10_16_17
import TreeClass.C_8_11_15_17
import TreeClass.C_8_11_16_17
import TreeClass.C_8_15_16_17
import TreeClass.C_10_11_14_17
import TreeClass.C_10_11_17_19
import TreeClass.C_10_12_13_14
import TreeClass.C_10_12_13_18
import TreeClass.C_10_12_13_19
import TreeClass.C_10_12_14_18
import TreeClass.C_10_13_14_16
import TreeClass.C_10_13_14_17
import TreeClass.C_10_13_14_18
import TreeClass.C_10_13_16_19
import TreeClass.C_10_14_16_17
import TreeClass.C_10_14_16_18
import TreeClass.C_11_13_14_15
import TreeClass.C_11_14_15_17
import TreeClass.C_11_14_16_17
import TreeClass.C_12_13_14_15
import TreeClass.C_13_14_15_16

/-!
The smallest square that contains 26 unit squares: the final theorems from the facts that exist.
Written by tools/gen_s26.py; do not edit.  Compile with `bash tools/mk_ext.sh Final/S26.lean`.

`U = (7 + 3 √2) / 2`.  The classes of the board of side 28107/5000 are the 13,755 entries of
`Sq26.orbitReps`.  At the time of writing:

* exclusion facts compiled: the classes of `Sq26.Facts.L0ex.all` (index of agent L3);
* exclusion facts not yet compiled: the classes of `S26.exRemaining`;
* tree classes with a compiled class fact: 51;
* tree classes without one: 0 (`S26.treeRemaining`);
* open classes: 0 (`S26.openClasses`).

Each hypothesis of `packs_26_iff` and `s26` is what remains for one of these lists; a hypothesis
is absent when its list is empty.  With all facts compiled, `#print axioms s26` shows `propext`,
`Classical.choice`, `Quot.sound` and one axiom `..._native.native_decide.ax_1_1` per fact.
-/

namespace S26

open Sq26 SqCheck Sq26.Tree

/-- The classes closed by lemma trees whose class fact is compiled. -/
def treeDone : List Quad :=
  [(5, 8, 11, 17)] ++ ([(5, 8, 16, 17)] ++ ([(5, 8, 17, 22)] ++ ([(5, 11, 14, 17)] ++ ([(5, 11, 17, 19)] ++ ([(5, 13, 14, 22)] ++ ([(5, 14, 16, 17)] ++ ([(5, 14, 17, 22)] ++ ([(5, 16, 17, 19)] ++ ([(5, 17, 19, 22)] ++ ([(7, 10, 12, 14)] ++ ([(7, 10, 12, 19)] ++ ([(7, 10, 13, 17)] ++ ([(7, 10, 13, 18)] ++ ([(7, 10, 14, 18)] ++ ([(7, 10, 16, 19)] ++ ([(7, 12, 14, 15)] ++ ([(7, 12, 14, 21)] ++ ([(7, 12, 15, 19)] ++ ([(7, 12, 19, 21)] ++ ([(7, 13, 15, 17)] ++ ([(7, 13, 15, 18)] ++ ([(7, 14, 15, 16)] ++ ([(7, 14, 15, 18)] ++ ([(7, 15, 16, 19)] ++ ([(8, 10, 11, 17)] ++ ([(8, 10, 13, 17)] ++ ([(8, 10, 13, 18)] ++ ([(8, 10, 14, 17)] ++ ([(8, 10, 14, 18)] ++ ([(8, 10, 16, 17)] ++ ([(8, 11, 15, 17)] ++ ([(8, 11, 16, 17)] ++ ([(8, 15, 16, 17)] ++ ([(10, 11, 14, 17)] ++ ([(10, 11, 17, 19)] ++ ([(10, 12, 13, 14)] ++ ([(10, 12, 13, 18)] ++ ([(10, 12, 13, 19)] ++ ([(10, 12, 14, 18)] ++ ([(10, 13, 14, 16)] ++ ([(10, 13, 14, 17)] ++ ([(10, 13, 14, 18)] ++ ([(10, 13, 16, 19)] ++ ([(10, 14, 16, 17)] ++ ([(10, 14, 16, 18)] ++ ([(11, 13, 14, 15)] ++ ([(11, 14, 15, 17)] ++ ([(11, 14, 16, 17)] ++ ([(12, 13, 14, 15)] ++ ([(13, 14, 15, 16)] ++ ([])))))))))))))))))))))))))))))))))))))))))))))))))))

theorem treeDone_run : ExternalTreeRun2 masterBoard treeDone :=
  (ExternalTreeRun2.of_fast TreeClass.C_5_8_11_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_5_8_16_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_5_8_17_22.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_5_11_14_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_5_11_17_19.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_5_13_14_22.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_5_14_16_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_5_14_17_22.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_5_16_17_19.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_5_17_19_22.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_10_12_14.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_10_12_19.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_10_13_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_10_13_18.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_10_14_18.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_10_16_19.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_12_14_15.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_12_14_21.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_12_15_19.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_12_19_21.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_13_15_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_13_15_18.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_14_15_16.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_14_15_18.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_7_15_16_19.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_8_10_11_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_8_10_13_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_8_10_13_18.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_8_10_14_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_8_10_14_18.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_8_10_16_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_8_11_15_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_8_11_16_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_8_15_16_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_11_14_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_11_17_19.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_12_13_14.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_12_13_18.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_12_13_19.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_12_14_18.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_13_14_16.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_13_14_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_13_14_18.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_13_16_19.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_14_16_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_10_14_16_18.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_11_13_14_15.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_11_14_15_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_11_14_16_17.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_12_13_14_15.all_ex).append ((ExternalTreeRun2.of_fast TreeClass.C_13_14_15_16.all_ex).append (ExternalTreeRun2.nil _)))))))))))))))))))))))))))))))))))))))))))))))))))

/-- The classes closed by lemma trees outside Lean whose class fact is not compiled yet. -/
def treeRemaining : List Quad :=
  []

/-- The classes that are not closed. -/
def openClasses : List Quad := []

/-- The exclusion classes without a compiled fact: the classes of `orbitReps` that are neither in
the index of compiled exclusion facts nor in one of the three lists above. -/
abbrev exRemaining : List Quad :=
  Sq26.exRemaining Facts.L0ex.all (treeDone ++ treeRemaining ++ openClasses)

end S26

open Sq26 SqCheck Sq26.Tree

/-- **26 unit squares fit in a square of side `L` exactly when `U ≤ L`.** -/
theorem packs_26_iff
    (hex : ExternalRun masterBoard S26.exRemaining) :
    ∀ L : ℝ, Packs 26 L ↔ U ≤ L :=
  packs_26_iff_of_facts Facts.L0ex.all S26.treeDone S26.treeRemaining S26.openClasses
    Facts.L0ex.run S26.treeDone_run hex (ExternalTreeRun2.nil _) (fun _ h => absurd h List.not_mem_nil)

/-- **The side of the smallest square that contains 26 unit squares is `(7 + 3 √2) / 2`.** -/
theorem s26
    (hex : ExternalRun masterBoard S26.exRemaining) :
    sInf {L : ℝ | Packs 26 L} = U :=
  sInf_packs_26_of_iff (_root_.packs_26_iff hex)

#check @_root_.packs_26_iff
#check @s26
#print axioms s26

-- the sizes of the lists
#eval (Facts.L0ex.all.length, S26.treeDone.length, S26.treeRemaining.length, S26.openClasses.length)
#eval S26.exRemaining.length
