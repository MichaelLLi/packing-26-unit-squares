import Sq26Lean.CoreLemmaStatement
import Sq26Lean.Leaf.Interval
import Sq26Lean.Leaf.Trig

/-!
Containment leaf, frame level (agent L5).

A frame domain `FDom` holds rational intervals for the frame coordinates `X`, `Y`, `X + Y`,
`-X + Y` of the centre of one square and for the cosine and sine of its frame deviation.  The
functions `h1Check`, `h2Check`, `h3Check`, `gPosCheck`, `gNegCheck` evaluate the margins of
LEAF_SPEC.md Section 3 in interval arithmetic, in the form in which f1's verifier evaluates them
(Section 4), and the theorems `h1Check_sound`, `g2West_sound`, `g2East_sound` prove that an
accepted check gives statement (k, 1) or statement (k, 2) for every pose in the domains.

An angle interval `[lo, hi]` inside `[-π/2, π/2]` is described by `ADom`: enclosures of the cosine
and sine at its two ends.  On the interval the sine is enclosed by monotonicity and the cosine by
its end-point values (`ADom.sinI`, `ADom.cosI`).  The interval of a difference `β - β_A` is
described by `ADom.diff` (addition formulas at the ends).
-/

namespace Sq26.Leaf

open Real CoreLemma

theorem mem_r2 : I.Mem (1 / Real.sqrt 2) r2 := by
  constructor
  · have h := inv_sqrt_two_lower
    simp only [r2]
    push_cast
    exact h
  · have h := inv_sqrt_two_upper
    simp only [r2]
    push_cast
    exact h

theorem mem_div_sqrt_two {x : ℝ} {a : I} (hx : I.Mem x a) : I.Mem (x / Real.sqrt 2) (a.mul r2) := by
  have h : x / Real.sqrt 2 = x * (1 / Real.sqrt 2) := by ring
  rw [h]
  exact I.mem_mul hx mem_r2

/-- The frame pose `q` lies in the frame domain `d`. -/
def FDom.Has (d : FDom) (q : FPose) : Prop :=
  I.Mem q.X d.X ∧ I.Mem q.Y d.Y ∧ I.Mem (q.X + q.Y) d.P ∧ I.Mem (-q.X + q.Y) d.M ∧
    I.Mem (cos q.dev) d.c ∧ I.Mem (sin q.dev) d.s

/-! ### Group 1: hypothesis (H1) -/

theorem mem_U {d : FDom} {q : FPose} (h : d.Has q) : I.Mem q.U (uI d) :=
  mem_div_sqrt_two h.2.2.1

theorem mem_V {d : FDom} {q : FPose} (h : d.Has q) : I.Mem q.V (vI d) :=
  mem_div_sqrt_two h.2.2.2.1

theorem mem_apexU {d : FDom} {q : FPose} (h : d.Has q) : I.Mem (apexU q) (apexUI d) :=
  I.mem_add (mem_U h) (mem_div_sqrt_two h.2.2.2.2.1)

theorem mem_apexV {d : FDom} {q : FPose} (h : d.Has q) : I.Mem (apexV q) (apexVI d) :=
  I.mem_add (mem_V h) (mem_div_sqrt_two h.2.2.2.2.2)

theorem mem_qPar {dB dS : FDom} {B S : FPose} (hB : dB.Has B) (hS : dS.Has S) :
    I.Mem (qPar B S) (qParI dB dS) :=
  I.mem_add (I.mem_mul (I.mem_sub (mem_U hS) (mem_apexU hB)) hS.2.2.2.2.1)
    (I.mem_mul (I.mem_sub (mem_V hS) (mem_apexV hB)) hS.2.2.2.2.2)

theorem mem_w {x y : ℝ} {c s : I} (hc : I.Mem x c) (hs : I.Mem y s) :
    I.Mem ((x - |y|) / 2) (wI c s) :=
  I.mem_div_two (I.mem_sub hc (I.mem_absI hs))

