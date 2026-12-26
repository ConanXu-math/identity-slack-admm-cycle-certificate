module
public import Witness

/-! 第 2.4 节的旋转。用整数递推证明不同时间的第一相位坐标互不相同。 -/
@[expose] public section
noncomputable section
namespace Slack42.Standard

theorem cosine_eq : cosine (1/20) = 399/401 := by
  norm_num [cosine, sine]

theorem sine_eq : sine (1/20) = 40/401 := by
  norm_num [sine]

/-- 从 (1,0) 出发，按论文的顺时针方向旋转。 -/
def point (n : ℕ) : ℝ × ℝ :=
  (spin (399/401) (-(40/401)))^[n] (1,0)

theorem point_succ (n : ℕ) :
    point (n+1) = spin (399/401) (-(40/401)) (point n) :=
  Function.iterate_succ_apply' _ n _

private theorem recurrence (n : ℕ) :
    401 * (point (n+2)).1 = 798 * (point (n+1)).1 - 401 * (point n).1 := by
  rw [point_succ (n+1), point_succ n]
  simp only [spin]
  ring

/-- 清除分母后的迹满足 A(n+2) = 798 A(n+1) - 401² A(n)。
    恒等式 100 × 798 = 199 × 401 + 1 保证分子始终不能被 401 整除。 -/
theorem scaled_trace (n : ℕ) :
    ∃ a : ℤ, ¬ (401 : ℤ) ∣ a ∧ 401^n * (2 * (point n).1) = (a : ℝ) := by
  induction n using Nat.twoStepInduction with
  | zero => exact ⟨2, by decide, by norm_num [point]⟩
  | one => exact ⟨798, by decide, by norm_num [point, spin]⟩
  | more n hn hn1 =>
    obtain ⟨a, _, ha⟩ := hn
    obtain ⟨b, hb, eb⟩ := hn1
    refine ⟨798*b - 401^2*a, ?_, ?_⟩
    · rintro ⟨k,hk⟩
      apply hb
      refine ⟨100*k + 401*100*a - 199*b, ?_⟩
      linear_combination 100 * hk
    · push_cast
      rw [← ha, ← eb, pow_succ _ (n+1), pow_succ _ n]
      linear_combination 2 * 401^n * 401 * recurrence n

private theorem distinct {m n : ℕ} (hmn : m < n) :
    (point m).1 ≠ (point n).1 := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le (Nat.succ_le_of_lt hmn)
  intro h
  obtain ⟨a, _, ha⟩ := scaled_trace m
  obtain ⟨b, hb, eb⟩ := scaled_trace (m+1+k)
  apply hb
  refine ⟨a * 401^k, ?_⟩
  apply Int.cast_injective (α := ℝ)
  push_cast
  rw [← eb, ← ha, ← h, pow_add _ (m+1), pow_succ]
  ring

theorem first_injective : Function.Injective (fun n => (point n).1) := by
  intro m n h
  rcases lt_trichotomy m n with hlt | heq | hgt
  · exact (distinct hlt h).elim
  · exact heq
  · exact (distinct hgt h.symm).elim

end Slack42.Standard
end
end
