/-
# Conditional amplification from an additive graph-product inequality

This file does not assert an additive inequality for replacement or zig-zag products.
`AdditiveProduct` records the missing, independently proved graph operation.  In an
application its additive constant `d` would be `c(β)` for a certified cloud bound `β`.
Uniformity of `C` across the desired clouds is a separate mathematical obligation.

Given that interface, the existing lazy Cesàro calculus, rounding and `Amplifier`
iteration suffice.  For `t = 2τ`, the rounded-before-product recurrence is

  `γ ↦ C * (2 * max 12 (48 * γ / t)) + d`.

For `C,d ≥ 0`, `t ≥ 192 C` keeps `Γ = 24 C + 2 d`.  The threshold contains no `d`;
the degree/size condition is still `Q ≥ 2 t (2b)^t`.  Thus a cloud-independent coefficient
would remove the old dependence of walk length on `β`, but would not by itself supply
either a graph product or room on its ports.

`additive_after_calculus_fixed` separately treats product-then-calculus.  At matrix
level its recurrence is `γ ↦ max 12 (48 * (C * γ + d) / t)`.  Rounding back to degree
`Q` costs a further factor two. `AdditiveProduct.postAmplifier` closes this ordering
with degree `Q` and bound `24 + 192d/t`, under the same room and length conditions.
-/
import C2Core.RoundAmplify

namespace C2Core

universe u

/-! ### Exact recurrence arithmetic -/

/-- Without rounding, `t ≥ 96 C` keeps `12 C + 2 d` under the additive-product
recurrence.  This is conditional arithmetic, not a graph-product inequality. -/
theorem additive_fixed {C d t : ℝ} (hC : 0 ≤ C) (hd : 0 ≤ d)
    (ht0 : 0 < t) (ht : 96 * C ≤ t) :
    C * max 12 (48 * (12 * C + 2 * d) / t) + d ≤ 12 * C + 2 * d := by
  rcases le_total (48 * (12 * C + 2 * d) / t) 12 with h | h
  · rw [max_eq_left h]
    linarith
  · rw [max_eq_right h]
    have hΓ : 0 ≤ 12 * C + 2 * d := by positivity
    have hmul := mul_le_mul_of_nonneg_right ht hΓ
    have hhalf : C * (48 * (12 * C + 2 * d) / t) ≤ (12 * C + 2 * d) / 2 := by
      rw [← mul_div_assoc, div_le_iff₀ ht0]
      nlinarith
    linarith

/-- Rounding costs a factor of two: `t ≥ 192 C` keeps `24 C + 2 d`. -/
theorem additive_round_fixed {C d t : ℝ} (hC : 0 ≤ C) (hd : 0 ≤ d)
    (ht0 : 0 < t) (ht : 192 * C ≤ t) :
    C * (2 * max 12 (48 * (24 * C + 2 * d) / t)) + d ≤ 24 * C + 2 * d := by
  have h := additive_fixed (C := 2 * C) (d := d) (t := t)
    (by positivity) hd ht0 (by nlinarith)
  have he : 12 * (2 * C) + 2 * d = 24 * C + 2 * d := by ring
  rw [he] at h
  calc C * (2 * max 12 (48 * (24 * C + 2 * d) / t)) + d
      = (2 * C) * max 12 (48 * (24 * C + 2 * d) / t) + d := by ring
    _ ≤ 24 * C + 2 * d := h

/-- Product followed by lazy Cesàro calculus has a fixed bound at the matrix level.
This statement makes no assertion about graph degree after realisation. -/
theorem additive_after_calculus_fixed {C d t : ℝ} (hC : 0 ≤ C) (hd : 0 ≤ d)
    (ht0 : 0 < t) (ht : 96 * C ≤ t) :
    max 12 (48 * (C * (12 + 96 * d / t) + d) / t) ≤ 12 + 96 * d / t := by
  have hΓ : 0 ≤ 12 + 96 * d / t := by positivity
  have hmul := mul_le_mul_of_nonneg_right ht hΓ
  apply max_le
  · have hratio : 0 ≤ 96 * d / t := by positivity
    linarith
  · rw [div_le_iff₀ ht0]
    have he : (96 * d / t) * t = 96 * d := div_mul_cancel₀ _ ht0.ne'
    nlinarith

