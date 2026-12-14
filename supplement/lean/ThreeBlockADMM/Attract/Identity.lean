module

public import ThreeBlockADMM.Attract.Main

/-!
# The attracting cycle with three identity blocks

The linear change of variables `(x, y, z, λ) ↦ (A x, B y, z, λ)` maps the sweeps of the problem of
`ThreeBlockADMM.Defs` to the sweeps of the problem with three identity blocks
(`isStepI_iff`), and it is a homeomorphism of the states. So every theorem of
`ThreeBlockADMM.Attract.Main` holds for the problem with three identity blocks as well
(Xu and Wang, arXiv:2608.14396, Corollary 4.2).
-/

@[expose] public section

namespace ThreeBlockADMM.Attract

open Filter Topology

/-! ### The change of variables -/

theorem A_Ainv (u : V) : matA.mulVec (matAinv.mulVec u) = u := by
  obtain ⟨u1, u2, u3⟩ := u
  simp only [Mat.mulVec, matA, matAinv, Prod.mk.injEq]
  push_cast
  refine ⟨?_, ?_, ?_⟩ <;> ring

theorem Ainv_A (x : V) : matAinv.mulVec (matA.mulVec x) = x := by
  obtain ⟨x1, x2, x3⟩ := x
  simp only [Mat.mulVec, matA, matAinv, Prod.mk.injEq]
  push_cast
  refine ⟨?_, ?_, ?_⟩ <;> ring

theorem B_Binv (u : V) : matB.mulVec (matBinv.mulVec u) = u := by
  obtain ⟨u1, u2, u3⟩ := u
  simp only [Mat.mulVec, matB, matBinv, Prod.mk.injEq]
  push_cast
  refine ⟨?_, ?_, ?_⟩ <;> ring

theorem Binv_B (x : V) : matBinv.mulVec (matB.mulVec x) = x := by
  obtain ⟨x1, x2, x3⟩ := x
  simp only [Mat.mulVec, matB, matBinv, Prod.mk.injEq]
  push_cast
  refine ⟨?_, ?_, ?_⟩ <;> ring

/-- `(x, y, z, λ) ↦ (A x, B y, z, λ)`. -/
noncomputable def toI (w : State) : State :=
  (matA.mulVec w.1, matB.mulVec w.2.1, w.2.2.1, w.2.2.2)

/-- `(u, w, z, λ) ↦ (A⁻¹ u, B⁻¹ w, z, λ)`. -/
noncomputable def ofI (w : State) : State :=
  (matAinv.mulVec w.1, matBinv.mulVec w.2.1, w.2.2.1, w.2.2.2)

theorem toI_ofI (w : State) : toI (ofI w) = w := by
  simp only [toI, ofI, A_Ainv, B_Binv]

theorem ofI_toI (w : State) : ofI (toI w) = w := by
  simp only [toI, ofI, Ainv_A, Binv_B]

theorem toI_injective : Function.Injective toI := fun a b h => by
  rw [← ofI_toI a, ← ofI_toI b, h]

theorem ofI_injective : Function.Injective ofI := fun a b h => by
  rw [← toI_ofI a, ← toI_ofI b, h]

theorem continuous_toI : Continuous toI := by
  unfold toI Mat.mulVec
  fun_prop

theorem continuous_ofI : Continuous ofI := by
  unfold ofI Mat.mulVec
  fun_prop

theorem resI_eq (u w z : V) : resI u w z = res (matAinv.mulVec u) (matBinv.mulVec w) z := by
  simp only [resI, res, A_Ainv, B_Binv]

theorem LI_eq (u w z l : V) : LI u w z l = L (matAinv.mulVec u) (matBinv.mulVec w) z l := by
  simp only [LI, L, FI, GI, resI_eq]

