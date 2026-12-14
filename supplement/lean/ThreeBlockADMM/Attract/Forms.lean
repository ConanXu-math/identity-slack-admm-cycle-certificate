module

public import ThreeBlockADMM.Attract.Step

/-!
# Following a neighbourhood of the cycle with affine forms

After the first sweep a state is determined by its *reduced state* `(y, t)`, where `t = z + λ` is
the input of the last projection: `z` and `λ` are the positive and negative parts of `t`. One sweep
acts on reduced states by `redStep`.

A reduced state near the cycle is written as the cycle's state plus a perturbation `e` in `ℝ⁶`.
Each coordinate is then an affine form in `e` with rational coefficients (`LF`). As long as the
signs of the three coordinates of `t` are known, a sweep maps affine forms to affine forms by a
rational computation (`stepS`, `redStep_evalS`), which the kernel can carry out.

The signs are known on the ellipsoid `eᵀPe < ρ` of the paper (`pform`, `rho`): by the
Cauchy–Schwarz inequality for `P`, an affine form `c + a·e` keeps the sign of `c` there when
`(a P⁻¹ aᵀ) ρ < c²` (`MarginOK`, `margin_sound`). `checkChain` checks this along a word of sign
patterns, together with a list of the affine forms after each sweep, and `chain_sound` concludes
that the sweeps follow the affine forms.
-/

@[expose] public section

namespace ThreeBlockADMM.Attract

/-- Rational vectors of length 6: the coefficients of a linear form on `ℝ⁶`. -/
abbrev Q6 : Type := Q3 × Q3

/-- Perturbations of a reduced state `(y, t)`. -/
abbrev E : Type := V × V

/-- The linear form `a ↦ a · v`. -/
noncomputable def dotL (v : V) : Q3 →ₗ[ℚ] ℝ where
  toFun a := dot (toV a) v
  map_add' a b := by
    simp only [dot, toV, Prod.fst_add, Prod.snd_add, Rat.cast_add]
    ring
  map_smul' q a := by
    simp only [dot, toV, Prod.smul_fst, Prod.smul_snd, smul_eq_mul, Rat.cast_mul, RingHom.id_apply,
      Rat.smul_def]
    ring

theorem dotL_apply (v : V) (a : Q3) : dotL v a = dot (toV a) v := rfl

/-- The linear form `a ↦ a · e` on coefficient vectors. -/
noncomputable def linL (e : E) : Q6 →ₗ[ℚ] ℝ := (dotL e.1).coprod (dotL e.2)

theorem linL_apply (e : E) (a : Q6) : linL e a = dot (toV a.1) e.1 + dot (toV a.2) e.2 := by
  simp [linL, dotL_apply]

/-- An affine form on `ℝ⁶` with rational coefficients: its constant and its linear part. -/
abbrev LF : Type := ℚ × Q6

/-- The constant form `1`. -/
def oneLF : LF := (1, 0)

/-- The value of an affine form at `e`. -/
noncomputable def evalLF (e : E) : LF →ₗ[ℚ] ℝ := (Algebra.linearMap ℚ ℝ).coprod (linL e)

theorem evalLF_apply (e : E) (f : LF) : evalLF e f = (f.1 : ℝ) + linL e f.2 := by
  simp [evalLF]

theorem evalLF_one (e : E) : evalLF e oneLF = 1 := by
  simp [evalLF_apply, oneLF]

/-! ### The sweep on affine forms -/

/-- A vector of `ℝ³` whose coordinates are affine forms. -/
abbrev LV : Type := LF × LF × LF

/-- The signs of the three coordinates of `t`: `true` for positive. -/
abbrev Sig : Type := Bool × Bool × Bool

/-- The positive part of `t` when its signs are `σ`. -/
def sel (σ : Sig) (t : LV) : LV :=
  (if σ.1 then t.1 else 0, if σ.2.1 then t.2.1 else 0, if σ.2.2 then t.2.2 else 0)

/-- The negative part of `t` when its signs are `σ`. -/
def nsel (σ : Sig) (t : LV) : LV :=
  (if σ.1 then 0 else t.1, if σ.2.1 then 0 else t.2.1, if σ.2.2 then 0 else t.2.2)

