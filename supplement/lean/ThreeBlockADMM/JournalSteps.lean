module

public import Mathlib

/-!
# 第四节中可以独立核验的步长论证

下降估计、误差界和谱端点各自有独立的数学内容。下面逐条列出
使用的前提，避免将这些前提计入已经验证的结论。
-/

@[expose] public section
open Filter Topology Set
namespace ThreeBlockADMM.Journal

/-- 命题 4.1 中从两条误差估计推出几何衰减。 -/
theorem gap_rate (V S R : ℕ → ℝ) {γ C τ Cp Cd : ℝ}
    (hc : 0 < C) (ht : 0 < τ) (hsmall : τ < γ / C)
    (hp : 0 < Cp) (hd : 0 < Cd) (hv : ∀ k, 0 ≤ V k)
    (hs : ∀ k, 0 ≤ S k) (hr : ∀ k, 0 ≤ R k)
    (dec : ∀ k, V (k+1) - V k ≤ -(γ-τ*C)*S k - τ*R k)
    (cost : ∀ k, V (k+1) ≤ Cp*S k + Cd*R k) :
    let ρ := (1 + min ((γ-τ*C)/Cp) (τ/Cd))⁻¹
    0 < ρ ∧ ρ < 1 ∧ (∀ n, V n ≤ ρ^n * V 0) ∧ Tendsto V atTop (𝓝 0) := by
  let a := min ((γ-τ*C)/Cp) (τ/Cd)
  have ha : 0 < a := lt_min (div_pos (sub_pos.mpr ((lt_div_iff₀ hc).mp hsmall)) hp)
    (div_pos ht hd)
  have h1 : a*Cp ≤ γ-τ*C := (le_div_iff₀ hp).mp (min_le_left _ _)
  have h2 : a*Cd ≤ τ := (le_div_iff₀ hd).mp (min_le_right _ _)
  have hpos : 0 < 1 + a := by linarith
  have hlo : 0 < (1+a)⁻¹ := inv_pos.mpr hpos
  have hhi : (1+a)⁻¹ < 1 := inv_lt_one_of_one_lt₀ (by linarith)
  have bound : ∀ n : ℕ, V n ≤ (1+a)⁻¹ ^ n * V 0 := by
    intro n
    induction n with
    | zero => simp
    | succ k ih =>
      rw [pow_succ', mul_assoc]
      apply le_trans _ (mul_le_mul_of_nonneg_left ih hlo.le)
      rw [le_inv_mul_iff₀ hpos]
      linarith only [dec k, mul_le_mul_of_nonneg_left (cost k) ha.le,
        mul_le_mul_of_nonneg_right h1 (hs k), mul_le_mul_of_nonneg_right h2 (hr k)]
  exact ⟨hlo, hhi, bound, squeeze_zero hv bound
    (by simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hlo.le hhi).mul_const (V 0))⟩

/-- 推论 4.3 中几何回溯的有限终止和第一可接受步的统一下界。 -/
theorem backtracking {δ t b : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1)
    (ht : 0 < t) (hb : 0 < b) (ok : ℕ → Prop)
    (gate : ∀ n, t * δ^n ≤ b → ok n) :
    ∃ n, ok n ∧ (∀ j < n, ¬ ok j) ∧ 0 < min t (δ*b) ∧ min t (δ*b) ≤ t * δ^n := by
  classical
  have lim : Tendsto (fun n : ℕ => t * δ^n) atTop (𝓝 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hδ.le hδ1).const_mul t
  obtain ⟨k,hk⟩ := (lim.eventually (gt_mem_nhds hb)).exists
  have hex : ∃ n, ok n := ⟨k, gate k hk.le⟩
  refine ⟨Nat.find hex, Nat.find_spec hex, fun _ h => Nat.find_min hex h,
    lt_min ht (mul_pos hδ hb), ?_⟩
  cases hn : Nat.find hex with
  | zero => simp
  | succ n =>
    have h : b < t * δ^n := lt_of_not_ge fun h => Nat.find_min hex
      (show n < Nat.find hex by omega) (gate n h)
    apply (min_le_right _ _).trans
    rw [pow_succ', mul_left_comm]
    exact mul_le_mul_of_nonneg_left h.le hδ.le

/-- 把间隙的几何衰减转成迭代点的 R 线性收敛。 -/
theorem iterate_rate {X : Type*} [MetricSpace X] (x : ℕ → X) (a : X)
    (V : ℕ → ℝ) {ρ K : ℝ} (hρ : 0 < ρ) (hr : ρ < 1)
    (hK : 0 ≤ K) (hv : 0 ≤ V 0)
    (bound : ∀ n, V n ≤ ρ^n * V 0) (err : ∀ n, dist (x n) a ^ 2 ≤ K * V n) :
    (∀ n, dist (x n) a ≤ Real.sqrt (K * V 0) * Real.sqrt ρ ^ n) ∧
      Tendsto x atTop (𝓝 a) := by
  have rate : ∀ n, dist (x n) a ≤ Real.sqrt (K * V 0) * Real.sqrt ρ ^ n := by
    intro n
    apply le_of_sq_le_sq _ (by positivity)
    rw [mul_pow, ← pow_mul, Nat.mul_comm n 2, pow_mul, Real.sq_sqrt hρ.le,
      Real.sq_sqrt (mul_nonneg hK hv)]
    exact (err n).trans (by
      rw [mul_assoc, mul_comm (V 0)]
      exact mul_le_mul_of_nonneg_left (bound n) hK)
  refine ⟨rate, tendsto_iff_dist_tendsto_zero.mpr ?_⟩
  have hs : Real.sqrt ρ < 1 := by nlinarith [Real.sq_sqrt hρ.le]
  exact squeeze_zero (fun _ => dist_nonneg) rate (by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one (Real.sqrt_nonneg ρ) hs).const_mul
      (Real.sqrt (K * V 0)))

