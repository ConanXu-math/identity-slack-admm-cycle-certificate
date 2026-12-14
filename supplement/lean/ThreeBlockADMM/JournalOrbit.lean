module

public import Mathlib

/-!
# 命题 2.1 的周期判据与局部吸引性

`f` 是分块迭代，`lift` 从当前分块变量计算下一步的完整变量。
局部吸引性采用由正定矩阵 P 诱导的范数，输入条件为严格的平方范数下降。
-/

@[expose] public section
open Filter Topology Metric
namespace ThreeBlockADMM.Journal

variable {X Y D : Type*} {p : ℕ}

/-- 逐步核对投影分支。每个仿射分支只需在其有效区域内与原迭代一致。 -/
theorem realize (f : X → X) (branch : D → X → X) (select : X → D)
    (word : ℕ → D) (s : ℕ → X)
    (valid : ∀ x, f x = branch (select x) x)
    (signs : ∀ j < p, select (s j) = word j)
    (steps : ∀ j < p, s (j+1) = branch (word j) (s j)) :
    ∀ j ≤ p, f^[j] (s 0) = s j := by
  intro j hj
  induction j with
  | zero => rfl
  | succ j ih =>
    rw [Function.iterate_succ_apply', ih (by omega), valid, signs j hj, steps j hj]

theorem least_return {f : X → X} {a : X} (select : X → D)
    (minimal : (∀ j, 0 < j → j < p → f^[j] a ≠ a) ∨
      (∀ j, 0 < j → j < p → ∃ k, select (f^[k+j] a) ≠ select (f^[k] a))) :
    ∀ j, 0 < j → j < p → f^[j] a ≠ a := by
  rcases minimal with h | h
  · exact h
  intro j hj hjp he
  obtain ⟨k, hk⟩ := h j hj hjp
  exact hk (by rw [Function.iterate_add_apply, he])

/-- 分块变量在第 p 步闭合。完整变量的相位从下一步开始编号。 -/
theorem reconstruct {f : X → X} {a : X} (hp : 1 < p)
    (closed : f^[p] a = a) (least : ∀ j, 0 < j → j < p → f^[j] a ≠ a)
    (lift : X → Y) (project : Y → X) (step : Y → Y)
    (project_lift : ∀ x, project (lift x) = f x)
    (advance : ∀ x, step (lift x) = lift (f x)) :
    let w := fun k : ℕ => lift (f^[k] a)
    (∀ k, w (k+1) = step (w k)) ∧ Function.Periodic w p ∧
    (∀ j, 0 < j → j < p → w j ≠ w 0) ∧ (∀ k, step (w k) ≠ w k) := by
  let w := fun k : ℕ => lift (f^[k] a)
  have hs : ∀ k, w (k+1) = step (w k) := by
    intro k
    simp only [w, Function.iterate_succ_apply', advance]
  have per : Function.Periodic w p := by
    intro k
    simp only [w, Function.iterate_add_apply, closed]
  have hn : ∀ j, 0 < j → j < p → w j ≠ w 0 := by
    intro j hj hjp h
    have e := congrArg project h
    simp only [w, project_lift, Function.iterate_zero_apply] at e
    have b := congrArg (f^[p-1]) e
    rw [← Function.iterate_succ_apply, ← Function.iterate_succ_apply,
      show (p-1).succ = p by omega, ← Function.iterate_add_apply,
      Nat.add_comm p j, Function.iterate_add_apply, closed] at b
    exact least j hj hjp b
  refine ⟨hs, per, hn, ?_⟩
  intro k h
  have stuck : ∀ j, w (k+j) = w k := by
    intro j
    induction j with
    | zero => rfl
    | succ j ih => rw [Nat.add_succ, hs, ih, h]
  have hk : k ≤ k * p := Nat.le_mul_of_pos_right _ (by omega)
  have e : w 0 = w k := by
    have b := stuck (k*p-k)
    rw [Nat.add_sub_of_le hk] at b
    simpa only [Nat.cast_id, Nat.zero_add] using ((per.nat_mul k 0).symm.trans
      (by simpa only [Nat.cast_id, Nat.zero_add] using b))
  exact hn 1 (by decide) hp (by rw [show w 1 = step (w 0) from hs 0, e, h])

theorem finite_orbit {w : ℕ → Y} (hp : 0 < p) (hw : Function.Periodic w p) :
    (Set.range w).Finite := by
  apply ((Set.finite_Iio p).image w).subset
  rintro _ ⟨k, rfl⟩
  exact ⟨k % p, Nat.mod_lt _ hp, hw.map_mod_nat k⟩

section Attraction
variable [NormedAddCommGroup X] [NormedSpace ℝ X] [ProperSpace X] [Nontrivial X]

/-- 在单位球面取最大值，把严格 Lyapunov 不等式转成一致收缩率。 -/
theorem contraction (R : X →L[ℝ] X)
    (drop : ∀ e : X, e ≠ 0 → ‖R e‖ ^ 2 < ‖e‖ ^ 2) :
    ∃ c : ℝ, 0 ≤ c ∧ c < 1 ∧ ∀ e, ‖R e‖ ≤ c * ‖e‖ := by
  obtain ⟨u, hu, hm⟩ := (isCompact_sphere (0 : X) 1).exists_isMaxOn
    (NormedSpace.sphere_nonempty.mpr zero_le_one) R.continuous.norm.continuousOn
  have h : ‖u‖ = 1 := by simpa using hu
  have hne : u ≠ 0 := by intro he; simp [he] at h
  refine ⟨‖R u‖, norm_nonneg _, ?_, ?_⟩
  · have hd := drop u hne
    rw [h] at hd
    nlinarith
  intro e
  by_cases he : e = 0
  · simp [he]
  have hunit : (‖e‖⁻¹ : ℝ) • e ∈ sphere (0 : X) 1 := by
    simpa using (norm_smul_inv_norm (𝕜 := ℝ) he)
  have hmax : ‖R ((‖e‖⁻¹ : ℝ) • e)‖ ≤ ‖R u‖ := hm hunit
  rw [map_smul, norm_smul, Real.norm_eq_abs, abs_inv, abs_norm,
    inv_mul_le_iff₀ (norm_pos_iff.mpr he), mul_comm] at hmax
  exact hmax

omit [NormedSpace ℝ X] [ProperSpace X] [Nontrivial X] in
/-- 正裕量来自有限个连续条件。由此得到保持分支序列的开邻域。 -/
theorem strict_nearby {I : Type*} [Finite I] {a : X} (margin : I → X → ℝ)
    (hc : ∀ i, ContinuousAt (margin i) a) (hs : ∀ i, 0 < margin i a) :
    ∀ᶠ x in 𝓝 a, ∀ i, 0 < margin i x :=
  eventually_all.mpr fun i => (hc i).eventually (lt_mem_nhds (hs i))

theorem local_attraction [TopologicalSpace Y] {a : X} {f : X → X}
    (hf : Continuous f) (lift : X → Y) (hl : Continuous lift)
    (R : X →L[ℝ] X) (drop : ∀ e : X, e ≠ 0 → ‖R e‖ ^ 2 < ‖e‖ ^ 2)
    (affine : ∀ᶠ x in 𝓝 a, f^[p] x - a = R (x-a)) :
    ∃ r : ℝ, 0 < r ∧ Set.MapsTo (f^[p]) (ball a r) (ball a r) ∧
      ∀ x ∈ ball a r, ∀ j : ℕ,
        Tendsto (fun n : ℕ => f^[j+p*n] x) atTop (𝓝 (f^[j] a)) ∧
        Tendsto (fun n : ℕ => lift (f^[j+p*n] x)) atTop (𝓝 (lift (f^[j] a))) := by
  obtain ⟨c, hc, hc1, hR⟩ := contraction R drop
  obtain ⟨r, hr, h⟩ := Metric.eventually_nhds_iff.mp affine
  have shrink : ∀ x ∈ ball a r, dist (f^[p] x) a ≤ c * dist x a := by
    intro x hx
    rw [dist_eq_norm, h hx, dist_eq_norm]
    exact hR _
  have inv : Set.MapsTo (f^[p]) (ball a r) (ball a r) := by
    intro x hx
    exact lt_of_le_of_lt ((shrink x hx).trans
      (mul_le_of_le_one_left dist_nonneg hc1.le)) (mem_ball.mp hx)
  refine ⟨r, hr, inv, ?_⟩
  intro x hx j
  have bound : ∀ n : ℕ, dist ((f^[p])^[n] x) a ≤ c^n * dist x a := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Function.iterate_succ_apply', pow_succ', mul_assoc]
      exact (shrink _ (inv.iterate n hx)).trans (mul_le_mul_of_nonneg_left ih hc)
  have hlim : Tendsto (fun n : ℕ => (f^[p])^[n] x) atTop (𝓝 a) := by
    apply tendsto_iff_dist_tendsto_zero.mpr
    exact squeeze_zero (fun _ => dist_nonneg) bound
      (by simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hc hc1).mul_const (dist x a))
  have phase : Tendsto (fun n : ℕ => f^[j+p*n] x) atTop (𝓝 (f^[j] a)) := by
    simp only [Function.iterate_add_apply, Function.iterate_mul]
    exact (hf.iterate j).continuousAt.tendsto.comp hlim
  exact ⟨phase, hl.continuousAt.tendsto.comp phase⟩
