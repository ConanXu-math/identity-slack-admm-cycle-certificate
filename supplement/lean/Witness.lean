module
public import Interpolation

/-! 在旋转平面上指定两个块和梯度。将 Gram 矩阵除以正弦以取得非退化极限。 -/
@[expose] public section
noncomputable section
open Filter Topology
namespace Slack42

def sine (r : ℝ) := 2*r/(1+r^2)
def cosine (r : ℝ) := 1-r*sine r

theorem circle (r : ℝ) : cosine r ^ 2 + sine r ^ 2 = 1 := by
  unfold cosine sine
  field_simp
  ring

def u (t r : ℝ) := cosine r * (7*t+7*r*sine r) + 7*sine r^2
def v (t r : ℝ) := 7*cosine r*sine r - sine r*(7*t+7*r*sine r)
def h (t r : ℝ) := 7*t*cosine r + 7*r*sine r
def j (t r : ℝ) := (7-7*t)*sine r

def d₁ (t r : ℝ) := u t r - 2*r*sine r^2
def d₂ (t r : ℝ) := -v t r - (8*r-2)*sine r^2
def e₁ (t r : ℝ) := v t r - 2*sine r^2
def e₂ (t r : ℝ) := u t r - (8+2*r)*sine r^2

def aSq (t r : ℝ) := 2*e₁ t r + 8*e₂ t r - 2*d₂ t r
def a (t r : ℝ) := Real.sqrt (aSq t r)
def disc (t r : ℝ) :=
  6*h t r - 2*(7*r+2)*j t r + a t r ^ 2/4 + (a t r*r/2)^2
def b (t r : ℝ) := Real.sqrt (disc t r) - a t r*r/2

def xx (t r : ℝ) : V := (a t r, 2*sine r, 8*sine r)
def xy (r : ℝ) : V := (0, 0, 2*sine r)
def yx (t r : ℝ) : V := (-a t r/2, -(7*r+2)*sine r, -sine r)
def yy (t r : ℝ) : V := (-b t r, -7*sine r, -(7*r+2)*sine r)
def dx (t r : ℝ) : V := (-a t r*r*sine r, d₁ t r, d₂ t r)
def ex (t r : ℝ) : V := (-a t r*sine r, e₁ t r, e₂ t r)
def dy (t r : ℝ) : V := ((-a t r*r/2-b t r)*sine r, h t r, -j t r)
def ey (t r : ℝ) : V := ((-a t r/2+b t r*r)*sine r, j t r, h t r)

def X₁ (t r : ℝ) := -a t r ^ 2*r + 2*d₁ t r + 8*d₂ t r
def X₂ (t r : ℝ) := 2*d₂ t r
def X₃ (t r : ℝ) := 2*e₂ t r
def Y₁ (t r : ℝ) :=
  (-a t r/2)*(-a t r*r/2-b t r) - (7*r+2)*h t r + j t r
def Y₂ (t r : ℝ) :=
  (-a t r/2)*(-a t r/2+b t r*r) - (7*r+2)*j t r - h t r
def Y₃ (t r : ℝ) :=
  -b t r*(-a t r/2+b t r*r) - 7*j t r - (7*r+2)*h t r

def Good (t r : ℝ) : Prop :=
  0 < aSq t r ∧ 0 < disc t r ∧ 0 < X₁ t r ∧
  0 < X₁ t r * X₃ t r - X₂ t r ^ 2 ∧ 0 < Y₁ t r ∧
  0 < Y₁ t r * Y₃ t r - Y₂ t r ^ 2

theorem good_zero (t : ℝ) (ht : 0 < t) : Good t 0 := by
  have hA : aSq t 0 = 56*t := by
    simp [aSq, e₁, e₂, d₂, u, v, sine, cosine]; ring
  have ha : a t 0 ^ 2 = 56*t := by
    unfold a; rw [hA, Real.sq_sqrt (by positivity)]
  have hd : disc t 0 = 56*t := by
    unfold disc
    rw [ha]
    simp [h,j,cosine,sine]; ring
  have hab : b t 0 = a t 0 := by simp [b,hd,a,hA]
  have hx : X₁ t 0 = 14*t := by simp [X₁,d₁,d₂,u,v,sine,cosine]; ring
  have hx' : X₂ t 0 = 0 := by simp [X₂,d₂,v,sine,cosine]
  have hx'' : X₃ t 0 = 14*t := by simp [X₃,e₂,u,sine,cosine]; ring
  have hy : Y₁ t 0 = 14*t := by
    simp [Y₁,hab,h,j,cosine,sine]; nlinarith only [ha]
  have hy' : Y₂ t 0 = 7*t := by
    simp [Y₂,h,j,cosine,sine]; nlinarith only [ha]
  have hy'' : Y₃ t 0 = 14*t := by
    simp [Y₃,hab,h,j,cosine,sine]; nlinarith only [ha]
  unfold Good
  rw [hA,hd,hx,hx',hx'',hy,hy',hy'']
  have ht2 := sq_pos_of_pos ht
  refine ⟨by positivity, by positivity, by positivity, ?_, by positivity, ?_⟩ <;>
    linarith only [ht2]

