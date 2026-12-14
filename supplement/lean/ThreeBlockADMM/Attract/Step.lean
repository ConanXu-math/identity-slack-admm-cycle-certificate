module

public import ThreeBlockADMM.Attract.Consts
public import ThreeBlockADMM.Attract.Quadratic

/-!
# The closed form of one ADMM sweep

The `x`- and `y`-steps are linear solves with `Kₓ = (Qₓ + AᵀA)⁻¹` and `Kᵧ = (Qᵧ + BᵀB)⁻¹`, and the
`z`-step is the projection of `t = b - A x - B y + λ` onto the non-negative octant. So a sweep is a
function `stepR` of the state (`isStep_iff`).

The linear part of a sweep, `coreG`, is written once for any rational vector space with a chosen
element `one`. It is used with the real numbers, with the rational numbers (`stepQ`, which the
kernel can evaluate) and, in `ThreeBlockADMM.Attract.Forms`, with affine forms. A linear map that
preserves `one` commutes with it (`coreG_map`).
-/

@[expose] public section

namespace ThreeBlockADMM.Attract

/-- The transpose. -/
def Mat.transpose (A : Mat) : Mat :=
  ⟨A.a11, A.a21, A.a31, A.a12, A.a22, A.a32, A.a13, A.a23, A.a33⟩

section Generic

variable {M N : Type} [AddCommGroup M] [Module ℚ M] [AddCommGroup N] [Module ℚ N]

/-- The product of a matrix and a vector of a rational vector space. -/
def Mat.mulVecG (A : Mat) (v : M × M × M) : M × M × M :=
  (A.a11 • v.1 + A.a12 • v.2.1 + A.a13 • v.2.2, A.a21 • v.1 + A.a22 • v.2.1 + A.a23 • v.2.2,
    A.a31 • v.1 + A.a32 • v.2.1 + A.a33 • v.2.2)

/-- A constant vector. -/
def constV (one : M) (q : ℚ × ℚ × ℚ) : M × M × M := (q.1 • one, q.2.1 • one, q.2.2 • one)

/-- A linear map, applied to each coordinate. -/
def map3 (φ : M →ₗ[ℚ] N) (v : M × M × M) : N × N × N := (φ v.1, φ v.2.1, φ v.2.2)

theorem map3_add (φ : M →ₗ[ℚ] N) (u v : M × M × M) : map3 φ (u + v) = map3 φ u + map3 φ v := by
  simp [map3]

theorem map3_sub (φ : M →ₗ[ℚ] N) (u v : M × M × M) : map3 φ (u - v) = map3 φ u - map3 φ v := by
  simp [map3]

theorem map3_mulVecG (φ : M →ₗ[ℚ] N) (A : Mat) (v : M × M × M) :
    map3 φ (A.mulVecG v) = A.mulVecG (map3 φ v) := by
  simp [map3, Mat.mulVecG]

theorem map3_constV (φ : M →ₗ[ℚ] N) (one : M) (q : ℚ × ℚ × ℚ) :
    map3 φ (constV one q) = constV (φ one) q := by
  simp [map3, constV]

/-- The `x`-step: `Kₓ (Aᵀ(b - B y - z + λ) - c₁)`. -/
def xG (one : M) (y z l : M × M × M) : M × M × M :=
  matKx.mulVecG (matA.transpose.mulVecG (constV one bq - matB.mulVecG y - z + l) - constV one c1q)

/-- The `y`-step: `Kᵧ (Bᵀ(b - A x - z + λ) - c₂)`. -/
def yG (one : M) (x z l : M × M × M) : M × M × M :=
  matKy.mulVecG (matB.transpose.mulVecG (constV one bq - matA.mulVecG x - z + l) - constV one c2q)

/-- The input `t = b - A x - B y + λ` of the projection. -/
def tG (one : M) (x y l : M × M × M) : M × M × M :=
  constV one bq - matA.mulVecG x - matB.mulVecG y + l

