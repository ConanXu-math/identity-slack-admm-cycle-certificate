module

public import ThreeBlockADMM.JournalOrbit
public import ThreeBlockADMM.JournalKKT
public import ThreeBlockADMM.JournalDynamics

/-!
# Xu 与 Wang 英文期刊稿的周期反例

沿用 David I. Goldstick 的 Lean 4 形式化 v1.1.0 及其公开数据。
此文件使用期刊稿编号，加入 KKT 唯一性、轨道有界性、精确裕量和分块坐标的吸引域。
-/

@[expose] public section
open Filter Topology
namespace ThreeBlockADMM

theorem theorem_2_2 :
    (∃! w, IsKKT w) ∧ IsADMMSeq seq ∧ Nonneg (seq 0).2.2.1 ∧
    Bornology.IsBounded (Set.range seq) ∧ Function.Periodic seq 66 ∧
    (∀ i < 66, ∀ j < 66, seq i = seq j → i = j) ∧
    (∀ j, ¬ IsKKT (seq j)) ∧ (¬ ∃ l, Tendsto seq atTop (𝓝 l)) ∧
    orbit.map signs = List.replicate 2 ((true, false), (true, false)) ++
      List.replicate 64 ((true, false), (false, true)) :=
  ⟨unique_kkt_66, isADMMSeq_seq, seq_zero_nonneg,
    (Journal.finite_orbit (p := 66) (by decide) seq_periodic).isBounded,
    seq_periodic, seq_injOn, orbit66_not_kkt, not_tendsto_seq, orbit_signs⟩

namespace Attract

/-- 将 69 个有理数的绝对值与 1/250 比较，严格符号与现稿的分支序列一起检查。 -/
def signedMargin (w : StateQ) : Option Sig :=
  let t := (redQ w).2
  if 1/250 < |t.1| ∧ 1/250 < |t.2.1| ∧ 1/250 < |t.2.2| then
    some (decide (0 < t.1), decide (0 < t.2.1), decide (0 < t.2.2))
  else none

def journalWord : List Sig :=
  List.replicate 5 (true,false,true) ++ List.replicate 7 (false,true,true) ++
  List.replicate 2 (false,false,true) ++ [(false,false,false)] ++
  List.replicate 8 (false,false,true)

set_option maxRecDepth 100000 in
theorem margin_23 : orbit.map signedMargin = journalWord.map some ∧ word = journalWord := by
  decide +kernel

def ellipsoid : Set E := {v | pform (v - toE s0) < (rho : ℝ)}

theorem ellipsoid_open : IsOpen ellipsoid :=
  isOpen_lt (continuous_pform.comp (continuous_id.sub continuous_const)) continuous_const

theorem center_mem : toE s0 ∈ ellipsoid := by
  change pform (toE s0 - toE s0) < (rho : ℝ)
  rw [sub_self]
  norm_num [pform, rho]

theorem pform_positive (e : E) (h : e ≠ 0) : 0 < pform e := by
  refine lt_of_le_of_ne (pform_nonneg _) ?_
  intro hz
  have hc : Tendsto (fun _ : ℕ => pform e) atTop (𝓝 0) := by rw [← hz]; exact tendsto_const_nhds
  exact h (tendsto_nhds_unique tendsto_const_nhds
    (tendsto_zero_of_pform (x := fun _ => e) hc))

theorem ellipsoid_invariant : Set.MapsTo (redStep^[23]) ellipsoid ellipsoid := by
  intro x hx
  let e := x - toE s0
  have he : pform e < (rho : ℝ) := hx
  have h := block run_check run_const he.le
  rw [word_length, show toE s0 + e = x by unfold e; abel] at h
  change pform (redStep^[23] x - toE s0) < (rho : ℝ)
  rw [h, add_sub_cancel_left]
  apply lt_of_le_of_lt (contract_sound _ run_contract e)
  linarith only [he, pform_nonneg e]

def strictSigns (σ : Sig) (t : V) : Prop :=
  (if σ.1 then 0 < t.1 else t.1 < 0) ∧
  (if σ.2.1 then 0 < t.2.1 else t.2.1 < 0) ∧
  (if σ.2.2 then 0 < t.2.2 else t.2.2 < 0)

