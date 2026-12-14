module

public import ThreeBlockADMM.Quadratic

/-!
# Positive definite quadratic forms in three variables

A symmetric `3 × 3` matrix with positive leading principal minors gives a quadratic form that is
positive away from the origin: the form times two positive numbers is a sum of three squares.
-/

@[expose] public section

namespace ThreeBlockADMM.Attract

/-- The quadratic form of the symmetric matrix `[[a, b, c], [b, d, e], [c, e, f]]`. -/
def qf3 (a b c d e f v1 v2 v3 : ℝ) : ℝ :=
  a * v1 ^ 2 + d * v2 ^ 2 + f * v3 ^ 2 + 2 * b * v1 * v2 + 2 * c * v1 * v3 + 2 * e * v2 * v3

theorem qf3_identity (a b c d e f v1 v2 v3 : ℝ) :
    a * (a * d - b ^ 2) * qf3 a b c d e f v1 v2 v3 =
      (a * d - b ^ 2) * (a * v1 + b * v2 + c * v3) ^ 2 +
        ((a * d - b ^ 2) * v2 + (a * e - b * c) * v3) ^ 2 +
        a * (a * (d * f - e ^ 2) - b * (b * f - c * e) + c * (b * e - c * d)) * v3 ^ 2 := by
  unfold qf3
  ring

variable {a b c d e f : ℝ}

/-- A form with positive leading principal minors is non-negative. -/
theorem qf3_nonneg (h1 : 0 < a) (h2 : 0 < a * d - b ^ 2)
    (h3 : 0 < a * (d * f - e ^ 2) - b * (b * f - c * e) + c * (b * e - c * d)) (v1 v2 v3 : ℝ) :
    0 ≤ qf3 a b c d e f v1 v2 v3 := by
  have h : 0 ≤ a * (a * d - b ^ 2) * qf3 a b c d e f v1 v2 v3 := by
    rw [qf3_identity]
    have := mul_nonneg h2.le (sq_nonneg (a * v1 + b * v2 + c * v3))
    have := sq_nonneg ((a * d - b ^ 2) * v2 + (a * e - b * c) * v3)
    have := mul_nonneg (mul_nonneg h1.le h3.le) (sq_nonneg v3)
    linarith
  exact le_of_mul_le_mul_left (by rw [mul_zero]; exact h) (mul_pos h1 h2)

/-- A form with positive leading principal minors vanishes only at the origin. -/
theorem qf3_eq_zero (h1 : 0 < a) (h2 : 0 < a * d - b ^ 2)
    (h3 : 0 < a * (d * f - e ^ 2) - b * (b * f - c * e) + c * (b * e - c * d)) {v1 v2 v3 : ℝ}
    (h : qf3 a b c d e f v1 v2 v3 = 0) : v1 = 0 ∧ v2 = 0 ∧ v3 = 0 := by
  have hid := qf3_identity a b c d e f v1 v2 v3
  rw [h, mul_zero] at hid
  have n1 := mul_nonneg h2.le (sq_nonneg (a * v1 + b * v2 + c * v3))
  have n2 := sq_nonneg ((a * d - b ^ 2) * v2 + (a * e - b * c) * v3)
  have n3 := mul_nonneg (mul_nonneg h1.le h3.le) (sq_nonneg v3)
  have e3 : a * (a * (d * f - e ^ 2) - b * (b * f - c * e) + c * (b * e - c * d)) * v3 ^ 2 = 0 := by
    linarith
  have e2 : ((a * d - b ^ 2) * v2 + (a * e - b * c) * v3) ^ 2 = 0 := by linarith
  have e1 : (a * d - b ^ 2) * (a * v1 + b * v2 + c * v3) ^ 2 = 0 := by linarith
  have hv3 : v3 = 0 := by
    rcases mul_eq_zero.1 e3 with h0 | h0
    · exact absurd h0 (mul_pos h1 h3).ne'
    · exact pow_eq_zero_iff (by norm_num) |>.1 h0
  have hv2 : v2 = 0 := by
    have := pow_eq_zero_iff (n := 2) (by norm_num) |>.1 e2
    rw [hv3, mul_zero, add_zero] at this
    rcases mul_eq_zero.1 this with h0 | h0
    · exact absurd h0 h2.ne'
    · exact h0
  have hv1 : v1 = 0 := by
    rcases mul_eq_zero.1 e1 with h0 | h0
    · exact absurd h0 h2.ne'
    · have := pow_eq_zero_iff (n := 2) (by norm_num) |>.1 h0
      rw [hv3, hv2, mul_zero, mul_zero, add_zero, add_zero] at this
      rcases mul_eq_zero.1 this with h0 | h0
      · exact absurd h0 h1.ne'
      · exact h0
  exact ⟨hv1, hv2, hv3⟩

end ThreeBlockADMM.Attract

end
