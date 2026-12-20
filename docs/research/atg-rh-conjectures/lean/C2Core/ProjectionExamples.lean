/-
# Exact two-point counterexamples to one-step contraction

The base has two vertices, one crossing arc at each vertex, and `Q - 1`
loops. Its bound `Q / 2` holds for every metric target and is sharp on `ℝ`.
The complete cloud on `Q` ports has bound one. Projection therefore
forces every zig-zag bound to be at least `Q / 2` and every balanced
replacement bound to be at least `Q`.

All matrices and port realisations use the existing definitions. These
are upper bounds for every map as well as exact lower-bound witnesses;
they do not mistake a Rayleigh quotient for an upper certificate.
-/
import C2Core.Projection
import C2Core.Powering

namespace C2Core

open Finset

/-- Two states, switching with probability `p`. -/
def pairMatrix (p : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  fun i j => if i = j then 1 - p else p

theorem pairMatrix_symmStoch {p : ℝ} (hp : 0 ≤ p) (hp1 : p ≤ 1) :
    IsSymmStoch (pairMatrix p) where
  nonneg i j := by unfold pairMatrix; split_ifs <;> linarith
  symm i j := by simp only [pairMatrix, eq_comm]
  row i := by fin_cases i <;> simp [pairMatrix, Fin.sum_univ_two]

theorem varE_pair {X : Type*} [MetricSpace X] (x : Fin 2 → X) :
    varE x = dist (x 0) (x 1) ^ 2 / 2 := by
  simp [varE, Fin.sum_univ_two, dist_comm (x 1) (x 0)]
  <;> ring

theorem energy_pair {X : Type*} [MetricSpace X] (p : ℝ) (x : Fin 2 → X) :
    energy (pairMatrix p) x = p * dist (x 0) (x 1) ^ 2 := by
  simp [energy, pairMatrix, Fin.sum_univ_two, dist_comm (x 1) (x 0)]
  <;> ring

/-- The two-state bound holds for every metric target; sharpness on `ℝ` is proved below. -/
theorem pairMatrix_bound {p : ℝ} (hp : 0 < p) (X : Type*) [MetricSpace X] :
    HasBound (pairMatrix p) X (1 / (2 * p)) := by
  intro x
  rw [varE_pair, energy_pair]
  have hp0 : p ≠ 0 := ne_of_gt hp
  apply le_of_eq
  field_simp

/-- The map `0 ↦ 0`, `1 ↦ 1` proves sharpness on the real line. -/
theorem pairMatrix_bound_lower {p γ : ℝ} (hp : 0 < p)
    (hγ : HasBound (pairMatrix p) ℝ γ) : 1 / (2 * p) ≤ γ := by
  have h := hγ (fun i => (i.val : ℝ))
  rw [varE_pair, energy_pair] at h
  norm_num [Real.dist_eq] at h
  rw [div_le_iff₀ (by positivity)]
  nlinarith

/-- The exact mean-zero mode used by the existing Powering machinery. -/
def pairSign (i : Fin 2) : ℝ := if i = 0 then 1 else -1

theorem pairMatrix_eigen (p : ℝ) (i : Fin 2) :
    ∑ j, pairMatrix p i j * pairSign j = (1 - 2 * p) * pairSign i := by
  fin_cases i <;> norm_num [Fin.sum_univ_two, pairMatrix, pairSign] <;> ring

/-- Reuse PR #56's spectral lower bound on a family with a separately proved
optimal input bound. The lazy Cesàro output has bound at least `1/(t*p)`.
The input's exact bound is `1/(2*p)`, so the guaranteed lower ratio is `2/t`. -/
theorem pairMatrix_cesaro_lower {p γ : ℝ} (hp : 0 < p) (hp1 : p ≤ 1)
    {t : ℕ} (ht : 0 < t)
    (hγ : HasBound (cesaro (lazy (pairMatrix p)) t) ℝ γ) :
    1 / ((t : ℝ) * p) ≤ γ := by
  have h0 : ∑ i : Fin 2, pairSign i = 0 := by
    norm_num [Fin.sum_univ_two, pairSign]
  have hne : pairSign ≠ 0 := by
    intro h
    have h' := congrFun h (0 : Fin 2)
    norm_num [pairSign] at h'
  have h := le_bound_cesaro_lazy (pairMatrix_symmStoch hp.le hp1)
    (pairMatrix_eigen p) h0 hne (by linarith) (by linarith) ht hγ
  have ht0 : (t : ℝ) ≠ 0 := Nat.cast_ne_zero.2 ht.ne'
  have he : 2 / ((t : ℝ) * (1 - (1 - 2 * p))) = 1 / ((t : ℝ) * p) := by
    field_simp
    <;> ring
  rwa [he] at h

/-- The exact base as a regular multigraph, including its loops. -/
def slowPair (Q : ℕ) (hQ : 0 < Q) : RegGraph 2 Q where
  A i j := if i = j then Q - 1 else 1
  symm i j := by simp only [eq_comm]
  reg i := by fin_cases i <;> simp [Fin.sum_univ_two] <;> omega

theorem slowPair_M {Q : ℕ} (hQ : 0 < Q) :
    (slowPair Q hQ).M = pairMatrix (1 / Q) := by
  have hQ0 : (Q : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hQ.ne'
  ext i j
  simp only [RegGraph.M, slowPair, pairMatrix]
  by_cases h : i = j
  · simp only [h, if_true, Nat.cast_sub (by omega : 1 ≤ Q), Nat.cast_one]
    field_simp
  · simp [h]

theorem slowPair_bound {Q : ℕ} (hQ : 0 < Q) (X : Type*) [MetricSpace X] :
    HasBound (slowPair Q hQ).M X (Q / 2) := by
  rw [slowPair_M]
  have hp : (0 : ℝ) < 1 / Q := by positivity
  have h := pairMatrix_bound hp X
  convert h using 1 <;> field_simp

theorem slowPair_bound_lower {Q : ℕ} (hQ : 0 < Q) {γ : ℝ}
    (hγ : HasBound (slowPair Q hQ).M ℝ γ) : (Q : ℝ) / 2 ≤ γ := by
  rw [slowPair_M] at hγ
  have hp : (0 : ℝ) < 1 / Q := by positivity
  have h := pairMatrix_bound_lower hp hγ
  convert h using 1 <;> field_simp

/-- A genuine port involution realises every member of this rational family. -/
theorem slowPair_realises {Q : ℕ} (hQ : 0 < Q) :
    ∃ μ : Fin 2 × Fin Q ≃ Fin 2 × Fin Q,
      (∀ p, μ (μ p) = p) ∧ Realises μ (slowPair Q hQ).M := by
  let G := slowPair Q hQ
  have hQ0 : (Q : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hQ.ne'
  apply exists_realising G.A G.symm
  · intro u v
    simp only [Fintype.card_fin, RegGraph.M, G]
    field_simp
  · intro u
    simpa using G.reg u

theorem slowPair_zigzag_lower {Q : ℕ} (hQ : 0 < Q)
    {μ : Fin 2 × Fin Q ≃ Fin 2 × Fin Q} (hμ : Realises μ (slowPair Q hQ).M)
    {H : Matrix (Fin Q) (Fin Q) ℝ} (hH : IsSymmStoch H) {γ : ℝ}
    (hγ : HasBound (zigzag H μ) ℝ γ) : (Q : ℝ) / 2 ≤ γ :=
  slowPair_bound_lower hQ (HasBound.of_zigzag (by simpa using hQ) hH hμ hγ)

theorem slowPair_repl_lower {Q : ℕ} (hQ : 0 < Q)
    {μ : Fin 2 × Fin Q ≃ Fin 2 × Fin Q} (hμ : Realises μ (slowPair Q hQ).M)
    {H : Matrix (Fin Q) (Fin Q) ℝ} {γ : ℝ}
    (hγ : HasBound (repl H μ) ℝ γ) : (Q : ℝ) ≤ γ := by
  have h := slowPair_bound_lower hQ (HasBound.of_repl (by simpa using hQ) hμ hγ)
  linarith

/-- Already with complete clouds (bound one), no coefficient below one
and fixed additive term works uniformly for standard zig-zag. -/
theorem no_zigzag_strict_affine (a c : ℝ) (ha : a < 1) :
    ∃ (Q : ℕ) (hQ : 0 < Q) (μ : Fin 2 × Fin Q ≃ Fin 2 × Fin Q),
      (∀ p, μ (μ p) = p) ∧ Realises μ (slowPair Q hQ).M ∧
      ¬ HasBound (zigzag (fun _ _ : Fin Q => (1 / Q : ℝ)) μ) ℝ
        (a * ((Q : ℝ) / 2) + c) := by
  obtain ⟨Q, hQ⟩ := exists_nat_gt (max 0 (2 * c / (1 - a)))
  have hQposR : (0 : ℝ) < Q := lt_of_le_of_lt (le_max_left _ _) hQ
  have hQpos : 0 < Q := Nat.cast_pos.1 hQposR
  obtain ⟨μ, hμ, hreal⟩ := slowPair_realises hQpos
  refine ⟨Q, hQpos, μ, hμ, hreal, fun hb => ?_⟩
  have hlow := slowPair_zigzag_lower hQpos hreal (complete_bound hQpos (X := ℝ)).1 hb
  have hsize : 2 * c / (1 - a) < (Q : ℝ) := lt_of_le_of_lt (le_max_right _ _) hQ
  have hprod := (div_lt_iff₀ (by linarith : 0 < 1 - a)).1 hsize
  nlinarith

/-- For balanced replacement even coefficient two is the projection threshold. -/
theorem no_repl_affine_below_two (a c : ℝ) (ha : a < 2) :
    ∃ (Q : ℕ) (hQ : 0 < Q) (μ : Fin 2 × Fin Q ≃ Fin 2 × Fin Q),
      (∀ p, μ (μ p) = p) ∧ Realises μ (slowPair Q hQ).M ∧
      ¬ HasBound (repl (fun _ _ : Fin Q => (1 / Q : ℝ)) μ) ℝ
        (a * ((Q : ℝ) / 2) + c) := by
  obtain ⟨Q, hQ⟩ := exists_nat_gt (max 0 (2 * c / (2 - a)))
  have hQposR : (0 : ℝ) < Q := lt_of_le_of_lt (le_max_left _ _) hQ
  have hQpos : 0 < Q := Nat.cast_pos.1 hQposR
  obtain ⟨μ, hμ, hreal⟩ := slowPair_realises hQpos
  refine ⟨Q, hQpos, μ, hμ, hreal, fun hb => ?_⟩
  have hlow := slowPair_repl_lower hQpos hreal hb
  have hsize : 2 * c / (2 - a) < (Q : ℝ) := lt_of_le_of_lt (le_max_right _ _) hQ
  have hprod := (div_lt_iff₀ (by linarith : 0 < 2 - a)).1 hsize
  nlinarith

end C2Core
