/-
# C2-NOTE Lemma 4.1: the induction on `j`

`GapLaw 𝒳 m κ a N` packages what the vertex laws and Lemma 3.4 provide at fibre size `N`:
fibrations `e k, e' k : Fin (N^m) ≃ R × Fin N`, `k ∈ A`, `0 < |A| ≤ a`, with the gap
`𝒱(x) ≤ κ ℰ_K(x)` on every space of `𝒳` (`K = coupleAvg e e'`). **It is a hypothesis
here**; deriving it from Lemma 3.4 is the separate vertex-law step.

Given `GapLaw` at every `N = 2^k`, `lemma41` builds, for `D = 2^d`, symmetric stochastic
`M_j` on `D^{m^j}` points with row support `≤ (3a)^j D` and bound `gam j` on `𝒳`, where
`gam 0 = 1`, `gam (j+1) = κ ((1+ε) gam j + 1 + 1/ε)`; and `gam j ≤ C' αʲ` with
`α = κ (1+ε) > 1`, `C' = 1 + κ (1+1/ε)/(α − 1)` (`gam_le`).
-/
import C2Core.SparseStep
import C2Core.Lemma52

namespace C2Core

open Finset

universe u

/-- **The gap law at fibre size `N`** (hypothesis; see the header). -/
def GapLaw (𝒳 : SpaceClass.{u}) (m : ℕ) (κ : ℝ) (a N : ℕ) : Prop :=
  ∃ (A : Type) (_ : Fintype A) (R : Type) (_ : Fintype R) (_ : DecidableEq R)
    (e e' : A → Fin (N ^ m) ≃ R × Fin N),
    0 < Fintype.card A ∧ Fintype.card A ≤ a ∧
    ∀ (X : Type u) [MetricSpace X], 𝒳 X → ∀ x : Fin (N ^ m) → X,
      varE x ≤ κ * energy (coupleAvg e e') x

/-- The bounds `gam 0 = 1`, `gam (j+1) = κ c(gam j)`. -/
noncomputable def gam (κ ε : ℝ) : ℕ → ℝ
  | 0 => 1
  | j + 1 => κ * cstep (gam κ ε j) ε

theorem gam_nonneg {κ ε : ℝ} (hκ : 0 ≤ κ) (hε : 0 < ε) : ∀ j, 0 ≤ gam κ ε j
  | 0 => zero_le_one
  | j + 1 => mul_nonneg hκ (cstep_pos (gam_nonneg hκ hε j) hε).le

/-- `gam j ≤ C' αʲ`. -/
theorem gam_le {κ ε : ℝ} (hκ : 0 ≤ κ) (hε : 0 < ε) (hα : 1 < κ * (1 + ε)) :
    ∀ j, gam κ ε j ≤ (1 + κ * (1 + 1 / ε) / (κ * (1 + ε) - 1)) * (κ * (1 + ε)) ^ j := by
  set L := κ * (1 + 1 / ε) / (κ * (1 + ε) - 1)
  have hL : L * (κ * (1 + ε) - 1) = κ * (1 + 1 / ε) := div_mul_cancel₀ _ (by linarith)
  have hL0 : 0 ≤ L := div_nonneg (by positivity) (by linarith)
  clear_value L
  suffices h : ∀ j, gam κ ε j + L ≤ (1 + L) * (κ * (1 + ε)) ^ j by
    intro j; linarith [h j]
  intro j
  induction j with
  | zero => simp [gam]
  | succ j ih =>
    have e : gam κ ε (j + 1) + L = κ * (1 + ε) * (gam κ ε j + L) := by
      simp only [gam, cstep]; linear_combination -hL
    rw [e, pow_succ]
    nlinarith [ih]

/-! ### Relabelling -/

section Reindex

variable {V V' : Type*} [Fintype V] [Fintype V'] {M : Matrix V V ℝ}

theorem IsSymmStoch.reindex (h : IsSymmStoch M) (e : V' ≃ V) :
    IsSymmStoch (fun i j => M (e i) (e j)) where
  nonneg _ _ := h.nonneg _ _
  symm _ _ := h.symm _ _
  row i := by rw [e.sum_comp (M (e i))]; exact h.row _

theorem RowSupp.reindex {s : ℕ} (h : RowSupp M s) (e : V' ≃ V) :
    RowSupp (fun i j => M (e i) (e j)) s := fun i => by
  refine le_trans (le_of_eq ?_) (h (e i))
  refine card_bij (fun j _ => e j) (by simp) (fun _ _ _ _ h => e.injective h) ?_
  intro b hb; exact ⟨e.symm b, by simpa using hb, by simp⟩

theorem RowSupp.mono {s t : ℕ} (h : RowSupp M s) (hst : s ≤ t) : RowSupp M t :=
  fun i => (h i).trans hst

end Reindex

/-! ### Lemma 4.1 -/

/-- **Lemma 4.1** (given the gap law): for `D = 2^d ≥ 2` and every `j` there is a symmetric
stochastic matrix on `D^{m^j}` points with row support `≤ (3a)^j D` and bound `gam j` on
`𝒳`. -/
theorem lemma41 (𝒳 : SpaceClass.{u}) {m d a : ℕ} (hm : 1 ≤ m) (hd : 1 ≤ d) {κ ε : ℝ}
    (hκ : 0 ≤ κ) (hε : 0 < ε) (hgap : ∀ k, 1 ≤ k → GapLaw 𝒳 m κ a (2 ^ k)) :
    ∀ j, ∃ M : Matrix (Fin ((2 ^ d) ^ m ^ j)) (Fin ((2 ^ d) ^ m ^ j)) ℝ,
      IsSymmStoch M ∧ RowSupp M ((3 * a) ^ j * 2 ^ d) ∧ BoundOn M 𝒳 (gam κ ε j) := by
  intro j
  induction j with
  | zero =>
    have hN : 0 < (2 ^ d) ^ m ^ 0 := by positivity
    refine ⟨fun _ _ => 1 / ((2 ^ d) ^ m ^ 0 : ℕ), (complete_bound hN (X := ℝ)).1, ?_,
      fun X _ _ => (complete_bound hN).2⟩
    intro i
    simp
  | succ j ih =>
    obtain ⟨M, hM, hs, hb⟩ := ih
    have hk : 1 ≤ d * m ^ j := Nat.one_le_iff_ne_zero.2 (by positivity)
    obtain ⟨A, _, R, _, _, e, e', hA, ha, hgapX⟩ := hgap (d * m ^ j) hk
    have hsz : (2 ^ d) ^ m ^ j = 2 ^ (d * m ^ j) := by rw [pow_mul]
    have hsz' : (2 ^ d) ^ m ^ (j + 1) = (2 ^ (d * m ^ j)) ^ m := by
      rw [← pow_mul, pow_succ, ← mul_assoc, pow_mul]
    set c : Fin ((2 ^ d) ^ m ^ j) ≃ Fin (2 ^ (d * m ^ j)) := finCongr hsz
    set M₀ : Matrix (Fin (2 ^ (d * m ^ j))) (Fin (2 ^ (d * m ^ j))) ℝ :=
      fun i i' => M (c.symm i) (c.symm i')
    have hM₀ : IsSymmStoch M₀ := hM.reindex c.symm
    have hs₀ : RowSupp M₀ ((3 * a) ^ j * 2 ^ d) := hs.reindex c.symm
    have hγ := gam_nonneg hκ hε j
    set M' := stepM M₀ e e' (gam κ ε j) ε
    refine ⟨fun i i' => M' (finCongr hsz' i) (finCongr hsz' i'),
      (step_symmStoch hM₀ e e' hγ hε hA).reindex _, ?_, fun X _ hX => ?_⟩
    · refine ((step_supp hs₀ e e' _ ε).mono ?_).reindex _
      have h1 : 1 ≤ (3 * a) ^ j * 2 ^ d := Nat.one_le_iff_ne_zero.2 (by
        have : 0 < a := hA.trans_le ha; positivity)
      calc Fintype.card A * ((3 * a) ^ j * 2 ^ d + 2)
          ≤ a * (3 * ((3 * a) ^ j * 2 ^ d)) := Nat.mul_le_mul ha (by omega)
        _ = (3 * a) ^ (j + 1) * 2 ^ d := by ring
    · refine HasBound.reindex ?_ _
      exact step_bound e e' hγ hε hκ hA (by positivity)
        (HasBound.reindex (hb X hX) c.symm) (hgapX X hX)

end C2Core
