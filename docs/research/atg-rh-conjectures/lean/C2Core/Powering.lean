/-
# Lemma 5.1's rate is sharp: on `ℝ`, Cesàro averages gain at most a factor `t`

The sufficient parameters of `roundAmplifier` require exponentially many cloud vertices
for fixed degree: its use of the bound `max{12, 48γ/t}` takes `t ≳ β`, and its support
upper estimate is exponential in `t`. `Realises.rowSupp` separately bounds cloud size
below by the actual support. A faster rate, such as `C ρᵗ γ`, would need
only `t ≈ log β`. It is false on `ℝ`, which lies in every class of interest
(`real_mem_jungCAT0`), so no argument valid on the class can give it:

* `eigen_pow`, `eigen_cesaro`, `eigen_lazy`: eigenvectors pass to powers, Cesàro averages and
  the lazy walk.
* `varE_real`, `energy_real`: on `ℝ`, `𝒱(x) = 2‖x‖²/n` for mean-zero `x`, and
  `ℰ_N(x) = 2(‖x‖² − ⟨x, Nx⟩)/n` for symmetric stochastic `N`.
* `bound_of_eigen`: a mean-zero eigenvector `x ≠ 0` of `N`, eigenvalue `μ`, forces
  `1 ≤ γ (1 − μ)` for every bound `γ` of `N` on `ℝ`.
* **`le_bound_cesaro`**: if `A` has such an eigenvector with eigenvalue `0 ≤ l < 1`, every bound
  of `t⁻¹ ∑_{h=1}^{t} Aʰ` on `ℝ` is `≥ 1/(t (1 − l))`.
* **`le_bound_cesaro_lazy`**: for `A = (I + M)/2` and an eigenvalue `−1 ≤ ν < 1` of `M`, this is
  `≥ 2/(t (1 − ν))`, while `x` alone certifies only `1/(1 − ν)` for `M`. So Lemma 5.1's `48γ/t`
  is sharp up to the constant: `t` must grow linearly in the bound it is meant to absorb.
-/
import C2Core.Lemma52

namespace C2Core

open Finset

variable {V : Type*} [Fintype V] [DecidableEq V]

/-! ### Eigenvectors of powers, Cesàro averages and lazy walks -/

theorem eigen_pow {A : Matrix V V ℝ} {x : V → ℝ} {l : ℝ}
    (hx : ∀ i, ∑ j, A i j * x j = l * x i) : ∀ t i, ∑ j, (A ^ t) i j * x j = l ^ t * x i
  | 0, i => by simp [Matrix.one_apply]
  | t + 1, i => by
    calc ∑ j, (A ^ (t + 1)) i j * x j
        = ∑ k, (A ^ t) i k * ∑ j, A k j * x j := by
          simp only [pow_succ, Matrix.mul_apply, sum_mul, mul_sum, mul_assoc]
          exact sum_comm
      _ = l * ∑ k, (A ^ t) i k * x k := by
          rw [mul_sum]; exact sum_congr rfl fun k _ => by rw [hx]; ring
      _ = l ^ (t + 1) * x i := by rw [eigen_pow hx t i]; ring

theorem eigen_cesaro {A : Matrix V V ℝ} {x : V → ℝ} {l : ℝ}
    (hx : ∀ i, ∑ j, A i j * x j = l * x i) (t : ℕ) (i : V) :
    ∑ j, cesaro A t i j * x j = ((1 / t : ℝ) * ∑ h ∈ Icc 1 t, l ^ h) * x i := by
  calc ∑ j, cesaro A t i j * x j
      = (1 / t : ℝ) * ∑ h ∈ Icc 1 t, ∑ j, (A ^ h) i j * x j := by
        simp only [cesaro, Matrix.smul_apply, Matrix.sum_apply, smul_eq_mul, sum_mul, mul_sum,
          mul_assoc]
        exact sum_comm
    _ = _ := by simp only [eigen_pow hx, ← sum_mul, mul_assoc]

theorem eigen_lazy {M : Matrix V V ℝ} {x : V → ℝ} {ν : ℝ}
    (hx : ∀ i, ∑ j, M i j * x j = ν * x i) (i : V) :
    ∑ j, lazy M i j * x j = (1 + ν) / 2 * x i := by
  have e : ∀ j, lazy M i j * x j = ((1 : Matrix V V ℝ) i j * x j + M i j * x j) / 2 :=
    fun j => by unfold lazy; ring
  simp only [e, ← sum_div, sum_add_distrib, hx, Matrix.one_apply, ite_mul, one_mul, zero_mul,
    sum_ite_eq, mem_univ, if_true]
  ring

