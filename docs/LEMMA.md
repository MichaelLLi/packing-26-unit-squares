# The Core Lemma for 26 unit squares

Throughout, U = (7 + 3√2)/2 = 5.62132034355964…, and "square" means a closed unit square in the plane.

## 0. Statement in brief and status

**Core Lemma.** Fifteen of the 26 squares (the core) are placed in the container [0, L]² so that the 14 pairs listed in Section 1 have disjoint interiors and the 8 wall conditions listed there hold. If the configuration satisfies the hypotheses (H1)–(H3) and (G) of Section 3, which say that twelve explicit lines cross the squares they are supposed to cross through opposite edges, then

  L ≥ U + [ (sec φ − 1) + a |tan φ| ] / √2 ≥ U,

where π/4 + φ is the angle of the centre square of the tilted plus and a > 0 is a sum of two explicit distances (√2/2 in the known packings). The side equals U only on the ten-parameter slide family (Proposition 3).

**Explicit region.** The hypotheses hold for every configuration in which each core centre coordinate is within ρ = 0.035 and each core angle is within δ = 0.035 rad of a point of the slide family, over the whole range of slides that occurs in the known optimal packings (Theorem 2). Around the catalogue position alone the values are ρ = δ = 0.036. Other shapes of the region are listed in Table 2.

**Status.** Theorem 1 and Propositions 3 and 4 are proved by hand in Sections 2 to 5; every step is written out. Theorem 2 is computer-verified by `verify_lemma.py`, which uses integer interval arithmetic with outward rounding and exact arithmetic in Q(√2); its log is `verify_lemma_log.txt`. Nothing in the proof depends on floating-point computation or on an optimisation solver.

## 1. Notation

**Squares.** For a centre c and an angle θ let e(θ) = (cos θ, sin θ), f(θ) = (−sin θ, cos θ) and

  Q(c, θ) = { c + x e(θ) + y f(θ) : |x| ≤ 1/2, |y| ≤ 1/2 }.

Since Q(c, θ) = Q(c, θ + π/2), an angle is a class modulo π/2. An edge of Q(c, θ) is called parallel to e(θ) or to f(θ).

**The core.** The indices are those of the first agent (`a1_local`). The core has five kinds of squares, which I call roles.

| role | squares | catalogue position (side U) |
|---|---|---|
| A, corner squares | 0, 3, 6, 9 | [0,1]×[0,1], [U−2,U−1]×[0,1], [0,1]×[U−1,U], [U−2,U−1]×[U−1,U] |
| B, inner squares | 1, 4, 7, 10 | [0,1]×[1,2], [U−2,U−1]×[1,2], [0,1]×[U−2,U−1], [U−2,U−1]×[U−2,U−1] |
| C, column squares | 22, 24 | [U−1,U]×[1,2], [U−1,U]×[U−2,U−1] |
| Z, centre of the plus | 15 | centre z⁰ = (5/4 + 3√2/4, 7/4 + 3√2/4), angle π/4 |
| T, arms of the plus | 12, 18, 14, 16 | centres z⁰ ∓ (1, 1)/√2 and z⁰ ∓ (1, −1)/√2, angle π/4 |

The container has four corners SW, SE, NW, NE. Each corner κ owns a corner square A_κ, an inner square B_κ and an arm T_κ, and the two east corners own a column square C_κ. The number m_κ is the number of unit widths between the wall and the apex of B_κ in the horizontal direction.

| corner κ | A_κ | B_κ | C_κ | T_κ | m_κ |
|---|---|---|---|---|---|
| SW | 0 | 1 | none | 12 | 1 |
| SE | 3 | 4 | 22 | 16 | 2 |
| NW | 6 | 7 | none | 14 | 1 |
| NE | 9 | 10 | 24 | 18 | 2 |

**Conditions used.** The lemma uses only the following 22 conditions on the 15 squares. They are the 22 contacts that carry the first-order certificate of the first agent.

- (W) Wall conditions: squares 1 and 7 lie in {x ≥ 0}; squares 0 and 3 lie in {y ≥ 0}; squares 6 and 9 lie in {y ≤ L}; squares 22 and 24 lie in {x ≤ L}.
- (D) Disjoint interiors for the 14 pairs (A_κ, B_κ), (B_κ, T_κ), (T_κ, Z) for the four corners, and (C_κ, B_κ) for the two east corners. In indices: 0–1, 3–4, 6–7, 9–10, 1–12, 4–16, 7–14, 10–18, 12–15, 16–15, 14–15, 18–15, 22–4, 24–10.

**Corner frames.** For a corner κ let ρ_κ be the reflection of the container that moves the corner κ to the origin: ρ_SW(x, y) = (x, y), ρ_SE(x, y) = (L − x, y), ρ_NW(x, y) = (x, L − y), ρ_NE(x, y) = (L − x, L − y). I write (X, Y) for the coordinates after the reflection and call them the frame of κ. A reflection in one axis maps Q(c, θ) to Q(ρ_κ c, −θ), and the reflection in both axes maps it to Q(ρ_κ c, θ). In the frame of κ the container corner is the origin, the walls through it are {X = 0} and {Y = 0}, and conditions (W) read: A_κ ⊂ {Y ≥ 0}; B_κ ⊂ {X ≥ 0} if κ is a west corner; C_κ ⊂ {X ≥ 0} if κ is an east corner.