/-- The linear part of a sweep: the new `x`, the new `y` and the input `t` of the projection. -/
def coreG (one : M) (y z l : M × M × M) : (M × M × M) × (M × M × M) × (M × M × M) :=
  (xG one y z l, yG one (xG one y z l) z l, tG one (xG one y z l) (yG one (xG one y z l) z l) l)

theorem map3_xG (φ : M →ₗ[ℚ] N) (one : M) (y z l : M × M × M) :
    map3 φ (xG one y z l) = xG (φ one) (map3 φ y) (map3 φ z) (map3 φ l) := by
  simp only [xG, map3_mulVecG, map3_sub, map3_add, map3_constV]

theorem map3_yG (φ : M →ₗ[ℚ] N) (one : M) (x z l : M × M × M) :
    map3 φ (yG one x z l) = yG (φ one) (map3 φ x) (map3 φ z) (map3 φ l) := by
  simp only [yG, map3_mulVecG, map3_sub, map3_add, map3_constV]

theorem map3_tG (φ : M →ₗ[ℚ] N) (one : M) (x y l : M × M × M) :
    map3 φ (tG one x y l) = tG (φ one) (map3 φ x) (map3 φ y) (map3 φ l) := by
  simp only [tG, map3_mulVecG, map3_sub, map3_add, map3_constV]

/-- A linear map that sends `one` to `one'` commutes with the linear part of a sweep. -/
theorem coreG_map (φ : M →ₗ[ℚ] N) (one : M) (y z l : M × M × M) :
    (map3 φ (coreG one y z l).1, map3 φ (coreG one y z l).2.1, map3 φ (coreG one y z l).2.2) =
      coreG (φ one) (map3 φ y) (map3 φ z) (map3 φ l) := by
  simp only [coreG, map3_xG, map3_yG, map3_tG]

end Generic

/-! ### Real vectors -/

theorem mulVecG_real (A : Mat) (v : V) : A.mulVecG v = A.mulVec v := by
  simp [Mat.mulVecG, Mat.mulVec, Rat.smul_def]

theorem constV_real (q : ℚ × ℚ × ℚ) : constV (1 : ℝ) q = toV q := by
  simp [constV, toV, Rat.smul_def]

/-- The positive part, coordinate by coordinate. -/
noncomputable def pos (t : V) : V := (max t.1 0, max t.2.1 0, max t.2.2 0)

/-- The negative part, coordinate by coordinate. -/
noncomputable def neg (t : V) : V := (min t.1 0, min t.2.1 0, min t.2.2 0)

theorem sub_pos_eq_neg (t : V) : t - pos t = neg t := by
  have h : ∀ a : ℝ, a - max a 0 = min a 0 := fun a => by
    rcases le_total a 0 with h | h
    · rw [max_eq_right h, min_eq_left h, sub_zero]
    · rw [max_eq_left h, min_eq_right h, sub_self]
  simp [pos, neg, Prod.ext_iff, h]

/-- The `x`-step. -/
noncomputable def xR (y z l : V) : V := xG (1 : ℝ) y z l

/-- The `y`-step. -/
noncomputable def yR (x z l : V) : V := yG (1 : ℝ) x z l

/-- The input of the projection. -/
noncomputable def tR (x y l : V) : V := tG (1 : ℝ) x y l

/-- One sweep, as a function of the state. -/
noncomputable def stepR (w : State) : State :=
  (xR w.2.1 w.2.2.1 w.2.2.2, yR (xR w.2.1 w.2.2.1 w.2.2.2) w.2.2.1 w.2.2.2,
    pos (tR (xR w.2.1 w.2.2.1 w.2.2.2) (yR (xR w.2.1 w.2.2.1 w.2.2.2) w.2.2.1 w.2.2.2) w.2.2.2),
    w.2.2.2 - res (xR w.2.1 w.2.2.1 w.2.2.2) (yR (xR w.2.1 w.2.2.1 w.2.2.2) w.2.2.1 w.2.2.2)
      (pos (tR (xR w.2.1 w.2.2.1 w.2.2.2) (yR (xR w.2.1 w.2.2.1 w.2.2.2) w.2.2.1 w.2.2.2) w.2.2.2)))