theorem good_near (t : ℝ) (ht : 0 < t) : ∀ᶠ r in 𝓝 (0 : ℝ), Good t r := by
  have cs : Continuous sine := by
    unfold sine
    exact (continuous_const.mul continuous_id).div (by fun_prop) (fun x => by positivity)
  have cc : Continuous cosine := by unfold cosine; fun_prop
  have cu : Continuous (u t) := by unfold u; fun_prop
  have cv : Continuous (v t) := by unfold v; fun_prop
  have ch : Continuous (h t) := by unfold h; fun_prop
  have cj : Continuous (j t) := by unfold j; fun_prop
  have cd : Continuous (d₁ t) := by unfold d₁; fun_prop
  have cd' : Continuous (d₂ t) := by unfold d₂; fun_prop
  have ce : Continuous (e₁ t) := by unfold e₁; fun_prop
  have ce' : Continuous (e₂ t) := by unfold e₂; fun_prop
  have ca2 : Continuous (aSq t) := by unfold aSq; fun_prop
  have ca : Continuous (a t) := by unfold a; fun_prop
  have cr : Continuous (disc t) := by unfold disc; fun_prop
  have cb : Continuous (b t) := by unfold b; fun_prop
  have cx : Continuous (X₁ t) := by unfold X₁; fun_prop
  have cy : Continuous (Y₁ t) := by unfold Y₁; fun_prop
  have cX : Continuous (fun r => X₁ t r * X₃ t r - X₂ t r ^ 2) := by
    unfold X₂ X₃; fun_prop
  have cY : Continuous (fun r => Y₁ t r * Y₃ t r - Y₂ t r ^ 2) := by
    unfold Y₂ Y₃; fun_prop
  obtain ⟨h1,h2,h3,h4,h5,h6⟩ := good_zero t ht
  have near : ∀ᶠ r in 𝓝 (0:ℝ), Good t r := by
    filter_upwards [ca2.continuousAt.eventually (lt_mem_nhds h1),
      cr.continuousAt.eventually (lt_mem_nhds h2), cx.continuousAt.eventually (lt_mem_nhds h3),
      (cX.tendsto 0).eventually (lt_mem_nhds h4), cy.continuousAt.eventually (lt_mem_nhds h5),
      (cY.tendsto 0).eventually (lt_mem_nhds h6)] with r h1' h2' h3' h4' h5' h6'
    exact ⟨h1',h2',h3',h4',h5',h6'⟩
  exact near

theorem forms (t r : ℝ) (hr : 0 < r) (ok : Good t r) :
    ∃ Q R : Form, SPD Q ∧ SPD R ∧ Match Q (xx t r) (dx t r) ∧
      Match Q (xy r) (ex t r) ∧ Match R (yx t r) (dy t r) ∧ Match R (yy t r) (ey t r) := by
  obtain ⟨h1,h2,h3,h4,h5,h6⟩ := ok
  have hs : 0 < sine r := by unfold sine; positivity
  have ha : a t r ^ 2 = aSq t r := Real.sq_sqrt h1.le
  have hb : (b t r + a t r*r/2)^2 = disc t r := by
    unfold b; rw [sub_add_cancel, Real.sq_sqrt h2.le]
  obtain ⟨Q,hQ,Qx,Qy⟩ := interpolate (xx t r) (xy r) (dx t r) (ex t r)
    (a := sine r * X₁ t r) (b := sine r * X₂ t r) (c := sine r * X₃ t r)
    (by simp only [dot,dx,xx,X₁]; ring) (by simp only [dot,dx,xy,X₂]; ring)
    (by simp only [dot,ex,xx,X₂]; unfold aSq at ha; linear_combination -sine r * ha)
    (by simp only [dot,ex,xy,X₃]; ring) (mul_pos hs h3)
    (by linarith only [mul_pos (sq_pos_of_pos hs) h4])
  obtain ⟨R,hR,Rx,Ry⟩ := interpolate (yx t r) (yy t r) (dy t r) (ey t r)
    (a := sine r * Y₁ t r) (b := sine r * Y₂ t r) (c := sine r * Y₃ t r)
    (by simp only [dot,dy,yx,Y₁]; ring)
    (by simp only [dot,dy,yy,Y₂]; unfold disc at hb; linear_combination sine r * hb)
    (by simp only [dot,ey,yx,Y₂]; ring)
    (by simp only [dot,ey,yy,Y₃]; ring) (mul_pos hs h5)
    (by linarith only [mul_pos (sq_pos_of_pos hs) h6])
  exact ⟨Q,R,hQ,hR,Qx,Qy,Rx,Ry⟩

end Slack42
end
end