/-- One sweep on a reduced state of affine forms, for the signs `σ`. -/
def stepS (σ : Sig) (S : LV × LV) : LV × LV :=
  ((coreG oneLF S.1 (sel σ S.2) (nsel σ S.2)).2.1, (coreG oneLF S.1 (sel σ S.2) (nsel σ S.2)).2.2)

/-- One sweep on a real reduced state `(y, t)`. -/
noncomputable def redStep (s : V × V) : V × V :=
  ((coreG (1 : ℝ) s.1 (pos s.2) (neg s.2)).2.1, (coreG (1 : ℝ) s.1 (pos s.2) (neg s.2)).2.2)

/-- The real reduced state given by affine forms at `e`. -/
noncomputable def evalS (e : E) (S : LV × LV) : V × V :=
  (map3 (evalLF e) S.1, map3 (evalLF e) S.2)

/-- The coordinates of `t` have the signs `σ`, weakly. -/
def SignOK (σ : Sig) (t : V) : Prop :=
  (if σ.1 then 0 ≤ t.1 else t.1 ≤ 0) ∧ (if σ.2.1 then 0 ≤ t.2.1 else t.2.1 ≤ 0) ∧
    (if σ.2.2 then 0 ≤ t.2.2 else t.2.2 ≤ 0)

theorem max_ite (φ : LF →ₗ[ℚ] ℝ) (s : Bool) (f : LF) (h : if s then 0 ≤ φ f else φ f ≤ 0) :
    max (φ f) 0 = φ (if s then f else 0) := by
  cases s <;> simp_all

theorem min_ite (φ : LF →ₗ[ℚ] ℝ) (s : Bool) (f : LF) (h : if s then 0 ≤ φ f else φ f ≤ 0) :
    min (φ f) 0 = φ (if s then 0 else f) := by
  cases s <;> simp_all

theorem pos_map3 (φ : LF →ₗ[ℚ] ℝ) (σ : Sig) (t : LV) (h : SignOK σ (map3 φ t)) :
    pos (map3 φ t) = map3 φ (sel σ t) := by
  obtain ⟨h1, h2, h3⟩ := h
  simp only [pos, map3, sel, Prod.mk.injEq]
  exact ⟨max_ite φ _ _ h1, max_ite φ _ _ h2, max_ite φ _ _ h3⟩

theorem neg_map3 (φ : LF →ₗ[ℚ] ℝ) (σ : Sig) (t : LV) (h : SignOK σ (map3 φ t)) :
    neg (map3 φ t) = map3 φ (nsel σ t) := by
  obtain ⟨h1, h2, h3⟩ := h
  simp only [neg, map3, nsel, Prod.mk.injEq]
  exact ⟨min_ite φ _ _ h1, min_ite φ _ _ h2, min_ite φ _ _ h3⟩

/-- **A sweep maps affine forms to affine forms**, as long as the signs of `t` are `σ`. -/
theorem redStep_evalS (e : E) (σ : Sig) (S : LV × LV) (h : SignOK σ (map3 (evalLF e) S.2)) :
    redStep (evalS e S) = evalS e (stepS σ S) := by
  have c := coreG_map (evalLF e) oneLF S.1 (sel σ S.2) (nsel σ S.2)
  rw [evalLF_one] at c
  simp only [redStep, evalS, stepS, pos_map3 _ σ _ h, neg_map3 _ σ _ h]
  rw [← c]

/-! ### The ellipsoid -/

/-- The quadratic form `eᵀPe` of the matrix `P` of the paper's Appendix B.3. -/
noncomputable def pform (e : E) : ℝ :=
  e.1.1 ^ 2 + e.1.2.1 ^ 2 + 3 * e.1.2.2 ^ 2 + 3 / 2 * e.2.1 ^ 2 + 8 * e.2.2.1 ^ 2 +
    7 * e.2.2.2 ^ 2 - e.1.1 * e.2.2.1 + e.1.1 * e.2.2.2 + e.1.2.1 * e.1.2.2 -
    2 * e.1.2.1 * e.2.2.1 + 2 * e.1.2.1 * e.2.2.2 + 2 * e.1.2.2 * e.2.1 - 7 * e.1.2.2 * e.2.2.1 +
    7 * e.1.2.2 * e.2.2.2 - 3 * e.2.1 * e.2.2.1 + 3 * e.2.1 * e.2.2.2 - 13 * e.2.2.1 * e.2.2.2

