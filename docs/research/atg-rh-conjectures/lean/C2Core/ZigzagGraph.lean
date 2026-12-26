/-
# The zig-zag inequality as an integer regular graph construction

The existing matrix inequality applies to `inner H * permM μ * inner H`.
Here its arcs are counted in `ℕ`, including their multiplicities, and the
result is a graph of degree `h * h` on `n * Q` vertices.  Its normalized
matrix is exactly the existing zig-zag matrix after relabelling.

The known two-map bound transfers without a CAT(0) hypothesis.  The final
one-map corollary uses a cloud on `2 * Q` vertices, matching the degree
of the existing `RegGraph.lazyGraph` realization of a degree-`Q` base.
The graph is chosen before the metric target.  The cloud factor remains
multiplicative; this is graph correspondence, not the additive estimate
or degree-reducing construction sought in M7.
-/
import C2Core.TwoMapProduct
import C2Core.TensorGraph

namespace C2Core

open Finset

universe u

/-! ### Relabelling the two-map predicate -/

/-- Two independently chosen maps can be transported through the same
vertex relabelling without changing the bound or either normalization. -/
theorem HasTwoMapBound.reindex {V V' : Type*} [Fintype V] [Fintype V']
    {X : Type*} [MetricSpace X] {M : Matrix V V ℝ} {γ : ℝ}
    (h : HasTwoMapBound M X γ) (e : V' ≃ V) :
    HasTwoMapBound (fun i j => M (e i) (e j)) X γ := by
  intro x y
  have hc : Fintype.card V' = Fintype.card V := Fintype.card_congr e
  have hs : ∀ f : V → V → ℝ, ∑ i, ∑ j, f (e i) (e j) = ∑ a, ∑ b, f a b := fun f => by
    rw [sum_congr rfl fun i _ => e.sum_comp (f (e i))]
    exact e.sum_comp fun a => ∑ b, f a b
  obtain ⟨x', hx⟩ : ∃ x' : V → X, ∀ i, x i = x' (e i) := ⟨x ∘ e.symm, by simp⟩
  obtain ⟨y', hy⟩ : ∃ y' : V → X, ∀ i, y i = y' (e i) := ⟨y ∘ e.symm, by simp⟩
  have := h x' y'
  simp only [crossVar, crossEnergy, hx, hy, hc] at this ⊢
  rwa [hs fun a b => dist (x' a) (y' b) ^ 2,
    hs fun a b => M a b * dist (x' a) (y' b) ^ 2]

/-! ### Count both internal steps in natural numbers -/

variable {n Q h : ℕ}

private def zigzagInnerArcs (H : RegGraph Q h) :
    Matrix (Fin n × Fin Q) (Fin n × Fin Q) ℕ :=
  fun p q => if p.1 = q.1 then H.A p.2 q.2 else 0

private theorem zigzagInnerArcs_symm (H : RegGraph Q h)
    (p q : Fin n × Fin Q) : zigzagInnerArcs H p q = zigzagInnerArcs H q p := by
  simp only [zigzagInnerArcs, eq_comm (a := p.1), H.symm p.2 q.2]

private theorem zigzagInnerArcs_row (H : RegGraph Q h) (p : Fin n × Fin Q) :
    ∑ q, zigzagInnerArcs H p q = h := by
  simp only [zigzagInnerArcs, Fintype.sum_prod_type, sum_ite_irrel, sum_const_zero,
    H.reg, sum_ite_eq, mem_univ, if_true]

private theorem zigzagInnerArcs_div (H : RegGraph Q h) (p q : Fin n × Fin Q) :
    (zigzagInnerArcs H p q : ℝ) / h = inner H.M p q := by
  unfold zigzagInnerArcs inner RegGraph.M
  split_ifs <;> simp

/-- Count the first internal arc, the unique matching step, and the second
internal arc, with the product of their integer multiplicities. -/
def zigzagArcs (H : RegGraph Q h) (μ : Fin n × Fin Q ≃ Fin n × Fin Q) :
    Matrix (Fin n × Fin Q) (Fin n × Fin Q) ℕ :=
  fun p q => ∑ a, zigzagInnerArcs H p a * zigzagInnerArcs H (μ a) q

private theorem zigzagArcs_symm (H : RegGraph Q h)
    (μ : Fin n × Fin Q ≃ Fin n × Fin Q) (hμ : ∀ p, μ (μ p) = p)
    (p q : Fin n × Fin Q) : zigzagArcs H μ p q = zigzagArcs H μ q p := by
  unfold zigzagArcs
  calc ∑ a, zigzagInnerArcs H p a * zigzagInnerArcs H (μ a) q
      = ∑ a, zigzagInnerArcs H p (μ a) * zigzagInnerArcs H (μ (μ a)) q :=
        (μ.sum_comp (fun a => zigzagInnerArcs H p a * zigzagInnerArcs H (μ a) q)).symm
    _ = ∑ a, zigzagInnerArcs H q a * zigzagInnerArcs H (μ a) p := by
      refine sum_congr rfl fun a _ => ?_
      rw [hμ, zigzagInnerArcs_symm H p (μ a), zigzagInnerArcs_symm H a q, mul_comm]

private theorem zigzagArcs_row (H : RegGraph Q h)
    (μ : Fin n × Fin Q ≃ Fin n × Fin Q) (p : Fin n × Fin Q) :
    ∑ q, zigzagArcs H μ p q = h * h := by
  simp only [zigzagArcs]
  rw [sum_comm]
  simp only [← mul_sum, zigzagInnerArcs_row, ← sum_mul]

/-- The integer zig-zag graph, relabelled to `Fin (n * Q)`.  Its degree
is exactly `h * h`, independently of the number of cloud vertices. -/
def zigzagGraph (H : RegGraph Q h) (μ : Fin n × Fin Q ≃ Fin n × Fin Q)
    (hμ : ∀ p, μ (μ p) = p) : RegGraph (n * Q) (h * h) where
  A i j := zigzagArcs H μ (finProdFinEquiv.symm i) (finProdFinEquiv.symm j)
  symm i j := zigzagArcs_symm H μ hμ _ _
  reg i := by
    rw [finProdFinEquiv.symm.sum_comp (zigzagArcs H μ (finProdFinEquiv.symm i))]
    exact zigzagArcs_row H μ _

/-- Literal normalized-matrix correspondence.  The identity also covers
degree zero, using the repository's field-division convention. -/
theorem zigzagGraph_M (H : RegGraph Q h) (μ : Fin n × Fin Q ≃ Fin n × Fin Q)
    (hμ : ∀ p, μ (μ p) = p) :
    (zigzagGraph H μ hμ).M = fun i j =>
      zigzag H.M μ (finProdFinEquiv.symm i) (finProdFinEquiv.symm j) := by
  ext i j
  simp only [RegGraph.M, zigzagGraph, zigzagArcs, Nat.cast_sum, Nat.cast_mul,
    sum_div, zigzag_apply]
  refine sum_congr rfl fun a _ => ?_
  rw [← div_mul_div_comm, zigzagInnerArcs_div, zigzagInnerArcs_div]

/-! ### Transport the known matrix inequality -/

/-- The standard two-map zig-zag bound on the actual integer graph.
The matching still explicitly realizes the chosen base matrix. -/
theorem zigzagGraph_twoMap_bound (H : RegGraph Q h) (hh : 0 < h)
    (μ : Fin n × Fin Q ≃ Fin n × Fin Q) (hμ : ∀ p, μ (μ p) = p)
    {S : Matrix (Fin n) (Fin n) ℝ} (hR : Realises μ S)
    (hn : 0 < n) (hQ : 0 < Q) {X : Type*} [MetricSpace X]
    {κ β : ℝ} (hκ : 0 ≤ κ) (hβ : 0 ≤ β)
    (hS : HasTwoMapBound S X κ) (hH : HasTwoMapBound H.M X β) :
    HasTwoMapBound (zigzagGraph H μ hμ).M X (κ * β ^ 2) := by
  rw [zigzagGraph_M]
  exact (HasTwoMapBound.zigzag hμ hR (H.symmStoch hh)
    (by simpa using hn) (by simpa using hQ) hκ hβ hS hH).reindex finProdFinEquiv.symm

/-- For a base whose degree equals the cloud size, the required matching
exists.  The same output graph works for every metric target and bounds. -/
theorem exists_zigzagGraph_twoMap (G : RegGraph n Q) (H : RegGraph Q h)
    (hn : 0 < n) (hQ : 0 < Q) (hh : 0 < h) :
    ∃ Z : RegGraph (n * Q) (h * h), ∀ (X : Type u) [MetricSpace X],
      ∀ {κ β : ℝ}, 0 ≤ κ → 0 ≤ β →
        HasTwoMapBound G.M X κ → HasTwoMapBound H.M X β →
        HasTwoMapBound Z.M X (κ * β ^ 2) := by
  have hQ0 : (Q : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hQ.ne'
  have hN : ∀ u v, (Fintype.card (Fin Q) : ℝ) * G.M u v = G.A u v := by
    intro u v
    simp only [Fintype.card_fin, RegGraph.M]
    field_simp [hQ0]
  have hrow : ∀ u, ∑ v, G.A u v = Fintype.card (Fin Q) := by
    intro u
    simpa only [Fintype.card_fin] using G.reg u
  obtain ⟨μ, hμ, hR⟩ := exists_realising G.A G.symm hN hrow
  exact ⟨zigzagGraph H μ hμ, fun X _ _ _ hκ hβ hG hH =>
    zigzagGraph_twoMap_bound H hh μ hμ hR hn hQ hκ hβ hG hH⟩

/-- A one-map corollary with correctly sized ports.  The chosen lazy-base
realization has degree `2 * Q`, and this construction uses a cloud on that
many vertices.  Lazifying that cloud gives output degree `(2 * h)^2`.
The matching is constructed for the lazy base, not reused from the old one. -/
theorem exists_lazy_zigzagGraph (G : RegGraph n Q) (H : RegGraph (2 * Q) h)
    (hn : 0 < n) (hQ : 0 < Q) (hh : 0 < h) :
    ∃ Z : RegGraph (n * (2 * Q)) ((2 * h) * (2 * h)),
      ∀ (X : Type u) [MetricSpace X], ∀ {κ β : ℝ}, 0 ≤ κ → 0 ≤ β →
        HasBound G.M X κ → HasBound H.M X β →
        HasBound Z.M X ((8 * κ + 4) * (8 * β + 4) ^ 2) := by
  obtain ⟨Z, hZ⟩ := exists_zigzagGraph_twoMap G.lazyGraph H.lazyGraph
    hn (by omega) (by omega)
  refine ⟨Z, fun X _ κ β hκ hβ hG hH => ?_⟩
  have hG' : HasTwoMapBound G.lazyGraph.M X (8 * κ + 4) := by
    rw [G.lazyGraph_M hQ]
    exact hG.twoMap_lazy (G.symmStoch hQ) hκ
  have hH' : HasTwoMapBound H.lazyGraph.M X (8 * β + 4) := by
    rw [H.lazyGraph_M hh]
    exact hH.twoMap_lazy (H.symmStoch hh) hβ
  exact (hZ X (by positivity) (by positivity) hG' hH').hasBound

end C2Core