All of the following objects are defined in the frame of κ; the index κ is dropped when one corner is discussed. Two unit vectors are the same in every frame:

  w₀ = (1, 1)/√2 = e(π/4),  w₀⊥ = (−1, 1)/√2 = f(π/4).

- B = Q(b, β) with the representative β ∈ (−π/4, π/4]. I write e = e(β), f = f(β). The **apex** of B is the vertex p = b + (e + f)/2, the vertex of B that points to the middle of the container.
- A = Q(a_A, β_A) with β_A ∈ (−π/4, π/4], and γ = β − β_A.
- C = Q(c, β_C) with β_C ∈ (−π/4, π/4], and γ′ = β − β_C (east corners only).
- Z = Q(z, π/4 + φ_κ) with the representative φ_κ ∈ (−π/4, π/4]. If the angle of Z in the original coordinates is π/4 + φ, then φ_κ = φ in the frames of SW and NE and φ_κ = −φ in the frames of SE and NW.
- T = Q(c_T, π/4 + ψ) with the representative ψ ∈ (−π/4, π/4].
- a = (p − z)·w₀⊥, the signed distance from the centre of Z to the line through the apex with direction w₀.

In the catalogue position, in the frame of every corner, β = β_A = β_C = φ_κ = ψ = 0, the apex is p = (m, 2), the centres are a_A = (m − 1/2, 1/2), c = (1/2, 3/2), z − p = (3/2) w₀ − (√2/4) w₀⊥ and c_T − p = (1/2) w₀ − (√2/4) w₀⊥. In particular a = √2/4 at every corner.

**Three lines per corner.** In the frame of κ, for parameters s, s′ ∈ [0, 1]:

- the diagonal line Λ = { p + r w₀ : r ∈ ℝ }, through the apex, with the fixed direction of the catalogue diagonal;
- the vertical line Λᵛ(s) = { p − s e − r f : r ∈ ℝ }, parallel to the edges of B that are parallel to f, at distance s from the apex;
- the horizontal line Λʰ(s′) = { p − s′ f − r e : r ∈ ℝ }, parallel to the edges of B that are parallel to e, at distance s′ from the apex.

**Slide family.** The catalogue position is x⁰. Ten squares have a slide direction: the corner squares along their wall, 0: (1, 0), 3: (−1, 0), 6: (1, 0), 9: (−1, 0); the column squares along the wall x = L, 22: (0, 1), 24: (0, −1); the arms along the edge they share with Z, 12: (−1, 1)/√2, 18: (1, −1)/√2, 14: (−1, −1)/√2, 16: (1, 1)/√2. The signs are chosen so that positive slides are the ones that occur in the family of optimal packings sampled by the first agent (corner squares up to 0.293, column squares up to 0.621, arms up to 0.207). For t ∈ ℝ¹⁰ the configuration x⁰ + t·d translates each sliding square i by t_i d_i. The five squares 1, 4, 7, 10, 15 do not slide.

## 2. Two facts about chords

**Lemma A (a line that traverses a square).** Let Q = Q(c, θ), let γ ∈ (−π/4, π/4) and let ℓ be a line with direction f(θ + γ) whose distance from c is h. If

  h < (cos γ − |sin γ|)/2,

then ℓ ∩ Q is a segment of length sec γ; its end points lie on the two edges of Q that are parallel to e(θ); its midpoint is the point of ℓ on the line c + ℝ e(θ); and every point of the segment other than its end points is an interior point of Q. I say that ℓ **traverses** Q. The same holds with the roles of e(θ) and f(θ) exchanged.

*Proof.* Write the points of ℓ as c + (x* − r sin γ) e(θ) + (r cos γ) f(θ), r ∈ ℝ, where c + x* e(θ) is the point of ℓ on the line c + ℝ e(θ). The distance from c to ℓ is h = |x*| cos γ. The f-coordinate r cos γ lies in [−1/2, 1/2] exactly for |r| ≤ sec γ/2. For these r the e-coordinate satisfies |x* − r sin γ| ≤ |x*| + |tan γ|/2 = (h + |sin γ|/2)/cos γ < 1/2 by the hypothesis. Hence ℓ ∩ Q = { |r| ≤ sec γ/2 }, a segment of length sec γ with midpoint r = 0, its end points have f-coordinate ±1/2, and for |r| < sec γ/2 both coordinates are smaller than 1/2 in absolute value. ∎

