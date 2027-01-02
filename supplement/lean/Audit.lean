module
public import Theorem21
public import StandardStep

/-! 用原始增广拉格朗日函数明确写出三次最小化、可行初值与乘子更新。 -/
@[expose] public section
noncomputable section
namespace Slack42.Audit
open Filter Topology Matrix

def augmented (P Q : Mat) (x y z l : V) : ℝ :=
  let r := x + y + z - ((1,0,0) : V)
  ((coords x ⬝ᵥ (P *ᵥ coords x)) / 2 + dot (0,-1,-1) x) +
  ((coords y ⬝ᵥ (Q *ᵥ coords y)) / 2 + dot (0,-1,-1) y) +
  (dot r r / 2 - dot l r)

theorem direct_ADMM (t : ℝ) (ht : 0 < t) :
    ∃ (P Q : Matrix (Fin 3) (Fin 3) ℝ) (x y z l : ℕ → V),
      P.PosDef ∧ Q.PosDef ∧ x 0 + y 0 + z 0 = (1,0,0) ∧
      (∀ n, 0 ≤ (z n).1 ∧ 0 ≤ (z n).2.1 ∧ 0 ≤ (z n).2.2) ∧
      (∀ n, (∀ u, augmented P Q (x (n+1)) (y n) (z n) (l n) ≤
                    augmented P Q u (y n) (z n) (l n)) ∧
            (∀ u, augmented P Q (x (n+1)) (y (n+1)) (z n) (l n) ≤
                    augmented P Q (x (n+1)) u (z n) (l n)) ∧
            (∀ u : V, (0 ≤ u.1 ∧ 0 ≤ u.2.1 ∧ 0 ≤ u.2.2) →
              augmented P Q (x (n+1)) (y (n+1)) (z (n+1)) (l n) ≤
                augmented P Q (x (n+1)) (y (n+1)) u (l n)) ∧
            l (n+1) = l n - t • (x (n+1) + y (n+1) + z (n+1) - (1,0,0))) ∧
      Bornology.IsBounded (Set.range (fun n => (x n, y n, z n, l n))) ∧
      (¬ ∃ limit : V × V × V × V, Tendsto (fun n => (x n,y n,z n,l n)) atTop (𝓝 limit)) ∧
      (∀ v, IsKKT (formOf P) (formOf Q) v ↔ v = (0,0,rhs,dual)) ∧
      (∃ r ε, 0 < r ∧ Orbit t r ε (fun n => (x n,y n,z n,l n))) := by
  have pos : ∀ᶠ r : ℝ in 𝓝[>] (0:ℝ), 0 < r := self_mem_nhdsWithin
  obtain ⟨r,hr,P,Q,hP,hQ,hk,he⟩ :=
    (pos.and (matrix_counterexample t ht)).exists
  obtain ⟨ε,h0,hw,hb,hn,ho⟩ := he.exists
  let w := path t r ε
  refine ⟨P,Q,fun n => (w n).1,fun n => (w n).2.1,fun n => (w n).2.2.1,
    fun n => (w n).2.2.2,hP,hQ,h0.1,?_,?_,hb,hn,hk,r,ε,hr,ho⟩
  · rintro (_ | n)
    · exact h0.2
    · exact (hw n).2.2.1
  · intro n
    exact ⟨(hw n).1,(hw n).2.1,(hw n).2.2.2.1,(hw n).2.2.2.2⟩

end Slack42.Audit
end
end

#print axioms Slack42.rotating
#print axioms Slack42.gram_positive
#print axioms Slack42.interpolate
#print axioms Slack42.parameter_choice
#print axioms Slack42.good_zero
#print axioms Slack42.forms
#print axioms Slack42.exact_sweep
#print axioms Slack42.hessian_positive
#print axioms Slack42.unique_kkt
#print axioms Slack42.start_near
#print axioms Slack42.residual_sq
#print axioms Slack42.Orbit.positive_residual
#print axioms Slack42.matrix_counterexample
#print axioms Slack42.theorem_4_2
#print axioms Slack42.no_uniform_step
#print axioms Slack42.Audit.direct_ADMM
#print axioms PaperScope.theorem_2_1
#print axioms Slack42.Standard.good_standard
#print axioms Slack42.Standard.signs
#print axioms Slack42.Standard.scaled_trace
#print axioms Slack42.Standard.multiplier_injective
#print axioms Slack42.Standard.aperiodic_ADMM
