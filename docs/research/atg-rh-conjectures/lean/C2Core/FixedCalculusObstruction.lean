/-
# Fixed-length calculus does not remove the unrestricted cloud obstruction

For every metric target, a symmetric stochastic walk satisfies
`energy (A^t) x ≤ t^2 * energy A x`.  This is the elementary path bound,
not a CAT(0) spectral-calculus improvement.  Consequently a lazy Cesàro
stage of any fixed positive length changes the energy by at most `t^2/2`.
This reverse comparison transports a post-calculus Poincaré bound back
to the product and lets the existing slow-cloud obstructions apply.

The statements concern the actual unrounded Cesàro matrix.  They do not
claim a corresponding comparison for a separate rounding operation.
-/
import C2Core.SlowCloud

namespace C2Core

open Finset Matrix

variable {V : Type*} [Fintype V] [DecidableEq V]
  {X : Type*} [MetricSpace X]

omit [DecidableEq V] in
theorem IsSymmStoch.energy_nonneg {A : Matrix V V ℝ} (hA : IsSymmStoch A)
    (x : V → X) : 0 ≤ energy A x := by
  unfold energy
  exact div_nonneg (sum_nonneg fun i _ => sum_nonneg fun j _ =>
    mul_nonneg (hA.nonneg i j) (sq_nonneg _)) (Nat.cast_nonneg _)

private theorem weighted_sq_tri {r : ℝ} (hr : 0 ≤ r) (a b c : X) :
    r * dist a c ^ 2 ≤ (r + 1) * dist a b ^ 2 +
      r * (r + 1) * dist b c ^ 2 := by
  have hsq : dist a c ^ 2 ≤ (dist a b + dist b c) ^ 2 :=
    pow_le_pow_left₀ dist_nonneg (dist_triangle a b c) 2
  have hmul := mul_le_mul_of_nonneg_left hsq hr
  nlinarith [sq_nonneg (dist a b - r * dist b c)]

/-- Weighted two-segment comparison for the product of stochastic matrices.
The product itself need not be symmetric. -/
theorem energy_mul_weighted {A B : Matrix V V ℝ}
    (hA : IsSymmStoch A) (hB : IsSymmStoch B) {r : ℝ} (hr : 0 ≤ r)
    (x : V → X) :
    r * energy (A * B) x ≤ (r + 1) * energy A x +
      r * (r + 1) * energy B x := by
  have hleft : (∑ i, ∑ k, ∑ j,
      A i k * B k j * dist (x i) (x k) ^ 2) =
      ∑ i, ∑ k, A i k * dist (x i) (x k) ^ 2 := by
    refine sum_congr rfl fun i _ => sum_congr rfl fun k _ => ?_
    simp only [mul_assoc, ← mul_sum, ← sum_mul, hB.row, one_mul]
  have hright : (∑ i, ∑ k, ∑ j,
      A i k * B k j * dist (x k) (x j) ^ 2) =
      ∑ k, ∑ j, B k j * dist (x k) (x j) ^ 2 := by
    rw [sum_comm]
    refine sum_congr rfl fun k _ => ?_
    rw [sum_comm]
    refine sum_congr rfl fun j _ => ?_
    simp only [mul_assoc, ← sum_mul, hA.col, one_mul]
  have hs : r * (∑ i, ∑ j, (A * B) i j * dist (x i) (x j) ^ 2) ≤
      (r + 1) * (∑ i, ∑ j, A i j * dist (x i) (x j) ^ 2) +
      r * (r + 1) * (∑ i, ∑ j, B i j * dist (x i) (x j) ^ 2) := by
    calc r * (∑ i, ∑ j, (A * B) i j * dist (x i) (x j) ^ 2)
        = ∑ i, ∑ k, ∑ j, A i k * B k j * (r * dist (x i) (x j) ^ 2) := by
          simp only [Matrix.mul_apply, sum_mul, mul_sum]
          refine sum_congr rfl fun i _ => ?_
          rw [sum_comm]
          exact sum_congr rfl fun k _ => sum_congr rfl fun j _ => by ring
      _ ≤ ∑ i, ∑ k, ∑ j, A i k * B k j *
          ((r + 1) * dist (x i) (x k) ^ 2 +
            r * (r + 1) * dist (x k) (x j) ^ 2) := by
          exact sum_le_sum fun i _ => sum_le_sum fun k _ => sum_le_sum fun j _ =>
            mul_le_mul_of_nonneg_left (weighted_sq_tri hr _ _ _)
              (mul_nonneg (hA.nonneg i k) (hB.nonneg k j))
      _ = _ := by
          have he (i k j : V) : A i k * B k j *
              ((r + 1) * dist (x i) (x k) ^ 2 +
                r * (r + 1) * dist (x k) (x j) ^ 2) =
              (r + 1) * (A i k * B k j * dist (x i) (x k) ^ 2) +
                r * (r + 1) * (A i k * B k j * dist (x k) (x j) ^ 2) := by ring
          simp only [he, sum_add_distrib, ← mul_sum, hleft, hright]
  have hd := div_le_div_of_nonneg_right hs (Nat.cast_nonneg (Fintype.card V) :
    (0 : ℝ) ≤ Fintype.card V)
  simpa only [energy, add_div, mul_div_assoc] using hd

