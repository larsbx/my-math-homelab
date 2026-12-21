/-
# The nonlinear two-map zig-zag inequality

This formalizes the standard multiplicative product inequality in the existing
normalizations.  The proof averages deterministic two-map bounds over finite
independent mixtures; it does not import a graph-product axiom.

For nonempty vertex and cloud sets, a symmetric stochastic cloud matrix, and
an involutive port matching that realises the base matrix, the conclusion is
`HasTwoMapBound (zigzag H μ) X (κ * β^2)`.  The input constants are nonnegative.
The result is valid in every metric target; CAT(0) and completeness are not used.

This is the known theorem of Mendel--Naor, *Nonlinear spectral calculus and
super-expanders*, Theorem 1.3, with the repository's upper-bound predicates.
It retains the square of the cloud constant and supplies no cloud-independent
affine coefficient.  The final one-map corollary changes both matrices by
lazification and explicitly requires a matching realising the changed base.
-/
import C2Core.TwoMap
import C2Core.Projection

namespace C2Core

open Finset Matrix

section Mixtures

variable {I U : Type*} [Fintype I] [Fintype U] [DecidableEq I]

/-- A product probability measure has the prescribed coordinate marginals. -/
theorem sum_prod_weight_eval (w : I → U → ℝ) (hw : ∀ i, ∑ a, w i a = 1)
    (i : I) (f : U → ℝ) :
    (∑ a : I → U, (∏ j, w j (a j)) * f (a i)) = ∑ a, w i a * f a := by
  classical
  have he (a : I → U) : (∏ j, w j (a j)) * f (a i) =
      ∏ j, w j (a j) * (if j = i then f (a j) else 1) := by
    rw [prod_mul_distrib]
    simp
  simp_rw [he]
  rw [← Fintype.prod_sum (fun j a => w j a * (if j = i then f a else 1))]
  have hs (j : I) : (∑ a, w j a * (if j = i then f a else 1)) =
      if j = i then ∑ a, w i a * f a else 1 := by
    by_cases h : j = i
    · subst j; simp
    · simp [h, hw]
  simp_rw [hs]
  simp

variable {X : Type*} [MetricSpace X]

omit [DecidableEq I] in
/-- Clear the normalization of a two-map bound when the vertex set is nonempty. -/
theorem HasTwoMapBound.sum_le {M : Matrix I I ℝ} {γ : ℝ}
    (hb : HasTwoMapBound M X γ) (hI : 0 < Fintype.card I) (x y : I → X) :
    (∑ i, ∑ j, dist (x i) (y j) ^ 2) ≤
      γ * Fintype.card I * ∑ i, ∑ j, M i j * dist (x i) (y j) ^ 2 := by
  have hn : (0 : ℝ) < Fintype.card I := Nat.cast_pos.2 hI
  have h := hb x y
  unfold crossVar crossEnergy at h
  apply (div_le_iff₀ (sq_pos_of_pos hn)).1 at h
  convert h using 1
  field_simp

/-- A two-map bound also holds when each value of the first map is independently
drawn from a finite probability distribution. -/
theorem HasTwoMapBound.mixture_sum_le {M : Matrix I I ℝ} {γ : ℝ}
    (hb : HasTwoMapBound M X γ) (hI : 0 < Fintype.card I)
    (w : I → U → ℝ) (hw0 : ∀ i a, 0 ≤ w i a) (hw : ∀ i, ∑ a, w i a = 1)
    (x : I → U → X) (y : I → X) :
    (∑ i, ∑ j, ∑ a, w i a * dist (x i a) (y j) ^ 2) ≤
      γ * Fintype.card I * ∑ i, ∑ j, ∑ a,
        w i a * (M i j * dist (x i a) (y j) ^ 2) := by
  classical
  have h := sum_le_sum (s := (univ : Finset (I → U))) fun a _ =>
    mul_le_mul_of_nonneg_left (hb.sum_le hI (fun i => x i (a i)) y)
      (prod_nonneg (s := univ) fun i _ => hw0 i (a i))
  have hleft : (∑ a : I → U, (∏ i, w i (a i)) *
      ∑ i, ∑ j, dist (x i (a i)) (y j) ^ 2) =
      ∑ i, ∑ j, ∑ a, w i a * dist (x i a) (y j) ^ 2 := by
    simp only [mul_sum]
    rw [sum_comm]
    refine sum_congr rfl fun i _ => ?_
    rw [sum_comm]
    exact sum_congr rfl fun j _ =>
      sum_prod_weight_eval w hw i (fun a => dist (x i a) (y j) ^ 2)
  have hright : (∑ a : I → U, (∏ i, w i (a i)) *
      (γ * Fintype.card I * ∑ i, ∑ j, M i j * dist (x i (a i)) (y j) ^ 2)) =
      γ * Fintype.card I * ∑ i, ∑ j, ∑ a,
        w i a * (M i j * dist (x i a) (y j) ^ 2) := by
    have he (a : I → U) : (∏ i, w i (a i)) *
        (γ * Fintype.card I * ∑ i, ∑ j, M i j * dist (x i (a i)) (y j) ^ 2) =
        γ * Fintype.card I * ((∏ i, w i (a i)) *
          ∑ i, ∑ j, M i j * dist (x i (a i)) (y j) ^ 2) := by ring
    simp only [he, ← mul_sum]
    congr 1
    simp only [mul_sum]
    rw [sum_comm]
    refine sum_congr rfl fun i _ => ?_
    rw [sum_comm]
    exact sum_congr rfl fun j _ =>
      sum_prod_weight_eval w hw i (fun a => M i j * dist (x i a) (y j) ^ 2)
  rwa [hleft, hright] at h

