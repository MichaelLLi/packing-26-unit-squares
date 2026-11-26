import SqCheck.Fast
import Sq26Lean.Checker.Inner
import Sq26Lean.Checker.cluster
import Sq26Lean.Checker.State
import Sq26Lean.Checker.Header

/-!
Soundness of the checker, part H (helper 8): the cached checker accepts only what the reference
checker accepts.

`checkCertFast` (file `SqCheck/Fast.lean`) keeps caches next to the polygons and tests reason 4
with other arithmetic.  This file proves that an acceptance by `checkCertFast` implies an
acceptance by `checkCert`, so that the soundness theorem of the reference checker applies.
-/

namespace SqCheck

/-! ### Rational values of fractions and of facet normals at points -/

/-- The rational number denoted by a fraction. -/
def fast_q (m : Frac) : ℚ := (m.n : ℚ) / (m.d : ℚ)

/-- The rational value of `nu . p`, `nu` the normal of `f`, at the point denoted by `p`. -/
def fast_v (f : Facet) (p : Pt) : ℚ := (dotN f p : ℚ) / (p.d : ℚ)

theorem fast_cross (A B N d1 d2 sd : ℤ) (h1 : 0 < d1) (h2 : 0 < d2) (h3 : 0 < sd) :
    (A * d2 - B * d1) * sd < N * (d1 * d2) ↔ (A : ℚ) / d1 - (B : ℚ) / d2 < (N : ℚ) / sd := by
  have h1' : (0 : ℚ) < d1 := by exact_mod_cast h1
  have h2' : (0 : ℚ) < d2 := by exact_mod_cast h2
  have h3' : (0 : ℚ) < sd := by exact_mod_cast h3
  rw [mul_comm B d1, div_sub_div _ _ h1'.ne' h2'.ne', div_lt_div_iff₀ (mul_pos h1' h2') h3']
  constructor
  · intro h; exact_mod_cast h
  · intro h; exact_mod_cast h

theorem fast_q_lt (a b : Frac) (ha : 0 < a.d) (hb : 0 < b.d) :
    a.n * b.d < b.n * a.d ↔ fast_q a < fast_q b := by
  have ha' : (0 : ℚ) < a.d := by exact_mod_cast ha
  have hb' : (0 : ℚ) < b.d := by exact_mod_cast hb
  unfold fast_q
  rw [div_lt_div_iff₀ ha' hb']
  constructor
  · intro h; exact_mod_cast h
  · intro h; exact_mod_cast h

theorem fast_q_sub (a b : Frac) (ha : 0 < a.d) (hb : 0 < b.d) :
    0 < (a.sub b).d ∧ fast_q (a.sub b) = fast_q a - fast_q b := by
  have ha' : (0 : ℚ) < a.d := by exact_mod_cast ha
  have hb' : (0 : ℚ) < b.d := by exact_mod_cast hb
  refine ⟨mul_pos ha hb, ?_⟩
  unfold fast_q Frac.sub
  rw [div_sub_div _ _ ha'.ne' hb'.ne']
  push_cast
  ring

theorem fast_q_reduce (a : Frac) (ha : 0 < a.d) :
    0 < a.reduce.d ∧ fast_q a.reduce = fast_q a := by
  unfold Frac.reduce
  simp only
  split_ifs with h
  · exact ⟨ha, rfl⟩
  · have hg0 : (0 : ℤ) < Int.ofNat (Nat.gcd a.n.natAbs a.d.natAbs) := by omega
    obtain ⟨n', hn⟩ : (Int.ofNat (Nat.gcd a.n.natAbs a.d.natAbs) : ℤ) ∣ a.n := by
      rw [Int.ofNat_eq_natCast]
      exact Int.natCast_dvd.2 (Nat.gcd_dvd_left _ _)
    obtain ⟨d', hd⟩ : (Int.ofNat (Nat.gcd a.n.natAbs a.d.natAbs) : ℤ) ∣ a.d := by
      rw [Int.ofNat_eq_natCast]
      exact Int.natCast_dvd.2 (Nat.gcd_dvd_right _ _)
    generalize Int.ofNat (Nat.gcd a.n.natAbs a.d.natAbs) = g at *
    have hd' : 0 < d' := by
      rw [hd] at ha
      by_contra hneg
      nlinarith
    have e1 : a.n / g = n' := by rw [hn]; exact Int.mul_ediv_cancel_left _ hg0.ne'
    have e2 : a.d / g = d' := by rw [hd]; exact Int.mul_ediv_cancel_left _ hg0.ne'
    refine ⟨by rw [e2]; exact hd', ?_⟩
    unfold fast_q
    simp only [e1, e2]
    rw [hn, hd]
    have hgq : (g : ℚ) ≠ 0 := by exact_mod_cast hg0.ne'
    push_cast
    rw [mul_div_mul_left _ _ hgq]

/-! ### `maxDot`, `minDot`: the result is the value at a listed vertex -/

theorem fast_fold_mem (f : Facet) (step : Frac → Pt → Frac)
    (hstep : ∀ m q, step m q = m ∨ step m q = ⟨dotN f q, q.d⟩) :
    ∀ (ps : List Pt) (m0 : Frac),
      ps.foldl step m0 = m0 ∨ ∃ q ∈ ps, ps.foldl step m0 = ⟨dotN f q, q.d⟩
  | [], m0 => Or.inl rfl
  | q :: ps, m0 => by
    rw [List.foldl_cons]
    rcases fast_fold_mem f step hstep ps (step m0 q) with h | ⟨q', hq', h⟩
    · rcases hstep m0 q with h' | h'
      · left; rw [h, h']
      · right; exact ⟨q, List.mem_cons_self, by rw [h, h']⟩
    · right; exact ⟨q', List.mem_cons_of_mem _ hq', h⟩

theorem fast_maxDot_mem {f : Facet} {P : Poly} {m : Frac} (h : maxDot f P = some m) :
    ∃ q ∈ P, m = ⟨dotN f q, q.d⟩ := by
  cases P with
  | nil => cases h
  | cons p ps =>
    simp only [maxDot, Option.some.injEq] at h
    subst h
    rcases fast_fold_mem f
      (fun m q => let v := dotN f q; if m.n * q.d < v * m.d then ⟨v, q.d⟩ else m) (by
      intro m q
      dsimp only
      split_ifs
      · right; rfl
      · left; rfl) ps ⟨dotN f p, p.d⟩ with h | ⟨q, hq, h⟩
    · exact ⟨p, List.mem_cons_self, h⟩
    · exact ⟨q, List.mem_cons_of_mem _ hq, h⟩

theorem fast_minDot_mem {f : Facet} {P : Poly} {m : Frac} (h : minDot f P = some m) :
    ∃ q ∈ P, m = ⟨dotN f q, q.d⟩ := by
  cases P with
  | nil => cases h
  | cons p ps =>
    simp only [minDot, Option.some.injEq] at h
    subst h
    rcases fast_fold_mem f
      (fun m q => let v := dotN f q; if v * m.d < m.n * q.d then ⟨v, q.d⟩ else m) (by
      intro m q
      dsimp only
      split_ifs
      · right; rfl
      · left; rfl) ps ⟨dotN f p, p.d⟩ with h | ⟨q, hq, h⟩
    · exact ⟨p, List.mem_cons_self, h⟩
    · exact ⟨q, List.mem_cons_of_mem _ hq, h⟩

theorem fast_maxDot_ne {f : Facet} {P : Poly} (h : P ≠ []) : ∃ m, maxDot f P = some m := by
  cases P with
  | nil => exact absurd rfl h
  | cons p ps => exact ⟨_, rfl⟩

/-- The support of a non-empty vertex list with positive denominators. -/
theorem fast_suppOf (f : Facet) (verts : List Pt) (hv : PosPoly verts) (hne : verts ≠ []) :
    ∃ s, maxDot f verts = some s ∧ 0 < s.d ∧ 0 < (suppOf verts f).d ∧
      fast_q (suppOf verts f) = fast_q s := by
  obtain ⟨s, hs⟩ := fast_maxDot_ne (f := f) hne
  obtain ⟨q, hq, rfl⟩ := fast_maxDot_mem hs
  have hd : 0 < (⟨dotN f q, q.d⟩ : Frac).d := hv q hq
  refine ⟨_, hs, hd, ?_⟩
  unfold suppOf
  rw [hs]
  exact fast_q_reduce _ hd

theorem fast_suppOf_pos (f : Facet) (verts : List Pt) (hv : PosPoly verts) :
    0 < (suppOf verts f).d := by
  by_cases hne : verts = []
  · subst hne
    show 0 < (Frac.reduce ⟨0, 1⟩).d
    exact (fast_q_reduce _ (by norm_num)).1
  · obtain ⟨s, -, -, h, -⟩ := fast_suppOf f verts hv hne
    exact h

/-! ### Common denominator -/

theorem fast_commonDen_fold : ∀ (P : Poly) (D0 : ℤ), 0 < D0 → PosPoly P →
    0 < P.foldl (fun D p => D / (Int.ofNat (Int.gcd D p.d)) * p.d) D0 ∧
    D0 ∣ P.foldl (fun D p => D / (Int.ofNat (Int.gcd D p.d)) * p.d) D0 ∧
    ∀ p ∈ P, p.d ∣ P.foldl (fun D p => D / (Int.ofNat (Int.gcd D p.d)) * p.d) D0
  | [], D0, h0, _ => ⟨h0, dvd_refl _, fun p hp => by cases hp⟩
  | p :: ps, D0, h0, hP => by
    have hp : 0 < p.d := hP p List.mem_cons_self
    obtain ⟨g, hgdef⟩ : ∃ g : ℤ, g = Int.ofNat (Int.gcd D0 p.d) := ⟨_, rfl⟩
    have hg1 : g ∣ D0 := by rw [hgdef]; exact Int.gcd_dvd_left _ _
    have hg2 : g ∣ p.d := by rw [hgdef]; exact Int.gcd_dvd_right _ _
    have hg0 : (0 : ℤ) ≤ g := by rw [hgdef]; exact Int.natCast_nonneg _
    have h1 : 0 < D0 / g * p.d := mul_pos (Int.ediv_pos_of_pos_of_dvd h0 hg0 hg1) hp
    have h2 : D0 ∣ D0 / g * p.d := by
      obtain ⟨k, hk⟩ := hg2
      refine ⟨k, ?_⟩
      calc D0 / g * p.d = D0 / g * (g * k) := congrArg _ hk
        _ = (D0 / g * g) * k := by ring
        _ = D0 * k := by rw [Int.ediv_mul_cancel hg1]
    have ih := fast_commonDen_fold ps (D0 / g * p.d) h1
      (fun q hq => hP q (List.mem_cons_of_mem _ hq))
    rw [hgdef] at ih h2
    refine ⟨ih.1, dvd_trans h2 ih.2.1, ?_⟩
    intro q hq
    rcases List.mem_cons.1 hq with rfl | hq'
    · exact dvd_trans (dvd_mul_left _ _) ih.2.1
    · exact ih.2.2 q hq'

theorem fast_commonDen (P : Poly) (hP : PosPoly P) :
    0 < commonDen P ∧ ∀ p ∈ P, p.d ∣ commonDen P :=
  ⟨(fast_commonDen_fold P 1 one_pos hP).1, (fast_commonDen_fold P 1 one_pos hP).2.2⟩

theorem fast_v_common (f : Facet) (q : Pt) (D : ℤ) (hq : 0 < q.d) (hD : 0 < D) (hdvd : q.d ∣ D) :
    fast_v f q = ((f.nx * (q.x * (D / q.d)) + f.ny * (q.y * (D / q.d)) : ℤ) : ℚ) / D := by
  obtain ⟨k, rfl⟩ := hdvd
  rw [Int.mul_ediv_cancel_left _ hq.ne']
  have hq' : (q.d : ℚ) ≠ 0 := by exact_mod_cast hq.ne'
  have hk : (k : ℚ) ≠ 0 := by
    have : k ≠ 0 := by rintro rfl; simp at hD
    exact_mod_cast this
  unfold fast_v dotN
  push_cast
  field_simp

theorem fast_v_rot2 (f : Facet) (q : Pt) : fast_v f.rot.rot q = - fast_v f q := by
  unfold fast_v dotN Facet.rot
  push_cast
  ring

/-! ### `extOf`, `max12`, `min12` -/

def fast_extStep (f : Facet) (e : Ext) (q : Pt) : Ext :=
  let a := f.nx * q.x + f.ny * q.y
  let b := f.nx * q.y - f.ny * q.x
  ⟨if e.amax < a then a else e.amax, if a < e.amin then a else e.amin,
   if e.bmax < b then b else e.bmax, if b < e.bmin then b else e.bmin⟩

theorem fast_ext_fold (f : Facet) : ∀ (ps : List Pt) (e0 : Ext),
    (e0.amax ≤ (ps.foldl (fast_extStep f) e0).amax ∧ (ps.foldl (fast_extStep f) e0).amin ≤ e0.amin ∧
      e0.bmax ≤ (ps.foldl (fast_extStep f) e0).bmax ∧
      (ps.foldl (fast_extStep f) e0).bmin ≤ e0.bmin) ∧
    ∀ q ∈ ps, f.nx * q.x + f.ny * q.y ≤ (ps.foldl (fast_extStep f) e0).amax ∧
      (ps.foldl (fast_extStep f) e0).amin ≤ f.nx * q.x + f.ny * q.y ∧
      f.nx * q.y - f.ny * q.x ≤ (ps.foldl (fast_extStep f) e0).bmax ∧
      (ps.foldl (fast_extStep f) e0).bmin ≤ f.nx * q.y - f.ny * q.x
  | [], e0 => ⟨⟨le_refl _, le_refl _, le_refl _, le_refl _⟩, fun q hq => by cases hq⟩
  | p :: ps, e0 => by
    obtain ⟨⟨h1, h2, h3, h4⟩, h5⟩ := fast_ext_fold f ps (fast_extStep f e0 p)
    have s1 : e0.amax ≤ (fast_extStep f e0 p).amax ∧
        f.nx * p.x + f.ny * p.y ≤ (fast_extStep f e0 p).amax := by
      unfold fast_extStep; dsimp only; split_ifs <;> constructor <;> linarith
    have s2 : (fast_extStep f e0 p).amin ≤ e0.amin ∧
        (fast_extStep f e0 p).amin ≤ f.nx * p.x + f.ny * p.y := by
      unfold fast_extStep; dsimp only; split_ifs <;> constructor <;> linarith
    have s3 : e0.bmax ≤ (fast_extStep f e0 p).bmax ∧
        f.nx * p.y - f.ny * p.x ≤ (fast_extStep f e0 p).bmax := by
      unfold fast_extStep; dsimp only; split_ifs <;> constructor <;> linarith
    have s4 : (fast_extStep f e0 p).bmin ≤ e0.bmin ∧
        (fast_extStep f e0 p).bmin ≤ f.nx * p.y - f.ny * p.x := by
      unfold fast_extStep; dsimp only; split_ifs <;> constructor <;> linarith
    rw [List.foldl_cons]
    refine ⟨⟨by linarith [s1.1], by linarith [s2.1], by linarith [s3.1], by linarith [s4.1]⟩, ?_⟩
    intro q hq
    rcases List.mem_cons.1 hq with rfl | hq'
    · exact ⟨by linarith [s1.2], by linarith [s2.2], by linarith [s3.2], by linarith [s4.2]⟩
    · exact h5 q hq'

theorem fast_extOf (f : Facet) (pts : List Pt) : ∀ q ∈ pts,
    f.nx * q.x + f.ny * q.y ≤ (extOf f pts).amax ∧ (extOf f pts).amin ≤ f.nx * q.x + f.ny * q.y ∧
    f.nx * q.y - f.ny * q.x ≤ (extOf f pts).bmax ∧
    (extOf f pts).bmin ≤ f.nx * q.y - f.ny * q.x := by
  cases pts with
  | nil => intro q hq; cases hq
  | cons p ps =>
    have e : extOf f (p :: ps) = ps.foldl (fast_extStep f)
        ⟨f.nx * p.x + f.ny * p.y, f.nx * p.x + f.ny * p.y,
         f.nx * p.y - f.ny * p.x, f.nx * p.y - f.ny * p.x⟩ := rfl
    rw [e]
    obtain ⟨⟨h1, h2, h3, h4⟩, h5⟩ := fast_ext_fold f ps
      ⟨f.nx * p.x + f.ny * p.y, f.nx * p.x + f.ny * p.y,
       f.nx * p.y - f.ny * p.x, f.nx * p.y - f.ny * p.x⟩
    intro q hq
    rcases List.mem_cons.1 hq with rfl | hq'
    · exact ⟨h1, h2, h3, h4⟩
    · exact h5 q hq'

/-- `m` has a positive denominator and bounds `nu . p` on `P` from above. -/
def fast_ub (P : Poly) (f : Facet) (m : Frac) : Prop := 0 < m.d ∧ ∀ q ∈ P, fast_v f q ≤ fast_q m

/-- `m` has a positive denominator and bounds `nu . p` on `P` from below. -/
def fast_lb (P : Poly) (f : Facet) (m : Frac) : Prop := 0 < m.d ∧ ∀ q ∈ P, fast_q m ≤ fast_v f q

theorem fast_ext_bounds (f : Facet) (P : Poly) (hP : PosPoly P) :
    fast_ub P f ⟨(extOf f (toCommon P).pts).amax, (toCommon P).den⟩ ∧
    fast_lb P f ⟨(extOf f (toCommon P).pts).amin, (toCommon P).den⟩ ∧
    fast_ub P f.rot ⟨(extOf f (toCommon P).pts).bmax, (toCommon P).den⟩ ∧
    fast_lb P f.rot ⟨(extOf f (toCommon P).pts).bmin, (toCommon P).den⟩ ∧
    fast_ub P f.rot.rot ⟨-(extOf f (toCommon P).pts).amin, (toCommon P).den⟩ ∧
    fast_lb P f.rot.rot ⟨-(extOf f (toCommon P).pts).amax, (toCommon P).den⟩ ∧
    fast_ub P f.rot.rot.rot ⟨-(extOf f (toCommon P).pts).bmin, (toCommon P).den⟩ ∧
    fast_lb P f.rot.rot.rot ⟨-(extOf f (toCommon P).pts).bmax, (toCommon P).den⟩ := by
  obtain ⟨hD, hdvd⟩ := fast_commonDen P hP
  have hden : (toCommon P).den = commonDen P := rfl
  have hD' : (0 : ℚ) < (commonDen P : ℚ) := by exact_mod_cast hD
  have key : ∀ q ∈ P,
      fast_v f q ≤ ((extOf f (toCommon P).pts).amax : ℚ) / (commonDen P : ℚ) ∧
      ((extOf f (toCommon P).pts).amin : ℚ) / (commonDen P : ℚ) ≤ fast_v f q ∧
      fast_v f.rot q ≤ ((extOf f (toCommon P).pts).bmax : ℚ) / (commonDen P : ℚ) ∧
      ((extOf f (toCommon P).pts).bmin : ℚ) / (commonDen P : ℚ) ≤ fast_v f.rot q := by
    intro q hq
    have hqd : 0 < q.d := hP q hq
    have hmem : (⟨q.x * (commonDen P / q.d), q.y * (commonDen P / q.d), commonDen P⟩ : Pt)
        ∈ (toCommon P).pts := List.mem_map.2 ⟨q, hq, rfl⟩
    obtain ⟨b1, b2, b3, b4⟩ := fast_extOf f _ _ hmem
    dsimp only at b1 b2 b3 b4
    have e1 := fast_v_common f q (commonDen P) hqd hD (hdvd q hq)
    have e2 := fast_v_common f.rot q (commonDen P) hqd hD (hdvd q hq)
    have e3 : f.rot.nx * (q.x * (commonDen P / q.d)) + f.rot.ny * (q.y * (commonDen P / q.d))
        = f.nx * (q.y * (commonDen P / q.d)) - f.ny * (q.x * (commonDen P / q.d)) := by
      show -f.ny * (q.x * (commonDen P / q.d)) + f.nx * (q.y * (commonDen P / q.d)) = _
      ring
    rw [e3] at e2
    rw [e1, e2]
    refine ⟨(div_le_div_iff_of_pos_right hD').2 (by exact_mod_cast b1),
      (div_le_div_iff_of_pos_right hD').2 (by exact_mod_cast b2),
      (div_le_div_iff_of_pos_right hD').2 (by exact_mod_cast b3),
      (div_le_div_iff_of_pos_right hD').2 (by exact_mod_cast b4)⟩
  have hneg : ∀ n : ℤ, fast_q ⟨-n, (toCommon P).den⟩ = -((n : ℚ) / (commonDen P : ℚ)) := by
    intro n
    unfold fast_q
    rw [hden]
    push_cast
    exact neg_div _ _
  have hpos : ∀ n : ℤ, fast_q ⟨n, (toCommon P).den⟩ = (n : ℚ) / (commonDen P : ℚ) := fun n => rfl
  refine ⟨⟨hD, fun q hq => ?_⟩, ⟨hD, fun q hq => ?_⟩, ⟨hD, fun q hq => ?_⟩, ⟨hD, fun q hq => ?_⟩,
    ⟨hD, fun q hq => ?_⟩, ⟨hD, fun q hq => ?_⟩, ⟨hD, fun q hq => ?_⟩, ⟨hD, fun q hq => ?_⟩⟩
  · rw [hpos]; exact (key q hq).1
  · rw [hpos]; exact (key q hq).2.1
  · rw [hpos]; exact (key q hq).2.2.1
  · rw [hpos]; exact (key q hq).2.2.2
  · rw [hneg, fast_v_rot2]; exact neg_le_neg (key q hq).2.1
  · rw [hneg, fast_v_rot2]; exact neg_le_neg (key q hq).1
  · rw [hneg, fast_v_rot2]; exact neg_le_neg (key q hq).2.2.2
  · rw [hneg, fast_v_rot2]; exact neg_le_neg (key q hq).2.2.1

theorem fast_forall2_map {α β γ : Type} (R : β → γ → Prop) (g : α → β) (h : α → γ) :
    ∀ l : List α, (∀ x ∈ l, R (g x) (h x)) → List.Forall₂ R (l.map g) (l.map h)
  | [], _ => List.Forall₂.nil
  | x :: l, H => List.Forall₂.cons (H x List.mem_cons_self)
      (fast_forall2_map R g h l fun y hy => H y (List.mem_cons_of_mem _ hy))

theorem fast_forall2_map_right {β γ : Type} (R : β → γ → Prop) (h : β → γ) :
    ∀ l : List β, (∀ x ∈ l, R x (h x)) → List.Forall₂ R l (l.map h)
  | [], _ => List.Forall₂.nil
  | x :: l, H => List.Forall₂.cons (H x List.mem_cons_self)
      (fast_forall2_map_right R h l fun y hy => H y (List.mem_cons_of_mem _ hy))

theorem fast_forall2_append {β γ : Type} (R : β → γ → Prop) {l1 l3 : List β} {l2 l4 : List γ}
    (h1 : List.Forall₂ R l1 l2) (h2 : List.Forall₂ R l3 l4) :
    List.Forall₂ R (l1 ++ l3) (l2 ++ l4) := by
  induction h1 with
  | nil => exact h2
  | cons h _ ih => exact List.Forall₂.cons h ih

theorem fast_forall2_get {β γ : Type} (R : β → γ → Prop) {l1 : List β} {l2 : List γ}
    (h : List.Forall₂ R l1 l2) :
    ∀ (i : Nat) (a : β) (b : γ), l1[i]? = some a → l2[i]? = some b → R a b := by
  induction h with
  | nil => intro i a b ha; simp at ha
  | cons h _ ih =>
    intro i a b ha hb
    cases i with
    | zero =>
      simp only [List.getElem?_cons_zero, Option.some.injEq] at ha hb
      subst ha; subst hb; exact h
    | succ i =>
      simp only [List.getElem?_cons_succ] at ha hb
      exact ih i a b ha hb

/-- The list of 12 facets made of 3 base facets and their quarter turns. -/
def fast_rot4 (b0 : List Facet) : List Facet :=
  b0 ++ b0.map Facet.rot ++ (b0.map Facet.rot).map Facet.rot
    ++ ((b0.map Facet.rot).map Facet.rot).map Facet.rot

theorem fast_max12 (b0 : List Facet) (P : Poly) (hP : PosPoly P) :
    List.Forall₂ (fast_ub P) (fast_rot4 b0) (max12 b0 (toCommon P)) := by
  unfold fast_rot4 max12
  simp only [List.map_map]
  refine fast_forall2_append _ (fast_forall2_append _ (fast_forall2_append _ ?_ ?_) ?_) ?_
  · exact fast_forall2_map_right _ _ b0 fun f _ => (fast_ext_bounds f P hP).1
  · exact fast_forall2_map _ _ _ b0 fun f _ => (fast_ext_bounds f P hP).2.2.1
  · exact fast_forall2_map _ _ _ b0 fun f _ => (fast_ext_bounds f P hP).2.2.2.2.1
  · exact fast_forall2_map _ _ _ b0 fun f _ => (fast_ext_bounds f P hP).2.2.2.2.2.2.1

theorem fast_min12 (b0 : List Facet) (P : Poly) (hP : PosPoly P) :
    List.Forall₂ (fast_lb P) (fast_rot4 b0) (min12 b0 (toCommon P)) := by
  unfold fast_rot4 min12
  simp only [List.map_map]
  refine fast_forall2_append _ (fast_forall2_append _ (fast_forall2_append _ ?_ ?_) ?_) ?_
  · exact fast_forall2_map_right _ _ b0 fun f _ => (fast_ext_bounds f P hP).2.1
  · exact fast_forall2_map _ _ _ b0 fun f _ => (fast_ext_bounds f P hP).2.2.2.1
  · exact fast_forall2_map _ _ _ b0 fun f _ => (fast_ext_bounds f P hP).2.2.2.2.2.1
  · exact fast_forall2_map _ _ _ b0 fun f _ => (fast_ext_bounds f P hP).2.2.2.2.2.2.2

theorem fast_facetsEq : ∀ (l1 l2 : List Facet), facetsEq l1 l2 = true → l1 = l2
  | [], [], _ => rfl
  | [], _ :: _, h => by simp [facetsEq] at h
  | _ :: _, [], h => by simp [facetsEq] at h
  | f :: fs, g :: gs, h => by
    simp only [facetsEq, facetEq, Bool.and_eq_true, beq_iff_eq] at h
    obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
    rw [fast_facetsEq fs gs h4]
    cases f; cases g; simp_all

theorem fast_rotOk {facets : List Facet} (h : rotOk facets = true) :
    facets = fast_rot4 (facets.take 3) := by
  unfold rotOk at h
  simp only [Bool.and_eq_true] at h
  exact fast_facetsEq _ _ h.2

/-! ### The reference test of one facet of `pairFacets` -/

theorem fast_addSupp (f : Facet) (hf : 0 < f.h) (other : List Pt) (s : Frac)
    (hs : maxDot f other = some s) (hsd : 0 < s.d) :
    ∃ g : ℤ, 0 < g ∧ g * (addSupp other f).nx = f.nx * s.d ∧
      g * (addSupp other f).ny = f.ny * s.d ∧ g * (addSupp other f).h = f.h * s.d + s.n := by
  obtain ⟨q, -, hq⟩ := fast_maxDot_mem hs
  have hsn : s.n = f.nx * q.x + f.ny * q.y := by rw [hq]; rfl
  unfold addSupp
  rw [hs]
  dsimp only
  obtain ⟨d1, d2, d3⟩ := inner_gcd3_dvd (f.nx * s.d) (f.ny * s.d) (f.h * s.d + s.n)
  have hg0 : 0 ≤ gcd3 (f.nx * s.d) (f.ny * s.d) (f.h * s.d + s.n) := (gcd3_dvd _ _ _).1
  have hgne : gcd3 (f.nx * s.d) (f.ny * s.d) (f.h * s.d + s.n) ≠ 0 := by
    intro h0
    rw [h0] at d1 d2 d3
    have z1 := zero_dvd_iff.1 d1
    have z2 := zero_dvd_iff.1 d2
    have z3 := zero_dvd_iff.1 d3
    have n1 : f.nx = 0 := by
      rcases mul_eq_zero.1 z1 with h | h
      · exact h
      · omega
    have n2 : f.ny = 0 := by
      rcases mul_eq_zero.1 z2 with h | h
      · exact h
      · omega
    have z4 : f.h * s.d = 0 := by
      rw [hsn, n1, n2] at z3
      simpa using z3
    rcases mul_eq_zero.1 z4 with h | h <;> omega
  exact ⟨_, lt_of_le_of_ne hg0 (Ne.symm hgne), Int.mul_ediv_cancel' d1, Int.mul_ediv_cancel' d2,
    Int.mul_ediv_cancel' d3⟩

theorem fast_ref_test (f : Facet) (hf : 0 < f.h) (other Pb X : Poly) (s : Frac)
    (hs : maxDot f other = some s) (hsd : 0 < s.d) (hPb : PosPoly Pb) (hX : PosPoly X)
    (hlt : ∀ q ∈ Pb, ∀ w ∈ X, fast_v f q - fast_v f w < (f.h : ℚ) + fast_q s) :
    (match maxDot (addSupp other f) Pb, minDot (addSupp other f) X with
      | some mx, some mn =>
        decide (mx.n * mn.d - mn.n * mx.d < (addSupp other f).h * (mx.d * mn.d))
      | _, _ => true) = true := by
  obtain ⟨g, hg, e1, e2, e3⟩ := fast_addSupp f hf other s hs hsd
  generalize addSupp other f = F at *
  rcases hmx : maxDot F Pb with _ | mx
  · rfl
  rcases hmn : minDot F X with _ | mn
  · rfl
  obtain ⟨q, hq, rfl⟩ := fast_maxDot_mem hmx
  obtain ⟨w, hw, rfl⟩ := fast_minDot_mem hmn
  have hqd := hPb q hq
  have hwd := hX w hw
  simp only [decide_eq_true_eq]
  show dotN F q * w.d - dotN F w * q.d < F.h * (q.d * w.d)
  have h1 := hlt q hq w hw
  have e4 : (f.h : ℚ) + fast_q s = ((f.h * s.d + s.n : ℤ) : ℚ) / s.d := by
    have : (s.d : ℚ) ≠ 0 := by exact_mod_cast hsd.ne'
    unfold fast_q
    push_cast
    field_simp
  rw [e4] at h1
  unfold fast_v at h1
  have h2 := (fast_cross (dotN f q) (dotN f w) (f.h * s.d + s.n) q.d w.d s.d hqd hwd hsd).2 h1
  have h3 : g * (dotN F q * w.d - dotN F w * q.d) = (dotN f q * w.d - dotN f w * q.d) * s.d := by
    unfold dotN
    linear_combination (q.x * w.d - w.x * q.d) * e1 + (q.y * w.d - w.y * q.d) * e2
  have h4 : g * (F.h * (q.d * w.d)) = (f.h * s.d + s.n) * (q.d * w.d) := by
    linear_combination (q.d * w.d) * e3
  have h5 : g * (dotN F q * w.d - dotN F w * q.d) < g * (F.h * (q.d * w.d)) := by
    rw [h3, h4]; exact h2
  exact lt_of_mul_lt_mul_left h5 hg.le

/-! ### The fast tests, entry by entry -/

theorem fast_pairOwnOk_get : ∀ (fs : List Facet) (phs : List (Option Frac)) (mns : List Frac),
    pairOwnOk fs phs mns = true → ∀ (i : Nat) (f : Facet), fs[i]? = some f →
    ∃ ph mn, phs[i]? = some ph ∧ mns[i]? = some mn ∧
      ∀ p, ph = some p → p.n * mn.d - mn.n * p.d < f.h * (p.d * mn.d)
  | [], _, _, _ => fun i f hf => by simp at hf
  | f0 :: fs, [], _, h => by simp [pairOwnOk] at h
  | f0 :: fs, ph :: phs, [], h => by simp [pairOwnOk] at h
  | f0 :: fs, ph :: phs, mn :: mns, h => by
    simp only [pairOwnOk, Bool.and_eq_true] at h
    intro i f hf
    cases i with
    | zero =>
      simp only [List.getElem?_cons_zero, Option.some.injEq] at hf
      subst hf
      refine ⟨ph, mn, rfl, rfl, ?_⟩
      intro p hp
      subst hp
      simpa using h.1
    | succ i =>
      simp only [List.getElem?_cons_succ] at hf ⊢
      exact fast_pairOwnOk_get fs phs mns h.2 i f hf

theorem fast_pairPartnerOk_get : ∀ (Hs mxs mns : List Frac),
    pairPartnerOk Hs mxs mns = true → ∀ (i : Nat) (H : Frac), Hs[i]? = some H →
    ∃ mx mn, mxs[i]? = some mx ∧ mns[i]? = some mn ∧
      (mx.n * mn.d - mn.n * mx.d) * H.d < H.n * (mx.d * mn.d)
  | [], _, _, _ => fun i f hf => by simp at hf
  | H0 :: Hs, [], _, h => by simp [pairPartnerOk] at h
  | H0 :: Hs, mx :: mxs, [], h => by simp [pairPartnerOk] at h
  | H0 :: Hs, mx :: mxs, mn :: mns, h => by
    simp only [pairPartnerOk, Bool.and_eq_true, decide_eq_true_eq] at h
    intro i H hH
    cases i with
    | zero =>
      simp only [List.getElem?_cons_zero, Option.some.injEq] at hH
      subst hH
      exact ⟨mx, mn, rfl, rfl, h.1⟩
    | succ i =>
      simp only [List.getElem?_cons_succ] at hH ⊢
      exact fast_pairPartnerOk_get Hs mxs mns h.2 i H hH

theorem fast_phiStep_get (b : Nat) : ∀ (acc : List (Option Frac)) (ms : List Frac)
    (ss : List (Array Frac)) (i : Nat) (o' : Option Frac),
    (phiStep b acc ms ss)[i]? = some o' →
    ∃ o m s, acc[i]? = some o ∧ ms[i]? = some m ∧ ss[i]? = some s ∧
      (o = none → o' = some (m.sub (s.getD b ⟨0, 1⟩))) ∧
      (∀ w, o = some w → o' = if w.lt (m.sub (s.getD b ⟨0, 1⟩)) = true
        then some (m.sub (s.getD b ⟨0, 1⟩)) else some w)
  | [], _, _, i, o', h => by simp [phiStep] at h
  | a :: accs, [], _, i, o', h => by simp [phiStep] at h
  | a :: accs, m :: ms, [], i, o', h => by simp [phiStep] at h
  | a :: accs, m :: ms, s :: ss, i, o', h => by
    cases i with
    | zero =>
      simp only [phiStep, List.getElem?_cons_zero, Option.some.injEq] at h
      refine ⟨a, m, s, rfl, rfl, rfl, ?_, ?_⟩
      · rintro rfl
        exact h.symm
      · rintro w rfl
        exact h.symm
    | succ i =>
      simp only [phiStep, List.getElem?_cons_succ] at h ⊢
      exact fast_phiStep_get b accs ms ss i o' h

theorem fast_phi_entry (o o' : Option Frac) (v : Frac) (hv : 0 < v.d)
    (ho : ∀ w, o = some w → 0 < w.d) (h1 : o = none → o' = some v)
    (h2 : ∀ w, o = some w → o' = if w.lt v = true then some v else some w) :
    ∃ p, o' = some p ∧ 0 < p.d ∧ fast_q v ≤ fast_q p ∧ ∀ w, o = some w → fast_q w ≤ fast_q p := by
  cases o with
  | none => exact ⟨v, h1 rfl, hv, le_refl _, fun w hw => by cases hw⟩
  | some w =>
    have hw := ho w rfl
    have h2' := h2 w rfl
    by_cases hlt : w.lt v = true
    · simp only [hlt, ite_true] at h2'
      refine ⟨v, h2', hv, le_refl _, ?_⟩
      intro w' hw'
      injection hw' with hw'
      subst hw'
      have := (fast_q_lt _ v hw hv).1 (by simpa [Frac.lt] using hlt)
      exact this.le
    · simp only [hlt, Bool.false_eq_true, ite_false] at h2'
      refine ⟨w, h2', hw, ?_, ?_⟩
      · have : ¬ fast_q w < fast_q v := fun h =>
          hlt (by simpa [Frac.lt] using (fast_q_lt w v hw hv).2 h)
        exact not_lt.1 this
      · intro w' hw'
        injection hw' with hw'
        subst hw'
        exact le_refl _

/-- `o` is `some p` with `x ≤ p`. -/
def fast_ge (o : Option Frac) (x : ℚ) : Prop := ∃ p, o = some p ∧ x ≤ fast_q p

/-- A present entry has a positive denominator. -/
def fast_posO (o : Option Frac) : Prop := ∀ w, o = some w → 0 < w.d

/-- One step of the fold in `phiList`. -/
def fast_phiF (cells : Array Cell) (base : List Facet) (sup : List (Array Frac))
    (acc : List (Option Frac)) (b : Nat) : List (Option Frac) :=
  let c := cells.getD b emptyCell
  if c.poly.isEmpty then acc else phiStep b acc (max12 base c.cp.get) sup

theorem fast_phiF_entry (inner : Array Inner)
    (hinner : ∀ (b : Nat) (I : Inner), inner[b]? = some I → PosPoly I.verts) (cells : Array Cell)
    (hcells : ∀ (b : Nat) (c : Cell), cells[b]? = some c →
      c.cp.get = toCommon c.poly ∧ PosPoly c.poly)
    (base : List Facet) (acc : List (Option Frac)) (b : Nat)
    (hacc : ∀ (i : Nat) (o : Option Frac), acc[i]? = some o → fast_posO o) (i : Nat) (o' : Option Frac)
    (h : (fast_phiF cells base
      ((fast_rot4 base).map fun f => inner.map fun Ib => suppOf Ib.verts f) acc b)[i]? = some o') :
    ∃ o, acc[i]? = some o ∧ fast_posO o' ∧ (∀ x, fast_ge o x → fast_ge o' x) ∧
      ∀ c : Cell, cells[b]? = some c → c.poly ≠ [] → ∀ f, (fast_rot4 base)[i]? = some f → ∀ q ∈ c.poly,
        fast_ge o' (fast_v f q
          - fast_q ((inner.map fun Ib => suppOf Ib.verts f).getD b ⟨0, 1⟩)) := by
  unfold fast_phiF at h
  dsimp only at h
  rcases hc : cells[b]? with _ | c
  · have hget : cells.getD b emptyCell = emptyCell := by
      simp [Array.getD_eq_getD_getElem?, hc]
    rw [hget] at h
    have h' : acc[i]? = some o' := h
    exact ⟨o', h', hacc i o' h', fun x hx => hx, fun c hc' => by cases hc'⟩
  have hget : cells.getD b emptyCell = c := by
    simp [Array.getD_eq_getD_getElem?, hc]
  rw [hget] at h
  by_cases hemp : c.poly.isEmpty = true
  · simp only [hemp, ite_true] at h
    refine ⟨o', h, hacc i o' h, fun x hx => hx, ?_⟩
    intro c' hc' hne
    injection hc' with hc'
    subst hc'
    exact absurd (List.isEmpty_iff.1 hemp) hne
  · simp only [hemp, Bool.false_eq_true, ite_false] at h
    obtain ⟨hcp, hpos⟩ := hcells b c hc
    rw [hcp] at h
    obtain ⟨o, m, s, ho, hm, hs, h1, h2⟩ := fast_phiStep_get b _ _ _ i o' h
    rw [List.getElem?_map] at hs
    rcases hf : (fast_rot4 base)[i]? with _ | f
    · rw [hf] at hs; cases hs
    rw [hf] at hs
    simp only [Option.map_some, Option.some.injEq] at hs
    subst hs
    obtain ⟨hmd, hmub⟩ := fast_forall2_get _ (fast_max12 base c.poly hpos) i f m hf hm
    have hsd : 0 < ((inner.map fun Ib => suppOf Ib.verts f).getD b ⟨0, 1⟩).d := by
      rw [Array.getD_eq_getD_getElem?, Array.getElem?_map]
      rcases hI : inner[b]? with _ | I
      · exact one_pos
      · exact fast_suppOf_pos f I.verts (hinner b I hI)
    obtain ⟨hvd, hvq⟩ := fast_q_sub m _ hmd hsd
    obtain ⟨p, hp, hpd, hvp, hwp⟩ := fast_phi_entry o o' _ hvd (hacc i o ho) h1 h2
    refine ⟨o, ho, ?_, ?_, ?_⟩
    · intro w hw
      rw [hp] at hw
      injection hw with hw
      subst hw
      exact hpd
    · rintro x ⟨w, rfl, hxw⟩
      exact ⟨p, hp, le_trans hxw (hwp w rfl)⟩
    · intro c' hc' _ f' hf' q hq
      injection hc' with hc'
      subst hc'
      injection hf' with hf'
      subst hf'
      refine ⟨p, hp, ?_⟩
      rw [hvq] at hvp
      linarith [hmub q hq]

theorem fast_phi_fold (inner : Array Inner)
    (hinner : ∀ (b : Nat) (I : Inner), inner[b]? = some I → PosPoly I.verts) (cells : Array Cell)
    (hcells : ∀ (b : Nat) (c : Cell), cells[b]? = some c →
      c.cp.get = toCommon c.poly ∧ PosPoly c.poly)
    (base : List Facet) : ∀ (bs : List Nat) (acc : List (Option Frac)),
    (∀ (i : Nat) (o : Option Frac), acc[i]? = some o → fast_posO o) →
    ∀ (i : Nat) (o' : Option Frac),
    (bs.foldl (fast_phiF cells base
      ((fast_rot4 base).map fun f => inner.map fun Ib => suppOf Ib.verts f)) acc)[i]? = some o' →
    fast_posO o' ∧ ∃ o, acc[i]? = some o ∧ (∀ x, fast_ge o x → fast_ge o' x) ∧
      ∀ b ∈ bs, ∀ c : Cell, cells[b]? = some c → c.poly ≠ [] → ∀ f, (fast_rot4 base)[i]? = some f →
        ∀ q ∈ c.poly, fast_ge o' (fast_v f q
          - fast_q ((inner.map fun Ib => suppOf Ib.verts f).getD b ⟨0, 1⟩))
  | [], acc, hacc, i, o', h => ⟨hacc i o' h, o', h, fun x hx => hx, fun b hb => by cases hb⟩
  | b :: bs, acc, hacc, i, o', h => by
    rw [List.foldl_cons] at h
    have hacc1 : ∀ (i : Nat) (o : Option Frac), (fast_phiF cells base
        ((fast_rot4 base).map fun f => inner.map fun Ib => suppOf Ib.verts f) acc b)[i]? = some o →
        fast_posO o := by
      intro i o ho
      obtain ⟨_, _, hp, _⟩ := fast_phiF_entry inner hinner cells hcells base acc b hacc i o ho
      exact hp
    obtain ⟨hpos', o1, ho1, hmono1, hb1⟩ :=
      fast_phi_fold inner hinner cells hcells base bs _ hacc1 i o' h
    obtain ⟨o, ho, -, hmono, hb0⟩ :=
      fast_phiF_entry inner hinner cells hcells base acc b hacc i o1 ho1
    refine ⟨hpos', o, ho, fun x hx => hmono1 x (hmono x hx), ?_⟩
    intro b' hb' c hc hne f hf q hq
    rcases List.mem_cons.1 hb' with rfl | hb''
    · exact hmono1 _ (hb0 c hc hne f hf q hq)
    · exact hb1 b' hb'' c hc hne f hf q hq

theorem fast_phiList (inner : Array Inner)
    (hinner : ∀ (b : Nat) (I : Inner), inner[b]? = some I → PosPoly I.verts) (cells : Array Cell)
    (hcells : ∀ (b : Nat) (c : Cell), cells[b]? = some c →
      c.cp.get = toCommon c.poly ∧ PosPoly c.poly)
    (base : List Facet) (i : Nat) (ph : Option Frac)
    (h : (phiList cells base
      ((fast_rot4 base).map fun f => inner.map fun Ib => suppOf Ib.verts f))[i]? = some ph) :
    fast_posO ph ∧ ∀ (b : Nat) (c : Cell), cells[b]? = some c → c.poly ≠ [] → ∀ f,
      (fast_rot4 base)[i]? = some f → ∀ q ∈ c.poly, fast_ge ph (fast_v f q
        - fast_q ((inner.map fun Ib => suppOf Ib.verts f).getD b ⟨0, 1⟩)) := by
  have h' : ((List.range cells.size).foldl (fast_phiF cells base
      ((fast_rot4 base).map fun f => inner.map fun Ib => suppOf Ib.verts f))
      (((fast_rot4 base).map fun f => inner.map fun Ib => suppOf Ib.verts f).map
        fun _ => none))[i]? = some ph := h
  obtain ⟨hpos, o, -, -, hb⟩ := fast_phi_fold inner hinner cells hcells base _ _ (by
    intro i o ho w hw
    subst hw
    rw [List.getElem?_map] at ho
    rcases hx : (List.map (fun f => Array.map (fun Ib => suppOf Ib.verts f) inner)
        (fast_rot4 base))[i]? with _ | x
    · rw [hx] at ho; cases ho
    · rw [hx] at ho; cases ho) i ph h'
  refine ⟨hpos, fun b c hc => hb b (List.mem_range.2 ?_) c hc⟩
  by_contra hlt
  rw [Array.getElem?_eq_none (Nat.le_of_not_lt hlt)] at hc
  cases hc

/-! ### The state of the cached checker and its abstraction -/

theorem fast_getD_cases {α : Type} (xs : Array α) (i : Nat) (d : α) :
    (xs[i]? = none ∧ xs.getD i d = d) ∨ ∃ x, xs[i]? = some x ∧ xs.getD i d = x := by
  rw [Array.getD_eq_getD_getElem?]
  cases xs[i]? with
  | none => left; exact ⟨rfl, rfl⟩
  | some x => right; exact ⟨x, rfl, rfl⟩

theorem fast_getD_map {α β : Type} (f : α → β) (xs : Array α) (i : Nat) (d : α) (d' : β)
    (hd : f d = d') : (xs.map f).getD i d' = f (xs.getD i d) := by
  rw [Array.getD_eq_getD_getElem?, Array.getD_eq_getD_getElem?, Array.getElem?_map]
  cases xs[i]? with
  | none => exact hd.symm
  | some x => rfl

theorem fast_map_modify {α β : Type} (g : α → β) (h : α → α) (h' : β → β) (xs : Array α)
    (i : Nat) (H : ∀ t, g (h t) = h' (g t)) : (xs.modify i h).map g = (xs.map g).modify i h' := by
  apply Array.ext_getElem?
  intro j
  simp only [Array.getElem?_map, Array.getElem?_modify]
  split_ifs with hij
  · cases xs[j]? with
    | none => rfl
    | some x => simp [H]
  · rfl

/-- A cell built by `mkCell` from a polygon with positive denominators. -/
def FCellOK (base : List Facet) (c : Cell) : Prop := ∃ P, c = mkCell base P ∧ PosPoly P

/-- A tile built by `mkTile` from well-formed cells. -/
def FTileOK (env : FEnv) (t : Tile) : Prop :=
  ∃ cells : Array Cell, t = mkTile env cells ∧
    ∀ (b : Nat) (c : Cell), cells[b]? = some c → FCellOK (env.base.getD b []) c

def FStateOK (env : FEnv) (st : FState) : Prop :=
  ∀ (i : Nat) (t : Tile), st[i]? = some t → FTileOK env t

/-- The state of the reference checker that a state of the cached checker stands for. -/
def absF (st : FState) : State := st.map fun t => t.cells.map (·.poly)

theorem fast_row (st : FState) (i : Nat) :
    (absF st).getD i #[] = (st.getD i emptyTile).cells.map (·.poly) := by
  unfold absF
  exact fast_getD_map (fun t : Tile => t.cells.map fun c : Cell => c.poly) st i emptyTile #[]
    (by simp [emptyTile])

theorem fast_getPoly (st : FState) (i a : Nat) :
    getPoly (absF st) i a = ((st.getD i emptyTile).cells.getD a emptyCell).poly := by
  unfold getPoly
  rw [fast_row]
  exact fast_getD_map (fun c : Cell => c.poly) _ a emptyCell [] rfl

theorem fast_leaf (st : FState) (i : Nat) :
    ((absF st).getD i #[]).all (·.isEmpty)
      = (st.getD i emptyTile).cells.all (·.poly.isEmpty) := by
  rw [fast_row, Array.all_map]
  rfl

theorem fast_absF_cut (env : FEnv) (st : FState) (i a : Nat) (R : Poly) :
    absF (st.modify i (setCell env a R)) = (absF st).modify i (fun row => row.set! a R) := by
  unfold absF
  apply fast_map_modify
  intro t
  show (t.cells.set! a (mkCell (env.base.getD a []) R)).map (·.poly)
    = (t.cells.map (·.poly)).set! a R
  simp only [Array.set!_eq_setIfInBounds, Array.map_setIfInBounds]
  rfl

theorem fast_absF_split (env : FEnv) (st : FState) (i : Nat) (kind v : Int) (side : Nat) :
    absF (st.modify i (splitTile env kind v side))
      = (absF st).modify i (splitRow kind v side) := by
  unfold absF
  apply fast_map_modify
  intro t
  show (t.cells.mapIdx fun a c =>
      mkCell (env.base.getD a []) (splitPoly kind v side a c.poly)).map (·.poly)
    = (t.cells.map (·.poly)).mapIdx fun a P => splitPoly kind v side a P
  apply Array.ext_getElem?
  intro j
  simp only [Array.getElem?_map, Array.getElem?_mapIdx]
  cases t.cells[j]? with
  | none => rfl
  | some c => rfl

theorem fast_ok_modify (env : FEnv) (st : FState) (hS : FStateOK env st) (i : Nat)
    (h : Tile → Tile) (H : ∀ t, FTileOK env t → FTileOK env (h t)) :
    FStateOK env (st.modify i h) := by
  intro j t ht
  rw [Array.getElem?_modify] at ht
  split_ifs at ht with hij
  · rcases hx : st[j]? with _ | x
    · rw [hx] at ht; cases ht
    · rw [hx] at ht
      injection ht with ht
      subst ht
      exact H x (hS j x hx)
  · exact hS j t ht

theorem fast_ok_setCell (env : FEnv) (a : Nat) (R : Poly) (hR : PosPoly R) (t : Tile)
    (ht : FTileOK env t) : FTileOK env (setCell env a R t) := by
  obtain ⟨cells, rfl, hc⟩ := ht
  refine ⟨cells.set! a (mkCell (env.base.getD a []) R), rfl, ?_⟩
  intro b c hbc
  rw [Array.set!_eq_setIfInBounds, Array.getElem?_setIfInBounds] at hbc
  split_ifs at hbc with h1 h2
  · injection hbc with hbc
    subst hbc; subst h1
    exact ⟨R, rfl, hR⟩
  · exact hc b c hbc

theorem fast_ok_splitTile (env : FEnv) (kind v : Int) (side : Nat) (t : Tile)
    (ht : FTileOK env t) : FTileOK env (splitTile env kind v side t) := by
  obtain ⟨cells, rfl, hc⟩ := ht
  refine ⟨cells.mapIdx fun a c =>
    mkCell (env.base.getD a []) (splitPoly kind v side a c.poly), rfl, ?_⟩
  intro b c hbc
  rw [Array.getElem?_mapIdx] at hbc
  rcases hx : cells[b]? with _ | x
  · rw [hx] at hbc; cases hbc
  · rw [hx] at hbc
    injection hbc with hbc
    subst hbc
    obtain ⟨P, rfl, hP⟩ := hc b x hx
    exact ⟨_, rfl, posPoly_splitPoly kind v side b hP⟩

theorem fast_pos_getD (env : FEnv) (st : FState) (hS : FStateOK env st) (i a : Nat) :
    PosPoly ((st.getD i emptyTile).cells.getD a emptyCell).poly := by
  have hnil : PosPoly [] := fun p hp => by cases hp
  rcases fast_getD_cases st i emptyTile with ⟨_, e⟩ | ⟨t, ht, e⟩
  · rw [e]
    have : (emptyTile.cells.getD a emptyCell).poly = [] := by simp [emptyTile, emptyCell]
    rw [this]; exact hnil
  · rw [e]
    obtain ⟨cells, rfl, hc⟩ := hS i t ht
    show PosPoly (cells.getD a emptyCell).poly
    rcases fast_getD_cases cells a emptyCell with ⟨_, e⟩ | ⟨c, hc', e⟩
    · rw [e]; exact hnil
    · rw [e]
      obtain ⟨P, rfl, hP⟩ := hc a c hc'
      exact hP

/-! ### What the environment of the cached checker satisfies -/

structure FEnvOK (env : FEnv) : Prop where
  size : env.ctx.geo.inner.size = env.ctx.geo.K
  base : env.base = env.ctx.geo.inner.map fun I => I.facets.take 3
  supA : env.supA = mkSupA env.ctx.geo.inner
  hsum : env.hsum = mkHsum env.ctx.geo.inner
  rot : ∀ (a : Nat) (I : Inner), env.ctx.geo.inner[a]? = some I → rotOk I.facets = true
  facet_pos : ∀ (a : Nat) (I : Inner), env.ctx.geo.inner[a]? = some I → ∀ f ∈ I.facets, 0 < f.h
  vert_pos : ∀ (a : Nat) (I : Inner), env.ctx.geo.inner[a]? = some I → PosPoly I.verts
  verts_ne : ∀ (a : Nat) (I : Inner), env.ctx.geo.inner[a]? = some I → I.verts ≠ []

theorem fast_phi_get (env : FEnv) (cells : Array Cell) (a : Nat) (ha : a < env.ctx.geo.K) :
    ((mkTile env cells).phi.get.getD a (Thunk.pure [])).get
      = phiList cells (env.base.getD a []) (env.supA.getD a []) := by
  show (((Array.range env.ctx.geo.K).map fun a =>
    (Thunk.mk fun _ => phiList cells (env.base.getD a []) (env.supA.getD a []) :
      Thunk (List (Option Frac)))).getD a (Thunk.pure [])).get = _
  rw [Array.getD_eq_getD_getElem?, Array.getElem?_map, Array.getElem?_range,
    ite_eq_left_of_eq_true _ _ (eq_true ha)]
  rfl

theorem fast_pairBinOk_iff (fs : List Facet) (P X : Poly) :
    pairBinOk fs P X = true ↔ ∀ F ∈ fs, pairBinOk [F] P X = true := by
  unfold pairBinOk
  simp only [List.all_eq_true, List.all_cons, List.all_nil, Bool.and_true]

theorem fast_pairBinOk_nil (fs : List Facet) (X : Poly) : pairBinOk fs [] X = true := by
  rw [fast_pairBinOk_iff]
  intro F _
  rfl

theorem fast_ref_test' (f : Facet) (hf : 0 < f.h) (other Pb X : Poly) (s : Frac)
    (hs : maxDot f other = some s) (hsd : 0 < s.d) (hPb : PosPoly Pb) (hX : PosPoly X)
    (hlt : ∀ q ∈ Pb, ∀ w ∈ X, fast_v f q - fast_v f w < (f.h : ℚ) + fast_q s) :
    pairBinOk [addSupp other f] Pb X = true := by
  have := fast_ref_test f hf other Pb X s hs hsd hPb hX hlt
  unfold pairBinOk
  simp only [List.all_cons, List.all_nil, Bool.and_true]
  exact this

/-- Reason 4 for one bin of the other tile: the two tests of the cached checker imply the
test of the reference checker. -/
theorem fast_pairBin (env : FEnv) (hE : FEnvOK env) (cells : Array Cell)
    (hcells : ∀ (b : Nat) (c : Cell), cells[b]? = some c → FCellOK (env.base.getD b []) c)
    (a b : Nat) (Ia Ib : Inner) (hIa : env.ctx.geo.inner[a]? = some Ia)
    (hIb : env.ctx.geo.inner[b]? = some Ib) (X : Poly) (hX : PosPoly X)
    (hOwn : pairOwnOk Ia.facets (phiList cells (env.base.getD a []) (env.supA.getD a []))
        (min12 (env.base.getD a []) (toCommon X)) = true)
    (hPart : ((cells.getD b emptyCell).poly.isEmpty ||
        pairPartnerOk ((env.hsum.getD a #[]).getD b []) (cells.getD b emptyCell).own.get
          (min12 (env.base.getD b []) (toCommon X))) = true) :
    pairBinOk (pairFacets Ia Ib) (cells.getD b emptyCell).poly X = true := by
  rcases fast_getD_cases cells b emptyCell with ⟨_, e⟩ | ⟨c, hc, e⟩
  · rw [e]
    exact fast_pairBinOk_nil _ _
  rw [e] at hPart ⊢
  obtain ⟨P, rfl, hP⟩ := hcells b c hc
  change pairBinOk (pairFacets Ia Ib) P X = true
  by_cases hPne : P = []
  · subst hPne; exact fast_pairBinOk_nil _ _
  have hbaseA : env.base.getD a [] = Ia.facets.take 3 := by
    rw [hE.base]; simp [Array.getD_eq_getD_getElem?, hIa]
  have hbaseB : env.base.getD b [] = Ib.facets.take 3 := by
    rw [hE.base]; simp [Array.getD_eq_getD_getElem?, hIb]
  have hsupA : env.supA.getD a []
      = Ia.facets.map fun f => env.ctx.geo.inner.map fun Ib => suppOf Ib.verts f := by
    rw [hE.supA]; unfold mkSupA; simp [Array.getD_eq_getD_getElem?, hIa]
  have hhsum : (env.hsum.getD a #[]).getD b [] = Ib.facets.map fun f =>
      Frac.reduce ⟨f.h * (suppOf Ia.verts f).d + (suppOf Ia.verts f).n,
        (suppOf Ia.verts f).d⟩ := by
    rw [hE.hsum]; unfold mkHsum; simp [Array.getD_eq_getD_getElem?, hIa, hIb]
  have hrotA := fast_rotOk (hE.rot a Ia hIa)
  have hrotB := fast_rotOk (hE.rot b Ib hIb)
  have hPart' : pairPartnerOk ((env.hsum.getD a #[]).getD b [])
      (max12 (env.base.getD b []) (toCommon P)) (min12 (env.base.getD b []) (toCommon X))
      = true := by
    rcases Bool.or_eq_true_iff.1 hPart with h | h
    · exact absurd (List.isEmpty_iff.1 h) hPne
    · exact h
  rw [hbaseA, hsupA] at hOwn
  rw [hbaseB, hhsum] at hPart'
  rw [fast_pairBinOk_iff]
  intro F hF
  unfold pairFacets at hF
  rcases List.mem_append.1 hF with hF | hF
  · obtain ⟨f, hf, rfl⟩ := List.mem_map.1 hF
    obtain ⟨i, hi⟩ := List.mem_iff_getElem?.1 hf
    obtain ⟨ph, mn, hph, hmn, htest⟩ := fast_pairOwnOk_get _ _ _ hOwn i f hi
    have hi' : (fast_rot4 (Ia.facets.take 3))[i]? = some f := by rw [← hrotA]; exact hi
    have hph' : (phiList cells (Ia.facets.take 3) ((fast_rot4 (Ia.facets.take 3)).map fun f =>
        env.ctx.geo.inner.map fun Ib => suppOf Ib.verts f))[i]? = some ph := by
      rw [← hrotA]; exact hph
    obtain ⟨hphpos, hphb⟩ := fast_phiList env.ctx.geo.inner hE.vert_pos cells
      (fun b c hc => by
        obtain ⟨P, rfl, hP⟩ := hcells b c hc
        exact ⟨rfl, hP⟩) (Ia.facets.take 3) i ph hph'
    obtain ⟨hmnd, hmnlb⟩ :=
      fast_forall2_get _ (fast_min12 (Ia.facets.take 3) X hX) i f mn hi' hmn
    obtain ⟨s, hs, hsd, hSd, hSq⟩ :=
      fast_suppOf f Ib.verts (hE.vert_pos b Ib hIb) (hE.verts_ne b Ib hIb)
    apply fast_ref_test' f (hE.facet_pos a Ia hIa f hf) Ib.verts P X s hs hsd hP hX
    intro q hq w hw
    obtain ⟨p, rfl, hpq⟩ := hphb b (mkCell _ P) hc hPne f hi' q hq
    have hpd := hphpos p rfl
    have ht := htest p rfl
    have ht' : fast_q p - fast_q mn < (f.h : ℚ) := by
      have := (fast_cross p.n mn.n f.h p.d mn.d 1 hpd hmnd one_pos).1 (by simpa using ht)
      simpa [fast_q] using this
    have hS : ((env.ctx.geo.inner.map fun Ib => suppOf Ib.verts f).getD b ⟨0, 1⟩)
        = suppOf Ib.verts f := by simp [Array.getD_eq_getD_getElem?, hIb]
    rw [hS, hSq] at hpq
    linarith [hmnlb w hw]
  · obtain ⟨f, hf, rfl⟩ := List.mem_map.1 hF
    obtain ⟨i, hi⟩ := List.mem_iff_getElem?.1 hf
    have hH : (Ib.facets.map fun f =>
        Frac.reduce ⟨f.h * (suppOf Ia.verts f).d + (suppOf Ia.verts f).n,
          (suppOf Ia.verts f).d⟩)[i]?
        = some (Frac.reduce ⟨f.h * (suppOf Ia.verts f).d + (suppOf Ia.verts f).n,
          (suppOf Ia.verts f).d⟩) := by
      rw [List.getElem?_map, hi]; rfl
    obtain ⟨mx, mn, hmx, hmn, htest⟩ := fast_pairPartnerOk_get _ _ _ hPart' i _ hH
    have hi' : (fast_rot4 (Ib.facets.take 3))[i]? = some f := by rw [← hrotB]; exact hi
    obtain ⟨hmxd, hmxub⟩ :=
      fast_forall2_get _ (fast_max12 (Ib.facets.take 3) P hP) i f mx hi' hmx
    obtain ⟨hmnd, hmnlb⟩ :=
      fast_forall2_get _ (fast_min12 (Ib.facets.take 3) X hX) i f mn hi' hmn
    obtain ⟨s, hs, hsd, hSd, hSq⟩ :=
      fast_suppOf f Ia.verts (hE.vert_pos a Ia hIa) (hE.verts_ne a Ia hIa)
    apply fast_ref_test' f (hE.facet_pos b Ib hIb f hf) Ia.verts P X s hs hsd hP hX
    intro q hq w hw
    obtain ⟨hHd, hHq⟩ := fast_q_reduce
      ⟨f.h * (suppOf Ia.verts f).d + (suppOf Ia.verts f).n, (suppOf Ia.verts f).d⟩ hSd
    have ht' : fast_q mx - fast_q mn < fast_q (Frac.reduce
        ⟨f.h * (suppOf Ia.verts f).d + (suppOf Ia.verts f).n, (suppOf Ia.verts f).d⟩) :=
      (fast_cross mx.n mn.n _ mx.d mn.d _ hmxd hmnd hHd).1 htest
    have e5 : fast_q ⟨f.h * (suppOf Ia.verts f).d + (suppOf Ia.verts f).n,
        (suppOf Ia.verts f).d⟩ = (f.h : ℚ) + fast_q (suppOf Ia.verts f) := by
      have : ((suppOf Ia.verts f).d : ℚ) ≠ 0 := by exact_mod_cast hSd.ne'
      unfold fast_q
      push_cast
      field_simp
    rw [hHq, e5, hSq] at ht'
    linarith [hmxub q hq, hmnlb w hw]

/-! ### Simulation of the steps -/

theorem fast_checkReason (env : FEnv) (hE : FEnvOK env) (st : FState) (hS : FStateOK env st)
    (used : List Nat) (i a : Nat) (ha : a < env.ctx.geo.K) (X : Poly) (hX : PosPoly X)
    (r : Reason) (used' : List Nat) (h : checkReasonF env st used i a X r = .ok used') :
    checkReason ⟨env.ctx, mkPairTab env.ctx.geo.inner⟩ (absF st) used i a X r = .ok used' := by
  cases r with
  | core e => exact h
  | near x e => exact h
  | avoid x => exact h
  | pair x =>
    unfold checkReasonF at h
    unfold checkReason
    dsimp only at h ⊢
    rcases hj : idx? x env.ctx.tiles.size with _ | j
    · rw [hj] at h; dsimp only at h; cases h
    rw [hj] at h
    dsimp only at h ⊢
    split at h
    · cases h
    rename_i hji
    simp only [hji, Bool.false_eq_true, ↓reduceIte]
    split at h
    · cases h
    rename_i hown
    split at h
    swap
    · cases h
    rename_i hpart
    split
    · exact h
    rename_i hgoal
    exfalso
    apply hgoal
    rw [List.all_eq_true]
    intro b hb
    have hbK : b < env.ctx.geo.K := List.mem_range.1 hb
    have haS : a < env.ctx.geo.inner.size := by rw [hE.size]; exact ha
    have <INSTITUTION> : b < env.ctx.geo.inner.size := by rw [hE.size]; exact hbK
    have hIa : env.ctx.geo.inner[a]? = some env.ctx.geo.inner[a] := Array.getElem?_eq_getElem haS
    have hIb : env.ctx.geo.inner[b]? = some env.ctx.geo.inner[b] := Array.getElem?_eq_getElem <INSTITUTION>
    have hga : env.ctx.geo.inner.getD a default = env.ctx.geo.inner[a] := by
      simp [Array.getD_eq_getD_getElem?, hIa]
    have hgb : env.ctx.geo.inner.getD b default = env.ctx.geo.inner[b] := by
      simp [Array.getD_eq_getD_getElem?, hIb]
    have hrow := fast_getPoly st j b
    unfold getPoly at hrow
    rw [pairTab_get _ a b haS <INSTITUTION>, hga, hgb, hrow]
    have hpb := List.all_eq_true.1 hpart b hb
    rw [hga] at hown
    rcases fast_getD_cases st j emptyTile with ⟨_, e⟩ | ⟨t, ht, e⟩
    · rw [e]
      have : (emptyTile.cells.getD b emptyCell).poly = [] := by simp [emptyTile, emptyCell]
      rw [this]
      exact fast_pairBinOk_nil _ _
    · rw [e] at hown hpb ⊢
      obtain ⟨cells, rfl, hcells⟩ := hS j t ht
      rw [fast_phi_get env cells a ha] at hown
      refine fast_pairBin env hE cells hcells a b _ _ hIa hIb X hX ?_ hpb
      simpa using hown

theorem fast_stepCut (env : FEnv) (hE : FEnvOK env) (st : FState) (hS : FStateOK env st)
    (used : List Nat) (i a A B C : Int) (r : Reason) (su : FState × List Nat)
    (h : stepCutF env st used i a A B C r = .ok su) :
    stepCut ⟨env.ctx, mkPairTab env.ctx.geo.inner⟩ (absF st) used i a A B C r
        = .ok (absF su.1, su.2) ∧ FStateOK env su.1 := by
  unfold stepCutF at h
  unfold stepCut
  dsimp only at h ⊢
  rcases hi : idx? i env.ctx.tiles.size with _ | i'
  · rw [hi] at h; dsimp only at h; cases h
  rcases ha : idx? a env.ctx.geo.K with _ | a'
  · rw [hi, ha] at h; dsimp only at h; cases h
  rw [hi, ha] at h
  dsimp only at h ⊢
  have haK : a' < env.ctx.geo.K := (idx?_some ha).2
  rw [fast_getPoly]
  have hP := fast_pos_getD env st hS i' a'
  generalize ((st.getD i' emptyTile).cells.getD a' emptyCell).poly = P at h hP ⊢
  have hX := posPoly_cutPoly_fst A B C hP
  have hR := posPoly_cutPoly_snd A B C hP
  generalize cutPoly A B C P = XR at h hX hR ⊢
  have hmod : absF (st.modify i' (setCell env a' XR.2))
      = (absF st).modify i' (fun row => row.set! a' XR.2) := fast_absF_cut env st i' a' XR.2
  have hok : FStateOK env (st.modify i' (setCell env a' XR.2)) :=
    fast_ok_modify env st hS i' _ (fast_ok_setCell env a' XR.2 hR)
  split at h
  · cases h
  rename_i hc1
  simp only [hc1, Bool.false_eq_true, ↓reduceIte]
  split at h
  · rename_i hc2
    simp only [hc2, ↓reduceIte]
    injection h with h
    subst h
    exact ⟨by rw [← hmod], hok⟩
  · rename_i hc2
    simp only [hc2, Bool.false_eq_true, ↓reduceIte]
    split at h
    · cases h
    · rename_i used' hcr
      injection h with h
      subst h
      rw [fast_checkReason env hE st hS used i' a' haK XR.1 hX r used' hcr]
      exact ⟨congrArg (fun s => Except.ok (s, used')) hmod.symm, hok⟩

theorem fast_run (env : FEnv) (hE : FEnvOK env) : ∀ (fuel : Nat) (st : FState)
    (steps : List Step) (used : List Nat) (r : List Step × List Nat), FStateOK env st →
    runF env fuel st steps used = .ok r →
    run ⟨env.ctx, mkPairTab env.ctx.geo.inner⟩ fuel (absF st) steps used = .ok r
  | 0, st, steps, used, r, _, h => by simp [runF] at h
  | fuel + 1, st, [], used, r, _, h => by simp [runF] at h
  | fuel + 1, st, .cut i a A B C rr :: rest, used, r, hS, h => by
    simp only [runF] at h
    simp only [run]
    rcases hsc : stepCutF env st used i a A B C rr with e | su
    · rw [hsc] at h; dsimp only at h; cases h
    · rw [hsc] at h
      dsimp only at h
      obtain ⟨h1, h2⟩ := fast_stepCut env hE st hS used i a A B C rr su hsc
      rw [h1]
      exact fast_run env hE fuel su.1 rest su.2 r h2 h
  | fuel + 1, st, .leaf i :: rest, used, r, hS, h => by
    simp only [runF] at h
    simp only [run]
    rcases hi : idx? i env.ctx.tiles.size with _ | i'
    · rw [hi] at h; dsimp only at h; cases h
    · rw [hi] at h
      dsimp only at h ⊢
      rw [fast_leaf st i']
      exact h
  | fuel + 1, st, .split i kind v :: rest, used, r, hS, h => by
    simp only [runF] at h
    simp only [run]
    rcases hi : idx? i env.ctx.tiles.size with _ | i'
    · rw [hi] at h; dsimp only at h; cases h
    · rw [hi] at h
      dsimp only at h ⊢
      split at h
      · cases h
      · rename_i hk
        simp only [hk, Bool.false_eq_true, ↓reduceIte]
        rcases hr1 : runF env fuel (st.modify i' (splitTile env kind v 0)) rest used with e | ru
        · rw [hr1] at h; dsimp only at h; cases h
        · rw [hr1] at h
          dsimp only at h
          have h1 := fast_run env hE fuel _ rest used ru
            (fast_ok_modify env st hS i' _ (fast_ok_splitTile env kind v 0)) hr1
          rw [fast_absF_split] at h1
          rw [h1]
          dsimp only
          have h2 := fast_run env hE fuel _ ru.1 ru.2 r
            (fast_ok_modify env st hS i' _ (fast_ok_splitTile env kind v 1)) h
          rw [fast_absF_split] at h2
          exact h2

/-! ### The root state, the environment, and the theorem -/

theorem fast_absF_root (env : FEnv) (L : Frac) :
    absF (rootStateF env L) = rootState L env.ctx.geo env.ctx.tiles.size := by
  unfold absF rootStateF rootState
  simp only [Array.map_replicate, mkTile, Array.map_map]
  rfl

theorem fast_ok_root (env : FEnv) (L : Frac)
    (hwall : ∀ b, b < env.ctx.geo.K → PosPoly (wallBox L env.ctx.geo b)) :
    FStateOK env (rootStateF env L) := by
  intro i t ht
  unfold rootStateF at ht
  dsimp only at ht
  rw [Array.getElem?_replicate] at ht
  split_ifs at ht
  injection ht with ht
  subst ht
  refine ⟨_, rfl, ?_⟩
  intro b c hbc
  rw [Array.getElem?_map, Array.getElem?_range] at hbc
  split_ifs at hbc with hb
  · simp only [Option.map_some, Option.some.injEq] at hbc
    subst hbc
    exact ⟨_, rfl, hwall b hb⟩
  · simp at hbc

theorem fast_mkFEnv {c : Cert} {ctx : Ctx} {env : FEnv} (hc : mkCtx c = .ok ctx)
    (he : mkFEnv ctx = .ok env) : env.ctx = ctx ∧ FEnvOK env := by
  have hC := mkCtx_ok hc
  have hG := mkGeo_ok hC.geo
  unfold mkFEnv at he
  split at he
  · cases he
  rename_i hrot
  injection he with he
  subst he
  simp only [Bool.not_eq_true', Bool.not_eq_false] at hrot
  rw [Array.all_eq_true] at hrot
  have hin : ∀ (a : Nat) (I : Inner), ctx.geo.inner[a]? = some I →
      rotOk I.facets = true ∧ InnerOK (ctx.geo.U.getD a (1, 0)) (ctx.geo.U.getD (a + 1) (1, 0))
        (ctx.geo.R.getD a 1) (ctx.geo.R.getD (a + 1) 1) I := by
    intro a I hI
    obtain ⟨haS, rfl⟩ := Array.getElem?_eq_some_iff.1 hI
    have haK : a < ctx.geo.K := by rw [← hG.inner_size]; exact haS
    have hga : ctx.geo.inner.getD a default = ctx.geo.inner[a] := by
      simp [Array.getD_eq_getD_getElem?, haS]
    refine ⟨hrot a haS, ?_⟩
    have := hG.inner a haK
    rw [hga] at this
    exact mkInner_ok (hG.R_pos a (Nat.le_of_lt haK)) (hG.R_pos (a + 1) haK)
      (hG.U_norm a (Nat.le_of_lt haK)) (hG.U_norm (a + 1) haK) this
  exact ⟨rfl, ⟨hG.inner_size, rfl, rfl, rfl, fun a I hI => (hin a I hI).1,
    fun a I hI => (hin a I hI).2.facet_pos, fun a I hI => (hin a I hI).2.vert_pos,
    fun a I hI => (hin a I hI).2.verts_ne⟩⟩

/-- The cached checker returns the verdict of the reference checker whenever it accepts. -/
theorem checkCertFast_eq_checkCert (c : Cert) (used : List Nat)
    (h : checkCertFast c = .ok used) : checkCert c = .ok used := by
  unfold checkCertFast at h
  unfold checkCert
  rcases hc : mkCtx c with e | ctx
  · rw [hc] at h; dsimp only at h; cases h
  rw [hc] at h
  dsimp only at h ⊢
  rcases he : mkFEnv ctx with e | env
  · rw [he] at h; dsimp only at h; cases h
  rw [he] at h
  dsimp only at h
  obtain ⟨hctx, hE⟩ := fast_mkFEnv hc he
  subst hctx
  have hC := mkCtx_ok hc
  have hG := mkGeo_ok hC.geo
  rcases hr : runF env (c.steps.length + 1) (rootStateF env c.L) c.steps
      (env.ctx.tiles.toList.foldl addUsed []) with e | r
  · rw [hr] at h; dsimp only at h; cases h
  rw [hr] at h
  have h1 := fast_run env hE _ _ _ _ r (fast_ok_root env c.L fun b hb =>
    posPoly_wallBox c.L env.ctx.geo b hC.L_d_pos (hG.R_pos b (Nat.le_of_lt hb))
      (hG.R_pos (b + 1) hb)) hr
  rw [fast_absF_root] at h1
  rw [h1]
  exact h

theorem checkCertFast_imp_checkCert (c : Cert) (used : List Nat)
    (h : checkCertFast c = .ok used) : ∃ used', checkCert c = .ok used' :=
  ⟨used, checkCertFast_eq_checkCert c used h⟩

end SqCheck
