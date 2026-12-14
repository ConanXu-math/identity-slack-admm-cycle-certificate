module

public import Mathlib

/-!
# A shared periodic-sequence lemma

`eq_zero_one_of_eq_succ` is the common step in the proofs that consecutive states of the two
periodic ADMM sequences differ; it is kept here so both `Main` modules can share it.
-/

@[expose] public section

namespace ThreeBlockADMM

/-- If `f (k + 1)` is obtained from `f k` by a fixed map, and `f` returns to `f 0` and `f 1` after
each period `p`, then an equality of one consecutive pair forces `f 0 = f 1`. -/
lemma eq_zero_one_of_eq_succ {X : Type*} {f : ℕ → X} {s : X → X} {p k : ℕ}
    (hp : 0 < p) (hstep : ∀ j, f (j + 1) = s (f j))
    (hzero : ∀ n, f (p * n) = f 0) (hone : ∀ n, f (p * n + 1) = f 1)
    (hk : f k = f (k + 1)) : f 0 = f 1 := by
  have hc : ∀ j, f (k + j) = f k := by
    intro j
    induction j with
    | zero => rfl
    | succ j ih => rw [Nat.add_succ, hstep (k + j), ih, ← hstep k, hk]
  have hle : k ≤ p * k := Nat.le_mul_of_pos_left k hp
  have h0 : f 0 = f k := by
    have := hc (p * k - k)
    rwa [Nat.add_sub_of_le hle, hzero k] at this
  have hpk : f (p * k) = f k := by rw [hzero k, h0]
  have h1 : f 1 = f k := by
    rw [← hone k, hstep (p * k), hpk, ← hstep k, hk]
  exact h0.trans h1.symm

end ThreeBlockADMM

end
