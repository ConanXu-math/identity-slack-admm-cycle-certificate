module
public import Model
public import Witness

/-! 三维显式轨道。相位参数 p 在平面旋转，前一相位用逆旋转恢复。 -/
@[expose] public section
noncomputable section
open Filter Topology Metric
namespace Slack42

abbrev Phase := ℝ × ℝ
def X (t r : ℝ) (p : Phase) := combo p.1 p.2 (xx t r) (xy r)
def Y (t r : ℝ) (p : Phase) := combo p.1 p.2 (yx t r) (yy t r)
def Z (t r : ℝ) (p : Phase) : V := (1 - a t r*p.1/2 + b t r*p.2, 0, 0)
def L (t : ℝ) (p : Phase) : V := (0, -1+7*t*p.1, -1+7*t*p.2)
def prev (r : ℝ) := spin (cosine r) (sine r)
def nextPhase (r : ℝ) := spin (cosine r) (-sine r)
def state (t r : ℝ) (p : Phase) : State := (X t r p, Y t r p, Z t r p, L t p)

theorem prev_next (r : ℝ) (p : Phase) : prev r (nextPhase r p) = p := by
  ext <;> simp only [prev,nextPhase,spin]
  · linear_combination p.1 * circle r
  · linear_combination p.2 * circle r

theorem x_stationarity (t r : ℝ) (p : Phase) :
    L t (prev r p) - (X t r p + Y t r (prev r p) + Z t r (prev r p) - rhs) - dual =
    combo p.1 p.2 (dx t r) (ex t r) := by
  ext <;> simp [X,Y,Z,L,prev,spin,xx,xy,yx,yy,dx,ex,d₁,d₂,e₁,e₂,u,v,
    combo,dual,rhs,cosine] <;> ring

theorem y_stationarity (t r : ℝ) (p : Phase) :
    L t (prev r p) - (X t r p + Y t r p + Z t r (prev r p) - rhs) - dual =
    combo p.1 p.2 (dy t r) (ey t r) := by
  ext <;> simp [X,Y,Z,L,prev,spin,xx,xy,yx,yy,dy,ey,h,j,combo,dual,rhs,cosine] <;> ring

theorem multiplier (t r : ℝ) (p : Phase) :
    L t p = L t (prev r p) - t • (X t r p + Y t r p + Z t r p - rhs) := by
  ext <;> simp [X,Y,Z,L,prev,spin,xx,xy,yx,yy,combo,rhs,cosine] <;> ring_nf
  simp

def normal (t r : ℝ) (p : Phase) :=
  L t (prev r p) - (X t r p + Y t r p + Z t r p - rhs)

def strictBranch (w w' : State) : Prop :=
  let input := rhs - w'.1 - w'.2.1 + w.2.2.2
  0 < input.1 ∧ input.2.1 < 0 ∧ input.2.2 < 0

def StrictAt (t r : ℝ) (p : Phase) : Prop :=
  0 < (Z t r p).1 ∧ (normal t r p).2.1 < 0 ∧ (normal t r p).2.2 < 0

theorem strict_near (t r : ℝ) :
    ∀ᶠ p in 𝓝 (0:Phase), StrictAt t r p := by
  have cz : Continuous (fun p => (Z t r p).1) := by unfold Z; fun_prop
  have cn : Continuous (normal t r) := by
    unfold normal L X Y Z prev spin combo
    fun_prop
  have h₁ : ∀ᶠ p in 𝓝 (0:Phase), 0 < (Z t r p).1 :=
    (cz.tendsto 0).eventually (lt_mem_nhds (by simp [Z]))
  have hn : normal t r 0 = dual := by simp [normal,L,prev,spin,X,Y,Z,combo,rhs,dual]
  have h₂ : ∀ᶠ p in 𝓝 (0:Phase), (normal t r p).2.1 < 0 := by
    have hn₂ : (normal t r 0).2.1 < 0 := by rw [hn]; norm_num [dual]
    exact (cn.snd.fst.tendsto 0).eventually (gt_mem_nhds hn₂)
  have h₃ : ∀ᶠ p in 𝓝 (0:Phase), (normal t r p).2.2 < 0 := by
    have hn₃ : (normal t r 0).2.2 < 0 := by rw [hn]; norm_num [dual]
    exact (cn.snd.snd.tendsto 0).eventually (gt_mem_nhds hn₃)
  exact h₁.and (h₂.and h₃)

theorem normal_first (t r : ℝ) (p : Phase) : (normal t r p).1 = 0 := by
  simp [normal,L,X,Y,Z,combo,xx,xy,yx,yy,rhs]
  ring

theorem projected_at {t r : ℝ} {p : Phase} (hp : StrictAt t r p) :
    nn (Z t r p) ∧
      ∀ z, nn z → dot (normal t r p) (z - Z t r p) ≤ 0 := by
  obtain ⟨hz,hl,hm⟩ := hp
  refine ⟨⟨hz.le, le_rfl, le_rfl⟩, ?_⟩
  intro z hzz
  simp only [dot,normal_first,zero_mul,zero_add,Prod.fst_sub,Prod.snd_sub,Z,sub_zero]
  exact add_nonpos (mul_nonpos_of_nonpos_of_nonneg hl.le hzz.2.1)
    (mul_nonpos_of_nonpos_of_nonneg hm.le hzz.2.2)

theorem projected (t r : ℝ) :
    ∀ᶠ p in 𝓝 (0:Phase), nn (Z t r p) ∧
      ∀ z, nn z → dot (normal t r p) (z - Z t r p) ≤ 0 :=
  (strict_near t r).mono fun _ hp => projected_at hp

/-- 给定相位的符号条件可以由连续性或显式半径估计得到。 -/
theorem exact_sweep_at (t r : ℝ) (Q R : Form) (hQ : SPD Q) (hR : SPD R)
    (Qx : Match Q (xx t r) (dx t r)) (Qy : Match Q (xy r) (ex t r))
    (Rx : Match R (yx t r) (dy t r)) (Ry : Match R (yy t r) (ey t r))
    {p : Phase} (signs : StrictAt t r p) (x₀ : V) :
    IsStep Q R t (x₀,Y t r (prev r p),Z t r (prev r p),L t (prev r p)) (state t r p) := by
  have hp := projected_at signs
  apply sweep_of_stationarity Q R t _ _ _ _ _ _ _ _ hQ hR _ _ hp.1 hp.2 (multiplier t r p)
  · rw [x_stationarity]
    exact match_combo hQ Qx Qy _ _
  · rw [y_stationarity]
    exact match_combo hR Rx Ry _ _

theorem exact_sweep (t r : ℝ) (Q R : Form) (hQ : SPD Q) (hR : SPD R)
    (Qx : Match Q (xx t r) (dx t r)) (Qy : Match Q (xy r) (ex t r))
    (Rx : Match R (yx t r) (dy t r)) (Ry : Match R (yy t r) (ey t r)) :
    ∀ᶠ p in 𝓝 (0:Phase), ∀ x₀ : V,
      IsStep Q R t (x₀,Y t r (prev r p),Z t r (prev r p),L t (prev r p)) (state t r p) :=
  (strict_near t r).mono fun _ hp => exact_sweep_at t r Q R hQ hR Qx Qy Rx Ry hp

end Slack42
end
end
