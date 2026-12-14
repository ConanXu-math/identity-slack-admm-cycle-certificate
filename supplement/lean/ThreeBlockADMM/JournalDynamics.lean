module

public import ThreeBlockADMM.JournalSteps

/-!
# 乘子步长和分支动力学

下列结论单独处理误差界、单位圆模态、变量代换和步长量词。
特定矩阵族的谱端点与模态存在性需要另行验证。
-/

@[expose] public section
open Filter Topology Metric Set
namespace ThreeBlockADMM.Journal

section Residual
open scoped RealInnerProductSpace
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- 附录 A.1 中的投影梯度残差界。g 为梯度差，最后一项来自法锥单调性。 -/
theorem residual_error (d r g : E) {μ L : ℝ} (hm : 0 < μ)
    (strong : μ * ‖d‖ ^ 2 ≤ ⟪g, d⟫) (lip : ‖g‖ ≤ L * ‖d‖)
    (normal : 0 ≤ ⟪r-g, d-r⟫) :
    ‖d‖ ≤ (1+L)/μ * ‖r‖ := by
  have aux : μ * ‖d‖ ^ 2 ≤ (1+L)*‖r‖*‖d‖ := by
    rw [inner_sub_left, inner_sub_right, inner_sub_right, real_inner_self_eq_norm_sq] at normal
    linarith only [strong, normal, real_inner_le_norm r d, real_inner_le_norm g r,
      mul_le_mul_of_nonneg_right lip (norm_nonneg r), sq_nonneg ‖r‖]
  by_cases hd : ‖d‖ = 0
  · rw [hd]
    have hg : g = 0 := norm_le_zero_iff.mp (by simpa [hd] using lip)
    rw [hg, norm_eq_zero.mp hd] at normal
    have hr : r = 0 := by
      simp only [sub_zero, zero_sub, inner_neg_right, real_inner_self_eq_norm_sq] at normal
      exact norm_eq_zero.mp (by nlinarith)
    simp [hr]
  rw [div_mul_eq_mul_div, le_div_iff₀ hm]
  apply le_of_mul_le_mul_right _ (lt_of_le_of_ne (norm_nonneg d) (Ne.symm hd))
  linarith only [aux]

theorem adaptive_gate {B D S K γ χ τ : ℝ} (hK : 0 < K) (hc : χ < 1)
    (ht : 0 < τ) (hS : 0 ≤ S) (error : B ≤ K*S) (descent : γ*S ≤ D)
    (small : τ ≤ (1-χ)*γ/K) : τ*B ≤ (1-χ)*D := by
  linarith only [mul_le_mul_of_nonneg_left error ht.le,
    mul_le_mul_of_nonneg_left descent (sub_nonneg.mpr hc.le),
    mul_le_mul_of_nonneg_right ((le_div_iff₀ hK).mp small) hS]
end Residual

section Mode
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F] [ProperSpace F]