**Lemma B (chords of two squares).** Let Q and Q′ be squares with disjoint interiors and let ℓ be a line that traverses both. Then the two chords ℓ ∩ Q and ℓ ∩ Q′ have disjoint relative interiors. Consequently, if the midpoint of ℓ ∩ Q precedes the midpoint of ℓ ∩ Q′ in an orientation of ℓ, then the last point of ℓ ∩ Q precedes or equals the first point of ℓ ∩ Q′. Likewise, if a point q of ℓ is not an interior point of Q and precedes the midpoint of ℓ ∩ Q, then q precedes or equals the first point of ℓ ∩ Q.

*Proof.* By Lemma A the relative interior of each chord consists of interior points of the square. The interiors are disjoint, so the two open chords are disjoint intervals of ℓ; two disjoint open intervals are ordered as their midpoints are. The last statement is the same argument for a point and an open interval. ∎

## 3. Theorem 1 (Core Lemma)

**Hypotheses.** Let the 15 core squares satisfy (W) and (D) for some L > 0. For each corner κ, in the frame of κ and with the notation of Section 1, assume:

- **(H1) the diagonal line traverses the arm and the centre square, in this order.**
 (a) 0 < (p − z)·w₀⊥ < (cos φ − |sin φ|)/2;
 (b) |(p − c_T)·w₀⊥| < (cos ψ − |sin ψ|)/2;
 (c) 0 < (c_T − p)·e(π/4 + ψ) / cos ψ < (z − p)·e(π/4 + φ_κ) / cos φ.
- **(H2) some vertical line traverses the corner square below B.** There is s ∈ (0, 1) with
 (a) |(b − a_A)·e + 1/2 − s| < (cos γ − |sin γ|)/2;
 (b) (b − a_A)·f(β_A) + (1/2 − s) sin γ > 0.
- **(H3) at an east corner, some horizontal line traverses the column square beside B.** There is s′ ∈ (0, 1) with
 (a) |(b − c)·f + 1/2 − s′| < (cos γ′ − |sin γ′|)/2;
 (b) (b − c)·e(β_C) − (1/2 − s′) sin γ′ > 0.
 At a west corner s′ is any number in [0, 1].
- **(G) the gain condition.** With s, s′ as in (H2), (H3),
 sin β · (s − s′) ≥ (m + 2)(1 − cos β).

The quantities in (H1a), (H1b), (H2a), (H3a) are the distances from the centre of Z, T, A, C to the line Λ, Λ, Λᵛ(s), Λʰ(s′) respectively, so these four conditions are the hypothesis of Lemma A; (H1a) says in addition that Λ passes on the side of z on which it passes in the catalogue position. The two quotients in (H1c) are the parameters r_T and r_Z of the midpoints of the chords of T and Z on Λ, and (H2b), (H3b) fix the order of the chords on the other two lines. Condition (G) holds trivially when β = 0; when β ≠ 0 it says that s − s′ has the sign of β and exceeds (m + 2) tan(|β|/2) in absolute value. None of the hypotheses involves L. All of them are strict inequalities between explicit functions of the poses of at most three squares, except (G), which is not strict.

**Theorem 1.** Under these hypotheses, for each of the two pairs of opposite corners {κ, κ̄} = {SW, NE} and {SE, NW},

  L ≥ 7/2 + [ sec φ + sec ψ_κ + sec ψ_κ̄ + (a_κ + a_κ̄) tan φ_κ ] / √2 + (g_κ + g_κ̄)/2,

where a_κ = (p_κ − z_κ)·w₀⊥ > 0, g_κ = sin β_κ (s_κ − s′_κ) − (m_κ + 2)(1 − cos β_κ) ≥ 0 is the slack in (G), and φ_κ = φ for {SW, NE} and φ_κ = −φ for {SE, NW}. Consequently, with a = min(a_SW + a_NE, a_SE + a_NW) > 0,

  L ≥ U + [ (sec φ − 1) + a |tan φ| ] / √2 ≥ U.

## 4. Proof of Theorem 1

Fix a corner κ and work in its frame.

**Step 1: the diagonal chain gives (z − p)·w₀ ≥ sec ψ + (sec φ)/2 + a tan φ_κ.** The line Λ = {p + r w₀} has direction w₀ = e(π/4). The arm T = Q(c_T, π/4 + ψ) has the axis e(π/4 + ψ), which makes the angle ψ with w₀, and the distance from c_T to Λ is |(p − c_T)·w₀⊥|. By (H1b) and Lemma A (with the roles of e and f exchanged), Λ traverses T in a chord of length sec ψ whose midpoint is the point of Λ on the line c_T + ℝ f(π/4 + ψ), that is, the point with parameter r_T determined by (p + r_T w₀ − c_T)·e(π/4 + ψ) = 0. Since w₀·e(π/4 + ψ) = cos ψ, r_T = (c_T − p)·e(π/4 + ψ)/cos ψ. In the same way Z = Q(z, π/4 + φ_κ) has the axis e(π/4 + φ_κ), the distance from z to Λ is |(p − z)·w₀⊥| = a, and by (H1a) and Lemma A the line Λ traverses Z in a chord of length sec φ_κ = sec φ with midpoint parameter r_Z = (z − p)·e(π/4 + φ_κ)/cos φ. By (H1c), 0 < r_T < r_Z.

