module

public import ThreeBlockADMM.Defs
public import ThreeBlockADMM.Quadratic

/-!
# The closed form of one ADMM sweep

Each of the three minimisations of a sweep has a unique solution: the `x`- and `y`-steps are
linear solves with `M = (Q₁ + I)⁻¹` and `N = (Q₂ + I)⁻¹`, and the `z`-step is the projection of
`b̄ - x - y + λ` onto the non-negative quadrant. So a sweep is a function `stepR` of the state
(`isStep_iff`). The same function over the rationals is `stepQ`, which the kernel can evaluate,
and the two agree (`stepR_cast`).
-/

@[expose] public section

namespace ThreeBlockADMM

/-- The entries of `M = (Q₁ + I)⁻¹ = [[m11, m12], [m12, m22]]`. -/
def m11 : ℚ := 12957 / 4010000

@[inherit_doc m11] def m12 : ℚ := -8947 / 200500

@[inherit_doc m11] def m22 : ℚ := 358281 / 401000

/-- The entries of `N = (Q₂ + I)⁻¹ = [[n11, n12], [n12, n22]]`. -/
def n11 : ℚ := 1099 / 101000

@[inherit_doc n11] def n12 : ℚ := -499 / 5050

@[inherit_doc n11] def n22 : ℚ := 99901 / 101000

/-! ### The sweep over the reals -/

/-- The `x`-step: `M (b̄ - y - z + λ)`. -/
noncomputable def xR (y z l : V) : V :=
  ((m11 : ℝ) * ((b1 : ℝ) - y.1 - z.1 + l.1) + (m12 : ℝ) * ((b2 : ℝ) - y.2 - z.2 + l.2),
    (m12 : ℝ) * ((b1 : ℝ) - y.1 - z.1 + l.1) + (m22 : ℝ) * ((b2 : ℝ) - y.2 - z.2 + l.2))

/-- The `y`-step: `N (b̄ - x - z + λ)`. -/
noncomputable def yR (x z l : V) : V :=
  ((n11 : ℝ) * ((b1 : ℝ) - x.1 - z.1 + l.1) + (n12 : ℝ) * ((b2 : ℝ) - x.2 - z.2 + l.2),
    (n12 : ℝ) * ((b1 : ℝ) - x.1 - z.1 + l.1) + (n22 : ℝ) * ((b2 : ℝ) - x.2 - z.2 + l.2))

/-- The `z`-step: the projection of `b̄ - x - y + λ` onto the non-negative quadrant. -/
noncomputable def zR (x y l : V) : V :=
  (max ((b1 : ℝ) - x.1 - y.1 + l.1) 0, max ((b2 : ℝ) - x.2 - y.2 + l.2) 0)

/-- One sweep, as a function. -/
noncomputable def stepR (w : State) : State :=
  (xR w.2.1 w.2.2.1 w.2.2.2,
    yR (xR w.2.1 w.2.2.1 w.2.2.2) w.2.2.1 w.2.2.2,
    zR (xR w.2.1 w.2.2.1 w.2.2.2) (yR (xR w.2.1 w.2.2.1 w.2.2.2) w.2.2.1 w.2.2.2) w.2.2.2,
    w.2.2.2 - res (xR w.2.1 w.2.2.1 w.2.2.2) (yR (xR w.2.1 w.2.2.1 w.2.2.2) w.2.2.1 w.2.2.2)
      (zR (xR w.2.1 w.2.2.1 w.2.2.2) (yR (xR w.2.1 w.2.2.1 w.2.2.2) w.2.2.1 w.2.2.2) w.2.2.2))

/-! ### The three minimisations -/

theorem q1_pos : 0 < (q1a : ℝ) + 1 ∧ 0 < ((q1a : ℝ) + 1) * ((q1c : ℝ) + 1) - (q1b : ℝ) ^ 2 := by
  constructor <;> norm_num [q1a, q1b, q1c]

theorem q2_pos : 0 < (q2a : ℝ) + 1 ∧ 0 < ((q2a : ℝ) + 1) * ((q2c : ℝ) + 1) - (q2b : ℝ) ^ 2 := by
  constructor <;> norm_num [q2a, q2b, q2c]