theorem proposition_4_1_from_estimates {X : Type*} [MetricSpace X]
    (x : ℕ → X) (a : X) (V S R : ℕ → ℝ) {γ C τ Cp Cd K : ℝ}
    (hc : 0 < C) (ht : 0 < τ) (hsmall : τ < γ / C)
    (hp : 0 < Cp) (hd : 0 < Cd) (hv : ∀ k, 0 ≤ V k)
    (hs : ∀ k, 0 ≤ S k) (hr : ∀ k, 0 ≤ R k)
    (dec : ∀ k, V (k+1) - V k ≤ -(γ-τ*C)*S k - τ*R k)
    (cost : ∀ k, V (k+1) ≤ Cp*S k + Cd*R k)
    (hK : 0 ≤ K) (err : ∀ n, dist (x n) a ^ 2 ≤ K * V n) :
    ∃ q : ℝ, 0 < q ∧ q < 1 ∧
      (∀ n, dist (x n) a ≤ Real.sqrt (K * V 0) * q ^ n) ∧ Tendsto x atTop (𝓝 a) := by
  obtain ⟨hlo,hhi,hbound,_⟩ := gap_rate V S R hc ht hsmall hp hd hv hs hr dec cost
  refine ⟨_, Real.sqrt_pos.mpr hlo, ?_, iterate_rate x a V hlo hhi hK (hv 0) hbound err⟩
  nlinarith [Real.sq_sqrt hlo.le]

/-- 接受条件和统一下界如何给出推论 4.3 的收敛率。 -/
theorem corollary_4_3_from_estimates {X : Type*} [MetricSpace X]
    (x : ℕ → X) (a : X) (V D R B τ : ℕ → ℝ) {χ t Cp Cd K : ℝ}
    (hc : 0 < χ) (ht : 0 < t) (hlower : ∀ k, t ≤ τ k)
    (hp : 0 < Cp) (hd : 0 < Cd) (hv : ∀ k, 0 ≤ V k)
    (hs : ∀ k, 0 ≤ D k) (hr : ∀ k, 0 ≤ R k)
    (gate : ∀ k, τ k * B k ≤ (1-χ)*D k)
    (dec : ∀ k, V (k+1) - V k ≤ τ k * B k - D k - τ k * R k)
    (cost : ∀ k, V (k+1) ≤ Cp*D k + Cd*R k)
    (hK : 0 ≤ K) (err : ∀ n, dist (x n) a ^ 2 ≤ K * V n) :
    ∃ q : ℝ, 0 < q ∧ q < 1 ∧
      (∀ n, dist (x n) a ≤ Real.sqrt (K * V 0) * q ^ n) ∧ Tendsto x atTop (𝓝 a) := by
  apply proposition_4_1_from_estimates x a V D R (γ := χ+t) (C := 1)
    zero_lt_one ht (by linarith) hp hd hv hs hr _ cost hK err
  intro k
  linarith only [gate k, dec k, mul_le_mul_of_nonneg_right (hlower k) (hr k)]

/-- 预印本定理 3.2 的量词结论。期刊稿定理 4.2 的全步长证明见 Slack42。 -/
theorem no_uniform_bound {Problem : Type*} (converges : ℝ → Problem → Prop)
    (family : ∀ t : ℝ, 0 < t → t ≤ 80/119 → ∃ q, ¬ converges t q) :
    ¬ ∃ b : ℝ, 0 < b ∧ ∀ t, 0 < t → t < b → ∀ q, converges t q := by
  rintro ⟨b, hb, h⟩
  have hp : 0 < min (b/2) (80/119 : ℝ) := by positivity
  obtain ⟨q, hq⟩ := family _ hp (min_le_right _ _)
  exact hq (h _ hp (lt_of_le_of_lt (min_le_left _ _) (by linarith)) q)

