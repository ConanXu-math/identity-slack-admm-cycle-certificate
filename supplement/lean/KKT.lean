module
public import Model

@[expose] public section
noncomputable section
namespace Slack42

/-- KKT 条件采用增广拉格朗日函数中的负乘子符号。 -/
def IsKKT (Q R : Form) (w : State) : Prop :=
  Feasible w ∧ Match Q w.1 (w.2.2.2 - dual) ∧
    Match R w.2.1 (w.2.2.2 - dual) ∧
    ∀ u, nn u → dot w.2.2.2 (u - w.2.2.1) ≤ 0

theorem form_zero {Q : Form} (h : SPD Q) (u : V) : Q 0 u = 0 := by
  rw [h.symm]
  simpa [combo] using h.lin u 0 0 0 0

theorem unique_kkt {Q R : Form} (hQ : SPD Q) (hR : SPD R) (w : State) :
    IsKKT Q R w ↔ w = (0,0,rhs,dual) := by
  constructor
  · rcases w with ⟨x,y,z,l⟩
    rintro ⟨⟨hf,hz⟩,hx,hy,hn⟩
    change x + y + z = rhs at hf
    change nn z at hz
    change Match Q x (l - dual) at hx
    change Match R y (l - dual) at hy
    have hl : dot l (rhs - z) ≤ 0 := hn rhs (by norm_num [nn,rhs])
    have hd : 0 ≤ dot dual (rhs - z) := by
      simp [dot, dual, rhs]
      linarith [hz.2.1,hz.2.2]
    have hsum : Q x x + R y y ≤ 0 := by
      have hr : rhs - z = x + y := by rw [← hf, add_sub_cancel_right]
      rw [hr] at hl hd
      rw [hx,hy]
      simp only [dot, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub] at hl hd ⊢
      linarith
    have hy0 : 0 ≤ R y y := by
      by_cases e : y = 0
      · rw [e,form_zero hR]
      exact (hR.pos _ e).le
    have ex : x = 0 := by
      by_contra e
      linarith [hQ.pos _ e]
    subst x
    rw [form_zero hQ, zero_add] at hsum
    have ey : y = 0 := by
      by_contra e
      exact (hR.pos _ e).not_ge hsum
    have el : l = dual := by
      have hzero := hx (l - dual)
      rw [form_zero hQ] at hzero
      apply sub_eq_zero.mp
      by_contra e
      exact (dot_pos _ e).ne hzero
    simp only [ey,zero_add] at hf
    rw [ey,hf,el]
  · rintro rfl
    refine ⟨by norm_num [Feasible,nn,rhs], ?_, ?_, ?_⟩
    · intro u
      simp [form_zero hQ,dot]
    · intro u
      simp [form_zero hR,dot]
    · intro u hu
      simp [dot,rhs,dual]
      linarith [hu.2.1,hu.2.2]

end Slack42
end
end