theorem tR_eq (x y l : V) : tR x y l = toV bq - matA.mulVec x - matB.mulVec y + l := by
  simp only [tR, tG, mulVecG_real, constV_real]

/-- The new multiplier is the negative part of the input of the projection. -/
theorem sub_res_eq (x y l : V) : l - res x y (pos (tR x y l)) = neg (tR x y l) := by
  rw [← sub_pos_eq_neg, tR_eq]
  simp only [res]
  abel

/-! ### Positive definiteness -/

theorem dot_self_nonneg (v : V) : 0 ≤ dot v v := by
  unfold dot
  nlinarith [sq_nonneg v.1, sq_nonneg v.2.1, sq_nonneg v.2.2]

theorem dot_Qx (d : V) : dot d (matQx.mulVec d) =
    qf3 (85 / 93) (-1 / 57) (-3 / 11) (99 / 100) (-5 / 86) (7 / 78) d.1 d.2.1 d.2.2 := by
  simp only [dot, Mat.mulVec, matQx, qf3]
  push_cast
  ring

theorem dot_Qy (d : V) : dot d (matQy.mulVec d) =
    qf3 (99 / 100) (-1 / 51) (-3 / 47) (72 / 79) (-18 / 65) (4 / 43) d.1 d.2.1 d.2.2 := by
  simp only [dot, Mat.mulVec, matQy, qf3]
  push_cast
  ring

/-- `Qₓ` is positive semidefinite. -/
theorem Qx_nonneg (d : V) : 0 ≤ dot d (matQx.mulVec d) := by
  rw [dot_Qx]
  exact qf3_nonneg (by norm_num) (by norm_num) (by norm_num) _ _ _

/-- `Qₓ` is definite. -/
theorem Qx_eq_zero {d : V} (h : dot d (matQx.mulVec d) = 0) : d = 0 := by
  rw [dot_Qx] at h
  obtain ⟨h1, h2, h3⟩ := qf3_eq_zero (by norm_num) (by norm_num) (by norm_num) h
  exact Prod.ext h1 (Prod.ext h2 h3)

/-- `Qᵧ` is positive semidefinite. -/
theorem Qy_nonneg (d : V) : 0 ≤ dot d (matQy.mulVec d) := by
  rw [dot_Qy]
  exact qf3_nonneg (by norm_num) (by norm_num) (by norm_num) _ _ _

/-- `Qᵧ` is definite. -/
theorem Qy_eq_zero {d : V} (h : dot d (matQy.mulVec d) = 0) : d = 0 := by
  rw [dot_Qy] at h
  obtain ⟨h1, h2, h3⟩ := qf3_eq_zero (by norm_num) (by norm_num) (by norm_num) h
  exact Prod.ext h1 (Prod.ext h2 h3)

/-! ### The three minimisations -/

/-- Along the `x`-direction the augmented Lagrangian is its value at `xR` plus a positive definite
form of the displacement. -/
theorem L_x_eq (u y z l : V) : L u y z l = L (xR y z l) y z l +
    (dot (u - xR y z l) (matQx.mulVec (u - xR y z l)) +
      dot (matA.mulVec (u - xR y z l)) (matA.mulVec (u - xR y z l))) / 2 := by
  obtain ⟨u1, u2, u3⟩ := u
  obtain ⟨y1, y2, y3⟩ := y
  obtain ⟨z1, z2, z3⟩ := z
  obtain ⟨l1, l2, l3⟩ := l
  simp only [L, F, res, dot, Mat.mulVec, xR, xG, Mat.mulVecG, constV, Mat.transpose, toV, matA,
    matB, matQx, matKx, bq, c1q, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub,
    Rat.smul_def, mul_one]
  push_cast
  ring

