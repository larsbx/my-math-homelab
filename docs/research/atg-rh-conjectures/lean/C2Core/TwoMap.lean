/-
# One-map and two-map Poincaré bounds

The nonlinear graph-product literature uses two independently chosen maps.
`HasTwoMapBound` states that inequality with the same normalization as the
existing `HasBound`.  Taking the two maps equal recovers `HasBound`.

For a symmetric stochastic `M`, a nonnegative one-map bound `γ` gives the
two-map bound `8γ + 4` for the lazy matrix `(I + M)/2`.  This is the `p = 2`
case of Assaf Naor, *Comparison of metric spectral gaps*, equation (51),
printed page 19:
https://web.math.princeton.edu/~naor/homepage%20files/spectral-compare.pdf

This is a formalization of a known elementary comparison, not a novelty claim.
The matrix is changed by lazification; the two bound predicates are not being
identified on an unchanged matrix.  No graph-product inequality is assumed.
-/
import C2Core.Cesaro

namespace C2Core

open Finset

variable {V : Type*} [Fintype V] {X : Type*} [MetricSpace X]

/-- The normalized cross-variance of two independently chosen maps. -/
noncomputable def crossVar (x y : V → X) : ℝ :=
  (∑ i, ∑ j, dist (x i) (y j) ^ 2) / (Fintype.card V : ℝ) ^ 2

/-- The normalized cross-energy of two maps. -/
noncomputable def crossEnergy (M : Matrix V V ℝ) (x y : V → X) : ℝ :=
  (∑ i, ∑ j, M i j * dist (x i) (y j) ^ 2) / Fintype.card V

/-- The diagonal part of the cross-energy, normalized by the vertex count. -/
noncomputable def diagEnergy (x y : V → X) : ℝ :=
  (∑ i, dist (x i) (y i) ^ 2) / Fintype.card V

/-- An upper-bound predicate for the literature's two-map Poincaré constant. -/
def HasTwoMapBound (M : Matrix V V ℝ) (X : Type*) [MetricSpace X] (γ : ℝ) : Prop :=
  ∀ x y : V → X, crossVar x y ≤ γ * crossEnergy M x y

@[simp] theorem crossVar_self (x : V → X) : crossVar x x = varE x := rfl

@[simp] theorem crossEnergy_self (M : Matrix V V ℝ) (x : V → X) :
    crossEnergy M x x = energy M x := rfl

theorem HasTwoMapBound.hasBound {M : Matrix V V ℝ} {γ : ℝ}
    (h : HasTwoMapBound M X γ) : HasBound M X γ := fun x => h x x

theorem crossEnergy_nonneg {M : Matrix V V ℝ} (hM : ∀ i j, 0 ≤ M i j)
    (x y : V → X) : 0 ≤ crossEnergy M x y := by
  unfold crossEnergy
  exact div_nonneg (sum_nonneg fun i _ => sum_nonneg fun j _ =>
    mul_nonneg (hM i j) (sq_nonneg _)) (Nat.cast_nonneg _)

