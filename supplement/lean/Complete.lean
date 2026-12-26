module
public import Dynamics
public import Hessian
public import KKT

/-!
# 定理 4.2 的直接构造证明

两个目标由正定对称双线性型和同一个线性项给出。约束为 x+y+z=(1,0,0)，
z 属于非负正交锥。惩罚参数固定为 1，乘子步长为 t。
通过乘子后两个分量恢复旋转相位，进而排除整条序列收敛。
-/
@[expose] public section
noncomputable section
namespace Slack42
open Filter Topology Metric Set

def init (w : State) : State := (rhs - w.2.1 - w.2.2.1, w.2)
def run (w : ℕ → State) : ℕ → State
  | 0 => init (w 0)
  | n+1 => w (n+1)

theorem sameTail (w : ℕ → State) (n : ℕ) : (run w n).2 = (w n).2 := by
  cases n <;> rfl

theorem unit_bound {q : Phase} (hq : UnitCircle q) : ‖q‖ ≤ 1 := by
  unfold UnitCircle at hq
  rw [Prod.norm_def, Real.norm_eq_abs, Real.norm_eq_abs, max_le_iff, abs_le, abs_le]
  constructor <;> constructor <;> nlinarith [sq_nonneg q.1, sq_nonneg q.2]

def residual (w : State) := w.1 + w.2.1 + w.2.2.1 - rhs

/-- 使用坐标内积计算欧氏范数的平方。 -/
theorem residual_sq (t r : ℝ) (p : Phase) :
    dot (residual (state t r p)) (residual (state t r p)) =
      98 * (1 - cosine r) * (p.1^2 + p.2^2) := by
  have h : residual (state t r p) =
      (0,7*((prev r p).1 - p.1),7*((prev r p).2 - p.2)) := by
    ext <;> simp [residual,state,X,Y,Z,xx,xy,yx,yy,rhs,combo,prev,spin,cosine] <;> ring
  rw [h]
  simp only [dot,prev,spin]
  linear_combination 49 * (p.1^2 + p.2^2) * circle r

def phase (r ε : ℝ) (n : ℕ) : Phase := ε • (nextPhase r)^[n] (1,0)

/-- 允许调整第一步之前的 x。每个完成的迭代都在同一分支上。 -/
structure Orbit (t r ε : ℝ) (w : ℕ → State) : Prop where
  positive : 0 < ε
  nontrivial : cosine r < 1
  branch : ∀ n, strictBranch (w n) (w (n+1))
  trajectory : ∀ n, w (n+1) = state t r (phase r ε (n+1))
  distance : ∀ n, dot (residual (w (n+1))) (residual (w (n+1))) =
    98 * (1 - cosine r) * ε^2

theorem Orbit.positive_residual {t r ε : ℝ} {w : ℕ → State} (h : Orbit t r ε w) (n : ℕ) :
    0 < dot (residual (w (n+1))) (residual (w (n+1))) := by
  rw [h.distance]
  exact mul_pos (mul_pos (by norm_num) (sub_pos.mpr h.nontrivial)) (sq_pos_of_pos h.positive)

def path (t r ε : ℝ) := run (fun n => state t r (phase r ε n))

theorem start_near (t r : ℝ) :
    Tendsto (fun ε => path t r ε 0) (𝓝[>] (0:ℝ)) (𝓝 (0,0,rhs,dual)) := by
  have cont : Continuous (fun ε => path t r ε 0) := by
    simp only [path,run,init,phase,Function.iterate_zero_apply,state,X,Y,Z,L,combo]
    fun_prop
  have atZero : path t r 0 0 = (0,0,rhs,dual) := by
    ext <;> simp [path,run,init,phase,state,X,Y,Z,L,combo,rhs,dual]
  simpa only [atZero] using (cont.tendsto 0).mono_left
    (nhdsWithin_le_nhds (s := Set.Ioi (0:ℝ)))

def Realizes (Q R : Form) (t r ε : ℝ) : Prop :=
  let w := path t r ε
  Feasible (w 0) ∧ (∀ n, IsStep Q R t (w n) (w (n+1))) ∧
  Bornology.IsBounded (Set.range w) ∧
  (¬ ∃ l, Tendsto w atTop (𝓝 l)) ∧ Orbit t r ε w

