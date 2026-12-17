import CellSize.SubQ.SizeDeterminants


namespace CellSize.Closure

open CellSize.SubQ


theorem inferred_c_eq (a S V c : ℝ) (hV : V ≠ 0) (h : a * V - S = c * V) :
    c = a - S / V := by
  field_simp [hV]
  linarith

theorem c_sensitivity (a S V1 V2 : ℝ) (h1 : V1 ≠ 0) (h2 : V2 ≠ 0) :
    (a - S / V1) - (a - S / V2) = S * (V1 - V2) / (V1 * V2) := by
  field_simp
  ring


theorem geometric_deriv (γ T : ℝ) (hT : 0 < T) (_hγ : γ ≠ 0) :
    HasDerivAt (fun T : ℝ => T ^ (1 / γ)) ((1 / γ) * T ^ (1 / γ - 1)) T :=
  Real.hasDerivAt_rpow_const (Or.inl (ne_of_gt hT))

theorem geometric_elasticity (γ T : ℝ) (hT : 0 < T) (_hγ : γ ≠ 0) :
    T * ((1 / γ) * T ^ (1 / γ - 1)) = (1 / γ) * T ^ (1 / γ) := by
  have h := Real.rpow_add hT 1 (1 / γ - 1)
  have h1 : 1 + (1 / γ - 1) = 1 / γ := by ring
  rw [h1, Real.rpow_one] at h
  rw [h]
  ring

theorem geometric_strictMono (γ T1 T2 : ℝ) (hγ : 0 < γ) (h1 : 0 < T1) (h : T1 < T2) :
    T1 ^ (1 / γ) < T2 ^ (1 / γ) :=
  Real.rpow_lt_rpow h1.le h (by positivity)


theorem tissue_setpoint (a c m S V : ℝ) (h : c + m < a) :
    (a * V - S = (c + m) * V ↔ V = S / (a - (c + m))) :=
  titration_setpoint a (c + m) S V h

theorem tissue_threshold_strictMono (a c S m1 m2 : ℝ) (h2 : c + m2 < a)
    (hm : m1 < m2) (hS : 0 < S) :
    S / (a - (c + m1)) < S / (a - (c + m2)) := by
  have hpos : 0 < a - (c + m2) := by linarith
  have hlt : a - (c + m2) < a - (c + m1) := by linarith
  exact div_lt_div_of_pos_left hS hpos hlt

theorem tissue_deriv (a c S m : ℝ) (h : c + m < a) :
    HasDerivAt (fun m : ℝ => S / (a - c - m)) (S / (a - c - m) ^ 2) m := by
  have hne : a - c - m ≠ 0 := by linarith
  have hd : HasDerivAt (fun m : ℝ => a - c - m) (-1) m := by
    have h1 : HasDerivAt (fun m : ℝ => (a - c) - m) (0 - 1) m :=
      (hasDerivAt_const m (a - c)).sub (hasDerivAt_id m)
    convert h1 using 1
    ring
  have hinv : HasDerivAt (fun m : ℝ => (a - c - m)⁻¹) (-(-1) / (a - c - m) ^ 2) m :=
    hd.inv hne
  have hmul := hinv.const_mul S
  convert hmul using 1
  · ext m; rw [div_eq_mul_inv]
  · field_simp


