module

public import ThreeBlockADMM.Attract.Contract

/-!
# One period of the cycle, for every starting point in the ellipsoid

`block` and `blocks` combine the checks of `ThreeBlockADMM.Attract.Forms` and
`ThreeBlockADMM.Attract.Contract`: if the kernel has checked the sign margins along a word, that
the word returns to the reduced state `s0`, and the contraction, then every reduced state
`s0 + e` with `eᵀPe ≤ ρ` returns after each period to `s0 + Mⁿe`, still in the ellipsoid.

The reduced state of a state `(x, y, z, λ)` is `(y, z + λ)` (`red`); after the first sweep an
ADMM sequence is determined by its reduced states (`red_seq`).
-/

@[expose] public section

namespace ThreeBlockADMM.Attract

/-! ### Reduced states -/

/-- The reduced state `(y, z + λ)`. -/
noncomputable def red (w : State) : V × V := (w.2.1, w.2.2.1 + w.2.2.2)

theorem pos_add_neg (t : V) : pos t + neg t = t := by
  have h : ∀ a : ℝ, max a 0 + min a 0 = a := fun a => by rw [max_add_min, add_zero]
  simp [pos, neg, h]

theorem red_stepR (w : State) : red (stepR w) =
    ((coreG (1 : ℝ) w.2.1 w.2.2.1 w.2.2.2).2.1, (coreG (1 : ℝ) w.2.1 w.2.2.1 w.2.2.2).2.2) := by
  rw [stepR_eq]
  simp only [red, pos_add_neg]

/-- After a sweep, `z` is the positive part of `t = z + λ`. -/
theorem z_stepR (w : State) : (stepR w).2.2.1 = pos (red (stepR w)).2 := by
  rw [red_stepR, stepR_eq]

/-- After the first sweep, a sweep acts on reduced states by `redStep`. -/
theorem red_stepR_stepR (w : State) : red (stepR (stepR w)) = redStep (red (stepR w)) := by
  rw [red_stepR (stepR w), red_stepR w, stepR_eq w]
  rfl

