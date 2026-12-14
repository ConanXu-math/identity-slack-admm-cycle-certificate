module

public import Solution

/-!
# 现稿两个有理二次规划的原始与对偶解

沿用 Goldstick v1.1.0 的数据与单步定义。两个三维约束矩阵均对称，
因此驻点方程中的转置与原矩阵相同。法锥条件使用论文的负号约定。
-/

@[expose] public section
noncomputable section
namespace ThreeBlockADMM

def Q₁ (x : V) : V :=
  (q1a * x.1 + q1b * x.2, q1b * x.1 + q1c * x.2)

def Q₂ (y : V) : V :=
  (q2a * y.1 + q2b * y.2, q2b * y.1 + q2c * y.2)

def IsKKT (w : State) : Prop :=
  Nonneg w.2.2.1 ∧ res w.1 w.2.1 w.2.2.1 = 0 ∧
  Q₁ w.1 = w.2.2.2 ∧ Q₂ w.2.1 = w.2.2.2 ∧
  ∀ u, Nonneg u → dot w.2.2.2 (u - w.2.2.1) ≤ 0

theorem kkt_spec : IsKKT kkt := by
  refine ⟨kkt_feasible.1, kkt_feasible.2, ?_, ?_, ?_⟩
  · ext <;> norm_num [Q₁, kkt, castSt, kktQ, xs, q1a, q1b, q1c]
  · ext <;> norm_num [Q₂, kkt, castSt, kktQ, ys, q2a, q2b, q2c]
  · intro u hu
    simp [kkt, castSt, kktQ, dot, hu.1]