The squares T and Z have disjoint interiors, so by Lemma B the last point of Λ ∩ T precedes the first point of Λ ∩ Z: r_T + (sec ψ)/2 ≤ r_Z − (sec φ)/2. The apex p is a point of B, and B and T have disjoint interiors, so p is not an interior point of T (a neighbourhood of an interior point of T would contain interior points of B). The apex is the point r = 0 and precedes the midpoint of Λ ∩ T, so by Lemma B, 0 ≤ r_T − (sec ψ)/2. Adding the two inequalities, r_Z ≥ sec ψ + (sec φ)/2.

By Lemma A the midpoint of Λ ∩ Z lies on the line z + ℝ f(π/4 + φ_κ): p + r_Z w₀ = z + x* f(π/4 + φ_κ) for some real x*. Taking the scalar product with w₀⊥ = f(π/4) gives a = (p − z)·w₀⊥ = x* cos φ. Taking the scalar product with w₀ = e(π/4) and using f(π/4 + φ_κ)·e(π/4) = −sin φ_κ gives r_Z − (z − p)·w₀ = −x* sin φ_κ. Hence (z − p)·w₀ = r_Z + a tan φ_κ, and

  (z − p)·w₀ ≥ sec ψ + (sec φ)/2 + a tan φ_κ.  (1)

**Step 2: the vertical chain gives Y(p) ≥ s sin β + (1 + sec γ) cos β.** The point of Λᵛ(s) with parameter r is p − s e − r f = b + (1/2 − s) e + (1/2 − r) f. For 0 ≤ r ≤ 1 it lies in B, and for 0 < r < 1 it is an interior point of B because 0 < s < 1; so Λᵛ(s) ∩ B = {0 ≤ r ≤ 1} with midpoint r = 1/2, and the open chord consists of interior points of B. The direction of Λᵛ(s) is f = f(β_A + γ), and the distance from a_A to Λᵛ(s) is |(b − a_A)·e + 1/2 − s|. By (H2a) and Lemma A, Λᵛ(s) traverses A in a chord of length sec γ. Its midpoint is the point whose f(β_A)-coordinate relative to a_A vanishes. Since e·f(β_A) = sin γ and f·f(β_A) = cos γ, that coordinate is (b − a_A)·f(β_A) + (1/2 − s) sin γ + (1/2 − r) cos γ, which vanishes at

  r_A = 1/2 + [(b − a_A)·f(β_A) + (1/2 − s) sin γ]/cos γ > 1/2

by (H2b). The interiors of A and B are disjoint, so the open chords (r_A − (sec γ)/2, r_A + (sec γ)/2) and (0, 1) are disjoint, and since r_A > 1/2 this gives r_A − (sec γ)/2 ≥ 1. Hence the last point d of Λᵛ(s) ∩ A has parameter r_d = r_A + (sec γ)/2 ≥ 1 + sec γ. The point d lies in A ⊂ {Y ≥ 0}, and Y(p − s e − r f) = Y(p) − s sin β − r cos β with cos β > 0. Therefore

  Y(p) ≥ s sin β + r_d cos β ≥ s sin β + (1 + sec γ) cos β ≥ s sin β + 2 cos β.  (2)

**Step 3: the horizontal chain gives X(p) ≥ m cos β − s′ sin β.** At a west corner (m = 1) the vertices p − e and p − e − f of B lie in {X ≥ 0}, so X(p) ≥ cos β and X(p) ≥ cos β − sin β. A convex combination with weights 1 − s′ and s′ gives X(p) ≥ cos β − s′ sin β for every s′ ∈ [0, 1].

At an east corner (m = 2) the argument of Step 2 is repeated with e and f exchanged. The point of Λʰ(s′) with parameter r is b + (1/2 − r) e + (1/2 − s′) f; the chord in B is {0 ≤ r ≤ 1}; the distance from c to Λʰ(s′) is |(b − c)·f + 1/2 − s′|, so by (H3a) and Lemma A the line traverses C in a chord of length sec γ′; since e·e(β_C) = cos γ′ and f·e(β_C) = −sin γ′, its midpoint is at r_C = 1/2 + [(b − c)·e(β_C) − (1/2 − s′) sin γ′]/cos γ′ > 1/2 by (H3b); by Lemma B its last point has parameter at least 1 + sec γ′; that point lies in C ⊂ {X ≥ 0}, and X(p − s′ f − r e) = X(p) + s′ sin β − r cos β. Therefore X(p) ≥ (1 + sec γ′) cos β − s′ sin β. In both cases

  X(p) ≥ m cos β − s′ sin β.  (3)

**Step 4: one corner.** Adding (2) and (3) and dividing by √2,

  p·w₀ = (X(p) + Y(p))/√2 ≥ [ (m + 2) cos β + (s − s′) sin β ]/√2 = (m + 2 + g)/√2,  (4)