/-- The `x`-step has the unique solution `xR`. -/
theorem x_min (y z l t : V) : (∀ u : V, L t y z l ≤ L u y z l) ↔ t = xR y z l := by
  have key : ∀ u : V, L u y z l =
      (((q1a : ℝ) + 1) * u.1 ^ 2 + 2 * (q1b : ℝ) * u.1 * u.2 + ((q1c : ℝ) + 1) * u.2 ^ 2) / 2 -
        (((b1 : ℝ) - y.1 - z.1 + l.1) * u.1 + ((b2 : ℝ) - y.2 - z.2 + l.2) * u.2) +
        (G y - (l.1 * (y.1 + z.1 - (b1 : ℝ)) + l.2 * (y.2 + z.2 - (b2 : ℝ))) +
          ((y.1 + z.1 - (b1 : ℝ)) ^ 2 + (y.2 + z.2 - (b2 : ℝ)) ^ 2) / 2) := by
    intro u
    simp only [L, F, res, dot, bbar, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub]
    ring
  have hs1 : ((q1a : ℝ) + 1) * (xR y z l).1 + (q1b : ℝ) * (xR y z l).2 =
      (b1 : ℝ) - y.1 - z.1 + l.1 := by
    simp only [xR]
    norm_num [q1a, q1b, m11, m12, m22]
    ring
  have hs2 : (q1b : ℝ) * (xR y z l).1 + ((q1c : ℝ) + 1) * (xR y z l).2 =
      (b2 : ℝ) - y.2 - z.2 + l.2 := by
    simp only [xR]
    norm_num [q1b, q1c, m11, m12, m22]
    ring
  rw [Prod.forall, Prod.ext_iff, ← quad_min_iff q1_pos.1 q1_pos.2 hs1 hs2 t.1 t.2]
  constructor
  · intro h u1 u2
    have := h u1 u2
    rw [key t, key (u1, u2)] at this
    linarith
  · intro h u1 u2
    rw [key t, key (u1, u2)]
    have := h u1 u2
    simp only at this ⊢
    linarith

/-- The `y`-step has the unique solution `yR`. -/
theorem y_min (x z l t : V) : (∀ u : V, L x t z l ≤ L x u z l) ↔ t = yR x z l := by
  have key : ∀ u : V, L x u z l =
      (((q2a : ℝ) + 1) * u.1 ^ 2 + 2 * (q2b : ℝ) * u.1 * u.2 + ((q2c : ℝ) + 1) * u.2 ^ 2) / 2 -
        (((b1 : ℝ) - x.1 - z.1 + l.1) * u.1 + ((b2 : ℝ) - x.2 - z.2 + l.2) * u.2) +
        (F x - (l.1 * (x.1 + z.1 - (b1 : ℝ)) + l.2 * (x.2 + z.2 - (b2 : ℝ))) +
          ((x.1 + z.1 - (b1 : ℝ)) ^ 2 + (x.2 + z.2 - (b2 : ℝ)) ^ 2) / 2) := by
    intro u
    simp only [L, G, res, dot, bbar, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub]
    ring
  have hs1 : ((q2a : ℝ) + 1) * (yR x z l).1 + (q2b : ℝ) * (yR x z l).2 =
      (b1 : ℝ) - x.1 - z.1 + l.1 := by
    simp only [yR]
    norm_num [q2a, q2b, n11, n12, n22]
    ring
  have hs2 : (q2b : ℝ) * (yR x z l).1 + ((q2c : ℝ) + 1) * (yR x z l).2 =
      (b2 : ℝ) - x.2 - z.2 + l.2 := by
    simp only [yR]
    norm_num [q2b, q2c, n11, n12, n22]
    ring
  rw [Prod.forall, Prod.ext_iff, ← quad_min_iff q2_pos.1 q2_pos.2 hs1 hs2 t.1 t.2]
  constructor
  · intro h u1 u2
    have := h u1 u2
    rw [key t, key (u1, u2)] at this
    linarith
  · intro h u1 u2
    rw [key t, key (u1, u2)]
    have := h u1 u2
    simp only at this ⊢
    linarith