/-- **The sweeps correspond.** -/
theorem isStepI_iff (v v' : State) : IsStepI v v' ↔ IsStep (ofI v) (ofI v') := by
  simp only [IsStepI, IsStep, LI_eq, resI_eq, ofI]
  constructor
  · rintro ⟨h1, h2, h3, h4⟩
    refine ⟨fun x => ?_, fun y => ?_, h3, h4⟩
    · have := h1 (matA.mulVec x)
      rwa [Ainv_A] at this
    · have := h2 (matB.mulVec y)
      rwa [Binv_B] at this
  · rintro ⟨h1, h2, h3, h4⟩
    exact ⟨fun u => h1 _, fun u => h2 _, h3, h4⟩

theorem isADMMSeqI_iff (p : ℕ → State) : IsADMMSeqI p ↔ IsADMMSeq fun k => ofI (p k) :=
  forall_congr' fun k => isStepI_iff (p k) (p (k + 1))

theorem isADMMSeqI_toI {p : ℕ → State} (hp : IsADMMSeq p) : IsADMMSeqI fun k => toI (p k) := by
  rw [isADMMSeqI_iff]
  simpa only [ofI_toI] using hp

/-! ### The theorems for three identity blocks -/

/-- The first objective block is strongly convex in `u`. -/
theorem QxI_pos (u : V) (hu : u ≠ 0) :
    0 < dot (matAinv.mulVec u) (matQx.mulVec (matAinv.mulVec u)) := by
  refine Qx_pos _ fun h => hu ?_
  rw [← A_Ainv u, h]
  simp [Mat.mulVec]

/-- The second objective block is strongly convex in `w`. -/
theorem QyI_pos (w : V) (hw : w ≠ 0) :
    0 < dot (matBinv.mulVec w) (matQy.mulVec (matBinv.mulVec w)) := by
  refine Qy_pos _ fun h => hw ?_
  rw [← B_Binv w, h]
  simp [Mat.mulVec]

/-- The problem with three identity blocks has a solution. -/
theorem exists_solutionI : ∃ u w z : V, Nonneg z ∧ resI u w z = 0 ∧
    ∀ u' w' z' : V, Nonneg z' → resI u' w' z' = 0 → FI u + GI w ≤ FI u' + GI w' := by
  obtain ⟨x, y, z, hz, hres, hopt⟩ := exists_solution
  refine ⟨matA.mulVec x, matB.mulVec y, z, hz, ?_, fun u' w' z' hz' hres' => ?_⟩
  · rw [resI_eq, Ainv_A, Binv_B, hres]
  · rw [resI_eq] at hres'
    simpa only [FI, GI, Ainv_A, Binv_B] using hopt _ _ z' hz' hres'

/-- Every state has a next state. -/
theorem exists_isStepI (w : State) : ∃ w', IsStepI w w' :=
  ⟨toI (stepR (ofI w)), by rw [isStepI_iff, ofI_toI]; exact isStep_stepR _⟩

/-- A sweep is uniquely determined by the current state. -/
theorem isStepI_unique {w w₁ w₂ : State} (h₁ : IsStepI w w₁) (h₂ : IsStepI w w₂) : w₁ = w₂ := by
  rw [isStepI_iff] at h₁ h₂
  exact ofI_injective (isStep_unique h₁ h₂)

/-- A sequence of minimal period `23` for the problem with three identity blocks. -/
theorem exists_periodic_isADMMSeqI :
    ∃ w : ℕ → State, IsADMMSeqI w ∧ Nonneg (w 0).2.2.1 ∧ (∀ k, w (k + 23) = w k) ∧
      (∀ i < 23, ∀ j < 23, w i = w j → i = j) ∧ ∀ k, ¬ IsStepI (w k) (w k) := by
  obtain ⟨w, hw, hz, hper, hinj, hfix⟩ := exists_periodic_isADMMSeq
  refine ⟨fun k => toI (w k), isADMMSeqI_toI hw, hz, fun k => by simp only [hper], ?_, ?_⟩
  · intro i hi j hj h
    exact hinj i hi j hj (toI_injective h)
  · intro k h
    rw [isStepI_iff, ofI_toI] at h
    exact hfix k h

/-- **With three identity blocks, direct three-block ADMM fails to converge from an open set of
starting points.** -/
theorem exists_open_not_tendstoI :
    ∃ U : Set State, IsOpen U ∧ (∃ w ∈ U, 0 < w.2.2.1.1 ∧ 0 < w.2.2.1.2.1 ∧ 0 < w.2.2.1.2.2) ∧
      ∀ w : ℕ → State, IsADMMSeqI w → w 0 ∈ U → ¬ ∃ l : State, Tendsto w atTop (𝓝 l) := by
  obtain ⟨U, hU, ⟨w0, hw0, hz⟩, hnot⟩ := exists_open_not_tendsto
  refine ⟨ofI ⁻¹' U, hU.preimage continuous_ofI, ⟨toI w0, ?_, hz⟩, ?_⟩
  · show ofI (toI w0) ∈ U
    rwa [ofI_toI]
  · rintro w hw h0 ⟨l, hl⟩
    exact hnot _ ((isADMMSeqI_iff w).1 hw) h0 ⟨ofI l, (continuous_ofI.tendsto l).comp hl⟩

/-- **Xu and Wang (2026), Corollary 4.2: a locally attracting cycle of period `23` with three
identity blocks.** -/
theorem exists_attracting_cycleI :
    ∃ (U : Set State) (p : ℕ → State), IsOpen U ∧
      (∃ w ∈ U, 0 < w.2.2.1.1 ∧ 0 < w.2.2.1.2.1 ∧ 0 < w.2.2.1.2.2) ∧
      IsADMMSeqI p ∧ (∀ k, p (k + 23) = p k) ∧ (∀ i < 23, ∀ j < 23, p i = p j → i = j) ∧
      ∀ w : ℕ → State, IsADMMSeqI w → w 0 ∈ U →
        ∀ j : ℕ, Tendsto (fun n : ℕ => w (23 * n + j + 2)) atTop (𝓝 (p (j + 1))) := by
  obtain ⟨U, p, hU, ⟨w0, hw0, hz⟩, hp, hper, hinj, hconv⟩ := exists_attracting_cycle
  refine ⟨ofI ⁻¹' U, fun k => toI (p k), hU.preimage continuous_ofI, ⟨toI w0, ?_, hz⟩,
    isADMMSeqI_toI hp, fun k => by simp only [hper], ?_, ?_⟩
  · show ofI (toI w0) ∈ U
    rwa [ofI_toI]
  · intro i hi j hj h
    exact hinj i hi j hj (toI_injective h)
  · intro w hw h0 j
    have h := (continuous_toI.tendsto _).comp (hconv _ ((isADMMSeqI_iff w).1 hw) h0 j)
    simpa only [Function.comp_def, toI_ofI] using h

end ThreeBlockADMM.Attract

end
