/-
# All-pencils inequality over 𝔽₂ — formalization targets

STATUS: statement skeleton. Type-checks against Mathlib on Lean 4.37.0 (definitions and all
statements elaborate; Tier D is fully proved; every other theorem is `sorry`). Not built by CI.

Statement skeleton for the pure-mathematics core of the "Gowers-U4-F2 Frontier Map v1.0".
Everything here is finite linear algebra over `ZMod 2` plus elementary arithmetic.
Nothing in this file is about, or claims anything about, the U⁴ inverse theorem.

Design decisions (they make the development self-contained):

* `prank` is DEFINED by the two-subspace formula
    ρ(S) = min_{U,W} codim U + codim W + dim res_{U,W}(S).
  The identification with the slice/partition rank of the order-3 tensor is a cited
  standard fact and is deliberately NOT part of this file.
* `bias` is DEFINED as the average of 2^{-rank A} over A ∈ S. The probabilistic reading
  `Pr_{x,z}[xᵀAz = 0 ∀ A ∈ S]` is a separate optional lemma (`bias_eq_card_zeros`).
* The main theorem for dim ≤ 3 is a direct case split on (dim S, ρ(S)); no induction /
  "amortized step" machinery is needed at this size.

Tiers:  A = Segre (rank-one) geometry,  B = the inequality,  C = calibration,
        D = bookkeeping arithmetic (fully proved here).
-/
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.FiniteDimensional.Defs
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

open Matrix Module

namespace AllPencils

/-! ## Setup -/

/-- The field with two elements. -/
abbrev F₂ := ZMod 2

/-- `m × n` matrices over 𝔽₂. -/
abbrev Mat (m n : ℕ) := Matrix (Fin m) (Fin n) F₂

variable {m n : ℕ}

/-- The bilinear form `(x, z) ↦ xᵀ A z`. -/
def bil (A : Mat m n) (x : Fin m → F₂) (z : Fin n → F₂) : F₂ := x ⬝ᵥ A *ᵥ z

/-- Matrices whose bilinear form vanishes on `U × W`. -/
def ann (U : Submodule F₂ (Fin m → F₂)) (W : Submodule F₂ (Fin n → F₂)) :
    Submodule F₂ (Mat m n) where
  carrier := {A | ∀ u ∈ U, ∀ w ∈ W, bil A u w = 0}
  zero_mem' := by intro u _ w _; simp [bil]
  add_mem' := by
    intro A B hA hB u hu w hw
    have h1 := hA u hu w hw
    have h2 := hB u hu w hw
    simp only [bil] at h1 h2 ⊢
    rw [Matrix.add_mulVec, dotProduct_add, h1, h2, add_zero]
  smul_mem' := by
    intro c A hA u hu w hw
    have h1 := hA u hu w hw
    simp only [bil] at h1 ⊢
    rw [Matrix.smul_mulVec, dotProduct_smul, h1, smul_zero]

/-- `dim res_{U,W}(S)`: the dimension of `S` restricted to `U × W`. -/
noncomputable def resDim (S : Submodule F₂ (Mat m n))
    (U : Submodule F₂ (Fin m → F₂)) (W : Submodule F₂ (Fin n → F₂)) : ℕ :=
  finrank F₂ S - finrank F₂ ↥(S ⊓ ann U W)

/-- The quantity minimized in the pencil partition rank. -/
noncomputable def cost (S : Submodule F₂ (Mat m n))
    (p : Submodule F₂ (Fin m → F₂) × Submodule F₂ (Fin n → F₂)) : ℕ :=
  (m - finrank F₂ p.1) + (n - finrank F₂ p.2) + resDim S p.1 p.2

/-- Pencil partition rank `ρ(S) = min_{U,W} codim U + codim W + dim res_{U,W}(S)`. -/
noncomputable def prank (S : Submodule F₂ (Mat m n)) : ℕ := ⨅ p, cost S p

open Classical in
/-- `B(S) = 𝔼_{A ∈ S} 2^{-rank A}`. -/
noncomputable def bias (S : Submodule F₂ (Mat m n)) : ℚ :=
  (∑ A : Mat m n, if A ∈ S then ((1 : ℚ) / 2) ^ A.rank else 0) / 2 ^ finrank F₂ S

/-- Span of all columns of all members of `S`. -/
def colSpace (S : Submodule F₂ (Mat m n)) : Submodule F₂ (Fin m → F₂) :=
  ⨆ A ∈ S, LinearMap.range A.mulVecLin

/-- Span of all rows of all members of `S`. -/
def rowSpace (S : Submodule F₂ (Mat m n)) : Submodule F₂ (Fin n → F₂) :=
  ⨆ A ∈ S, LinearMap.range Aᵀ.mulVecLin

/-! ## Basic facts about `prank` -/

