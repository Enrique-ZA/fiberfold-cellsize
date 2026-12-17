import CellSize.SubQ.SizeDeterminants


namespace CellSize.Checks

open CellSize.SubQ


theorem adder_increment_half_threshold (mu Nstar k Vd Vb : ℝ) (hk : k ≠ 0)
    (hmu : mu ≠ 0) (h : (k / mu) * (Vd - Vb) = Nstar / 2) :
    Vd - Vb = mu * Nstar / (2 * k) := by
  field_simp at h ⊢
  nlinarith [h]


theorem static_reference_multiplier (beta k cStar V : ℝ) :
    (beta * V / (cStar - k)) / 2 = (beta / (2 * (cStar - k))) * V := by
  by_cases h : cStar - k = 0
  · simp [h]
  · field_simp [h]


theorem static_and_return_multipliers_not_identical :
    (1 : ℝ) / (2 * (5 - 2)) ≠ (1 - 1 / 2) / 2 := by
  norm_num


theorem asymAdder_half_eq_adder (Delta V : ℝ) :
    asymAdderMap (1 / 2) Delta V = adderMap Delta V := by
  unfold asymAdderMap adderMap
  ring

theorem adder_fixed_point_is_Delta (Delta : ℝ) : adderMap Delta Delta = Delta := by
  unfold adderMap
  ring


theorem template_linear_reference (S0 sigma a c V : ℝ) (hV : V ≠ 0)
    (hden : a - c - sigma ≠ 0) (h : (S0 + sigma * V) / V = a - c) :
    V = S0 / (a - c - sigma) := by
  field_simp at h
  field_simp [hden]
  linarith

theorem template_linear_marginal (sigma a c V : ℝ) (hV : V ≠ 0)
    (h : sigma * V / V = a - c) : sigma = a - c := by
  field_simp at h
  linarith


theorem powAdder_fixed_real (alpha C : ℝ) (halpha : 0 < alpha) (hC : 0 < C) :
    let V : ℝ := (C / ((2 : ℝ) ^ alpha - 1)) ^ (1 / alpha)
    ((V ^ alpha + C) ^ (1 / alpha)) / 2 = V := by
  intro V
  have h2pa : 1 < (2 : ℝ) ^ alpha := Real.one_lt_rpow (by norm_num) halpha
  have h2 : (2 : ℝ) ^ alpha - 1 ≠ 0 := by linarith
  have hbase : 0 ≤ C / ((2 : ℝ) ^ alpha - 1) :=
    le_of_lt (div_pos hC (by linarith))
  have hV : V = (C / ((2 : ℝ) ^ alpha - 1)) ^ (1 / alpha) := rfl
  have hVpow : V ^ alpha = C / ((2 : ℝ) ^ alpha - 1) := by
    rw [hV]
    simpa [one_div] using Real.rpow_inv_rpow hbase (ne_of_gt halpha)
  have hsum : V ^ alpha + C = (C / ((2 : ℝ) ^ alpha - 1)) * (2 : ℝ) ^ alpha := by
    rw [hVpow]
    field_simp
    ring
  have h2pow : ((2 : ℝ) ^ alpha) ^ (1 / alpha) = 2 := by
    have h := Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2) alpha (1 / alpha)
    have hmul : alpha * (1 / alpha) = 1 := by field_simp
    rw [hmul, Real.rpow_one] at h
    exact h.symm
  have h2pos : 0 < (2 : ℝ) ^ alpha := Real.rpow_pos_of_pos (by norm_num) alpha
  rw [hsum, Real.mul_rpow hbase (le_of_lt h2pos), h2pow, hV]
  ring


theorem amir_value_at_v0 (nu v0 : ℝ) (hv0 : 0 < v0) :
    2 * v0 ^ (1 - nu) * v0 ^ nu = 2 * v0 := by
  rw [mul_assoc, ← Real.rpow_add hv0]
  have h : 1 - nu + nu = 1 := by ring
  rw [h, Real.rpow_one]

