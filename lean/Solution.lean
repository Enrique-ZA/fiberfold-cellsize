import CellSize

namespace CellSizeChallenge.SizeControl

open Filter


noncomputable def sizerMap (S : ℝ) : ℝ → ℝ := fun _ => S / 2


noncomputable def adderMap (Δ : ℝ) : ℝ → ℝ := fun b => (b + Δ) / 2


noncomputable def timerMap (g : ℝ) : ℝ → ℝ := fun b => g * b / 2


theorem sizerMap_apply (S b : ℝ) : sizerMap S b = S / 2 := by exact @CellSize.sizerMap_apply S b

theorem adderMap_apply (Δ b : ℝ) : adderMap Δ b = (b + Δ) / 2 := by exact @CellSize.adderMap_apply Δ b

theorem timerMap_apply (g b : ℝ) : timerMap g b = g * b / 2 := by exact @CellSize.timerMap_apply g b

theorem sizer_fixed (S : ℝ) : sizerMap S (S / 2) = S / 2 := by exact @CellSize.sizer_fixed S

theorem sizer_one_step (S b : ℝ) : sizerMap S b = S / 2 := by exact @CellSize.sizer_one_step S b

theorem sizer_iterate_eq (S : ℝ) (n : Nat) (hn : 0 < n) (b : ℝ) :
    (sizerMap S)^[n] b = S / 2 := by exact @CellSize.sizer_iterate_eq S n hn b

theorem adder_fixed (Δ : ℝ) : adderMap Δ Δ = Δ := by exact @CellSize.adder_fixed Δ

theorem adder_error (Δ b : ℝ) : adderMap Δ b - Δ = (b - Δ) / 2 := by exact @CellSize.adder_error Δ b

theorem adder_iterate_error (Δ : ℝ) (n : Nat) (b : ℝ) :
    (adderMap Δ)^[n] b - Δ = (b - Δ) / 2 ^ n := by exact @CellSize.adder_iterate_error Δ n b

theorem adder_iterate_error' (Δ : ℝ) (n : Nat) (b : ℝ) :
    (adderMap Δ)^[n] b - Δ = (b - Δ) * (1 / 2 : ℝ) ^ n := by exact @CellSize.adder_iterate_error' Δ n b

theorem adder_tendsto (Δ b : ℝ) :
    Tendsto (fun n => (adderMap Δ)^[n] b) atTop (nhds Δ) := by exact @CellSize.adder_tendsto Δ b

theorem timer_fixed_iff (g b : ℝ) : timerMap g b = b ↔ (g - 2) * b = 0 := by exact @CellSize.timer_fixed_iff g b

theorem timer_no_homeostasis (g : ℝ) (hg : g ≠ 2) (b : ℝ) (hb : b ≠ 0) :
    timerMap g b ≠ b := by exact @CellSize.timer_no_homeostasis g hg b hb

theorem timer_critical (b : ℝ) : timerMap 2 b = b := by exact @CellSize.timer_critical b

theorem timer_iterate_eq (g : ℝ) (n : Nat) (b : ℝ) :
    (timerMap g)^[n] b = (g / 2) ^ n * b := by exact @CellSize.timer_iterate_eq g n b

theorem timer_collapse (g : ℝ) (hg0 : 0 ≤ g) (hg2 : g < 2) (b : ℝ) :
    Tendsto (fun n => (timerMap g)^[n] b) atTop (nhds 0) := by exact @CellSize.timer_collapse g hg0 hg2 b

theorem timer_diverges (g : ℝ) (hg : 2 < g) (b : ℝ) (hb : 0 < b) :
    Tendsto (fun n => (timerMap g)^[n] b) atTop atTop := by exact @CellSize.timer_diverges g hg b hb

theorem contraction_iterate_error {f : ℝ → ℝ} {q : ℝ} (_hq : 0 ≤ q)
    (hf : ∀ x y, |f x - f y| ≤ q * |x - y|) :
    ∀ (n : Nat) (x y : ℝ), |f^[n] x - f^[n] y| ≤ q ^ n * |x - y| := by exact @CellSize.contraction_iterate_error f q _hq hf

theorem contraction_at_fixedPoint {f : ℝ → ℝ} {q : ℝ} (hq : 0 ≤ q)
    (hf : ∀ x y, |f x - f y| ≤ q * |x - y|) {x : ℝ} (hx : f x = x) :
    ∀ (n : Nat) (y : ℝ), |f^[n] y - x| ≤ q ^ n * |y - x| := by exact @CellSize.contraction_at_fixedPoint f q hq hf x hx