/-- 把不含不动方向的等距模态缩放到严格分支内，获得有界不收敛轨道。
T 将模态空间嵌入误差空间，S 是该空间内的旋转或反号映射。 -/
theorem neutral_orbit (f : E → E) (a : E) (U : E →L[ℝ] E)
    (localRule : ∀ᶠ x in 𝓝 a, f x = a + U (x-a))
    (T : F →L[ℝ] E) (inj : Function.Injective T)
    (S : F →ₗᵢ[ℝ] F) (mode : ∀ v, U (T v) = T (S v))
    (noFixed : ∀ v, S v = v → v = 0) (v : F) (hv : ‖v‖ = 1) :
    ∃ w : ℕ → E, (∀ n, w (n+1) = f (w n)) ∧
      Bornology.IsBounded (range w) ∧ ¬ ∃ l, Tendsto w atTop (𝓝 l) := by
  obtain ⟨r,hr,hrule⟩ := Metric.eventually_nhds_iff.mp localRule
  let ε := r / (‖T‖+1)
  have he : 0 < ε := by unfold ε; positivity
  have hε : ε * ‖T‖ < r := by
    have eq : ε * (‖T‖+1) = r := div_mul_cancel₀ _ (by positivity)
    linarith
  let g := fun u : F => a + ε • T u
  have cg : Continuous g := continuous_const.add (T.continuous.const_smul ε)
  have gi : Function.Injective g := by
    intro x y h
    exact inj (smul_right_injective E he.ne' (add_left_cancel h))
  have act : ∀ u ∈ sphere (0:F) 1, f (g u) = g (S u) := by
    intro u hu
    have hnorm : ‖u‖ = 1 := by simpa using hu
    have hdist : dist (g u) a < r := by
      rw [dist_eq_norm, show g u - a = ε • T u by unfold g; abel,
        norm_smul, Real.norm_eq_abs, abs_of_pos he]
      have h := T.le_opNorm u
      rw [hnorm, mul_one] at h
      exact lt_of_le_of_lt (mul_le_mul_of_nonneg_left h he.le) hε
    rw [hrule hdist, show g u - a = ε • T u by unfold g; abel, map_smul, mode]
  let w := fun n : ℕ => g (S^[n] v)
  have onSphere : ∀ n : ℕ, S^[n] v ∈ sphere (0:F) 1 := by
    intro n
    induction n with
    | zero => simpa using hv
    | succ n ih => simpa [Function.iterate_succ_apply'] using ih
  have step : ∀ n, w (n+1) = f (w n) := by
    intro n
    unfold w
    rw [Function.iterate_succ_apply', act _ (onSphere n)]
  have compact := (isCompact_sphere (0:F) 1).image cg
  have sub : range w ⊆ g '' sphere (0:F) 1 := by
    rintro _ ⟨n,rfl⟩
    exact ⟨_, onSphere n, rfl⟩
  refine ⟨w, step, compact.isBounded.subset sub, ?_⟩
  rintro ⟨l,hl⟩
  obtain ⟨u,hu,rfl⟩ := compact.isClosed.mem_of_tendsto hl
    (Eventually.of_forall fun n => sub (mem_range_self n))
  have ha : Tendsto (fun n => w (n+1)) atTop (𝓝 (g u)) :=
    (tendsto_add_atTop_iff_nat 1).mpr hl
  have hl' := (show Continuous (fun x => a + U (x-a)) by fun_prop).continuousAt.tendsto.comp hl
  have seqeq : ∀ n, w (n+1) = a + U (w n-a) := by
    intro n
    unfold w
    rw [Function.iterate_succ_apply', show g (S^[n] v) - a = ε • T (S^[n] v) by unfold g; abel,
      map_smul, mode]
  have eql : g u = a + U (g u - a) :=
    tendsto_nhds_unique ha (hl'.congr (fun n => (seqeq n).symm))
  rw [show g u - a = ε • T u by unfold g; abel, map_smul, mode] at eql
  have hz := noFixed u (gi eql.symm)
  simp [hz] at hu
end Mode

/-- 附录 A.3 的临界参数。两端谱半径必须分别由矩阵分析给出。 -/
theorem spectral_crossing (ρ : ℝ → ℝ) (hc : ContinuousOn ρ (Icc 0 (Real.sqrt 2-1)))
    (left : 1 < ρ 0) (right : ρ (Real.sqrt 2-1) < 1) :
    ∃ a ∈ Ioo 0 (Real.sqrt 2-1), ρ a = 1 := by
  have h : 0 ≤ Real.sqrt 2 - 1 := by
    nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2), Real.sqrt_nonneg 2]
  exact intermediate_value_Ioo' h hc ⟨right,left⟩

section Local
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- 同一范数下两个端点的收缩率控制整个仿射矩阵区间。 -/
theorem chord_bound (L R : E →L[ℝ] E) {c s : ℝ} (hs : s ∈ Icc (0:ℝ) 1)
    (left : ∀ e, ‖L e‖ ≤ c * ‖e‖) (right : ∀ e, ‖R e‖ ≤ c * ‖e‖) (e : E) :
    ‖(1-s) • L e + s • R e‖ ≤ c * ‖e‖ := by
  apply le_trans (norm_add_le _ _)
  rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
    abs_of_nonneg (sub_nonneg.mpr hs.2), abs_of_nonneg hs.1]
  linarith only [mul_le_mul_of_nonneg_left (left e) (sub_nonneg.mpr hs.2),
    mul_le_mul_of_nonneg_left (right e) hs.1]

/-- 定理 4.4 的局部估计。只在开球内使用仿射更新公式。 -/
theorem local_geometric (f : E → E) (a : E) (R : E →L[ℝ] E) {r c : ℝ}
    (hc : 0 ≤ c) (hc1 : c < 1)
    (rule : ∀ x ∈ ball a r, f x - a = R (x-a)) (bound : ∀ e, ‖R e‖ ≤ c * ‖e‖)
    {x : E} (hx : x ∈ ball a r) :
    (∀ k : ℕ, dist (f^[k] x) a ≤ c^k * dist x a) ∧ Tendsto (fun n => f^[n] x) atTop (𝓝 a) := by
  have estimate : ∀ k : ℕ, dist (f^[k] x) a ≤ c^k * dist x a := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      have hk : f^[k] x ∈ ball a r := lt_of_le_of_lt
        (ih.trans (mul_le_of_le_one_left dist_nonneg (pow_le_one₀ hc hc1.le))) (mem_ball.mp hx)
      rw [Function.iterate_succ_apply', pow_succ', mul_assoc, dist_eq_norm, rule _ hk]
      apply (bound _).trans
      rw [← dist_eq_norm]
      exact mul_le_mul_of_nonneg_left ih hc
  exact ⟨estimate, tendsto_iff_dist_tendsto_zero.mpr (squeeze_zero (fun _ => dist_nonneg)
    estimate (by simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hc hc1).mul_const (dist x a)))⟩