theorem amir_deriv_at_v0 (nu v0 : ℝ) (hv0 : 0 < v0) :
    HasDerivAt (fun v : ℝ => 2 * v ^ (1 - nu) * v0 ^ nu) (2 * (1 - nu)) v0 := by
  have hv0' : v0 ≠ 0 := ne_of_gt hv0
  have hpow : HasDerivAt (fun v : ℝ => v ^ (1 - nu))
      ((1 - nu) * v0 ^ ((1 - nu) - 1)) v0 :=
    Real.hasDerivAt_rpow_const (Or.inl hv0')
  have h2 : HasDerivAt (fun v : ℝ => 2 * v ^ (1 - nu))
      (2 * ((1 - nu) * v0 ^ ((1 - nu) - 1))) v0 := hpow.const_mul 2
  have h3 : HasDerivAt (fun v : ℝ => 2 * v ^ (1 - nu) * v0 ^ nu)
      ((2 * ((1 - nu) * v0 ^ ((1 - nu) - 1))) * v0 ^ nu) v0 :=
    h2.mul_const (v0 ^ nu)
  convert h3 using 1
  have hsub : (1 - nu) - 1 = -nu := by ring
  rw [hsub, Real.rpow_neg hv0.le]
  field_simp


theorem powAdder_deriv_real (alpha C : ℝ) (halpha : 0 < alpha) (hC : 0 < C) :
    let V : ℝ := (C / ((2 : ℝ) ^ alpha - 1)) ^ (1 / alpha)
    HasDerivAt (fun V : ℝ => ((V ^ alpha + C) ^ (1 / alpha)) / 2) (2 ^ (-alpha)) V := by
  intro V
  have h2pa : 1 < (2 : ℝ) ^ alpha := Real.one_lt_rpow (by norm_num) halpha
  have h2 : (2 : ℝ) ^ alpha - 1 ≠ 0 := by linarith
  have hbase : 0 ≤ C / ((2 : ℝ) ^ alpha - 1) := le_of_lt (div_pos hC (by linarith))
  have hV : V = (C / ((2 : ℝ) ^ alpha - 1)) ^ (1 / alpha) := rfl
  have hVpos : 0 < V := by
    rw [hV]
    exact Real.rpow_pos_of_pos (div_pos hC (by linarith)) _
  have hVpow : V ^ alpha = C / ((2 : ℝ) ^ alpha - 1) := by
    rw [hV]
    simpa [one_div] using Real.rpow_inv_rpow hbase (ne_of_gt halpha)
  have hsum : V ^ alpha + C = (C / ((2 : ℝ) ^ alpha - 1)) * (2 : ℝ) ^ alpha := by
    rw [hVpow]
    field_simp
    ring
  have hsum' : V ^ alpha + C = V ^ alpha * (2 : ℝ) ^ alpha := by
    rw [hsum, hVpow]
  have h2pos : 0 < (2 : ℝ) ^ alpha := Real.rpow_pos_of_pos (by norm_num) alpha
  have hVapos : 0 < V ^ alpha := Real.rpow_pos_of_pos hVpos alpha
  have hbasePos : 0 < V ^ alpha + C := by linarith
  have hInner : HasDerivAt (fun W : ℝ => W ^ alpha + C) (alpha * V ^ (alpha - 1)) V := by
    have h := Real.hasDerivAt_rpow_const (x := V) (p := alpha) (Or.inl (ne_of_gt hVpos))
    simpa using h.add_const C
  have hOuter : HasDerivAt (fun W : ℝ => W ^ (1 / alpha))
      ((1 / alpha) * (V ^ alpha + C) ^ (1 / alpha - 1)) (V ^ alpha + C) :=
    Real.hasDerivAt_rpow_const (x := V ^ alpha + C) (p := 1 / alpha) (Or.inl (ne_of_gt hbasePos))
  have hComp : HasDerivAt (fun V : ℝ => (V ^ alpha + C) ^ (1 / alpha))
      (((1 / alpha) * (V ^ alpha + C) ^ (1 / alpha - 1)) * (alpha * V ^ (alpha - 1))) V := by
    have h := HasDerivAt.comp (x := V) (h := fun W : ℝ => W ^ alpha + C)
      (h₂ := fun W : ℝ => W ^ (1 / alpha)) hOuter hInner
    convert h using 1
    rfl
  have hFinal : HasDerivAt (fun V : ℝ => ((V ^ alpha + C) ^ (1 / alpha)) / 2)
      ((((1 / alpha) * (V ^ alpha + C) ^ (1 / alpha - 1)) * (alpha * V ^ (alpha - 1))) / 2) V :=
    hComp.div_const 2
  convert hFinal using 1
  have hL : (V ^ alpha + C) ^ (1 / alpha - 1) = V ^ (1 - alpha) * (2 : ℝ) ^ (1 - alpha) := by
    rw [hsum']
    rw [Real.mul_rpow (le_of_lt hVapos) (le_of_lt h2pos)]
    congr 1
    · rw [← Real.rpow_mul (le_of_lt hVpos)]
      congr 1
      field_simp
    · rw [← Real.rpow_mul (by norm_num : (0 : ℝ) ≤ 2)]
      congr 1
      field_simp
  have hVprod : V ^ (1 - alpha) * V ^ (alpha - 1) = 1 := by
    rw [← Real.rpow_add hVpos]
    have h : 1 - alpha + (alpha - 1) = 0 := by ring
    rw [h, Real.rpow_zero]
  have h2split : (2 : ℝ) ^ (-alpha) = (2 : ℝ) ^ (1 - alpha) / 2 := by
    rw [sub_eq_add_neg, Real.rpow_add (by norm_num : (0 : ℝ) < 2), Real.rpow_one]
    ring
  rw [h2split, hL]
  field_simp
  exact hVprod.symm

end CellSize.Checks
