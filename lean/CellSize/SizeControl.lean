import Mathlib

namespace CellSize

open Filter

noncomputable def sizerMap (S : ℝ) : ℝ → ℝ := fun _ => S / 2

noncomputable def adderMap (Δ : ℝ) : ℝ → ℝ := fun b => (b + Δ) / 2

noncomputable def timerMap (g : ℝ) : ℝ → ℝ := fun b => g * b / 2

theorem sizerMap_apply (S b : ℝ) : sizerMap S b = S / 2 := rfl
theorem adderMap_apply (Δ b : ℝ) : adderMap Δ b = (b + Δ) / 2 := rfl
theorem timerMap_apply (g b : ℝ) : timerMap g b = g * b / 2 := rfl

theorem sizer_fixed (S : ℝ) : sizerMap S (S / 2) = S / 2 := rfl

theorem sizer_one_step (S b : ℝ) : sizerMap S b = S / 2 := rfl

theorem sizer_iterate_eq (S : ℝ) (n : Nat) (hn : 0 < n) (b : ℝ) :
    (sizerMap S)^[n] b = S / 2 := by
  cases n with
  | zero => omega
  | succ n =>
      rw [Function.iterate_succ_apply']
      rfl

theorem adder_fixed (Δ : ℝ) : adderMap Δ Δ = Δ := by
  simp only [adderMap_apply]
  ring

theorem adder_error (Δ b : ℝ) : adderMap Δ b - Δ = (b - Δ) / 2 := by
  simp only [adderMap_apply]
  ring

theorem adder_iterate_error (Δ : ℝ) (n : Nat) (b : ℝ) :
    (adderMap Δ)^[n] b - Δ = (b - Δ) / 2 ^ n := by
  induction n generalizing b with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply']
      rw [adder_error, ih, div_div, pow_succ]

theorem adder_iterate_error' (Δ : ℝ) (n : Nat) (b : ℝ) :
    (adderMap Δ)^[n] b - Δ = (b - Δ) * (1 / 2 : ℝ) ^ n := by
  induction n generalizing b with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply', adder_error, ih, pow_succ]
      ring

theorem adder_tendsto (Δ b : ℝ) :
    Tendsto (fun n => (adderMap Δ)^[n] b) atTop (nhds Δ) := by
  have hpow : Tendsto (fun n => (1 / 2 : ℝ) ^ n) atTop (nhds 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
  have hfun : (fun n => (adderMap Δ)^[n] b - Δ) = fun n => (b - Δ) * (1 / 2 : ℝ) ^ n := by
    funext n
    rw [adder_iterate_error']
  have hdist : Tendsto (fun n => (adderMap Δ)^[n] b - Δ) atTop (nhds 0) := by
    rw [hfun]
    simpa only [mul_zero] using hpow.const_mul (b - Δ)
  have h := tendsto_sub_nhds_zero_iff.mp hdist
  simpa using h

theorem timer_fixed_iff (g b : ℝ) : timerMap g b = b ↔ (g - 2) * b = 0 := by
  rw [timerMap_apply, div_eq_iff (by norm_num : (2 : ℝ) ≠ 0)]
  constructor <;> intro h <;> linarith

theorem timer_no_homeostasis (g : ℝ) (hg : g ≠ 2) (b : ℝ) (hb : b ≠ 0) :
    timerMap g b ≠ b := by
  intro h
  exact mul_ne_zero (sub_ne_zero.mpr hg) hb ((timer_fixed_iff g b).mp h)

theorem timer_critical (b : ℝ) : timerMap 2 b = b := by
  simp only [timerMap_apply]
  ring

theorem timer_iterate_eq (g : ℝ) (n : Nat) (b : ℝ) :
    (timerMap g)^[n] b = (g / 2) ^ n * b := by
  induction n generalizing b with
  | zero => simp
  | succ n ih =>
      rw [Function.iterate_succ_apply', ih, timerMap_apply, pow_succ]
      ring

theorem timer_collapse (g : ℝ) (hg0 : 0 ≤ g) (hg2 : g < 2) (b : ℝ) :
    Tendsto (fun n => (timerMap g)^[n] b) atTop (nhds 0) := by
  have h0 : 0 ≤ g / 2 := by linarith
  have hlt : g / 2 < 1 := by linarith
  have hpow : Tendsto (fun n => (g / 2) ^ n) atTop (nhds 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one h0 hlt
  simpa only [timer_iterate_eq, zero_mul] using hpow.mul_const b

theorem timer_diverges (g : ℝ) (hg : 2 < g) (b : ℝ) (hb : 0 < b) :
    Tendsto (fun n => (timerMap g)^[n] b) atTop atTop := by
  have h1 : (1 : ℝ) < g / 2 := by linarith
  have hpow : Tendsto (fun n => (g / 2) ^ n) atTop atTop :=
    tendsto_pow_atTop_atTop_of_one_lt h1
  simpa only [timer_iterate_eq] using hpow.atTop_mul_const hb

theorem contraction_iterate_error {f : ℝ → ℝ} {q : ℝ} (_hq : 0 ≤ q)
    (hf : ∀ x y, |f x - f y| ≤ q * |x - y|) :
    ∀ (n : Nat) (x y : ℝ), |f^[n] x - f^[n] y| ≤ q ^ n * |x - y| := by
  intro n
  induction n with
  | zero => intro x y; simp
  | succ n ih =>
      intro x y
      rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
      calc |f (f^[n] x) - f (f^[n] y)| ≤ q * |f^[n] x - f^[n] y| := hf _ _
        _ ≤ q * (q ^ n * |x - y|) := by gcongr; exact ih x y
        _ = q ^ (n + 1) * |x - y| := by rw [pow_succ]; ring

theorem contraction_at_fixedPoint {f : ℝ → ℝ} {q : ℝ} (hq : 0 ≤ q)
    (hf : ∀ x y, |f x - f y| ≤ q * |x - y|) {x : ℝ} (hx : f x = x) :
    ∀ (n : Nat) (y : ℝ), |f^[n] y - x| ≤ q ^ n * |y - x| := by
  intro n y
  have hxn : f^[n] x = x := Function.iterate_fixed hx n
  have h := contraction_iterate_error hq hf n y x
  rwa [hxn] at h

theorem contraction_fixed_unique {f : ℝ → ℝ} {q : ℝ} (_hq0 : 0 ≤ q) (hq1 : q < 1)
    (hf : ∀ x y, |f x - f y| ≤ q * |x - y|) {x y : ℝ}
    (hx : f x = x) (hy : f y = y) : x = y := by
  have h : |x - y| ≤ q * |x - y| := by
    have h' := hf x y
    rwa [hx, hy] at h'
  by_contra hne
  have hpos : 0 < |x - y| := abs_pos.mpr (sub_ne_zero.mpr hne)
  have hlt : q * |x - y| < 1 * |x - y| := mul_lt_mul_of_pos_right hq1 hpos
  linarith

theorem adder_contraction (Δ : ℝ) :
    ∀ x y, |adderMap Δ x - adderMap Δ y| ≤ (1 / 2) * |x - y| := by
  intro x y
  have h : adderMap Δ x - adderMap Δ y = (x - y) / 2 := by
    simp only [adderMap_apply]
    ring
  rw [h]
  have h2 : |(x - y) / 2| = (1 / 2) * |x - y| := by
    rw [div_eq_mul_inv, abs_mul]
    have h2inv : |(2 : ℝ)⁻¹| = (1 / 2 : ℝ) := by
      rw [abs_of_pos (by norm_num : (0 : ℝ) < (2 : ℝ)⁻¹)]
      norm_num
    rw [h2inv]
    ring
  rw [h2]

theorem sizer_contraction (S : ℝ) :
    ∀ x y, |sizerMap S x - sizerMap S y| ≤ (0 : ℝ) * |x - y| := by
  intro x y
  simp [sizerMap]

structure AffineMap where
  slope : ℝ
  intercept : ℝ

def AffineMap.toFun (f : AffineMap) (x : ℝ) : ℝ := f.slope * x + f.intercept

def AffineMap.comp (g f : AffineMap) : AffineMap :=
  ⟨g.slope * f.slope, g.slope * f.intercept + g.intercept⟩

theorem AffineMap.slope_comp (g f : AffineMap) :
    (g.comp f).slope = g.slope * f.slope := rfl

theorem AffineMap.toFun_comp (g f : AffineMap) (x : ℝ) :
    (g.comp f).toFun x = g.toFun (f.toFun x) := by
  simp only [AffineMap.toFun, AffineMap.comp]
  ring

theorem sizer_theorem (g f : AffineMap) (h : f.slope = 0 ∨ g.slope = 0) :
    (g.comp f).slope = 0 := by
  rcases h with h | h <;> simp [AffineMap.comp, h]

theorem multistage_sizer_theorem (h₁ h₂ h₃ : AffineMap)
    (h : h₁.slope = 0 ∨ h₂.slope = 0 ∨ h₃.slope = 0) :
    ((h₃.comp h₂).comp h₁).slope = 0 := by
  rcases h with h | h | h
  · exact sizer_theorem (h₃.comp h₂) h₁ (Or.inl h)
  · have h23 : (h₃.comp h₂).slope = 0 := sizer_theorem h₃ h₂ (Or.inl h)
    exact sizer_theorem (h₃.comp h₂) h₁ (Or.inr h23)
  · have h23 : (h₃.comp h₂).slope = 0 := sizer_theorem h₃ h₂ (Or.inr h)
    exact sizer_theorem (h₃.comp h₂) h₁ (Or.inr h23)

noncomputable def sizerAffine (S : ℝ) : AffineMap := ⟨0, S / 2⟩
noncomputable def adderAffine (Δ : ℝ) : AffineMap := ⟨1 / 2, Δ / 2⟩
noncomputable def timerAffine (g : ℝ) : AffineMap := ⟨g / 2, 0⟩

theorem sizerAffine_slope (S : ℝ) : (sizerAffine S).slope = 0 := rfl
theorem adderAffine_slope (Δ : ℝ) : (adderAffine Δ).slope = 1 / 2 := rfl
theorem timerAffine_slope (g : ℝ) : (timerAffine g).slope = g / 2 := rfl

theorem sizerAffine_toFun (S : ℝ) : (sizerAffine S).toFun = sizerMap S := by
  funext b; simp [AffineMap.toFun, sizerAffine, sizerMap]

theorem adderAffine_toFun (Δ : ℝ) : (adderAffine Δ).toFun = adderMap Δ := by
  funext b; simp [AffineMap.toFun, adderAffine, adderMap]; ring

theorem timerAffine_toFun (g : ℝ) : (timerAffine g).toFun = timerMap g := by
  funext b; simp [AffineMap.toFun, timerAffine, timerMap]; ring

end CellSize
