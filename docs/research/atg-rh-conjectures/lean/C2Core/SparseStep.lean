/-
# C2-NOTE Lemma 4.1: one induction step, abstractly

The vertex laws of the note (§4) are encoded by *fibrations* `e : Ω ≃ R × Fin N`: `Ω` is
fibred over `R` with fibres of size `N`. For an adjacent pair `k = (U, V)`, `e k`, `e' k`
are the fibrations of `Ω` by `φ|_I` seen from `U` and from `V`; the joint law of
`(ω_U, ω_V)` has density `[(e a).1 = (e' b).1] / N` (`couple`). The gap (Lemma 3.4 averaged
over `φ`) enters as the hypothesis `𝒱(x) ≤ κ ℰ_K(x)`, `κ = m − η`, with `K` the average of
the adjacent densities (`coupleAvg`).

* **Compare through a permutation** (`coupling`): with `π = e'⁻¹ ∘ e`,
  `∑ [ρa = ρ'b] d(xₐ, x_b)² ≤ (1+ε) ∑ [ρa = ρa'] d(xₐ, x_{a'})² + (1+1/ε) N ∑ d(x_c, x_{πc})²`.
* **Fibres** (`fibre_bound`): on each fibre, the bound `γ` of `M` gives
  `∑ [ρa = ρa'] d² ≤ γ N ∑ (I ⊗ M)(ea, ea') d²` — the direct sum `G` of copies of `M`.
* **Normalise** (`stepM`, `step_bound`): `M' = avg_k ((1+ε)γ G_k + (1+1/ε) P_k) / c`,
  `c = (1+ε)γ + 1 + 1/ε`, is symmetric stochastic (`step_symmStoch`), has bound `κ c`
  (`= αγ + (m−η)(1+1/ε)` with `α = (m−η)(1+ε)`), and row support `≤ |A| (s + 2)`
  (`step_supp`).
-/
import C2Core.Replacement
import C2Core.Rounding

namespace C2Core

open Finset

variable {Ω R : Type*} [Fintype Ω] [DecidableEq Ω] [Fintype R] [DecidableEq R] {N : ℕ}
  {X : Type*} [MetricSpace X]

/-- `(s + t)² ≤ (1 + ε) s² + (1 + 1/ε) t²`. -/
theorem sq_split {s t u : ℝ} (hu : 0 ≤ u) (h : u ≤ s + t) {ε : ℝ} (hε : 0 < ε) :
    u ^ 2 ≤ (1 + ε) * s ^ 2 + (1 + 1 / ε) * t ^ 2 := by
  have h1 : u ^ 2 ≤ (s + t) ^ 2 := pow_le_pow_left₀ hu h 2
  have h2 : 0 ≤ (ε * s - t) ^ 2 / ε := by positivity
  have e : (ε * s - t) ^ 2 / ε = ε * s ^ 2 - 2 * s * t + t ^ 2 / ε := by field_simp; ring
  have e2 : (1 + 1 / ε) * t ^ 2 = t ^ 2 + t ^ 2 / ε := by ring
  nlinarith

theorem sum_sum_equiv {α β : Type*} [Fintype α] [Fintype β] (e : α ≃ β) (f : β → β → ℝ) :
    ∑ i, ∑ j, f (e i) (e j) = ∑ a, ∑ b, f a b := by
  rw [sum_congr rfl fun i _ => e.sum_comp (f (e i))]; exact e.sum_comp fun a => ∑ b, f a b

/-- `[(e a).1 = (e' b).1]`. -/
def couple (e e' : Ω ≃ R × Fin N) : Matrix Ω Ω ℝ := fun a b => if (e a).1 = (e' b).1 then 1 else 0

omit [DecidableEq Ω] in
theorem fibre_card (e : Ω ≃ R × Fin N) (ρ : R) :
    ∑ a, (if (e a).1 = ρ then (1 : ℝ) else 0) = N := by
  rw [e.sum_comp fun p => if p.1 = ρ then (1 : ℝ) else 0, Fintype.sum_prod_type,
    sum_eq_single ρ (fun b _ hb => by simp [hb]) (by simp)]
  simp