end Mixtures

section Zigzag

variable {V W : Type*} [Fintype V] [Fintype W] [DecidableEq V] [DecidableEq W]
  {X : Type*} [MetricSpace X]

private theorem sum_last_first {I J K : Type*} [Fintype I] [Fintype J] [Fintype K]
    (f : I → J → K → ℝ) :
    (∑ i, ∑ j, ∑ k, f i j k) = ∑ k, ∑ i, ∑ j, f i j k := by
  calc (∑ i, ∑ j, ∑ k, f i j k) = ∑ i, ∑ k, ∑ j, f i j k :=
      sum_congr rfl fun _ _ => sum_comm
    _ = _ := sum_comm

private theorem sum_four_mix {I J K L : Type*} [Fintype I] [Fintype J]
    [Fintype K] [Fintype L] (f : I → J → K → L → ℝ) :
    (∑ i, ∑ j, ∑ k, ∑ l, f i j k l) = ∑ j, ∑ l, ∑ i, ∑ k, f i j k l := by
  rw [sum_comm]
  exact sum_congr rfl fun _ _ => sum_last_first _

private theorem sum_pair_pair {I J K L : Type*} [Fintype I] [Fintype J]
    [Fintype K] [Fintype L] (f : I → J → K → L → ℝ) :
    (∑ i, ∑ j, ∑ k, ∑ l, f i j k l) = ∑ k, ∑ l, ∑ i, ∑ j, f i j k l := by
  simpa only [Fintype.sum_prod_type] using
    (sum_comm (s := (univ : Finset (I × J))) (t := (univ : Finset (K × L)))
      (f := fun p q => f p.1 p.2 q.1 q.2))

omit [DecidableEq V] [DecidableEq W] in
/-- Average a base two-map inequality over the two cloud labels. -/
theorem HasTwoMapBound.cloud_sum_le {S : Matrix V V ℝ} {κ : ℝ}
    (hS : HasTwoMapBound S X κ) (hV : 0 < Fintype.card V)
    (x y : V × W → X) :
    (∑ p, ∑ q, dist (x p) (y q) ^ 2) ≤
      κ * Fintype.card V *
        ∑ u, ∑ v, S u v * ∑ a, ∑ b, dist (x (u,a)) (y (v,b)) ^ 2 := by
  have h := sum_le_sum (s := (univ : Finset W)) fun a _ =>
    sum_le_sum (s := (univ : Finset W)) fun b _ =>
      hS.sum_le hV (fun u => x (u,a)) (fun v => y (v,b))
  rw [show (∑ p, ∑ q, dist (x p) (y q) ^ 2) =
      ∑ a, ∑ b, ∑ u, ∑ v, dist (x (u,a)) (y (v,b)) ^ 2 by
        simp only [Fintype.sum_prod_type]
        exact sum_four_mix _]
  simp only [← mul_sum] at h
  have he : (∑ u, ∑ v, S u v * ∑ a, ∑ b, dist (x (u,a)) (y (v,b)) ^ 2) =
      ∑ a, ∑ b, ∑ u, ∑ v, S u v * dist (x (u,a)) (y (v,b)) ^ 2 := by
    simp only [mul_sum]
    exact sum_pair_pair _
  rw [he]
  exact h

