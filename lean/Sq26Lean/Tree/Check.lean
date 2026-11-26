import SqCheck.TreeCheck
import Sq26Lean.Leaf.Runs

/-!
The checker for statement trees (agent L5): the exclusion-certificate checker of helper L3b
(`SqCheck/Core.lean`, `SqCheck/Ref.lean`, used unchanged) extended by the three additions of
LEAF_SPEC.md Section 5 (header lines `RHALF` and `RBINS`, leaf line `H`).

All computable definitions are in files that do not import Mathlib: the tree walk `runT` and the
header restrictions in `SqCheck/Tree.lean`; the leaf domain of a node (`tileDom`), the statement
`Sel`, the test of a leaf `H` (`leafOk`), the certificate type `TCert` and the checker `treeCheck`
in `SqCheck/TreeCheck.lean`; the leaf checker in `SqCheck/LeafCore.lean`.  This file relates the
booleans of `Sel` to the pattern symmetry and the corner of `Sq26Lean/LeafInterface.lean`.
-/

namespace Sq26.Tree

open SqCheck Sq26.Leaf Sq26.CoreLemma

/-- The pattern symmetry. -/
def Sel.h (s : Sel) : BoardSym := ⟨s.sw, s.fx, s.fy⟩

/-- The corner. -/
def Sel.k (s : Sel) : Corner :=
  match s.east, s.north with
  | false, false => Corner.SW
  | true, false => Corner.SE
  | false, true => Corner.NW
  | true, true => Corner.NE

theorem Sel.negX_eq (s : Sel) : negX s.h s.k = s.nx := by
  rcases s with ⟨sw, fx, fy, east, north, g, tB, tT, tZ, tA, tC, mu⟩
  cases east <;> cases north <;> rfl

theorem Sel.negY_eq (s : Sel) : negY s.h s.k = s.ny := by
  rcases s with ⟨sw, fx, fy, east, north, g, tB, tT, tZ, tA, tC, mu⟩
  cases east <;> cases north <;> rfl

theorem Sel.negE_eq (s : Sel) : negE s.h s.k = s.ne := by
  rcases s with ⟨sw, fx, fy, east, north, g, tB, tT, tZ, tA, tC, mu⟩
  cases east <;> cases north <;> rfl

/-- The test of a leaf `H` of group 1 is the leaf checker for the pattern symmetry and the corner
of the statement. -/
theorem rleafCheck1_sel (s : Sel) (l : RLeaf1) :
    rleafCheck1B s.sw s.nx s.ny s.ne l = rleafCheck1 s.h s.k l := by
  rw [← Sel.negX_eq, ← Sel.negY_eq, ← Sel.negE_eq]
  rfl

theorem rleafCheck2W_sel (s : Sel) (l : RLeaf2W) :
    rleafCheck2WB s.sw s.nx s.ny s.ne s.mu l = rleafCheck2W s.h s.k s.mu l := by
  rw [← Sel.negX_eq, ← Sel.negY_eq, ← Sel.negE_eq]
  rfl

theorem rleafCheck2E_sel (s : Sel) (l : RLeaf2E) :
    rleafCheck2EB s.sw s.nx s.ny s.ne s.mu l = rleafCheck2E s.h s.k s.mu l := by
  rw [← Sel.negX_eq, ← Sel.negY_eq, ← Sel.negE_eq]
  rfl

end Sq26.Tree