theorem kkt_unique {w v : State} (hw : IsKKT w) (hv : IsKKT v) : w = v := by
  obtain ⟨x,y,z,l⟩ := w
  obtain ⟨a,b,c,m⟩ := v
  obtain ⟨hz, hr, hx, hy, hn⟩ := hw
  obtain ⟨hc, ht, ha, hb, hk⟩ := hv
  change x + y + z - bbar = 0 at hr
  change a + b + c - bbar = 0 at ht
  change Q₁ x = l at hx
  change Q₁ a = m at ha
  change Q₂ y = l at hy
  change Q₂ b = m at hb
  have hsum : (x - a) + (y - b) = c - z := by
    rw [sub_add_sub_comm, eq_sub_iff_add_eq]
    rw [sub_add_eq_add_sub, sub_eq_iff_eq_add, add_comm c]
    exact (sub_eq_zero.mp hr).trans (sub_eq_zero.mp ht).symm
  have eqx : Q₁ (x-a) = l-m := by
    rw [← hx, ← ha]
    ext <;> simp [Q₁] <;> ring
  have eqy : Q₂ (y-b) = l-m := by
    rw [← hy, ← hb]
    ext <;> simp [Q₂] <;> ring
  have bound : 2 * F (x-a) + 2 * G (y-b) ≤ 0 := by
    have key : 2 * F (x-a) + 2 * G (y-b) = dot (l-m) ((x-a)+(y-b)) := by
      calc
        _ = dot (Q₁ (x-a)) (x-a) + dot (Q₂ (y-b)) (y-b) := by
          unfold F G Q₁ Q₂ dot
          ring
        _ = _ := by rw [eqx, eqy]; simp [dot]; ring
    rw [key, hsum]
    have h₁ : dot l (c-z) ≤ 0 := hn c hc
    have h₂ : dot m (z-c) ≤ 0 := hk z hz
    simp only [dot, Prod.fst_sub, Prod.snd_sub] at h₁ h₂ ⊢
    linarith only [h₁, h₂]
  have x0 : x = a := by
    by_contra h
    have hG : 0 ≤ G (y-b) := by
      by_cases h' : y = b
      · simp [h', G]
      · exact (G_pos _ (sub_ne_zero.mpr h')).le
    linarith only [bound, hG, F_pos _ (sub_ne_zero.mpr h)]
  have y0 : y = b := by
    by_contra h
    rw [x0, sub_self, show F 0 = 0 by simp [F]] at bound
    linarith only [bound, G_pos _ (sub_ne_zero.mpr h)]
  have z0 : z = c := (sub_eq_zero.mp (show c-z = 0 by rw [← hsum, x0, y0]; simp)).symm
  have l0 : l = m := hx.symm.trans ((congrArg Q₁ x0).trans ha)
  rw [x0,y0,z0,l0]

theorem unique_kkt_66 : ∃! w, IsKKT w :=
  ⟨kkt, kkt_spec, fun _ hw => kkt_unique hw kkt_spec⟩

theorem orbit66_not_kkt (j : ℕ) : ¬ IsKKT (seq j) :=
  fun h => seq_ne_kkt j (kkt_unique h kkt_spec)

namespace Attract

def IsKKT (w : State) : Prop :=
  Nonneg w.2.2.1 ∧ res w.1 w.2.1 w.2.2.1 = 0 ∧
  matQx.mulVec w.1 + toV c1q = matA.mulVec w.2.2.2 ∧
  matQy.mulVec w.2.1 + toV c2q = matB.mulVec w.2.2.2 ∧
  ∀ u, Nonneg u → dot w.2.2.2 (u - w.2.2.1) ≤ 0

theorem kkt_spec : IsKKT kkt := by
  refine ⟨kkt_feasible.1, kkt_feasible.2, ?_, ?_, ?_⟩
  · ext <;> norm_num [Mat.mulVec, matQx, matA, c1q, kkt, castSt, kktQ, toV]
  · ext <;> norm_num [Mat.mulVec, matQy, matB, c2q, kkt, castSt, kktQ, toV]
  · intro u hu
    have h₁ : kkt.2.2.2.1 ≤ 0 := by norm_num [kkt, castSt, kktQ, toV]
    have h₂ : kkt.2.2.2.2.1 ≤ 0 := by norm_num [kkt, castSt, kktQ, toV]
    have e : dot kkt.2.2.2 (u - kkt.2.2.1) =
        kkt.2.2.2.1 * u.1 + kkt.2.2.2.2.1 * u.2.1 := by
      norm_num [kkt, castSt, kktQ, toV, dot]
    rw [e]
    exact add_nonpos (mul_nonpos_of_nonpos_of_nonneg h₁ hu.1)
      (mul_nonpos_of_nonpos_of_nonneg h₂ hu.2.1)

private theorem mul_sub (M : Mat) (a b : V) :
    M.mulVec (a-b) = M.mulVec a - M.mulVec b := by
  ext <;> simp [Mat.mulVec] <;> ring

private theorem adjoint_sum (x y l : V) :
    dot x (matA.mulVec l) + dot y (matB.mulVec l) =
      dot l (matA.mulVec x + matB.mulVec y) := by
  simp [dot, Mat.mulVec, matA, matB]
  ring

theorem kkt_unique {w v : State} (hw : IsKKT w) (hv : IsKKT v) : w = v := by
  obtain ⟨x,y,z,l⟩ := w
  obtain ⟨a,b,c,m⟩ := v
  obtain ⟨hz, hr, hx, hy, hn⟩ := hw
  obtain ⟨hc, ht, ha, hb, hk⟩ := hv
  simp only [res] at hr ht
  have hsum : matA.mulVec (x-a) + matB.mulVec (y-b) = c-z := by
    rw [mul_sub, mul_sub, sub_add_sub_comm, eq_sub_iff_add_eq]
    rw [sub_add_eq_add_sub, sub_eq_iff_eq_add, add_comm c]
    exact (sub_eq_zero.mp hr).trans (sub_eq_zero.mp ht).symm
  have eqx : matQx.mulVec (x-a) = matA.mulVec (l-m) := by
    rw [mul_sub, mul_sub, ← hx, ← ha, add_sub_add_right_eq_sub]
  have eqy : matQy.mulVec (y-b) = matB.mulVec (l-m) := by
    rw [mul_sub, mul_sub, ← hy, ← hb, add_sub_add_right_eq_sub]
  have bound : dot (x-a) (matQx.mulVec (x-a)) + dot (y-b) (matQy.mulVec (y-b)) ≤ 0 := by
    rw [eqx, eqy, adjoint_sum, hsum]
    have h₁ : dot l (c-z) ≤ 0 := hn c hc
    have h₂ : dot m (z-c) ≤ 0 := hk z hz
    simp only [dot, Prod.fst_sub, Prod.snd_sub] at h₁ h₂ ⊢
    linarith only [h₁, h₂]
  have x0 := sub_eq_zero.mp (Qx_eq_zero (le_antisymm
    (le_trans (le_add_of_nonneg_right (Qy_nonneg (y-b))) bound) (Qx_nonneg _)))
  have y0 := sub_eq_zero.mp (Qy_eq_zero (le_antisymm
    (le_trans (le_add_of_nonneg_left (Qx_nonneg (x-a))) bound) (Qy_nonneg _)))
  have z0 : z = c := by
    apply Eq.symm
    apply sub_eq_zero.mp
    rw [← hsum, x0, y0, sub_self, sub_self]
    ext <;> simp [Mat.mulVec]
  have l0 : l = m := by
    have e : matA.mulVec l = matA.mulVec m := by
      rw [← hx, ← ha, x0]
    exact (Ainv_A l).symm.trans ((congrArg matAinv.mulVec e).trans (Ainv_A m))
  rw [x0, y0, z0, l0]

theorem unique_kkt_23 : ∃! w, IsKKT w :=
  ⟨kkt, kkt_spec, fun _ hw => kkt_unique hw kkt_spec⟩

theorem orbit23_not_kkt (j : ℕ) : ¬ IsKKT (seq j) := by
  intro h
  have e := kkt_unique h kkt_spec
  exact not_isStep_seq_self j (e.symm ▸ isStep_kkt)

end Attract
end ThreeBlockADMM
end
end