/-- Take `U = ⊤`, `W = ⊤`. -/
theorem prank_le_finrank (S : Submodule F₂ (Mat m n)) : prank S ≤ finrank F₂ S := by
  sorry

theorem prank_eq_zero_iff (S : Submodule F₂ (Mat m n)) : prank S = 0 ↔ S = ⊥ := by
  sorry

theorem prank_mono {S T : Submodule F₂ (Mat m n)} (h : S ≤ T) : prank S ≤ prank T := by
  sorry

/-- Single-factor bound, column side: take `U = (colSpace S)ᗮ`, `W = ⊤`. -/
theorem prank_le_finrank_colSpace (S : Submodule F₂ (Mat m n)) :
    prank S ≤ finrank F₂ (colSpace S) := by
  sorry

/-- Single-factor bound, row side. -/
theorem prank_le_finrank_rowSpace (S : Submodule F₂ (Mat m n)) :
    prank S ≤ finrank F₂ (rowSpace S) := by
  sorry

/-- Row/column change `A ↦ P A Q` as a linear map. -/
def conj (P : Matrix (Fin m) (Fin m) F₂) (Q : Matrix (Fin n) (Fin n) F₂) :
    Mat m n →ₗ[F₂] Mat m n where
  toFun A := P * A * Q
  map_add' A B := by rw [Matrix.mul_add, Matrix.add_mul]
  map_smul' c A := by simp

/-- `ρ` is invariant under invertible row/column change. -/
theorem prank_map_conj (S : Submodule F₂ (Mat m n))
    {P : Matrix (Fin m) (Fin m) F₂} {Q : Matrix (Fin n) (Fin n) F₂}
    (hP : IsUnit P) (hQ : IsUnit Q) : prank (S.map (conj P Q)) = prank S := by
  sorry

/-- `B` is invariant under invertible row/column change. -/
theorem bias_map_conj (S : Submodule F₂ (Mat m n))
    {P : Matrix (Fin m) (Fin m) F₂} {Q : Matrix (Fin n) (Fin n) F₂}
    (hP : IsUnit P) (hQ : IsUnit Q) : bias (S.map (conj P Q)) = bias S := by
  sorry

/-! ## Tier A — rank-one (Segre) geometry -/

section AnyField

variable {K : Type*} [Field K]

/-- Rank one means a nonzero outer product. (Any field.) -/
theorem rank_eq_one_iff_vecMulVec (A : Matrix (Fin m) (Fin n) K) :
    A.rank = 1 ↔ ∃ u : Fin m → K, ∃ v : Fin n → K, u ≠ 0 ∧ v ≠ 0 ∧ A = vecMulVec u v := by
  sorry

/-- A vanishing sum of `k` outer products forces `dim⟨uᵢ⟩ + dim⟨vᵢ⟩ ≤ k`. (Any field.)
With `U, V` the matrices whose columns are the `uᵢ, vᵢ`, this is `U Vᵀ = 0 ⟹ rk U + rk V ≤ k`. -/
theorem finrank_span_add_le_of_sum_vecMulVec_eq_zero {k : ℕ}
    (u : Fin k → Fin m → K) (v : Fin k → Fin n → K)
    (h : ∑ i, vecMulVec (u i) (v i) = 0) :
    finrank K (Submodule.span K (Set.range u)) + finrank K (Submodule.span K (Set.range v))
      ≤ k := by
  sorry

end AnyField

