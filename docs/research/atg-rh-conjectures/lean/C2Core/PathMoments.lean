/-
# Exact finite moments for the reflecting-path witnesses

These identities use the repository's pairwise variance, with no limiting or
numerical argument.  The two coordinate contributions add because the mixed
term has zero average.  They are independent of the graph upper certificates.
-/
import C2Core.GraphCore

namespace C2Core

open Finset

/-- The pairwise variance is unchanged by a vertex relabelling. -/
theorem varE_comp_equiv {V V' X : Type*} [Fintype V] [Fintype V']
    [MetricSpace X] (e : V' ≃ V) (x : V → X) : varE (x ∘ e) = varE x := by
  unfold varE
  simp only [Function.comp_apply, Fintype.card_congr e]
  congr 1
  rw [sum_congr rfl fun i _ => e.sum_comp (fun j => dist (x (e i)) (x j) ^ 2)]
  exact e.sum_comp (fun i => ∑ j, dist (x i) (x j) ^ 2)

namespace ReflectingPath

/-- The first moment of the integer coordinates `0,...,N-1`. -/
theorem sum_coord (N : ℕ) :
    (∑ i : Fin N, (i.val : ℝ)) = (N : ℝ) * (N - 1) / 2 := by
  induction N with
  | zero => simp
  | succ N ih =>
    rw [Fin.sum_univ_castSucc]
    simp only [Fin.coe_castSucc, Fin.val_last, ih, Nat.cast_add, Nat.cast_one]
    ring

/-- The second moment of the integer coordinates `0,...,N-1`. -/
theorem sum_coord_sq (N : ℕ) :
    (∑ i : Fin N, (i.val : ℝ) ^ 2) =
      (N : ℝ) * (N - 1) * (2 * N - 1) / 6 := by
  induction N with
  | zero => simp
  | succ N ih =>
    rw [Fin.sum_univ_castSucc]
    simp only [Fin.coe_castSucc, Fin.val_last, ih, Nat.cast_add, Nat.cast_one]
    ring

/-- The real pairwise variance in terms of its first two moments. -/
theorem varE_real_moments {V : Type*} [Fintype V]
    (hV : 0 < Fintype.card V) (x : V → ℝ) :
    varE x = 2 * (∑ i, x i ^ 2) / Fintype.card V -
      2 * (∑ i, x i) ^ 2 / (Fintype.card V : ℝ) ^ 2 := by
  have hV0 : (Fintype.card V : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hV.ne'
  have e : ∀ i j, dist (x i) (x j) ^ 2 =
      x i ^ 2 + x j ^ 2 - 2 * x i * x j := by
    intro i j
    rw [Real.dist_eq, sq_abs]
    ring
  unfold varE
  simp only [e, sum_sub_distrib, sum_add_distrib, sum_const, card_univ,
    nsmul_eq_mul, ← mul_sum, ← sum_mul]
  field_simp [hV0]
  <;> ring

/-- The exact variance of an affine coordinate map on a rectangular grid. -/
theorem varE_affine_grid {n Q : ℕ} (hn : 0 < n) (hQ : 0 < Q) (a : ℝ) :
    varE (fun p : Fin n × Fin Q => a * (p.1.val : ℝ) + (p.2.val : ℝ)) =
      (a ^ 2 * ((n : ℝ) ^ 2 - 1) + (Q : ℝ) ^ 2 - 1) / 6 := by
  have hn0 : (n : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hn.ne'
  have hQ0 : (Q : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hQ.ne'
  have hs : (∑ p : Fin n × Fin Q, (a * (p.1.val : ℝ) + (p.2.val : ℝ))) =
      (Q : ℝ) * a * ((n : ℝ) * (n - 1) / 2) +
        n * ((Q : ℝ) * (Q - 1) / 2) := by
    simp only [Fintype.sum_prod_type, sum_add_distrib, sum_const,
      card_univ, Fintype.card_fin, nsmul_eq_mul, ← mul_sum, ← sum_mul,
      sum_coord]
    ring
  have hs2 : (∑ p : Fin n × Fin Q,
      (a * (p.1.val : ℝ) + (p.2.val : ℝ)) ^ 2) =
      (Q : ℝ) * a ^ 2 * ((n : ℝ) * (n - 1) * (2 * n - 1) / 6) +
        2 * a * ((n : ℝ) * (n - 1) / 2) * ((Q : ℝ) * (Q - 1) / 2) +
        n * ((Q : ℝ) * (Q - 1) * (2 * Q - 1) / 6) := by
    have e (p : Fin n × Fin Q) :
        (a * (p.1.val : ℝ) + (p.2.val : ℝ)) ^ 2 =
          a ^ 2 * (p.1.val : ℝ) ^ 2 +
            2 * a * (p.1.val : ℝ) * (p.2.val : ℝ) + (p.2.val : ℝ) ^ 2 := by ring
    simp only [e, Fintype.sum_prod_type, sum_add_distrib, sum_const,
      card_univ, Fintype.card_fin, nsmul_eq_mul, ← mul_sum, ← sum_mul,
      sum_coord, sum_coord_sq]
    ring
  rw [varE_real_moments (by simpa using Nat.mul_pos hn hQ), hs, hs2]
  simp only [Fintype.card_prod, Fintype.card_fin, Nat.cast_mul]
  field_simp [hn0, hQ0]
  <;> ring

end ReflectingPath
end C2Core
