/-
# C2-NOTE Lemma 3.3 (cube presentation) and the Jung constants

* `cube_classes`: in `𝔽₂^{2m}` with basis `a_i, b_i (i < ℓ)` and `c_k (k < m − ℓ)`, the
  coordinate subspaces `P_σ = ⟨c, (σ_i ? b_i : a_i)⟩` have dimension `m` and
  `m + |σ − τ|` coordinates in their union, with `|σ − τ| < m`; checked for all `ℓ < m ≤ 4`.
  `Lemma33` reads this as dimensions and gives the isometric cube.
* `jung_strict`, `cube_le_jung`: `c_n² < c_{n+1}²` and `1/4 ≤ c_n²` for `n ≥ 1`, where
  `c_n² = n / 2(n+1)` is the squared Jung constant; and the squared ratios of the regular
  simplex and the cube, computed from coordinates.
-/
import Mathlib

namespace C2Core

/-- Coordinates of `P_σ` in `Fin (2m)`: `a_i = i`, `b_i = ℓ + i`, `c_k = 2ℓ + k`.
**Review:** the note's columns `a_i, b_i, c_k` encoded as coordinate vectors, with
`σ i = true` choosing `b_i`. -/
def cubeMask (m ℓ : ℕ) (σ : Fin ℓ → Bool) : Finset (Fin (2 * m)) :=
  Finset.univ.filter fun k => k.val ∈ (Finset.range (m - ℓ)).image (2 * ℓ + ·) ∪
    Finset.univ.image fun i : Fin ℓ => if σ i then ℓ + i.val else i.val

def hamming {ℓ : ℕ} (σ τ : Fin ℓ → Bool) : ℕ := (Finset.univ.filter fun i => σ i ≠ τ i).card

def CubeOK (m ℓ : ℕ) : Prop :=
  ∀ σ τ : Fin ℓ → Bool, (cubeMask m ℓ σ).card = m ∧
    (cubeMask m ℓ σ ∪ cubeMask m ℓ τ).card = m + hamming σ τ ∧ hamming σ τ < m

instance (m ℓ : ℕ) : Decidable (CubeOK m ℓ) := by unfold CubeOK; infer_instance

theorem cube_classes : CubeOK 2 1 ∧ CubeOK 3 1 ∧ CubeOK 3 2 ∧ CubeOK 4 1 ∧ CubeOK 4 2 ∧
    CubeOK 4 3 := by decide +kernel

/-! ### Jung constants -/

theorem jung_strict (n : ℕ) :
    (n : ℚ) / (2 * (n + 1)) < ((n + 1 : ℕ) : ℚ) / (2 * ((n + 1 : ℕ) + 1)) := by
  push_cast
  rw [div_lt_div_iff₀ (by positivity) (by positivity)]
  nlinarith

theorem cube_le_jung {n : ℕ} (hn : 1 ≤ n) : (1 : ℚ) / 4 ≤ n / (2 * (n + 1)) := by
  have : (1 : ℚ) ≤ n := by exact_mod_cast hn
  rw [div_le_div_iff₀ (by norm_num) (by positivity)]
  nlinarith

theorem sum_indicator {n : ℕ} (i : Fin n) (A B : ℚ) :
    ∑ j : Fin n, (if j = i then A else B) = A + (n - 1) * B := by
  have h : ∀ j, (if j = i then A else B) = B + if j = i then A - B else 0 := by
    intro j; split_ifs <;> ring
  simp only [h, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_univ, if_true,
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  ring

/-- Squared distance from the centroid of the standard `k`-simplex `{e_0, …, e_k}` to a
vertex is `k/(k+1)`; its edges have squared length `2`; so `(rad/diam)² = k / 2(k+1)`. -/
theorem simplex_centroid (k : ℕ) (i : Fin (k + 1)) :
    ∑ j : Fin (k + 1), ((if j = i then (1 : ℚ) else 0) - 1 / ((k : ℚ) + 1)) ^ 2 =
      (k : ℚ) / (k + 1) := by
  have h : ∀ j, ((if j = i then (1 : ℚ) else 0) - 1 / ((k : ℚ) + 1)) ^ 2 =
      if j = i then (1 - 1 / ((k : ℚ) + 1)) ^ 2 else (1 / ((k : ℚ) + 1)) ^ 2 := by
    intro j; split_ifs <;> ring
  simp only [h, sum_indicator]
  push_cast
  field_simp
  ring

theorem simplex_edge (k : ℕ) (i i' : Fin (k + 1)) (hii' : i ≠ i') :
    ∑ j : Fin (k + 1), ((if j = i then (1 : ℚ) else 0) - if j = i' then 1 else 0) ^ 2 = 2 := by
  have h : ∀ j, ((if j = i then (1 : ℚ) else 0) - if j = i' then 1 else 0) ^ 2 =
      (if j = i then 1 else 0) + if j = i' then 1 else 0 := by
    intro j; split_ifs with h1 h2 <;> first | (subst h1; subst h2; exact absurd rfl hii') | norm_num
  simp only [h, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_univ, if_true]
  norm_num

/-- The cube `{0,1}^k`: squared distance from its centre is `k/4`, its diameter squared is
`k`, so `(rad/diam)² = 1/4`. -/
theorem cube_centre (k : ℕ) (v : Fin k → Bool) :
    ∑ j : Fin k, ((if v j then (1 : ℚ) else 0) - 1 / 2) ^ 2 = (k : ℚ) / 4 := by
  have h : ∀ j, ((if v j then (1 : ℚ) else 0) - 1 / 2) ^ 2 = 1 / 4 := by
    intro j; split <;> norm_num
  simp only [h, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  ring

end C2Core
