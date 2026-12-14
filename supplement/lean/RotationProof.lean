module
public import RotationSpec
@[expose] public section
open Filter Topology
namespace Slack42

theorem rotating : RotationClaim := by
  intro c s hcs hc p h0 hstep
  have hstep_unit : ∀ t : ℝ × ℝ, UnitCircle t → UnitCircle (spin c s t) := by
    intro t ht
    unfold UnitCircle at ht ⊢
    unfold spin
    calc
      (c * t.1 - s * t.2) ^ 2 + (s * t.1 + c * t.2) ^ 2
          = (c ^ 2 + s ^ 2) * (t.1 ^ 2 + t.2 ^ 2) := by ring
      _ = 1 := by rw [ht, hcs]; norm_num
  have hunit : ∀ n, UnitCircle (p n) := by
    intro n
    induction n with
    | zero => exact h0
    | succ n ih =>
        show UnitCircle (p (n + 1))
        rw [hstep n]
        exact hstep_unit (p n) ih
  refine ⟨hunit, ?_⟩
  rintro ⟨l, hl⟩
  have h1 : Tendsto (fun n => (p n).1) atTop (𝓝 l.1) :=
    ((continuous_fst (X := ℝ) (Y := ℝ)).tendsto l).comp hl
  have h2 : Tendsto (fun n => (p n).2) atTop (𝓝 l.2) :=
    ((continuous_snd (X := ℝ) (Y := ℝ)).tendsto l).comp hl
  have h1' : Tendsto (fun n => (p (n + 1)).1) atTop (𝓝 l.1) :=
    h1.comp (tendsto_add_atTop_nat 1)
  have h2' : Tendsto (fun n => (p (n + 1)).2) atTop (𝓝 l.2) :=
    h2.comp (tendsto_add_atTop_nat 1)
  have hdist : ∀ t : ℝ × ℝ, UnitCircle t →
      ((c * t.1 - s * t.2) - t.1) ^ 2 + ((s * t.1 + c * t.2) - t.2) ^ 2
        = 2 * (1 - c) := by
    intro t ht
    unfold UnitCircle at ht
    calc
      ((c * t.1 - s * t.2) - t.1) ^ 2 + ((s * t.1 + c * t.2) - t.2) ^ 2
          = ((c - 1) ^ 2 + s ^ 2) * (t.1 ^ 2 + t.2 ^ 2) := by ring
      _ = ((c - 1) ^ 2 + s ^ 2) := by rw [ht, mul_one]
      _ = 2 * (1 - c) := by nlinarith [hcs]
  have hconst : ∀ n,
      ((p (n + 1)).1 - (p n).1) ^ 2 + ((p (n + 1)).2 - (p n).2) ^ 2
        = 2 * (1 - c) := by
    intro n
    rw [hstep n]
    simpa [spin] using hdist (p n) (hunit n)
  have hu : Tendsto (fun n => (p (n + 1)).1 - (p n).1) atTop (𝓝 0) := by
    have := h1'.sub h1
    simpa using this
  have hv : Tendsto (fun n => (p (n + 1)).2 - (p n).2) atTop (𝓝 0) := by
    have := h2'.sub h2
    simpa using this
  have hsq : Tendsto
      (fun n => ((p (n + 1)).1 - (p n).1) ^ 2 + ((p (n + 1)).2 - (p n).2) ^ 2)
      atTop (𝓝 0) := by
    have := (hu.pow 2).add (hv.pow 2)
    simpa using this
  have hfun :
      (fun n => ((p (n + 1)).1 - (p n).1) ^ 2 + ((p (n + 1)).2 - (p n).2) ^ 2)
        = fun _ => 2 * (1 - c) := by
    funext n
    exact hconst n
  rw [hfun] at hsq
  have hzero : 2 * (1 - c) = 0 :=
    tendsto_nhds_unique tendsto_const_nhds hsq
  nlinarith [hzero, hc]

theorem gram_positive : GramClaim := by
  intro a b c x y ha hdet hne
  have hkey : a * (a * x ^ 2 + 2 * b * x * y + c * y ^ 2)
      = (a * x + b * y) ^ 2 + (a * c - b ^ 2) * y ^ 2 := by ring
  have hpos : 0 < (a * x + b * y) ^ 2 + (a * c - b ^ 2) * y ^ 2 := by
    rcases eq_or_ne y 0 with hy | hy
    · subst hy
      have hx : x ≠ 0 := by
        rcases hne with hx | hx
        · exact hx
        · exact absurd rfl hx
      simpa using sq_pos_of_ne_zero (mul_ne_zero (ne_of_gt ha) hx)
    · have hy2 : 0 < y ^ 2 := sq_pos_of_ne_zero hy
      have h1 : 0 < (a * c - b ^ 2) * y ^ 2 := mul_pos hdet hy2
      nlinarith [sq_nonneg (a * x + b * y), h1]
  have hA : 0 < a * (a * x ^ 2 + 2 * b * x * y + c * y ^ 2) := by
    rw [hkey]
    exact hpos
  exact pos_of_mul_pos_right hA (le_of_lt ha)

end Slack42
end
