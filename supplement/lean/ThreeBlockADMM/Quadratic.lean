module

public import Mathlib

/-!
# Minimisers of a convex quadratic in two variables, and of a distance on a half-line

The three minimisations of one ADMM sweep reduce to these two facts.
-/

@[expose] public section

namespace ThreeBlockADMM

variable {α γ δ : ℝ}

theorem quad_identity (α γ δ v1 v2 : ℝ) :
    α * (α * v1 ^ 2 + 2 * γ * v1 * v2 + δ * v2 ^ 2) =
      (α * v1 + γ * v2) ^ 2 + (α * δ - γ ^ 2) * v2 ^ 2 := by
  ring

/-- A positive definite form is non-negative. -/
theorem quad_nonneg (hα : 0 < α) (hd : 0 < α * δ - γ ^ 2) (v1 v2 : ℝ) :
    0 ≤ α * v1 ^ 2 + 2 * γ * v1 * v2 + δ * v2 ^ 2 := by
  have h : 0 ≤ α * (α * v1 ^ 2 + 2 * γ * v1 * v2 + δ * v2 ^ 2) := by
    rw [quad_identity]
    exact add_nonneg (sq_nonneg _) (mul_nonneg hd.le (sq_nonneg _))
  exact le_of_mul_le_mul_left (by rw [mul_zero]; exact h) hα

/-- A positive definite form vanishes only at the origin. -/
theorem quad_eq_zero (hα : 0 < α) (hd : 0 < α * δ - γ ^ 2) {v1 v2 : ℝ}
    (h : α * v1 ^ 2 + 2 * γ * v1 * v2 + δ * v2 ^ 2 = 0) : v1 = 0 ∧ v2 = 0 := by
  have h' : (α * v1 + γ * v2) ^ 2 + (α * δ - γ ^ 2) * v2 ^ 2 = 0 := by
    rw [← quad_identity, h, mul_zero]
  have h1 : (α * δ - γ ^ 2) * v2 ^ 2 = 0 := by
    have a := sq_nonneg (α * v1 + γ * v2)
    have b := mul_nonneg hd.le (sq_nonneg v2)
    linarith
  have hv2 : v2 = 0 := by
    rcases mul_eq_zero.1 h1 with h2 | h2
    · exact absurd h2 hd.ne'
    · exact pow_eq_zero_iff (by norm_num) |>.1 h2
  have h3 : (α * v1 + γ * v2) ^ 2 = 0 := by
    have b := mul_nonneg hd.le (sq_nonneg v2)
    have a := sq_nonneg (α * v1 + γ * v2)
    linarith
  have h4 : α * v1 + γ * v2 = 0 := pow_eq_zero_iff (by norm_num) |>.1 h3
  rw [hv2, mul_zero, add_zero] at h4
  rcases mul_eq_zero.1 h4 with h5 | h5
  · exact absurd h5 hα.ne'
  · exact ⟨h5, hv2⟩

/-- **The minimiser of a strictly convex quadratic.** If `(s1, s2)` solves the linear system of the
gradient, then `(t1, t2)` minimises `½ (α u1² + 2 γ u1 u2 + δ u2²) - (p1 u1 + p2 u2)` exactly when
it is `(s1, s2)`. -/
theorem quad_min_iff (hα : 0 < α) (hd : 0 < α * δ - γ ^ 2) {p1 p2 s1 s2 : ℝ}
    (h1 : α * s1 + γ * s2 = p1) (h2 : γ * s1 + δ * s2 = p2) (t1 t2 : ℝ) :
    (∀ u1 u2 : ℝ, (α * t1 ^ 2 + 2 * γ * t1 * t2 + δ * t2 ^ 2) / 2 - (p1 * t1 + p2 * t2) ≤
      (α * u1 ^ 2 + 2 * γ * u1 * u2 + δ * u2 ^ 2) / 2 - (p1 * u1 + p2 * u2)) ↔
      t1 = s1 ∧ t2 = s2 := by
  have key : ∀ u1 u2 : ℝ,
      (α * u1 ^ 2 + 2 * γ * u1 * u2 + δ * u2 ^ 2) / 2 - (p1 * u1 + p2 * u2) =
        (α * s1 ^ 2 + 2 * γ * s1 * s2 + δ * s2 ^ 2) / 2 - (p1 * s1 + p2 * s2) +
          (α * (u1 - s1) ^ 2 + 2 * γ * (u1 - s1) * (u2 - s2) + δ * (u2 - s2) ^ 2) / 2 := by
    intro u1 u2
    subst h1 h2
    ring
  constructor
  · intro h
    have hle := h s1 s2
    rw [key t1 t2] at hle
    have hnn := quad_nonneg hα hd (t1 - s1) (t2 - s2)
    have hz : α * (t1 - s1) ^ 2 + 2 * γ * (t1 - s1) * (t2 - s2) + δ * (t2 - s2) ^ 2 = 0 := by
      linarith
    obtain ⟨e1, e2⟩ := quad_eq_zero hα hd hz
    exact ⟨sub_eq_zero.1 e1, sub_eq_zero.1 e2⟩
  · rintro ⟨rfl, rfl⟩ u1 u2
    rw [key u1 u2]
    have hnn := quad_nonneg hα hd (u1 - t1) (u2 - t2)
    linarith

/-- **The nearest point of the half-line.** `s ≥ 0` minimises `(t - q)²` over `t ≥ 0` exactly when
`s = max q 0`. -/
theorem proj_min_iff (q s : ℝ) :
    (0 ≤ s ∧ ∀ t : ℝ, 0 ≤ t → (s - q) ^ 2 ≤ (t - q) ^ 2) ↔ s = max q 0 := by
  constructor
  · rintro ⟨hs, hmin⟩
    rcases le_total q 0 with hq | hq
    · rw [max_eq_right hq]
      have h0 := hmin 0 le_rfl
      nlinarith [mul_nonneg hs (neg_nonneg.2 hq), sq_nonneg s]
    · rw [max_eq_left hq]
      have h0 := hmin q hq
      have : (s - q) ^ 2 = 0 := le_antisymm (by simpa using h0) (sq_nonneg _)
      exact sub_eq_zero.1 (pow_eq_zero_iff (by norm_num) |>.1 this)
  · rintro rfl
    refine ⟨le_max_right _ _, fun t ht => ?_⟩
    rcases le_total q 0 with hq | hq
    · rw [max_eq_right hq]
      nlinarith [mul_nonneg ht (neg_nonneg.2 hq), sq_nonneg t]
    · rw [max_eq_left hq]
      simpa using sq_nonneg (t - q)

end ThreeBlockADMM

end