with g = sin β (s − s′) − (m + 2)(1 − cos β) ≥ 0 by (G). With (1),

  z·w₀ = (z − p)·w₀ + p·w₀ ≥ sec ψ + (sec φ)/2 + a tan φ_κ + (m + 2 + g)/√2.  (5)

Here z = ρ_κ(c_Z) is the centre of Z in the frame of κ.

**Step 5: two opposite corners.** Let κ and κ̄ be opposite corners. Then ρ_κ̄(c) = (L, L) − ρ_κ(c) for every point c, so z_κ·w₀ + z_κ̄·w₀ = (L, L)·w₀ = √2 L. The two frames differ by the reflection in both axes, so φ_κ̄ = φ_κ. One of the two corners is a west corner and the other an east corner, so (m_κ + 2) + (m_κ̄ + 2) = 7. Adding (5) for κ and κ̄,

  √2 L ≥ sec ψ_κ + sec ψ_κ̄ + sec φ + (a_κ + a_κ̄) tan φ_κ + (7 + g_κ + g_κ̄)/√2.

Dividing by √2 gives the first inequality of the theorem.

**Step 6: conclusion.** The numbers a_κ are positive by (H1a), sec ψ ≥ 1 and g ≥ 0. For the pair {SW, NE} the first inequality gives L ≥ 7/2 + [sec φ + 2 + (a_SW + a_NE) tan φ]/√2, and for the pair {SE, NW} it gives L ≥ 7/2 + [sec φ + 2 − (a_SE + a_NW) tan φ]/√2. One of the two terms ±tan φ equals |tan φ|, so L ≥ 7/2 + [sec φ + 2 + a |tan φ|]/√2 with a = min(a_SW + a_NE, a_SE + a_NW). Since 7/2 + 3/√2 = U, this is L ≥ U + [(sec φ − 1) + a |tan φ|]/√2 ≥ U. ∎

**Remarks.** (i) The proof uses each of the 14 pairs of (D) and each of the 8 wall conditions of (W) exactly once. (ii) For a rectangular container [0, L_x] × [0, L_y] the same proof gives L_x + L_y ≥ 2U + √2 [(sec φ − 1) + a |tan φ|]: in Step 5 one has z_κ·w₀ + z_κ̄·w₀ = (L_x + L_y)/√2. (iii) The identity behind the value of U is the one found by the first agent: each diagonal chain has length 3 across the plus, and the stacks contribute 3 unit widths horizontally and 4 vertically, so 2U − 7 = 3√2. A single diagonal chain gives L ≥ U ± (a_κ + a_κ̄)(tan φ)/√2 + …, which is below U for one sign of φ. The two chains together are needed because the centre square can rotate, and the rotation then costs a first-order amount: in the catalogue position a = √2/2 and the rate is 1/2 per radian, the value found numerically by the first agent. (iv) The first agent's first-order certificate puts the force lines along the edges of the inner squares (s = 0, s′ = 0). The proof above uses lines at a positive distance from those edges, chosen according to the sign of β; this is what makes the rotation of an inner square cost a first-order amount with an explicit constant. (v) The diagonal lines have a fixed direction. The same proof works with lines parallel to an axis of Z, but then the hypothesis that the line traverses Z involves the rotation of Z with the lever arm 3/2 instead of 1/2, and the region of Section 6 is smaller.

## 5. The equality case and the slide family

**Proposition 3.** Assume the hypotheses of Theorem 1, and assume that (G) holds strictly at every corner where β ≠ 0. If L = U, then the configuration is x⁰ + t·d for some slide vector t, that is: the five squares 1, 4, 7, 10, 15 are in their catalogue position for side U, all 15 squares have their catalogue angles, each corner square touches its wall and its inner square, each column square touches the wall x = U and its inner square, and each arm lies between the apex of its inner square and the edge of Z. Conversely, every configuration x⁰ + t·d satisfies (W) with L = U.

*Proof.* Let L = U. Step 6 forces (sec φ − 1) + a |tan φ| = 0 with a > 0, so φ = 0. Then the first inequality of the theorem, for both pairs, forces sec ψ_κ = 1 and g_κ = 0 at all four corners. Hence ψ_κ = 0, and β_κ = 0 because (G) is strict when β ≠ 0. Every inequality used on the way must be an equality. In (2) this gives sec γ = 1, so γ = 0 and A is axis-parallel, and r_d = 2 with Y(d) = 0, so A = [x, x + 1] × [0, 1] for some x in the frame of κ, and Y(p) = 2. In (3) it gives X(p) = m, and at an east corner γ′ = 0 and C = [0, 1] × [y, y + 1]. Thus B is the axis-parallel square with apex (m, 2) in the frame of κ, which is its catalogue position for side L = U. In (1) it gives (z_κ − p_κ)·w₀ = 3/2 at every corner; the equations for SW and SE determine the centre of Z, and the catalogue centre satisfies them. Finally equality in Step 1 gives r_T − 1/2 = 0 and r_T + 1/2 = r_Z − 1/2 with ψ = φ = 0, so the arm is the square of angle π/4 whose outer edge line passes through the apex and whose inner edge line is the edge line of Z; its position along that edge is not determined. This is the slide family. Conversely, a slide moves a corner square along its wall, a column square along the wall x = U and an arm along the edge of Z, so x⁰ + t·d satisfies (W) with L = U, and the wall conditions at y = U and x = U are tight for the squares 6, 9, 22, 24. ∎