/-- The elementary path comparison holds in every metric space. -/
theorem energy_pow_le_sq {A : Matrix V V ℝ} (hA : IsSymmStoch A)
    (x : V → X) (t : ℕ) : energy (A ^ t) x ≤ (t : ℝ) ^ 2 * energy A x := by
  induction t with
  | zero => simp [energy, Matrix.one_apply]
  | succ t ih =>
    by_cases ht : t = 0
    · subst t
      simp
    have htR : (0 : ℝ) < t := Nat.cast_pos.2 (Nat.pos_of_ne_zero ht)
    have hm := energy_mul_weighted (hA.pow t) hA htR.le x
    have hi := mul_le_mul_of_nonneg_left ih (show 0 ≤ (t : ℝ) + 1 by positivity)
    rw [← pow_succ] at hm
    push_cast
    have hpoly : ((t : ℝ) + 1) * ((t : ℝ) ^ 2 * energy A x) +
        (t : ℝ) * ((t : ℝ) + 1) * energy A x =
        (t : ℝ) * (((t : ℝ) + 1) ^ 2 * energy A x) := by ring
    exact (mul_le_mul_iff_right₀ htR).1 (hm.trans
      ((add_le_add_right hi _).trans_eq hpoly))

theorem energy_cesaro (A : Matrix V V ℝ) (x : V → X) (t : ℕ) :
    energy (cesaro A t) x = (1 / (t : ℝ)) *
      ∑ h ∈ Icc 1 t, energy (A ^ h) x := by
  have he (i j : V) : cesaro A t i j * dist (x i) (x j) ^ 2 =
      (1 / (t : ℝ)) * ∑ h ∈ Icc 1 t,
        (A ^ h) i j * dist (x i) (x j) ^ 2 := by
    simp only [cesaro, Matrix.smul_apply, Matrix.sum_apply, smul_eq_mul,
      sum_mul, mul_assoc]
  have hs : (∑ i, ∑ j, ∑ h ∈ Icc 1 t,
      (A ^ h) i j * dist (x i) (x j) ^ 2) =
      ∑ h ∈ Icc 1 t, ∑ i, ∑ j, (A ^ h) i j * dist (x i) (x j) ^ 2 := by
    calc (∑ i, ∑ j, ∑ h ∈ Icc 1 t,
        (A ^ h) i j * dist (x i) (x j) ^ 2)
        = ∑ i, ∑ h ∈ Icc 1 t, ∑ j, (A ^ h) i j * dist (x i) (x j) ^ 2 :=
          sum_congr rfl fun i _ => sum_comm
      _ = _ := sum_comm
  simp only [energy, he, ← mul_sum, hs, ← sum_div, mul_div_assoc]

/-- A coarse upper energy bound sufficient for every fixed-length obstruction. -/
theorem energy_cesaro_le_sq {A : Matrix V V ℝ} (hA : IsSymmStoch A)
    (x : V → X) {t : ℕ} (ht : 0 < t) :
    energy (cesaro A t) x ≤ (t : ℝ) ^ 2 * energy A x := by
  rw [energy_cesaro]
  have htR : (0 : ℝ) < t := Nat.cast_pos.2 ht
  calc (1 / (t : ℝ)) * ∑ h ∈ Icc 1 t, energy (A ^ h) x
      ≤ (1 / (t : ℝ)) * ∑ _h ∈ Icc 1 t, (t : ℝ) ^ 2 * energy A x := by
        refine mul_le_mul_of_nonneg_left (sum_le_sum fun h hh => ?_) (by positivity)
        exact (energy_pow_le_sq hA x h).trans
          (mul_le_mul_of_nonneg_right
            (pow_le_pow_left₀ (Nat.cast_nonneg h)
              (by exact_mod_cast (mem_Icc.1 hh).2) 2) (hA.energy_nonneg x))
    _ = (t : ℝ) ^ 2 * energy A x := by
      simp only [sum_const, nsmul_eq_mul, Nat.card_Icc, Nat.add_sub_cancel]
      field_simp

