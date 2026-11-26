import Mathlib

/-!
A checker for the core property `CP L mk ρ` (agent L1).

The certificate is a list `ts` of rational numbers `0 = t₀, t₁, …, t_K = 1`.  The value `t`
stands for the angle `θ = 2 arctan t` through the rational point
`(cosT t, sinT t) = ((1 - t²)/(1 + t²), 2t/(1 + t²))` of the unit circle.  Two consecutive values
bound an angle bin.  For one bin, with the unit vector `(cm, sm)` of the middle value:

* If `(cos θ, sin θ)` lies in the bin, then the own norm at the angle `θ` is at most `1 + δ` times
  the own norm at the middle angle, where `δ` bounds the sine of the angle between the two frames
  (`ownNorm_le_of_mid`; Lemma 1 of `sq26/e1_checker/cp/notes.md` with `1 + sin d` in place of
  `cos d + sin d`).  With `ρ' = ρ/(1 + δ)` it suffices to find a mark whose middle-frame square of
  half-side `ρ'` contains the centre.
* The centre of a unit square in the board with angle in the bin lies in the box
  `[h0, L - h0]²`, `h0 = (c₁ + s₀)/2`, a lower bound of `(cos θ + sin θ)/2` on the bin.
* In the middle frame the squares of the marks are axis-parallel.  The frame is cut into strips
  by the coordinates `ξ_m ± ρ'`.  On a strip the marks whose `ξ`-interval contains the strip are
  known, and their `η`-intervals must cover the `η`-range of the box over the strip.  This cover in
  one dimension is decided by a sweep (`sweep`).

This file contains the checker only and imports nothing of the project, so that the kernel
computations do not depend on the other files.  The soundness theorems `cp_of_chain` and
`cp_of_check` are in `Sound.lean`.  Nothing is proved about the sorting functions: the proof uses
only that sorting does not create elements (`mem_isort`); an unsorted list can only make the
checker answer `false`.
-/

namespace Sq26

namespace CPCheck

/-! ### The checker (computable, rational arithmetic) -/

/-- Insertion of `a` into a list, before the first element that is not smaller for `lt`. -/
def insertBy {α : Type} (lt : α → α → Bool) (a : α) : List α → List α
  | [] => [a]
  | b :: l => if lt b a then b :: insertBy lt a l else a :: b :: l

/-- Insertion sort. -/
def isort {α : Type} (lt : α → α → Bool) : List α → List α
  | [] => []
  | a :: l => insertBy lt a (isort lt l)

/-- Sweep over a list of intervals `(lo, hi)`: the reach `r` is extended to `hi` whenever
`lo ≤ r`.  Every point of `[r₀, sweep r₀ ivs]` lies in one of the intervals (if the reach
increased at all). -/
def sweep : ℚ → List (ℚ × ℚ) → ℚ
  | r, [] => r
  | r, iv :: rest => sweep (if iv.1 ≤ r then max r iv.2 else r) rest

/-- `f a b` holds for all consecutive elements `a, b` of the list `a :: l`. -/
def chainAll (f : ℚ → ℚ → Bool) : ℚ → List ℚ → Bool
  | _, [] => true
  | a, b :: rest => f a b && chainAll f b rest

/-- The last element of the list `a :: l`. -/
def lastOf : ℚ → List ℚ → ℚ
  | a, [] => a
  | _, b :: rest => lastOf b rest

/-- The rational point of the unit circle with parameter `t = tan(θ/2)`: cosine. -/
def cosT (t : ℚ) : ℚ := (1 - t * t) / (1 + t * t)

/-- The rational point of the unit circle with parameter `t = tan(θ/2)`: sine. -/
def sinT (t : ℚ) : ℚ := 2 * t / (1 + t * t)

/-- The coordinates `(ξ, η)` of the marks in the frame of the unit vector `(cm, sm)`. -/
def midPts (marks : List (ℚ × ℚ)) (cm sm : ℚ) : List (ℚ × ℚ) :=
  marks.map (fun m => (m.1 * cm + m.2 * sm, -m.1 * sm + m.2 * cm))