Thus, inside the region of the lemma, the first agent's description of the optimal set is exact: five rigid squares, ten slides, and no other packing of the core with side U.

**Proposition 4 (the part of the slide family that the lemma covers).** Let t_A, t_C, t_T denote the slides of the corner square, the column square and the arm of a corner. The configuration x⁰ + t·d satisfies (H1)–(H3), and (H2), (H3), (G) remain satisfiable for all small rotations of the inner squares, if and only if at every corner

  −1 < t_A < 1,  −(2 − √2)/4 < t_T < (2 + √2)/4,  and at the east corners −1 < t_C < 1 and |t_A − t_C| < 1.

*Proof.* On the slide family all angles have their catalogue values, so γ = γ′ = ψ = φ = β = 0. (H1a) reads 0 < √2/4 < 1/2 and does not involve the slides, because the squares B and Z do not slide. A positive slide t_T moves the centre of the arm along w₀⊥ towards the diagonal line, so (H1b) reads |√2/4 − t_T| < 1/2, and (H1c) reads 0 < 1/2 < 3/2. In the frame of the corner, a_A = (m − 1/2 + t_A, 1/2) and c = (1/2, 3/2 + t_C), so (H2a) reads |1/2 − s − t_A| < 1/2 and (H3a) reads |1/2 − s′ − t_C| < 1/2; (H2b) and (H3b) read 1 > 0. Hence the admissible parameters are s ∈ (0, 1) ∩ (−t_A, 1 − t_A) and s′ ∈ (0, 1) ∩ (−t_C, 1 − t_C), which are non-empty exactly for |t_A| < 1 and |t_C| < 1. (G) holds at β = 0. For it to hold for small β of either sign with admissible parameters, s − s′ must take both signs on the admissible set: at a west corner s′ is free in [0, 1] and this is automatic; at an east corner it requires min(1, 1 − t_A) > max(0, −t_C) and min(1, 1 − t_C) > max(0, −t_A), which together with |t_A|, |t_C| < 1 is |t_A − t_C| < 1. ∎

The slides found in the optimal packings (t_A ≤ 0.293, t_C ≤ 0.621, 0 ≤ t_T ≤ 0.207) are well inside these ranges. The ranges are natural limits: at t_T = −(2 − √2)/4 or (2 + √2)/4 the apex of the inner square is at an end of the arm's edge, and at |t_A| = 1 or |t_C| = 1 the corner or column square no longer faces the inner square.

## 6. Theorem 2 (explicit regions)

**Neighbourhoods of the slide family.** Let T = T_A × T_C × T_T be intervals for the slides of the four corner squares, the two column squares and the four arms, and let ρ = (ρ_A, ρ_B, ρ_C, ρ_T, ρ_Z) and δ = (δ_A, δ_B, δ_C, δ_T, δ_Z) be tolerances by role. N(T, ρ, δ) is the set of core configurations for which there is a slide vector t with t_i ∈ T_role(i) such that every centre coordinate of every square i differs from that of x⁰ + t·d by at most ρ_role(i), and its angle differs from the catalogue angle by at most δ_role(i). The catalogue coordinates are those for side U; the set does not depend on L.

**Theorem 2.** For each row of Table 2, every configuration in N(T, ρ, δ) satisfies the hypotheses (H1), (H2), (H3) of Theorem 1 and satisfies (G) strictly whenever β ≠ 0. Consequently every such configuration that satisfies (W) and (D) for a side L has L ≥ U + [(sec φ − 1) + a |tan φ|]/√2 ≥ U, with L = U only on the slide family.

Table 2. Verified instances. T_fam is the range of slides that covers the family of optimal packings sampled by the first agent: corner squares in [0, 0.30], column squares in [0, 0.63], arms in [0, 0.21]. T_wide is corner squares in [−0.05, 0.50], column squares in [−0.05, 0.70], arms in [−0.05, 0.60]. "all" means the same tolerance for all five roles. The last column is the certified lower bound of a_κ on the region; twice this value bounds the coefficient a of |tan φ| in Theorem 1 from below.