/-- Laziness halves one-map energy, since diagonal steps contribute zero. -/
theorem energy_lazy (A : Matrix V V ℝ) (x : V → X) :
    energy (lazy A) x = energy A x / 2 := by
  simp only [energy, lazy, add_div, add_mul, div_mul_eq_mul_div,
    sum_add_distrib, ← sum_div, Matrix.one_apply, ite_mul, one_mul, zero_mul,
    sum_ite_eq, mem_univ, if_true, dist_self, zero_pow (by omega : 2 ≠ 0),
    zero_div, zero_add]
  ring

/-- Every fixed-length lazy Cesàro stage increases energy by at most `t²/2`.
This bound is valid for arbitrary metric targets and is deliberately not sharp. -/
theorem energy_cesaro_lazy_le_sq {A : Matrix V V ℝ} (hA : IsSymmStoch A)
    (x : V → X) {t : ℕ} (ht : 0 < t) :
    energy (cesaro (lazy A) t) x ≤ ((t : ℝ) ^ 2 / 2) * energy A x := by
  calc energy (cesaro (lazy A) t) x ≤ (t : ℝ) ^ 2 * energy (lazy A) x :=
      energy_cesaro_le_sq hA.lazy x ht
    _ = ((t : ℝ) ^ 2 / 2) * energy A x := by rw [energy_lazy]; ring

/-- A post-calculus upper bound yields an upper bound for the original matrix.
The sign premise is necessary when multiplying the upper energy comparison. -/
theorem HasBound.of_cesaro_lazy {A : Matrix V V ℝ} (hA : IsSymmStoch A)
    {t : ℕ} (ht : 0 < t) {γ : ℝ} (hγ0 : 0 ≤ γ)
    (hγ : HasBound (cesaro (lazy A) t) X γ) :
    HasBound A X (γ * ((t : ℝ) ^ 2 / 2)) := by
  intro x
  exact (hγ x).trans ((mul_le_mul_of_nonneg_left
    (energy_cesaro_lazy_le_sq hA x ht) hγ0).trans_eq (by ring))

/-- A nonconstant test map forces every valid bound for a nonnegative matrix
to be positive.  It is not an input upper-bound certificate. -/
theorem HasBound.pos_of_varE_pos {A : Matrix V V ℝ} (hA : IsSymmStoch A)
    {γ : ℝ} (hγ : HasBound A X γ) {x : V → X} (hx : 0 < varE x) : 0 < γ := by
  by_contra hn
  have hnonpos : γ ≤ 0 := le_of_not_gt hn
  have he := mul_nonpos_of_nonpos_of_nonneg hnonpos (hA.energy_nonneg x)
  have hb := hγ x
  linarith

/-! ### Slow-cloud counterexamples survive every fixed positive length -/

theorem slowCloud_repl_cesaro_lower {m t : ℕ} (hm : 0 < m) (ht : 0 < t)
    {p : ℝ} (hp : 0 < p) (hp1 : p ≤ 1) {γ : ℝ}
    (hγ : HasBound (cesaro (lazy
      (repl (slowCloudMatrix (W := Option (Fin m)) p) (slowCloudPerm m))) t) ℝ γ) :
    4 * (m + 1 : ℝ) / (p * (t : ℝ) ^ 2) ≤ γ := by
  have hH := slowCloudMatrix_symmStoch (W := Option (Fin m)) (by simp) hp.le hp1
  have hR := repl_symmStoch (V := Fin 2) hH (slowCloudPerm_involutive m)
  have hv : 0 < varE (slowCloudWitness (m := m)) := by
    rw [varE_slowCloudWitness]
    positivity
  have hγ0 := (hγ.pos_of_varE_pos (hR.lazy.cesaro ht) hv).le
  have hlow := slowCloud_repl_lower hm hp (hγ.of_cesaro_lazy hR ht hγ0)
  have htR : (0 : ℝ) < t := Nat.cast_pos.2 ht
  rw [div_le_iff₀ (by positivity)]
  have hl := (div_le_iff₀ hp).1 hlow
  nlinarith

