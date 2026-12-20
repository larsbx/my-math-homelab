/-
# An amplifier without the divisibility condition: round, then replace

`replAmplifier` (Lemma 5.2) realises the lazy Cesàro matrix `S` of `Γ` *exactly* on the
ports of the cloud, so `Q · S` must be integral: `2τ (4h)^{2τ} ∣ Q`. Rounding `S` first
(Lemma 4.2, `roundGraph`) needs only room, not divisibility:

* `cesaro_rowSupp`: `S = L / D` with `L` natural and `D = t (2b)ᵗ` (`cesaro_int`), so a row of
  `S` has at most `D` nonzero entries.
* `lemma52_round`: for any `Q ≥ 2D`, round `S` to a `Q`-regular `R` (bound `≤ 2κ`,
  `round_bound`), realise `R` by a port involution (`exists_realising`) and replace
  (`CAT0.repl_bound`): bound `(12 + 72κ) β`, `κ = max{12, 48γ/t}` from Lemma 5.1.
* `round_fixed`: once `3504 β ≤ t`, `κ = 12` at `γ = 876 β`, and `(12 + 72·12) β = 876 β`.
* `roundAmplifier`, **`expanderSeqWith_of_cloud_round`**: an `h`-regular cloud on
  `Q ≥ 4τ (4h)^{2τ}` vertices with bound `β ≥ 1` on a class of complete CAT(0) spaces, and
  `3504 β ≤ 2τ`, give **degree `2h` and `γ = 876 β`**. No divisibility. The smaller `γ` (vs
  `5292 β`) is because `repl_bound` is used directly, not through the note's `C₀`, `C₁`.
* `not_boundOn_of_not_isExpanderSeq`, `lt_of_boundOn_of_not_isExpanderSeq`: read in reverse,
  on a class with no expander sequence every `h`-regular cloud on `Q ≥ 4τ (4h)^{2τ}`
  vertices, `τ ≥ 1752`, has every bound `β > τ / 1752`, i.e. `β ≳ log₂ Q / (3504 log₂ 4h)`.

The stated sufficient size requirement is exponential in `β` for fixed degree.
`Realises.rowSupp` also proves a necessary bound by the *actual* row support, not by
the upper estimate `t (2b)^t`. On simple regular bases of degree `b ≥ 3` and girth
`> 2t`, a separate ball-counting argument gives support at least `(b - 1)^t`;
this conditional observation is not formalized in this file. The support theorem
alone does not assert an exponential lower bound for every base graph or realization.
-/
import C2Core.Amplify
import C2Core.Rounding

namespace C2Core

open Finset

universe u

/-! ### Room on the ports -/

