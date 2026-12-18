/-
# C2-NOTE Lemma 5.2: the replacement step, as a graph statement

Given a `b`-regular `Γ` on `Fin n` (`b = 2h`), an `h`-regular `H` on `Fin Q`, `t = 2τ` and
`t (2b)ᵗ ∣ Q`, there is **one** `b`-regular `Γ'` on `Fin (n Q)`, independent of the space,
such that on every complete CAT(0) space where `Γ` has bound `γ ≥ 0` and `H` has bound
`β ≥ 1`, `Γ'` has bound `C₁ β (1 + C₀ (1 + γ/t))`, `C₀ = 48`, `C₁ = 54` (`lemma52`).

* **Integrality** (`cesaro_int`): `lazy (A/b) = (bI + A)/(2b)`, so
  `t (2b)ᵗ · S = ∑_{h=1}^{t} (2b)^{t-h} (bI + A)ʰ` is a natural matrix.
* **Ports** (`exists_realising`): an involution `μ` of `Fin n × Fin Q` realising `S`.
* **Graph** (`replGraph`): arcs `I ⊗ A_H + h P_μ`, relabelled by `finProdFinEquiv`; its
  normalised matrix is `repl H.M μ` (`replGraph_M`).
* **Bound**: Lemma 5.1, `CAT0.repl_bound`, `CAT0.repl_bound_note`, and invariance of
  bounds under relabelling (`HasBound.reindex`).
-/
import C2Core.Replacement

namespace C2Core

open Finset Matrix

universe u

/-! ### Relabelling -/

