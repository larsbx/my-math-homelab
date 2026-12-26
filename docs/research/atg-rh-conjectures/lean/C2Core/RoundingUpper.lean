/-
# An upper energy comparison for rounding an integral-denominator matrix

The existing `energy_round` compares the original energy with twice the
rounded energy.  This comparison in the other direction uses extra data:
`D * M` is a natural matrix, `D > 0`, and the rounded degree is
at least `2 * D`.  Then every nonzero entry of `M` is at least `1 / D`,
so rounding its half-weight upwards never exceeds its original weight.
Loops added to fill the degree spend no energy.

The resulting reverse transfer of Poincaré bounds applies to the actual
lazy Cesàro matrices of regular graphs, whose denominator is supplied by
`cesaro_int`.  In particular it applies to `additivePrep` under its stated
room hypothesis.  No upper energy comparison for arbitrary real entries
or from a support bound alone is asserted.
-/
import C2Core.AdditiveAmplify
import C2Core.FixedCalculusObstruction

namespace C2Core

open Finset

variable {N s h D : ℕ} {M : Matrix (Fin N) (Fin N) ℝ}

/-- If `D * M` is integral and `h ≥ 2D`, ceiling the half-weight cannot
exceed the original `h`-scaled weight. -/
theorem ceilArcs_le_of_integral (hM : IsSymmStoch M) (hD : 0 < D)
    (hDh : 2 * D ≤ h) (L : Matrix (Fin N) (Fin N) ℕ)
    (hL : ∀ u v, (D : ℝ) * M u v = L u v) (u v : Fin N) :
    (ceilArcs M h u v : ℝ) ≤ h * M u v := by
  by_cases h0 : M u v = 0
  · simp [ceilArcs, h0]
  have hm : 0 < M u v := lt_of_le_of_ne (hM.nonneg u v) (Ne.symm h0)
  have hDR : (0 : ℝ) < D := Nat.cast_pos.2 hD
  have hpos : 0 < L u v := by
    have hp : (0 : ℝ) < L u v := by
      rw [← hL]
      exact mul_pos hDR hm
    exact_mod_cast hp
  have hone : (1 : ℝ) ≤ (D : ℝ) * M u v := by
    rw [hL]
    exact_mod_cast hpos
  have hDhR : (2 : ℝ) * D ≤ h := by exact_mod_cast hDh
  have hmul := mul_le_mul_of_nonneg_right hDhR (hM.nonneg u v)
  have ha : 1 ≤ (h : ℝ) * M u v / 2 := by nlinarith
  calc (ceilArcs M h u v : ℝ) ≤ (h : ℝ) * M u v / 2 + 1 := by
        unfold ceilArcs
        exact (Nat.ceil_lt_add_one (by linarith)).le
    _ ≤ h * M u v := by linarith

/-- Under the denominator and degree hypotheses, the actual rounded graph
has no more energy than the original matrix, on every metric target. -/
theorem energy_round_le_of_integral (hM : IsSymmStoch M) (hs : RowSupp M s)
    (hh : 2 * s ≤ h) (hD : 0 < D) (hDh : 2 * D ≤ h)
    (L : Matrix (Fin N) (Fin N) ℕ) (hL : ∀ u v, (D : ℝ) * M u v = L u v)
    {X : Type*} [MetricSpace X] (x : Fin N → X) :
    energy (roundGraph hM hs hh).M x ≤ energy M x := by
  have hh0 : 0 < h := by omega
  have hhR : (0 : ℝ) < h := Nat.cast_pos.2 hh0
  unfold energy
  apply div_le_div_of_nonneg_right _ (Nat.cast_nonneg _)
  refine sum_le_sum fun u _ => sum_le_sum fun v _ => ?_
  by_cases huv : u = v
  · subst v
    simp
  · simp only [RegGraph.M, roundGraph, if_neg huv]
    have hentry : (ceilArcs M h u v : ℝ) / h ≤ M u v := by
      rw [div_le_iff₀ hhR]
      simpa only [mul_comm] using ceilArcs_le_of_integral hM hD hDh L hL u v
    exact mul_le_mul_of_nonneg_right hentry (sq_nonneg _)

