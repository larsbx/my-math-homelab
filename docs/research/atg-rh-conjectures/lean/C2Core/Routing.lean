/-
# Canonical paths: bounds that hold in every metric space

The cloud of Theorem A enters only through its bound `β` (`expanderSeqWith_of_cloud`), and a
computer search can only certify `β` from above by an argument that needs no knowledge of the
target space. This is the canonical-path (Diaconis–Stroock) argument, which uses nothing but
the triangle inequality:

* a `Routing` gives a walk `path i j` of length `len i j` from `i` to `j`, for every pair;
* `d(xᵢ, xⱼ)² ≤ len · ∑ d(steps)²` (`dist_sq_le_walk`: triangle inequality, Cauchy–Schwarz);
* summed over pairs, the arc `(u, v)` collects `load u v = ∑_{i,j} len i j · #{steps (u, v)}`
  (`Routing.sum_le`);
* **`hasBound_of_routing`**: if `load u v ≤ K · A u v` for every arc, then `G` has bound
  `K b / N` on every metric space, hence on every class (`boundOn_of_routing`).

`checks/cayley_search.py` produces `K` for Cayley graphs (`generic_routing_constant` counts
`Routing.load` arc by arc). The bound can never beat `G`'s own path metric, `E[d²]`, so it is
a certificate for a *fixed* cloud, not a source of uniform expanders.
-/
import Mathlib.Algebra.Order.Chebyshev
import C2Core.Statement

namespace C2Core

open Finset

/-- **A walk is no shorter than its endpoints**, squared: `d(x₀, x_L)² ≤ L ∑_{k<L} d(x_k, x_{k+1})²`. -/
theorem dist_sq_le_walk {X : Type*} [PseudoMetricSpace X] (x : ℕ → X) (L : ℕ) :
    dist (x 0) (x L) ^ 2 ≤ L * ∑ k ∈ range L, dist (x k) (x (k + 1)) ^ 2 := by
  have h1 : dist (x 0) (x L) ≤ ∑ k ∈ range L, dist (x k) (x (k + 1)) :=
    dist_le_range_sum_dist x L
  calc dist (x 0) (x L) ^ 2 ≤ (∑ k ∈ range L, dist (x k) (x (k + 1))) ^ 2 := by gcongr
    _ ≤ ((range L).card : ℝ) * ∑ k ∈ range L, dist (x k) (x (k + 1)) ^ 2 :=
      sq_sum_le_card_mul_sum_sq
    _ = L * ∑ k ∈ range L, dist (x k) (x (k + 1)) ^ 2 := by rw [card_range]

variable {N : ℕ}

/-- A routing on `Fin N`: for every ordered pair, a walk of length `len i j` from `i` to `j`. -/
structure Routing (N : ℕ) where
  len : Fin N → Fin N → ℕ
  path : Fin N → Fin N → ℕ → Fin N
  start : ∀ i j, path i j 0 = i
  stop : ∀ i j, path i j (len i j) = j

/-- The load of the arc `(u, v)`: every walk through it, weighted by its length. -/
def Routing.load (R : Routing N) (u v : Fin N) : ℕ :=
  ∑ i, ∑ j, R.len i j * ∑ k ∈ range (R.len i j),
    if R.path i j (k + 1) = v ∧ R.path i j k = u then 1 else 0

/-- One step of a walk, spread over all arcs. -/
theorem step_eq {X : Type*} [PseudoMetricSpace X] (x : Fin N → X) (p : ℕ → Fin N) (k : ℕ) :
    dist (x (p k)) (x (p (k + 1))) ^ 2 =
      ∑ u, ∑ v, if p (k + 1) = v ∧ p k = u then dist (x u) (x v) ^ 2 else 0 := by
  simp only [ite_and, Finset.sum_ite_eq, Finset.mem_univ, if_true]

theorem sum_comm_pairs {α β : Type*} [Fintype α] [Fintype β] (G : α → α → β → β → ℝ) :
    ∑ i, ∑ j, ∑ u, ∑ v, G i j u v = ∑ u, ∑ v, ∑ i, ∑ j, G i j u v :=
  calc ∑ i, ∑ j, ∑ u, ∑ v, G i j u v = ∑ i, ∑ u, ∑ j, ∑ v, G i j u v :=
        Finset.sum_congr rfl fun _ _ => Finset.sum_comm
    _ = ∑ u, ∑ i, ∑ j, ∑ v, G i j u v := Finset.sum_comm
    _ = ∑ u, ∑ i, ∑ v, ∑ j, G i j u v :=
        Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => Finset.sum_comm
    _ = ∑ u, ∑ v, ∑ i, ∑ j, G i j u v := Finset.sum_congr rfl fun _ _ => Finset.sum_comm

