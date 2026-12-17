import Mathlib

namespace CellSize.SubQ

open Filter

theorem concentration_scale_invariant (V N c lam : ℝ) (hlam : 0 < lam) :
    (N ≥ c * V ↔ lam * N ≥ c * (lam * V)) := by
  constructor
  · intro h
    nlinarith
  · intro h
    have h' : lam * (c * V) ≤ lam * N := by nlinarith
    exact le_of_mul_le_mul_left h' hlam

theorem fixed_count_scales (V Nstar lam : ℝ) (hlam : 0 < lam) :
    (Nstar ≥ lam * V ↔ Nstar / lam ≥ V) := by
  rw [ge_iff_le, ge_iff_le, le_div_iff₀ hlam]
  constructor <;> intro h <;> nlinarith

theorem titration_setpoint (a c S V : ℝ) (h : c < a) :
    (a * V - S = c * V ↔ V = S / (a - c)) := by
  have hne : a - c ≠ 0 := ne_of_gt (sub_pos.mpr h)
  rw [eq_div_iff hne]
  constructor <;> intro hh <;> nlinarith

theorem titration_zero_c (a S : ℝ) (_ha : a ≠ 0) :
    S / (a - 0) = S / a := by
  rw [sub_zero]

theorem titration_strictMono_sites (a c S₁ S₂ : ℝ) (h : c < a) (hS : S₁ < S₂) :
    S₁ / (a - c) < S₂ / (a - c) := by
  exact div_lt_div_of_pos_right hS (sub_pos.mpr h)

theorem titration_ploidy (a c S : ℝ) :
    (2 * S) / (a - c) = 2 * (S / (a - c)) := by
  ring

theorem titration_strictMono_critical (a c₁ c₂ S : ℝ) (hS : 0 < S)
    (hc₂ : c₂ < a) (h : c₁ < c₂) :
    S / (a - c₁) < S / (a - c₂) := by
  have h₁ : 0 < a - c₂ := sub_pos.mpr hc₂
  have h₂ : a - c₂ < a - c₁ := by linarith
  exact div_lt_div_of_pos_left hS h₁ h₂

theorem titration_strictAnti_production (a₁ a₂ c S : ℝ) (hc : c < a₂)
    (h : a₂ < a₁) (hS : 0 < S) :
    S / (a₁ - c) < S / (a₂ - c) := by
  have h₂ : 0 < a₂ - c := sub_pos.mpr hc
  have h₁ : a₂ - c < a₁ - c := by linarith
  exact div_lt_div_of_pos_left hS h₂ h₁

noncomputable def adderMap (Δ V : ℝ) : ℝ := (V + Δ) / 2

theorem adder_fixed (Δ : ℝ) : adderMap Δ Δ = Δ := by
  unfold adderMap; ring

theorem adder_error_halves (Δ V : ℝ) :
    adderMap Δ V - Δ = (V - Δ) / 2 := by
  unfold adderMap; ring

theorem adder_error_iterate (Δ V : ℝ) (n : ℕ) :
    (adderMap Δ)^[n] V - Δ = (V - Δ) / 2 ^ n := by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply', adder_error_halves, ih, div_div, ← pow_succ]

theorem adder_orbit (Δ V : ℝ) (n : ℕ) :
    (adderMap Δ)^[n] V = Δ + (V - Δ) / 2 ^ n := by
  have := adder_error_iterate Δ V n
  linarith

theorem adder_tendsto (Δ V : ℝ) :
    Tendsto (fun n : ℕ => (adderMap Δ)^[n] V) atTop (nhds Δ) := by
  have hgeom : Tendsto (fun n : ℕ => (V - Δ) * (1 / 2 : ℝ) ^ n) atTop (nhds 0) := by
    have h0 : Tendsto (fun n : ℕ => (1 / 2 : ℝ) ^ n) atTop (nhds 0) :=
      tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
    simpa using tendsto_const_nhds.mul h0
  have h : (fun n : ℕ => (adderMap Δ)^[n] V) =
      fun n : ℕ => Δ + (V - Δ) * (1 / 2 : ℝ) ^ n := by
    funext n
    rw [adder_orbit, one_div_pow, one_div, div_eq_mul_inv]
  rw [h]
  simpa using tendsto_const_nhds.add hgeom