theorem HasBound.reindex {V V' : Type*} [Fintype V] [Fintype V'] {X : Type*} [MetricSpace X]
    {M : Matrix V V ℝ} {γ : ℝ} (h : HasBound M X γ) (e : V' ≃ V) :
    HasBound (fun i j => M (e i) (e j)) X γ := by
  intro x
  have hc : Fintype.card V' = Fintype.card V := Fintype.card_congr e
  have hs : ∀ f : V → V → ℝ, ∑ i, ∑ j, f (e i) (e j) = ∑ a, ∑ b, f a b := fun f => by
    rw [sum_congr rfl fun i _ => e.sum_comp (f (e i))]; exact e.sum_comp fun a => ∑ b, f a b
  obtain ⟨y, hy⟩ : ∃ y : V → X, ∀ i, x i = y (e i) := ⟨x ∘ e.symm, by simp⟩
  have := h y
  simp only [varE, energy, hy, hc] at this ⊢
  rwa [hs fun a b => dist (y a) (y b) ^ 2, hs fun a b => M a b * dist (y a) (y b) ^ 2]

/-! ### Cesàro matrices of graphs -/

section Cesaro

variable {V : Type*} [Fintype V] [DecidableEq V]

theorem IsSymmStoch.cesaro {A : Matrix V V ℝ} (hA : IsSymmStoch A) {t : ℕ} (ht : 0 < t) :
    IsSymmStoch (cesaro A t) where
  nonneg i j := by
    simp only [C2Core.cesaro, smul_apply, Matrix.sum_apply, smul_eq_mul]
    exact mul_nonneg (by positivity) (sum_nonneg fun h _ => (hA.pow h).nonneg i j)
  symm i j := by
    simp only [C2Core.cesaro, smul_apply, Matrix.sum_apply, smul_eq_mul]
    rw [sum_congr rfl fun h _ => (hA.pow h).symm i j]
  row i := by
    simp only [C2Core.cesaro, smul_apply, Matrix.sum_apply, smul_eq_mul]
    rw [← mul_sum, sum_comm, sum_congr rfl fun h _ => (hA.pow h).row i]
    simp only [sum_const, Nat.card_Icc, add_tsub_cancel_right, nsmul_eq_mul, mul_one]
    field_simp

/-- The cast of a natural matrix. -/
abbrev castM (L : Matrix V V ℕ) : Matrix V V ℝ := (Nat.castRingHom ℝ).mapMatrix L

theorem lazy_graph (A : Matrix V V ℕ) {b : ℕ} (hb : 0 < b) :
    lazy (fun i j => (A i j : ℝ) / b) = (1 / (2 * b : ℝ)) • castM (b • 1 + A) := by
  ext i j
  have : (b : ℝ) ≠ 0 := by positivity
  simp only [lazy, castM, RingHom.mapMatrix_apply, map_apply, add_apply, smul_apply,
    smul_eq_mul, Nat.coe_castRingHom, Nat.cast_add, Nat.cast_mul, one_apply]
  split_ifs <;> field_simp <;> ring

/-- **Integrality**: `t (2b)ᵗ S` is a natural matrix. -/
theorem cesaro_int (A : Matrix V V ℕ) {b t : ℕ} (hb : 0 < b) (ht : 0 < t) :
    ∃ L : Matrix V V ℕ, ∀ u v,
      ((t * (2 * b) ^ t : ℕ) : ℝ) * cesaro (lazy fun i j => (A i j : ℝ) / b) t u v = L u v := by
  refine ⟨∑ h ∈ Icc 1 t, (2 * b) ^ (t - h) • (b • 1 + A) ^ h, fun u v => ?_⟩
  rw [lazy_graph A hb]
  set B := b • 1 + A
  have h2b : (2 * b : ℝ) ≠ 0 := by positivity
  have ht' : (t : ℝ) ≠ 0 := by positivity
  have key : ((t * (2 * b) ^ t : ℕ) : ℝ) • cesaro ((1 / (2 * b : ℝ)) • castM B) t =
      castM (∑ h ∈ Icc 1 t, (2 * b) ^ (t - h) • B ^ h) := by
    simp only [castM]
    rw [map_sum, C2Core.cesaro, smul_smul, smul_sum]
    refine sum_congr rfl fun h hh => ?_
    rw [mem_Icc] at hh
    rw [map_nsmul, map_pow, smul_pow, smul_smul, ← Nat.cast_smul_eq_nsmul ℝ]
    congr 1
    have e : (2 * b : ℝ) ^ t = (2 * b) ^ (t - h) * (2 * b) ^ h := by
      rw [← pow_add, Nat.sub_add_cancel hh.2]
    push_cast
    rw [e]; field_simp
    rw [← mul_pow, mul_one_div_cancel h2b, one_pow]
  have := congrFun (congrFun key u) v
  simpa only [smul_apply, smul_eq_mul, castM, RingHom.mapMatrix_apply, map_apply,
    Nat.coe_castRingHom] using this

end Cesaro

/-! ### The replacement graph -/

section Graph

variable {n Q h : ℕ}

/-- Arcs on ports: `I ⊗ A_H + h P_μ`. -/
def replArcs (H : RegGraph Q h) (μ : Fin n × Fin Q ≃ Fin n × Fin Q) :
    Matrix (Fin n × Fin Q) (Fin n × Fin Q) ℕ :=
  fun p p' => (if p.1 = p'.1 then H.A p.2 p'.2 else 0) + h * (if μ p = p' then 1 else 0)

/-- The replacement graph, relabelled to `Fin (n Q)`. -/
def replGraph (H : RegGraph Q h) (μ : Fin n × Fin Q ≃ Fin n × Fin Q)
    (hμ : ∀ p, μ (μ p) = p) : RegGraph (n * Q) (2 * h) where
  A i j := replArcs H μ (finProdFinEquiv.symm i) (finProdFinEquiv.symm j)
  symm i j := by
    simp only [replArcs]
    congr 1
    · split_ifs with h1 h2 h2 <;> first | rfl | exact H.symm _ _ | exact absurd h1.symm h2 |
        exact absurd h2.symm h1
    · congr 1
      by_cases h1 : μ (finProdFinEquiv.symm i) = finProdFinEquiv.symm j
      · rw [if_pos h1, if_pos (by rw [← h1, hμ])]
      · rw [if_neg h1, if_neg fun h2 => h1 (by rw [← h2, hμ])]
  reg i := by
    rw [finProdFinEquiv.symm.sum_comp (replArcs H μ (finProdFinEquiv.symm i))]
    simp only [replArcs, sum_add_distrib, ← mul_sum, sum_ite_eq, mem_univ, if_true,
      Fintype.sum_prod_type, sum_ite_irrel, sum_const_zero]
    rw [H.reg]; ring