/-! ### The two energies on `ℝ` -/

omit [DecidableEq V] in
theorem varE_real {x : V → ℝ} (h0 : ∑ i, x i = 0) :
    varE x = 2 * (∑ i, x i ^ 2) / Fintype.card V := by
  have hs : ∑ i, ∑ j, dist (x i) (x j) ^ 2 = 2 * Fintype.card V * ∑ i, x i ^ 2 := by
    have e : ∀ i j, dist (x i) (x j) ^ 2 = x i ^ 2 + x j ^ 2 - 2 * x i * x j := fun i j => by
      rw [Real.dist_eq, sq_abs]; ring
    simp only [e, sum_sub_distrib, sum_add_distrib, sum_const, card_univ, nsmul_eq_mul,
      ← mul_sum, ← sum_mul, h0]
    ring
  rw [varE, hs]
  rcases eq_or_ne (Fintype.card V : ℝ) 0 with hn | hn
  · simp [hn]
  · rw [div_eq_div_iff (pow_ne_zero 2 hn) hn]; ring

theorem energy_real {N : Matrix V V ℝ} (hN : IsSymmStoch N) (x : V → ℝ) :
    energy N x = 2 * (∑ i, x i ^ 2 - ∑ i, x i * ∑ j, N i j * x j) / Fintype.card V := by
  unfold energy
  congr 1
  have e : ∀ i j, N i j * dist (x i) (x j) ^ 2 =
      N i j * x i ^ 2 + N i j * x j ^ 2 - 2 * (x i * (N i j * x j)) := fun i j => by
    rw [Real.dist_eq, sq_abs]; ring
  have h1 : ∑ i, ∑ j, N i j * x i ^ 2 = ∑ i, x i ^ 2 :=
    sum_congr rfl fun i _ => by rw [← sum_mul, hN.row, one_mul]
  have h2 : ∑ i, ∑ j, N i j * x j ^ 2 = ∑ j, x j ^ 2 := by
    rw [sum_comm]; exact sum_congr rfl fun j _ => by rw [← sum_mul, hN.col, one_mul]
  simp only [e, sum_sub_distrib, sum_add_distrib, h1, h2, ← mul_sum]
  ring

/-! ### Lower bounds from eigenvectors -/

