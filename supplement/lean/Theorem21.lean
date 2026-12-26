module

public import Complete

public section
open Filter Topology
open Slack42

namespace PaperScope

/-- 对应当前稿定理 2.1。先固定步长和两个矩阵，再任取初值邻域。
    IsStep 使用原始的三个极小化条件和乘子更新。 -/
theorem theorem_2_1 (t : ℝ) (ht : 0 < t) :
    ∃ P Q : Mat, P.PosDef ∧ Q.PosDef ∧
      (∀ w, IsKKT (formOf P) (formOf Q) w ↔ w = (0,0,rhs,dual)) ∧
      ∀ δ : ℝ, 0 < δ → ∃ w : ℕ → State,
        dist (w 0) (0,0,rhs,dual) < δ ∧ Feasible (w 0) ∧
        (∀ n, IsStep (formOf P) (formOf Q) t (w n) (w (n+1))) ∧
        Bornology.IsBounded (Set.range w) ∧
        (¬ ∃ a, Tendsto w atTop (𝓝 a)) ∧
        (∀ n, strictBranch (w n) (w (n+1))) ∧
        ∃ c : ℝ, 0 < c ∧ ∀ n : ℕ,
          dot (residual (w (n+1))) (residual (w (n+1))) = c := by
  obtain ⟨r,P,Q,hP,hQ,unique,realizes⟩ := (matrix_counterexample t ht).exists
  refine ⟨P,Q,hP,hQ,unique,?_⟩
  intro δ hδ
  have near : ∀ᶠ ε in 𝓝[>] (0 : ℝ),
      dist (path t r ε 0) (0,0,rhs,dual) < δ :=
    (Metric.tendsto_nhds.mp (start_near t r)) δ hδ
  obtain ⟨ε,close,feas,steps,bounded,diverges,orbit⟩ := (near.and realizes).exists
  refine ⟨path t r ε, close, feas, steps, bounded, diverges, orbit.branch,
    98 * (1 - cosine r) * ε^2, ?_, orbit.distance⟩
  simpa only [orbit.distance] using orbit.positive_residual 0

end PaperScope

#print axioms PaperScope.theorem_2_1
end
