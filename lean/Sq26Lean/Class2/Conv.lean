import Sq26Lean.Class.Trees

/-!
From the statement of a tree to the statements of the class theorem (agent L1, helper 21).

A tree of the pattern `p` with the header `cert` proves `(p.sel cert east north group mu).Stmt` for
the centres and angles read by tile number.  If the centre and the angle of the tile of every role
are the centre `c j` and the angle `θ j` of the role, this is the statement `LeafStmt1`,
`LeafStmt2W` or `LeafStmt2E` for `c`, `θ`.  The statements read only the roles of their corner,
the role `Z` and the column role.
-/

namespace Sq26.Tree

open SqCheck CoreLemma

theorem conv1 {p : PatTrees} {cert : Cert} {east north : Bool} {mu : ℚ} {pc : ℕ → ℝ × ℝ}
    {pθ : ℕ → ℝ} {c : Role → ℝ × ℝ} {θ : Role → ℝ}
    (hc : ∀ j : Role, pc (tileOf cert (p.mark (roleIdx j))) = c j)
    (hθ : ∀ j : Role, pθ (tileOf cert (p.mark (roleIdx j))) = θ j)
    (h : (p.sel cert east north 1 mu).Stmt
      (fun j => pc ((p.sel cert east north 1 mu).roleTile j))
      (fun j => pθ ((p.sel cert east north 1 mu).roleTile j))) :
    LeafStmt1 ⟨p.sw, p.fx, p.fy⟩ (cornerOf east north) c θ := by
  have ec : c = fun j => pc (tileOf cert (p.mark (roleIdx j))) := funext fun j => (hc j).symm
  have eθ : θ = fun j => pθ (tileOf cert (p.mark (roleIdx j))) := funext fun j => (hθ j).symm
  subst ec eθ
  unfold Sel.Stmt at h
  rw [ite_eq_left (show (p.sel cert east north 1 mu).group = 1 from rfl)] at h
  unfold LeafStmt1 at h ⊢
  cases east <;> cases north <;> exact h

theorem conv2W {p : PatTrees} {cert : Cert} {north : Bool} {mu : ℚ} {pc : ℕ → ℝ × ℝ}
    {pθ : ℕ → ℝ} {c : Role → ℝ × ℝ} {θ : Role → ℝ}
    (hc : ∀ j : Role, pc (tileOf cert (p.mark (roleIdx j))) = c j)
    (hθ : ∀ j : Role, pθ (tileOf cert (p.mark (roleIdx j))) = θ j)
    (h : (p.sel cert false north 2 mu).Stmt
      (fun j => pc ((p.sel cert false north 2 mu).roleTile j))
      (fun j => pθ ((p.sel cert false north 2 mu).roleTile j))) :
    LeafStmt2W ⟨p.sw, p.fx, p.fy⟩ (cornerOf false north) c θ := by
  have ec : c = fun j => pc (tileOf cert (p.mark (roleIdx j))) := funext fun j => (hc j).symm
  have eθ : θ = fun j => pθ (tileOf cert (p.mark (roleIdx j))) := funext fun j => (hθ j).symm
  subst ec eθ
  unfold Sel.Stmt at h
  rw [ite_eq_right (show ¬ (p.sel cert false north 2 mu).group = 1 from by simp [PatTrees.sel]),
    ite_eq_right (show ¬ (p.sel cert false north 2 mu).east = true from by simp [PatTrees.sel])] at h
  unfold LeafStmt2W at h ⊢
  cases north <;> exact h

theorem conv2E {p : PatTrees} {cert : Cert} {north : Bool} {mu : ℚ} {pc : ℕ → ℝ × ℝ}
    {pθ : ℕ → ℝ} {c : Role → ℝ × ℝ} {θ : Role → ℝ}
    (hc : ∀ j : Role, pc (tileOf cert (p.mark (roleIdx j))) = c j)
    (hθ : ∀ j : Role, pθ (tileOf cert (p.mark (roleIdx j))) = θ j)
    (h : (p.sel cert true north 2 mu).Stmt
      (fun j => pc ((p.sel cert true north 2 mu).roleTile j))
      (fun j => pθ ((p.sel cert true north 2 mu).roleTile j))) :
    LeafStmt2E ⟨p.sw, p.fx, p.fy⟩ (cornerOf true north) (cond north Role.CNE Role.CSE) c θ := by
  have ec : c = fun j => pc (tileOf cert (p.mark (roleIdx j))) := funext fun j => (hc j).symm
  have eθ : θ = fun j => pθ (tileOf cert (p.mark (roleIdx j))) := funext fun j => (hθ j).symm
  subst ec eθ
  unfold Sel.Stmt at h
  rw [ite_eq_right (show ¬ (p.sel cert true north 2 mu).group = 1 from by simp [PatTrees.sel]),
    ite_eq_left (show (p.sel cert true north 2 mu).east = true from rfl)] at h
  unfold LeafStmt2E at h ⊢
  cases north <;> exact h

end Sq26.Tree