/-- **Routing, summed**: `∑_{i,j} d(xᵢ, xⱼ)² ≤ ∑_{u,v} load u v · d(x_u, x_v)²`. -/
theorem Routing.sum_le (R : Routing N) {X : Type*} [PseudoMetricSpace X] (x : Fin N → X) :
    ∑ i, ∑ j, dist (x i) (x j) ^ 2 ≤ ∑ u, ∑ v, (R.load u v : ℝ) * dist (x u) (x v) ^ 2 := by
  have hwalk : ∀ i j, dist (x i) (x j) ^ 2 ≤ ∑ k ∈ range (R.len i j), ∑ u, ∑ v,
      (R.len i j : ℝ) *
        (if R.path i j (k + 1) = v ∧ R.path i j k = u then dist (x u) (x v) ^ 2 else 0) :=
    fun i j => by
      have h := dist_sq_le_walk (fun k => x (R.path i j k)) (R.len i j)
      simpa only [R.start, R.stop, step_eq x (R.path i j), Finset.mul_sum] using h
  calc ∑ i, ∑ j, dist (x i) (x j) ^ 2
      ≤ ∑ i, ∑ j, ∑ k ∈ range (R.len i j), ∑ u, ∑ v, (R.len i j : ℝ) *
          (if R.path i j (k + 1) = v ∧ R.path i j k = u then dist (x u) (x v) ^ 2 else 0) :=
        Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => hwalk i j
    _ = ∑ i, ∑ j, ∑ u, ∑ v, ∑ k ∈ range (R.len i j), (R.len i j : ℝ) *
          (if R.path i j (k + 1) = v ∧ R.path i j k = u then dist (x u) (x v) ^ 2 else 0) :=
        Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ =>
          Finset.sum_comm.trans (Finset.sum_congr rfl fun _ _ => Finset.sum_comm)
    _ = ∑ u, ∑ v, ∑ i, ∑ j, ∑ k ∈ range (R.len i j), (R.len i j : ℝ) *
          (if R.path i j (k + 1) = v ∧ R.path i j k = u then dist (x u) (x v) ^ 2 else 0) :=
        sum_comm_pairs _
    _ = ∑ u, ∑ v, (R.load u v : ℝ) * dist (x u) (x v) ^ 2 := by
        refine Finset.sum_congr rfl fun u _ => Finset.sum_congr rfl fun v _ => ?_
        simp only [Routing.load, Nat.cast_sum, Nat.cast_mul, Nat.cast_ite, Nat.cast_one,
          Nat.cast_zero, Finset.sum_mul, mul_assoc, ite_mul, one_mul, zero_mul, Finset.mul_sum]

/-- **The routing bound.** If every arc carries load at most `K` times its multiplicity, `G`
has bound `K b / N` on every metric space. -/
theorem hasBound_of_routing {b : ℕ} (G : RegGraph N b) (hb : 0 < b) (R : Routing N) {K : ℝ}
    (hK : ∀ u v, (R.load u v : ℝ) ≤ K * G.A u v) (X : Type*) [MetricSpace X] :
    HasBound G.M X (K * b / N) := by
  intro x
  rcases Nat.eq_zero_or_pos N with rfl | hN
  · simp [varE, energy]
  have hN0 : (N : ℝ) ≠ 0 := (Nat.cast_pos.2 hN).ne'
  have hb0 : (b : ℝ) ≠ 0 := (Nat.cast_pos.2 hb).ne'
  have key : ∑ i, ∑ j, dist (x i) (x j) ^ 2 ≤
      K * ∑ u, ∑ v, (G.A u v : ℝ) * dist (x u) (x v) ^ 2 := by
    refine (R.sum_le x).trans ?_
    simp only [Finset.mul_sum, ← mul_assoc]
    exact Finset.sum_le_sum fun u _ => Finset.sum_le_sum fun v _ =>
      mul_le_mul_of_nonneg_right (hK u v) (sq_nonneg _)
  have hE : energy G.M x = (∑ u, ∑ v, (G.A u v : ℝ) * dist (x u) (x v) ^ 2) / (b * N) := by
    simp only [energy, RegGraph.M, Fintype.card_fin, div_mul_eq_mul_div, Finset.sum_div,
      div_div]
  calc varE x = (∑ i, ∑ j, dist (x i) (x j) ^ 2) / (N : ℝ) ^ 2 := by
        simp only [varE, Fintype.card_fin]
    _ ≤ K * (∑ u, ∑ v, (G.A u v : ℝ) * dist (x u) (x v) ^ 2) / (N : ℝ) ^ 2 := by gcongr
    _ = K * b / N * energy G.M x := by rw [hE]; field_simp <;> ring

/-- The routing bound on any class of spaces. -/
theorem boundOn_of_routing.{u} {b : ℕ} (G : RegGraph N b) (hb : 0 < b) (R : Routing N) {K : ℝ}
    (hK : ∀ u v, (R.load u v : ℝ) ≤ K * G.A u v) (𝒳 : SpaceClass.{u}) :
    BoundOn G.M 𝒳 (K * b / N) :=
  fun X _ _ => hasBound_of_routing G hb R hK X

end C2Core