theorem contraction_fixed_unique {f : ℝ → ℝ} {q : ℝ} (_hq0 : 0 ≤ q) (hq1 : q < 1)
    (hf : ∀ x y, |f x - f y| ≤ q * |x - y|) {x y : ℝ}
    (hx : f x = x) (hy : f y = y) : x = y := by exact @CellSize.contraction_fixed_unique f q _hq0 hq1 hf x y hx hy

theorem adder_contraction (Δ : ℝ) :
    ∀ x y, |adderMap Δ x - adderMap Δ y| ≤ (1 / 2) * |x - y| := by exact @CellSize.adder_contraction Δ

theorem sizer_contraction (S : ℝ) :
    ∀ x y, |sizerMap S x - sizerMap S y| ≤ (0 : ℝ) * |x - y| := by exact @CellSize.sizer_contraction S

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


end CellSizeChallenge.SizeControl

namespace CellSizeChallenge.Readout

theorem pure_size_readout_sizer (s : ℝ → ℝ → ℝ) (F : ℝ → ℝ)
    (cStar sStar : ℝ) (T : ℝ → ℝ) (hF : Function.Injective F)
    (hs : F sStar = cStar) (hT : ∀ b, F (s b (T b)) = cStar) :
    ∀ b, s b (T b) = sStar := by exact @CellSize.pure_size_readout_sizer s F cStar sStar T hF hs hT

theorem size_independent_readout_timer (g : ℝ → ℝ) (cStar : ℝ) (T : ℝ → ℝ)
    (hT : ∀ b, g (T b) = cStar)
    (huniq : ∀ t₁ t₂, g t₁ = cStar → g t₂ = cStar → t₁ = t₂) :
    ∀ b b', T b = T b' := by exact @CellSize.size_independent_readout_timer g cStar T hT huniq

theorem homogeneous_growth_return_map (s : ℝ → ℝ → ℝ)
    (hhom : ∀ b t, s b t = b * s 1 t) (τ b : ℝ) :
    s b τ / 2 = (s 1 τ / 2) * b := by exact @CellSize.homogeneous_growth_return_map s hhom τ b

theorem template_surplus_law (A k cStar : ℝ) (hk : k < cStar) (V : ℝ)
    (hV : V ≠ 0) :
    A / V + k = cStar ↔ V = A / (cStar - k) := by exact @CellSize.template_surplus_law A k cStar hk V hV

theorem template_surplus_strictMono (A₁ A₂ k cStar : ℝ) (hk : k < cStar)
    (hA : A₁ < A₂) :
    A₁ / (cStar - k) < A₂ / (cStar - k) := by exact @CellSize.template_surplus_strictMono A₁ A₂ k cStar hk hA

theorem template_doubling (A k cStar : ℝ) :
    (2 * A) / (cStar - k) = 2 * (A / (cStar - k)) := by exact @CellSize.template_doubling A k cStar

theorem no_template_readout_constant (k : ℝ) :
    ∀ V : ℝ, V ≠ 0 → (0 : ℝ) / V + k = k := by exact @CellSize.no_template_readout_constant k

theorem dna_yardstick (κ S cStar : ℝ) :
    κ * S / cStar = (κ / cStar) * S := by exact @CellSize.dna_yardstick κ S cStar

theorem dna_doubling_doubles_target (κ S cStar : ℝ) :
    κ * (2 * S) / cStar = 2 * (κ * S / cStar) := by exact @CellSize.dna_doubling_doubles_target κ S cStar

theorem adder_added_size (N₀ k NStar V₀ V : ℝ) (hk : k ≠ 0)
    (h : N₀ + k * (V - V₀) = NStar) :
    V - V₀ = (NStar - N₀) / k := by exact @CellSize.adder_added_size N₀ k NStar V₀ V hk h

theorem adder_return_map (V₀ Δ : ℝ) :
    (V₀ + Δ) / 2 = (V₀ + Δ) / 2 := by exact @CellSize.adder_return_map V₀ Δ

theorem reference_return_map (β k NStar V : ℝ) (hk : k ≠ 0) :
    (V + (NStar - β * V) / k) / 2 =
      ((1 - β / k) / 2) * V + NStar / (2 * k) := by exact @CellSize.reference_return_map β k NStar V hk

theorem reference_slope_adder (k : ℝ) (_hk : k ≠ 0) :
    (1 - 0 / k) / 2 = (1 / 2 : ℝ) := by exact @CellSize.reference_slope_adder k _hk

theorem reference_slope_sizer (k : ℝ) (hk : k ≠ 0) :
    (1 - k / k) / 2 = 0 := by exact @CellSize.reference_slope_sizer k hk

