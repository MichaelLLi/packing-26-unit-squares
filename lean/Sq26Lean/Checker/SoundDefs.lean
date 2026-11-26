import Sq26Lean.Checker.Inner
import Sq26Lean.Checker.Pair
import Sq26Lean.Checker.Local
import Sq26Lean.Checker.cluster
import Sq26Lean.Checker.State
import Sq26Lean.Checker.Header

/-!
Soundness of the checker: the invariant of the proof tree (agent L1).

A family of squares is represented by the poses `(pc i, pθ i)` of the tiles `i`.

* `Admissible env pc pθ`: the poses satisfy conditions (C), (N), (A), (D) of SPEC.md Section 1
  with respect to the marks, the tiles and the ASSIGNED list of the certificate.
* `Region env pc pθ st`: the invariant of SPEC.md Section 9 in the union form: for every tile `i`
  there is a bin `a` that contains the angle `pθ i` and whose polygon contains the centre `pc i`.
* `StatePos env st`: all polygons of the state have positive denominators.
-/

namespace SqCheck

open Sq26

/-- The angle `θ` lies in bin `a` of the grid. -/
def InBinA (geo : Geo) (a : ℕ) (θ : ℝ) : Prop :=
  InBin (geo.U.getD a (1, 0)) (geo.U.getD (a + 1) (1, 0)) (geo.R.getD a 1) (geo.R.getD (a + 1) 1)
    (Real.cos θ) (Real.sin θ)

/-- The facts about the environment that the induction over the proof tree uses. -/
structure EnvOK (env : Env) : Prop where
  geo : GeoOK env.ctx.geo
  rho_n_pos : 0 < env.ctx.rho.n
  rho_d_pos : 0 < env.ctx.rho.d
  mark_pos : ∀ k, k < env.ctx.marks.size → 0 < (env.ctx.marks.getD k default).d
  tile_lt : ∀ i, i < env.ctx.tiles.size → env.ctx.tiles.getD i 0 < env.ctx.marks.size
  pairTab : env.pairTab = mkPairTab env.ctx.geo.inner

/-- The mark of tile `i` as a point of the plane. -/
noncomputable def tileMark (env : Env) (i : ℕ) : ℝ × ℝ :=
  (env.ctx.marks.getD (env.ctx.tiles.getD i 0) default).toR

/-- The poses `(pc i, pθ i)` of the tiles satisfy conditions (C), (N), (A) and (D). -/
structure Admissible (env : Env) (pc : ℕ → ℝ × ℝ) (pθ : ℕ → ℝ) : Prop where
  core : ∀ i, i < env.ctx.tiles.size →
    ownNorm (pc i) (pθ i) (tileMark env i) ≤ env.ctx.rho.toR
  nearest : ∀ i, i < env.ctx.tiles.size → ∀ x, x < env.ctx.marks.size →
    ownNorm (pc i) (pθ i) (tileMark env i) ≤
      ownNorm (pc i) (pθ i) (env.ctx.marks.getD x default).toR
  noAssigned : ∀ i, i < env.ctx.tiles.size → ∀ x, x < env.ctx.marks.size →
    (x : ℤ) ∈ env.ctx.assigned → x ≠ env.ctx.tiles.getD i 0 →
    (env.ctx.marks.getD x default).toR ∉ openSquare (pc i) (pθ i)
  disjoint : ∀ i, i < env.ctx.tiles.size → ∀ j, j < env.ctx.tiles.size → i ≠ j →
    Disjoint (openSquare (pc i) (pθ i)) (openSquare (pc j) (pθ j))

/-- The invariant in the union form: every tile has a bin that contains its angle and whose
polygon contains its centre. -/
def Region (env : Env) (pc : ℕ → ℝ × ℝ) (pθ : ℕ → ℝ) (st : State) : Prop :=
  ∀ i, i < env.ctx.tiles.size →
    ∃ a, a < env.ctx.geo.K ∧ InBinA env.ctx.geo a (pθ i) ∧ pc i ∈ hullR (getPoly st i a)

/-- All polygons of the state have positive denominators. -/
def StatePos (env : Env) (st : State) : Prop :=
  ∀ i, i < env.ctx.tiles.size → ∀ a, a < env.ctx.geo.K → PosPoly (getPoly st i a)

end SqCheck