/-- The same along the `y`-direction. -/
theorem L_y_eq (x u z l : V) : L x u z l = L x (yR x z l) z l +
    (dot (u - yR x z l) (matQy.mulVec (u - yR x z l)) +
      dot (matB.mulVec (u - yR x z l)) (matB.mulVec (u - yR x z l))) / 2 := by
  obtain ⟨u1, u2, u3⟩ := u
  obtain ⟨x1, x2, x3⟩ := x
  obtain ⟨z1, z2, z3⟩ := z
  obtain ⟨l1, l2, l3⟩ := l
  simp only [L, G, res, dot, Mat.mulVec, yR, yG, Mat.mulVecG, constV, Mat.transpose, toV, matA,
    matB, matQy, matKy, bq, c2q, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub,
    Rat.smul_def, mul_one]
  push_cast
  ring

/-- The `x`-step has the unique solution `xR`. -/
theorem x_min (y z l t : V) : (∀ u : V, L t y z l ≤ L u y z l) ↔ t = xR y z l := by
  constructor
  · intro h
    have h1 := h (xR y z l)
    rw [L_x_eq t] at h1
    have a := Qx_nonneg (t - xR y z l)
    have b := dot_self_nonneg (matA.mulVec (t - xR y z l))
    have h0 : dot (t - xR y z l) (matQx.mulVec (t - xR y z l)) = 0 := by linarith
    exact sub_eq_zero.1 (Qx_eq_zero h0)
  · rintro rfl u
    rw [L_x_eq u]
    have a := Qx_nonneg (u - xR y z l)
    have b := dot_self_nonneg (matA.mulVec (u - xR y z l))
    linarith

/-- The `y`-step has the unique solution `yR`. -/
theorem y_min (x z l t : V) : (∀ u : V, L x t z l ≤ L x u z l) ↔ t = yR x z l := by
  constructor
  · intro h
    have h1 := h (yR x z l)
    rw [L_y_eq x t] at h1
    have a := Qy_nonneg (t - yR x z l)
    have b := dot_self_nonneg (matB.mulVec (t - yR x z l))
    have h0 : dot (t - yR x z l) (matQy.mulVec (t - yR x z l)) = 0 := by linarith
    exact sub_eq_zero.1 (Qy_eq_zero h0)
  · rintro rfl u
    rw [L_y_eq x u]
    have a := Qy_nonneg (u - yR x z l)
    have b := dot_self_nonneg (matB.mulVec (u - yR x z l))
    linarith

/-- The `z`-step has the unique solution `pos (tR x y l)`. -/
theorem z_min (x y l t : V) :
    (Nonneg t ∧ ∀ u : V, Nonneg u → L x y t l ≤ L x y u l) ↔ t = pos (tR x y l) := by
  have key : ∀ u : V, L x y u l =
      ((u.1 - (tR x y l).1) ^ 2 + (u.2.1 - (tR x y l).2.1) ^ 2 + (u.2.2 - (tR x y l).2.2) ^ 2) / 2 +
        (F x + G y - dot l l / 2) := by
    intro u
    rw [tR_eq]
    simp only [L, res, dot, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub]
    ring
  rw [Prod.ext_iff, Prod.ext_iff]
  simp only [pos]
  rw [← proj_min_iff, ← proj_min_iff, ← proj_min_iff]
  constructor
  · rintro ⟨⟨h1, h2, h3⟩, hmin⟩
    refine ⟨⟨h1, fun s hs => ?_⟩, ⟨h2, fun s hs => ?_⟩, ⟨h3, fun s hs => ?_⟩⟩
    · have := hmin (s, t.2.1, t.2.2) ⟨hs, h2, h3⟩
      rw [key t, key (s, t.2.1, t.2.2)] at this
      simp only at this
      linarith
    · have := hmin (t.1, s, t.2.2) ⟨h1, hs, h3⟩
      rw [key t, key (t.1, s, t.2.2)] at this
      simp only at this
      linarith
    · have := hmin (t.1, t.2.1, s) ⟨h1, h2, hs⟩
      rw [key t, key (t.1, t.2.1, s)] at this
      simp only at this
      linarith
  · rintro ⟨⟨h1, m1⟩, ⟨h2, m2⟩, ⟨h3, m3⟩⟩
    refine ⟨⟨h1, h2, h3⟩, fun u hu => ?_⟩
    rw [key t, key u]
    have a := m1 u.1 hu.1
    have b := m2 u.2.1 hu.2.1
    have c := m3 u.2.2 hu.2.2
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