/-- The `z`-step has the unique solution `zR`. -/
theorem z_min (x y l t : V) :
    (Nonneg t ∧ ∀ u : V, Nonneg u → L x y t l ≤ L x y u l) ↔ t = zR x y l := by
  have key : ∀ u : V, L x y u l =
      ((u.1 - ((b1 : ℝ) - x.1 - y.1 + l.1)) ^ 2 + (u.2 - ((b2 : ℝ) - x.2 - y.2 + l.2)) ^ 2) / 2 +
        (F x + G y - (l.1 ^ 2 + l.2 ^ 2) / 2) := by
    intro u
    simp only [L, res, dot, bbar, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub]
    ring
  rw [Prod.ext_iff]
  simp only [zR]
  rw [← proj_min_iff, ← proj_min_iff]
  constructor
  · rintro ⟨⟨h1, h2⟩, hmin⟩
    refine ⟨⟨h1, fun s hs => ?_⟩, ⟨h2, fun s hs => ?_⟩⟩
    · have := hmin (s, t.2) ⟨hs, h2⟩
      rw [key t, key (s, t.2)] at this
      simp only at this
      linarith
    · have := hmin (t.1, s) ⟨h1, hs⟩
      rw [key t, key (t.1, s)] at this
      simp only at this
      linarith
  · rintro ⟨⟨h1, m1⟩, ⟨h2, m2⟩⟩
    refine ⟨⟨h1, h2⟩, fun u hu => ?_⟩
    rw [key t, key u]
    have a := m1 u.1 hu.1
    have b := m2 u.2 hu.2
    linarith

/-- **A sweep is a function of the state.** -/
theorem isStep_iff (w w' : State) : IsStep w w' ↔ w' = stepR w := by
  obtain ⟨x', y', z', l'⟩ := w'
  simp only [IsStep, x_min, y_min, z_min, stepR, Prod.mk.injEq]
  constructor
  · rintro ⟨rfl, rfl, rfl, rfl⟩
    exact ⟨rfl, rfl, rfl, rfl⟩
  · rintro ⟨rfl, rfl, rfl, rfl⟩
    exact ⟨rfl, rfl, rfl, rfl⟩

theorem isStep_stepR (w : State) : IsStep w (stepR w) := (isStep_iff w _).2 rfl

/-! ### The sweep over the rationals -/

/-- A state with rational coordinates. -/
abbrev StateQ : Type := (ℚ × ℚ) × (ℚ × ℚ) × (ℚ × ℚ) × (ℚ × ℚ)

/-- One sweep, over the rationals. -/
def stepQ (w : StateQ) : StateQ :=
  let y := w.2.1
  let z := w.2.2.1
  let l := w.2.2.2
  let x1 := m11 * (b1 - y.1 - z.1 + l.1) + m12 * (b2 - y.2 - z.2 + l.2)
  let x2 := m12 * (b1 - y.1 - z.1 + l.1) + m22 * (b2 - y.2 - z.2 + l.2)
  let y1 := n11 * (b1 - x1 - z.1 + l.1) + n12 * (b2 - x2 - z.2 + l.2)
  let y2 := n12 * (b1 - x1 - z.1 + l.1) + n22 * (b2 - x2 - z.2 + l.2)
  let z1 := max (b1 - x1 - y1 + l.1) 0
  let z2 := max (b2 - x2 - y2 + l.2) 0
  ((x1, x2), (y1, y2), (z1, z2), (l.1 - (x1 + y1 + z1 - b1), l.2 - (x2 + y2 + z2 - b2)))

/-- A rational state, as a real state. -/
noncomputable def castSt (w : StateQ) : State :=
  (((w.1.1 : ℝ), (w.1.2 : ℝ)), ((w.2.1.1 : ℝ), (w.2.1.2 : ℝ)), ((w.2.2.1.1 : ℝ), (w.2.2.1.2 : ℝ)),
    ((w.2.2.2.1 : ℝ), (w.2.2.2.2 : ℝ)))

theorem castSt_injective : Function.Injective castSt := by
  rintro ⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩, ⟨a7, a8⟩⟩ ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩, ⟨c7, c8⟩⟩ h
  simp only [castSt, Prod.mk.injEq, Rat.cast_inj] at h
  simp only [Prod.mk.injEq]
  exact h

/-- The real sweep of a rational state is the rational sweep. -/
theorem stepR_cast (w : StateQ) : stepR (castSt w) = castSt (stepQ w) := by
  simp only [stepR, stepQ, castSt, xR, yR, zR, res, bbar, Prod.fst_add, Prod.snd_add,
    Prod.fst_sub, Prod.snd_sub, Rat.cast_max, Rat.cast_add, Rat.cast_sub, Rat.cast_mul,
    Rat.cast_zero, Prod.ext_iff]
  exact ⟨trivial, trivial, trivial, trivial, trivial⟩

theorem castSt_iterate (w : StateQ) (k : ℕ) : stepR^[k] (castSt w) = castSt (stepQ^[k] w) := by
  induction k with
  | zero => rfl
  | succ k ih => rw [Function.iterate_succ_apply', Function.iterate_succ_apply', ih, stepR_cast]

end ThreeBlockADMM

end