/-- 命题 2.1。path 表示指定分支的前缀复合，region 表示相应的严格投影区域。 -/
theorem proposition_2_1 [TopologicalSpace Y]
    (hp : 1 < p) (f : X → X) (hf : Continuous f) (a : X)
    (select : X → D) (branch : D → X → X) (word : ℕ → D)
    (path : ℕ → X → X) (start : ∀ x, path 0 x = x)
    (steps : ∀ x j, j < p → path (j+1) x = branch (word j) (path j x))
    (region : D → Set X) (interior : ∀ d, IsOpen (region d))
    (correct : ∀ d x, x ∈ region d → select x = d)
    (signs : ∀ j < p, path j a ∈ region (word j))
    (valid : ∀ x, f x = branch (select x) x)
    (minimal : (∀ j, 0 < j → j < p → path j a ≠ a) ∨
      (∀ j, 0 < j → j < p → ∃ k, select (f^[k+j] a) ≠ select (f^[k] a)))
    (lift : X → Y) (hl : Continuous lift) (project : Y → X) (step : Y → Y)
    (project_lift : ∀ x, project (lift x) = f x)
    (advance : ∀ x, step (lift x) = lift (f x))
    (R : X →L[ℝ] X) (c : X) (ret : ∀ x, path p x = R x + c) (eqn : a - R a = c) :
    let w := fun k : ℕ => lift (f^[k] a)
    (∀ k, w (k+1) = step (w k)) ∧ Function.Periodic w p ∧
    (∀ j, 0 < j → j < p → w j ≠ w 0) ∧ (∀ k, step (w k) ≠ w k) ∧
    ((∀ e : X, e ≠ 0 → ‖R e‖ ^ 2 < ‖e‖ ^ 2) →
      ∃ r : ℝ, 0 < r ∧ Set.MapsTo (f^[p]) (ball a r) (ball a r) ∧
        ∀ x ∈ ball a r, ∀ j : ℕ,
          Tendsto (fun n : ℕ => f^[j+p*n] x) atTop (𝓝 (f^[j] a)) ∧
          Tendsto (fun n : ℕ => lift (f^[j+p*n] x)) atTop (𝓝 (w j))) := by
  have run := realize f branch select word (fun j => path j a) valid
    (fun j hj => correct _ _ (signs j hj)) (steps a)
  simp only [start] at run
  have closed : path p a = a := by rw [ret, ← eqn]; abel
  have least := least_return (f := f) (a := a) (p := p) select
    (minimal.imp_left fun h j hj hjp => by rw [run j hjp.le]; exact h j hj hjp)
  obtain ⟨h₁,h₂,h₃,h₄⟩ := reconstruct hp ((run p le_rfl).trans closed) least
    lift project step project_lift advance
  refine ⟨h₁,h₂,h₃,h₄,fun drop => local_attraction hf lift hl R drop ?_⟩
  have near : ∀ᶠ x in 𝓝 a, ∀ j : Fin p, f^[j.val] x ∈ region (word j.val) := by
    apply eventually_all.mpr
    intro j
    exact (hf.iterate j.val).continuousAt.eventually
      ((interior _).mem_nhds (by rw [run j.val j.isLt.le]; exact signs j.val j.isLt))
  filter_upwards [near] with x hx
  have agree : ∀ j ≤ p, f^[j] x = path j x := by
    intro j hj
    induction j with
    | zero => exact (start x).symm
    | succ j ih =>
      have sel : select (f^[j] x) = word j := correct _ _ (hx ⟨j,hj⟩)
      rw [Function.iterate_succ_apply', valid, sel, ih (by omega), steps x j hj]
  rw [agree p le_rfl, ret, ← eqn, map_sub]
  abel
end Attraction

section Persistence
open Matrix
variable {ι T I : Type*} [Fintype ι] [DecidableEq ι] [TopologicalSpace T] [Finite I]

/-- 附录 A.6 的一般扰动引理。H 表示 I-R，b 表示复合仿射映射的常数项。
margin 包含一个周期内的全部带符号投影输入。 -/
theorem persist_linear_system (H : T → Matrix ι ι ℝ) (b : T → ι → ℝ)
    (margin : I → T → (ι → ℝ) → ℝ) (t : T) (a : ι → ℝ)
    (hH : Continuous H) (hb : Continuous b)
    (hm : ∀ i, Continuous fun q : T × (ι → ℝ) => margin i q.1 q.2)
    (nd : (H t).det ≠ 0) (eqn : H t *ᵥ a = b t) (signs : ∀ i, 0 < margin i t a) :
    ∀ᶠ u in 𝓝 t, (H u).det ≠ 0 ∧
      ∃! x, H u *ᵥ x = b u ∧ ∀ i, 0 < margin i u x := by
  let sol := fun u => (H u)⁻¹ *ᵥ b u
  have solve : ∀ u, (H u).det ≠ 0 → ∀ x, H u *ᵥ x = b u → x = sol u := by
    intro u hu x hx
    unfold sol
    rw [← hx, Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr hu),
      Matrix.one_mulVec]
  have hi : ContinuousAt (fun u => (H u)⁻¹) t :=
    (continuousAt_matrix_inv (H t) (by
      rw [Ring.inverse_eq_inv']
      exact continuousAt_inv₀ nd)).comp hH.continuousAt
  have hs : ContinuousAt sol t := by
    have hprod : Continuous (fun q : Matrix ι ι ℝ × (ι → ℝ) => q.1 *ᵥ q.2) :=
      continuous_fst.matrix_mulVec continuous_snd
    exact hprod.continuousAt.comp (hi.prodMk_nhds hb.continuousAt)
  have hsign : ∀ᶠ u in 𝓝 t, ∀ i, 0 < margin i u (sol u) := by
    apply eventually_all.mpr
    intro i
    have hc : ContinuousAt (fun u => margin i u (sol u)) t :=
      (hm i).continuousAt.comp (continuousAt_id.prodMk_nhds hs)
    exact hc.eventually (lt_mem_nhds (by
      change 0 < margin i t (sol t)
      rw [← solve t nd a eqn]
      exact signs i))
  filter_upwards [hH.matrix_det.continuousAt.eventually_ne nd, hsign] with u hu hmu
  refine ⟨hu, sol u, ⟨?_, hmu⟩, fun x hx => solve u hu x hx.1⟩
  unfold sol
  rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr hu),
    Matrix.one_mulVec]
