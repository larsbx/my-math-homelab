/-
# A CAT(0) tensor-product bound with an absolute coefficient

For symmetric stochastic matrices `S,H`, two-map bounds `κ,β` imply
`HasTwoMapBound (tensorWalk S H) X (2 * max κ β)` in a complete CAT(0)
space.  The barycentre of each `H`-weighted row of the second map splits
the product energy into two nonnegative parts; the two coordinate bounds
and the squared triangle inequality then finish the proof.

This adapts the variance argument of Mendel--Naor, *Nonlinear spectral
calculus and super-expanders*, Lemma 8.2 (the lemma there concerns uniformly
convex Banach spaces).  The CAT(0) statement is derived here from `CAT0.p2`;
it is not imported as an axiom or claimed as a new result.
https://web.math.princeton.edu/~naor/homepage%20files/calculus.pdf

Only one-map bounds require actual lazification of both factors.  The raw
one-map tensor assertion is false for a product of two bipartite swaps.
The regular tensor graph retains both degrees (degree `d*h`, or `4*d*h`
after lazifying both factors); no degree-reducing amplifier is asserted.
-/
import C2Core.TwoMap

namespace C2Core

open Finset

variable {V W : Type*} [Fintype V] [Fintype W]
  {X : Type*} [MetricSpace X]

/-- Independent simultaneous transitions in the two coordinates. -/
noncomputable def tensorWalk (S : Matrix V V ℝ) (H : Matrix W W ℝ) :
    Matrix (V × W) (V × W) ℝ := fun p p' => S p.1 p'.1 * H p.2 p'.2

