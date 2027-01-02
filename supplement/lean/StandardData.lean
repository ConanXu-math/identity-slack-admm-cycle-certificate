module
public import Witness

/-! 例 2.4 和附录 A.3 的参数。所有不等式均由有理数界推出。 -/
public section
namespace Slack42.Standard

theorem a_sq : aSq 1 (1/20) = 1920644/1447209 := by
  norm_num [aSq, e₁, e₂, d₂, u, v, cosine, sine]

theorem disc_eq : disc 1 (1/20) = 1442561/1443600 := by
  have ha : a 1 (1/20) ^ 2 = 1920644/1447209 := by
    rw [a, a_sq, Real.sq_sqrt (by norm_num)]
  unfold disc
  rw [div_pow, mul_pow]
  norm_num [h, j, sine, cosine, ha]

theorem bounds :
    115/100 < a 1 (1/20) ∧ a 1 (1/20) < 116/100 ∧
    97/100 < b 1 (1/20) ∧ b 1 (1/20) < 98/100 := by
  have ha : 115/100 < a 1 (1/20) ∧ a 1 (1/20) < 116/100 := by
    rw [a, a_sq]
    exact ⟨(Real.lt_sqrt (by norm_num)).mpr (by norm_num),
           (Real.sqrt_lt (by norm_num) (by norm_num)).mpr (by norm_num)⟩
  have hd : 999/1000 < Real.sqrt (disc 1 (1/20)) ∧ Real.sqrt (disc 1 (1/20)) < 1 := by
    rw [disc_eq]
    exact ⟨(Real.lt_sqrt (by norm_num)).mpr (by norm_num),
           (Real.sqrt_lt (by norm_num) (by norm_num)).mpr (by norm_num)⟩
  refine ⟨ha.1, ha.2, ?_, ?_⟩ <;> unfold b <;> linarith [ha.1, ha.2, hd.1, hd.2]

private theorem second_gram (x y : ℝ)
    (hx : 115/100 < x) (hx' : x < 116/100) (hy : 97/100 < y) (hy' : y < 98/100) :
    let l := x^2/80 + x*y/2 - 3/10
    let m := x^2/4 - x*y/40 - 1/3
    let n := x*y/2 - y^2/20 - 3/10
    0 < l ∧ 0 < l*n - m^2 := by
  intro l m n
  have hxy := mul_lt_mul_of_pos_right hx (show 0 < y by linarith)
  have hxy' := mul_lt_mul_of_pos_right hx' (show 0 < y by linarith)
  have hl : 27/100 < l := by unfold l; nlinarith
  have hn : 20/100 < n := by unfold n; nlinarith
  have hm : -(4/100) < m := by unfold m; nlinarith
  have hm' : m < 4/100 := by unfold m; nlinarith
  have hln := mul_lt_mul_of_pos_right hl (show 0 < n by linarith)
  have hm2 := mul_pos (sub_pos.mpr hm) (sub_pos.mpr hm')
  exact ⟨by linarith only [hl], by nlinarith only [hln, hn, hm2]⟩

theorem good_standard : Good 1 (1/20) := by
  have ha : a 1 (1/20) ^ 2 = 1920644/1447209 := by
    rw [a, a_sq, Real.sq_sqrt (by norm_num)]
  obtain ⟨ha₁, ha₂, hb₁, hb₂⟩ := bounds
  have hy := second_gram _ _ ha₁ ha₂ hb₁ hb₂
  refine ⟨by rw [a_sq]; norm_num, by rw [disc_eq]; norm_num, ?_, ?_, ?_⟩
  · norm_num [X₁, d₁, d₂, u, v, cosine, sine, ha]
  · norm_num [X₁, X₂, X₃, d₁, d₂, e₂, u, v, cosine, sine, ha]
  · have h1 : Y₁ 1 (1/20) = a 1 (1/20)^2/80 + a 1 (1/20)*b 1 (1/20)/2 - 3/10 := by
      norm_num [Y₁, h, j, cosine, sine]; ring
    have h2 : Y₂ 1 (1/20) = a 1 (1/20)^2/4 - a 1 (1/20)*b 1 (1/20)/40 - 1/3 := by
      norm_num [Y₂, h, j, cosine, sine]; ring
    have h3 : Y₃ 1 (1/20) = a 1 (1/20)*b 1 (1/20)/2 - b 1 (1/20)^2/20 - 3/10 := by
      norm_num [Y₃, h, j, cosine, sine]; ring
    rw [h1,h2,h3]
    exact hy

end Slack42.Standard
end