/-- 给定连续的周期方程和严格分支，轨道的最小周期在邻域内保持。
把各相位与初值的距离也加入需要保持的严格不等式。 -/
theorem persist_period (H : T → Matrix ι ι ℝ) (b : T → ι → ℝ)
    (margin : I → T → (ι → ℝ) → ℝ) (t : T) (a : ι → ℝ)
    (hH : Continuous H) (hb : Continuous b)
    (hm : ∀ i, Continuous fun q : T × (ι → ℝ) => margin i q.1 q.2)
    (nd : (H t).det ≠ 0) (eqn : H t *ᵥ a = b t) (signs : ∀ i, 0 < margin i t a)
    (f : T → (ι → ℝ) → ι → ℝ)
    (hc : ∀ j < p, Continuous fun q : T × (ι → ℝ) => (f q.1)^[j] q.2)
    (least : ∀ j, 0 < j → j < p → (f t)^[j] a ≠ a)
    (realizeCycle : ∀ u x, H u *ᵥ x = b u → (∀ i, 0 < margin i u x) →
      (f u)^[p] x = x) :
    ∀ᶠ u in 𝓝 t, ∃ x, (f u)^[p] x = x ∧
      (∀ j, 0 < j → j < p → (f u)^[j] x ≠ x) ∧ ∀ i, 0 < margin i u x := by
  let extra : I ⊕ Fin p → T → (ι → ℝ) → ℝ
    | .inl i => margin i
    | .inr j => fun u x => if j.val = 0 then 1 else dist ((f u)^[j.val] x) x
  have cont : ∀ i, Continuous fun q : T × (ι → ℝ) => extra i q.1 q.2 := by
    rintro (i | j)
    · exact hm i
    · by_cases hj : j.val = 0
      · simp [extra, hj, continuous_const]
      · simpa only [extra, ite_eq_right hj] using (hc j.val j.isLt).dist continuous_snd
  have pos : ∀ i, 0 < extra i t a := by
    rintro (i | j)
    · exact signs i
    · by_cases hj : j.val = 0
      · simp [extra, hj]
      · simpa only [extra, ite_eq_right hj] using dist_pos.mpr
          (least _ (Nat.pos_of_ne_zero hj) j.isLt)
  filter_upwards [persist_linear_system H b extra t a hH hb cont nd eqn pos] with u hu
  obtain ⟨x, ⟨he, hx⟩, _⟩ := hu.2
  have hsign : ∀ i, 0 < margin i u x := fun i => hx (.inl i)
  refine ⟨x, realizeCycle u x he hsign, ?_, hsign⟩
  intro j hj hjp
  have h := hx (.inr ⟨j,hjp⟩)
  simpa [extra, hj.ne'] using h
end Persistence
end ThreeBlockADMM.Journal
end
