/-
# A valid additive graph-product inequality for every metric target

The normalized Cartesian matrix is

  `cartesian S H = ½ (S ⊗ I) + ½ (I ⊗ H)`.

It has bound `4 * max κ β` when `S` has bound `κ` and `H` has bound `β`,
in every metric space.  Insert `x (v,q)` between `x (u,q)` and `x (v,r)`,
apply the squared triangle inequality, and use the two coordinate bounds.
For nonnegative input bounds this also gives `4κ + 4β`.

This is a positive additive inequality, but it does not supply the degree
reduction needed by the fixed-length adapter.  For input degree `Q` and cloud
degree `h`, the usual exact realization has degree `b = 2Qh`.  It can fit the
bare additive-product interface, but its room condition `Q ≥ 2t(2b)^t` is
impossible for positive `Q,h,t`.  No `Amplifier` instance is claimed.
-/
import C2Core.Cesaro

namespace C2Core

open Finset

variable {V W : Type*} [Fintype V] [DecidableEq V] [Fintype W] [DecidableEq W]
  {X : Type*} [MetricSpace X]

/-- The normalized Cartesian matrix `½ (S ⊗ I) + ½ (I ⊗ H)`. -/
noncomputable def cartesian (S : Matrix V V ℝ) (H : Matrix W W ℝ) :
    Matrix (V × W) (V × W) ℝ := fun p p' =>
  ((if p.2 = p'.2 then S p.1 p'.1 else 0) +
    (if p.1 = p'.1 then H p.2 p'.2 else 0)) / 2

theorem cartesian_symmStoch {S : Matrix V V ℝ} {H : Matrix W W ℝ}
    (hS : IsSymmStoch S) (hH : IsSymmStoch H) : IsSymmStoch (cartesian S H) where
  nonneg p p' := by
    unfold cartesian
    have hs := hS.nonneg p.1 p'.1
    have hh := hH.nonneg p.2 p'.2
    split_ifs <;> linarith
  symm p p' := by
    simp only [cartesian, eq_comm (a := p.1), eq_comm (a := p.2),
      hS.symm p.1 p'.1, hH.symm p.2 p'.2]
  row p := by
    simp [cartesian, Fintype.sum_prod_type, sum_add_distrib, ← sum_div,
      hS.row, hH.row]

