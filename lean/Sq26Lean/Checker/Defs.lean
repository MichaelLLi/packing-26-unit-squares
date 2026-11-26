import Mathlib
import SqCheck.Ref
import Sq26Lean.Defs

/-!
Soundness of the exclusion-certificate checker `SqCheck.checkCert`: shared definitions (agent L1).

The checker (`SqCheck/Core.lean`, `SqCheck/Ref.lean`, written by helper L3b, imported unchanged)
works with integer data.  This file fixes what the data denote over the reals:

* `Pt.toR p = (p.x / p.d, p.y / p.d)`, the point denoted by an integer triple;
* `hullR P`, the convex hull of the points denoted by the vertex list `P`;
* `PosPoly P`, all denominators of `P` are positive;
* `InBin ua ub ra rb C S`: the unit vector `(C, S)` lies in the angle bin whose end directions
  are the unit vectors `ua / ra` and `ub / rb`, in the form that every rule uses:
  `(C, S) = α ua/ra + β ub/rb` with `α, β ≥ 0` and `α + β ≥ 1`;
* `InnerOK ua ub ra rb I`: what the proof needs from the inner shape `I` of that bin.
-/

namespace SqCheck

noncomputable section

/-- The point of the plane denoted by the integer triple `p`. -/
def Pt.toR (p : Pt) : ℝ × ℝ := ((p.x : ℝ) / (p.d : ℝ), (p.y : ℝ) / (p.d : ℝ))

/-- The real number denoted by a fraction. -/
def Frac.toR (f : Frac) : ℝ := (f.n : ℝ) / (f.d : ℝ)

/-- The set denoted by a vertex list: the convex hull of the denoted points. -/
def hullR (P : Poly) : Set (ℝ × ℝ) := convexHull ℝ {x | ∃ p ∈ P, p.toR = x}

/-- All denominators of the vertex list are positive. -/
def PosPoly (P : Poly) : Prop := ∀ p ∈ P, 0 < p.d

/-- The unit vector `(C, S)` lies in the bin with end directions `ua / ra` and `ub / rb`. -/
def InBin (ua ub : ℤ × ℤ) (ra rb : ℤ) (C S : ℝ) : Prop :=
  ∃ α β : ℝ, 0 ≤ α ∧ 0 ≤ β ∧ 1 ≤ α + β ∧
    C = α * ((ua.1 : ℝ) / (ra : ℝ)) + β * ((ub.1 : ℝ) / (rb : ℝ)) ∧
    S = α * ((ua.2 : ℝ) / (ra : ℝ)) + β * ((ub.2 : ℝ) / (rb : ℝ))

/-- The end directions of a bin are valid: positive lengths `ra`, `rb`, the vectors have these
lengths, and the bin is narrower than a quarter turn and positively oriented. -/
structure BinOK (ua ub : ℤ × ℤ) (ra rb : ℤ) : Prop where
  ra_pos : 0 < ra
  rb_pos : 0 < rb
  norm_a : ua.1 * ua.1 + ua.2 * ua.2 = ra * ra
  norm_b : ub.1 * ub.1 + ub.2 * ub.2 = rb * rb
  cross_pos : 0 < ua.1 * ub.2 - ua.2 * ub.1
  dot_pos : 0 < ua.1 * ub.1 + ua.2 * ub.2

/-- What the soundness proof needs from the inner shape `I` of the bin `(ua, ub, ra, rb)`:
the facets have positive offsets, every vertex satisfies every facet inequality, and a point
that satisfies all facet inequalities strictly lies in the open unit square (centred at the
origin) of every angle of the bin. -/
structure InnerOK (ua ub : ℤ × ℤ) (ra rb : ℤ) (I : Inner) : Prop where
  facet_pos : ∀ f ∈ I.facets, 0 < f.h
  vert_pos : ∀ v ∈ I.verts, 0 < v.d
  vert_facet : ∀ f ∈ I.facets, ∀ v ∈ I.verts, f.nx * v.x + f.ny * v.y ≤ f.h * v.d
  verts_ne : I.verts ≠ []
  inside : ∀ x : ℝ × ℝ,
    (∀ f ∈ I.facets, (f.nx : ℝ) * x.1 + (f.ny : ℝ) * x.2 < (f.h : ℝ)) →
    ∀ C S : ℝ, C * C + S * S = 1 → InBin ua ub ra rb C S →
      |x.1 * C + x.2 * S| < 1 / 2 ∧ |-x.1 * S + x.2 * C| < 1 / 2

end

end SqCheck