/-- Expanding the standard product gives the two independently chosen cloud steps
at the two ends of each matched port. -/
theorem zigzag_cross_sum (H : Matrix W W ℝ) (μ : V × W ≃ V × W)
    (x y : V × W → X) :
    (∑ p, ∑ q, zigzag H μ p q * dist (x p) (y q) ^ 2) =
      ∑ r : V × W, ∑ a, ∑ b,
        H a r.2 * H (μ r).2 b * dist (x (r.1,a)) (y ((μ r).1,b)) ^ 2 := by
  simp only [zigzag_apply, sum_mul]
  rw [sum_last_first]
  refine sum_congr rfl fun r _ => ?_
  simp only [Fintype.sum_prod_type, inner]
  simp only [ite_mul, zero_mul, mul_ite, mul_zero]
  simp

omit [DecidableEq V] [DecidableEq W] in
private theorem sum_matching_reindex (μ : V × W ≃ V × W)
    (hμ : ∀ p, μ (μ p) = p) (f : (V × W) → (V × W) → ℝ) :
    (∑ p, f p (μ p)) = ∑ p, f (μ p) p := by
  simpa only [hμ] using (μ.sum_comp (fun p => f p (μ p))).symm

/-- The standard nonlinear zig-zag theorem for the actual port matrices:
the two-map base bound is multiplied by the square of the two-map cloud bound.
It is valid for every metric target. -/
theorem HasTwoMapBound.zigzag {S : Matrix V V ℝ} {H : Matrix W W ℝ}
    {μ : V × W ≃ V × W} (hμ : ∀ p, μ (μ p) = p) (hR : Realises μ S)
    (hH : IsSymmStoch H) (hV : 0 < Fintype.card V) (hW : 0 < Fintype.card W)
    {κ β : ℝ} (hκ : 0 ≤ κ) (hβ : 0 ≤ β)
    (hS : HasTwoMapBound S X κ) (hB : HasTwoMapBound H X β) :
    HasTwoMapBound (zigzag H μ) X (κ * β ^ 2) := by
  intro x y
  have hn : (0 : ℝ) < Fintype.card V := Nat.cast_pos.2 hV
  have hm : (0 : ℝ) < Fintype.card W := Nat.cast_pos.2 hW
  let D (u : V) (a : W) (v : V) (b : W) := dist (x (u,a)) (y (v,b)) ^ 2
  let A₁ := ∑ r : V × W, ∑ a, ∑ b, D r.1 a (μ r).1 b
  let A₂ := ∑ r : V × W, ∑ a, ∑ b, H a r.2 * D r.1 a (μ r).1 b
  let A₃ := ∑ r : V × W, ∑ a, ∑ b,
    H a r.2 * H (μ r).2 b * D r.1 a (μ r).1 b
  have hbase : (∑ p, ∑ q, dist (x p) (y q) ^ 2) ≤
      (κ * Fintype.card V / Fintype.card W) * A₁ := by
    have hb := hS.cloud_sum_le (W := W) hV x y
    have he : (∑ u, ∑ v, S u v * ∑ a, ∑ b, D u a v b) =
        (1 / Fintype.card W) * A₁ := by
      simp_rw [realises_sum hR hW]
      simp only [A₁, Fintype.sum_prod_type, ← mul_sum]
    change (∑ p, ∑ q, dist (x p) (y q) ^ 2) ≤
      κ * Fintype.card V * (∑ u, ∑ v, S u v * ∑ a, ∑ b, D u a v b) at hb
    rw [he] at hb
    convert hb using 1
    ring
  have hfirst : A₁ ≤ β * Fintype.card W * A₂ := by
    have hc (u : V) (b : W) : (∑ q, ∑ a, D u a (μ (u,q)).1 b) ≤
        β * Fintype.card W * ∑ q, ∑ a, H a q * D u a (μ (u,q)).1 b := by
      calc (∑ q, ∑ a, D u a (μ (u,q)).1 b)
          = ∑ a, ∑ q, D u a (μ (u,q)).1 b := sum_comm
        _ ≤ β * Fintype.card W * ∑ a, ∑ q, H a q * D u a (μ (u,q)).1 b :=
          hB.sum_le hW (fun a => x (u,a)) (fun q => y ((μ (u,q)).1,b))
        _ = _ := by congr 1; exact sum_comm
    have h := sum_le_sum (s := (univ : Finset V)) fun u _ =>
      sum_le_sum (s := (univ : Finset W)) fun b _ => hc u b
    simp only [← mul_sum] at h
    have he₁ : A₁ = ∑ u, ∑ b, ∑ q, ∑ a, D u a (μ (u,q)).1 b := by
      unfold A₁
      rw [Fintype.sum_prod_type]
      exact sum_congr rfl fun u _ => sum_last_first _
    have he₂ : A₂ = ∑ u, ∑ b, ∑ q, ∑ a, H a q * D u a (μ (u,q)).1 b := by
      unfold A₂
      rw [Fintype.sum_prod_type]
      exact sum_congr rfl fun u _ => sum_last_first _
    rw [he₁, he₂]
    exact h
  have hsecond : A₂ ≤ β * Fintype.card W * A₃ := by
    have hc (v : V) := hB.mixture_sum_le hW
      (fun r a => H a (μ (v,r)).2)
      (fun r a => hH.nonneg a (μ (v,r)).2)
      (fun r => hH.col (μ (v,r)).2)
      (fun r a => x ((μ (v,r)).1,a)) (fun b => y (v,b))
    have h := sum_le_sum (s := (univ : Finset V)) fun v _ => hc v
    simp only [← mul_sum] at h
    have he₂ : A₂ = ∑ v, ∑ r, ∑ b, ∑ a,
        H a (μ (v,r)).2 * D (μ (v,r)).1 a v b := by
      unfold A₂
      rw [sum_matching_reindex μ hμ
        (fun p q => ∑ a, ∑ b, H a p.2 * D p.1 a q.1 b)]
      rw [Fintype.sum_prod_type]
      exact sum_congr rfl fun v _ => sum_congr rfl fun r _ => sum_comm
    have he₃ : A₃ = ∑ v, ∑ r, ∑ b, ∑ a,
        H a (μ (v,r)).2 * (H r b * D (μ (v,r)).1 a v b) := by
      unfold A₃
      rw [sum_matching_reindex μ hμ
        (fun p q => ∑ a, ∑ b, H a p.2 * H q.2 b * D p.1 a q.1 b)]
      rw [Fintype.sum_prod_type]
      refine sum_congr rfl fun v _ => sum_congr rfl fun r _ => ?_
      rw [sum_comm]
      exact sum_congr rfl fun b _ => sum_congr rfl fun a _ => mul_assoc _ _ _
    rw [he₂, he₃]
    exact h
  have hcoef : 0 ≤ κ * Fintype.card V / Fintype.card W := by positivity
  have hsum : (∑ p, ∑ q, dist (x p) (y q) ^ 2) ≤
      (κ * Fintype.card V / Fintype.card W) *
        (β * Fintype.card W * (β * Fintype.card W * A₃)) :=
    hbase.trans (mul_le_mul_of_nonneg_left
      (hfirst.trans (mul_le_mul_of_nonneg_left hsecond (by positivity))) hcoef)
  unfold crossVar crossEnergy
  rw [Fintype.card_prod, Nat.cast_mul, zigzag_cross_sum]
  change (∑ p, ∑ q, dist (x p) (y q) ^ 2) / (Fintype.card V * Fintype.card W : ℝ) ^ 2 ≤
    (κ * β ^ 2) * (A₃ / (Fintype.card V * Fintype.card W))
  apply (div_le_iff₀ (sq_pos_of_pos (mul_pos hn hm))).2
  convert hsum using 1
  field_simp

/-- A one-map corollary using the existing lazy comparison.  Both matrices are
lazified: the port matching must realise `lazy S`, and the cloud is `lazy H`.
This does not identify one-map and two-map bounds on the original matrices. -/
theorem HasBound.zigzag_lazy {S : Matrix V V ℝ} {H : Matrix W W ℝ}
    {μ : V × W ≃ V × W} (hμ : ∀ p, μ (μ p) = p) (hR : Realises μ (lazy S))
    (hS : IsSymmStoch S) (hH : IsSymmStoch H)
    (hV : 0 < Fintype.card V) (hW : 0 < Fintype.card W)
    {κ β : ℝ} (hκ : 0 ≤ κ) (hβ : 0 ≤ β)
    (hbase : HasBound S X κ) (hcloud : HasBound H X β) :
    HasBound (zigzag (lazy H) μ) X ((8 * κ + 4) * (8 * β + 4) ^ 2) := by
  exact (HasTwoMapBound.zigzag hμ hR hH.lazy hV hW (by positivity)
    (by positivity) (hbase.twoMap_lazy hS hκ) (hcloud.twoMap_lazy hH hβ)).hasBound

end Zigzag

end C2Core