/-- Cartesian product inequality.  Only the metric triangle inequality is used;
there is no CAT(0), completeness, or linear-space hypothesis. -/
theorem cartesian_bound {S : Matrix V V ℝ} {H : Matrix W W ℝ}
    (hS : IsSymmStoch S) (hH : IsSymmStoch H) {κ β : ℝ}
    (hSb : HasBound S X κ) (hHb : HasBound H X β) :
    HasBound (cartesian S H) X (4 * max κ β) := by
  intro x
  by_cases hV : Fintype.card V = 0
  · simp [varE, energy, Fintype.card_prod, hV]
  by_cases hW : Fintype.card W = 0
  · simp [varE, energy, Fintype.card_prod, hW]
  set n : ℝ := (Fintype.card V : ℝ) with hnDef
  set m : ℝ := (Fintype.card W : ℝ) with hmDef
  have hn : 0 < n := Nat.cast_pos.2 (Nat.pos_of_ne_zero hV)
  have hm : 0 < m := Nat.cast_pos.2 (Nat.pos_of_ne_zero hW)
  have hcard : (Fintype.card (V × W) : ℝ) = n * m := by
    rw [Fintype.card_prod]
    push_cast
    rfl
  let AV : ℝ := ∑ q : W, ∑ u : V, ∑ v : V, dist (x (u, q)) (x (v, q)) ^ 2
  let AW : ℝ := ∑ u : V, ∑ q : W, ∑ r : W, dist (x (u, q)) (x (u, r)) ^ 2
  let EV : ℝ := ∑ q : W, ∑ u : V, ∑ v : V,
    S u v * dist (x (u, q)) (x (v, q)) ^ 2
  let EW : ℝ := ∑ u : V, ∑ q : W, ∑ r : W,
    H q r * dist (x (u, q)) (x (u, r)) ^ 2
  have hEV0 : 0 ≤ EV := sum_nonneg fun q _ => sum_nonneg fun u _ =>
    sum_nonneg fun v _ => mul_nonneg (hS.nonneg u v) (sq_nonneg _)
  have hEW0 : 0 ≤ EW := sum_nonneg fun u _ => sum_nonneg fun q _ =>
    sum_nonneg fun r _ => mul_nonneg (hH.nonneg q r) (sq_nonneg _)
  -- Sum the given inequalities over the other coordinate.
  have hAV : AV ≤ κ * n * EV := by
    dsimp only [AV, EV]
    rw [mul_sum]
    refine sum_le_sum fun q _ => ?_
    have hb := hSb (fun u => x (u, q))
    simp only [varE, energy, ← hnDef] at hb
    rw [div_le_iff₀ (by positivity)] at hb
    calc (∑ u, ∑ v, dist (x (u, q)) (x (v, q)) ^ 2) ≤ _ := hb
      _ = _ := by field_simp [hn.ne']
  have hAW : AW ≤ β * m * EW := by
    dsimp only [AW, EW]
    rw [mul_sum]
    refine sum_le_sum fun u _ => ?_
    have hb := hHb (fun q => x (u, q))
    simp only [varE, energy, ← hmDef] at hb
    rw [div_le_iff₀ (by positivity)] at hb
    calc (∑ q, ∑ r, dist (x (u, q)) (x (u, r)) ^ 2) ≤ _ := hb
      _ = _ := by field_simp [hm.ne']
  -- Inserting the intermediate point separates the two coordinate variances.
  have hfirst : (∑ p : V × W, ∑ p' : V × W,
      dist (x p) (x (p'.1, p.2)) ^ 2) = m * AV := by
    simp only [AV, Fintype.sum_prod_type, sum_const, card_univ, nsmul_eq_mul,
      ← hmDef, ← mul_sum]
    congr 1
    exact sum_comm
  have hsecond : (∑ p : V × W, ∑ p' : V × W,
      dist (x (p'.1, p.2)) (x p') ^ 2) = n * AW := by
    simp only [AW, Fintype.sum_prod_type, sum_const, card_univ, nsmul_eq_mul,
      ← hnDef]
    congr 1
    exact sum_comm
  have hpair : (∑ p : V × W, ∑ p' : V × W, dist (x p) (x p') ^ 2) ≤
      2 * m * AV + 2 * n * AW := by
    calc (∑ p : V × W, ∑ p' : V × W, dist (x p) (x p') ^ 2)
        ≤ ∑ p : V × W, ∑ p' : V × W,
            (2 * dist (x p) (x (p'.1, p.2)) ^ 2 +
              2 * dist (x (p'.1, p.2)) (x p') ^ 2) :=
          sum_le_sum fun p _ => sum_le_sum fun p' _ => sq_tri _ _ _
      _ = 2 * m * AV + 2 * n * AW := by
        simp only [sum_add_distrib, ← mul_sum]
        rw [hfirst, hsecond]
        ring
  -- The matrix energy is exactly half the sum of the coordinate energies.
  have efirst : (∑ p : V × W, ∑ p' : V × W,
      (if p.2 = p'.2 then S p.1 p'.1 else 0) * dist (x p) (x p') ^ 2) = EV := by
    simp only [EV, Fintype.sum_prod_type, ite_mul, zero_mul,
      sum_ite_eq, mem_univ, if_true]
    exact sum_comm
  have esecond : (∑ p : V × W, ∑ p' : V × W,
      (if p.1 = p'.1 then H p.2 p'.2 else 0) * dist (x p) (x p') ^ 2) = EW := by
    simp only [EW, Fintype.sum_prod_type, ite_mul, zero_mul,
      sum_ite_irrel, sum_const_zero, sum_ite_eq, mem_univ, if_true]
  have henergy : (∑ p : V × W, ∑ p' : V × W,
      cartesian S H p p' * dist (x p) (x p') ^ 2) = (EV + EW) / 2 := by
    simp only [cartesian, add_div, add_mul, div_mul_eq_mul_div,
      sum_add_distrib, ← sum_div, efirst, esecond]
  have htotal : (∑ p : V × W, ∑ p' : V × W, dist (x p) (x p') ^ 2) ≤
      2 * n * m * (max κ β * (EV + EW)) := by
    calc (∑ p : V × W, ∑ p' : V × W, dist (x p) (x p') ^ 2)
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
  simp only [varE, energy, hcard, henergy]
  rw [div_le_iff₀ (by positivity)]
  calc (∑ p : V × W, ∑ p' : V × W, dist (x p) (x p') ^ 2)
      ≤ 2 * n * m * (max κ β * (EV + EW)) := htotal
    _ = _ := by field_simp [hn.ne', hm.ne']; ring

/-- An explicitly additive version.  This does not assert a fixed-degree
amplifier: the Cartesian operation retains both coordinate transitions. -/
theorem cartesian_bound_additive {S : Matrix V V ℝ} {H : Matrix W W ℝ}
    (hS : IsSymmStoch S) (hH : IsSymmStoch H) {κ β : ℝ}
    (hκ : 0 ≤ κ) (hβ : 0 ≤ β) (hSb : HasBound S X κ) (hHb : HasBound H X β) :
    HasBound (cartesian S H) X (4 * κ + 4 * β) := by
  intro x
  have hb := cartesian_bound hS hH hSb hHb x
  have hm : max κ β ≤ κ + β := max_le (by linarith) (by linarith)
  have hco : 4 * max κ β ≤ 4 * κ + 4 * β := by linarith
  have he : 0 ≤ energy (cartesian S H) x := by
    unfold energy
    exact div_nonneg (sum_nonneg fun p _ => sum_nonneg fun p' _ =>
      mul_nonneg ((cartesian_symmStoch hS hH).nonneg p p') (sq_nonneg _))
      (Nat.cast_nonneg _)
  exact hb.trans (mul_le_mul_of_nonneg_right hco he)

end C2Core
