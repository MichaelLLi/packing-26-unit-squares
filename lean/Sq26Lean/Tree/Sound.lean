import Sq26Lean.Tree.Check
import Sq26Lean.Tree.Needs
import Sq26Lean.Leaf.Cone

/-!
Soundness of the checker for statement trees (agent L5).

The proof is an induction over the tree on top of an invariant of the state.  The invariant and
the soundness of the cut, the split and the leaf `E` belong to the soundness proof of the
exclusion checker (agent L1); they enter here as the hypothesis `TreeNeeds`, in terms of an
abstract invariant `Inv st F` of a state `st` and a family `F`.  What `TreeNeeds` asks of the
invariant at a leaf `H` is the union form (`PoseIn`): the centre of each tile lies in the hull of
the polygon of some bin whose cone contains the direction of the side angle.

Proved here: the step from the union form to the leaf domain that the checker computes
(`tileDom_has`), the leaf `H` (`leafOk_sound`), the induction over the tree (`runT_sound`), the
header lines `RHALF` (`applyHalf_inv`) and the main theorem `treeCheck_sound`.
-/

namespace Sq26.Tree

open SqCheck Sq26.Leaf Sq26.CoreLemma Real

/-! ### From the union form to the leaf domain -/

theorem le_qmax_left (a b : ℚ) : a ≤ qmax a b := by
  rw [qmax_eq_max]
  exact le_max_left _ _

theorem le_qmax_right (a b : ℚ) : b ≤ qmax a b := by
  rw [qmax_eq_max]
  exact le_max_right _ _