/-- Rounding the post-product Cesàro matrix doubles its bound.  The fixed bound
becomes `24 + 192d/t`, with `t ≥ 192 C`. -/
theorem additive_after_round_fixed {C d t : ℝ} (hC : 0 ≤ C) (hd : 0 ≤ d)
    (ht0 : 0 < t) (ht : 192 * C ≤ t) :
    2 * max 12 (48 * (C * (24 + 192 * d / t) + d) / t) ≤ 24 + 192 * d / t := by
  have hΓ : 0 ≤ 24 + 192 * d / t := by positivity
  have hmul := mul_le_mul_of_nonneg_right ht hΓ
  rw [mul_max_of_nonneg _ _ (by norm_num : (0 : ℝ) ≤ 2)]
  apply max_le
  · have hratio : 0 ≤ 192 * d / t := by positivity
    linarith
  · rw [← mul_div_assoc, div_le_iff₀ ht0]
    have he : (192 * d / t) * t = 192 * d := div_mul_cancel₀ _ ht0.ne'
    nlinarith

/-- A product whose output degree is already at least its cloud size cannot
satisfy this particular rounded-Cesàro room condition, for any positive length.
This is a limitation of the adapter's sufficient condition. -/
theorem not_additive_room_of_degree_ge {Q b t : ℕ} (hQ : 0 < Q) (ht : 0 < t)
    (hb : Q ≤ b) : ¬ (2 * (t * (2 * b) ^ t) ≤ Q) := by
  have hp : 2 * b ≤ (2 * b) ^ t := le_self_pow (by omega) ht.ne'
  have hm : (2 * b) ^ t ≤ t * (2 * b) ^ t := by
    simpa using Nat.mul_le_mul_right ((2 * b) ^ t) (show 1 ≤ t by omega)
  omega

/-! ### An explicit missing graph-product interface -/

/-- A size-multiplying graph operation with a proved additive Poincaré bound.

The input degree `Q` is also the number of ports/cloud vertices; the output degree is
`b`.  The operation is chosen before the metric space.  A cloud and a proof of its
bound may be captured in an instance, but no such instance for the standard
replacement or zig-zag product is supplied here. -/
structure AdditiveProduct (𝒳 : SpaceClass.{u}) (b Q : ℕ) (C d : ℝ) where
  step : ∀ n, RegGraph n Q → RegGraph (n * Q) b
  bound : ∀ n (G : RegGraph n Q) {κ : ℝ}, 0 ≤ κ → BoundOn G.M 𝒳 κ →
    BoundOn (step n G).M 𝒳 (C * κ + d)

/-! ### Reuse the existing calculus and rounding construction -/

/-- The old graph is preprocessed by the existing Cesàro calculus and `roundGraph`.
The result has degree exactly `Q`, ready for `AdditiveProduct.step`. -/
noncomputable def additivePrep {n b Q τ : ℕ} (G : RegGraph n b)
    (hb : 0 < b) (hτ : 0 < τ)
    (hQ : 2 * (2 * τ * (2 * b) ^ (2 * τ)) ≤ Q) : RegGraph n Q :=
  roundGraph ((G.symmStoch hb).lazy.cesaro (t := 2 * τ) (by omega))
    (cesaro_rowSupp (t := 2 * τ) G hb (by omega)) hQ

/-- The preprocessing bound is exactly `2 * max{12, 48γ/t}`. -/
theorem additivePrep_bound (𝒳 : SpaceClass.{u})
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    {n b Q τ : ℕ} (G : RegGraph n b) (hb : 0 < b) (hτ : 0 < τ)
    (hQ : 2 * (2 * τ * (2 * b) ^ (2 * τ)) ≤ Q) {γ : ℝ}
    (hγ : 0 ≤ γ) (hG : BoundOn G.M 𝒳 γ) :
    BoundOn (additivePrep G hb hτ hQ).M 𝒳 (2 * max 12 (48 * γ / (2 * τ))) := by
  have ht : 0 < 2 * τ := by omega
  have hQ0 : 0 < Q := by
    have hD : 0 < 2 * τ * (2 * b) ^ (2 * τ) := Nat.mul_pos ht (pow_pos (by omega) _)
    generalize 2 * τ * (2 * b) ^ (2 * τ) = D at hD hQ
    omega
  intro X _ hX
  obtain ⟨hc, hcomp⟩ := h𝒳 X hX
  letI : CompleteSpace X := hcomp
  exact round_bound ((G.symmStoch hb).lazy.cesaro ht) (cesaro_rowSupp G hb ht)
    hQ hQ0 (le_max_of_le_left (by norm_num)) (hc.lazy_cesaro (G.symmStoch hb) hγ (hG X hX) hτ)

