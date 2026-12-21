/-
# The positive tensor bound as a regular graph operation

The lazy tensor construction gives a concrete `AdditiveProduct` instance
with coefficient `16`, additive term `16β+8`, and output degree `4Qh`.
Its normalized matrix is proved to be the exact tensor of the two lazy
walks.  The degree remains too large for the current sufficient port-room
condition, as proved by `not_lazyTensor_room`.
-/
import C2Core.TensorProduct
import C2Core.AdditiveAmplify

namespace C2Core

open Finset

universe u

/-- Add `d` loops to each vertex of a `d`-regular graph. -/
def RegGraph.lazyGraph {n d : ℕ} (G : RegGraph n d) : RegGraph n (2 * d) where
  A i j := G.A i j + d * (if i = j then 1 else 0)
  symm i j := by simp [G.symm i j, eq_comm]
  reg i := by
    simp only [sum_add_distrib, G.reg, ← mul_sum, sum_ite_eq, mem_univ,
      if_true, mul_one]
    omega

theorem RegGraph.lazyGraph_M {n d : ℕ} (G : RegGraph n d) (hd : 0 < d) :
    G.lazyGraph.M = lazy G.M := by
  have hdR : (d : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hd.ne'
  ext i j
  simp only [RegGraph.M, RegGraph.lazyGraph, lazy, Matrix.one_apply]
  split_ifs <;> push_cast <;> field_simp [hdR] <;> ring

/-- Simultaneous coordinate transitions, including all multiplicities. -/
def tensorGraph {n q d h : ℕ} (G : RegGraph n d) (H : RegGraph q h) :
    RegGraph (n * q) (d * h) where
  A i j := G.A (finProdFinEquiv.symm i).1 (finProdFinEquiv.symm j).1 *
    H.A (finProdFinEquiv.symm i).2 (finProdFinEquiv.symm j).2
  symm i j := by rw [G.symm, H.symm]
  reg i := by
    rw [finProdFinEquiv.symm.sum_comp
      (fun p => G.A (finProdFinEquiv.symm i).1 p.1 *
        H.A (finProdFinEquiv.symm i).2 p.2)]
    simp only [Fintype.sum_prod_type, ← mul_sum, H.reg, ← sum_mul, G.reg]

/-- Literal normalization correspondence, including the graph's relabelling. -/
theorem tensorGraph_M {n q d h : ℕ} (G : RegGraph n d) (H : RegGraph q h)
    (i j : Fin (n * q)) :
    (tensorGraph G H).M i j =
      tensorWalk G.M H.M (finProdFinEquiv.symm i) (finProdFinEquiv.symm j) := by
  simp only [RegGraph.M, tensorGraph, tensorWalk, Nat.cast_mul]
  exact (div_mul_div_comm _ _ _ _).symm

/-- A concrete regular graph with both factors made lazy before tensoring. -/
def lazyTensorGraph {n q d h : ℕ} (G : RegGraph n d) (H : RegGraph q h) :
    RegGraph (n * q) ((2 * d) * (2 * h)) := tensorGraph G.lazyGraph H.lazyGraph

theorem lazyTensorGraph_M {n q d h : ℕ} (G : RegGraph n d) (H : RegGraph q h)
    (hd : 0 < d) (hh : 0 < h) (i j : Fin (n * q)) :
    (lazyTensorGraph G H).M i j =
      tensorWalk (lazy G.M) (lazy H.M) (finProdFinEquiv.symm i) (finProdFinEquiv.symm j) := by
  rw [lazyTensorGraph, tensorGraph_M, G.lazyGraph_M hd, H.lazyGraph_M hh]

/-- The CAT(0) matrix theorem transfers to the exact regular graph construction. -/
theorem lazyTensorGraph_bound {n q d h : ℕ} (G : RegGraph n d) (H : RegGraph q h)
    (hd : 0 < d) (hh : 0 < h) {X : Type*} [MetricSpace X] [CompleteSpace X]
    (hX : CAT0 X) {κ β : ℝ} (hκ : 0 ≤ κ) (hβ : 0 ≤ β)
    (hG : HasBound G.M X κ) (hH : HasBound H.M X β) :
    HasBound (lazyTensorGraph G H).M X (16 * max κ β + 8) := by
  have hb := HasBound.reindex
    (hX.tensorWalk_lazy_bound (G.symmStoch hd) (H.symmStoch hh) hκ hβ hG hH)
    finProdFinEquiv.symm
  simpa only [← lazyTensorGraph_M G H hd hh] using hb

/-- This is an actual additive product, but with output degree `4Qh`.
It supplies the analytic bound without the degree reduction needed by M7. -/
def lazyTensorAdditiveProduct {𝒳 : SpaceClass.{u}} {Q h : ℕ}
    (H : RegGraph Q h) (hQ : 0 < Q) (hh : 0 < h)
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    {β : ℝ} (hβ : 0 ≤ β) (hH : BoundOn H.M 𝒳 β) :
    AdditiveProduct 𝒳 ((2 * Q) * (2 * h)) Q 16 (16 * β + 8) where
  step _ G := lazyTensorGraph G H
  bound := by
    intro n G κ hκ hG X _ hX
    obtain ⟨hc, hcomp⟩ := h𝒳 X hX
    letI : CompleteSpace X := hcomp
    have hb := lazyTensorGraph_bound G H hQ hh hc hκ hβ (hG X hX) (hH X hX)
    apply RegGraph.mono hb
    have hm : max κ β ≤ κ + β := max_le (by linarith) (by linarith)
    linarith

/-- No positive walk length meets the current sufficient room condition for
this degree.  This does not assert failure of every possible realization. -/
theorem not_lazyTensor_room {Q h t : ℕ} (hQ : 0 < Q) (hh : 0 < h) (ht : 0 < t) :
    ¬ (2 * (t * (2 * ((2 * Q) * (2 * h))) ^ t) ≤ Q) := by
  apply not_additive_room_of_degree_ge hQ ht
  have hh1 : 1 ≤ h := hh
  nlinarith

end C2Core