theorem slowCloud_zigzag_cesaro_lower {m t : ℕ} (hm : 0 < m) (ht : 0 < t)
    {p : ℝ} (hp : 0 < p) (hp1 : p ≤ 1) {γ : ℝ}
    (hγ : HasBound (cesaro (lazy
      (zigzag (slowCloudMatrix (W := Option (Fin m)) p) (slowCloudPerm m))) t) ℝ γ) :
    (m + 1 : ℝ) / (2 * p * (t : ℝ) ^ 2) ≤ γ := by
  have hH := slowCloudMatrix_symmStoch (W := Option (Fin m)) (by simp) hp.le hp1
  have hZ := zigzag_symmStoch (V := Fin 2) hH (slowCloudPerm_involutive m)
  have hv : 0 < varE (slowCloudWitness (m := m)) := by
    rw [varE_slowCloudWitness]
    positivity
  have hγ0 := (hγ.pos_of_varE_pos (hZ.lazy.cesaro ht) hv).le
  have hlow := slowCloud_zigzag_lower hm hp hp1 (hγ.of_cesaro_lazy hZ ht hγ0)
  have htR : (0 : ℝ) < t := Nat.cast_pos.2 ht
  rw [div_le_iff₀ (by positivity)]
  have hl := (div_le_iff₀ (show 0 < 4 * p by positivity)).1 hlow
  nlinarith

/-- Fixed-length lazy Cesàro calculus cannot turn unrestricted replacement
into an affine estimate with a coefficient uniform over clouds. -/
theorem no_uniform_repl_additive_after_cesaro (t : ℕ) (ht : 0 < t)
    (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ β : ℝ, 1 ≤ β → ∀ m : ℕ, 0 < m → HasBound
      (cesaro (lazy (repl (slowCloudMatrix (W := Option (Fin m)) (1 / β))
        (slowCloudPerm m))) t) ℝ (C * ((m + 1 : ℝ) / 2) + c β)) := by
  intro hall
  apply no_uniform_repl_additive (C * ((t : ℝ) ^ 2 / 2))
    (fun β => c β * ((t : ℝ) ^ 2 / 2))
  intro β hβ m hm
  have hβ0 : 0 < β := by linarith
  have hH := slowCloudMatrix_symmStoch (W := Option (Fin m)) (by simp)
    (by positivity : 0 ≤ 1 / β) ((div_le_one hβ0).2 hβ)
  have hR := repl_symmStoch (V := Fin 2) hH (slowCloudPerm_involutive m)
  have hv : 0 < varE (slowCloudWitness (m := m)) := by
    rw [varE_slowCloudWitness]
    positivity
  have hb := hall β hβ m hm
  have hc0 := (hb.pos_of_varE_pos (hR.lazy.cesaro ht) hv).le
  have hold := hb.of_cesaro_lazy hR ht hc0
  convert hold using 1 <;> ring

/-- The same fixed-length obstruction holds for standard zig-zag. -/
theorem no_uniform_zigzag_additive_after_cesaro (t : ℕ) (ht : 0 < t)
    (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ β : ℝ, 1 ≤ β → ∀ m : ℕ, 0 < m → HasBound
      (cesaro (lazy (zigzag (slowCloudMatrix (W := Option (Fin m)) (1 / β))
        (slowCloudPerm m))) t) ℝ (C * ((m + 1 : ℝ) / 2) + c β)) := by
  intro hall
  apply no_uniform_zigzag_additive (C * ((t : ℝ) ^ 2 / 2))
    (fun β => c β * ((t : ℝ) ^ 2 / 2))
  intro β hβ m hm
  have hβ0 : 0 < β := by linarith
  have hH := slowCloudMatrix_symmStoch (W := Option (Fin m)) (by simp)
    (by positivity : 0 ≤ 1 / β) ((div_le_one hβ0).2 hβ)
  have hZ := zigzag_symmStoch (V := Fin 2) hH (slowCloudPerm_involutive m)
  have hv : 0 < varE (slowCloudWitness (m := m)) := by
    rw [varE_slowCloudWitness]
    positivity
  have hb := hall β hβ m hm
  have hc0 := (hb.pos_of_varE_pos (hZ.lazy.cesaro ht) hv).le
  have hold := hb.of_cesaro_lazy hZ ht hc0
  convert hold using 1 <;> ring

end C2Core