/-- Insert `x j` between `x i` and `y j` in the cross-variance. -/
theorem crossVar_le_varE_diag (x y : V → X) :
    crossVar x y ≤ 2 * varE x + 2 * diagEnergy x y := by
  by_cases hV : Fintype.card V = 0
  · simp [crossVar, varE, diagEnergy, hV]
  set n : ℝ := (Fintype.card V : ℝ) with hnDef
  have hn : 0 < n := Nat.cast_pos.2 (Nat.pos_of_ne_zero hV)
  have hs : (∑ i, ∑ j, dist (x i) (y j) ^ 2) ≤
      2 * (∑ i, ∑ j, dist (x i) (x j) ^ 2) +
        2 * n * ∑ j, dist (x j) (y j) ^ 2 := by
    calc (∑ i, ∑ j, dist (x i) (y j) ^ 2)
        ≤ ∑ i, ∑ j, (2 * dist (x i) (x j) ^ 2 + 2 * dist (x j) (y j) ^ 2) :=
          sum_le_sum fun i _ => sum_le_sum fun j _ => sq_tri _ _ _
      _ = _ := by
        simp only [sum_add_distrib, ← mul_sum, sum_const, card_univ,
          nsmul_eq_mul, ← hnDef]
        ring
  simp only [crossVar, varE, diagEnergy, ← hnDef]
  rw [div_le_iff₀ (by positivity)]
  calc (∑ i, ∑ j, dist (x i) (y j) ^ 2) ≤ _ := hs
    _ = _ := by field_simp [hn.ne']

variable [DecidableEq V]

/-- Column stochasticity bounds the old one-map energy by cross-energy and
the diagonal discrepancy. -/
theorem energy_le_crossEnergy_diag {M : Matrix V V ℝ} (hM : IsSymmStoch M)
    (x y : V → X) : energy M x ≤ 2 * crossEnergy M x y + 2 * diagEnergy x y := by
  have hdiag : (∑ i, ∑ j, M i j * dist (x j) (y j) ^ 2) =
      ∑ j, dist (x j) (y j) ^ 2 := by
    rw [sum_comm]
    exact sum_congr rfl fun j _ => by rw [← sum_mul, hM.col, one_mul]
  have hs : (∑ i, ∑ j, M i j * dist (x i) (x j) ^ 2) ≤
      2 * (∑ i, ∑ j, M i j * dist (x i) (y j) ^ 2) +
        2 * ∑ j, dist (x j) (y j) ^ 2 := by
    calc (∑ i, ∑ j, M i j * dist (x i) (x j) ^ 2)
        ≤ ∑ i, ∑ j, M i j *
            (2 * dist (x i) (y j) ^ 2 + 2 * dist (x j) (y j) ^ 2) := by
          refine sum_le_sum fun i _ => sum_le_sum fun j _ =>
            mul_le_mul_of_nonneg_left ?_ (hM.nonneg i j)
          simpa only [dist_comm (y j) (x j)] using sq_tri (x i) (y j) (x j)
      _ = _ := by
        have he : ∀ i j, M i j *
            (2 * dist (x i) (y j) ^ 2 + 2 * dist (x j) (y j) ^ 2) =
            2 * (M i j * dist (x i) (y j) ^ 2) +
              2 * (M i j * dist (x j) (y j) ^ 2) := fun i j => by ring
        simp only [he, sum_add_distrib, ← mul_sum, hdiag]
  calc energy M x ≤
      (2 * (∑ i, ∑ j, M i j * dist (x i) (y j) ^ 2) +
        2 * ∑ j, dist (x j) (y j) ^ 2) / Fintype.card V :=
        div_le_div_of_nonneg_right hs (Nat.cast_nonneg _)
    _ = 2 * crossEnergy M x y + 2 * diagEnergy x y := by
      unfold crossEnergy diagEnergy
      ring

/-- Lazification adds exactly half the diagonal discrepancy to half the
original cross-energy. This also holds when the vertex type is empty. -/
theorem crossEnergy_lazy (M : Matrix V V ℝ) (x y : V → X) :
    crossEnergy (lazy M) x y = (diagEnergy x y + crossEnergy M x y) / 2 := by
  simp only [crossEnergy, diagEnergy, lazy, Matrix.one_apply, add_div, add_mul,
    div_mul_eq_mul_div, ite_mul, one_mul, zero_mul, sum_add_distrib,
    ← sum_div, sum_ite_eq, mem_univ, if_true]
  ring

/-- Naor's comparison (equation (51), `p=2`) in the repository's upper-bound
predicates: a nonnegative one-map bound gives a two-map bound after lazification. -/
theorem HasBound.twoMap_lazy {M : Matrix V V ℝ} (hM : IsSymmStoch M) {γ : ℝ}
    (hγ : 0 ≤ γ) (hb : HasBound M X γ) :
    HasTwoMapBound (lazy M) X (8 * γ + 4) := by
  intro x y
  have hc0 := crossEnergy_nonneg hM.nonneg x y
  rw [crossEnergy_lazy]
  calc crossVar x y ≤ 2 * varE x + 2 * diagEnergy x y := crossVar_le_varE_diag x y
    _ ≤ 2 * (γ * energy M x) + 2 * diagEnergy x y :=
      add_le_add_right (mul_le_mul_of_nonneg_left (hb x) (by norm_num)) _
    _ ≤ 2 * (γ * (2 * crossEnergy M x y + 2 * diagEnergy x y)) +
        2 * diagEnergy x y :=
      add_le_add_right (mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_left (energy_le_crossEnergy_diag hM x y) hγ)
        (by norm_num)) _
    _ ≤ (8 * γ + 4) * ((diagEnergy x y + crossEnergy M x y) / 2) := by
      nlinarith

end C2Core