/-- 同一对插值矩阵适用于满足投影符号条件的每个正半径。 -/
theorem realizes_of_signs {t r ε : ℝ} (ht : 0 < t) (hr : 0 < r) (he : 0 < ε)
    {Q R : Form} (hQ : SPD Q) (hR : SPD R)
    (Qx : Match Q (xx t r) (dx t r)) (Qy : Match Q (xy r) (ex t r))
    (Rx : Match R (yx t r) (dy t r)) (Ry : Match R (yy t r) (ey t r))
    (signs : ∀ p : Phase, ‖p‖ ≤ ε → StrictAt t r p) :
    Realizes Q R t r ε := by
  have hs : 0 < sine r := by unfold sine; positivity
  have hc : cosine r < 1 := sub_lt_self _ (mul_pos hr hs)
  let q : ℕ → Phase := fun n => (nextPhase r)^[n] (1,0)
  have hq : ∀ n, q (n+1) = spin (cosine r) (-sine r) (q n) :=
    fun n => Function.iterate_succ_apply' _ n _
  obtain ⟨unit, nc⟩ := rotating (cosine r) (-sine r) (by rw [neg_sq]; exact circle r)
    hc q (by change (1:ℝ)^2 + 0^2 = 1; norm_num) hq
  let p : ℕ → Phase := fun n => ε • q n
  have small (n : ℕ) : ‖p n‖ ≤ ε := by
    unfold p
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos he]
    exact mul_le_of_le_one_right he.le (unit_bound (unit n))
  have rot (n : ℕ) : prev r (p (n+1)) = p n := by
    have h : p (n+1) = nextPhase r (p n) := by
      unfold p
      rw [hq n]
      ext <;> simp [nextPhase,spin] <;> ring
    rw [h,prev_next]
  let w := fun n => state t r (p n)
  change Feasible (run w 0) ∧ (∀ n, IsStep Q R t (run w n) (run w (n+1))) ∧
    Bornology.IsBounded (Set.range (run w)) ∧
    (¬ ∃ l, Tendsto (run w) atTop (𝓝 l)) ∧ Orbit t r ε (run w)
  refine ⟨?_,?_,?_,?_,?_⟩
  · change Feasible (init (w 0))
    refine ⟨?_, (projected_at (signs _ (small 0))).1⟩
    simp only [init]
    abel
  · intro n
    have h := exact_sweep_at t r Q R hQ hR Qx Qy Rx Ry
      (signs _ (small (n+1))) (run w n).1
    rw [rot n] at h
    change IsStep Q R t ((run w n).1, (run w n).2) (w (n+1))
    rw [sameTail]
    exact h
  · have cont : Continuous (state t r) := by
      unfold state X Y Z L combo
      fun_prop
    have hb := ((isCompact_closedBall (0 : Phase) ε).image cont).isBounded
    apply (hb.insert (init (w 0))).subset
    rintro _ ⟨n,rfl⟩
    cases n with
    | zero => exact mem_insert _ _
    | succ n =>
      exact mem_insert_of_mem _ ⟨p (n+1), by simpa [Metric.mem_closedBall] using small (n+1), rfl⟩
  · rintro ⟨l,lim⟩
    let recover := fun v : State =>
      ((v.2.2.2.2.1 + 1)/(7*t*ε), (v.2.2.2.2.2 + 1)/(7*t*ε))
    have cont : Continuous recover := by unfold recover; fun_prop
    have recover_phase : ∀ n, recover (run w n) = q n := by
      intro n
      unfold recover
      rw [sameTail]
      ext <;> simp [w,state,L,p] <;> field_simp
    exact nc ⟨recover l, ((cont.tendsto l).comp lim).congr recover_phase⟩
  · refine ⟨he,hc,?_,fun _ => rfl,?_⟩
    · intro n
      obtain ⟨hz,hl,hm⟩ := signs _ (small (n+1))
      have hi : rhs - (run w (n+1)).1 - (run w (n+1)).2.1 + (run w n).2.2.2 =
          Z t r (p (n+1)) + normal t r (p (n+1)) := by
        rw [sameTail w n]
        change rhs - X t r (p (n+1)) - Y t r (p (n+1)) + L t (p n) = _
        unfold normal
        rw [rot n]
        abel
      unfold strictBranch
      rw [hi]
      simpa [Z,normal_first] using And.intro hz (And.intro hl hm)
    · intro n
      change dot (residual (state t r (p (n+1)))) (residual (state t r (p (n+1)))) = _
      rw [residual_sq]
      have hp : (p (n+1)).1 ^ 2 + (p (n+1)).2 ^ 2 = ε^2 := by
        change (ε * (q (n+1)).1)^2 + (ε * (q (n+1)).2)^2 = ε^2
        have hu := unit (n+1)
        unfold UnitCircle at hu
        linear_combination ε^2 * hu
      rw [hp]