/-- A sweep in terms of its linear part: the multiplier is the negative part of `t`. -/
theorem stepR_eq (w : State) : stepR w =
    ((coreG (1 : ℝ) w.2.1 w.2.2.1 w.2.2.2).1, (coreG (1 : ℝ) w.2.1 w.2.2.1 w.2.2.2).2.1,
      pos (coreG (1 : ℝ) w.2.1 w.2.2.1 w.2.2.2).2.2, neg (coreG (1 : ℝ) w.2.1 w.2.2.1 w.2.2.2).2.2) := by
  simp only [stepR, sub_res_eq]
  rfl

/-! ### The sweep over the rationals -/

/-- Rational vectors of length 3. -/
abbrev Q3 : Type := ℚ × ℚ × ℚ

/-- A state with rational coordinates. -/
abbrev StateQ : Type := Q3 × Q3 × Q3 × Q3

/-- The positive part, over the rationals. -/
def posQ (t : Q3) : Q3 := (max t.1 0, max t.2.1 0, max t.2.2 0)

/-- The negative part, over the rationals. -/
def negQ (t : Q3) : Q3 := (min t.1 0, min t.2.1 0, min t.2.2 0)

/-- One sweep, over the rationals. -/
def stepQ (w : StateQ) : StateQ :=
  ((coreG (1 : ℚ) w.2.1 w.2.2.1 w.2.2.2).1, (coreG (1 : ℚ) w.2.1 w.2.2.1 w.2.2.2).2.1,
    posQ (coreG (1 : ℚ) w.2.1 w.2.2.1 w.2.2.2).2.2, negQ (coreG (1 : ℚ) w.2.1 w.2.2.1 w.2.2.2).2.2)

/-- A rational state, as a real state. -/
noncomputable def castSt (w : StateQ) : State := (toV w.1, toV w.2.1, toV w.2.2.1, toV w.2.2.2)

theorem toV_injective : Function.Injective toV := by
  rintro ⟨a1, a2, a3⟩ ⟨c1, c2, c3⟩ h
  simp only [toV, Prod.mk.injEq, Rat.cast_inj] at h
  simp only [Prod.mk.injEq]
  exact h

theorem castSt_injective : Function.Injective castSt := by
  rintro ⟨a1, a2, a3, a4⟩ ⟨c1, c2, c3, c4⟩ h
  simp only [castSt, Prod.mk.injEq] at h
  obtain ⟨h1, h2, h3, h4⟩ := h
  rw [toV_injective h1, toV_injective h2, toV_injective h3, toV_injective h4]

theorem toV_eq_map3 (q : Q3) : toV q = map3 (Algebra.linearMap ℚ ℝ) q := by
  simp [toV, map3]

theorem pos_toV (t : Q3) : pos (toV t) = toV (posQ t) := by
  simp [pos, toV, posQ]

theorem neg_toV (t : Q3) : neg (toV t) = toV (negQ t) := by
  simp [neg, toV, negQ]

/-- The real sweep of a rational state is the rational sweep. -/
theorem stepR_cast (w : StateQ) : stepR (castSt w) = castSt (stepQ w) := by
  have c := coreG_map (Algebra.linearMap ℚ ℝ) (1 : ℚ) w.2.1 w.2.2.1 w.2.2.2
  simp only [← toV_eq_map3, Algebra.linearMap_apply, map_one] at c
  rw [stepR_eq]
  simp only [castSt, stepQ, ← c, pos_toV, neg_toV]

theorem castSt_iterate (w : StateQ) (k : ℕ) : stepR^[k] (castSt w) = castSt (stepQ^[k] w) := by
  induction k with
  | zero => rfl
  | succ k ih => rw [Function.iterate_succ_apply', Function.iterate_succ_apply', ih, stepR_cast]

end ThreeBlockADMM.Attract

end