/-- The radius of the ellipsoid: `eᵀPe < 1/4000`. -/
def rho : ℚ := 1 / 4000

/-- The rows of the unit upper triangular `U` with `P = UᵀDU`. -/
def u1 : Q6 := ((1, 0, 0), (0, -1 / 2, 1 / 2))

@[inherit_doc u1] def u2 : Q6 := ((0, 1, 1 / 2), (0, -1, 1))

@[inherit_doc u1] def u3 : Q6 := ((0, 0, 1), (4 / 11, -12 / 11, 12 / 11))

@[inherit_doc u1] def u4 : Q6 := ((0, 0, 0), (1, -9 / 25, 9 / 25))

@[inherit_doc u1] def u5 : Q6 := ((0, 0, 0), (0, 1, -61 / 111))

@[inherit_doc u1] def u6 : Q6 := ((0, 0, 0), (0, 0, 1))

/-- `P = UᵀDU` with `D = diag(1, 1, 11/4, 25/22, 333/100, 49/37)`: so `P` is positive definite. -/
theorem pform_eq (e : E) : pform e = (linL e u1) ^ 2 + (linL e u2) ^ 2 + 11 / 4 * (linL e u3) ^ 2 +
    25 / 22 * (linL e u4) ^ 2 + 333 / 100 * (linL e u5) ^ 2 + 49 / 37 * (linL e u6) ^ 2 := by
  simp only [pform, linL_apply, dot, toV, u1, u2, u3, u4, u5, u6]
  push_cast
  ring

theorem pform_nonneg (e : E) : 0 ≤ pform e := by
  rw [pform_eq]
  positivity

/-- The inner product of two coefficient vectors. -/
def dotQ (a b : Q6) : ℚ :=
  a.1.1 * b.1.1 + a.1.2.1 * b.1.2.1 + a.1.2.2 * b.1.2.2 + a.2.1 * b.2.1 + a.2.2.1 * b.2.2.1 +
    a.2.2.2 * b.2.2.2

/-- The columns of `U⁻¹`. -/
def v1 : Q6 := ((1, 0, 0), (0, 0, 0))

@[inherit_doc v1] def v2 : Q6 := ((0, 1, 0), (0, 0, 0))

@[inherit_doc v1] def v3 : Q6 := ((0, -1 / 2, 1), (0, 0, 0))

@[inherit_doc v1] def v4 : Q6 := ((0, 2 / 11, -4 / 11), (1, 0, 0))

@[inherit_doc v1] def v5 : Q6 := ((1 / 2, 13 / 25, 24 / 25), (9 / 25, 1, 0))

@[inherit_doc v1] def v6 : Q6 := ((-25 / 111, -26 / 111, -16 / 37), (-6 / 37, 61 / 111, 1))

/-- `a P⁻¹ aᵀ`. -/
def kappaQ (a : Q6) : ℚ :=
  (dotQ a v1) ^ 2 + (dotQ a v2) ^ 2 + (dotQ a v3) ^ 2 / (11 / 4) + (dotQ a v4) ^ 2 / (25 / 22) +
    (dotQ a v5) ^ 2 / (333 / 100) + (dotQ a v6) ^ 2 / (49 / 37)

theorem kappaQ_nonneg (a : Q6) : 0 ≤ kappaQ a := by
  unfold kappaQ
  positivity

/-- A linear form in the coordinates `U e`. -/
theorem linL_decomp (e : E) (a : Q6) : linL e a =
    (dotQ a v1 : ℝ) * linL e u1 + (dotQ a v2 : ℝ) * linL e u2 + (dotQ a v3 : ℝ) * linL e u3 +
      (dotQ a v4 : ℝ) * linL e u4 + (dotQ a v5 : ℝ) * linL e u5 + (dotQ a v6 : ℝ) * linL e u6 := by
  simp only [linL_apply, dot, toV, dotQ, u1, u2, u3, u4, u5, u6, v1, v2, v3, v4, v5, v6]
  push_cast
  ring