/-- The lazy Cesàro matrix of a `b`-regular graph has row support `≤ t (2b)ᵗ`. -/
theorem cesaro_rowSupp {n b : ℕ} (Γ : RegGraph n b) (hb : 0 < b) {t : ℕ} (ht : 0 < t) :
    RowSupp (cesaro (lazy Γ.M) t) (t * (2 * b) ^ t) := by
  obtain ⟨L, hL⟩ := cesaro_int Γ.A hb ht
  have hL' : ∀ u v, ((t * (2 * b) ^ t : ℕ) : ℝ) * cesaro (lazy Γ.M) t u v = L u v := hL
  have hSs : IsSymmStoch (cesaro (lazy Γ.M) t) := (Γ.symmStoch hb).lazy.cesaro ht
  have hD : t * (2 * b) ^ t ≠ 0 := Nat.pos_iff_ne_zero.1 (Nat.mul_pos ht (pow_pos (by omega) _))
  intro u
  have hrowR : (∑ v, (L u v : ℝ)) = ((t * (2 * b) ^ t : ℕ) : ℝ) := by
    simp_rw [← hL' u, ← mul_sum, hSs.row, mul_one]
  have hrow : ∑ v, L u v = t * (2 * b) ^ t := by exact_mod_cast hrowR
  calc (univ.filter fun v => cesaro (lazy Γ.M) t u v ≠ 0).card
      ≤ ∑ v ∈ univ.filter (fun v => cesaro (lazy Γ.M) t u v ≠ 0), L u v := by
        rw [card_eq_sum_ones]
        refine sum_le_sum fun v hv => Nat.one_le_iff_ne_zero.2 fun h0 => ?_
        have h1 := hL' u v
        rw [h0, Nat.cast_zero] at h1
        exact (mem_filter.1 hv).2 ((mul_eq_zero.1 h1).resolve_left (Nat.cast_ne_zero.2 hD))
    _ ≤ ∑ v, L u v := sum_le_sum_of_subset (filter_subset _ _)
    _ = t * (2 * b) ^ t := hrow

/-- **Replacement needs room**: a port involution realising `S` sends a port of cloud `u` into
every `v` with `S_{uv} ≠ 0`, so the row support of `S` is at most the number of ports. -/
theorem Realises.rowSupp {V W : Type*} [Fintype V] [DecidableEq V] [Fintype W]
    {μ : V × W ≃ V × W} {S : Matrix V V ℝ} (hμ : Realises μ S) (hW : 0 < Fintype.card W) :
    RowSupp S (Fintype.card W) := by
  intro u
  calc (univ.filter fun v => S u v ≠ 0).card
      ≤ (univ.image fun q => (μ (u, q)).1).card := by
        refine card_le_card fun v hv => ?_
        have h0 : ((univ.filter fun q => (μ (u, q)).1 = v).card : ℝ) ≠ 0 := by
          rw [hμ u v]
          exact mul_ne_zero (Nat.cast_ne_zero.2 hW.ne') (mem_filter.1 hv).2
        have h1 : (univ.filter fun q => (μ (u, q)).1 = v).card ≠ 0 := by exact_mod_cast h0
        obtain ⟨q, hq⟩ := card_ne_zero.1 h1
        exact mem_image.2 ⟨q, mem_univ _, (mem_filter.1 hq).2⟩
    _ ≤ (univ : Finset W).card := card_image_le
    _ = Fintype.card W := card_univ

/-! ### One rounded replacement step -/

/-- **Lemma 5.2 without divisibility.** For any `Q ≥ 2 · 2τ (4h)^{2τ}`, one `Γ'` has bound
`(12 + 36 · 2κ) β`, `κ = max{12, 48γ/2τ}`, on every complete CAT(0) space where `Γ`, `H` have
bounds `γ ≥ 0`, `β ≥ 1`. -/
theorem lemma52_round {n h Q τ : ℕ} (hh : 0 < h) (hτ : 0 < τ)
    (hQ : 2 * (2 * τ * (2 * (2 * h)) ^ (2 * τ)) ≤ Q)
    (Γ : RegGraph n (2 * h)) (H : RegGraph Q h) :
    ∃ Γ' : RegGraph (n * Q) (2 * h), ∀ (X : Type u) [MetricSpace X], CAT0 X → CompleteSpace X →
      ∀ {γ β : ℝ}, 0 ≤ γ → 1 ≤ β → HasBound Γ.M X γ → HasBound H.M X β →
        HasBound Γ'.M X ((12 + 36 * (2 * max 12 (48 * γ / (2 * τ)))) * β) := by
  have hb : 0 < 2 * h := by omega
  have ht : 0 < 2 * τ := by omega
  have hQ0 : 0 < Q := by
    have hD : 0 < 2 * τ * (2 * (2 * h)) ^ (2 * τ) := Nat.mul_pos ht (pow_pos (by omega) _)
    generalize 2 * τ * (2 * (2 * h)) ^ (2 * τ) = D at hD hQ
    omega
  have hSs : IsSymmStoch (cesaro (lazy Γ.M) (2 * τ)) := (Γ.symmStoch hb).lazy.cesaro ht
  obtain ⟨R, hR⟩ : ∃ R : RegGraph n Q, ∀ (X : Type u) [MetricSpace X] {κ : ℝ}, 0 ≤ κ →
      HasBound (cesaro (lazy Γ.M) (2 * τ)) X κ → HasBound R.M X (2 * κ) :=
    ⟨roundGraph hSs (cesaro_rowSupp Γ hb ht) hQ, fun _ _ _ hκ hS =>
      round_bound hSs (cesaro_rowSupp Γ hb ht) hQ hQ0 hκ hS⟩
  have hN : ∀ u v, (Fintype.card (Fin Q) : ℝ) * R.M u v = R.A u v := fun u v => by
    have : (Q : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hQ0.ne'
    simp only [Fintype.card_fin, RegGraph.M]
    field_simp
  have hrow : ∀ u, ∑ v, R.A u v = Fintype.card (Fin Q) := fun u => by
    rw [Fintype.card_fin]; exact R.reg u
  obtain ⟨μ, hμ, hreal⟩ := exists_realising R.A R.symm hN hrow
  refine ⟨replGraph H μ hμ, fun X _ hX _ γ β hγ hβ hΓ hH => ?_⟩
  rw [replGraph_M H hh μ hμ]
  have hκ : (0 : ℝ) ≤ max 12 (48 * γ / (2 * τ)) := le_max_of_le_left (by norm_num)
  have hRb := hR X hκ (hX.lazy_cesaro (Γ.symmStoch hb) hγ hΓ hτ)
  exact HasBound.reindex (hX.repl_bound (by simpa using hQ0) hβ hH (by linarith) hRb
    (R.symmStoch hQ0).nonneg hreal) finProdFinEquiv.symm

/-- The rounded step maps `876 β` into itself once `3504 β ≤ t`: then `48 · 876 β / t ≤ 12`. -/
theorem round_fixed {β t : ℝ} (ht : 3504 * β ≤ t) (ht0 : 0 < t) :
    (12 + 36 * (2 * max 12 (48 * (876 * β) / t))) * β ≤ 876 * β := by
  have h : 48 * (876 * β) / t ≤ 12 := by
    rw [div_le_iff₀ ht0]; linarith
  rw [max_eq_left h]
  linarith

/-! ### The amplifier and Theorem A from a cloud -/

/-- **The rounded replacement amplifier.** A cloud `H` (`h`-regular on `Q` vertices, bound
`β ≥ 1` on a class of complete CAT(0) spaces) with `3504 β ≤ 2τ` and `4τ (4h)^{2τ} ≤ Q` keeps
`876 β` at degree `2h`. No divisibility. -/
noncomputable def roundAmplifier (𝒳 : SpaceClass.{u})
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    {h Q τ : ℕ} (hh : 0 < h) (hτ : 0 < τ) (hQ : 2 * (2 * τ * (2 * (2 * h)) ^ (2 * τ)) ≤ Q)
    (H : RegGraph Q h) {β : ℝ} (hβ : 1 ≤ β) (hH : BoundOn H.M 𝒳 β)
    (ht : 3504 * β ≤ 2 * τ) : Amplifier 𝒳 (2 * h) Q (876 * β) where
  step _ G := (lemma52_round hh hτ hQ G H).choose
  keeps _ G hG X _ hX := by
    obtain ⟨hc, hcomp⟩ := h𝒳 X hX
    have hτ' : (0 : ℝ) < 2 * τ := by have : (0 : ℝ) < τ := Nat.cast_pos.2 hτ; linarith
    exact RegGraph.mono ((lemma52_round hh hτ hQ G H).choose_spec X hc hcomp
      (by linarith) hβ (hG X hX) (hH X hX)) (round_fixed ht hτ')

/-- **Theorem A from a cloud, without divisibility**: an `h`-regular cloud on
`Q ≥ 4τ (4h)^{2τ}` vertices with bound `β ≥ 1` and `3504 β ≤ 2τ` gives degree `2h`,
bound `876 β`. -/
theorem expanderSeqWith_of_cloud_round (𝒳 : SpaceClass.{u})
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    {h Q τ : ℕ} (hh : 0 < h) (hτ : 0 < τ) (hQ : 2 * (2 * τ * (2 * (2 * h)) ^ (2 * τ)) ≤ Q)
    (H : RegGraph Q h) {β : ℝ} (hβ : 1 ≤ β) (hH : BoundOn H.M 𝒳 β)
    (ht : 3504 * β ≤ 2 * τ) : ExpanderSeqWith 𝒳 (2 * h) (876 * β) := by
  have hQ1 : 1 < Q := by
    have hD : 0 < 2 * τ * (2 * (2 * h)) ^ (2 * τ) := Nat.mul_pos (by omega) (pow_pos (by omega) _)
    generalize 2 * τ * (2 * (2 * h)) ^ (2 * τ) = D at hD hQ
    omega
  exact (roundAmplifier 𝒳 h𝒳 hh hτ hQ H hβ hH ht).expanderSeqWith hQ1 (by linarith)

/-! ### Read in reverse: lower bounds where expanders fail -/

/-- **No expanders, no small cloud bound.** On a class of complete CAT(0) spaces with no
expander sequence, no `h`-regular cloud on `Q ≥ 4τ (4h)^{2τ}` vertices has a bound `β ≥ 1`
with `3504 β ≤ 2τ`. -/
theorem not_boundOn_of_not_isExpanderSeq (𝒳 : SpaceClass.{u})
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    (hno : ¬ IsExpanderSeq 𝒳) {h Q τ : ℕ} (hh : 0 < h) (hτ : 0 < τ)
    (hQ : 2 * (2 * τ * (2 * (2 * h)) ^ (2 * τ)) ≤ Q) (H : RegGraph Q h) {β : ℝ} (hβ : 1 ≤ β)
    (ht : 3504 * β ≤ 2 * τ) : ¬ BoundOn H.M 𝒳 β := fun hH =>
  hno ((expanderSeqWith_of_cloud_round 𝒳 h𝒳 hh hτ hQ H hβ hH ht).isExpanderSeq (by omega))

/-- **The quantitative form.** There, every bound `β` of an `h`-regular cloud on
`Q ≥ 4τ (4h)^{2τ}` vertices with `τ ≥ 1752` exceeds `τ / 1752`. With the largest such `τ`,
this is `β ≳ log₂ Q / (3504 log₂ (4h))`. -/
theorem lt_of_boundOn_of_not_isExpanderSeq (𝒳 : SpaceClass.{u})
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    (hno : ¬ IsExpanderSeq 𝒳) {h Q τ : ℕ} (hh : 0 < h) (hτ : 1752 ≤ τ)
    (hQ : 2 * (2 * τ * (2 * (2 * h)) ^ (2 * τ)) ≤ Q) (H : RegGraph Q h) {β : ℝ}
    (hH : BoundOn H.M 𝒳 β) : (τ : ℝ) / 1752 < β := by
  by_contra hle
  push_neg at hle
  have hτ' : (1752 : ℝ) ≤ τ := by exact_mod_cast hτ
  exact not_boundOn_of_not_isExpanderSeq 𝒳 h𝒳 hno hh (by omega) hQ H (β := τ / 1752)
    (by rw [le_div_iff₀ (by norm_num)]; linarith)
    (by rw [mul_div_assoc', div_le_iff₀ (by norm_num)]; linarith)
    (fun X _ hX => RegGraph.mono (hH X hX) hle)

end C2Core