theorem construct (t r : ℝ) (ht : 0 < t) (hr : 0 < r) (good : Good t r) :
    ∃ Q R : Form, SPD Q ∧ SPD R ∧ ∀ᶠ ε in 𝓝[>] (0:ℝ), Realizes Q R t r ε := by
  obtain ⟨Q,R,hQ,hR,Qx,Qy,Rx,Ry⟩ := forms t r hr good
  obtain ⟨δ,hδ,inside⟩ := Metric.eventually_nhds_iff.mp (strict_near t r)
  refine ⟨Q,R,hQ,hR,?_⟩
  have pos : ∀ᶠ ε : ℝ in 𝓝[>] (0:ℝ), 0 < ε := self_mem_nhdsWithin
  have below : ∀ᶠ ε : ℝ in 𝓝[>] (0:ℝ), ε < δ :=
    (eventually_lt_nhds hδ).filter_mono nhdsWithin_le_nhds
  filter_upwards [pos,below] with ε he hsmall
  apply realizes_of_signs ht hr he hQ hR Qx Qy Rx Ry
  intro p hp
  apply inside
  rw [dist_zero_right]
  exact lt_of_le_of_lt hp hsmall

theorem explicit_counterexample (t : ℝ) (ht : 0 < t) : Counterexample t := by
  have pos : ∀ᶠ r : ℝ in 𝓝[>] (0:ℝ), 0 < r := self_mem_nhdsWithin
  obtain ⟨r,hr,good⟩ := (pos.and ((good_near t ht).filter_mono nhdsWithin_le_nhds)).exists
  obtain ⟨A,B,hA,hB,h⟩ := construct t r ht hr good
  obtain ⟨ε,h0,hs,hb,hn,_⟩ := h.exists
  exact ⟨A,B,path t r ε,hA,hB,h0,hs,hb,hn⟩

theorem theorem_4_2 : Theorem42 :=
  explicit_counterexample

/-- 直接使用标准三阶矩阵表述。所有正步长均成立，数据允许随步长变化。 -/
theorem matrix_counterexample (t : ℝ) (ht : 0 < t) :
    ∀ᶠ r in 𝓝[>] (0:ℝ), ∃ P Q : Mat, P.PosDef ∧ Q.PosDef ∧
      (∀ v, IsKKT (formOf P) (formOf Q) v ↔ v = (0,0,rhs,dual)) ∧
      ∀ᶠ ε in 𝓝[>] (0:ℝ), Realizes (formOf P) (formOf Q) t r ε := by
  have pos : ∀ᶠ r : ℝ in 𝓝[>] (0:ℝ), 0 < r := self_mem_nhdsWithin
  filter_upwards [pos,(good_near t ht).filter_mono nhdsWithin_le_nhds] with r hr good
  obtain ⟨A,B,hA,hB,h⟩ := construct t r ht hr good
  refine ⟨hessian A,hessian B,hessian_positive hA,hessian_positive hB,?_⟩
  rw [represents hA, represents hB]
  exact ⟨unique_kkt hA hB,h⟩

theorem no_uniform_step :
    ¬ ∃ b : ℝ, 0 < b ∧ ∀ t : ℝ, 0 < t → t < b → ¬ Counterexample t := by
  rintro ⟨b,hb,h⟩
  exact h (b/2) (half_pos hb) (half_lt_self hb) (explicit_counterexample _ (half_pos hb))

end Slack42
end
end

#print axioms Slack42.explicit_counterexample
#print axioms Slack42.theorem_4_2
#print axioms Slack42.matrix_counterexample
#print axioms Slack42.no_uniform_step
