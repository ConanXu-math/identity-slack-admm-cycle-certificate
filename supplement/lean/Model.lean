module
public import Interpolation

/-! 论文定理 4.2 的三个单位块版本。变量顺序为 x、y、z、乘子。
Q 和 R 为三维空间的正定对称双线性型，目标函数中的线性项固定。 -/

@[expose] public section
noncomputable section
open Filter Topology
namespace Slack42

abbrev State := V × V × V × V
def rhs : V := (1,0,0)
def dual : V := (0,-1,-1)
def nn (z : V) : Prop := 0 ≤ z.1 ∧ 0 ≤ z.2.1 ∧ 0 ≤ z.2.2
def obj (Q : Form) (x : V) := Q x x / 2 + dot dual x
def penalty (l r : V) := dot r r / 2 - dot l r
def lag (Q R : Form) (x y z l : V) :=
  obj Q x + obj R y + penalty l (x+y+z-rhs)

def Feasible (w : State) := w.1 + w.2.1 + w.2.2.1 = rhs ∧ nn w.2.2.1

def IsStep (Q R : Form) (t : ℝ) (w v : State) : Prop :=
  (∀ x, lag Q R v.1 w.2.1 w.2.2.1 w.2.2.2 ≤ lag Q R x w.2.1 w.2.2.1 w.2.2.2) ∧
  (∀ y, lag Q R v.1 v.2.1 w.2.2.1 w.2.2.2 ≤ lag Q R v.1 y w.2.2.1 w.2.2.2) ∧
  nn v.2.2.1 ∧
  (∀ z, nn z → lag Q R v.1 v.2.1 v.2.2.1 w.2.2.2 ≤ lag Q R v.1 v.2.1 z w.2.2.2) ∧
  v.2.2.2 = w.2.2.2 - t • (v.1 + v.2.1 + v.2.2.1 - rhs)

def Counterexample (t : ℝ) : Prop :=
  ∃ (Q R : Form) (w : ℕ → State), SPD Q ∧ SPD R ∧ Feasible (w 0) ∧
    (∀ n, IsStep Q R t (w n) (w (n+1))) ∧ Bornology.IsBounded (Set.range w) ∧
    ¬ ∃ l, Tendsto w atTop (𝓝 l)

def Theorem42 : Prop := ∀ t : ℝ, 0 < t → Counterexample t

theorem match_combo {Q : Form} (hq : SPD Q) {x y d e : V}
    (hx : Match Q x d) (hy : Match Q y e) (i j : ℝ) :
    Match Q (combo i j x y) (combo i j d e) := by
  intro u
  rw [hq.symm, hq.lin, hq.symm u x, hq.symm u y, hx, hy, dot_comm (combo i j d e) u,
    dot_combo, dot_comm u d, dot_comm u e]

theorem dot_nonneg (u : V) : 0 ≤ dot u u := by
  by_cases h : u = 0
  · simp [h,dot]
  exact (dot_pos u h).le

private theorem optimal {Q : Form} (hq : SPD Q) (x y l r : V)
    (hx : Match Q x (l-r-dual)) :
    obj Q x + penalty l r ≤ obj Q y + penalty l (r+(y-x)) := by
  have h : 0 ≤ Q (y-x) (y-x) := by
    by_cases he : y-x = 0
    · have h0 := hq.lin 0 0 0 0 0
      simp [combo] at h0
      rw [he, h0]
    exact (hq.pos _ he).le
  have sub (u : V) : Q u (y-x) = Q u y - Q u x := by
    simpa [combo, sub_eq_add_neg] using hq.lin u y x 1 (-1)
  rw [sub, hq.symm _ y, hq.symm _ x, sub, sub, hq.symm y x, hx y, hx x] at h
  have hd := dot_nonneg (y-x)
  unfold obj
  rw [hx x]
  simp only [penalty, dot, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub] at h hd ⊢
  linarith only [h,hd]

theorem sweep_of_stationarity (Q R : Form) (t : ℝ) (x₀ y₀ z₀ l x y z m : V)
    (hQ : SPD Q) (hR : SPD R)
    (hx : Match Q x (l-(x+y₀+z₀-rhs)-dual))
    (hy : Match R y (l-(x+y+z₀-rhs)-dual))
    (hz : nn z) (proj : ∀ u, nn u → dot (l-(x+y+z-rhs)) (u-z) ≤ 0)
    (upd : m = l - t • (x+y+z-rhs)) :
    IsStep Q R t (x₀,y₀,z₀,l) (x,y,z,m) := by
  refine ⟨fun u => ?_, fun u => ?_, hz, fun u hu => ?_, upd⟩
  · have h := optimal hQ x u l _ hx
    rw [show x+y₀+z₀-rhs+(u-x) = u+y₀+z₀-rhs by abel] at h
    change lag Q R x y₀ z₀ l ≤ lag Q R u y₀ z₀ l
    unfold lag; linarith only [h]
  · have h := optimal hR y u l _ hy
    rw [show x+y+z₀-rhs+(u-y) = x+u+z₀-rhs by abel] at h
    change lag Q R x y z₀ l ≤ lag Q R x u z₀ l
    unfold lag; linarith only [h]
  · change lag Q R x y z l ≤ lag Q R x y u l
    have hn := proj u hu
    have hd := dot_nonneg (u-z)
    simp only [lag, penalty, dot, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub]
      at hn hd ⊢
    linarith only [hn,hd]

end Slack42
end
end
