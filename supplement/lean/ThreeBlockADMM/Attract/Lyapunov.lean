module

public import ThreeBlockADMM.Attract.Forms

/-!
# Quadratic forms of rational `6 × 6` matrices

A linear map of `ℝ⁶` with rational coefficients is given by its six rows (`Mat6`, `applyM`). For
such a map `N`, the form `e ↦ (N e)ᵀ P (N e)` is the quadratic form of the rational matrix
`gramP N = NᵀPN` (`pform_applyM`), which the kernel can compute.
-/

@[expose] public section

namespace ThreeBlockADMM.Attract

/-- A `6 × 6` rational matrix, by rows. -/
abbrev Mat6 : Type := Q6 × Q6 × Q6 × Q6 × Q6 × Q6

/-- The linear map of a matrix. -/
noncomputable def applyM (N : Mat6) (e : E) : E :=
  ((linL e N.1, linL e N.2.1, linL e N.2.2.1),
    (linL e N.2.2.2.1, linL e N.2.2.2.2.1, linL e N.2.2.2.2.2))

/-- The row vector `a N`. -/
def comp (a : Q6) (N : Mat6) : Q6 :=
  a.1.1 • N.1 + a.1.2.1 • N.2.1 + a.1.2.2 • N.2.2.1 + a.2.1 • N.2.2.2.1 + a.2.2.1 • N.2.2.2.2.1 +
    a.2.2.2 • N.2.2.2.2.2

theorem linL_comp (e : E) (a : Q6) (N : Mat6) : linL e (comp a N) = linL (applyM N e) a := by
  rw [linL_apply (applyM N e) a]
  simp only [comp, map_add, map_smul, Rat.smul_def, applyM, dot, toV]
  ring

/-- The product `M T`. -/
def mulM (M T : Mat6) : Mat6 :=
  (comp M.1 T, comp M.2.1 T, comp M.2.2.1 T, comp M.2.2.2.1 T, comp M.2.2.2.2.1 T,
    comp M.2.2.2.2.2 T)

theorem applyM_mulM (M T : Mat6) (w : E) : applyM (mulM M T) w = applyM M (applyM T w) := by
  simp only [applyM, mulM, linL_comp]

/-- The quadratic form `wᵀNw`, linear in `N`. -/
noncomputable def qformL (w : E) : Mat6 →ₗ[ℚ] ℝ where
  toFun N := w.1.1 * linL w N.1 + w.1.2.1 * linL w N.2.1 + w.1.2.2 * linL w N.2.2.1 +
    w.2.1 * linL w N.2.2.2.1 + w.2.2.1 * linL w N.2.2.2.2.1 + w.2.2.2 * linL w N.2.2.2.2.2
  map_add' N N' := by
    simp only [Prod.fst_add, Prod.snd_add, map_add]
    ring
  map_smul' q N := by
    simp only [Prod.smul_fst, Prod.smul_snd, map_smul, Rat.smul_def, RingHom.id_apply]
    ring

theorem qformL_apply (w : E) (N : Mat6) : qformL w N =
    w.1.1 * linL w N.1 + w.1.2.1 * linL w N.2.1 + w.1.2.2 * linL w N.2.2.1 +
      w.2.1 * linL w N.2.2.2.1 + w.2.2.1 * linL w N.2.2.2.2.1 + w.2.2.2 * linL w N.2.2.2.2.2 :=
  rfl

/-- The matrix `aᵀa`. -/
def outer (a : Q6) : Mat6 :=
  (a.1.1 • a, a.1.2.1 • a, a.1.2.2 • a, a.2.1 • a, a.2.2.1 • a, a.2.2.2 • a)

theorem qformL_outer (w : E) (a : Q6) : qformL w (outer a) = (linL w a) ^ 2 := by
  simp only [qformL_apply, outer, map_smul, Rat.smul_def]
  rw [linL_apply w a]
  simp only [dot, toV]
  ring

/-- The matrix `NᵀPN`. -/
def gramP (N : Mat6) : Mat6 :=
  outer (comp u1 N) + outer (comp u2 N) + (11 / 4 : ℚ) • outer (comp u3 N) +
    (25 / 22 : ℚ) • outer (comp u4 N) + (333 / 100 : ℚ) • outer (comp u5 N) +
    (49 / 37 : ℚ) • outer (comp u6 N)

theorem pform_applyM (N : Mat6) (w : E) : pform (applyM N w) = qformL w (gramP N) := by
  rw [pform_eq]
  simp only [gramP, map_add, map_smul, qformL_outer, linL_comp, Rat.smul_def]
  push_cast
  ring

/-- A change of coordinates in which the contraction of the return map is visible by diagonal
dominance. -/
def matT : Mat6 :=
  (((1, 0, 1 / 4), (0, 1 / 4, -1 / 4)), ((0, 1, 1 / 4), (1 / 4, 0, 0)), ((0, 0, 1), (-1 / 4, 0, 0)),
    ((0, 0, 0), (1, 1 / 4, -1 / 4)), ((0, 0, 0), (0, 1, 1 / 4)), ((0, 0, 0), (0, 0, 1)))

/-- The inverse of `matT`. -/
def matTinv : Mat6 :=
  (((1, 0, -1 / 4), (-1 / 16, -15 / 64, 75 / 256)), ((0, 1, -1 / 4), (-5 / 16, 5 / 64, -25 / 256)),
    ((0, 0, 1), (1 / 4, -1 / 16, 5 / 64)), ((0, 0, 0), (1, -1 / 4, 5 / 16)),
    ((0, 0, 0), (0, 1, -1 / 4)), ((0, 0, 0), (0, 0, 1)))

theorem applyM_matT_matTinv (e : E) : applyM matT (applyM matTinv e) = e := by
  obtain ⟨⟨e1, e2, e3⟩, e4, e5, e6⟩ := e
  simp only [applyM, linL_apply, dot, toV, matT, matTinv, Prod.mk.injEq]
  push_cast
  refine ⟨⟨?_, ?_, ?_⟩, ?_, ?_, ?_⟩ <;> ring

end ThreeBlockADMM.Attract

end
