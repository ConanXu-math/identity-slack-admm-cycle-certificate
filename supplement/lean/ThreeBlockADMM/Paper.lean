module

public import ThreeBlockADMM.Orbit

/-!
# The data of the problem and the remaining claims of Theorem 2.1

The numbers in `ThreeBlockADMM.Defs` and `ThreeBlockADMM.Step` are the ones that the formulas of
Xu and Wang (arXiv:2608.14396) produce: `M` and `N` are given by (2.3) and (2.4) (`m_eq`, `n_eq`),
`Q₁ = M⁻¹ - I` and `Q₂ = N⁻¹ - I` (`q1_mul_m`, `q2_mul_n`), the KKT point satisfies
`Q₁x⋆ = Q₂y⋆ = λ⋆` and `b̄ = x⋆ + y⋆ + z⋆` (2.5) (`kkt_eq`), and the spectra are those of (2.6)
(`q1_spectrum`, `q2_spectrum`).

The theorem also describes the projections along the cycle. The input of the projection that
produces a state is `q = z + λ` of that state (`projIn_stepQ`). Along the cycle the first
coordinate of `q` is always negative, the second is negative for two consecutive states and
positive for the other 64, and every coordinate is more than `1/1000` away from `0`
(`orbit_signs`): the sign word `(00)²(01)⁶⁴` of (2.7), with the stated margin.
-/

@[expose] public section

namespace ThreeBlockADMM

/-! ### The data -/

/-- `ε`, `μ` and `ν` of (2.3). -/
def eps : ℚ := 1 / 1000

@[inherit_doc eps] def mu : ℚ := 8957 / 10000

@[inherit_doc eps] def nu : ℚ := 999 / 1000

/-- `M = ε I + (μ - ε) d₁d₁ᵀ / d₁ᵀd₁` with `d₁ = (-1, 20)`. -/
theorem m_eq : m11 = eps + (mu - eps) * ((-1) * (-1)) / ((-1) ^ 2 + 20 ^ 2) ∧
    m12 = (mu - eps) * ((-1) * 20) / ((-1) ^ 2 + 20 ^ 2) ∧
    m22 = eps + (mu - eps) * (20 * 20) / ((-1) ^ 2 + 20 ^ 2) := by
  refine ⟨?_, ?_, ?_⟩ <;> norm_num [m11, m12, m22, eps, mu]

/-- `N = ε I + (ν - ε) d₂d₂ᵀ / d₂ᵀd₂` with `d₂ = (-1, 10)`. -/
theorem n_eq : n11 = eps + (nu - eps) * ((-1) * (-1)) / ((-1) ^ 2 + 10 ^ 2) ∧
    n12 = (nu - eps) * ((-1) * 10) / ((-1) ^ 2 + 10 ^ 2) ∧
    n22 = eps + (nu - eps) * (10 * 10) / ((-1) ^ 2 + 10 ^ 2) := by
  refine ⟨?_, ?_, ?_⟩ <;> norm_num [n11, n12, n22, eps, nu]

/-- `(Q₁ + I) M = I`, that is, `Q₁ = M⁻¹ - I`. -/
theorem q1_mul_m : (q1a + 1) * m11 + q1b * m12 = 1 ∧ (q1a + 1) * m12 + q1b * m22 = 0 ∧
    q1b * m11 + (q1c + 1) * m12 = 0 ∧ q1b * m12 + (q1c + 1) * m22 = 1 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num [q1a, q1b, q1c, m11, m12, m22]

/-- `(Q₂ + I) N = I`, that is, `Q₂ = N⁻¹ - I`. -/
theorem q2_mul_n : (q2a + 1) * n11 + q2b * n12 = 1 ∧ (q2a + 1) * n12 + q2b * n22 = 0 ∧
    q2b * n11 + (q2c + 1) * n12 = 0 ∧ q2b * n12 + (q2c + 1) * n22 = 1 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num [q2a, q2b, q2c, n11, n12, n22]

/-- The KKT point of (2.5), with `z⋆ = (0, 1)` and `λ⋆ = (-1, 0)`. -/
def xs : ℚ × ℚ := (-9365243 / 417824757, 178940000 / 417824757)

@[inherit_doc xs] def ys : ℚ × ℚ := (-998101 / 100899, 9980000 / 100899)

/-- `Q₁x⋆ = λ⋆`, `Q₂y⋆ = λ⋆` and `b̄ = x⋆ + y⋆ + z⋆`. -/
theorem kkt_eq : (q1a * xs.1 + q1b * xs.2 = -1 ∧ q1b * xs.1 + q1c * xs.2 = 0) ∧
    (q2a * ys.1 + q2b * ys.2 = -1 ∧ q2b * ys.1 + q2c * ys.2 = 0) ∧
    (b1 = xs.1 + ys.1 + 0 ∧ b2 = xs.2 + ys.2 + 1) := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_, ?_⟩ <;> norm_num [q1a, q1b, q1c, q2a, q2b, q2c, xs, ys, b1, b2]

/-- The trace and the determinant of `Q₁`: its eigenvalues are `999` and `1043/8957`. -/
theorem q1_spectrum : q1a + q1c = 999 + 1043 / 8957 ∧ q1a * q1c - q1b ^ 2 = 999 * (1043 / 8957) := by
  constructor <;> norm_num [q1a, q1b, q1c]

/-- The trace and the determinant of `Q₂`: its eigenvalues are `999` and `1/999`. -/
theorem q2_spectrum : q2a + q2c = 999 + 1 / 999 ∧ q2a * q2c - q2b ^ 2 = 999 * (1 / 999) := by
  constructor <;> norm_num [q2a, q2b, q2c]

/-! ### The projections along the cycle -/

/-- `q = z + λ` of a state. -/
def projIn (w : StateQ) : ℚ × ℚ := (w.2.2.1.1 + w.2.2.2.1, w.2.2.1.2 + w.2.2.2.2)

/-- After a sweep, `z + λ` is the input `b̄ - x - y + λ` of the projection of that sweep, taken
with the new `x` and `y` and the old `λ`. -/
theorem projIn_stepQ (w : StateQ) :
    projIn (stepQ w) = (b1 - (stepQ w).1.1 - (stepQ w).2.1.1 + w.2.2.2.1,
      b2 - (stepQ w).1.2 - (stepQ w).2.1.2 + w.2.2.2.2) := by
  simp only [projIn, stepQ, Prod.mk.injEq]
  constructor <;> ring

/-- Whether a coordinate of `q` is below `-1/1000`, and whether it is above `1/1000`, for both
coordinates. -/
def signs (w : StateQ) : (Bool × Bool) × (Bool × Bool) :=
  ((decide ((projIn w).1 < -1 / 1000), decide (1 / 1000 < (projIn w).1)),
    (decide ((projIn w).2 < -1 / 1000), decide (1 / 1000 < (projIn w).2)))

set_option maxRecDepth 100000 in
/-- The sign word `(00)²(01)⁶⁴` of (2.7), with a margin of more than `1/1000`: along the cycle the
first coordinate of `q` is below `-1/1000`, and the second is below `-1/1000` for two consecutive
states and above `1/1000` for the other 64. -/
theorem orbit_signs : orbit.map signs =
    List.replicate 2 ((true, false), (true, false)) ++
      List.replicate 64 ((true, false), (false, true)) := by
  decide +kernel

end ThreeBlockADMM

end
