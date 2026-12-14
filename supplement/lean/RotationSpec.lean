module
public import Mathlib
@[expose] public section
noncomputable section
open Filter Topology
namespace Slack42

def spin (c s : ℝ) (p : ℝ × ℝ) : ℝ × ℝ :=
  (c*p.1 - s*p.2, s*p.1 + c*p.2)

def UnitCircle (p : ℝ × ℝ) : Prop := p.1^2 + p.2^2 = 1

def RotationClaim : Prop :=
  ∀ c s : ℝ, c^2 + s^2 = 1 → c < 1 →
  ∀ p : ℕ → ℝ × ℝ, UnitCircle (p 0) → (∀ n, p (n+1) = spin c s (p n)) →
    (∀ n, UnitCircle (p n)) ∧ ¬ ∃ l, Tendsto p atTop (𝓝 l)

def GramClaim : Prop :=
  ∀ a b c x y : ℝ, 0 < a → 0 < a*c-b^2 →
    x ≠ 0 ∨ y ≠ 0 → 0 < a*x^2+2*b*x*y+c*y^2

end Slack42
end
end
