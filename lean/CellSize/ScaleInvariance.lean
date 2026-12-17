import Mathlib

namespace CellSize

theorem pure_size_readout_sizer (s : ℝ → ℝ → ℝ) (F : ℝ → ℝ)
    (cStar sStar : ℝ) (T : ℝ → ℝ) (hF : Function.Injective F)
    (hs : F sStar = cStar) (hT : ∀ b, F (s b (T b)) = cStar) :
    ∀ b, s b (T b) = sStar := by
  intro b
  exact hF (by rw [hT b, hs])

theorem size_independent_readout_timer (g : ℝ → ℝ) (cStar : ℝ) (T : ℝ → ℝ)
    (hT : ∀ b, g (T b) = cStar)
    (huniq : ∀ t₁ t₂, g t₁ = cStar → g t₂ = cStar → t₁ = t₂) :
    ∀ b b', T b = T b' := by
  intro b b'
  exact huniq _ _ (hT b) (hT b')

theorem homogeneous_growth_return_map (s : ℝ → ℝ → ℝ)
    (hhom : ∀ b t, s b t = b * s 1 t) (τ b : ℝ) :
    s b τ / 2 = (s 1 τ / 2) * b := by
  rw [hhom]
  ring

theorem template_surplus_law (A k cStar : ℝ) (hk : k < cStar) (V : ℝ)
    (hV : V ≠ 0) :
    A / V + k = cStar ↔ V = A / (cStar - k) := by
  have hck : cStar - k ≠ 0 := by linarith
  constructor
  · intro h
    have h' : A / V = cStar - k := by linarith
    field_simp at h'
    field_simp
    linarith
  · intro h
    have hA : A ≠ 0 := by
      rintro rfl
      rw [zero_div] at h
      exact hV h
    rw [h]
    field_simp [hck]
    ring

theorem template_surplus_strictMono (A₁ A₂ k cStar : ℝ) (hk : k < cStar)
    (hA : A₁ < A₂) :
    A₁ / (cStar - k) < A₂ / (cStar - k) :=
  div_lt_div_of_pos_right hA (by linarith)

theorem template_doubling (A k cStar : ℝ) :
    (2 * A) / (cStar - k) = 2 * (A / (cStar - k)) := by ring

theorem no_template_readout_constant (k : ℝ) :
    ∀ V : ℝ, V ≠ 0 → (0 : ℝ) / V + k = k := by
  intro V _
  simp

theorem dna_yardstick (κ S cStar : ℝ) :
    κ * S / cStar = (κ / cStar) * S := by ring

theorem dna_doubling_doubles_target (κ S cStar : ℝ) :
    κ * (2 * S) / cStar = 2 * (κ * S / cStar) := by ring

theorem adder_added_size (N₀ k NStar V₀ V : ℝ) (hk : k ≠ 0)
    (h : N₀ + k * (V - V₀) = NStar) :
    V - V₀ = (NStar - N₀) / k := by
  have h' : k * (V - V₀) = NStar - N₀ := by linarith
  exact (eq_div_iff hk).mpr (by rw [mul_comm]; exact h')

theorem adder_return_map (V₀ Δ : ℝ) :
    (V₀ + Δ) / 2 = (V₀ + Δ) / 2 := rfl

theorem reference_return_map (β k NStar V : ℝ) (hk : k ≠ 0) :
    (V + (NStar - β * V) / k) / 2 =
      ((1 - β / k) / 2) * V + NStar / (2 * k) := by
  field_simp
  ring

theorem reference_slope_adder (k : ℝ) (_hk : k ≠ 0) :
    (1 - 0 / k) / 2 = (1 / 2 : ℝ) := by
  norm_num

theorem reference_slope_sizer (k : ℝ) (hk : k ≠ 0) :
    (1 - k / k) / 2 = 0 := by
  rw [div_self hk]
  norm_num

end CellSize