theorem replGraph_M (H : RegGraph Q h) (hh : 0 < h) (μ : Fin n × Fin Q ≃ Fin n × Fin Q)
    (hμ : ∀ p, μ (μ p) = p) :
    (replGraph H μ hμ).M = fun i j =>
      repl H.M μ (finProdFinEquiv.symm i) (finProdFinEquiv.symm j) := by
  ext i j
  have : (h : ℝ) ≠ 0 := by positivity
  simp only [RegGraph.M, replGraph, replArcs, repl, inner, permM]
  split_ifs <;> push_cast <;> field_simp <;> ring

end Graph

/-! ### Lemma 5.2 -/

/-- **Lemma 5.2 (one replacement step).** One graph `Γ'`, chosen before the space, has the
bound `C₁ β (1 + C₀ (1 + γ/t))` on every complete CAT(0) space where `Γ`, `H` have bounds
`γ ≥ 0`, `β ≥ 1`. -/
theorem lemma52 {n h Q τ : ℕ} (hh : 0 < h) (hτ : 0 < τ) (hQ : 0 < Q)
    (hdiv : 2 * τ * (2 * (2 * h)) ^ (2 * τ) ∣ Q)
    (Γ : RegGraph n (2 * h)) (H : RegGraph Q h) :
    ∃ Γ' : RegGraph (n * Q) (2 * h), ∀ (X : Type u) [MetricSpace X], CAT0 X → CompleteSpace X →
      ∀ {γ β : ℝ}, 0 ≤ γ → 1 ≤ β → HasBound Γ.M X γ → HasBound H.M X β →
        HasBound Γ'.M X (54 * β * (1 + 48 * (1 + γ / (2 * τ)))) := by
  have hb : 0 < 2 * h := by omega
  have ht : 0 < 2 * τ := by omega
  set S := cesaro (lazy Γ.M) (2 * τ) with hSdef
  have hSs : IsSymmStoch S := (Γ.symmStoch hb).lazy.cesaro ht
  obtain ⟨L, hL⟩ := cesaro_int Γ.A hb ht
  obtain ⟨k, hk⟩ := hdiv
  set N : Matrix (Fin n) (Fin n) ℕ := k • L
  have hN : ∀ u v, (Fintype.card (Fin Q) : ℝ) * S u v = N u v := fun u v => by
    have h0 := hL u v
    change ((2 * τ * (2 * (2 * h)) ^ (2 * τ) : ℕ) : ℝ) * S u v = L u v at h0
    rw [Fintype.card_fin, hk]
    simp only [N, smul_apply, smul_eq_mul, Nat.cast_mul]
    rw [← h0]; push_cast; ring
  have hNs : ∀ u v, N u v = N v u := fun u v => by
    have := (hN u v).symm.trans ((congrArg _ (hSs.symm u v)).trans (hN v u))
    exact_mod_cast this
  have hrow : ∀ u, ∑ v, N u v = Fintype.card (Fin Q) := fun u => by
    have : (∑ v, N u v : ℝ) = Fintype.card (Fin Q) := by
      simp_rw [← hN, ← mul_sum, hSs.row, mul_one]
    exact_mod_cast this
  obtain ⟨μ, hμ, hreal⟩ := exists_realising N hNs hN hrow
  refine ⟨replGraph H μ hμ, fun X _ hX _ γ β hγ hβ hΓ hH => ?_⟩
  rw [replGraph_M H hh μ hμ]
  have hSb := hX.lazy_cesaro (Γ.symmStoch hb) hγ hΓ hτ
  have hκ : (0 : ℝ) ≤ max 12 (48 * γ / (2 * τ)) := le_max_of_le_left (by norm_num)
  have h1 := hX.repl_bound (by simpa using hQ) hβ hH hκ hSb hSs.nonneg hreal
  have hτ' : (0 : ℝ) < 2 * τ := by positivity
  have h2 := CAT0.repl_bound_note hβ hγ hτ' (le_refl _)
  refine (HasBound.reindex ?_ finProdFinEquiv.symm)
  intro x
  refine (h1 x).trans (mul_le_mul_of_nonneg_right h2 ?_)
  unfold energy
  exact div_nonneg (sum_nonneg fun i _ => sum_nonneg fun j _ =>
    mul_nonneg ((repl_symmStoch (H.symmStoch hh) hμ).nonneg i j) (sq_nonneg _)) (Nat.cast_nonneg _)

end C2Core
