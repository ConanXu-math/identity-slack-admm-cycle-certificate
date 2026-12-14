module
public import RotationProof

/-! 用两组输入和梯度构造正定对称双线性型。 -/
@[expose] public section
noncomputable section
namespace Slack42

abbrev V := ℝ × ℝ × ℝ
abbrev Form := V → V → ℝ
def dot (u v : V) := u.1*v.1 + u.2.1*v.2.1 + u.2.2*v.2.2
def combo (a b : ℝ) (x y : V) : V := a • x + b • y

theorem dot_comm (x y : V) : dot x y = dot y x := by unfold dot; ring
theorem dot_combo (u x y : V) (a b : ℝ) :
    dot u (combo a b x y) = a * dot u x + b * dot u y := by
  simp [combo, dot]
  ring

theorem dot_pos (u : V) (h : u ≠ 0) : 0 < dot u u := by
  obtain ⟨a,b,c⟩ := u
  simp [dot] at *
  by_contra! bad
  apply h <;> nlinarith [sq_nonneg a, sq_nonneg b, sq_nonneg c]

structure SPD (Q : Form) : Prop where
  symm : ∀ x y, Q x y = Q y x
  lin : ∀ u x y a b, Q u (combo a b x y) = a * Q u x + b * Q u y
  pos : ∀ x, x ≠ 0 → 0 < Q x x

def Match (Q : Form) (x d : V) := ∀ u, Q x u = dot d u

theorem interpolate (x y d e : V) {a b c : ℝ}
    (hx : dot d x = a) (hxy : dot d y = b) (hyx : dot e x = b) (hy : dot e y = c)
    (ha : 0 < a) (hdet : 0 < a*c-b^2) :
    ∃ Q : Form, SPD Q ∧ Match Q x d ∧ Match Q y e := by
  let f := fun u => (c * dot d u - b * dot e u) / (a*c-b^2)
  let g := fun u => (a * dot e u - b * dot d u) / (a*c-b^2)
  let r := fun u => u - combo (f u) (g u) x y
  let Q : Form := fun u v => f u * dot d v + g u * dot e v + dot (r u) (r v)
  have fLin : ∀ u v i j, f (combo i j u v) = i * f u + j * f v := by
    intros; simp only [f, dot_combo]; ring
  have gLin : ∀ u v i j, g (combo i j u v) = i * g u + j * g v := by
    intros; simp only [g, dot_combo]; ring
  have rLin : ∀ u v i j, r (combo i j u v) = combo i j (r u) (r v) := by
    intros
    simp only [r, fLin, gLin]
    unfold combo
    module
  have dEq (u : V) : dot d u = a * f u + b * g u := by
    unfold f g
    rw [← mul_div_assoc, ← mul_div_assoc, ← add_div, eq_div_iff hdet.ne']
    ring
  have eEq (u : V) : dot e u = b * f u + c * g u := by
    unfold f g
    rw [← mul_div_assoc, ← mul_div_assoc, ← add_div, eq_div_iff hdet.ne']
    ring
  have fx : f x = 1 := by
    unfold f; rw [hx, hyx, div_eq_iff hdet.ne']; ring
  have gx : g x = 0 := by unfold g; rw [hx, hyx]; ring
  have fy : f y = 0 := by unfold f; rw [hxy, hy]; ring
  have gy : g y = 1 := by
    unfold g; rw [hxy, hy, div_eq_iff hdet.ne']; ring
  refine ⟨Q, ⟨?_, ?_, ?_⟩, ?_, ?_⟩
  · intro u v
    unfold Q
    rw [dEq u, dEq v, eEq u, eEq v, dot_comm (r u) (r v)]
    ring
  · intro u v w i j
    simp only [Q, rLin, dot_combo]
    ring
  · intro u hu
    unfold Q
    rw [dEq, eEq]
    by_cases h : f u ≠ 0 ∨ g u ≠ 0
    · have hq := gram_positive a b c (f u) (g u) ha hdet h
      have hr : 0 ≤ dot (r u) (r u) := by
        by_cases h0 : r u = 0
        · simp [h0,dot]
        · exact (dot_pos _ h0).le
      linarith
    · push Not at h
      have hr : r u = u := by simp [r, h.1, h.2, combo]
      simpa only [h.1, h.2, zero_mul, zero_add, hr] using
        (show 0 < 0 + (0:ℝ) + dot u u by simpa using dot_pos u hu)
  · intro u
    have hr : r x = 0 := by simp [r, combo, fx, gx]
    simp [Q, fx, gx, hr, dot]
  · intro u
    have hr : r y = 0 := by simp [r, combo, fy, gy]
    simp [Q, fy, gy, hr, dot]

end Slack42
end
end