theorem step_parameter {t : ℝ} (ht : 0 < t) (hu : t ≤ 80/119) :
    let r := Real.sqrt (7*t / (80-7*t))
    0 < r ∧ r ≤ 1/4 ∧ t = 80*r^2 / (7*(1+r^2)) := by
  have hd : 0 < 80-7*t := by linarith
  have hp : 0 < 7*t / (80-7*t) := by positivity
  have hs := Real.sq_sqrt hp.le
  refine ⟨Real.sqrt_pos.2 hp, ?_, ?_⟩
  · have h : 7*t / (80-7*t) ≤ 1/16 := (div_le_iff₀ hd).mpr (by linarith)
    nlinarith
  · rw [eq_div_iff (by positivity)]
    have he := (eq_div_iff hd.ne').mp hs
    linarith only [he]

/-- 附录 A.4 中两个因子的符号。 -/
theorem schur_factors {r : ℝ} (hr : 0 < r) (hu : r ≤ 1) :
    1205*r^8+1977*r^6-4643*r^4-7385*r^2-2450 < 0 ∧
    14530*r^10+57137*r^8-131931*r^6-449323*r^4-329735*r^2-82950 < 0 := by
  have p := fun n : ℕ => pow_nonneg hr.le n
  have mono : ∀ i j : ℕ, i ≤ j → r^j ≤ r^i :=
    fun _ _ h => pow_le_pow_of_le_one hr.le hu h
  constructor
  · linarith only [mono 4 8 (by decide), mono 4 6 (by decide), p 2, p 4]
  · linarith only [mono 6 10 (by decide), mono 6 8 (by decide), p 6, p 4, p 2]

theorem stable_endpoint_jury {t : ℝ} (ht : 0 < t) (hu : t ≤ 80/119) :
    let q := fun z : ℝ => 4*z^2 + (3*t-5)*z + 1-t
    |1-t| < 4 ∧ 0 < q 1 ∧ 0 < q (-1) := by
  dsimp only
  rw [abs_lt]
  constructor
  · constructor <;> linarith
  · constructor <;> linarith

noncomputable def boundary (t : ℝ) : ℝ :=
  111794210406295556649228900462157733493*t^3 +
  23105776975281816108275814441284422085171521*t^2 -
  244157339715898821440243649673959463071543521*t +
  208410060660460340386576638889814578828638507

/-- 附录 A.9 的三次多项式在 (0,1) 的唯一零点及其有理区间。 -/
theorem boundary_root :
    ∃! t : ℝ, t ∈ Ioo 0 1 ∧ boundary t = 0 := by
  have dec : StrictAntiOn boundary (Icc 0 1) := by
    intro x hx y hy hxy
    have h : x^2+x*y+y^2 ≤ 3 := by
      nlinarith [hx.1, hx.2, hy.1, hy.2]
    have h₂ : x+y ≤ 2 := by linarith [hx.2, hy.2]
    unfold boundary
    linarith only [mul_le_mul_of_nonneg_left h (sub_nonneg.mpr hxy.le),
      mul_le_mul_of_nonneg_left h₂ (sub_nonneg.mpr hxy.le), hxy]
  have hc : Continuous boundary := by unfold boundary; fun_prop
  obtain ⟨t, ht, he⟩ := intermediate_value_Icc' (a := (0:ℝ)) (b := 1)
    zero_le_one hc.continuousOn (show (0 : ℝ) ∈ Icc (boundary 1) (boundary 0) by
      constructor <;> norm_num [boundary])
  have ha : 0 < t := lt_of_le_of_ne ht.1 (by intro e; rw [← e] at he; norm_num [boundary] at he)
  have hb : t < 1 := lt_of_le_of_ne ht.2 (by intro e; rw [e] at he; norm_num [boundary] at he)
  exact ⟨t, ⟨⟨ha,hb⟩, he⟩, fun u hu => dec.injOn ⟨hu.1.1.le, hu.1.2.le⟩ ht (hu.2.trans he.symm)⟩

theorem boundary_bracket :
    ∃ t : ℝ, 0.9366061114 < t ∧ t < 0.9366061115 ∧ boundary t = 0 := by
  have hc : Continuous boundary := by unfold boundary; fun_prop
  obtain ⟨t, ht, he⟩ := intermediate_value_Icc' (a := (0.9366061114:ℝ)) (b := 0.9366061115)
    (by norm_num) hc.continuousOn (show (0 : ℝ) ∈ Icc (boundary 0.9366061115)
      (boundary 0.9366061114) by constructor <;> norm_num [boundary])
  refine ⟨t, lt_of_le_of_ne ht.1 ?_, lt_of_le_of_ne ht.2 ?_, he⟩
  · intro e; rw [← e] at he; norm_num [boundary] at he
  · intro e; rw [e] at he; norm_num [boundary] at he

end ThreeBlockADMM.Journal
end