theorem stationary_variance (q s w : ℝ) (hq : q ≠ 1) (h : w = q * w + s) :
    w = s / (1 - q) := by
  have hq' : 1 - q ≠ 0 := sub_ne_zero.mpr (Ne.symm hq)
  field_simp [hq']
  linarith

theorem quadratic_noise_variance (q m w : ℝ) (hq : q ≠ 1)
    (h : w = q * w + q * m ^ 2) :
    w = q * m ^ 2 / (1 - q) := by
  have := stationary_variance q (q * m ^ 2) w hq h
  linarith

theorem multiplicative_noise_contraction (η Δ : ℝ) (hη : |η| ≤ 1) :
    ∀ x y, |(η * (x + Δ)) / 2 - (η * (y + Δ)) / 2| ≤ (1 / 2) * |x - y| := by
  intro x y
  have h : (η * (x + Δ)) / 2 - (η * (y + Δ)) / 2 = (η / 2) * (x - y) := by ring
  rw [h, abs_mul]
  have hη2 : |η / 2| ≤ 1 / 2 := by
    rw [abs_div, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
    linarith
  exact mul_le_mul_of_nonneg_right hη2 (abs_nonneg _)

theorem uniform_sq_integral : (∫ θ in (0 : ℝ)..1, θ ^ 2) = 1 / 3 := by
  rw [integral_pow]
  norm_num

theorem uniform_variance : (1 / 3 : ℝ) - (1 / 2) ^ 2 = 1 / 12 := by
  norm_num

theorem uniform_mean_integral : (∫ θ in (0 : ℝ)..1, θ) = 1 / 2 := by
  rw [integral_id]
  norm_num


theorem lineage_moment_identity (lα bα dα hα logh α : ℝ) (hα0 : α ≠ 0)
    (hlog : logh ≠ 0) (hstat : bα = hα * dα)
    (hmom : lα = - (dα - bα) / (α * logh)) :
    lα = ((hα - 1) / (α * logh)) * dα := by
  rw [hmom, hstat]
  field_simp
  ring


theorem lineage_mean_symmetric (l b d : ℝ) (hstat : b = (1 / 2) * d)
    (hmom : l = - (d - b) / (1 * Real.log (1 / 2))) :
    l = b / Real.log 2 := by
  have hlog : Real.log (1 / 2) = - Real.log 2 := by
    rw [one_div, Real.log_inv]
  rw [hmom, hstat, hlog]
  ring


theorem lineage_log_variance_symmetric (varB : ℝ) :
    varB + (Real.log 2) ^ 2 *
      ((∫ θ in (0 : ℝ)..1, θ ^ 2) - (∫ θ in (0 : ℝ)..1, θ) ^ 2) =
      varB + (Real.log 2) ^ 2 / 12 := by
  rw [uniform_sq_integral, uniform_mean_integral]
  ring


noncomputable def lineageCDF (vd v : ℝ) : ℝ := 1 - Real.log (vd / v) / Real.log 2

theorem lineageCDF_at_half (vd : ℝ) (hd : 0 < vd) : lineageCDF vd (vd / 2) = 0 := by
  unfold lineageCDF
  have h : vd / (vd / 2) = 2 := by field_simp
  rw [h, div_self (ne_of_gt (Real.log_pos (by norm_num)))]
  ring

theorem lineageCDF_at_self (vd : ℝ) (hd : 0 < vd) : lineageCDF vd vd = 1 := by
  unfold lineageCDF
  rw [div_self (ne_of_gt hd), Real.log_one]
  ring

theorem lineageCDF_hasDerivAt (vd v : ℝ) (hd : 0 < vd) (hv : 0 < v) :
    HasDerivAt (lineageCDF vd) (1 / (v * Real.log 2)) v := by
  have hlog2 : Real.log 2 ≠ 0 := ne_of_gt (Real.log_pos (by norm_num))
  have hinv : HasDerivAt (fun v : ℝ => v⁻¹) (-(1) / v ^ 2) v :=
    (hasDerivAt_id v).inv (ne_of_gt hv)
  have hdiv : HasDerivAt (fun v : ℝ => vd / v) (-vd / v ^ 2) v := by
    have h := hinv.const_mul vd
    convert h using 1
    · ext v; rw [div_eq_mul_inv]
    · ring
  have hlog : HasDerivAt (fun v : ℝ => Real.log (vd / v)) ((-vd / v ^ 2) / (vd / v)) v :=
    hdiv.log (ne_of_gt (div_pos hd hv))
  have h : HasDerivAt (fun v : ℝ => 1 - Real.log (vd / v) / Real.log 2)
      (0 - (((-vd / v ^ 2) / (vd / v)) / Real.log 2)) v :=
    (hasDerivAt_const v 1).sub (hlog.div_const (Real.log 2))
  convert h using 1
  · ext v
    unfold lineageCDF
    rw [div_eq_mul_inv, div_eq_mul_inv]
  · field_simp
    ring

theorem lineageCDF_strictMono (vd : ℝ) (hd : 0 < vd) :
    StrictMonoOn (lineageCDF vd) (Set.Ioi 0) := by
  intro v1 hv1 v2 hv2 h
  have h1 : 0 < vd / v2 := div_pos hd hv2
  have h2 : vd / v2 < vd / v1 := div_lt_div_of_pos_left hd hv1 h
  have hlog := Real.log_lt_log h1 h2
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hratio : Real.log (vd / v2) / Real.log 2 < Real.log (vd / v1) / Real.log 2 :=
    div_lt_div_of_pos_right hlog hlog2
  unfold lineageCDF
  linarith


theorem kernel_density_normalized (ph : ℝ → ℝ) (L : ℝ) (hL : L ≠ 0)
    (hint : (∫ z in (0 : ℝ)..1, ph z * Real.log z) = L) :
    (∫ z in (0 : ℝ)..1, ph z * Real.log z / L) = 1 := by
  rw [intervalIntegral.integral_div, hint, div_self hL]

theorem kernel_density_nonneg (ph : ℝ → ℝ) (L z : ℝ) (hph : 0 ≤ ph z) (hL : L < 0)
    (hz0 : 0 < z) (hz1 : z ≤ 1) : 0 ≤ ph z * Real.log z / L := by
  have hlog : Real.log z ≤ 0 := Real.log_nonpos hz0.le hz1
  have hnum : ph z * Real.log z ≤ 0 := mul_nonpos_of_nonneg_of_nonpos hph hlog
  have heq : ph z * Real.log z / L = (-(ph z * Real.log z)) / (-L) := by ring
  rw [heq]
  exact div_nonneg (neg_nonneg.mpr hnum) (neg_pos.mpr hL).le


theorem kernel_inner_moment (z α : ℝ) (hz : 0 < z) (hz1 : z ≠ 1) (hα : α ≠ 0) :
    (∫ θ in (0 : ℝ)..1, z ^ (α * θ)) = (z ^ α - 1) / (α * Real.log z) := by
  have hlog : Real.log z ≠ 0 := Real.log_ne_zero_of_pos_of_ne_one hz hz1
  have hc : α * Real.log z ≠ 0 := mul_ne_zero hα hlog
  have hfun : (fun θ : ℝ => z ^ (α * θ)) =
      fun θ => Real.exp ((α * Real.log z) * θ) := by
    funext θ
    rw [Real.rpow_def_of_pos hz]
    congr 1
    ring
  rw [hfun]
  have h2 : (α * Real.log z) *
      (∫ θ in (0 : ℝ)..1, Real.exp ((α * Real.log z) * θ)) =
      Real.exp (α * Real.log z) - 1 := by
    have h := intervalIntegral.mul_integral_comp_mul_left
      (f := fun x : ℝ => Real.exp x) (c := α * Real.log z) (a := 0) (b := 1)
    simp only [mul_zero, mul_one, Real.exp_zero, integral_exp] at h
    exact h
  have h3 : Real.exp (α * Real.log z) = z ^ α := by
    rw [Real.rpow_def_of_pos hz]
    congr 1
    ring
  rw [h3] at h2
  rw [eq_div_iff hc, mul_comm]
  exact h2


theorem lineageCDF_mixture_strictMono (vd1 vd2 w1 w2 : ℝ) (h1 : 0 < vd1)
    (h2 : 0 < vd2) (hw1 : 0 < w1) (hw2 : 0 < w2) :
    StrictMonoOn (fun v => w1 * lineageCDF vd1 v + w2 * lineageCDF vd2 v) (Set.Ioi 0) := by
  intro v1 hv1 v2 hv2 h
  have hF1 := lineageCDF_strictMono vd1 h1 hv1 hv2 h
  have hF2 := lineageCDF_strictMono vd2 h2 hv1 hv2 h
  have hA : w1 * lineageCDF vd1 v1 < w1 * lineageCDF vd1 v2 :=
    mul_lt_mul_of_pos_left hF1 hw1
  have hB : w2 * lineageCDF vd2 v1 < w2 * lineageCDF vd2 v2 :=
    mul_lt_mul_of_pos_left hF2 hw2
  linarith

theorem mixture_variance (w1 w2 m1 m2 s1 s2 : ℝ) (hw : w1 + w2 = 1) :
    w1 * (s1 + m1 ^ 2) + w2 * (s2 + m2 ^ 2) - (w1 * m1 + w2 * m2) ^ 2 =
      w1 * s1 + w2 * s2 + w1 * w2 * (m1 - m2) ^ 2 := by
  have h2 : w2 = 1 - w1 := by linarith
  rw [h2]
  ring

theorem lineage_log_variance_mixture (w1 w2 d1 d2 : ℝ) (hw : w1 + w2 = 1)
    (_hd1 : 0 < d1) (_hd2 : 0 < d2) :
    w1 * ((Real.log 2) ^ 2 / 12 + (Real.log d1 - Real.log 2 / 2) ^ 2) +
      w2 * ((Real.log 2) ^ 2 / 12 + (Real.log d2 - Real.log 2 / 2) ^ 2) -
      (w1 * (Real.log d1 - Real.log 2 / 2) + w2 * (Real.log d2 - Real.log 2 / 2)) ^ 2 =
      (Real.log 2) ^ 2 / 12 + w1 * w2 * (Real.log d1 - Real.log d2) ^ 2 := by
  have h := mixture_variance w1 w2 (Real.log d1 - Real.log 2 / 2)
    (Real.log d2 - Real.log 2 / 2) ((Real.log 2) ^ 2 / 12) ((Real.log 2) ^ 2 / 12) hw
  have hsum : w1 * ((Real.log 2) ^ 2 / 12) + w2 * ((Real.log 2) ^ 2 / 12) =
      (Real.log 2) ^ 2 / 12 := by
    rw [← add_mul, hw, one_mul]
  rw [hsum] at h
  convert h using 1
  ring


theorem asymAdder_complement_fixed (p Δ : ℝ) (hp : p ≠ 0) :
    asymAdderMap (1 - p) Δ ((1 - p) * Δ / p) = (1 - p) * Δ / p := by
  unfold asymAdderMap
  field_simp [hp]
  ring

theorem asymAdder_mean_ge (p Δ : ℝ) (hp0 : 0 < p) (hp1 : p < 1) (hΔ : 0 ≤ Δ) :
    Δ ≤ (p * Δ / (1 - p) + (1 - p) * Δ / p) / 2 := by
  have hp : p ≠ 0 := ne_of_gt hp0
  have h1p : 0 < 1 - p := sub_pos.mpr hp1
  have hmain : (2 : ℝ) ≤ p / (1 - p) + (1 - p) / p := by
    have hden : 0 < p * (1 - p) := mul_pos hp0 h1p
    have hdiff : p / (1 - p) + (1 - p) / p - 2 = (2 * p - 1) ^ 2 / (p * (1 - p)) := by
      field_simp
      ring
    have hnonneg : 0 ≤ (2 * p - 1) ^ 2 / (p * (1 - p)) :=
      div_nonneg (sq_nonneg _) hden.le
    linarith
  have hhalf : 0 ≤ Δ / 2 := by linarith
  have hstep := mul_le_mul_of_nonneg_left hmain hhalf
  have heq : (p * Δ / (1 - p) + (1 - p) * Δ / p) / 2 =
      Δ / 2 * (p / (1 - p) + (1 - p) / p) := by
    field_simp
  rw [heq]
  calc Δ = Δ / 2 * 2 := by ring
    _ ≤ Δ / 2 * (p / (1 - p) + (1 - p) / p) := hstep

theorem asym_second_moment_multiplier_lower (p : ℝ) :
    (1 / 4 : ℝ) ≤ (p ^ 2 + (1 - p) ^ 2) / 2 := by
  nlinarith [sq_nonneg (p - 1 / 2)]

theorem asym_stationary_second_moment (q Δ S2 : ℝ) (hq : q ≠ 1)
    (h : S2 = q * (S2 + 3 * Δ ^ 2)) :
    S2 = 3 * q * Δ ^ 2 / (1 - q) := by
  have hq' : 1 - q ≠ 0 := sub_ne_zero.mpr (Ne.symm hq)
  field_simp [hq']
  linarith


theorem asym_population_composition (r ΛD ΛM : ℝ) (hr : 0 < r)
    (h : ΛD * r ^ 2 = ΛM) :
    (ΛD * r + ΛM) / (1 + r) = ΛD * r := by
  have h1 : 1 + r ≠ 0 := by positivity
  field_simp [h1]
  linarith

theorem asym_population_geometric_mean (ΛD ΛM : ℝ) (hD : 0 < ΛD) :
    ΛD * Real.sqrt (ΛM / ΛD) = Real.sqrt (ΛD * ΛM) := by
  have h : ΛD * Real.sqrt (ΛM / ΛD) =
      Real.sqrt (ΛD ^ 2) * Real.sqrt (ΛM / ΛD) := by
    rw [Real.sqrt_sq hD.le]
  rw [h, ← Real.sqrt_mul (sq_nonneg ΛD)]
  congr 1
  field_simp


structure CAState where
  template : ℕ
  accumulator : ℕ
  volume : ℕ

def CAStep (k : ℕ) (s : CAState) : CAState :=
  ⟨s.template, s.accumulator + k, s.volume + 1⟩

theorem CAStep_template (k : ℕ) (s : CAState) (n : ℕ) :
    ((CAStep k)^[n] s).template = s.template := by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply']
      simp only [CAStep]
      exact ih

theorem CAStep_accumulator (k : ℕ) (s : CAState) (n : ℕ) :
    ((CAStep k)^[n] s).accumulator = s.accumulator + k * n := by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply']
      simp only [CAStep]
      rw [ih]
      ring

theorem CAStep_volume (k : ℕ) (s : CAState) (n : ℕ) :
    ((CAStep k)^[n] s).volume = s.volume + n := by
  induction n with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply']
      simp only [CAStep]
      rw [ih]
      ring

def thresholdSignal (S k c V : ℤ) : ℤ := S + k * V - c * V

theorem thresholdSignal_nonneg_iff (S k c V : ℤ) :
    0 ≤ thresholdSignal S k c V ↔ c * V ≤ S + k * V := by
  unfold thresholdSignal
  constructor <;> intro h <;> linarith

theorem titration_threshold_iff (S k c V : ℕ) (hk : k < c) :
    c * V ≤ S + k * V ↔ (c - k) * V ≤ S := by
  have hkey : c * V = (c - k) * V + k * V := by
    rw [← Nat.add_mul, Nat.sub_add_cancel (le_of_lt hk)]
  omega

theorem titration_threshold_exact (S k c V : ℕ) (hk : k < c)
    (hV : (c - k) * V = S) :
    S + k * V = c * V := by
  have h : (c - k) * V + k * V = c * V := by
    rw [← Nat.add_mul, Nat.sub_add_cancel (le_of_lt hk)]
  omega

theorem titration_reaches (S k c V0 : ℕ) (hk : k < c) :
    ∃ V, V0 ≤ V ∧ S + k * V ≤ c * V := by
  refine ⟨V0 + S + 1, by omega, ?_⟩
  have hck : 0 < c - k := Nat.sub_pos_of_lt hk
  have hS : S ≤ (c - k) * (V0 + S + 1) := by
    calc S ≤ V0 + S + 1 := by omega
      _ ≤ (c - k) * (V0 + S + 1) := Nat.le_mul_of_pos_left _ hck
  have hkey : c * (V0 + S + 1) = (c - k) * (V0 + S + 1) + k * (V0 + S + 1) := by
    rw [← Nat.add_mul, Nat.sub_add_cancel (le_of_lt hk)]
  omega

end CellSize.Closure