/-- **The Cauchy–Schwarz inequality for `P`**: `(a·e)² ≤ (a P⁻¹ aᵀ) (eᵀPe)`. -/
theorem lin_sq_le (e : E) (a : Q6) : (linL e a) ^ 2 ≤ (kappaQ a : ℝ) * pform e := by
  have h := Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul (Finset.univ : Finset (Fin 6))
    (r := ![(dotQ a v1 : ℝ) * linL e u1, (dotQ a v2 : ℝ) * linL e u2, (dotQ a v3 : ℝ) * linL e u3,
      (dotQ a v4 : ℝ) * linL e u4, (dotQ a v5 : ℝ) * linL e u5, (dotQ a v6 : ℝ) * linL e u6])
    (f := ![(dotQ a v1 : ℝ) ^ 2, (dotQ a v2 : ℝ) ^ 2, (dotQ a v3 : ℝ) ^ 2 / (11 / 4),
      (dotQ a v4 : ℝ) ^ 2 / (25 / 22), (dotQ a v5 : ℝ) ^ 2 / (333 / 100),
      (dotQ a v6 : ℝ) ^ 2 / (49 / 37)])
    (g := ![(linL e u1) ^ 2, (linL e u2) ^ 2, 11 / 4 * (linL e u3) ^ 2, 25 / 22 * (linL e u4) ^ 2,
      333 / 100 * (linL e u5) ^ 2, 49 / 37 * (linL e u6) ^ 2])
    (by intro i _; fin_cases i <;> simp <;> positivity)
    (by intro i _; fin_cases i <;> simp <;> positivity)
    (by
      intro i _
      fin_cases i <;> simp <;> apply le_of_eq <;> field_simp)
  simp only [Fin.sum_univ_six, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val] at h
  rw [linL_decomp e a, pform_eq e]
  unfold kappaQ
  push_cast
  convert h using 2

/-! ### Margins -/

/-- The affine form `f = c + a·e` keeps the sign `s` on the ellipsoid: `c` has that sign and
`(a P⁻¹ aᵀ) ρ < c²`. -/
def MarginOK (s : Bool) (f : LF) : Prop :=
  (if s then 0 < f.1 else f.1 < 0) ∧ kappaQ f.2 * rho < f.1 ^ 2

instance (s : Bool) (f : LF) : Decidable (MarginOK s f) := by
  unfold MarginOK
  infer_instance

theorem lin_sq_le_rho (e : E) (he : pform e ≤ (rho : ℝ)) (a : Q6) :
    (linL e a) ^ 2 ≤ ((kappaQ a * rho : ℚ) : ℝ) := by
  have h1 := lin_sq_le e a
  have hk : (0 : ℝ) ≤ (kappaQ a : ℝ) := by exact_mod_cast kappaQ_nonneg a
  have h2 : (kappaQ a : ℝ) * pform e ≤ (kappaQ a : ℝ) * (rho : ℝ) :=
    mul_le_mul_of_nonneg_left he hk
  push_cast
  linarith

theorem margin_sound {s : Bool} {f : LF} (h : MarginOK s f) {e : E} (he : pform e ≤ (rho : ℝ)) :
    if s then 0 < evalLF e f else evalLF e f < 0 := by
  obtain ⟨hs, hk⟩ := h
  have h1 := lin_sq_le_rho e he f.2
  have h3 : ((kappaQ f.2 * rho : ℚ) : ℝ) < ((f.1 ^ 2 : ℚ) : ℝ) := by exact_mod_cast hk
  have h4 : (linL e f.2) ^ 2 < (f.1 : ℝ) ^ 2 := by
    push_cast at h3 h1 ⊢
    linarith
  rw [evalLF_apply]
  cases s
  · simp only [Bool.false_eq_true, ite_false] at hs ⊢
    have hc : (f.1 : ℝ) < 0 := by exact_mod_cast hs
    have h5 : (linL e f.2) ^ 2 < (-(f.1 : ℝ)) ^ 2 := by rw [neg_sq]; exact h4
    have := abs_lt.1 (abs_lt_of_sq_lt_sq h5 (by linarith))
    linarith [this.2]
  · simp only [ite_true] at hs ⊢
    have hc : (0 : ℝ) < (f.1 : ℝ) := by exact_mod_cast hs
    have := abs_lt.1 (abs_lt_of_sq_lt_sq h4 hc.le)
    linarith [this.1]

