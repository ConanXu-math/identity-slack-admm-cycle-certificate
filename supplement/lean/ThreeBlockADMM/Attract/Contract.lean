module

public import ThreeBlockADMM.Attract.Dominance

/-!
# The contraction check

For a rational matrix `M`, `contractOK M` asks the kernel to check that the matrix
`(9/10) TᵀPT - (MT)ᵀP(MT)` is diagonally dominant. Then `(M e)ᵀP(M e) ≤ (9/10) eᵀPe` for every `e`
(`contract_sound`).
-/

@[expose] public section

namespace ThreeBlockADMM.Attract

/-- `(9/10) TᵀPT - (MT)ᵀP(MT)` is diagonally dominant. -/
def contractOK (M : Mat6) : Bool :=
  decide (DomOK ((9 / 10 : ℚ) • gramP matT - gramP (mulM M matT)))

/-- **The contraction**: `(M e)ᵀP(M e) ≤ (9/10) eᵀPe`. -/
theorem contract_sound (M : Mat6) (h : contractOK M = true) (e : E) :
    pform (applyM M e) ≤ 9 / 10 * pform e := by
  have hd := of_decide_eq_true h
  have key := qform_nonneg_of_domOK _ hd (applyM matTinv e)
  rw [map_sub, map_smul, ← pform_applyM, ← pform_applyM, applyM_mulM, applyM_matT_matTinv,
    Rat.smul_def] at key
  push_cast at key
  linarith

end ThreeBlockADMM.Attract

end