end CellSizeChallenge.Readout

namespace CellSizeChallenge.Local

inductive Path {V : Type} (E : V → V → Prop) : Nat → V → V → Prop
  | nil (a : V) : Path E 0 a a
  | cons {n : Nat} {a b c : V} : Path E n a b → E b c → Path E (n + 1) a c


def Ball {V : Type} (E : V → V → Prop) (v : V) (r : Nat) : Set V :=
  {u | ∃ n, n ≤ r ∧ Path E n v u}


theorem Ball.mono {V : Type} {E : V → V → Prop} {v u : V} {r r' : Nat}
    (h : r ≤ r') : u ∈ Ball E v r → u ∈ Ball E v r' := by
  rintro ⟨n, hn, hp⟩
  exact ⟨n, le_trans hn h, hp⟩


theorem Ball.self {V : Type} (E : V → V → Prop) (v : V) (r : Nat) :
    v ∈ Ball E v r :=
  ⟨0, Nat.zero_le r, Path.nil v⟩


def LocalAt {V S : Type} (E : V → V → Prop) (r : Nat) (v : V)
    (F : (V → S) → S) : Prop :=
  ∀ s s', (∀ u, u ∈ Ball E v r → s u = s' u) → F s = F s'


theorem local_rule_blind_to_outside {V S : Type} {E : V → V → Prop} {r : Nat}
    {v w : V} (hw : w ∉ Ball E v r) (F : (V → S) → S)
    (hF : LocalAt E r v F) (s s' : V → S)
    (h : ∀ u, u ≠ w → s u = s' u) : F s = F s' := by
  apply hF
  intro u hu
  exact h u (by rintro rfl; exact hw hu)


theorem local_rule_congruence {V S : Type} {E : V → V → Prop} {r : Nat}
    {v : V} {F : (V → S) → S} (hF : LocalAt E r v F) {s s' : V → S}
    (h : ∀ u, u ∈ Ball E v r → s u = s' u) : F s = F s' :=
  hF s s' h


end CellSizeChallenge.Local

namespace CellSizeChallenge.SubQ

open Filter


theorem concentration_scale_invariant (V N c lam : ℝ) (hlam : 0 < lam) :
    (N ≥ c * V ↔ lam * N ≥ c * (lam * V)) := by exact @CellSize.SubQ.concentration_scale_invariant V N c lam hlam

theorem fixed_count_scales (V Nstar lam : ℝ) (hlam : 0 < lam) :
    (Nstar ≥ lam * V ↔ Nstar / lam ≥ V) := by exact @CellSize.SubQ.fixed_count_scales V Nstar lam hlam

theorem titration_setpoint (a c S V : ℝ) (h : c < a) :
    (a * V - S = c * V ↔ V = S / (a - c)) := by exact @CellSize.SubQ.titration_setpoint a c S V h

theorem titration_zero_c (a S : ℝ) (_ha : a ≠ 0) :
    S / (a - 0) = S / a := by exact @CellSize.SubQ.titration_zero_c a S _ha

theorem titration_strictMono_sites (a c S₁ S₂ : ℝ) (h : c < a) (hS : S₁ < S₂) :
    S₁ / (a - c) < S₂ / (a - c) := by exact @CellSize.SubQ.titration_strictMono_sites a c S₁ S₂ h hS

theorem titration_ploidy (a c S : ℝ) :
    (2 * S) / (a - c) = 2 * (S / (a - c)) := by exact @CellSize.SubQ.titration_ploidy a c S

theorem titration_strictMono_critical (a c₁ c₂ S : ℝ) (hS : 0 < S)
    (hc₂ : c₂ < a) (h : c₁ < c₂) :
    S / (a - c₁) < S / (a - c₂) := by exact @CellSize.SubQ.titration_strictMono_critical a c₁ c₂ S hS hc₂ h

theorem titration_strictAnti_production (a₁ a₂ c S : ℝ) (hc : c < a₂)
    (h : a₂ < a₁) (hS : 0 < S) :
    S / (a₁ - c) < S / (a₂ - c) := by exact @CellSize.SubQ.titration_strictAnti_production a₁ a₂ c S hc h hS

noncomputable def adderMap (Δ V : ℝ) : ℝ := (V + Δ) / 2


theorem adder_fixed (Δ : ℝ) : adderMap Δ Δ = Δ := by exact @CellSize.SubQ.adder_fixed Δ

theorem adder_error_halves (Δ V : ℝ) :
    adderMap Δ V - Δ = (V - Δ) / 2 := by exact @CellSize.SubQ.adder_error_halves Δ V

theorem adder_error_iterate (Δ V : ℝ) (n : ℕ) :
    (adderMap Δ)^[n] V - Δ = (V - Δ) / 2 ^ n := by exact @CellSize.SubQ.adder_error_iterate Δ V n

theorem adder_orbit (Δ V : ℝ) (n : ℕ) :
    (adderMap Δ)^[n] V = Δ + (V - Δ) / 2 ^ n := by exact @CellSize.SubQ.adder_orbit Δ V n

theorem adder_tendsto (Δ V : ℝ) :
    Tendsto (fun n : ℕ => (adderMap Δ)^[n] V) atTop (nhds Δ) := by exact @CellSize.SubQ.adder_tendsto Δ V

noncomputable def sizerMap (Vs : ℝ) (_V : ℝ) : ℝ := Vs / 2


theorem sizer_one_step (Vs V : ℝ) : sizerMap Vs V = Vs / 2 := by exact @CellSize.SubQ.sizer_one_step Vs V

theorem sizer_iterate_succ (Vs V : ℝ) (n : ℕ) :
    (sizerMap Vs)^[n + 1] V = Vs / 2 := by exact @CellSize.SubQ.sizer_iterate_succ Vs V n

noncomputable def timerMap (g V : ℝ) : ℝ := g * V / 2


theorem timerMap_eq (g V : ℝ) : timerMap g V = (g / 2) * V := by exact @CellSize.SubQ.timerMap_eq g V

theorem timer_neutral (V : ℝ) : timerMap 2 V = V := by exact @CellSize.SubQ.timer_neutral V

theorem timer_expands (g V : ℝ) (hg : 2 < g) (hV : 0 < V) :
    V < timerMap g V := by exact @CellSize.SubQ.timer_expands g V hg hV

theorem timer_iterate (g V : ℝ) (n : ℕ) :
    (timerMap g)^[n] V = (g / 2) ^ n * V := by exact @CellSize.SubQ.timer_iterate g V n

noncomputable def asymAdderMap (p Δ V : ℝ) : ℝ := p * (V + Δ)


theorem asymAdder_fixed (p Δ : ℝ) (hp : p ≠ 1) :
    asymAdderMap p Δ (p * Δ / (1 - p)) = p * Δ / (1 - p) := by exact @CellSize.SubQ.asymAdder_fixed p Δ hp

theorem asymAdder_error (p Δ V : ℝ) (hp : p ≠ 1) :
    asymAdderMap p Δ V - p * Δ / (1 - p) =
      p * (V - p * Δ / (1 - p)) := by exact @CellSize.SubQ.asymAdder_error p Δ V hp

theorem asymAdder_error_iterate (p Δ V : ℝ) (hp : p ≠ 1) (n : ℕ) :
    (asymAdderMap p Δ)^[n] V - p * Δ / (1 - p) =
      p ^ n * (V - p * Δ / (1 - p)) := by exact @CellSize.SubQ.asymAdder_error_iterate p Δ V hp n

noncomputable def quadMap (C W : ℝ) : ℝ := (W + C) / 4


theorem quad_fixed (C : ℝ) : quadMap C (C / 3) = C / 3 := by exact @CellSize.SubQ.quad_fixed C

theorem quad_error (C W : ℝ) :
    quadMap C W - C / 3 = (W - C / 3) / 4 := by exact @CellSize.SubQ.quad_error C W

theorem quad_error_iterate (C W : ℝ) (n : ℕ) :
    (quadMap C)^[n] W - C / 3 = (W - C / 3) / 4 ^ n := by exact @CellSize.SubQ.quad_error_iterate C W n

theorem growth_law (N k : ℝ) (hN : 0 < N) (hk : 0 < k) :
    StrictMono (fun μ : ℝ => μ * N / k) := by exact @CellSize.SubQ.growth_law N k hN hk

theorem titration_growth_law (k c S μ₁ μ₂ : ℝ) (hk : 0 < k)
    (hμ₁ : 0 < μ₁) (_hμ₂ : 0 < μ₂) (hμ : μ₁ < μ₂)
    (hc : c < k * Real.log 2 / μ₂) (hS : 0 < S) :
    S / (k * Real.log 2 / μ₁ - c) < S / (k * Real.log 2 / μ₂ - c) := by exact @CellSize.SubQ.titration_growth_law k c S μ₁ μ₂ hk hμ₁ _hμ₂ hμ hc hS

theorem adder_stationary_variance (w s : ℝ) (h : w = w / 4 + s / 4) :
    w = s / 3 := by exact @CellSize.SubQ.adder_stationary_variance w s h

theorem geometric_sensor (T γ : ℝ) (hγ : γ ≠ 0) (hT : 0 ≤ T) :
    (T ^ (1 / γ)) ^ γ = T := by exact @CellSize.SubQ.geometric_sensor T γ hγ hT

def adderStep (Δ V : ℕ) : ℕ := (V + Δ) / 2


theorem adderStep_ge (Δ V : ℕ) (h : Δ ≤ V) : Δ ≤ adderStep Δ V := by exact @CellSize.SubQ.adderStep_ge Δ V h

theorem adderStep_le (Δ V : ℕ) (h : Δ ≤ V) : adderStep Δ V ≤ V := by exact @CellSize.SubQ.adderStep_le Δ V h

theorem adderStep_sub (Δ V : ℕ) (h : Δ ≤ V) : adderStep Δ V - Δ = (V - Δ) / 2 := by exact @CellSize.SubQ.adderStep_sub Δ V h

theorem adderStep_error (Δ V : ℕ) (h : Δ ≤ V) (n : ℕ) :
    Δ ≤ (adderStep Δ)^[n] V ∧ (adderStep Δ)^[n] V - Δ = (V - Δ) / 2 ^ n := by exact @CellSize.SubQ.adderStep_error Δ V h n

theorem adderStep_stabilizes (Δ V : ℕ) (h : Δ ≤ V) :
    ∃ n, (adderStep Δ)^[n] V = Δ := by exact @CellSize.SubQ.adderStep_stabilizes Δ V h

noncomputable def powAdderMap (n : ℕ) (C W : ℝ) : ℝ := (W + C) / 2 ^ n


theorem powAdder_fixed (n : ℕ) (hn : 1 ≤ n) (C : ℝ) :
    powAdderMap n C (C / (2 ^ n - 1)) = C / (2 ^ n - 1) := by exact @CellSize.SubQ.powAdder_fixed n hn C

theorem powAdder_error (n : ℕ) (hn : 1 ≤ n) (C W : ℝ) :
    powAdderMap n C W - C / (2 ^ n - 1) =
      (W - C / (2 ^ n - 1)) / 2 ^ n := by exact @CellSize.SubQ.powAdder_error n hn C W

theorem powAdder_error_iterate (n : ℕ) (hn : 1 ≤ n) (C W : ℝ) (k : ℕ) :
    (powAdderMap n C)^[k] W - C / (2 ^ n - 1) =
      (W - C / (2 ^ n - 1)) / (2 ^ n) ^ k := by exact @CellSize.SubQ.powAdder_error_iterate n hn C W k

end CellSizeChallenge.SubQ

namespace CellSizeChallenge.Checks

open CellSizeChallenge.SubQ

theorem adder_increment_half_threshold (mu Nstar k Vd Vb : ℝ) (hk : k ≠ 0)
    (hmu : mu ≠ 0) (h : (k / mu) * (Vd - Vb) = Nstar / 2) :
    Vd - Vb = mu * Nstar / (2 * k) := by exact @CellSize.Checks.adder_increment_half_threshold mu Nstar k Vd Vb hk hmu h

theorem static_reference_multiplier (beta k cStar V : ℝ) :
    (beta * V / (cStar - k)) / 2 = (beta / (2 * (cStar - k))) * V := by exact @CellSize.Checks.static_reference_multiplier beta k cStar V

theorem static_and_return_multipliers_not_identical :
    (1 : ℝ) / (2 * (5 - 2)) ≠ (1 - 1 / 2) / 2 := by exact @CellSize.Checks.static_and_return_multipliers_not_identical 

theorem asymAdder_half_eq_adder (Delta V : ℝ) :
    asymAdderMap (1 / 2) Delta V = adderMap Delta V := by exact @CellSize.Checks.asymAdder_half_eq_adder Delta V

theorem adder_fixed_point_is_Delta (Delta : ℝ) : adderMap Delta Delta = Delta := by exact @CellSize.Checks.adder_fixed_point_is_Delta Delta

theorem template_linear_reference (S0 sigma a c V : ℝ) (hV : V ≠ 0)
    (hden : a - c - sigma ≠ 0) (h : (S0 + sigma * V) / V = a - c) :
    V = S0 / (a - c - sigma) := by exact @CellSize.Checks.template_linear_reference S0 sigma a c V hV hden h

theorem template_linear_marginal (sigma a c V : ℝ) (hV : V ≠ 0)
    (h : sigma * V / V = a - c) : sigma = a - c := by exact @CellSize.Checks.template_linear_marginal sigma a c V hV h

theorem powAdder_fixed_real (alpha C : ℝ) (halpha : 0 < alpha) (hC : 0 < C) :
    let V : ℝ := (C / ((2 : ℝ) ^ alpha - 1)) ^ (1 / alpha)
    ((V ^ alpha + C) ^ (1 / alpha)) / 2 = V := by exact @CellSize.Checks.powAdder_fixed_real alpha C halpha hC

theorem amir_value_at_v0 (nu v0 : ℝ) (hv0 : 0 < v0) :
    2 * v0 ^ (1 - nu) * v0 ^ nu = 2 * v0 := by exact @CellSize.Checks.amir_value_at_v0 nu v0 hv0

theorem amir_deriv_at_v0 (nu v0 : ℝ) (hv0 : 0 < v0) :
    HasDerivAt (fun v : ℝ => 2 * v ^ (1 - nu) * v0 ^ nu) (2 * (1 - nu)) v0 := by exact @CellSize.Checks.amir_deriv_at_v0 nu v0 hv0

theorem powAdder_deriv_real (alpha C : ℝ) (halpha : 0 < alpha) (hC : 0 < C) :
    let V : ℝ := (C / ((2 : ℝ) ^ alpha - 1)) ^ (1 / alpha)
    HasDerivAt (fun V : ℝ => ((V ^ alpha + C) ^ (1 / alpha)) / 2) (2 ^ (-alpha)) V := by exact @CellSize.Checks.powAdder_deriv_real alpha C halpha hC


end CellSizeChallenge.Checks


namespace CellSizeChallenge.Closure

open CellSizeChallenge.SubQ

noncomputable def lineageCDF (vd v : ℝ) : ℝ := 1 - Real.log (vd / v) / Real.log 2


structure CAState where
  template : ℕ
  accumulator : ℕ
  volume : ℕ


def CAStep (k : ℕ) (s : CAState) : CAState :=
  ⟨s.template, s.accumulator + k, s.volume + 1⟩


def thresholdSignal (S k c V : ℤ) : ℤ := S + k * V - c * V

theorem inferred_c_eq (a S V c : ℝ) (hV : V ≠ 0) (h : a * V - S = c * V) :
    c = a - S / V := by exact @CellSize.Closure.inferred_c_eq a S V c hV h

theorem c_sensitivity (a S V1 V2 : ℝ) (h1 : V1 ≠ 0) (h2 : V2 ≠ 0) :
    (a - S / V1) - (a - S / V2) = S * (V1 - V2) / (V1 * V2) := by exact @CellSize.Closure.c_sensitivity a S V1 V2 h1 h2

theorem geometric_deriv (γ T : ℝ) (hT : 0 < T) (_hγ : γ ≠ 0) :
    HasDerivAt (fun T : ℝ => T ^ (1 / γ)) ((1 / γ) * T ^ (1 / γ - 1)) T := by exact @CellSize.Closure.geometric_deriv γ T hT _hγ

theorem geometric_elasticity (γ T : ℝ) (hT : 0 < T) (_hγ : γ ≠ 0) :
    T * ((1 / γ) * T ^ (1 / γ - 1)) = (1 / γ) * T ^ (1 / γ) := by exact @CellSize.Closure.geometric_elasticity γ T hT _hγ

theorem geometric_strictMono (γ T1 T2 : ℝ) (hγ : 0 < γ) (h1 : 0 < T1) (h : T1 < T2) :
    T1 ^ (1 / γ) < T2 ^ (1 / γ) := by exact @CellSize.Closure.geometric_strictMono γ T1 T2 hγ h1 h

theorem tissue_setpoint (a c m S V : ℝ) (h : c + m < a) :
    (a * V - S = (c + m) * V ↔ V = S / (a - (c + m))) := by exact @CellSize.Closure.tissue_setpoint a c m S V h

theorem tissue_threshold_strictMono (a c S m1 m2 : ℝ) (h2 : c + m2 < a)
    (hm : m1 < m2) (hS : 0 < S) :
    S / (a - (c + m1)) < S / (a - (c + m2)) := by exact @CellSize.Closure.tissue_threshold_strictMono a c S m1 m2 h2 hm hS

theorem tissue_deriv (a c S m : ℝ) (h : c + m < a) :
    HasDerivAt (fun m : ℝ => S / (a - c - m)) (S / (a - c - m) ^ 2) m := by exact @CellSize.Closure.tissue_deriv a c S m h

theorem stationary_variance (q s w : ℝ) (hq : q ≠ 1) (h : w = q * w + s) :
    w = s / (1 - q) := by exact @CellSize.Closure.stationary_variance q s w hq h

theorem quadratic_noise_variance (q m w : ℝ) (hq : q ≠ 1)
    (h : w = q * w + q * m ^ 2) :
    w = q * m ^ 2 / (1 - q) := by exact @CellSize.Closure.quadratic_noise_variance q m w hq h

theorem multiplicative_noise_contraction (η Δ : ℝ) (hη : |η| ≤ 1) :
    ∀ x y, |(η * (x + Δ)) / 2 - (η * (y + Δ)) / 2| ≤ (1 / 2) * |x - y| := by exact @CellSize.Closure.multiplicative_noise_contraction η Δ hη

theorem uniform_sq_integral : (∫ θ in (0 : ℝ)..1, θ ^ 2) = 1 / 3 := by exact @CellSize.Closure.uniform_sq_integral 

theorem uniform_variance : (1 / 3 : ℝ) - (1 / 2) ^ 2 = 1 / 12 := by exact @CellSize.Closure.uniform_variance 

theorem uniform_mean_integral : (∫ θ in (0 : ℝ)..1, θ) = 1 / 2 := by exact @CellSize.Closure.uniform_mean_integral 

theorem lineage_moment_identity (lα bα dα hα logh α : ℝ) (hα0 : α ≠ 0)
    (hlog : logh ≠ 0) (hstat : bα = hα * dα)
    (hmom : lα = - (dα - bα) / (α * logh)) :
    lα = ((hα - 1) / (α * logh)) * dα := by exact @CellSize.Closure.lineage_moment_identity lα bα dα hα logh α hα0 hlog hstat hmom

theorem lineage_mean_symmetric (l b d : ℝ) (hstat : b = (1 / 2) * d)
    (hmom : l = - (d - b) / (1 * Real.log (1 / 2))) :
    l = b / Real.log 2 := by exact @CellSize.Closure.lineage_mean_symmetric l b d hstat hmom

theorem lineage_log_variance_symmetric (varB : ℝ) :
    varB + (Real.log 2) ^ 2 *
      ((∫ θ in (0 : ℝ)..1, θ ^ 2) - (∫ θ in (0 : ℝ)..1, θ) ^ 2) =
      varB + (Real.log 2) ^ 2 / 12 := by exact @CellSize.Closure.lineage_log_variance_symmetric varB

theorem lineageCDF_at_half (vd : ℝ) (hd : 0 < vd) : lineageCDF vd (vd / 2) = 0 := by exact @CellSize.Closure.lineageCDF_at_half vd hd

theorem lineageCDF_at_self (vd : ℝ) (hd : 0 < vd) : lineageCDF vd vd = 1 := by exact @CellSize.Closure.lineageCDF_at_self vd hd

theorem lineageCDF_hasDerivAt (vd v : ℝ) (hd : 0 < vd) (hv : 0 < v) :
    HasDerivAt (lineageCDF vd) (1 / (v * Real.log 2)) v := by exact @CellSize.Closure.lineageCDF_hasDerivAt vd v hd hv

theorem lineageCDF_strictMono (vd : ℝ) (hd : 0 < vd) :
    StrictMonoOn (lineageCDF vd) (Set.Ioi 0) := by exact @CellSize.Closure.lineageCDF_strictMono vd hd

theorem kernel_density_normalized (ph : ℝ → ℝ) (L : ℝ) (hL : L ≠ 0)
    (hint : (∫ z in (0 : ℝ)..1, ph z * Real.log z) = L) :
    (∫ z in (0 : ℝ)..1, ph z * Real.log z / L) = 1 := by exact @CellSize.Closure.kernel_density_normalized ph L hL hint

theorem kernel_density_nonneg (ph : ℝ → ℝ) (L z : ℝ) (hph : 0 ≤ ph z) (hL : L < 0)
    (hz0 : 0 < z) (hz1 : z ≤ 1) : 0 ≤ ph z * Real.log z / L := by exact @CellSize.Closure.kernel_density_nonneg ph L z hph hL hz0 hz1

theorem kernel_inner_moment (z α : ℝ) (hz : 0 < z) (hz1 : z ≠ 1) (hα : α ≠ 0) :
    (∫ θ in (0 : ℝ)..1, z ^ (α * θ)) = (z ^ α - 1) / (α * Real.log z) := by exact @CellSize.Closure.kernel_inner_moment z α hz hz1 hα

theorem lineageCDF_mixture_strictMono (vd1 vd2 w1 w2 : ℝ) (h1 : 0 < vd1)
    (h2 : 0 < vd2) (hw1 : 0 < w1) (hw2 : 0 < w2) :
    StrictMonoOn (fun v => w1 * lineageCDF vd1 v + w2 * lineageCDF vd2 v) (Set.Ioi 0) := by exact @CellSize.Closure.lineageCDF_mixture_strictMono vd1 vd2 w1 w2 h1 h2 hw1 hw2

theorem mixture_variance (w1 w2 m1 m2 s1 s2 : ℝ) (hw : w1 + w2 = 1) :
    w1 * (s1 + m1 ^ 2) + w2 * (s2 + m2 ^ 2) - (w1 * m1 + w2 * m2) ^ 2 =
      w1 * s1 + w2 * s2 + w1 * w2 * (m1 - m2) ^ 2 := by exact @CellSize.Closure.mixture_variance w1 w2 m1 m2 s1 s2 hw

theorem lineage_log_variance_mixture (w1 w2 d1 d2 : ℝ) (hw : w1 + w2 = 1)
    (_hd1 : 0 < d1) (_hd2 : 0 < d2) :
    w1 * ((Real.log 2) ^ 2 / 12 + (Real.log d1 - Real.log 2 / 2) ^ 2) +
      w2 * ((Real.log 2) ^ 2 / 12 + (Real.log d2 - Real.log 2 / 2) ^ 2) -
      (w1 * (Real.log d1 - Real.log 2 / 2) + w2 * (Real.log d2 - Real.log 2 / 2)) ^ 2 =
      (Real.log 2) ^ 2 / 12 + w1 * w2 * (Real.log d1 - Real.log d2) ^ 2 := by exact @CellSize.Closure.lineage_log_variance_mixture w1 w2 d1 d2 hw _hd1 _hd2

theorem asymAdder_complement_fixed (p Δ : ℝ) (hp : p ≠ 0) :
    asymAdderMap (1 - p) Δ ((1 - p) * Δ / p) = (1 - p) * Δ / p := by exact @CellSize.Closure.asymAdder_complement_fixed p Δ hp

theorem asymAdder_mean_ge (p Δ : ℝ) (hp0 : 0 < p) (hp1 : p < 1) (hΔ : 0 ≤ Δ) :
    Δ ≤ (p * Δ / (1 - p) + (1 - p) * Δ / p) / 2 := by exact @CellSize.Closure.asymAdder_mean_ge p Δ hp0 hp1 hΔ

theorem asym_second_moment_multiplier_lower (p : ℝ) :
    (1 / 4 : ℝ) ≤ (p ^ 2 + (1 - p) ^ 2) / 2 := by exact @CellSize.Closure.asym_second_moment_multiplier_lower p

theorem asym_stationary_second_moment (q Δ S2 : ℝ) (hq : q ≠ 1)
    (h : S2 = q * (S2 + 3 * Δ ^ 2)) :
    S2 = 3 * q * Δ ^ 2 / (1 - q) := by exact @CellSize.Closure.asym_stationary_second_moment q Δ S2 hq h

theorem asym_population_composition (r ΛD ΛM : ℝ) (hr : 0 < r)
    (h : ΛD * r ^ 2 = ΛM) :
    (ΛD * r + ΛM) / (1 + r) = ΛD * r := by exact @CellSize.Closure.asym_population_composition r ΛD ΛM hr h

theorem asym_population_geometric_mean (ΛD ΛM : ℝ) (hD : 0 < ΛD) :
    ΛD * Real.sqrt (ΛM / ΛD) = Real.sqrt (ΛD * ΛM) := by exact @CellSize.Closure.asym_population_geometric_mean ΛD ΛM hD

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

theorem thresholdSignal_nonneg_iff (S k c V : ℤ) :
    0 ≤ thresholdSignal S k c V ↔ c * V ≤ S + k * V := by exact @CellSize.Closure.thresholdSignal_nonneg_iff S k c V

theorem titration_threshold_iff (S k c V : ℕ) (hk : k < c) :
    c * V ≤ S + k * V ↔ (c - k) * V ≤ S := by exact @CellSize.Closure.titration_threshold_iff S k c V hk

theorem titration_threshold_exact (S k c V : ℕ) (hk : k < c)
    (hV : (c - k) * V = S) :
    S + k * V = c * V := by exact @CellSize.Closure.titration_threshold_exact S k c V hk hV

theorem titration_reaches (S k c V0 : ℕ) (hk : k < c) :
    ∃ V, V0 ≤ V ∧ S + k * V ≤ c * V := by exact @CellSize.Closure.titration_reaches S k c V0 hk


end CellSizeChallenge.Closure