| instance | slides T | ρ | δ (rad) | a_κ ≥ |
|---|---|---|---|---|
| reference_isotropic | {0} (catalogue position) | all 0.036 | all 0.036 | 0.226 |
| family_isotropic | T_fam | all 0.035 | all 0.035 | 0.229 |
| wide_isotropic | T_wide | all 0.0235 | all 0.0235 | 0.270 |
| family_rho_0.040 | T_fam | all 0.040 | all 0.027 | 0.221 |
| family_rho_0.010 | T_fam | all 0.010 | all 0.053 | 0.287 |
| family_rho_0.001 | T_fam | all 0.001 | all 0.0595 | 0.308 |
| family_delta_0.010 | T_fam | all 0.047 | all 0.010 | 0.213 |
| family_delta_0.001 | T_fam | all 0.051 | all 0.001 | 0.208 |
| family_rigid_0.010 | T_fam | B, Z: 0.010; A, C, T: 0.0645 | B, Z: 0.010; A, C, T: 0.0645 | 0.318 |
| family_rigid_0.005 | T_fam | B, Z: 0.005; A, C, T: 0.070 | B, Z: 0.005; A, C, T: 0.070 | 0.335 |
| family_rigid_0.001 | T_fam | B, Z: 0.001; A, C, T: 0.0745 | B, Z: 0.001; A, C, T: 0.0745 | 0.350 |

**Proof (computer-verified).** The program `verify_lemma.py` checks the hypotheses on each N(T, ρ, δ) as follows. The slide ranges are cut into pieces (16 for T_A and T_T, 32 for T_C). On each piece the two sides of (H1a)–(H1c), (H2a), (H2b), (H3a), (H3b) are enclosed by interval arithmetic in which every pose variable is replaced by its full range, and the program certifies that the enclosure of each quantity that must be positive is positive. (H1c) is checked in the equivalent form r_T cos ψ > 0 and (r_Z cos φ) cos ψ − (r_T cos ψ) cos φ > 0. For (H2) and (H3) the program uses two explicit values of each parameter on each piece: s₊ = 1 − (upper end of the A-slide piece) − μ and s₋ = max(0, −lower end) + μ; at east corners s′₊ = max(0, −lower end of the C-slide piece) + μ and s′₋ = 1 − (upper end) − μ; at west corners s′₊ = 0 and s′₋ = 1. The margin μ is listed in the certificate. The program verifies (H2a), (H2b) for both s₊ and s₋ and (H3a), (H3b) for both s′₊ and s′₋. For (G) it certifies

  s₊ − s′₊ > (m + 2) tan(δ_B/2) and s′₋ − s₋ > (m + 2) tan(δ_B/2).

Then for β > 0 the pair (s₊, s′₊) satisfies (G) strictly, because sin β · (s − s′) ≥ (m + 2)(1 − cos β) is equivalent to s − s′ ≥ (m + 2) tan(β/2) and tan(β/2) ≤ tan(δ_B/2); for β < 0 the pair (s₋, s′₋) does; for β = 0 either pair does. The closed forms that the program evaluates are the ones in the statement of Theorem 1, written in the original coordinates with the sign changes of the corner frame. The arithmetic is described in Section 8. The log `verify_lemma_log.txt` lists the certified lower bound of every class of inequality for every instance; all are positive. ∎

**What limits ρ and δ.** In the catalogue position the diagonal line through an apex passes at distance √2/4 = 0.3536 from the centre of Z and from the centre of the arm, while Lemma A needs a distance below 1/2. The slack is (2 − √2)/4 = 0.1464. To first order, (H1a) holds when √2(ρ_B + ρ_Z) + δ_B/√2 + δ_Z/2 < 0.1464 and (H1b) when √2(ρ_B + ρ_T) + δ_B/√2 + δ_T/2 < 0.1464. With equal tolerances both read 2.83 ρ + 1.21 δ < 0.1464, which gives ρ = δ = 0.0363; the verified value around the catalogue position is 0.036. The slack does not change along the slide family, because the squares B and Z do not slide and positive slides of the arms move the arm centre closer to the diagonal line. Over the whole family the verified value is 0.035, and there the binding conditions are (H2a), (H3a) and the second inequality of (G) for column slides near 0.63, where the contact between the column square and the inner square is only 0.37 long. The instances with tight tolerances on the rigid squares B and Z show that the sliding squares A, C, T can be allowed about 0.07.

The slack (2 − √2)/4 has a geometric meaning: at an arm slide of −(2 − √2)/4 against the family direction, the apex of the inner square reaches the end of the arm's edge and the contact changes type. Beyond that point the statement for the 15 squares is false: `verify_counterexample.py` checks in exact rational arithmetic a configuration with arm slide −0.15 that satisfies (W) and (D) and has U − L > 4.7 × 10⁻³, and a configuration within 0.1002 of the catalogue position in every coordinate with U − L > 1.1 × 10⁻³ (RESULTS.md, findings 9 and 10).

## 7. Use in an exclusion program

