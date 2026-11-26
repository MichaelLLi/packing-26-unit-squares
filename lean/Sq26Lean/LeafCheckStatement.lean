import Sq26Lean.Leaf.Runs

/-!
Statement of the containment-leaf checker (agent L5).

This file restates the main theorems of the leaf checker.  It compiles in a project that contains
`Sq26Lean/LeafInterface.lean` (agent L2) and the six files of the folder
`D:\square_packing\lean_L5\Sq26Lean\Leaf\`: `Interval.lean`, `Trig.lean`, `Box.lean`, `Dom.lean`,
`Check.lean`, `Runs.lean`.  Copy that folder to `Sq26Lean/Leaf/` and `import Sq26Lean.Leaf.Runs`.
None of these files contains `sorry` or `native_decide`; every theorem depends on `propext`,
`Classical.choice`, `Quot.sound` only.

What a containment leaf asserts (LEAF_SPEC.md Section 4).  At a leaf, each tile of the statement
has a tile domain `t : Leaf.RTile`:

* `t.oct : Leaf.Oct` holds eight rationals `q0 .. q7`, the bounds of LEAF_SPEC.md Section 6, and
  `t.oct.Mem c` says `c.1 ≤ q0`, `-c.1 ≤ q1`, `c.2 ≤ q2`, `-c.2 ≤ q3`, `c.1 + c.2 ≤ q4`,
  `-c.1 - c.2 ≤ q5`, `-c.1 + c.2 ≤ q6`, `c.1 - c.2 ≤ q7` (board coordinates);
* `t.runs : List Leaf.Run` holds the maximal runs of non-empty angle bins; a run `r` with first
  bin `a0` and last bin `a1` has `r.tlo = t_(a0)`, `r.thi = t_(a1 + 1)` (grid values of
  `tan (θ/2)`), and `r.Has θ` says `2 arctan r.tlo ≤ θ ≤ 2 arctan r.thi`;
* `t.Has c θ` says `t.oct.Mem c ∧ ∃ r ∈ t.runs, r.Has θ`: the square with centre `c` and side
  angle `θ` (reduced to `[0, π/2]`) lies in the tile domain.

The other fields are data for the checker and do not enter the domain: `r.off` is the offset
(`0`, `π/4` or `π/2`) that turns the side angle into the deviation on the run, and `t.lo`, `t.hi`
are the ends `2 arctan t - off` of the hull of the deviation intervals.  The checker tests that
the offsets are admitted for the kind of the role (`π/4` for T and Z; `0` or `π/2` for A, B, C),
that every run lies in the hull and that the hull lies in `(-π/4, π/4)`.  A bin of an
axis-parallel role that contains `π/4`, and a bin of a tilted role that contains `0` or `π/2`, are
therefore rejected, as in LEAF_SPEC.md Section 2.

Method.  The checker moves each octagon to the frame of the corner (LEAF_SPEC.md Section 2),
encloses the cosine and sine of each frame deviation from their values at the ends of the hull
(exact rationals for the offsets `0`, `π/2`; rationals times an enclosure of `1/√2` to sixteen
digits for the offset `π/4`), and evaluates every margin of LEAF_SPEC.md Section 3 in exact
rational interval arithmetic with the frame coordinates `X`, `Y`, `X + Y`, `-X + Y` of each square
as independent intervals.  The cosine and sine of `β - β_A` and `β - β_C` are enclosed from their
values at the ends of the interval of the difference, which the addition formulas give from the
end-point values of the two angles; the checker certifies that this interval lies in
`[-π/2, π/2]`.  This is the test of f1's verifier (LEAF_SPEC.md Section 4) with one refinement,
the subdivision of the interval of `β` at zero: for group 2 the pair `(s+, s'+)` is tested with
`β` restricted to `[max 0 β_lo, β_hi]` and the pair `(s-, s'-)` with `β` restricted to
`[β_lo, min 0 β_hi]`, because each pair serves only the configurations with that sign of `β`.
Condition (G) is tested at the end of the interval in the form
`(m + 2)(1 - cos β_hi) ≤ (s+ - s'+) sin β_hi`, which is equivalent to the test with
`tan (β_hi / 2)`.  The parameters are those of f1's rule with the margin `mu`; the functions
`Leaf.leafCheck2W`, `Leaf.leafCheck2E` of `Leaf/Check.lean` take arbitrary rational parameters
carried by the certificate.

No defect of the leaf rule of LEAF_SPEC.md Section 4 was found.  The rule is sound for the angle
representatives (the hull lies in `(-π/4, π/4)`, so `IsDev` holds), for the bin that contains
`π/4` (rejected) and for the union over bins (the hull of the deviation intervals and the octagon
contain the union).
-/

namespace Sq26

open CoreLemma

/-- **Leaf checker, group 1.**  If `Leaf.rleafCheck1 h k l = true`, then statement `(k, 1)` of
LEAF_SPEC.md Section 3 (the predicate `LeafStmt1` of `LeafInterface.lean`) holds for every
configuration in which the squares that carry the roles `B_k`, `T_k`, `Z` lie in their tile
domains. -/
theorem leafCheck_group1 {h : BoardSym} {k : Corner} {l : Leaf.RLeaf1}
    (hc : Leaf.rleafCheck1 h k l = true) (c : Role → Pt) (θ : Role → ℝ)
    (hB : l.B.Has (c (.B k)) (θ (.B k))) (hT : l.T.Has (c (.T k)) (θ (.T k)))
    (hZ : l.Z.Has (c .Z) (θ .Z)) : LeafStmt1 h k c θ :=
  Leaf.rleafCheck1_sound hc c θ hB hT hZ

/-- **Leaf checker, group 2, west corner.**  If `Leaf.rleafCheck2W h k mu l = true`, then
statement `(k, 2)` (the predicate `LeafStmt2W`) holds for every configuration in which the squares
that carry the roles `B_k`, `A_k` lie in their tile domains. -/
theorem leafCheck_group2_west {h : BoardSym} {k : Corner} {mu : ℚ} {l : Leaf.RLeaf2W}
    (hc : Leaf.rleafCheck2W h k mu l = true) (c : Role → Pt) (θ : Role → ℝ)
    (hB : l.B.Has (c (.B k)) (θ (.B k))) (hA : l.A.Has (c (.A k)) (θ (.A k))) :
    LeafStmt2W h k c θ :=
  Leaf.rleafCheck2W_sound hc c θ hB hA

/-- **Leaf checker, group 2, east corner.**  If `Leaf.rleafCheck2E h k mu l = true`, then
statement `(k, 2)` (the predicate `LeafStmt2E` with the column role `C`, which must be an
axis-parallel role: `.CSE` at SE and `.CNE` at NE, for which `roleBase C = 0` holds by `rfl`)
holds for every configuration in which the squares that carry the roles `B_k`, `A_k`, `C` lie in
their tile domains. -/
theorem leafCheck_group2_east {h : BoardSym} {k : Corner} {mu : ℚ} {l : Leaf.RLeaf2E}
    (hc : Leaf.rleafCheck2E h k mu l = true) (C : Role) (hCb : roleBase C = 0) (c : Role → Pt)
    (θ : Role → ℝ) (hB : l.B.Has (c (.B k)) (θ (.B k))) (hA : l.A.Has (c (.A k)) (θ (.A k)))
    (hC : l.C.Has (c C) (θ C)) : LeafStmt2E h k C c θ :=
  Leaf.rleafCheck2E_sound hc C hCb c θ hB hA hC

end Sq26

#print axioms Sq26.leafCheck_group1
#print axioms Sq26.leafCheck_group2_west
#print axioms Sq26.leafCheck_group2_east