theorem le_foldr_max (f : SqCheck.Pt → ℚ) (init : ℚ) :
    ∀ ps : List SqCheck.Pt, init ≤ ps.foldr (fun q m => qmax (f q) m) init ∧
      ∀ v ∈ ps, f v ≤ ps.foldr (fun q m => qmax (f q) m) init
  | [] => ⟨le_refl _, fun v hv => by cases hv⟩
  | q :: qs => by
    obtain ⟨h1, h2⟩ := le_foldr_max f init qs
    refine ⟨le_trans h1 (le_qmax_right _ _), fun v hv => ?_⟩
    rcases List.mem_cons.1 hv with rfl | hv'
    · exact le_qmax_left _ _
    · exact le_trans (h2 v hv') (le_qmax_right _ _)

theorem le_maxOf (f : SqCheck.Pt → ℚ) {l : List SqCheck.Pt} {v : SqCheck.Pt} (hv : v ∈ l) :
    f v ≤ maxOf f l := by
  cases l with
  | nil => cases hv
  | cons p ps =>
    obtain ⟨h1, h2⟩ := le_foldr_max f (f p) ps
    rcases List.mem_cons.1 hv with rfl | hv'
    · exact h1
    · exact h2 v hv'

theorem lin_cast (a b : ℚ) (q : SqCheck.Pt) :
    ((lin a b q : ℚ) : ℝ) = (a : ℝ) * q.toR.1 + (b : ℝ) * q.toR.2 := by
  simp only [lin, SqCheck.Pt.toR]
  push_cast
  rfl

/-- A linear functional on the hull of a polygon is bounded by its largest value on a vertex
list that contains the vertices of the polygon. -/
theorem hull_le {P : Poly} {vs : List SqCheck.Pt} (hsub : ∀ q ∈ P, q ∈ vs) (a b : ℚ)
    {p : ℝ × ℝ} (hp : p ∈ hullR P) :
    (a : ℝ) * p.1 + (b : ℝ) * p.2 ≤ ((maxOf (lin a b) vs : ℚ) : ℝ) := by
  refine linear_le_of_mem_convexHull ?_ hp
  rintro x ⟨q, hq, rfl⟩
  rw [← lin_cast]
  exact_mod_cast le_maxOf (lin a b) (hsub q hq)

theorem octOf_mem {P : Poly} {vs : List SqCheck.Pt} (hsub : ∀ q ∈ P, q ∈ vs) {p : ℝ × ℝ}
    (hp : p ∈ hullR P) : (octOf vs).Mem p := by
  have h0 := hull_le hsub 1 0 hp
  have h1 := hull_le hsub (-1) 0 hp
  have h2 := hull_le hsub 0 1 hp
  have h3 := hull_le hsub 0 (-1) hp
  have h4 := hull_le hsub 1 1 hp
  have h5 := hull_le hsub (-1) (-1) hp
  have h6 := hull_le hsub (-1) 1 hp
  have h7 := hull_le hsub 1 (-1) hp
  push_cast at h0 h1 h2 h3 h4 h5 h6 h7
  simp only [Oct.Mem, octOf]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> linarith

theorem ne_nil_of_mem_hullR {P : Poly} {p : ℝ × ℝ} (hp : p ∈ hullR P) : P ≠ [] := by
  rintro rfl
  simp [hullR] at hp

/-- The direction `u / r` of a pair that passes `dirOk` is the direction of the angle
`2 arctan t` with `t = tHalf u r ∈ [0, 1]`. -/
theorem dirOk_spec {u : ℤ × ℤ} {r : ℤ} (h : dirOk u r = true) :
    0 ≤ ((tHalf u r : ℚ) : ℝ) ∧ ((tHalf u r : ℚ) : ℝ) ≤ 1 ∧
      cos (2 * arctan ((tHalf u r : ℚ) : ℝ)) = (u.1 : ℝ) / (r : ℝ) ∧
      sin (2 * arctan ((tHalf u r : ℚ) : ℝ)) = (u.2 : ℝ) / (r : ℝ) := by
  simp only [dirOk, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨hr, h1⟩, h2⟩, hn⟩ := h
  have hr' : (0 : ℝ) < (r : ℝ) := by exact_mod_cast hr
  have h1' : (0 : ℝ) ≤ (u.1 : ℝ) := by exact_mod_cast h1
  have h2' : (0 : ℝ) ≤ (u.2 : ℝ) := by exact_mod_cast h2
  have hn' : (u.1 : ℝ) * (u.1 : ℝ) + (u.2 : ℝ) * (u.2 : ℝ) = (r : ℝ) * (r : ℝ) := by
    exact_mod_cast hn
  have hpos : (0 : ℝ) < (r : ℝ) + (u.1 : ℝ) := by linarith
  have hq : (r : ℝ) + (u.1 : ℝ) ≠ 0 := hpos.ne'
  have hden : ((r : ℝ) + (u.1 : ℝ)) ^ 2 + (u.2 : ℝ) ^ 2 ≠ 0 := by
    have := sq_nonneg (u.2 : ℝ)
    have := pow_pos hpos 2
    exact ne_of_gt (by linarith)
  have ht : ((tHalf u r : ℚ) : ℝ) = (u.2 : ℝ) / ((r : ℝ) + (u.1 : ℝ)) := by
    simp only [tHalf]
    push_cast
    rfl
  rw [ht]
  refine ⟨div_nonneg h2' hpos.le, ?_, ?_, ?_⟩
  · rw [div_le_one hpos]
    nlinarith [mul_self_nonneg (u.1 : ℝ)]
  · rw [cos_two_arctan_div hq, div_eq_div_iff hden hr'.ne']
    linear_combination (-((r : ℝ) + (u.1 : ℝ))) * hn'
  · rw [sin_two_arctan_div hq, div_eq_div_iff hden hr'.ne']
    linear_combination (-(u.2 : ℝ)) * hn'

/-- A direction in the cone of a bin that passes `binOk` has, modulo `2π`, an angle in the run of
the bin. -/
theorem binOk_angle {geo : Geo} {a : ℕ} (hb : binOk geo a = true) (tilted : Bool) {θ : ℝ}
    (hin : InBin (geo.U.getD a (1, 0)) (geo.U.getD (a + 1) (1, 0)) (geo.R.getD a 1)
      (geo.R.getD (a + 1) 1) (cos θ) (sin θ)) :
    ∃ m : ℤ, (binRun geo tilted a).Has (θ - (m : ℝ) * (2 * π)) := by
  simp only [binOk, Bool.and_eq_true, decide_eq_true_eq] at hb
  obtain ⟨⟨hda, hdb⟩, hle⟩ := hb
  obtain ⟨a0, -, ca, sa⟩ := dirOk_spec hda
  obtain ⟨-, b1, cb, sb⟩ := dirOk_spec hdb
  obtain ⟨α, β, hα, hβ, -, hC, hS⟩ := hin
  have hle' : ((tHalf (geo.U.getD a (1, 0)) (geo.R.getD a 1) : ℚ) : ℝ)
      ≤ ((tHalf (geo.U.getD (a + 1) (1, 0)) (geo.R.getD (a + 1) 1) : ℚ) : ℝ) := by
    exact_mod_cast hle
  rw [← ca, ← cb] at hC
  rw [← sa, ← sb] at hS
  obtain ⟨m, h1, h2⟩ := angle_of_cone (two_arctan_nonneg a0) (two_arctan_mono hle')
    (two_arctan_le b1) hα hβ hC hS
  exact ⟨m, h1, h2⟩

/-- **From the union form to the leaf domain.**  If the pose of tile `i` lies in the state, it
lies in the tile domain that the checker computes from the state, with the side angle taken
modulo `2π`. -/
theorem tileDom_has {geo : Geo} {tilted : Bool} {st : State} {i : ℕ} {t : RTile}
    (h : tileDom geo tilted (st.getD i #[]) = some t) {p : ℝ × ℝ} {θ : ℝ}
    (hp : PoseIn geo st i p θ) : ∃ m : ℤ, t.Has p (θ - (m : ℝ) * (2 * π)) := by
  obtain ⟨a, haK, hmem, hbin⟩ := hp
  have hP : getPoly st i a = (st.getD i #[]).getD a [] := rfl
  rw [hP] at hmem
  have hne := ne_nil_of_mem_hullR hmem
  have hlive : a ∈ liveBins geo.K (st.getD i #[]) := by
    simp only [liveBins, List.mem_filter, List.mem_range]
    refine ⟨haK, ?_⟩
    cases hrow : (st.getD i #[]).getD a [] with
    | nil => exact absurd hrow hne
    | cons q qs => rfl
  unfold tileDom at h
  simp only at h
  split_ifs at h with h1 h2
  injection h with h
  subst h
  have hall : ∀ b ∈ liveBins geo.K (st.getD i #[]), binOk geo b = true := by
    simpa using h2
  obtain ⟨m, hm⟩ := binOk_angle (hall a hlive) tilted hbin
  refine ⟨m, ?_, binRun geo tilted a, List.mem_map_of_mem hlive, hm⟩
  exact octOf_mem (fun q hq => List.mem_flatMap.2 ⟨a, List.mem_range.2 haK, hq⟩) hmem

/-! ### The leaf `H` -/

theorem isDev_of_sub {j : Role} {θ d : ℝ} {m : ℤ} (h : IsDev j (θ - (m : ℝ) * (2 * π)) d) :
    IsDev j θ d := by
  obtain ⟨hd, n, hn⟩ := h
  refine ⟨hd, n + 4 * m, ?_⟩
  push_cast
  linarith

/-- The deviation of a square whose pose lies in a tile domain modulo `2π`. -/
theorem exists_dev_mod {tilted : Bool} {t : RTile} (hok : t.ok tilted = true) {j : Role}
    (hj : roleBase j = baseOf tilted) {p : ℝ × ℝ} {θ : ℝ}
    (h : ∃ m : ℤ, t.Has p (θ - (m : ℝ) * (2 * π))) : ∃ d : ℝ, IsDev j θ d ∧ t.tile.Has p d := by
  obtain ⟨m, hm⟩ := h
  obtain ⟨d, hd, ht⟩ := RTile.exists_dev hok hj hm
  exact ⟨d, isDev_of_sub hd, ht⟩

/-- The role that a tile number carries in the statement of a tree. -/
def Sel.roleTile (s : Sel) : Role → ℕ
  | .A _ => s.tA
  | .B _ => s.tB
  | .T _ => s.tT
  | .CSE => s.tC
  | .CNE => s.tC
  | .Z => s.tZ

/-- The column role of an east corner. -/
def Sel.roleC (s : Sel) : Role :=
  match s.north with
  | true => Role.CNE
  | false => Role.CSE

/-- The statement of LEAF_SPEC.md Section 3 that the tree proves, as a predicate of L2's
`LeafInterface.lean`. -/
def Sel.Stmt (s : Sel) (c : Role → Sq26.Pt) (θ : Role → ℝ) : Prop :=
  if s.group = 1 then LeafStmt1 s.h s.k c θ
  else if s.east = true then LeafStmt2E s.h s.k s.roleC c θ
  else LeafStmt2W s.h s.k c θ

theorem Sel.roleBase_roleC (s : Sel) : roleBase s.roleC = 0 := by
  unfold Sel.roleC
  cases s.north <;> rfl

/-- **The leaf `H`.**  If the leaf test accepts the state of a node, the statement holds for every
family whose poses lie in the state in the union form. -/
theorem leafOk_sound {geo : Geo} {n : ℕ} {s : Sel} {st : State} (hl : leafOk geo n s st = true)
    {pos : ℕ → ℝ × ℝ} {ang : ℕ → ℝ} (hpose : ∀ i, i < n → PoseIn geo st i (pos i) (ang i)) :
    s.Stmt (fun j => pos (s.roleTile j)) (fun j => ang (s.roleTile j)) := by
  unfold leafOk at hl
  unfold Sel.Stmt
  split_ifs at hl with hg he
  · have hg' : s.group = 1 := by simpa using hg
    rw [if_pos hg']
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hl
    obtain ⟨⟨⟨hB, hT⟩, hZ⟩, hm⟩ := hl
    split at hm
    · rename_i B T Z eB eT eZ
      rw [rleafCheck1_sel] at hm
      simp only [rleafCheck1, rleafCheck1B, Bool.and_eq_true] at hm
      obtain ⟨⟨⟨oB, oT⟩, oZ⟩, hh⟩ := hm
      obtain ⟨dB, iB, mB⟩ := exists_dev_mod oB (j := .B s.k) rfl (tileDom_has eB (hpose _ hB))
      obtain ⟨dT, iT, mT⟩ := exists_dev_mod oT (j := .T s.k) rfl (tileDom_has eT (hpose _ hT))
      obtain ⟨dZ, iZ, mZ⟩ := exists_dev_mod oZ (j := .Z) rfl (tileDom_has eZ (hpose _ hZ))
      exact ⟨dB, dT, dZ, iB, iT, iZ, leafCheck1_sound hh mB mT mZ⟩
    · cases hm
  · have hg' : ¬ s.group = 1 := by simpa using hg
    rw [if_neg hg', if_pos he]
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hl
    obtain ⟨⟨⟨hB, hA⟩, hC⟩, hm⟩ := hl
    split at hm
    · rename_i B A C eB eA eC
      rw [rleafCheck2E_sel] at hm
      simp only [rleafCheck2E, rleafCheck2EB, Bool.and_eq_true] at hm
      obtain ⟨⟨⟨oB, oA⟩, oC⟩, hh⟩ := hm
      obtain ⟨dB, iB, mB⟩ := exists_dev_mod oB (j := .B s.k) rfl (tileDom_has eB (hpose _ hB))
      obtain ⟨dA, iA, mA⟩ := exists_dev_mod oA (j := .A s.k) rfl (tileDom_has eA (hpose _ hA))
      have hCt : s.roleTile s.roleC = s.tC := by
        unfold Sel.roleC
        cases s.north <;> rfl
      have hC' := tileDom_has eC (hpose _ hC)
      rw [← hCt] at hC'
      obtain ⟨dC, iC, mC⟩ := exists_dev_mod oC (j := s.roleC) s.roleBase_roleC hC'
      exact ⟨dB, dA, dC, iB, iA, iC,
        leafCheck2EAuto_sound (d := ⟨B.tile, A.tile, C.tile⟩) hh mB mA mC⟩
    · cases hm
  · have hg' : ¬ s.group = 1 := by simpa using hg
    rw [if_neg hg', if_neg he]
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hl
    obtain ⟨⟨hB, hA⟩, hm⟩ := hl
    split at hm
    · rename_i B A eB eA
      rw [rleafCheck2W_sel] at hm
      simp only [rleafCheck2W, rleafCheck2WB, Bool.and_eq_true] at hm
      obtain ⟨⟨oB, oA⟩, hh⟩ := hm
      obtain ⟨dB, iB, mB⟩ := exists_dev_mod oB (j := .B s.k) rfl (tileDom_has eB (hpose _ hB))
      obtain ⟨dA, iA, mA⟩ := exists_dev_mod oA (j := .A s.k) rfl (tileDom_has eA (hpose _ hA))
      exact ⟨dB, dA, iB, iA, leafCheck2WAuto_sound (d := ⟨B.tile, A.tile⟩) hh mB mA⟩
    · cases hm

/-! ### The induction over the tree -/

theorem idx_some {i : ℤ} {n k : ℕ} (h : idx? i n = some k) : k < n := by
  unfold idx? at h
  split at h
  · rename_i hc
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
    injection h with h
    omega
  · cases h

/-- **Induction over the tree.**  If the invariant is preserved by accepted cuts, covered by the
children of a split, contradicted at a leaf `E` and implies the statement `S` at an accepted leaf
`H`, then an accepted subtree proves `S` for every family that satisfies the invariant at its
root. -/
theorem runT_sound {env : Env} {leafOk : State → Bool} {Fam : Type*} {Inv : State → Fam → Prop}
    {S : Fam → Prop}
    (hcut : ∀ st used i a A B C r su, stepCut env st used i a A B C r = .ok su →
      ∀ F, Inv st F → Inv su.1 F)
    (hsplit : ∀ st (i : ℕ) (kind v : ℤ), i < env.ctx.tiles.size →
      (kind = 0 ∨ kind = 1 ∨ kind = 2) → ∀ F, Inv st F →
        Inv (st.modify i (splitRow kind v 0)) F ∨ Inv (st.modify i (splitRow kind v 1)) F)
    (hE : ∀ st (i : ℕ), i < env.ctx.tiles.size → (st.getD i #[]).all (·.isEmpty) = true →
      ∀ F, ¬ Inv st F)
    (hH : ∀ st, leafOk st = true → ∀ F, Inv st F → S F) :
    ∀ (fuel : ℕ) (st : State) (steps : List TStep) (used : List ℕ)
      (res : List TStep × List ℕ), runT env leafOk fuel st steps used = .ok res →
      ∀ F, Inv st F → S F := by
  intro fuel
  induction fuel with
  | zero =>
    intro st steps used res h
    simp [runT] at h
  | succ n ih =>
    intro st steps used res h F hF
    cases steps with
    | nil => simp [runT] at h
    | cons s rest =>
      cases s with
      | cut i a A B C r =>
        simp only [runT] at h
        split at h
        · cases h
        · rename_i su hsu
          exact ih _ _ _ _ h F (hcut _ _ _ _ _ _ _ _ _ hsu F hF)
      | leaf i =>
        simp only [runT] at h
        split at h
        · cases h
        · rename_i i' hi
          split at h
          · rename_i hall
            exact absurd hF (hE st i' (idx_some hi) hall F)
          · cases h
      | hleaf =>
        simp only [runT] at h
        split at h
        · rename_i hl
          exact hH st hl F hF
        · cases h
      | split i kind v =>
        simp only [runT] at h
        split at h
        · cases h
        · rename_i i' hi
          split at h
          · cases h
          · rename_i hk
            have hk2 : ¬kind = 0 → ¬kind = 1 → kind = 2 := by simpa using hk
            have hk' : kind = 0 ∨ kind = 1 ∨ kind = 2 := by
              by_cases h0 : kind = 0
              · exact Or.inl h0
              · by_cases h1 : kind = 1
                · exact Or.inr (Or.inl h1)
                · exact Or.inr (Or.inr (hk2 h0 h1))
            split at h
            · cases h
            · rename_i ru hru
              rcases hsplit st i' kind v (idx_some hi) hk' F hF with h0 | h1
              · exact ih _ _ _ _ hru F h0
              · exact ih _ _ _ _ h F h1

/-! ### The header lines `RHALF` -/

theorem applyHalf_inv {ntiles : ℕ} {Fam : Type*} {pos : Fam → ℕ → ℝ × ℝ}
    {Inv : State → Fam → Prop}
    (hhalf : ∀ st (i : ℕ) (A B C : ℤ), i < ntiles → ∀ F, Inv st F →
      (A : ℝ) * (pos F i).1 + (B : ℝ) * (pos F i).2 ≤ (C : ℝ) / 1024 →
      Inv (st.modify i (halfRow A B C)) F) (F : Fam) :
    ∀ (rh : List (Int × Int × Int × Int)) (st st0 : State), applyHalf ntiles st rh = some st0 →
      Inv st F →
      (∀ r ∈ rh, ∀ i, idx? r.1 ntiles = some i →
        (r.2.1 : ℝ) * (pos F i).1 + (r.2.2.1 : ℝ) * (pos F i).2 ≤ (r.2.2.2 : ℝ) / 1024) →
      Inv st0 F
  | [], st, st0, h, hI, _ => by
    simp only [applyHalf] at h
    injection h with h
    subst h
    exact hI
  | r :: rest, st, st0, h, hI, hr => by
    rw [applyHalf] at h
    split at h
    · cases h
    · rename_i i hi
      split at h
      · cases h
      · exact applyHalf_inv hhalf F rest _ st0 h
          (hhalf st i _ _ _ (idx_some hi) F hI (hr r (List.mem_cons_self) i hi))
          (fun r' hr' => hr r' (List.mem_cons_of_mem _ hr'))

/-! ### The main theorem -/

/-- The restriction of the lines `RHALF` for a family with centres `pos` (indexed by tile
number). -/
def HalfOK (ntiles : ℕ) (rhalf : List (Int × Int × Int × Int)) (pos : ℕ → ℝ × ℝ) : Prop :=
  ∀ r ∈ rhalf, ∀ i, idx? r.1 ntiles = some i →
    (r.2.1 : ℝ) * (pos i).1 + (r.2.2.1 : ℝ) * (pos i).2 ≤ (r.2.2.2 : ℝ) / 1024

/-- **Soundness of the checker for statement trees.**  Let the certificate `tc` with the
statement `s` be accepted, let `ctx` be the context of its header, and let the invariant `Inv`
satisfy `TreeNeeds`.  Then every family `F` that satisfies the restrictions of the header (the
side angle of every tile in a kept bin, the centre of every restricted tile in its half-plane)
satisfies the statement of the tree: `LeafStmt1`, `LeafStmt2W` or `LeafStmt2E` for the squares of
the tiles that carry the roles. -/
theorem treeCheck_sound {tc : TCert} {s : Sel} {ctx : Ctx} (hctx : mkCtx tc.cert = .ok ctx)
    {Fam : Type*} {pos : Fam → ℕ → ℝ × ℝ} {ang : Fam → ℕ → ℝ} {Inv : State → Fam → Prop}
    (needs : TreeNeeds ⟨ctx, mkPairTab ctx.geo.inner⟩
      (rootState tc.cert.L ctx.geo ctx.tiles.size) pos ang Inv)
    (hacc : treeCheck tc s = true) (F : Fam)
    (hbins : BinsOK ctx.geo ctx.tiles.size tc.rbins (ang F))
    (hhalf : HalfOK ctx.tiles.size tc.rhalf (pos F)) :
    s.Stmt (fun j => pos F (s.roleTile j)) (fun j => ang F (s.roleTile j)) := by
  unfold treeCheck at hacc
  rw [hctx] at hacc
  simp only at hacc
  split at hacc
  · cases hacc
  · rename_i st0 hst0
    split at hacc
    · cases hacc
    · rename_i res hres
      have hroot : Inv st0 F :=
        applyHalf_inv needs.half F tc.rhalf _ st0 hst0 (needs.root tc.rbins F hbins) hhalf
      exact runT_sound (S := fun F => s.Stmt (fun j => pos F (s.roleTile j))
          (fun j => ang F (s.roleTile j))) needs.cut needs.split needs.leafE
        (fun st hl F hF => leafOk_sound hl (needs.pose st F hF)) _ _ _ _ _ hres F hroot

end Sq26.Tree

#print axioms Sq26.Tree.treeCheck_sound