/-- A proved additive graph product, together with the existing calculus, gives an
`Amplifier`.  The only new analytic premise is the explicit `AdditiveProduct` record. -/
noncomputable def AdditiveProduct.amplifier {𝒳 : SpaceClass.{u}} {b Q : ℕ} {C d : ℝ}
    (P : AdditiveProduct 𝒳 b Q C d)
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    (hb : 0 < b) {τ : ℕ} (hτ : 0 < τ)
    (hQ : 2 * (2 * τ * (2 * b) ^ (2 * τ)) ≤ Q)
    (hC : 0 ≤ C) (hd : 0 ≤ d) (ht : 192 * C ≤ 2 * τ) :
    Amplifier 𝒳 b Q (24 * C + 2 * d) where
  step n G := P.step n (additivePrep G hb hτ hQ)
  keeps n G hG := by
    have hprep := additivePrep_bound 𝒳 h𝒳 G hb hτ hQ
      (γ := 24 * C + 2 * d) (by positivity) hG
    have hp := P.bound n (additivePrep G hb hτ hQ)
      (by positivity : 0 ≤ 2 * max 12 (48 * (24 * C + 2 * d) / (2 * τ))) hprep
    intro X _ hX
    exact RegGraph.mono (hp X hX)
      (additive_round_fixed hC hd (by positivity) ht)

/-- The conditional small-cloud route closes through the existing `Amplifier`
iteration: size `Q^k`, degree `b`, bound `24 C + 2 c(β)`. -/
theorem AdditiveProduct.expanderSeqWith {𝒳 : SpaceClass.{u}} {b Q : ℕ} {C d : ℝ}
    (P : AdditiveProduct 𝒳 b Q C d)
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    (hb : 0 < b) {τ : ℕ} (hτ : 0 < τ)
    (hQ : 2 * (2 * τ * (2 * b) ^ (2 * τ)) ≤ Q)
    (hC : 0 ≤ C) (hd : 0 ≤ d) (ht : 192 * C ≤ 2 * τ) :
    ExpanderSeqWith 𝒳 b (24 * C + 2 * d) := by
  have hQ1 : 1 < Q := by
    have hD : 0 < 2 * τ * (2 * b) ^ (2 * τ) :=
      Nat.mul_pos (by omega) (pow_pos (by omega) _)
    generalize 2 * τ * (2 * b) ^ (2 * τ) = D at hD hQ
    omega
  exact (P.amplifier h𝒳 hb hτ hQ hC hd ht).expanderSeqWith hQ1 (by positivity)

/-! ### Product followed by fixed-length spectral calculus -/

/-- In the opposite ordering, the product has degree `b`, and rounding its lazy
Cesàro matrix returns to degree `Q`.  The resulting amplifier therefore has
degree `Q`, with the same size multiplication `Q`. -/
noncomputable def AdditiveProduct.postAmplifier {𝒳 : SpaceClass.{u}} {b Q : ℕ} {C d : ℝ}
    (P : AdditiveProduct 𝒳 b Q C d)
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    (hb : 0 < b) {τ : ℕ} (hτ : 0 < τ)
    (hQ : 2 * (2 * τ * (2 * b) ^ (2 * τ)) ≤ Q)
    (hC : 0 ≤ C) (hd : 0 ≤ d) (ht : 192 * C ≤ 2 * τ) :
    Amplifier 𝒳 Q Q (24 + 192 * d / (2 * τ)) where
  step n G := additivePrep (P.step n G) hb hτ hQ
  keeps n G hG := by
    have hΓ : 0 ≤ 24 + 192 * d / (2 * τ) := by positivity
    have hp := P.bound n G hΓ hG
    have hprep := additivePrep_bound 𝒳 h𝒳 (P.step n G) hb hτ hQ
      (γ := C * (24 + 192 * d / (2 * τ)) + d) (by positivity) hp
    intro X _ hX
    exact RegGraph.mono (hprep X hX)
      (additive_after_round_fixed hC hd (by positivity) ht)

theorem AdditiveProduct.postExpanderSeqWith {𝒳 : SpaceClass.{u}} {b Q : ℕ} {C d : ℝ}
    (P : AdditiveProduct 𝒳 b Q C d)
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    (hb : 0 < b) {τ : ℕ} (hτ : 0 < τ)
    (hQ : 2 * (2 * τ * (2 * b) ^ (2 * τ)) ≤ Q)
    (hC : 0 ≤ C) (hd : 0 ≤ d) (ht : 192 * C ≤ 2 * τ) :
    ExpanderSeqWith 𝒳 Q (24 + 192 * d / (2 * τ)) := by
  have hQ1 : 1 < Q := by
    have hD : 0 < 2 * τ * (2 * b) ^ (2 * τ) :=
      Nat.mul_pos (by omega) (pow_pos (by omega) _)
    generalize 2 * τ * (2 * b) ^ (2 * τ) = D at hD hQ
    omega
  exact (P.postAmplifier h𝒳 hb hτ hQ hC hd ht).expanderSeqWith hQ1 (by positivity)

end C2Core