/-- Rank-one sum lemma over 𝔽₂: `uvᵀ + u'wᵀ` has rank ≤ 1 iff the two share a factor. -/
theorem rank_vecMulVec_add_le_one_iff {u u' : Fin m → F₂} {v w : Fin n → F₂}
    (hu : u ≠ 0) (hu' : u' ≠ 0) (hv : v ≠ 0) (hw : w ≠ 0) :
    (vecMulVec u v + vecMulVec u' w).rank ≤ 1 ↔ u = u' ∨ v = w := by
  sorry

/-- Four distinct nonzero vectors of `𝔽₂^m` span dimension ≥ 3
(a 2-dimensional 𝔽₂-space has only three nonzero vectors). -/
theorem three_le_finrank_span_of_four (u : Fin 4 → Fin m → F₂)
    (hinj : Function.Injective u) (hne : ∀ i, u i ≠ 0) :
    3 ≤ finrank F₂ (Submodule.span F₂ (Set.range u)) := by
  sorry

/-- No rank-one 4-arc: four distinct rank-one matrices summing to zero contain two whose
sum is again rank one (i.e. a ruling pair). -/
theorem exists_rank_one_add_of_sum_eq_zero (A : Fin 4 → Mat m n)
    (hinj : Function.Injective A) (hrk : ∀ i, (A i).rank = 1) (hsum : ∑ i, A i = 0) :
    ∃ i j, i ≠ j ∧ (A i + A j).rank = 1 := by
  sorry

/-- Ruling line from four points: a 3-dimensional `S` with four distinct rank-one members
contains two rank-one members whose sum is rank one. -/
theorem exists_ruling_pair_of_four_rank_one (S : Submodule F₂ (Mat m n))
    (hS : finrank F₂ S = 3) (A : Fin 4 → Mat m n) (hinj : Function.Injective A)
    (hmem : ∀ i, A i ∈ S) (hrk : ∀ i, (A i).rank = 1) :
    ∃ B ∈ S, ∃ C ∈ S, B ≠ C ∧ B.rank = 1 ∧ C.rank = 1 ∧ (B + C).rank = 1 := by
  sorry

/-- A ruling line costs one: if `S` contains distinct rank-one `B, C` with `B + C` rank one
then `ρ(S) ≤ dim S - 1`. (NOT via "small row/column span" — that statement is false.) -/
theorem prank_le_pred_of_ruling_pair (S : Submodule F₂ (Mat m n))
    {B C : Mat m n} (hB : B ∈ S) (hC : C ∈ S) (hne : B ≠ C)
    (hBr : B.rank = 1) (hCr : C.rank = 1) (hBC : (B + C).rank = 1) :
    prank S ≤ finrank F₂ S - 1 := by
  sorry

/-! ## Tier B — the all-pencils inequality for `dim S ≤ 3` -/

/-- Base case: `ρ(S) = 1 ⟹ B(S) ≤ 3/4` (any dimension of `S`). -/
theorem bias_le_of_prank_eq_one (S : Submodule F₂ (Mat m n)) (h : prank S = 1) :
    bias S ≤ 3 / 4 := by
  sorry

/-- Dimension 2, `ρ = 2`. Arithmetic core: not all three nonzero members are rank one,
so `Σ 2^{-rank} ≤ 5/4`. -/
theorem bias_le_of_finrank_two (S : Submodule F₂ (Mat m n))
    (hd : finrank F₂ S = 2) (h : prank S = 2) : bias S ≤ (3 / 4) ^ 2 := by
  sorry

/-- Dimension 3, `ρ = 3`: the sharp case, `Σ_{A ≠ 0} 2^{-rank A} ≤ 19/8`. -/
theorem bias_le_of_finrank_three_prank_three (S : Submodule F₂ (Mat m n))
    (hd : finrank F₂ S = 3) (h : prank S = 3) : bias S ≤ (3 / 4) ^ 3 := by
  sorry

/-- **All-pencils inequality, `dim S ≤ 3`, every ambient size.** -/
theorem bias_le_pow_prank (S : Submodule F₂ (Mat m n)) (hd : finrank F₂ S ≤ 3) :
    bias S ≤ (3 / 4) ^ prank S := by
  sorry

/-- Equality case: exactly the spans of rank-one blocks `uᵢvᵢᵀ` with the `uᵢ` independent
and the `vᵢ` independent. -/
theorem bias_eq_pow_prank_iff (S : Submodule F₂ (Mat m n)) (hd : finrank F₂ S ≤ 3) :
    bias S = (3 / 4) ^ prank S ↔
      ∃ (k : ℕ) (u : Fin k → Fin m → F₂) (v : Fin k → Fin n → F₂),
        LinearIndependent F₂ u ∧ LinearIndependent F₂ v ∧
        S = Submodule.span F₂ (Set.range fun i => vecMulVec (u i) (v i)) := by
  sorry

open Classical in
/-- Optional: the probabilistic reading of the bias. -/
theorem bias_eq_card_zeros (S : Submodule F₂ (Mat m n)) :
    bias S =
      (Fintype.card {p : (Fin m → F₂) × (Fin n → F₂) // ∀ A ∈ S, bil A p.1 p.2 = 0} : ℚ)
        / 2 ^ (m + n) := by
  sorry

/-! ## Tier C — calibration -/

/-- The diagonal pencil `⟨E₁₁, …, Eₙₙ⟩`. -/
def diagPencil (n : ℕ) : Submodule F₂ (Mat n n) :=
  Submodule.span F₂ (Set.range fun i : Fin n => Matrix.single i i (1 : F₂))

/-- `ρ(diag) = n`. In the `(U, W)` formulation this has a direct proof: the kernel `K` of
`c ↦ Σ cᵢ eᵢeᵢᵀ |_{U×W}` satisfies `dim K ≤ codim U + codim W` (restrict `c` to the
non-pivot coordinates of `W`; what is left is supported on `{p : e_p ∈ Uᗮ}`). -/
theorem prank_diagPencil (n : ℕ) : prank (diagPencil n) = n := by
  sorry

/-- `B(diag) = (3/4)ⁿ`: the inequality is sharp in every dimension, and the constant
`1 / log₂(4/3)` cannot be improved. -/
theorem bias_diagPencil (n : ℕ) : bias (diagPencil n) = (3 / 4) ^ n := by
  sorry

/-- Generic pencils have full partition rank, in counting form:
`#{(M₁,…,Mₙ) : ρ(span) < n} / 2^{n³} ≤ 42 · n² · 2^{-(n² - n + 1)}`. -/
theorem card_prank_lt_le (n : ℕ) :
    Fintype.card {M : Fin n → Mat n n // prank (Submodule.span F₂ (Set.range M)) < n}
        * 2 ^ (n ^ 2 - n + 1)
      ≤ 42 * n ^ 2 * 2 ^ (n ^ 3) := by
  sorry

/-! ## Tier D — bookkeeping arithmetic (proved) -/

/-- Exponent bound used in the union bound for `card_prank_lt_le`. -/
theorem exponent_bound (n p q : ℤ) (hn : 2 ≤ n) (hp : 0 ≤ p) (hq : 0 ≤ q) (hpq : p + q < n) :
    p * (n - p) + q * (n - q) + (p + q + 1) * (n - (p + q + 1)) - (n - p) * (n - q) * (p + q + 1)
      ≤ -n ^ 2 + n - 1 := by
  have key :
      p * (n - p) + q * (n - q) + (p + q + 1) * (n - (p + q + 1))
          - (n - p) * (n - q) * (p + q + 1)
        = -n ^ 2 + n - 1 - ((p + q) * p * q - p * q) - (p + q) * ((n - 2) * (n - 1 - (p + q))) := by
    ring
  have h1 : 0 ≤ (p + q) * ((n - 2) * (n - 1 - (p + q))) :=
    mul_nonneg (by linarith) (mul_nonneg (by linarith) (by linarith))
  have h2 : 0 ≤ (p + q) * p * q - p * q := by
    rcases eq_or_lt_of_le hp with hp0 | hp0
    · subst hp0; simp
    rcases eq_or_lt_of_le hq with hq0 | hq0
    · subst hq0; simp
    have : 0 ≤ (p + q - 1) * (p * q) := mul_nonneg (by linarith) (mul_nonneg hp hq)
    nlinarith [this]
  linarith

/-- Density threshold, discrete form. With input `c = p^{-L}` and density channel `p^{-K·r}`:
a linear budget `r ≤ C·L` gives density `≥ c^{K·C}` (polynomial in `c`). -/
theorem threshold (p K C L r : ℕ) (hp : 1 ≤ p) (hr : r ≤ C * L) :
    p ^ (K * r) ≤ (p ^ L) ^ (K * C) := by
  rw [← pow_mul]
  apply Nat.pow_le_pow_right hp
  calc K * r ≤ K * (C * L) := Nat.mul_le_mul_left K hr
    _ = L * (K * C) := by ring

/-- One affine stage `r' ≤ a·r + b·L` preserves a linear budget `r ≤ C·L`. -/
theorem budget_step (a b C L r r' : ℕ) (hr : r ≤ C * L) (h : r' ≤ a * r + b * L) :
    r' ≤ (a * C + b) * L := by
  calc r' ≤ a * r + b * L := h
    _ ≤ a * (C * L) + b * L := Nat.add_le_add_right (Nat.mul_le_mul_left a hr) _
    _ = (a * C + b) * L := by ring

/-- Finitely many affine stages preserve a linear budget: if `r 0 ≤ C₀·L` and
`r (i+1) ≤ a i · r i + b i · L`, then `r k ≤ C k · L` for the explicit constants `C`. -/
theorem budget_chain (a b r : ℕ → ℕ) (C₀ L : ℕ) (h0 : r 0 ≤ C₀ * L)
    (hstep : ∀ i, r (i + 1) ≤ a i * r i + b i * L) (k : ℕ) :
    r k ≤ (Nat.rec C₀ (fun i c => a i * c + b i) k) * L := by
  induction k with
  | zero => simpa using h0
  | succ k ih => exact budget_step _ _ _ _ _ _ ih (hstep k)

/-- The Hosseini–Lovett exponent bookkeeping, as arithmetic only: fibre codimension `L^β`,
Step-4 defect exponent `β + 1` (in `d`), Step-5 exponent `β·(β+1)` (in `d`), hence `β³ + β²`
in `L`. This records the composition of exponents; it is not a theorem about the paper. -/
theorem hl_exponent (β : ℕ) : β * (β * (β + 1)) = β ^ 3 + β ^ 2 := by ring

example : (4 : ℕ) * (4 * (4 + 1)) = 80 := by norm_num
example : (1 : ℕ) * (1 * (1 + 1)) = 2 := by norm_num

end AllPencils