omit [DecidableEq Ω] in
/-- **Compare through a permutation.** -/
theorem coupling (e e' : Ω ≃ R × Fin N) {ε : ℝ} (hε : 0 < ε) (x : Ω → X) :
    ∑ a, ∑ b, couple e e' a b * dist (x a) (x b) ^ 2 ≤
      (1 + ε) * ∑ a, ∑ a', couple e e a a' * dist (x a) (x a') ^ 2 +
        (1 + 1 / ε) * N * ∑ c, dist (x c) (x (e.trans e'.symm c)) ^ 2 := by
  set π := e.trans e'.symm with hπdef
  have hπ : ∀ c, e' (π c) = e c := fun c => by simp [π]
  have hc : ∀ a b, 0 ≤ couple e e' a b := fun a b => by unfold couple; split_ifs <;> norm_num
  have h1 : ∀ a, ∑ b, couple e e' a b * dist (x a) (x (π.symm b)) ^ 2 =
      ∑ a', couple e e a a' * dist (x a) (x a') ^ 2 := fun a =>
    (Fintype.sum_equiv π.symm _ _ fun b => by simp [couple, ← hπ (π.symm b)]).trans rfl
  have h2 : ∑ a, ∑ b, couple e e' a b * dist (x (π.symm b)) (x b) ^ 2 =
      N * ∑ c, dist (x c) (x (π c)) ^ 2 := by
    rw [sum_comm, mul_sum]
    refine Fintype.sum_equiv π.symm _ _ fun b => ?_
    rw [← sum_mul]
    simp only [couple, Equiv.apply_symm_apply]
    rw [fibre_card e]
  calc ∑ a, ∑ b, couple e e' a b * dist (x a) (x b) ^ 2
      ≤ ∑ a, ∑ b, couple e e' a b * ((1 + ε) * dist (x a) (x (π.symm b)) ^ 2 +
          (1 + 1 / ε) * dist (x (π.symm b)) (x b) ^ 2) :=
        sum_le_sum fun a _ => sum_le_sum fun b _ => mul_le_mul_of_nonneg_left
          (sq_split dist_nonneg (dist_triangle _ _ _) hε) (hc a b)
    _ = (1 + ε) * ∑ a, ∑ b, couple e e' a b * dist (x a) (x (π.symm b)) ^ 2 +
          (1 + 1 / ε) * ∑ a, ∑ b, couple e e' a b * dist (x (π.symm b)) (x b) ^ 2 := by
        simp only [mul_sum, ← sum_add_distrib]
        exact sum_congr rfl fun a _ => sum_congr rfl fun b _ => by ring
    _ = _ := by rw [sum_congr rfl fun a _ => h1 a, h2]; ring

omit [DecidableEq Ω] in
/-- **Fibres**: on each fibre `M` has bound `γ`. -/
theorem fibre_bound {M : Matrix (Fin N) (Fin N) ℝ} {γ : ℝ} (hb : HasBound M X γ)
    (e : Ω ≃ R × Fin N) (x : Ω → X) :
    ∑ a, ∑ a', couple e e a a' * dist (x a) (x a') ^ 2 ≤
      γ * N * ∑ a, ∑ a', inner M (e a) (e a') * dist (x a) (x a') ^ 2 := by
  obtain ⟨y, hy⟩ : ∃ y : R × Fin N → X, ∀ a, x a = y (e a) := ⟨x ∘ e.symm, by simp⟩
  simp only [hy, couple]
  rw [sum_sum_equiv e fun p p' => (if p.1 = p'.1 then (1 : ℝ) else 0) * dist (y p) (y p') ^ 2,
    sum_sum_equiv e fun p p' => inner M p p' * dist (y p) (y p') ^ 2]
  have hsw : ∀ (ρ : R) (g : R → Fin N → ℝ),
      ∑ ρ', ∑ j, (if ρ = ρ' then g ρ' j else 0) = ∑ j, g ρ j := fun ρ g => by
    rw [sum_eq_single ρ (fun b _ hb => by simp [Ne.symm hb]) (by simp)]; simp
  have hl : ∑ p, ∑ p', (if p.1 = p'.1 then (1 : ℝ) else 0) * dist (y p) (y p') ^ 2 =
      ∑ ρ, ∑ i, ∑ j, dist (y (ρ, i)) (y (ρ, j)) ^ 2 := by
    simp only [Fintype.sum_prod_type, ite_mul, one_mul, zero_mul]
    exact sum_congr rfl fun ρ _ => sum_congr rfl fun i _ => hsw ρ _
  have hr : ∑ p, ∑ p', inner M p p' * dist (y p) (y p') ^ 2 =
      ∑ ρ, ∑ i, ∑ j, M i j * dist (y (ρ, i)) (y (ρ, j)) ^ 2 := by
    simp only [inner, Fintype.sum_prod_type, ite_mul, zero_mul]
    exact sum_congr rfl fun ρ _ => sum_congr rfl fun i _ => hsw ρ _
  rw [hl, hr, mul_sum]
  refine sum_le_sum fun ρ _ => ?_
  have h := hb fun i => y (ρ, i)
  simp only [varE, energy, Fintype.card_fin] at h
  rcases Nat.eq_zero_or_pos N with hN | hN
  · subst hN; simp
  have hN' : (0 : ℝ) < N := Nat.cast_pos.2 hN
  set P := ∑ i, ∑ j, dist (y (ρ, i)) (y (ρ, j)) ^ 2
  set Q := ∑ i, ∑ j, M i j * dist (y (ρ, i)) (y (ρ, j)) ^ 2
  calc P = N ^ 2 * (P / N ^ 2) := by field_simp
    _ ≤ N ^ 2 * (γ * (Q / N)) := by gcongr
    _ = γ * N * Q := by field_simp

variable {A : Type*} [Fintype A]

/-- The average adjacent density `K_{ab} = |A|⁻¹ ∑_k [(e_k a).1 = (e'_k b).1] / N`. -/
noncomputable def coupleAvg (e e' : A → Ω ≃ R × Fin N) : Matrix Ω Ω ℝ :=
  fun a b => (∑ k, couple (e k) (e' k) a b) / (Fintype.card A * N)

/-- The permutation part `P = (Π + Πᵀ)/2` of `π = e'⁻¹ ∘ e`. -/
noncomputable def permSym (π : Ω ≃ Ω) : Matrix Ω Ω ℝ :=
  fun a b => ((if π a = b then 1 else 0) + (if π b = a then 1 else 0)) / 2

/-- The step weight `c = (1 + ε) γ + (1 + 1/ε)`. -/
noncomputable def cstep (γ ε : ℝ) : ℝ := (1 + ε) * γ + (1 + 1 / ε)

/-- **The step matrix** `M' = avg_k ((1+ε)γ G_k + (1+1/ε) P_k) / c`. -/
noncomputable def stepM (M : Matrix (Fin N) (Fin N) ℝ) (e e' : A → Ω ≃ R × Fin N) (γ ε : ℝ) :
    Matrix Ω Ω ℝ :=
  fun a b => (∑ k, ((1 + ε) * γ * inner M (e k a) (e k b) +
    (1 + 1 / ε) * permSym ((e k).trans (e' k).symm) a b)) / (Fintype.card A * cstep γ ε)

theorem cstep_pos {γ ε : ℝ} (hγ : 0 ≤ γ) (hε : 0 < ε) : 0 < cstep γ ε := by
  unfold cstep; positivity

theorem permSym_row (π : Ω ≃ Ω) (a : Ω) : ∑ b, permSym π a b = 1 := by
  simp only [permSym, ← sum_div, sum_add_distrib, sum_ite_eq, mem_univ, if_true]
  rw [Fintype.sum_equiv π (fun b => if π b = a then (1 : ℝ) else 0)
    (fun b => if b = a then 1 else 0) fun b => rfl]
  norm_num

omit [DecidableEq Ω] in
theorem inner_row {M : Matrix (Fin N) (Fin N) ℝ} (hM : IsSymmStoch M) (e : Ω ≃ R × Fin N)
    (a : Ω) : ∑ b, inner M (e a) (e b) = 1 := by
  rw [e.sum_comp (inner M (e a))]
  simp [inner, Fintype.sum_prod_type, hM.row]

theorem step_symmStoch {M : Matrix (Fin N) (Fin N) ℝ} (hM : IsSymmStoch M)
    (e e' : A → Ω ≃ R × Fin N) {γ ε : ℝ} (hγ : 0 ≤ γ) (hε : 0 < ε) (hA : 0 < Fintype.card A) :
    IsSymmStoch (stepM M e e' γ ε) where
  nonneg a b := by
    have := cstep_pos hγ hε
    unfold stepM
    refine div_nonneg (sum_nonneg fun k _ => add_nonneg ?_ ?_) (by positivity)
    · unfold inner; split_ifs <;> [exact mul_nonneg (by positivity) (hM.nonneg _ _); simp]
    · unfold permSym; apply mul_nonneg (by positivity); split_ifs <;> norm_num
  symm a b := by
    unfold stepM
    congr 1
    refine sum_congr rfl fun k _ => ?_
    congr 1
    · unfold inner; simp only [eq_comm (a := (e k a).1)]; split_ifs <;> [rw [hM.symm]; rfl]
    · unfold permSym; ring
  row a := by
    have := cstep_pos hγ hε
    unfold stepM
    rw [← sum_div, sum_comm]
    simp only [sum_add_distrib, ← mul_sum, inner_row hM, permSym_row, mul_one, sum_const,
      card_univ, nsmul_eq_mul]
    rw [div_eq_one_iff_eq (by positivity)]; unfold cstep; ring

omit [Fintype R] in
/-- **Row support**: `M'` has row support `≤ |A| (s + 2)`. -/
theorem step_supp {M : Matrix (Fin N) (Fin N) ℝ} {s : ℕ} (hs : RowSupp M s)
    (e e' : A → Ω ≃ R × Fin N) (γ ε : ℝ) : RowSupp (stepM M e e' γ ε) (Fintype.card A * (s + 2)) := by
  classical
  intro a
  set π : A → Ω ≃ Ω := fun k => (e k).trans (e' k).symm
  set T : A → Finset Ω := fun k => univ.filter fun b => inner M (e k a) (e k b) ≠ 0
  have hT : ∀ k, (T k).card ≤ s := fun k => by
    refine (card_le_card_of_injOn (fun b => (e k b).2) (by
      intro b hb
      simp only [T, coe_filter, mem_univ, true_and, Set.mem_setOf_eq, inner] at hb ⊢
      split_ifs at hb with h; exact hb; exact absurd rfl hb) ?_).trans (hs (e k a).2)
    intro b hb b' hb' h
    simp only [T, coe_filter, mem_univ, true_and, Set.mem_setOf_eq, inner] at hb hb'
    split_ifs at hb hb' with h1 h2 <;> try contradiction
    exact (e k).injective (Prod.ext (h1.symm.trans h2) h)
  have hsub : (univ.filter fun b => stepM M e e' γ ε a b ≠ 0) ⊆
      univ.biUnion fun k => T k ∪ {π k a, (π k).symm a} := by
    intro b hb
    simp only [mem_filter, mem_univ, true_and, stepM, div_ne_zero_iff] at hb
    obtain ⟨k, -, hk⟩ := exists_ne_zero_of_sum_ne_zero hb.1
    simp only [mem_biUnion, mem_univ, true_and, mem_union, mem_insert, mem_singleton]
    refine ⟨k, ?_⟩
    by_contra hc
    simp only [T, mem_filter, mem_univ, true_and, not_or, not_not] at hc
    obtain ⟨h1, h2, h3⟩ := hc
    apply hk
    have h3' : π k b ≠ a := fun h => h3 (by rw [← h, Equiv.symm_apply_apply])
    simp only [permSym, h1, mul_zero, zero_add]
    rw [if_neg (Ne.symm h2), if_neg h3']; simp
  calc (univ.filter fun b => stepM M e e' γ ε a b ≠ 0).card
      ≤ (univ.biUnion fun k => T k ∪ {π k a, (π k).symm a}).card := card_le_card hsub
    _ ≤ ∑ k, (T k ∪ {π k a, (π k).symm a}).card := card_biUnion_le
    _ ≤ ∑ _k : A, (s + 2) := sum_le_sum fun k _ =>
        (card_union_le _ _).trans (add_le_add (hT k) (card_le_two))
    _ = _ := by simp


/-- `ℰ_P(x) = |Ω|⁻¹ ∑_c d(x_c, x_{πc})²`, unnormalised. -/
theorem permSym_energy (π : Ω ≃ Ω) (x : Ω → X) :
    ∑ a, ∑ b, permSym π a b * dist (x a) (x b) ^ 2 = ∑ c, dist (x c) (x (π c)) ^ 2 := by
  simp only [permSym, add_div, add_mul, sum_add_distrib, ite_div, ite_mul, zero_div, zero_mul,
    sum_ite_eq, mem_univ, if_true]
  have : ∑ a, ∑ b, (if π b = a then 1 / 2 * dist (x a) (x b) ^ 2 else 0) =
      ∑ b, 1 / 2 * dist (x (π b)) (x b) ^ 2 := by
    rw [sum_comm]; simp
  rw [this, ← sum_add_distrib]
  exact sum_congr rfl fun c _ => by rw [dist_comm (x (π c))]; ring

/-- **The step bound**: `M'` has bound `κ c` where `M` has bound `γ` and the gap holds. -/
theorem step_bound {M : Matrix (Fin N) (Fin N) ℝ} (e e' : A → Ω ≃ R × Fin N) {γ ε κ : ℝ}
    (hγ : 0 ≤ γ) (hε : 0 < ε) (hκ : 0 ≤ κ) (hA : 0 < Fintype.card A) (hN : 0 < N)
    (hb : HasBound M X γ) (hgap : ∀ x : Ω → X, varE x ≤ κ * energy (coupleAvg e e') x) :
    HasBound (stepM M e e' γ ε) X (κ * cstep γ ε) := by
  intro x
  refine (hgap x).trans ?_
  rw [mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ hκ
  have hc := cstep_pos hγ hε
  have hA' : (0 : ℝ) < Fintype.card A := Nat.cast_pos.2 hA
  have hN' : (0 : ℝ) < N := Nat.cast_pos.2 hN
  unfold energy
  rw [mul_div_assoc']
  gcongr
  have key : ∀ k, ∑ a, ∑ b, couple (e k) (e' k) a b * dist (x a) (x b) ^ 2 ≤
      N * ∑ a, ∑ b, ((1 + ε) * γ * inner M (e k a) (e k b) +
        (1 + 1 / ε) * permSym ((e k).trans (e' k).symm) a b) * dist (x a) (x b) ^ 2 := by
    intro k
    refine (coupling (e k) (e' k) hε x).trans ?_
    have hf := fibre_bound hb (e k) x
    simp only [add_mul, sum_add_distrib, mul_assoc, ← mul_sum, permSym_energy]
    nlinarith [mul_le_mul_of_nonneg_left hf (by linarith : (0 : ℝ) ≤ 1 + ε)]
  have hL : ∑ a, ∑ b, coupleAvg e e' a b * dist (x a) (x b) ^ 2 =
      (∑ k, ∑ a, ∑ b, couple (e k) (e' k) a b * dist (x a) (x b) ^ 2) / (Fintype.card A * N) := by
    simp only [coupleAvg, div_mul_eq_mul_div, sum_mul, ← sum_div]
    congr 1
    rw [sum_congr rfl fun a _ => sum_comm]; exact sum_comm
  have hR : ∑ a, ∑ b, stepM M e e' γ ε a b * dist (x a) (x b) ^ 2 =
      (∑ k, ∑ a, ∑ b, ((1 + ε) * γ * inner M (e k a) (e k b) +
        (1 + 1 / ε) * permSym ((e k).trans (e' k).symm) a b) * dist (x a) (x b) ^ 2) /
        (Fintype.card A * cstep γ ε) := by
    simp only [stepM, div_mul_eq_mul_div, sum_mul, ← sum_div]
    congr 1
    rw [sum_congr rfl fun a _ => sum_comm]; exact sum_comm
  rw [hL, hR, mul_div_assoc', div_le_div_iff₀ (by positivity) (by positivity)]
  calc (∑ k, ∑ a, ∑ b, couple (e k) (e' k) a b * dist (x a) (x b) ^ 2) *
        (Fintype.card A * cstep γ ε)
      ≤ (∑ k, (N : ℝ) * ∑ a, ∑ b, ((1 + ε) * γ * inner M (e k a) (e k b) +
          (1 + 1 / ε) * permSym ((e k).trans (e' k).symm) a b) * dist (x a) (x b) ^ 2) *
          (Fintype.card A * cstep γ ε) := by gcongr with k; exact key k
    _ = _ := by rw [← mul_sum]; ring

end C2Core