/-- A lower bound `θ` for an affine form on the ellipsoid. -/
theorem margin_ge {θ : ℚ} {f : LF} (h : θ ≤ f.1 ∧ kappaQ f.2 * rho ≤ (f.1 - θ) ^ 2) {e : E}
    (he : pform e ≤ (rho : ℝ)) : (θ : ℝ) ≤ evalLF e f := by
  obtain ⟨hs, hk⟩ := h
  have h1 := lin_sq_le_rho e he f.2
  have h3 : ((kappaQ f.2 * rho : ℚ) : ℝ) ≤ (((f.1 - θ) ^ 2 : ℚ) : ℝ) := by exact_mod_cast hk
  have hc : (0 : ℝ) ≤ (f.1 : ℝ) - (θ : ℝ) := by
    have : (θ : ℝ) ≤ (f.1 : ℝ) := by exact_mod_cast hs
    linarith
  have h4 : (linL e f.2) ^ 2 ≤ ((f.1 : ℝ) - (θ : ℝ)) ^ 2 := by
    push_cast at h3 h1 ⊢
    linarith
  have := abs_le.1 (abs_le_of_sq_le_sq h4 hc)
  rw [evalLF_apply]
  linarith [this.1]

/-- The three coordinates of `t` keep the signs `σ` on the ellipsoid. -/
def checkStep (σ : Sig) (S : LV × LV) : Bool :=
  decide (MarginOK σ.1 S.2.1) && (decide (MarginOK σ.2.1 S.2.2.1) && decide (MarginOK σ.2.2 S.2.2.2))

theorem checkStep_sound {σ : Sig} {S : LV × LV} (h : checkStep σ S = true) {e : E}
    (he : pform e ≤ (rho : ℝ)) : SignOK σ (map3 (evalLF e) S.2) := by
  simp only [checkStep, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨h1, h2, h3⟩ := h
  have a1 := margin_sound h1 he
  have a2 := margin_sound h2 he
  have a3 := margin_sound h3 he
  refine ⟨?_, ?_, ?_⟩
  · simp only [map3]
    split_ifs at a1 ⊢ <;> exact a1.le
  · simp only [map3]
    split_ifs at a2 ⊢ <;> exact a2.le
  · simp only [map3]
    split_ifs at a3 ⊢ <;> exact a3.le

/-- The affine forms after each sweep of a word of sign patterns: the first entry is the state after
the first sweep. Only evaluated by the kernel. -/
def scanS : List Sig → LV × LV → List (LV × LV)
  | [], _ => []
  | σ :: w, S => stepS σ S :: scanS w (stepS σ S)

instance : DecidableEq LF := inferInstanceAs (DecidableEq (ℚ × (ℚ × ℚ × ℚ) × (ℚ × ℚ × ℚ)))

instance : DecidableEq LV := inferInstanceAs (DecidableEq (LF × LF × LF))

instance : DecidableEq (LV × LV) := inferInstanceAs (DecidableEq (LV × LV))

/-- `chain` lists the affine forms after each sweep of the word started at `S`, and along the word
the coordinates of `t` keep the prescribed signs on the ellipsoid. -/
def checkChain : List Sig → LV × LV → List (LV × LV) → Bool
  | [], _, [] => true
  | [], _, _ :: _ => false
  | _ :: _, _, [] => false
  | σ :: w, S, S' :: rest => checkStep σ S && (decide (stepS σ S = S') && checkChain w S' rest)

/-- **The sweeps follow the affine forms** on the ellipsoid, along a checked chain: after the
sweeps of the word, the state is given by the last entry of the chain. -/
theorem chain_sound (word : List Sig) : ∀ (S : LV × LV) (chain : List (LV × LV)),
    checkChain word S chain = true → ∀ e : E, pform e ≤ (rho : ℝ) →
      redStep^[word.length] (evalS e S) = evalS e (chain.getLastD S) := by
  induction word with
  | nil =>
    intro S chain h e _
    cases chain with
    | nil => rw [List.getLastD_nil, List.length_nil, Function.iterate_zero_apply]
    | cons S' rest => simp only [checkChain, Bool.false_eq_true] at h
  | cons σ w ih =>
    intro S chain h e he
    cases chain with
    | nil => simp only [checkChain, Bool.false_eq_true] at h
    | cons S' rest =>
      simp only [checkChain, Bool.and_eq_true, decide_eq_true_eq] at h
      obtain ⟨h1, h2, h3⟩ := h
      rw [List.getLastD_cons, List.length_cons, Function.iterate_succ_apply,
        redStep_evalS e σ S (checkStep_sound h1 he), h2, ih S' rest h3 e he]

end ThreeBlockADMM.Attract

end