noncomputable def sizerMap (Vs : ℝ) (_V : ℝ) : ℝ := Vs / 2

theorem sizer_one_step (Vs V : ℝ) : sizerMap Vs V = Vs / 2 := rfl

theorem sizer_iterate_succ (Vs V : ℝ) (n : ℕ) :
    (sizerMap Vs)^[n + 1] V = Vs / 2 := by
  induction n with
  | zero => rfl
  | succ n ih =>
      rw [Function.iterate_succ_apply', ih]
      rfl

noncomputable def timerMap (g V : ℝ) : ℝ := g * V / 2

theorem timerMap_eq (g V : ℝ) : timerMap g V = (g / 2) * V := by
  unfold timerMap; ring

theorem timer_neutral (V : ℝ) : timerMap 2 V = V := by
  unfold timerMap; ring

theorem timer_expands (g V : ℝ) (hg : 2 < g) (hV : 0 < V) :
    V < timerMap g V := by
  rw [timerMap_eq]
  nlinarith

theorem timer_iterate (g V : ℝ) (n : ℕ) :
    (timerMap g)^[n] V = (g / 2) ^ n * V := by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply', ih, timerMap_eq, ← mul_assoc, ← pow_succ']

noncomputable def asymAdderMap (p Δ V : ℝ) : ℝ := p * (V + Δ)

theorem asymAdder_fixed (p Δ : ℝ) (hp : p ≠ 1) :
    asymAdderMap p Δ (p * Δ / (1 - p)) = p * Δ / (1 - p) := by
  unfold asymAdderMap
  field_simp [sub_ne_zero.mpr hp]
  ring

theorem asymAdder_error (p Δ V : ℝ) (hp : p ≠ 1) :
    asymAdderMap p Δ V - p * Δ / (1 - p) =
      p * (V - p * Δ / (1 - p)) := by
  unfold asymAdderMap
  field_simp [sub_ne_zero.mpr hp]
  ring

theorem asymAdder_error_iterate (p Δ V : ℝ) (hp : p ≠ 1) (n : ℕ) :
    (asymAdderMap p Δ)^[n] V - p * Δ / (1 - p) =
      p ^ n * (V - p * Δ / (1 - p)) := by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply', asymAdder_error p Δ _ hp, ih, pow_succ]
      ring

noncomputable def quadMap (C W : ℝ) : ℝ := (W + C) / 4

theorem quad_fixed (C : ℝ) : quadMap C (C / 3) = C / 3 := by
  unfold quadMap; ring

theorem quad_error (C W : ℝ) :
    quadMap C W - C / 3 = (W - C / 3) / 4 := by
  unfold quadMap; ring

theorem quad_error_iterate (C W : ℝ) (n : ℕ) :
    (quadMap C)^[n] W - C / 3 = (W - C / 3) / 4 ^ n := by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply', quad_error, ih, div_div, ← pow_succ]

theorem growth_law (N k : ℝ) (hN : 0 < N) (hk : 0 < k) :
    StrictMono (fun μ : ℝ => μ * N / k) := by
  intro μ₁ μ₂ h
  have hc : 0 < N / k := div_pos hN hk
  have := mul_lt_mul_of_pos_right h hc
  simpa [mul_div_assoc] using this

theorem titration_growth_law (k c S μ₁ μ₂ : ℝ) (hk : 0 < k)
    (hμ₁ : 0 < μ₁) (_hμ₂ : 0 < μ₂) (hμ : μ₁ < μ₂)
    (hc : c < k * Real.log 2 / μ₂) (hS : 0 < S) :
    S / (k * Real.log 2 / μ₁ - c) < S / (k * Real.log 2 / μ₂ - c) := by
  have hlog : 0 < k * Real.log 2 := mul_pos hk (Real.log_pos (by norm_num))
  have hdiv : k * Real.log 2 / μ₂ < k * Real.log 2 / μ₁ :=
    div_lt_div_of_pos_left hlog hμ₁ hμ
  exact titration_strictAnti_production _ _ c S hc hdiv hS

