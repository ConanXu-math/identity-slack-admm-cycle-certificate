module
public import Model

/-! 把双线性型写为标准坐标下的实对称正定矩阵。 -/
@[expose] public section
noncomputable section
namespace Slack42
open Matrix

abbrev Mat := Matrix (Fin 3) (Fin 3) ℝ

def basis : Fin 3 → V := ![(1,0,0), (0,1,0), (0,0,1)]
def coords (x : V) : Fin 3 → ℝ := ![x.1,x.2.1,x.2.2]
def hessian (Q : Form) : Mat := Matrix.of fun i j => Q (basis i) (basis j)
def formOf (M : Mat) : Form := fun x y => coords x ⬝ᵥ (M *ᵥ coords y)

theorem expand_form {Q : Form} (hq : SPD Q) (x y : V) :
    Q x y = y.1 * Q x (basis 0) + y.2.1 * Q x (basis 1) + y.2.2 * Q x (basis 2) := by
  have e : combo 1 y.2.2 (combo y.1 y.2.1 (basis 0) (basis 1)) (basis 2) = y := by
    ext <;> simp [combo,basis]
  calc
    Q x y = Q x (combo 1 y.2.2 (combo y.1 y.2.1 (basis 0) (basis 1)) (basis 2)) :=
      congrArg (Q x) e.symm
    _ = _ := by rw [hq.lin, hq.lin, one_mul]

theorem represents {Q : Form} (hq : SPD Q) : formOf (hessian Q) = Q := by
  funext x y
  rw [hq.symm x y, expand_form hq y x, hq.symm y (basis 0), hq.symm y (basis 1),
    hq.symm y (basis 2), expand_form hq (basis 0) y, expand_form hq (basis 1) y,
    expand_form hq (basis 2) y]
  simp [formOf, hessian, coords, Matrix.mulVec, dotProduct, Fin.sum_univ_succ]
  ring

theorem hessian_positive {Q : Form} (hq : SPD Q) : (hessian Q).PosDef := by
  apply Matrix.posDef_iff_dotProduct_mulVec.mpr
  constructor
  · unfold Matrix.IsHermitian
    ext i j
    simp [hessian, hq.symm (basis j) (basis i)]
  intro u hu
  let x : V := (u 0, u 1, u 2)
  have hx : coords x = u := by funext i; fin_cases i <;> rfl
  have hn : x ≠ 0 := by
    intro h
    apply hu
    rw [← hx,h]
    funext i
    fin_cases i <;> rfl
  have pos := hq.pos x hn
  have h : 0 < formOf (hessian Q) x x := by rw [represents hq]; exact pos
  unfold formOf at h
  rw [hx] at h
  simpa using h

end Slack42
end
end