A branch-and-bound over poses can use the lemma in two ways. First, any box of poses that lies inside one of the sets N(T, ρ, δ) of Table 2 is closed by Theorem 2: no packing in it has side below U. Second, for a box of another shape the hypotheses of Theorem 1 can be verified directly, because they are at most nine strict inequalities per corner between explicit functions of the poses of at most three squares, plus the choice of s and s′ and the scalar condition (G). The function `check_instance` of `verify_lemma.py` does this for any product set of the form N(T, ρ, δ); it takes the slide ranges and the ten tolerances as rational numbers and returns the certified margins. The hypotheses involve only the 15 core squares, and only relative positions inside a corner and relative to Z, so the eleven other squares and the value of L play no role. If a box contains both configurations that satisfy the hypotheses and configurations that do not, it has to be split. The quantitative conclusion helps at the boundary: on the instances of Table 2 the coefficient a is at least 0.41, so a box on which the hypotheses hold and the centre square is rotated by at least φ₀ is excluded with margin 0.29 tan φ₀.

## 8. The verifier

`verify_lemma.py` imports only the Python standard library and no other file of this folder. Its arithmetic is the following.

- An interval is a pair of integers (lo, hi) that represents [lo/2¹⁰⁰, hi/2¹⁰⁰]. Addition is exact. Products and quotients are rounded down for lo and up for hi with integer floor and ceiling division. Rational inputs are converted with floor and ceiling.
- √2 is enclosed by ⌊√(2·2²⁰⁰)⌋ and that number plus one, with the integer square root; the program asserts the enclosure by squaring.
- sin and cos are evaluated at interval end points by their Taylor series in interval arithmetic. All arguments satisfy |x| ≤ 3/2; for such x the ratio x²/((k+1)(k+2)) of consecutive terms is below 1 from the second term on, and the terms alternate in sign, so the truncation error is at most the absolute value of the last term kept (the series is cut where that term is at most 4·2⁻¹⁰⁰), and this bound is added on both sides. On [−3/2, 3/2] ⊂ (−π/2, π/2) the sine is increasing and the cosine is increasing on the negative and decreasing on the positive part, which gives the enclosure over an interval from the end points (with upper bound 1 for cos when the interval contains 0). The number π is never used: the angle of a tilted square is written π/4 + φ and e(π/4 + φ) = ((cos φ − sin φ)/√2, (cos φ + sin φ)/√2).
- Before the instances the program runs a self-test of the arithmetic (sin² + cos² = 1 at six points, known 12-digit values of sin 1/2 and cos 1/2, (√2)² ∋ 2, 3·(1/3) ∋ 1) and it verifies in exact arithmetic over Q(√2) that the catalogue position attains equality in every inequality of the proof: apex at (m, 2) in every corner frame, (z − p)·w₀ = 3/2 and a = √2/4 at every corner, gaps 0 for the six axis-parallel flush pairs, the four arm contacts and the eight wall contacts, and U√2 = 3 + (7/2)√2.

The certificate file `region_certificate.json` is produced by `find_region.py`, which searches for the tolerances in floating point. The verifier reads from it only the numbers that define each instance (slide ranges, tolerances, numbers of pieces, μ) and recomputes everything else.

## 9. What is proved, what is computer-verified, what is numerical

- Proved by hand, every step written out: Lemma A, Lemma B, Theorem 1 and its remarks, Proposition 3, Proposition 4.
- Computer-verified exactly (outward-rounded integer interval arithmetic and exact arithmetic over Q(√2)): Theorem 2 for the eleven instances of Table 2, and the equality case at the catalogue position. Also verified exactly, in rational arithmetic: two configurations of the core outside the region that satisfy (W) and (D) and have side below U.
- Numerical only: everything in the stress test (RESULTS.md), in particular the location of the first failure of the 15-square statement outside the region and the statement that no configuration with L < U was found inside it. The numerical checks of the individual steps of the proof (`explore_numeric.py`, `test_chords.py`, `stress_sample.py`) are consistency checks of the derivation and are not part of the proof.

## Addendum by the coordinator (26 Nov, 17:00): remarks of the outside review

An outside reviewer of another model family re-derived Theorem 1 on 26 November (report `REVIEW_ASTRA.md` in the repository) and confirmed the bound L >= U. It made four remarks, which I record without having re-derived them. None concerns a premise of the lower bound for 26 squares.

1. Section 1, angle convention: for an axis-parallel centre square, a deviation represented by +pi/4 reflects to the same endpoint of the interval (-pi/4, pi/4], while the text gives -pi/4. Hypothesis (H1a) excludes this endpoint.
2. The statement speaks of twelve lines. In the written hypotheses ten lines require a traversal, because a west corner has no hypothesis (H3).
3. Proposition 3 uses a strict gain condition for nonzero beta that its opening summary does not state.
4. Proposition 4 passes from admissible parameters at zero rotation to nearby rotations without a boundary argument; at an east corner with t_A - t_C >= 1 and beta > 0 the traversal conditions and the gain condition cannot both hold.

The reviewer did not verify the eleven numerical regions of Theorem 2. The proof for 26 squares does not use them: the hypotheses of Theorem 1 are verified directly on every containment leaf.