def follows : List Sig → E → Prop
  | [], _ => True
  | σ :: rest, v => strictSigns σ v.2 ∧ follows rest (redStep v)

private theorem follows_checked (ws : List Sig) (S : LV × LV) (cs : List (LV × LV))
    (h : checkChain ws S cs = true) (e : E) (he : pform e ≤ (rho : ℝ)) :
    follows ws (evalS e S) := by
  induction ws generalizing S cs with
  | nil => trivial
  | cons σ rest ih =>
    cases cs with
    | nil => simp [checkChain] at h
    | cons S' cs =>
      simp only [checkChain, Bool.and_eq_true, decide_eq_true_eq] at h
      obtain ⟨hst, hnext, htail⟩ := h
      constructor
      · simp only [checkStep, Bool.and_eq_true, decide_eq_true_eq] at hst
        exact ⟨margin_sound hst.1 he, margin_sound hst.2.1 he, margin_sound hst.2.2 he⟩
      · rw [redStep_evalS e σ S (checkStep_sound hst he), hnext]
        exact ih _ _ htail

theorem repeated_signs {x : E} (hx : x ∈ ellipsoid) (n : ℕ) :
    follows journalWord (redStep^[23*n] x) := by
  rw [Function.iterate_mul, ← margin_23.2]
  let y := (redStep^[23])^[n] x
  have hy : pform (y - toE s0) < (rho : ℝ) := ellipsoid_invariant.iterate n hx
  have h := follows_checked word (idS s0) chain run_check _ hy.le
  rw [evalS_idS, show toE s0 + (y - toE s0) = y by abel] at h
  exact h

theorem phase_limit {x : E} (hx : x ∈ ellipsoid) (j : ℕ) :
    Tendsto (fun n : ℕ => redStep^[23*n+j] x) atTop (𝓝 (red (seq j))) := by
  let e := x - toE s0
  have he : pform e < (rho : ℝ) := hx
  have hp : Tendsto (fun n => pform ((applyM retM)^[n] e)) atTop (𝓝 0) := by
    refine squeeze_zero (fun _ => pform_nonneg _) (fun n =>
      (blocks run_check run_const run_contract he.le n).2) ?_
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0:ℝ) ≤ 9/10)
      (by norm_num)).mul_const (pform e)
  have h0 : Tendsto (fun n : ℕ => redStep^[23*n] x) atTop (𝓝 (toE s0)) := by
    have hb : ∀ n : ℕ, redStep^[23*n] x = toE s0 + (applyM retM)^[n] e := by
      intro n
      have h := (blocks run_check run_const run_contract he.le n).1
      rw [word_length, show toE s0 + e = x by unfold e; abel] at h
      exact h
    simp only [hb]
    simpa only [add_zero] using (tendsto_const_nhds (x := toE s0)).add (tendsto_zero_of_pform hp)
  have hc : Continuous redStep := by
    have eq : redStep = fun v => red (sweepRed v) := by
      funext v
      unfold sweepRed
      rw [red_stepR]
      rfl
    rw [eq]
    exact (show Continuous red by unfold red; fun_prop).comp continuous_sweepRed
  have center : red (seq j) = redStep^[j] (toE s0) := by
    have h := red_seq (w := fun k => seq (22+k)) (fun k => by
      simp only [← Nat.add_assoc, seq_succ]) j
    rw [show 22+(j+1) = j+23 by omega, seq_periodic, show 22+1 = 0+23 by decide,
      seq_periodic, show red (seq 0) = toE s0 from red_castSt w0] at h
    exact h
  rw [center]
  simp only [Nat.add_comm (23 * _) j, Function.iterate_add_apply]
  exact (hc.iterate j).continuousAt.tendsto.comp h0

noncomputable def reconstructed (x : E) (k : ℕ) : State := sweepRed (redStep^[k] x)

