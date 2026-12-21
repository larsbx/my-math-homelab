/-
# Why the positive tensor bound needs two-map inputs or lazification

The two-state swap has the one-map bound `1/2` in every metric target.
It has no finite two-map bound on the real line, and its tensor square
has no finite one-map bound.  Lazifying both factors gives exactly the
complete matrix on four points, with all-metric bound `1`.

These finite identities guard the hypothesis and normalization boundary
of `CAT0.tensorWalk_twoMap_bound` and its lazy one-map corollary.
-/
import C2Core.TensorProduct
import C2Core.ProjectionExamples

namespace C2Core

open Finset

/-- A real map which distinguishes the two parity components of swap tensor swap. -/
def swapTensorWitness (p : Fin 2 × Fin 2) : ℝ := if p.1 = p.2 then 0 else 1

theorem varE_swapTensorWitness : varE swapTensorWitness = 1 / 2 := by
  norm_num [varE, swapTensorWitness, Fintype.sum_prod_type, Fin.sum_univ_two,
    Real.dist_eq]

theorem energy_swap_tensor :
    energy (tensorWalk (pairMatrix 1) (pairMatrix 1)) swapTensorWitness = 0 := by
  norm_num [energy, tensorWalk, pairMatrix, swapTensorWitness,
    Fintype.sum_prod_type, Fin.sum_univ_two, Real.dist_eq]

/-- Finite one-map bounds for the individual factors do not suffice for a tensor bound. -/
theorem no_bound_swap_tensor (γ : ℝ) :
    ¬ HasBound (tensorWalk (pairMatrix 1) (pairMatrix 1)) ℝ γ := by
  intro h
  have hw := h swapTensorWitness
  rw [varE_swapTensorWitness, energy_swap_tensor, mul_zero] at hw
  norm_num at hw

/-- Each input still has a valid all-map upper certificate. -/
theorem swap_oneMap_bound (X : Type*) [MetricSpace X] :
    HasBound (pairMatrix 1) X (1 / 2) := by
  simpa using pairMatrix_bound (by norm_num : (0 : ℝ) < 1) X

/-- Opposite labellings make swap cross-energy zero despite positive cross-variance. -/
theorem no_twoMap_bound_swap (γ : ℝ) : ¬ HasTwoMapBound (pairMatrix 1) ℝ γ := by
  intro h
  have hw := h (fun i : Fin 2 => if i = 0 then (0 : ℝ) else 1)
    (fun i : Fin 2 => if i = 0 then (1 : ℝ) else 0)
  norm_num [crossVar, crossEnergy, pairMatrix, Fin.sum_univ_two, Real.dist_eq] at hw

/-- Lazifying swap yields the complete transition matrix on two points. -/
theorem lazy_pairMatrix_one :
    lazy (pairMatrix 1) = (fun _ _ : Fin 2 => (1 / 2 : ℝ)) := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [lazy, pairMatrix, Matrix.one_apply]

/-- Both lazified factors together give the complete matrix on four points. -/
theorem tensor_lazy_swap_eq_complete :
    tensorWalk (lazy (pairMatrix 1)) (lazy (pairMatrix 1)) =
      (fun _ _ : Fin 2 × Fin 2 => (1 / 4 : ℝ)) := by
  rw [lazy_pairMatrix_one]
  ext p q
  norm_num [tensorWalk]

/-- The repaired tensor example has bound one for every metric target. -/
theorem tensor_lazy_swap_bound (X : Type*) [MetricSpace X] :
    HasBound (tensorWalk (lazy (pairMatrix 1)) (lazy (pairMatrix 1))) X 1 := by
  rw [tensor_lazy_swap_eq_complete]
  intro x
  simp only [varE, energy, Fintype.card_prod, Fintype.card_fin, Nat.cast_mul,
    Nat.cast_ofNat, ← mul_sum, one_mul]
  ring_nf
  rfl

end C2Core
