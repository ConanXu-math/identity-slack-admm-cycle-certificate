module
public import Aperiodic
public import StandardData
public import Complete

/-! 第 2.4 节的标准步长算例，参数 r = 1/20，半径 ε = 1/100。 -/
@[expose] public section
noncomputable section
open Filter Topology
namespace Slack42.Standard

/-- 在整个相位方框上验证严格投影符号，包含半径 1/100 的圆。 -/
theorem signs (p : Phase) (hp : ‖p‖ ≤ 1/100) : StrictAt 1 (1/20) p := by
  have hn : normal 1 (1/20) p = L 1 p := by
    simpa only [normal, one_smul] using (multiplier 1 (1/20) p).symm
  rw [Prod.norm_def, Real.norm_eq_abs, Real.norm_eq_abs, max_le_iff, abs_le, abs_le] at hp
  obtain ⟨⟨_, hx⟩, hy, hy'⟩ := hp
  obtain ⟨ha,ha',hb,hb'⟩ := bounds
  unfold StrictAt
  rw [hn]
  simp only [Z, L]
  refine ⟨?_, by linarith only [hx], by linarith only [hy']⟩
  have ax := mul_le_mul_of_nonneg_left hx (show 0 ≤ a 1 (1/20) by linarith only [ha])
  have by₂ := mul_le_mul_of_nonneg_left hy (show 0 ≤ b 1 (1/20) by linarith only [hb])
  linarith only [ax, by₂, ha', hb']

def trajectory : ℕ → State := path 1 (1/20) (1/100)

/-- 第零步只改动 x，因此乘子的显式表示对 n = 0 也成立。 -/
theorem multiplier_eq (n : ℕ) :
    (trajectory n).2.2.2 =
      (0, -1 + 7/100 * (point n).1, -1 + 7/100 * (point n).2) := by
  unfold trajectory path
  rw [sameTail]
  change L 1 (phase (1/20) (1/100) n) = _
  have rot : nextPhase (1/20) = spin (399/401) (-(40/401)) := by
    unfold nextPhase
    rw [cosine_eq, sine_eq]
  rw [phase, rot]
  change ((0 : ℝ), -1 + 7*1*(1/100 * (point n).1), -1 + 7*1*(1/100 * (point n).2)) = _
  ext <;> simp <;> ring

theorem multiplier_injective : Function.Injective (fun n => (trajectory n).2.2.2) := by
  intro m n heq
  change (trajectory m).2.2.2 = (trajectory n).2.2.2 at heq
  rw [multiplier_eq, multiplier_eq] at heq
  have h := congrArg (fun x : V => x.2.1) heq
  apply first_injective
  change (point m).1 = (point n).1
  change -1 + 7/100 * (point m).1 = -1 + 7/100 * (point n).1 at h
  linarith only [h]

theorem state_injective : Function.Injective trajectory :=
  fun _ _ h => multiplier_injective (congrArg (fun w : State => w.2.2.2) h)

/-- 同一条轨道满足原问题的三次极小化与乘子更新，且任何两步均不重合。 -/
theorem aperiodic_ADMM :
    ∃ P Q : Mat, P.PosDef ∧ Q.PosDef ∧
      (∀ w, IsKKT (formOf P) (formOf Q) w ↔ w = (0,0,rhs,dual)) ∧
      Feasible (trajectory 0) ∧
      (∀ n, IsStep (formOf P) (formOf Q) 1 (trajectory n) (trajectory (n+1))) ∧
      Bornology.IsBounded (Set.range trajectory) ∧
      (¬ ∃ l, Tendsto trajectory atTop (𝓝 l)) ∧
      Function.Injective trajectory ∧ Function.Injective (fun n => (trajectory n).2.2.2) ∧
      (∀ n, strictBranch (trajectory n) (trajectory (n+1))) ∧
      ∀ n, dot (residual (trajectory (n+1))) (residual (trajectory (n+1))) = 49/1002500 := by
  obtain ⟨F,G,hF,hG,Fx,Fy,Gx,Gy⟩ := forms 1 (1/20) (by norm_num) good_standard
  have result : Realizes F G 1 (1/20) (1/100) :=
    realizes_of_signs (by norm_num) (by norm_num) (by norm_num) hF hG Fx Fy Gx Gy signs
  obtain ⟨feas,steps,bounded,diverges,orbit⟩ := result
  refine ⟨hessian F, hessian G, hessian_positive hF, hessian_positive hG, ?_⟩
  rw [represents hF, represents hG]
  refine ⟨unique_kkt hF hG, feas, steps, bounded, diverges, state_injective,
    multiplier_injective, orbit.branch, ?_⟩
  intro n
  unfold trajectory
  rw [orbit.distance, cosine_eq]
  norm_num

end Slack42.Standard
end
end