/-- A mean-zero eigenvector `x ≠ 0` of a symmetric stochastic `N`, eigenvalue `μ`, forces
`1 ≤ γ (1 − μ)` for every bound `γ` of `N` on `ℝ`. -/
theorem bound_of_eigen {N : Matrix V V ℝ} (hN : IsSymmStoch N) {x : V → ℝ} {μ : ℝ}
    (hx : ∀ i, ∑ j, N i j * x j = μ * x i) (h0 : ∑ i, x i = 0) (hne : x ≠ 0) {γ : ℝ}
    (hγ : HasBound N ℝ γ) : 1 ≤ γ * (1 - μ) := by
  obtain ⟨i, hi⟩ := Function.ne_iff.1 hne
  have hi' : x i ≠ 0 := hi
  have hs : 0 < ∑ j, x j ^ 2 :=
    lt_of_lt_of_le (lt_of_le_of_ne (sq_nonneg _) (Ne.symm (pow_ne_zero 2 hi')))
      (single_le_sum (fun j _ => sq_nonneg (x j)) (mem_univ i))
  have hn : (0 : ℝ) < Fintype.card V := Nat.cast_pos.2 (Fintype.card_pos_iff.2 ⟨i⟩)
  have hxN : ∑ j, x j * ∑ k, N j k * x k = μ * ∑ j, x j ^ 2 := by
    rw [mul_sum]; exact sum_congr rfl fun j _ => by rw [hx]; ring
  have h := hγ x
  rw [varE_real h0, energy_real hN, hxN] at h
  have e : γ * (2 * (∑ j, x j ^ 2 - μ * ∑ j, x j ^ 2) / Fintype.card V) =
      γ * (1 - μ) * (2 * (∑ j, x j ^ 2) / Fintype.card V) := by ring
  rw [e] at h
  exact (le_mul_iff_one_le_left (div_pos (by linarith) hn)).1 h

/-- **Cesàro averages gain at most a factor `t` on `ℝ`.** If `A` (symmetric stochastic) has a
mean-zero eigenvector `x ≠ 0` with eigenvalue `0 ≤ l < 1`, every bound of the Cesàro average
`t⁻¹ ∑_{h=1}^{t} Aʰ` on `ℝ` is `≥ 1/(t (1 − l))`. -/
theorem le_bound_cesaro {A : Matrix V V ℝ} (hA : IsSymmStoch A) {x : V → ℝ} {l : ℝ}
    (hx : ∀ i, ∑ j, A i j * x j = l * x i) (h0 : ∑ i, x i = 0) (hne : x ≠ 0)
    (hl0 : 0 ≤ l) (hl : l < 1) {t : ℕ} (ht : 0 < t) {γ : ℝ}
    (hγ : HasBound (cesaro A t) ℝ γ) : 1 / (t * (1 - l)) ≤ γ := by
  have htR : (0 : ℝ) < t := Nat.cast_pos.2 ht
  have h1 := bound_of_eigen (hA.cesaro ht) (eigen_cesaro hx t) h0 hne hγ
  set μ := (1 / t : ℝ) * ∑ h ∈ Icc 1 t, l ^ h with hμ
  have hcard : ((Icc 1 t).card : ℝ) = t := by simp
  -- `lʰ ≥ 1 + t (l − 1)` on `[1, t]`, by Bernoulli
  have hlow : (t : ℝ) * (1 + t * (l - 1)) ≤ ∑ h ∈ Icc 1 t, l ^ h := by
    have hb : ∀ h ∈ Icc 1 t, 1 + t * (l - 1) ≤ l ^ h := fun h hh => by
      have hh' : (h : ℝ) ≤ t := by exact_mod_cast (mem_Icc.1 hh).2
      have hB := one_add_mul_le_pow (a := l - 1) (by linarith) h
      rw [show 1 + (l - 1) = l by ring] at hB
      nlinarith [mul_nonneg (sub_nonneg.2 hh') (sub_nonneg.2 hl.le)]
    calc (t : ℝ) * (1 + t * (l - 1)) = ∑ h ∈ Icc 1 t, (1 + t * (l - 1)) := by
          rw [sum_const, nsmul_eq_mul, hcard]
      _ ≤ _ := sum_le_sum hb
  have hup : ∑ h ∈ Icc 1 t, l ^ h ≤ t := by
    calc ∑ h ∈ Icc 1 t, l ^ h ≤ ∑ _h ∈ Icc 1 t, (1 : ℝ) :=
          sum_le_sum fun h _ => pow_le_one₀ hl0 hl.le
      _ = t := by rw [sum_const, nsmul_eq_mul, hcard, mul_one]
  have hμ1 : 0 ≤ 1 - μ := by
    rw [hμ, sub_nonneg, div_mul_eq_mul_div, one_mul, div_le_one htR]; exact hup
  have hμt : 1 - μ ≤ t * (1 - l) := by
    have : 1 - t * (1 - l) ≤ μ := by
      rw [hμ, div_mul_eq_mul_div, one_mul, le_div_iff₀ htR]; linarith
    linarith
  have hγ0 : 0 < γ := by
    by_contra hg
    push_neg at hg
    linarith [mul_le_mul_of_nonneg_right hg hμ1]
  rw [div_le_iff₀ (mul_pos htR (by linarith))]
  linarith [mul_le_mul_of_nonneg_left hμt hγ0.le]

/-- **Lemma 5.1's rate is sharp up to its constant.** For the lazy walk of a symmetric
stochastic `M` with a mean-zero eigenvector `x ≠ 0`, eigenvalue `−1 ≤ ν < 1`, every bound of
Lemma 5.1's `S = t⁻¹ ∑_{h=1}^{t} ((I + M)/2)ʰ` on `ℝ` is `≥ 2/(t (1 − ν))`; `x` certifies only
`1/(1 − ν)` for `M` (`bound_of_eigen`). -/
theorem le_bound_cesaro_lazy {M : Matrix V V ℝ} (hM : IsSymmStoch M) {x : V → ℝ} {ν : ℝ}
    (hx : ∀ i, ∑ j, M i j * x j = ν * x i) (h0 : ∑ i, x i = 0) (hne : x ≠ 0)
    (hν0 : -1 ≤ ν) (hν : ν < 1) {t : ℕ} (ht : 0 < t) {γ : ℝ}
    (hγ : HasBound (cesaro (lazy M) t) ℝ γ) : 2 / (t * (1 - ν)) ≤ γ := by
  have h := le_bound_cesaro hM.lazy (eigen_lazy hx) h0 hne (by linarith) (by linarith) ht hγ
  have e : (t : ℝ) * (1 - (1 + ν) / 2) = t * (1 - ν) / 2 := by ring
  rwa [e, one_div_div] at h

end C2Core