theorem tensorWalk_symmStoch {S : Matrix V V ℝ} {H : Matrix W W ℝ}
    (hS : IsSymmStoch S) (hH : IsSymmStoch H) : IsSymmStoch (tensorWalk S H) where
  nonneg p p' := mul_nonneg (hS.nonneg p.1 p'.1) (hH.nonneg p.2 p'.2)
  symm p p' := by simp only [tensorWalk, hS.symm p.1 p'.1, hH.symm p.2 p'.2]
  row p := by simp only [tensorWalk, Fintype.sum_prod_type, ← mul_sum, hH.row,
    mul_one, hS.row]

variable [DecidableEq V] [DecidableEq W]

/-- The tensor max bound uses the CAT(0) variance inequality and two-map
input bounds.  Empty vertex types are permitted and handled separately. -/
theorem CAT0.tensorWalk_twoMap_bound (hX : CAT0 X) [CompleteSpace X]
    {S : Matrix V V ℝ} {H : Matrix W W ℝ}
    (hS : IsSymmStoch S) (hH : IsSymmStoch H) {κ β : ℝ}
    (hκ : 0 ≤ κ) (hβ : 0 ≤ β)
    (hSb : HasTwoMapBound S X κ) (hHb : HasTwoMapBound H X β) :
    HasTwoMapBound (tensorWalk S H) X (2 * max κ β) := by
  intro x y
  by_cases hV : Fintype.card V = 0
  · simp [crossVar, crossEnergy, Fintype.card_prod, hV]
  by_cases hW : Fintype.card W = 0
  · simp [crossVar, crossEnergy, Fintype.card_prod, hW]
  set n : ℝ := (Fintype.card V : ℝ) with hnDef
  set m : ℝ := (Fintype.card W : ℝ) with hmDef
  have hn : 0 < n := Nat.cast_pos.2 (Nat.pos_of_ne_zero hV)
  have hm : 0 < m := Nat.cast_pos.2 (Nat.pos_of_ne_zero hW)
  have hcard : (Fintype.card (V × W) : ℝ) = n * m := by
    rw [Fintype.card_prod]
    push_cast
    rfl
  let b : V × W → X := fun p => hX.bary (hH.prob p.2) (fun r => y (p.1, r))
  let AV : ℝ := ∑ q : W, ∑ u : V, ∑ v : V, dist (x (u, q)) (b (v, q)) ^ 2
  let AW : ℝ := ∑ v : V, ∑ q : W, ∑ r : W, dist (b (v, q)) (y (v, r)) ^ 2
  let EV : ℝ := ∑ q : W, ∑ u : V, ∑ v : V,
    S u v * dist (x (u, q)) (b (v, q)) ^ 2
  let EW : ℝ := ∑ v : V, ∑ q : W, ∑ r : W,
    H q r * dist (b (v, q)) (y (v, r)) ^ 2
  have hEV0 : 0 ≤ EV := sum_nonneg fun q _ => sum_nonneg fun u _ =>
    sum_nonneg fun v _ => mul_nonneg (hS.nonneg u v) (sq_nonneg _)
  have hEW0 : 0 ≤ EW := sum_nonneg fun v _ => sum_nonneg fun q _ =>
    sum_nonneg fun r _ => mul_nonneg (hH.nonneg q r) (sq_nonneg _)
  have hmax0 : 0 ≤ max κ β := by
    simpa only [max_self] using max_le_max hκ hβ
  have hAV : AV ≤ κ * n * EV := by
    dsimp only [AV, EV]
    rw [mul_sum]
    refine sum_le_sum fun q _ => ?_
    have hb := hSb (fun u => x (u, q)) (fun v => b (v, q))
    simp only [crossVar, crossEnergy, ← hnDef] at hb
    rw [div_le_iff₀ (by positivity)] at hb
    calc (∑ u, ∑ v, dist (x (u, q)) (b (v, q)) ^ 2) ≤ _ := hb
      _ = _ := by field_simp [hn.ne']
  have hAW : AW ≤ β * m * EW := by
    dsimp only [AW, EW]
    rw [mul_sum]
    refine sum_le_sum fun v _ => ?_
    have hb := hHb (fun q => b (v, q)) (fun r => y (v, r))
    simp only [crossVar, crossEnergy, ← hmDef] at hb
    rw [div_le_iff₀ (by positivity)] at hb
    calc (∑ q, ∑ r, dist (b (v, q)) (y (v, r)) ^ 2) ≤ _ := hb
      _ = _ := by field_simp [hm.ne']
  have hfirst : (∑ p : V × W, ∑ p' : V × W,
      dist (x p) (b (p'.1, p.2)) ^ 2) = m * AV := by
    simp only [AV, Fintype.sum_prod_type, sum_const, card_univ, nsmul_eq_mul,
      ← hmDef, ← mul_sum]
    congr 1
    exact sum_comm
  have hsecond : (∑ p : V × W, ∑ p' : V × W,
      dist (b (p'.1, p.2)) (y p') ^ 2) = n * AW := by
    simp only [AW, Fintype.sum_prod_type, sum_const, card_univ, nsmul_eq_mul,
      ← hnDef]
    congr 1
    exact sum_comm
  have hpair : (∑ p : V × W, ∑ p' : V × W, dist (x p) (y p') ^ 2) ≤
      2 * m * AV + 2 * n * AW := by
    calc (∑ p : V × W, ∑ p' : V × W, dist (x p) (y p') ^ 2)
        ≤ ∑ p : V × W, ∑ p' : V × W,
            (2 * dist (x p) (b (p'.1, p.2)) ^ 2 +
              2 * dist (b (p'.1, p.2)) (y p') ^ 2) :=
          sum_le_sum fun p _ => sum_le_sum fun p' _ => sq_tri _ _ _
      _ = 2 * m * AV + 2 * n * AW := by
        simp only [sum_add_distrib, ← mul_sum]
        rw [hfirst, hsecond]
        ring
  -- Column stochasticity counts each cloud variance exactly once.
  have hcloud : (∑ q : W, ∑ u : V, ∑ v : V,
      S u v * Fw (H q) (fun r => y (v, r)) (b (v, q))) = EW := by
    calc (∑ q : W, ∑ u : V, ∑ v : V,
        S u v * Fw (H q) (fun r => y (v, r)) (b (v, q))) =
        ∑ q : W, ∑ v : V, Fw (H q) (fun r => y (v, r)) (b (v, q)) := by
          refine sum_congr rfl fun q _ => ?_
          rw [sum_comm]
          simp_rw [← sum_mul, hS.col, one_mul]
      _ = EW := by
        dsimp only [EW, Fw]
        rw [sum_comm]
  have henergy : (∑ p : V × W, ∑ p' : V × W,
      tensorWalk S H p p' * dist (x p) (y p') ^ 2) =
      ∑ q : W, ∑ u : V, ∑ v : V,
        S u v * Fw (H q) (fun r => y (v, r)) (x (u, q)) := by
    simp only [tensorWalk, Fintype.sum_prod_type, Fw, mul_sum, mul_assoc]
    rw [sum_comm]
  have hsplit : EV + EW ≤ ∑ p : V × W, ∑ p' : V × W,
      tensorWalk S H p p' * dist (x p) (y p') ^ 2 := by
    rw [henergy]
    calc EV + EW = ∑ q : W, ∑ u : V, ∑ v : V,
        S u v * (Fw (H q) (fun r => y (v, r)) (b (v, q)) +
          dist (x (u, q)) (b (v, q)) ^ 2) := by
            simp only [mul_add, sum_add_distrib, hcloud]
            change EV + EW = EW + EV
            ring
      _ ≤ _ := sum_le_sum fun q _ => sum_le_sum fun u _ => sum_le_sum fun v _ =>
        mul_le_mul_of_nonneg_left (hX.p2 (hH.prob q) (fun r => y (v, r))
          (x (u, q))) (hS.nonneg u v)
  have htotal : (∑ p : V × W, ∑ p' : V × W, dist (x p) (y p') ^ 2) ≤
      2 * n * m * (max κ β * (∑ p : V × W, ∑ p' : V × W,
        tensorWalk S H p p' * dist (x p) (y p') ^ 2)) := by
    calc (∑ p : V × W, ∑ p' : V × W, dist (x p) (y p') ^ 2)
        ≤ 2 * m * AV + 2 * n * AW := hpair
      _ ≤ 2 * m * (κ * n * EV) + 2 * n * (β * m * EW) :=
        add_le_add (mul_le_mul_of_nonneg_left hAV (by positivity))
          (mul_le_mul_of_nonneg_left hAW (by positivity))
      _ = 2 * n * m * (κ * EV + β * EW) := by ring
      _ ≤ 2 * n * m * (max κ β * EV + max κ β * EW) :=
        mul_le_mul_of_nonneg_left
          (add_le_add (mul_le_mul_of_nonneg_right (le_max_left κ β) hEV0)
            (mul_le_mul_of_nonneg_right (le_max_right κ β) hEW0)) (by positivity)
      _ = 2 * n * m * (max κ β * (EV + EW)) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_left hsplit hmax0) (by positivity)
  simp only [crossVar, crossEnergy, hcard]
  rw [div_le_iff₀ (by positivity)]
  calc (∑ p : V × W, ∑ p' : V × W, dist (x p) (y p') ^ 2)
      ≤ 2 * n * m * (max κ β * (∑ p : V × W, ∑ p' : V × W,
        tensorWalk S H p p' * dist (x p) (y p') ^ 2)) := htotal
    _ = _ := by field_simp [hn.ne', hm.ne']

