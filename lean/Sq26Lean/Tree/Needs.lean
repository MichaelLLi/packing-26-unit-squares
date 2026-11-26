import SqCheck.Tree
import Sq26Lean.Checker.Defs

/-!
What the soundness of the checker for statement trees needs from the soundness proof of the
exclusion checker (agent L5, for agent L1).

`Sq26.Tree.treeCheck_sound` (file `Sq26Lean/Tree/Sound.lean`) is proved from the hypothesis
`TreeNeeds env root pos ang Inv` below, for any type `Fam` of families and any invariant
`Inv : State → Fam → Prop`.  Agent L1 has to supply one instance: `Fam` the families that satisfy
the class conditions of the certificate with every side angle reduced to the first quadrant,
`pos F i`, `ang F i` the centre and the side angle of the square of TILE NUMBER `i` (position in
the TILES list), and `Inv` the state invariant of the soundness proof of `SqCheck.run`.

The six fields:

* `pose`  the invariant gives the union form: for every tile `i` there is a bin `a < K` with the
          centre in `hullR (getPoly st i a)` and `InBin` of bin `a` for `(cos θ, sin θ)`;
* `cut`   `SqCheck.stepCut` preserves the invariant (the soundness of the reasons 0, 1, 2, 4);
* `split` the two children of a split cover the node (kinds 0, 1, 2);
* `leafE` no family satisfies the invariant if all polygons of one tile are empty;
* `half`  the polygons of tile `i` may be cut to a closed half-plane that contains its centre
          (`halfRow`, the header line `RHALF`; this is `mem_hullR_cutPoly_snd`);
* `root`  the invariant holds at the root state with the bins restricted by `RBINS` lines
          (`restrictBins`), for every family whose side angle of every tile lies in the cone of a
          bin that the tile keeps (`BinsOK`).  For the unrestricted root this is the root lemma
          of the exclusion checker in the form "the centre lies in the wall box of EVERY bin whose
          cone contains the direction of the side angle".

The definitions `Pt.toR`, `hullR`, `InBin` are those of `Sq26Lean/Checker/Defs.lean` (agent L1),
copied unchanged.

To use this file: copy `D:\square_packing\lean_L5\SqCheck\Tree.lean` (no Mathlib; it defines
`TStep`, `runT`, `keepBin`, `restrictBins`, `halfRow`, `applyHalf`) to `SqCheck/Tree.lean` and
this file to `Sq26Lean/Tree/Needs.lean`.  The theorem that consumes `TreeNeeds` is
`Sq26.Tree.treeCheck_sound` in `D:\square_packing\lean_L5\Sq26Lean\Tree\Sound.lean`; it is proved
(no `sorry`; axioms propext, Classical.choice, Quot.sound).  If a field is inconvenient in this
form, write the form you can prove into `lean_shared\RulesNeeded.lean` and I adapt: the tree
induction uses the fields only through `Inv`.
-/

namespace Sq26.Tree

open SqCheck Real

/-! ### The invariant in union form and what the tree soundness needs -/

/-- The pose `(p, θ)` of tile `i` lies in the state: for some bin `a`, the centre `p` lies in the
hull of the polygon of `(i, a)` and the direction `(cos θ, sin θ)` lies in the cone of bin `a`
(`SqCheck.InBin` of agent L1). -/
def PoseIn (geo : Geo) (st : State) (i : ℕ) (p : ℝ × ℝ) (θ : ℝ) : Prop :=
  ∃ a, a < geo.K ∧ p ∈ hullR (getPoly st i a) ∧
    InBin (geo.U.getD a (1, 0)) (geo.U.getD (a + 1) (1, 0)) (geo.R.getD a 1)
      (geo.R.getD (a + 1) 1) (cos θ) (sin θ)

/-- The restriction of the lines `RBINS` for a family with side angles `ang` (indexed by tile
number): the direction of the side angle of every tile lies in the cone of a bin that the tile
keeps. -/
def BinsOK (geo : Geo) (ntiles : ℕ) (rbins : List (Int × Int × Int)) (ang : ℕ → ℝ) : Prop :=
  ∀ i, i < ntiles → ∃ a, a < geo.K ∧ keepBin rbins i a = true ∧
    InBin (geo.U.getD a (1, 0)) (geo.U.getD (a + 1) (1, 0)) (geo.R.getD a 1)
      (geo.R.getD (a + 1) 1) (cos (ang i)) (sin (ang i))

/-- What the soundness of the tree checker needs from the soundness proof of the exclusion
checker, for the environment `env` of a certificate and its unrestricted root state `root`.
`Fam` is the type of the families considered (the families that satisfy the class conditions, with
the side angles reduced to the first quadrant), `pos F i` and `ang F i` are the centre and the side
angle of the square of tile number `i`, and `Inv st F` is the invariant of the state. -/
structure TreeNeeds (env : Env) (root : State) {Fam : Type*} (pos : Fam → ℕ → ℝ × ℝ)
    (ang : Fam → ℕ → ℝ) (Inv : State → Fam → Prop) : Prop where
  /-- The invariant gives the union form for every tile. -/
  pose : ∀ st F, Inv st F → ∀ i, i < env.ctx.tiles.size →
    PoseIn env.ctx.geo st i (pos F i) (ang F i)
  /-- An accepted cut preserves the invariant. -/
  cut : ∀ st used i a A B C r su, stepCut env st used i a A B C r = .ok su →
    ∀ F, Inv st F → Inv su.1 F
  /-- The two children of a split cover the node. -/
  split : ∀ st (i : ℕ) (kind v : ℤ), i < env.ctx.tiles.size → (kind = 0 ∨ kind = 1 ∨ kind = 2) →
    ∀ F, Inv st F →
      Inv (st.modify i (splitRow kind v 0)) F ∨ Inv (st.modify i (splitRow kind v 1)) F
  /-- No family lies in a node in which a tile has no polygon. -/
  leafE : ∀ st (i : ℕ), i < env.ctx.tiles.size → (st.getD i #[]).all (·.isEmpty) = true →
    ∀ F, ¬ Inv st F
  /-- A half-plane that contains the centre of tile `i` may be imposed on its polygons. -/
  half : ∀ st (i : ℕ) (A B C : ℤ), i < env.ctx.tiles.size → ∀ F, Inv st F →
    (A : ℝ) * (pos F i).1 + (B : ℝ) * (pos F i).2 ≤ (C : ℝ) / 1024 →
    Inv (st.modify i (halfRow A B C)) F
  /-- The invariant holds at the root with the bins restricted, for every family whose side
  angles lie in kept bins. -/
  root : ∀ rbins F, BinsOK env.ctx.geo env.ctx.tiles.size rbins (ang F) →
    Inv (restrictBins rbins root) F

end Sq26.Tree
