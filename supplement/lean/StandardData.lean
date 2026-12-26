module
public import Witness

/-! 第 2.4 节和附录 A.3 的参数。所有不等式均由有理数界推出。 -/
public section
namespace Slack42.Standard

theorem a_sq : aSq 1 (1/20) = 8974552/160801 := by
  norm_num [aSq, e₁, e₂, d₂, u, v, cosine, sine]

theorem disc_eq : disc 1 (1/20) = 4490219/80200 := by
  have ha : a 1 (1/20) ^ 2 = 8974552/160801 := by
    rw [a, a_sq, Real.sq_sqrt (by norm_num)]
  unfold disc
  rw [div_pow, mul_pow]
  norm_num [h, j, sine, cosine, ha]

theorem bounds :
    74/10 < a 1 (1/20) ∧ a 1 (1/20) < 75/10 ∧
    72/10 < b 1 (1/20) ∧ b 1 (1/20) < 74/10 := by
  have bound (x : ℝ) (hl : (74/10:ℝ)^2 < x) (hu : x < (75/10:ℝ)^2) :
      74/10 < Real.sqrt x ∧ Real.sqrt x < 75/10 := by
    constructor
    · exact (Real.lt_sqrt (by norm_num)).mpr hl
    · exact (Real.sqrt_lt (by linarith) (by norm_num)).mpr hu
  have ha : 74/10 < a 1 (1/20) ∧ a 1 (1/20) < 75/10 := by
    rw [a, a_sq]
    exact bound _ (by norm_num) (by norm_num)
  have hd : 74/10 < Real.sqrt (disc 1 (1/20)) ∧ Real.sqrt (disc 1 (1/20)) < 75/10 := by
    rw [disc_eq]
    exact bound _ (by norm_num) (by norm_num)
  refine ⟨ha.1, ha.2, ?_, ?_⟩ <;> unfold b <;> linarith [ha.1, ha.2, hd.1, hd.2]

private theorem second_gram (x y : ℝ)
    (hx : 74/10 < x) (hx' : x < 75/10) (hy : 72/10 < y) (hy' : y < 74/10) :
    let l := x^2/80 + x*y/2 - 329/20
    let m := x^2/4 - x*y/40 - 7
    let n := x*y/2 - y^2/20 - 329/20
    0 < l ∧ 0 < l*n - m^2 := by
  intro l m n
  have hxy := mul_lt_mul_of_pos_right hx (show 0 < y by linarith)
  have hxy' := mul_lt_mul_of_pos_right hx' (show 0 < y by linarith)
  have hl : 10 < l := by unfold l; nlinarith
  have hn : 7 < n := by unfold n; nlinarith
  have hm : 5 < m := by unfold m; nlinarith
  have hm' : m < 6 := by unfold m; nlinarith
  exact ⟨by linarith only [hl], by nlinarith only [hl, hn, hm, hm']⟩

theorem good_standard : Good 1 (1/20) := by
  have ha : a 1 (1/20) ^ 2 = 8974552/160801 := by
    rw [a, a_sq, Real.sq_sqrt (by norm_num)]
  obtain ⟨ha₁, ha₂, hb₁, hb₂⟩ := bounds
  have hy := second_gram _ _ ha₁ ha₂ hb₁ hb₂
  refine ⟨by rw [a_sq]; norm_num, by rw [disc_eq]; norm_num, ?_, ?_, ?_⟩
  · norm_num [X₁, d₁, d₂, u, v, cosine, sine, ha]
  · norm_num [X₁, X₂, X₃, d₁, d₂, e₂, u, v, cosine, sine, ha]
  · have h1 : Y₁ 1 (1/20) = a 1 (1/20)^2/80 + a 1 (1/20)*b 1 (1/20)/2 - 329/20 := by
      norm_num [Y₁, h, j, cosine, sine]; ring
    have h2 : Y₂ 1 (1/20) = a 1 (1/20)^2/4 - a 1 (1/20)*b 1 (1/20)/40 - 7 := by
      norm_num [Y₂, h, j, cosine, sine]; ring
    have h3 : Y₃ 1 (1/20) = a 1 (1/20)*b 1 (1/20)/2 - b 1 (1/20)^2/20 - 329/20 := by
      norm_num [Y₃, h, j, cosine, sine]; ring
    rw [h1,h2,h3]
    exact hy

end Slack42.Standard
end