theorem adder_stationary_variance (w s : ℝ) (h : w = w / 4 + s / 4) :
    w = s / 3 := by
  linarith

theorem geometric_sensor (T γ : ℝ) (hγ : γ ≠ 0) (hT : 0 ≤ T) :
    (T ^ (1 / γ)) ^ γ = T := by
  rw [← Real.rpow_mul hT]
  have h : 1 / γ * γ = 1 := by field_simp [hγ]
  rw [h, Real.rpow_one]

def adderStep (Δ V : ℕ) : ℕ := (V + Δ) / 2

theorem adderStep_ge (Δ V : ℕ) (h : Δ ≤ V) : Δ ≤ adderStep Δ V := by
  unfold adderStep; omega

theorem adderStep_le (Δ V : ℕ) (h : Δ ≤ V) : adderStep Δ V ≤ V := by
  unfold adderStep; omega

theorem adderStep_sub (Δ V : ℕ) (h : Δ ≤ V) : adderStep Δ V - Δ = (V - Δ) / 2 := by
  unfold adderStep; omega

theorem adderStep_error (Δ V : ℕ) (h : Δ ≤ V) (n : ℕ) :
    Δ ≤ (adderStep Δ)^[n] V ∧ (adderStep Δ)^[n] V - Δ = (V - Δ) / 2 ^ n := by
  induction n with
  | zero => simpa using h
  | succ n ih =>
      obtain ⟨hge, herr⟩ := ih
      constructor
      · rw [Function.iterate_succ_apply']
        exact adderStep_ge Δ _ hge
      · rw [Function.iterate_succ_apply', adderStep_sub Δ _ hge, herr,
            Nat.div_div_eq_div_mul, ← pow_succ]

theorem adderStep_stabilizes (Δ V : ℕ) (h : Δ ≤ V) :
    ∃ n, (adderStep Δ)^[n] V = Δ := by
  refine ⟨V - Δ + 1, ?_⟩
  obtain ⟨hge, herr⟩ := adderStep_error Δ V h (V - Δ + 1)
  have hlt : V - Δ < 2 ^ (V - Δ + 1) := by
    have := Nat.lt_two_pow_self (n := V - Δ + 1)
    omega
  have hzero : (V - Δ) / 2 ^ (V - Δ + 1) = 0 := Nat.div_eq_of_lt hlt
  rw [hzero] at herr
  omega

noncomputable def powAdderMap (n : ℕ) (C W : ℝ) : ℝ := (W + C) / 2 ^ n

theorem powAdder_fixed (n : ℕ) (hn : 1 ≤ n) (C : ℝ) :
    powAdderMap n C (C / (2 ^ n - 1)) = C / (2 ^ n - 1) := by
  unfold powAdderMap
  have h2 : (2 : ℝ) ^ n - 1 ≠ 0 := by
    have : (2 : ℝ) ≤ 2 ^ n := by
      simpa using pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) hn
    linarith
  field_simp
  ring

theorem powAdder_error (n : ℕ) (hn : 1 ≤ n) (C W : ℝ) :
    powAdderMap n C W - C / (2 ^ n - 1) =
      (W - C / (2 ^ n - 1)) / 2 ^ n := by
  unfold powAdderMap
  have h2 : (2 : ℝ) ^ n - 1 ≠ 0 := by
    have : (2 : ℝ) ≤ 2 ^ n := by
      simpa using pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) hn
    linarith
  field_simp
  ring

theorem powAdder_error_iterate (n : ℕ) (hn : 1 ≤ n) (C W : ℝ) (k : ℕ) :
    (powAdderMap n C)^[k] W - C / (2 ^ n - 1) =
      (W - C / (2 ^ n - 1)) / (2 ^ n) ^ k := by
  induction k with
  | zero => simp
  | succ k ih =>
      rw [Function.iterate_succ_apply', powAdder_error n hn, ih, div_div, ← pow_succ]

end CellSize.SubQ