/-- A one-map corollary must change both matrices by lazification.  Its
absolute leading coefficient does not remove the product's degree cost. -/
theorem CAT0.tensorWalk_lazy_bound (hX : CAT0 X) [CompleteSpace X]
    {S : Matrix V V ℝ} {H : Matrix W W ℝ}
    (hS : IsSymmStoch S) (hH : IsSymmStoch H) {κ β : ℝ}
    (hκ : 0 ≤ κ) (hβ : 0 ≤ β)
    (hSb : HasBound S X κ) (hHb : HasBound H X β) :
    HasBound (tensorWalk (lazy S) (lazy H)) X (16 * max κ β + 8) := by
  have ht := (hX.tensorWalk_twoMap_bound hS.lazy hH.lazy
    (by positivity : 0 ≤ 8 * κ + 4) (by positivity : 0 ≤ 8 * β + 4)
    (hSb.twoMap_lazy hS hκ) (hHb.twoMap_lazy hH hβ)).hasBound
  have he : 2 * max (8 * κ + 4) (8 * β + 4) = 16 * max κ β + 8 := by
    rcases le_total κ β with h | h
    · rw [max_eq_right h, max_eq_right (by linarith : 8 * κ + 4 ≤ 8 * β + 4)]
      ring
    · rw [max_eq_left h, max_eq_left (by linarith : 8 * β + 4 ≤ 8 * κ + 4)]
      ring
  simpa only [he] using ht

end C2Core