end Local

section Transport
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [ProperSpace V]
open scoped RealInnerProductSpace

abbrev Full (V : Type*) := V × V × V × V

/-- β = 1，乘子步长为 τ。三个原始块严格按论文顺序最小化。 -/
def Sweep (F G : V → ℝ) (A B : V → V) (C : Set V) (b : V) (τ : ℝ)
    (w v : Full V) : Prop :=
  let r := fun x y z => A x + B y + z - b
  let L := fun x y z => F x + G y - ⟪w.2.2.2, r x y z⟫ + ‖r x y z‖^2 / 2
  (∀ x, L v.1 w.2.1 w.2.2.1 ≤ L x w.2.1 w.2.2.1) ∧
  (∀ y, L v.1 v.2.1 w.2.2.1 ≤ L v.1 y w.2.2.1) ∧
  v.2.2.1 ∈ C ∧ (∀ z ∈ C, L v.1 v.2.1 v.2.2.1 ≤ L v.1 v.2.1 z) ∧
  v.2.2.2 = w.2.2.2 - τ • r v.1 v.2.1 v.2.2.1

def changeBlocks (A B : V ≃L[ℝ] V) (w : Full V) : Full V :=
  (A w.1, B w.2.1, w.2.2.1, w.2.2.2)

omit [ProperSpace V] in
theorem transport_step (F G : V → ℝ) (A B : V ≃L[ℝ] V) (C : Set V)
    (b : V) (τ : ℝ) (w v : Full V) :
    Sweep F G A B C b τ w v ↔
    Sweep (F ∘ A.symm) (G ∘ B.symm) id id C b τ
      (changeBlocks A B w) (changeBlocks A B v) := by
  simp only [Sweep, changeBlocks, Function.comp_apply, ContinuousLinearEquiv.symm_apply_apply, id]
  constructor
  · rintro ⟨hx,hy,hz,hm,hl⟩
    refine ⟨fun x => ?_, fun y => ?_, hz, hm, hl⟩
    · simpa only [ContinuousLinearEquiv.apply_symm_apply] using hx (A.symm x)
    · simpa only [ContinuousLinearEquiv.apply_symm_apply] using hy (B.symm y)
  · rintro ⟨hx,hy,hz,hm,hl⟩
    refine ⟨fun x => ?_, fun y => ?_, hz, hm, hl⟩
    · simpa only [ContinuousLinearEquiv.symm_apply_apply] using hx (A x)
    · simpa only [ContinuousLinearEquiv.symm_apply_apply] using hy (B y)

theorem transport_witness (F G : V → ℝ) (A B : V ≃L[ℝ] V) (C : Set V)
    (b : V) (τ : ℝ) (w : ℕ → Full V)
    (feas : A (w 0).1 + B (w 0).2.1 + (w 0).2.2.1 = b) (hz : (w 0).2.2.1 ∈ C)
    (step : ∀ k, Sweep F G A B C b τ (w k) (w (k+1)))
    (bd : Bornology.IsBounded (range w)) (nc : ¬ ∃ l, Tendsto w atTop (𝓝 l)) :
    ∃ v : ℕ → Full V, (v 0).1 + (v 0).2.1 + (v 0).2.2.1 = b ∧ (v 0).2.2.1 ∈ C ∧
      (∀ k, Sweep (F ∘ A.symm) (G ∘ B.symm) id id C b τ (v k) (v (k+1))) ∧
      Bornology.IsBounded (range v) ∧ ¬ ∃ l, Tendsto v atTop (𝓝 l) := by
  have cont : ∀ M N : V ≃L[ℝ] V, Continuous (changeBlocks M N) := by
    intro M N
    unfold changeBlocks
    fun_prop
  refine ⟨changeBlocks A B ∘ w, feas, hz, fun k => (transport_step _ _ _ _ _ _ _ _ _).mp
    (step k), ?_, ?_⟩
  · apply (bd.isCompact_closure.image (cont A B)).isBounded.subset
    rintro _ ⟨k, rfl⟩
    exact ⟨w k, subset_closure (mem_range_self k), rfl⟩
  · rintro ⟨l,hl⟩
    apply nc
    refine ⟨changeBlocks A.symm B.symm l, ?_⟩
    have h := ((cont A.symm B.symm).tendsto l).comp hl
    simpa [Function.comp_def, changeBlocks] using h
end Transport
end ThreeBlockADMM.Journal
end