/-- The `ξ`-coordinates of the vertical edges of the squares of half-side `ρ'` around `pts`. -/
def breaks (ρ' : ℚ) : List (ℚ × ℚ) → List ℚ
  | [] => []
  | p :: l => (p.1 - ρ') :: (p.1 + ρ') :: breaks ρ' l

/-- The `η`-intervals of the squares whose `ξ`-interval contains the strip `[xa, xb]`. -/
def ivsOf (pts : List (ℚ × ℚ)) (ρ' xa xb : ℚ) : List (ℚ × ℚ) :=
  (pts.filter (fun p => decide (p.1 - ρ' ≤ xa) && decide (xb ≤ p.1 + ρ'))).map
    (fun p => (p.2 - ρ', p.2 + ρ'))

/-- Lower end of the `η`-range of the box `[h0, L - h0]²` over the strip `[xa, xb]`. -/
def etaLo (L h0 cm sm xa xb : ℚ) : ℚ :=
  max (max ((xa * cm - (L - h0)) / sm) ((h0 - xb * sm) / cm)) (h0 * cm - (L - h0) * sm)

/-- Upper end of the `η`-range of the box `[h0, L - h0]²` over the strip `[xa, xb]`. -/
def etaHi (L h0 cm sm xa xb : ℚ) : ℚ :=
  min (min ((xb * cm - h0) / sm) ((L - h0 - xa * sm) / cm)) ((L - h0) * cm - h0 * sm)

/-- The range `[lo, hi]` is empty, or the sweep started at `lo` moved and reached `hi`. -/
def stripFinal (lo hi r : ℚ) : Bool :=
  decide (hi < lo) || (decide (lo < r) && decide (hi ≤ r))

/-- The part of the box over the strip `[xa, xb]` is covered by the squares of the marks. -/
def stripOK (L h0 cm sm ρ' : ℚ) (pts : List (ℚ × ℚ)) (xa xb : ℚ) : Bool :=
  stripFinal (etaLo L h0 cm sm xa xb) (etaHi L h0 cm sm xa xb)
    (sweep (etaLo L h0 cm sm xa xb) (ivsOf pts ρ' xa xb))

/-- The strips given by the list of `ξ`-values reach across the box, and every strip is
covered. -/
def stripsOK (L h0 cm sm ρ' : ℚ) (pts : List (ℚ × ℚ)) : List ℚ → Bool
  | x0 :: x1 :: rest =>
      decide (x0 ≤ h0 * (cm + sm)) && decide ((L - h0) * (cm + sm) ≤ lastOf x1 rest) &&
        chainAll (stripOK L h0 cm sm ρ' pts) x0 (x1 :: rest)
  | _ => false

/-- The test of one angle bin with ends `(c0, s0)`, `(c1, s1)` and middle vector `(cm, sm)`, for
given `δ`, `ρ'` and `h0`. -/
def binCore (L ρ : ℚ) (marks : List (ℚ × ℚ)) (c0 s0 c1 s1 cm sm δ ρ' h0 : ℚ) : Bool :=
  decide (c0 * c0 + s0 * s0 = 1) && decide (c1 * c1 + s1 * s1 = 1) && decide (0 ≤ c1) &&
    decide (0 ≤ s1) && decide (cm * cm + sm * sm = 1) && decide (0 < cm) && decide (0 < sm) &&
    decide ((1 + δ) * ρ' ≤ ρ) &&
    stripsOK L h0 cm sm ρ' (isort (fun p q => decide (p.2 < q.2)) (midPts marks cm sm))
      (isort (fun a b => decide (a < b)) (breaks ρ' (midPts marks cm sm)))

/-- The test of one angle bin. -/
def binOK (L ρ : ℚ) (marks : List (ℚ × ℚ)) (c0 s0 c1 s1 cm sm : ℚ) : Bool :=
  binCore L ρ marks c0 s0 c1 s1 cm sm (max (s1 * cm - c1 * sm) (c0 * sm - s0 * cm))
    (ρ / (1 + max (s1 * cm - c1 * sm) (c0 * sm - s0 * cm))) ((c1 + s0) / 2)

/-- The test of the angle bin between the parameters `ta` and `tb`. -/
def binOKt (L ρ : ℚ) (marks : List (ℚ × ℚ)) (ta tb : ℚ) : Bool :=
  binOK L ρ marks (cosT ta) (sinT ta) (cosT tb) (sinT tb)
    (cosT ((ta + tb) / 2)) (sinT ((ta + tb) / 2))

/-- The checker: the list of parameters starts at 0, ends at 1, and every bin passes. -/
def cpCheck (L ρ : ℚ) (marks : List (ℚ × ℚ)) : List ℚ → Bool
  | t0 :: t1 :: rest =>
      decide (t0 = 0) && decide (lastOf t1 rest = 1) &&
        chainAll (binOKt L ρ marks) t0 (t1 :: rest)
  | _ => false

end CPCheck

end Sq26