theorem reconstructed_step (x : E) : IsADMMSeq (reconstructed x) := by
  intro k
  apply (isStep_iff _ _).2
  unfold reconstructed
  rw [Function.iterate_succ_apply']
  generalize redStep^[k] x = v
  change sweepRed (redStep v) = stepR (stepR (0, v.1, pos v.2, neg v.2))
  rw [stepR_stepR, red_stepR]
  rfl

theorem reconstructed_phase {x : E} (hx : x ∈ ellipsoid) (j : ℕ) :
    Tendsto (fun n : ℕ => reconstructed x (23*n+j)) atTop (𝓝 (seq (j+1))) := by
  have h : seq (j+1) = sweepRed (red (seq j)) := by
    have e : seq j = stepR (seq (j+22)) := by
      rw [← seq_succ, show j+22+1 = j+23 by omega, seq_periodic]
    rw [seq_succ, e, stepR_stepR]
  rw [h]
  exact continuous_sweepRed.continuousAt.tendsto.comp (phase_limit hx j)

theorem reconstructed_not_tendsto {x : E} (hx : x ∈ ellipsoid) :
    ¬ ∃ l, Tendsto (reconstructed x) atTop (𝓝 l) := by
  rintro ⟨l, hl⟩
  have h : ∀ j : ℕ, seq (j+1) = l := by
    intro j
    have subseq : Tendsto (fun n : ℕ => 23*n+j) atTop atTop :=
      tendsto_atTop_mono (fun n => by show n ≤ 23*n+j; omega) tendsto_id
    exact tendsto_nhds_unique (reconstructed_phase hx j) (hl.comp subseq)
  exact seq_ne_succ 1 ((h 0).trans (h 1).symm)

theorem proposition_3_1 :
    (∀ x : V, x ≠ 0 → 0 < dot x (matQx.mulVec x)) ∧
    (∀ y : V, y ≠ 0 → 0 < dot y (matQy.mulVec y)) ∧
    Function.Bijective matA.mulVec ∧ Function.Bijective matB.mulVec ∧
    (∃! w, IsKKT w) ∧ IsADMMSeq seq ∧ Function.Periodic seq 23 ∧
    (∀ i < 23, ∀ j < 23, seq i = seq j → i = j) ∧ (∀ i, ¬ IsKKT (seq i)) ∧
    orbit.map signedMargin = journalWord.map some ∧ (∀ e, e ≠ 0 → 0 < pform e) ∧
    toE s0 ∈ ellipsoid ∧ IsOpen ellipsoid ∧
    Set.MapsTo (redStep^[23]) ellipsoid ellipsoid ∧
    ∀ x ∈ ellipsoid, (∀ n : ℕ, follows journalWord (redStep^[23*n] x)) ∧
      (∀ j : ℕ, Tendsto (fun n : ℕ => redStep^[23*n+j] x) atTop (𝓝 (red (seq j)))) ∧
      IsADMMSeq (reconstructed x) ∧ ¬ ∃ l, Tendsto (reconstructed x) atTop (𝓝 l) :=
  ⟨Qx_pos, Qy_pos, ⟨Function.LeftInverse.injective Ainv_A, fun u => ⟨_, A_Ainv u⟩⟩,
    ⟨Function.LeftInverse.injective Binv_B, fun u => ⟨_, B_Binv u⟩⟩,
    unique_kkt_23, isADMMSeq_seq, seq_periodic, seq_injOn, orbit23_not_kkt, margin_23.1,
    pform_positive, center_mem, ellipsoid_open, ellipsoid_invariant, fun x hx =>
      ⟨repeated_signs hx, phase_limit hx, reconstructed_step x, reconstructed_not_tendsto hx⟩⟩

theorem corollary_3_2 :
    ∃ (U : Set State) (p : ℕ → State), IsOpen U ∧
      (∃ w ∈ U, 0 < w.2.2.1.1 ∧ 0 < w.2.2.1.2.1 ∧ 0 < w.2.2.1.2.2) ∧
      IsADMMSeqI p ∧ (∀ k, p (k+23) = p k) ∧
      (∀ i < 23, ∀ j < 23, p i = p j → i = j) ∧
      ∀ w : ℕ → State, IsADMMSeqI w → w 0 ∈ U →
        ∀ j : ℕ, Tendsto (fun n : ℕ => w (23*n+j+2)) atTop (𝓝 (p (j+1))) :=
  exists_attracting_cycleI

end Attract
end ThreeBlockADMM
end