/-- Statement (k, 1) holds on a product of frame domains that passes `h1Check`. -/
theorem h1Check_sound {dB dT dZ : FDom} (hc : h1Check dB dT dZ = true) {B T Z : FPose}
    (hB : dB.Has B) (hT : dT.Has T) (hZ : dZ.Has Z) : HypH1 B T Z := by
  simp only [h1Check, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := hc
  have ha := I.mem_sub (mem_apexV hB) (mem_V hZ)
  have p1 := I.pos_of_mem ha h1
  have p2 := I.pos_of_mem (I.mem_sub (mem_w hZ.2.2.2.2.1 hZ.2.2.2.2.2) ha) h2
  have p3 := I.pos_of_mem (I.mem_sub (mem_w hT.2.2.2.2.1 hT.2.2.2.2.2)
    (I.mem_absI (I.mem_sub (mem_apexV hB) (mem_V hT)))) h3
  have p4 := I.pos_of_mem (mem_qPar hB hT) h4
  have p5 := I.pos_of_mem (I.mem_sub (I.mem_mul (mem_qPar hB hZ) hT.2.2.2.2.1)
    (I.mem_mul (mem_qPar hB hT) hZ.2.2.2.2.1)) h5
  refine ⟨⟨p1, ?_⟩, ?_, p4, p5⟩
  · linarith
  · linarith

/-! ### Angle intervals with enclosed end-point values -/

/-- The data `a` describe the interval `[lo, hi]`, which lies in `[-π/2, π/2]`. -/
def ADom.Has (a : ADom) (lo hi : ℝ) : Prop :=
  -(π / 2) ≤ lo ∧ hi ≤ π / 2 ∧ I.Mem (cos lo) a.cl ∧ I.Mem (sin lo) a.sl ∧
    I.Mem (cos hi) a.ch ∧ I.Mem (sin hi) a.sh

theorem ADom.mem_sin {a : ADom} {lo hi x : ℝ} (h : a.Has lo hi) (h1 : lo ≤ x) (h2 : x ≤ hi) :
    I.Mem (sin x) a.sinI := by
  obtain ⟨hlo, hhi, -, hsl, -, hsh⟩ := h
  have hs := sin_encl hlo hhi h1 h2
  exact ⟨le_trans hsl.1 hs.1, le_trans hs.2 hsh.2⟩

theorem ADom.mem_cos {a : ADom} {lo hi x : ℝ} (h : a.Has lo hi) (h1 : lo ≤ x) (h2 : x ≤ hi) :
    I.Mem (cos x) a.cosI := by
  obtain ⟨hlo, hhi, hcl, hsl, hch, hsh⟩ := h
  constructor
  · have hc := cos_lower_encl hlo hhi h1 h2
    simp only [ADom.cosI, qmin_eq_min]
    push_cast
    exact le_trans (min_le_min hcl.1 hch.1) hc
  · simp only [ADom.cosI]
    split_ifs with h0 h0'
    · have h0r : (0 : ℝ) ≤ (a.sl.lo : ℝ) := by exact_mod_cast h0
      exact le_trans (cos_upper_of_sin_lo_nonneg hlo hhi h1 h2 (le_trans h0r hsl.1)) hcl.2
    · have h0r : (a.sh.hi : ℝ) ≤ 0 := by exact_mod_cast h0'
      exact le_trans (cos_upper_of_sin_hi_nonpos hlo hhi h1 h2 (le_trans hsh.2 h0r)) hch.2
    · push_cast
      exact Real.cos_le_one x

theorem ADom.diff_has {b a : ADom} {loB hiB loA hiA : ℝ} (hb : b.Has loB hiB)
    (ha : a.Has loA hiA) (hok : b.diffOk a = true) : (b.diff a).Has (loB - hiA) (hiB - loA) := by
  simp only [ADom.diffOk, Bool.and_eq_true, decide_eq_true_eq] at hok
  obtain ⟨hb1, hb2, hbcl, hbsl, hbch, hbsh⟩ := hb
  obtain ⟨ha1, ha2, hacl, hasl, hach, hash⟩ := ha
  have mcl : I.Mem (cos (loB - hiA)) (b.diff a).cl := by
    rw [Real.cos_sub]
    exact I.mem_add (I.mem_mul hbcl hach) (I.mem_mul hbsl hash)
  have msl : I.Mem (sin (loB - hiA)) (b.diff a).sl := by
    rw [Real.sin_sub]
    exact I.mem_sub (I.mem_mul hbsl hach) (I.mem_mul hbcl hash)
  have mch : I.Mem (cos (hiB - loA)) (b.diff a).ch := by
    rw [Real.cos_sub]
    exact I.mem_add (I.mem_mul hbch hacl) (I.mem_mul hbsh hasl)
  have msh : I.Mem (sin (hiB - loA)) (b.diff a).sh := by
    rw [Real.sin_sub]
    exact I.mem_sub (I.mem_mul hbsh hacl) (I.mem_mul hbch hasl)
  have k1 : (0 : ℝ) ≤ ((b.diff a).cl.lo : ℝ) := by exact_mod_cast hok.1
  have k2 : (0 : ℝ) ≤ ((b.diff a).ch.lo : ℝ) := by exact_mod_cast hok.2
  have c1 : 0 ≤ cos (loB - hiA) := le_trans k1 mcl.1
  have c2 : 0 ≤ cos (hiB - loA) := le_trans k2 mch.1
  have hpi := Real.pi_pos
  refine ⟨?_, ?_, mcl, msl, mch, msh⟩
  · by_contra hlt
    rw [not_le] at hlt
    have hneg : cos (-(loB - hiA)) < 0 :=
      Real.cos_neg_of_pi_div_two_lt_of_lt (by linarith) (by linarith)
    rw [Real.cos_neg] at hneg
    linarith
  · by_contra hlt
    rw [not_le] at hlt
    have hneg : cos (hiB - loA) < 0 :=
      Real.cos_neg_of_pi_div_two_lt_of_lt (by linarith) (by linarith)
    linarith

/-! ### Group 2: hypotheses (H2), (H3) for a given parameter

`cg`, `sg` are enclosures of `cos (β - β_A)`, `sin (β - β_A)` (respectively of `β - β_C`). -/

theorem h2Check_sound {dB dA : FDom} {cg sg : I} {s : ℚ} (hc : h2Check dB dA cg sg s = true)
    {B A : FPose} (hB : dB.Has B) (hA : dA.Has A) (hcg : I.Mem (cos (B.dev - A.dev)) cg)
    (hsg : I.Mem (sin (B.dev - A.dev)) sg) : HypH2 B A (s : ℝ) := by
  simp only [h2Check, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨h1, h2⟩ := hc
  have hX := I.mem_sub hB.1 hA.1
  have hY := I.mem_sub hB.2.1 hA.2.1
  have p1 := I.pos_of_mem (I.mem_sub (mem_w hcg hsg)
    (I.mem_absI (I.mem_sub (I.mem_add (I.mem_add (I.mem_mul hX hB.2.2.2.2.1)
      (I.mem_mul hY hB.2.2.2.2.2)) I.mem_half) (I.mem_pt s)))) h1
  have p2 := I.pos_of_mem (I.mem_add (I.mem_add (I.mem_mul (I.mem_neg hX) hA.2.2.2.2.2)
    (I.mem_mul hY hA.2.2.2.2.1)) (I.mem_mul (I.mem_sub I.mem_half (I.mem_pt s)) hsg)) h2
  refine ⟨?_, p2⟩
  linarith

theorem h3Check_sound {dB dC : FDom} {cg sg : I} {s : ℚ} (hc : h3Check dB dC cg sg s = true)
    {B C : FPose} (hB : dB.Has B) (hC : dC.Has C) (hcg : I.Mem (cos (B.dev - C.dev)) cg)
    (hsg : I.Mem (sin (B.dev - C.dev)) sg) : HypH3 B C (s : ℝ) := by
  simp only [h3Check, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨h1, h2⟩ := hc
  have hX := I.mem_sub hB.1 hC.1
  have hY := I.mem_sub hB.2.1 hC.2.1
  have p1 := I.pos_of_mem (I.mem_sub (mem_w hcg hsg)
    (I.mem_absI (I.mem_sub (I.mem_add (I.mem_add (I.mem_mul (I.mem_neg hX) hB.2.2.2.2.2)
      (I.mem_mul hY hB.2.2.2.2.1)) I.mem_half) (I.mem_pt s)))) h1
  have p2 := I.pos_of_mem (I.mem_sub (I.mem_add (I.mem_mul hX hC.2.2.2.2.1)
    (I.mem_mul hY hC.2.2.2.2.2)) (I.mem_mul (I.mem_sub I.mem_half (I.mem_pt s)) hsg)) h2
  refine ⟨?_, p2⟩
  linarith

/-! ### The gain condition (G) -/

theorem gPosCheck_sound {a : ADom} {M D : ℚ} (hM : 0 ≤ M) (hc : gPosCheck a M D = true)
    {lo hi β : ℝ} (h : a.Has lo hi) (h0 : 0 ≤ β) (h2 : β ≤ hi) :
    (M : ℝ) * (1 - cos β) ≤ sin β * (D : ℝ) := by
  simp only [gPosCheck, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨hD, hG⟩ := hc
  obtain ⟨-, hhi, -, -, hch, hsh⟩ := h
  have hMr : (0 : ℝ) ≤ (M : ℝ) := by exact_mod_cast hM
  have hDr : (0 : ℝ) ≤ (D : ℝ) := by exact_mod_cast hD
  have hGr : (M : ℝ) * (1 - (a.ch.lo : ℝ)) ≤ (D : ℝ) * (a.sh.lo : ℝ) := by exact_mod_cast hG
  refine gain_of_nonneg hMr hDr h0 h2 hhi ?_
  have e1 : (M : ℝ) * (1 - cos hi) ≤ (M : ℝ) * (1 - (a.ch.lo : ℝ)) :=
    mul_le_mul_of_nonneg_left (by linarith [hch.1]) hMr
  have e2 : (D : ℝ) * (a.sh.lo : ℝ) ≤ (D : ℝ) * sin hi := mul_le_mul_of_nonneg_left hsh.1 hDr
  linarith

theorem gNegCheck_sound {a : ADom} {M D : ℚ} (hM : 0 ≤ M) (hc : gNegCheck a M D = true)
    {lo hi β : ℝ} (h : a.Has lo hi) (h0 : β ≤ 0) (h1 : lo ≤ β) :
    (M : ℝ) * (1 - cos β) ≤ sin β * (-(D : ℝ)) := by
  simp only [gNegCheck, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨hD, hG⟩ := hc
  obtain ⟨hlo, -, hcl, hsl, -, -⟩ := h
  have hMr : (0 : ℝ) ≤ (M : ℝ) := by exact_mod_cast hM
  have hDr : (0 : ℝ) ≤ (D : ℝ) := by exact_mod_cast hD
  have hGr : (M : ℝ) * (1 - (a.cl.lo : ℝ)) ≤ -((D : ℝ) * (a.sl.hi : ℝ)) := by exact_mod_cast hG
  refine gain_of_nonpos hMr hDr h0 h1 hlo ?_
  have e1 : (M : ℝ) * (1 - cos lo) ≤ (M : ℝ) * (1 - (a.cl.lo : ℝ)) :=
    mul_le_mul_of_nonneg_left (by linarith [hcl.1]) hMr
  have e2 : (D : ℝ) * sin lo ≤ (D : ℝ) * (a.sl.hi : ℝ) := mul_le_mul_of_nonneg_left hsl.2 hDr
  linarith

/-! ### Group 2: statement (k, 2) -/

theorem mem_cos_zero : I.Mem (cos 0) (I.pt 1) := by
  have h := I.mem_pt 1
  rw [Real.cos_zero]
  push_cast at h
  exact h

theorem mem_sin_zero : I.Mem (sin 0) (I.pt 0) := by
  have h := I.mem_pt 0
  rw [Real.sin_zero]
  push_cast at h
  exact h

theorem ADom.pos_has {a : ADom} {lo hi β : ℝ} (h : a.Has lo hi) (h0 : 0 ≤ β) (h1 : lo ≤ β) :
    ∃ lo' : ℝ, a.pos.Has lo' hi ∧ lo' ≤ β := by
  unfold ADom.pos
  split_ifs
  · exact ⟨lo, h, h1⟩
  · exact ⟨0, ⟨by linarith [Real.pi_pos], h.2.1, mem_cos_zero, mem_sin_zero, h.2.2.2.2.1,
      h.2.2.2.2.2⟩, h0⟩

theorem ADom.nonpos_has {a : ADom} {lo hi β : ℝ} (h : a.Has lo hi) (h0 : β ≤ 0) (h2 : β ≤ hi) :
    ∃ hi' : ℝ, a.nonpos.Has lo hi' ∧ β ≤ hi' := by
  unfold ADom.nonpos
  split_ifs
  · exact ⟨hi, h, h2⟩
  · exact ⟨0, ⟨h.1, by linarith [Real.pi_pos], h.2.2.1, h.2.2.2.1, mem_cos_zero, mem_sin_zero⟩,
      h0⟩

theorem FDom.withAng_has {d : FDom} {q : FPose} (hq : d.Has q) {a : ADom} {lo hi : ℝ}
    (ha : a.Has lo hi) (h1 : lo ≤ q.dev) (h2 : q.dev ≤ hi) : (d.withAng a).Has q :=
  ⟨hq.1, hq.2.1, hq.2.2.1, hq.2.2.2.1, ADom.mem_cos ha h1 h2, ADom.mem_sin ha h1 h2⟩

theorem h2Part_sound {dB dA : FDom} {aB aA : ADom} {s : ℚ} (hc : h2Part dB dA aB aA s = true)
    {B A : FPose} {lo hi loA hiA : ℝ} (hB : dB.Has B) (hA : dA.Has A) (haB : aB.Has lo hi)
    (h1 : lo ≤ B.dev) (h2 : B.dev ≤ hi) (haA : aA.Has loA hiA) (hA1 : loA ≤ A.dev)
    (hA2 : A.dev ≤ hiA) : HypH2 B A (s : ℝ) := by
  simp only [h2Part, Bool.and_eq_true] at hc
  have hd := ADom.diff_has haB haA hc.1
  exact h2Check_sound hc.2 (FDom.withAng_has hB haB h1 h2) hA
    (ADom.mem_cos hd (by linarith) (by linarith)) (ADom.mem_sin hd (by linarith) (by linarith))

theorem h3Part_sound {dB dC : FDom} {aB aC : ADom} {s : ℚ} (hc : h3Part dB dC aB aC s = true)
    {B C : FPose} {lo hi loC hiC : ℝ} (hB : dB.Has B) (hC : dC.Has C) (haB : aB.Has lo hi)
    (h1 : lo ≤ B.dev) (h2 : B.dev ≤ hi) (haC : aC.Has loC hiC) (hC1 : loC ≤ C.dev)
    (hC2 : C.dev ≤ hiC) : HypH3 B C (s : ℝ) := by
  simp only [h3Part, Bool.and_eq_true] at hc
  have hd := ADom.diff_has haB haC hc.1
  exact h3Check_sound hc.2 (FDom.withAng_has hB haB h1 h2) hC
    (ADom.mem_cos hd (by linarith) (by linarith)) (ADom.mem_sin hd (by linarith) (by linarith))

theorem not_sin_hi_neg {aB : ADom} {lo hi β : ℝ} (haB : aB.Has lo hi) (h0 : 0 ≤ β) (h2 : β ≤ hi) :
    ¬ aB.sh.hi < 0 := by
  intro hneg
  obtain ⟨-, hhi, -, -, -, hsh⟩ := haB
  have hr : (aB.sh.hi : ℝ) < 0 := by exact_mod_cast hneg
  have hs : 0 ≤ sin hi := Real.sin_nonneg_of_nonneg_of_le_pi (le_trans h0 h2)
    (by linarith [Real.pi_pos])
  linarith [hsh.2]

theorem not_sin_lo_pos {aB : ADom} {lo hi β : ℝ} (haB : aB.Has lo hi) (h0 : β ≤ 0) (h1 : lo ≤ β) :
    ¬ 0 < aB.sl.lo := by
  intro hpos
  obtain ⟨hlo, -, -, hsl, -, -⟩ := haB
  have hr : (0 : ℝ) < (aB.sl.lo : ℝ) := by exact_mod_cast hpos
  have hs : sin lo ≤ 0 := Real.sin_nonpos_of_nonpos_of_neg_pi_le (le_trans h1 h0)
    (by linarith [Real.pi_pos])
  linarith [hsl.1]

/-- Statement (k, 2) at a west corner holds on a product of frame domains that passes
`g2WestCheck`.  `[lo, hi]` is the interval of the frame deviation `β` of the inner square and
`[loA, hiA]` that of the corner square. -/
theorem g2West_sound {dB dA : FDom} {aB aA : ADom} {p : SPar}
    (hc : g2WestCheck dB dA aB aA p = true) {B A : FPose} {lo hi loA hiA : ℝ} (hB : dB.Has B)
    (hA : dA.Has A) (haB : aB.Has lo hi) (h1 : lo ≤ B.dev) (h2 : B.dev ≤ hi)
    (haA : aA.Has loA hiA) (hA1 : loA ≤ A.dev) (hA2 : A.dev ≤ hiA) :
    ∃ s s' : ℝ, (0 < s ∧ s < 1) ∧ (0 ≤ s' ∧ s' ≤ 1) ∧ HypH2 B A s ∧ HypG 1 B s s' := by
  simp only [g2WestCheck, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hc
  obtain ⟨hP, hM⟩ := hc
  rcases le_total 0 B.dev with h0 | h0
  · rcases hP with hP | ⟨⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩, a6⟩
    · exact absurd hP (not_sin_hi_neg haB h0 h2)
    · obtain ⟨lo', hpos, hlo'⟩ := ADom.pos_has haB h0 h1
      refine ⟨(p.sP : ℝ), (p.tP : ℝ), ⟨by exact_mod_cast a1, by exact_mod_cast a2⟩,
        ⟨by exact_mod_cast a3, by exact_mod_cast a4⟩,
        h2Part_sound a5 hB hA hpos hlo' h2 haA hA1 hA2, ?_⟩
      have hg := gPosCheck_sound (by norm_num) a6 haB h0 h2
      simp only [HypG]
      push_cast at hg
      linarith
  · rcases hM with hM | ⟨⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩, a6⟩
    · exact absurd hM (not_sin_lo_pos haB h0 h1)
    · obtain ⟨hi', hneg, hhi'⟩ := ADom.nonpos_has haB h0 h2
      refine ⟨(p.sM : ℝ), (p.tM : ℝ), ⟨by exact_mod_cast a1, by exact_mod_cast a2⟩,
        ⟨by exact_mod_cast a3, by exact_mod_cast a4⟩,
        h2Part_sound a5 hB hA hneg h1 hhi' haA hA1 hA2, ?_⟩
      have hg := gNegCheck_sound (by norm_num) a6 haB h0 h1
      simp only [HypG]
      push_cast at hg
      linarith

/-- Statement (k, 2) at an east corner holds on a product of frame domains that passes
`g2EastCheck`. -/
theorem g2East_sound {dB dA dC : FDom} {aB aA aC : ADom} {p : SPar}
    (hc : g2EastCheck dB dA dC aB aA aC p = true) {B A C : FPose} {lo hi loA hiA loC hiC : ℝ}
    (hB : dB.Has B) (hA : dA.Has A) (hC : dC.Has C) (haB : aB.Has lo hi) (h1 : lo ≤ B.dev)
    (h2 : B.dev ≤ hi) (haA : aA.Has loA hiA) (hA1 : loA ≤ A.dev) (hA2 : A.dev ≤ hiA)
    (haC : aC.Has loC hiC) (hC1 : loC ≤ C.dev) (hC2 : C.dev ≤ hiC) :
    ∃ s s' : ℝ, (0 < s ∧ s < 1) ∧ (0 < s' ∧ s' < 1) ∧ HypH2 B A s ∧ HypH3 B C s' ∧
      HypG 2 B s s' := by
  simp only [g2EastCheck, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hc
  obtain ⟨hP, hM⟩ := hc
  rcases le_total 0 B.dev with h0 | h0
  · rcases hP with hP | ⟨⟨⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩, a5'⟩, a6⟩
    · exact absurd hP (not_sin_hi_neg haB h0 h2)
    · obtain ⟨lo', hpos, hlo'⟩ := ADom.pos_has haB h0 h1
      refine ⟨(p.sP : ℝ), (p.tP : ℝ), ⟨by exact_mod_cast a1, by exact_mod_cast a2⟩,
        ⟨by exact_mod_cast a3, by exact_mod_cast a4⟩,
        h2Part_sound a5 hB hA hpos hlo' h2 haA hA1 hA2,
        h3Part_sound a5' hB hC hpos hlo' h2 haC hC1 hC2, ?_⟩
      have hg := gPosCheck_sound (by norm_num) a6 haB h0 h2
      simp only [HypG]
      push_cast at hg
      linarith
  · rcases hM with hM | ⟨⟨⟨⟨⟨⟨a1, a2⟩, a3⟩, a4⟩, a5⟩, a5'⟩, a6⟩
    · exact absurd hM (not_sin_lo_pos haB h0 h1)
    · obtain ⟨hi', hneg, hhi'⟩ := ADom.nonpos_has haB h0 h2
      refine ⟨(p.sM : ℝ), (p.tM : ℝ), ⟨by exact_mod_cast a1, by exact_mod_cast a2⟩,
        ⟨by exact_mod_cast a3, by exact_mod_cast a4⟩,
        h2Part_sound a5 hB hA hneg h1 hhi' haA hA1 hA2,
        h3Part_sound a5' hB hC hneg h1 hhi' haC hC1 hC2, ?_⟩
      have hg := gNegCheck_sound (by norm_num) a6 haB h0 h1
      simp only [HypG]
      push_cast at hg
      linarith

end Sq26.Leaf