/-- A nonnegative bound for the rounded graph transfers back with no loss
when the rounded degree dominates twice the integral denominator. -/
theorem HasBound.of_round_integral (hM : IsSymmStoch M) (hs : RowSupp M s)
    (hh : 2 * s ≤ h) (hD : 0 < D) (hDh : 2 * D ≤ h)
    (L : Matrix (Fin N) (Fin N) ℕ) (hL : ∀ u v, (D : ℝ) * M u v = L u v)
    {X : Type*} [MetricSpace X] {γ : ℝ} (hγ : 0 ≤ γ)
    (hb : HasBound (roundGraph hM hs hh).M X γ) : HasBound M X γ := by
  intro x
  exact (hb x).trans (mul_le_mul_of_nonneg_left
    (energy_round_le_of_integral hM hs hh hD hDh L hL x) hγ)

/-! ### The denominator already supplied by the graph calculus -/

/-- The existing support/room construction rounds a graph's lazy Cesàro
matrix downwards in energy.  Its natural denominator is `t * (2b)^t`. -/
theorem energy_round_cesaro_le {n b Q t : ℕ} (G : RegGraph n b)
    (hb : 0 < b) (ht : 0 < t) (hQ : 2 * (t * (2 * b) ^ t) ≤ Q)
    {X : Type*} [MetricSpace X] (x : Fin n → X) :
    energy (roundGraph ((G.symmStoch hb).lazy.cesaro ht)
      (cesaro_rowSupp G hb ht) hQ).M x ≤
      energy (cesaro (lazy G.M) t) x := by
  obtain ⟨L, hL⟩ := cesaro_int G.A hb ht
  have hD : 0 < t * (2 * b) ^ t := Nat.mul_pos ht (pow_pos (by omega) _)
  exact energy_round_le_of_integral ((G.symmStoch hb).lazy.cesaro ht)
    (cesaro_rowSupp G hb ht) hQ hD hQ L hL x

/-- A bound after the actual rounding stage transfers to the input graph
with only the existing fixed-length metric-calculus factor `t²/2`. -/
theorem HasBound.of_round_cesaro {n b Q t : ℕ} (G : RegGraph n b)
    (hb : 0 < b) (ht : 0 < t) (hQ : 2 * (t * (2 * b) ^ t) ≤ Q)
    {X : Type*} [MetricSpace X] {γ : ℝ} (hγ : 0 ≤ γ)
    (hB : HasBound (roundGraph ((G.symmStoch hb).lazy.cesaro ht)
      (cesaro_rowSupp G hb ht) hQ).M X γ) :
    HasBound G.M X (γ * ((t : ℝ) ^ 2 / 2)) := by
  have hC : HasBound (cesaro (lazy G.M) t) X γ := by
    intro x
    exact (hB x).trans (mul_le_mul_of_nonneg_left
      (energy_round_cesaro_le G hb ht hQ x) hγ)
  exact hC.of_cesaro_lazy (G.symmStoch hb) ht hγ

/-- The literal `additivePrep` output has no more energy than its lazy
Cesàro matrix under the adapter's actual room hypothesis. -/
theorem energy_additivePrep_le {n b Q τ : ℕ} (G : RegGraph n b)
    (hb : 0 < b) (hτ : 0 < τ)
    (hQ : 2 * (2 * τ * (2 * b) ^ (2 * τ)) ≤ Q)
    {X : Type*} [MetricSpace X] (x : Fin n → X) :
    energy (additivePrep G hb hτ hQ).M x ≤
      energy (cesaro (lazy G.M) (2 * τ)) x := by
  exact energy_round_cesaro_le G hb (by omega : 0 < 2 * τ) hQ x

/-- The same reverse transfer for the literal `additivePrep` operation.
This uses its actual room hypothesis and the even length `2τ`. -/
theorem HasBound.of_additivePrep {n b Q τ : ℕ} (G : RegGraph n b)
    (hb : 0 < b) (hτ : 0 < τ)
    (hQ : 2 * (2 * τ * (2 * b) ^ (2 * τ)) ≤ Q)
    {X : Type*} [MetricSpace X] {γ : ℝ} (hγ : 0 ≤ γ)
    (hB : HasBound (additivePrep G hb hτ hQ).M X γ) :
    HasBound G.M X (γ * ((2 * (τ : ℝ)) ^ 2 / 2)) := by
  have h := HasBound.of_round_cesaro G hb (by omega : 0 < 2 * τ) hQ hγ hB
  simpa only [Nat.cast_mul, Nat.cast_ofNat] using h

end C2Core