theorem red_seq {w : ℕ → State} (hw : ∀ k, w (k + 1) = stepR (w k)) (k : ℕ) :
    red (w (k + 1)) = redStep^[k] (red (w 1)) := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [Function.iterate_succ_apply', ← ih, hw (k + 1), hw k, red_stepR_stepR]

theorem red_seq_add {w : ℕ → State} (hw : ∀ k, w (k + 1) = stepR (w k)) (k m : ℕ) :
    red (w (k + m + 1)) = redStep^[m] (red (w (k + 1))) := by
  rw [red_seq hw (k + m), red_seq hw k, Nat.add_comm k m, Function.iterate_add_apply]

/-- A sweep does not depend on `x`, and after a sweep the state is determined by its reduced
state: two sweeps are one sweep followed by `sweepRed`. -/
noncomputable def sweepRed (s : V × V) : State := stepR (0, s.1, pos s.2, neg s.2)

theorem stepR_stepR (w : State) : stepR (stepR w) = sweepRed (red (stepR w)) := by
  rw [red_stepR, stepR_eq w]
  rfl

/-- A rational reduced state, as a real one. -/
noncomputable def toE (s : Q6) : V × V := (toV s.1, toV s.2)

/-- The reduced state of a rational state. -/
def redQ (w : StateQ) : Q6 := (w.2.1, w.2.2.1 + w.2.2.2)

theorem red_castSt (w : StateQ) : red (castSt w) = toE (redQ w) := by
  simp [red, castSt, toE, redQ, toV]

/-- `pform` over the rationals. -/
def pformQ (e : Q6) : ℚ :=
  e.1.1 ^ 2 + e.1.2.1 ^ 2 + 3 * e.1.2.2 ^ 2 + 3 / 2 * e.2.1 ^ 2 + 8 * e.2.2.1 ^ 2 +
    7 * e.2.2.2 ^ 2 - e.1.1 * e.2.2.1 + e.1.1 * e.2.2.2 + e.1.2.1 * e.1.2.2 -
    2 * e.1.2.1 * e.2.2.1 + 2 * e.1.2.1 * e.2.2.2 + 2 * e.1.2.2 * e.2.1 - 7 * e.1.2.2 * e.2.2.1 +
    7 * e.1.2.2 * e.2.2.2 - 3 * e.2.1 * e.2.2.1 + 3 * e.2.1 * e.2.2.2 - 13 * e.2.2.1 * e.2.2.2

theorem pform_toE (q : Q6) : pform (toE q) = (pformQ q : ℝ) := by
  simp only [pform, pformQ, toE, toV]
  push_cast
  ring

theorem toE_sub (a b : Q6) : toE (a - b) = toE a - toE b := by
  simp [toE, toV]

/-! ### Affine forms around a reduced state -/

/-- The reduced state `s + e`, as affine forms in `e`. -/
def idS (s : Q6) : LV × LV :=
  (((s.1.1, ((1, 0, 0), (0, 0, 0))), (s.1.2.1, ((0, 1, 0), (0, 0, 0))),
      (s.1.2.2, ((0, 0, 1), (0, 0, 0)))),
    ((s.2.1, ((0, 0, 0), (1, 0, 0))), (s.2.2.1, ((0, 0, 0), (0, 1, 0))),
      (s.2.2.2, ((0, 0, 0), (0, 0, 1)))))

/-- The constants of six affine forms. -/
def constQ (S : LV × LV) : Q6 :=
  ((S.1.1.1, S.1.2.1.1, S.1.2.2.1), (S.2.1.1, S.2.2.1.1, S.2.2.2.1))

/-- The linear parts of six affine forms, as a matrix. -/
def linM (S : LV × LV) : Mat6 := (S.1.1.2, S.1.2.1.2, S.1.2.2.2, S.2.1.2, S.2.2.1.2, S.2.2.2.2)

theorem evalS_eq (e : E) (S : LV × LV) : evalS e S = toE (constQ S) + applyM (linM S) e := by
  simp only [evalS, map3, evalLF_apply, toE, constQ, linM, applyM, toV, Prod.mk_add_mk]

theorem evalS_idS (e : E) (s : Q6) : evalS e (idS s) = toE s + e := by
  obtain ⟨⟨e1, e2, e3⟩, e4, e5, e6⟩ := e
  simp [evalS, map3, evalLF_apply, linL_apply, dot, toV, idS, toE]

/-! ### Periods -/

/-- **One period.** If the sign margins hold along `word`, with the affine forms listed in
`chain`, and the last ones have the constants `s0`, the reduced state `s0 + e` is mapped to
`s0 + M e` by the sweeps of the word. -/
theorem block {s0 : Q6} {word : List Sig} {chain : List (LV × LV)}
    (h1 : checkChain word (idS s0) chain = true)
    (h2 : constQ (chain.getLastD (idS s0)) = s0) {e : E} (he : pform e ≤ (rho : ℝ)) :
    redStep^[word.length] (toE s0 + e) = toE s0 + applyM (linM (chain.getLastD (idS s0))) e := by
  rw [← evalS_idS, chain_sound word _ chain h1 e he, evalS_eq, h2]

/-- **Every period**, with the contraction: the ellipsoid is invariant. -/
theorem blocks {s0 : Q6} {word : List Sig} {chain : List (LV × LV)}
    (h1 : checkChain word (idS s0) chain = true)
    (h2 : constQ (chain.getLastD (idS s0)) = s0)
    (h3 : contractOK (linM (chain.getLastD (idS s0))) = true)
    {e : E} (he : pform e ≤ (rho : ℝ)) (n : ℕ) :
    redStep^[word.length * n] (toE s0 + e) =
        toE s0 + (applyM (linM (chain.getLastD (idS s0))))^[n] e ∧
      pform ((applyM (linM (chain.getLastD (idS s0))))^[n] e) ≤ (9 / 10 : ℝ) ^ n * pform e := by
  induction n with
  | zero => simp
  | succ n ih =>
    obtain ⟨ih1, ih2⟩ := ih
    have hp := pform_nonneg e
    have hle : pform ((applyM (linM (chain.getLastD (idS s0))))^[n] e) ≤ (rho : ℝ) := by
      have : (9 / 10 : ℝ) ^ n ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
      nlinarith
    constructor
    · rw [Nat.mul_succ, Nat.add_comm, Function.iterate_add_apply, ih1, block h1 h2 hle,
        Function.iterate_succ_apply']
    · rw [Function.iterate_succ_apply', pow_succ]
      have := contract_sound _ h3 ((applyM (linM (chain.getLastD (idS s0))))^[n] e)
      nlinarith

/-! ### Continuity -/

theorem continuous_pform : Continuous pform := by
  unfold pform
  fun_prop

theorem continuous_red_stepR : Continuous fun w : State => red (stepR w) := by
  simp only [red_stepR, coreG, xG, yG, tG, mulVecG_real, constV_real]
  unfold Mat.mulVec
  fun_prop

theorem continuous_stepR : Continuous stepR := by
  have h : stepR = fun w : State => ((coreG (1 : ℝ) w.2.1 w.2.2.1 w.2.2.2).1,
      (coreG (1 : ℝ) w.2.1 w.2.2.1 w.2.2.2).2.1, pos (coreG (1 : ℝ) w.2.1 w.2.2.1 w.2.2.2).2.2,
      neg (coreG (1 : ℝ) w.2.1 w.2.2.1 w.2.2.2).2.2) := funext stepR_eq
  rw [h]
  simp only [coreG, xG, yG, tG, mulVecG_real, constV_real]
  unfold Mat.mulVec pos neg
  fun_prop

theorem continuous_sweepRed : Continuous sweepRed := by
  unfold sweepRed pos neg
  exact continuous_stepR.comp (by fun_prop)

/-! ### Convergence to the centre of the ellipsoid -/

open Filter Topology in
theorem tendsto_linL_zero {x : ℕ → E} (h : Tendsto (fun n => pform (x n)) atTop (𝓝 0)) (a : Q6) :
    Tendsto (fun n => linL (x n) a) atTop (𝓝 0) := by
  have h2 : Tendsto (fun n => (linL (x n) a) ^ 2) atTop (𝓝 0) := by
    refine squeeze_zero (fun n => sq_nonneg _) (fun n => lin_sq_le (x n) a) ?_
    simpa using h.const_mul (kappaQ a : ℝ)
  have h3 := (Real.continuous_sqrt.tendsto 0).comp h2
  simp only [Function.comp_def, Real.sqrt_sq_eq_abs, Real.sqrt_zero] at h3
  exact (tendsto_zero_iff_abs_tendsto_zero _).2 h3

open Filter Topology in
/-- A sequence whose `P`-norm tends to `0` tends to `0`. -/
theorem tendsto_zero_of_pform {x : ℕ → E} (h : Tendsto (fun n => pform (x n)) atTop (𝓝 0)) :
    Tendsto x atTop (𝓝 0) := by
  have c1 := tendsto_linL_zero h ((1, 0, 0), (0, 0, 0))
  have c2 := tendsto_linL_zero h ((0, 1, 0), (0, 0, 0))
  have c3 := tendsto_linL_zero h ((0, 0, 1), (0, 0, 0))
  have c4 := tendsto_linL_zero h ((0, 0, 0), (1, 0, 0))
  have c5 := tendsto_linL_zero h ((0, 0, 0), (0, 1, 0))
  have c6 := tendsto_linL_zero h ((0, 0, 0), (0, 0, 1))
  simp only [linL_apply, dot, toV, Rat.cast_one, Rat.cast_zero, one_mul, zero_mul, add_zero,
    zero_add] at c1 c2 c3 c4 c5 c6
  exact (c1.prodMk_nhds (c2.prodMk_nhds c3)).prodMk_nhds (c4.prodMk_nhds (c5.prodMk_nhds c6))

end ThreeBlockADMM.Attract

end
