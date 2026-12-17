/-
# Gram determinants: rational trigonometry and heights of lattices

Companion to `AllPencils.lean`. Two layers, both free of transcendental functions:

* Part 1 (any field, char ≠ 2 where noted): quadrance, spread and cross of a symmetric
  bilinear form as ratios of Gram determinants, with the triangle laws.
* Part 2 (heights, in multiplicative form): `det (Vᵀ G V)` is the squared covolume of the
  sublattice spanned by the columns of `V`. Height is `½ log` of it and slope is
  `-height / rank`; every statement below is written with powers instead of logarithms,
  so it lives in an ordered field and needs no analysis.

Everything is proved except two items, which are marked:

* `det_submatrix_union_mul_inter_le` — submodularity of height (Koteljanskii). A known
  theorem; its proof needs Schur complements for positive semidefinite matrices.
* `BostTensorConjecture` — a `Prop`, not a theorem. Open in general.

Nothing here is a statement about `e`, `π`, or any transcendence result.
-/
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

open Matrix
open scoped Kronecker

namespace ArithmeticGram

/-! ## Part 1 — rational trigonometry of a symmetric bilinear form -/

section Trig

variable {K : Type*} [Field K] {V : Type*} [AddCommGroup V] [Module K V]
variable (B : V →ₗ[K] V →ₗ[K] K)

/-- Quadrance `Q(v) = ⟨v, v⟩`. -/
def quad (v : V) : K := B v v

/-- The 2 × 2 Gram determinant `G(u, v) = Q(u) Q(v) - ⟨u, v⟩²`. -/
def gram2 (u v : V) : K := quad B u * quad B v - B u v ^ 2

/-- Spread `s(u, v) = G(u, v) / (Q(u) Q(v))`; classically `sin² θ`. -/
noncomputable def spread (u v : V) : K := gram2 B u v / (quad B u * quad B v)

/-- Cross `c(u, v) = ⟨u, v⟩² / (Q(u) Q(v))`; classically `cos² θ`. -/
noncomputable def cross (u v : V) : K := B u v ^ 2 / (quad B u * quad B v)

/-- Archimedes' function `A(a, b, c) = (a + b + c)² - 2 (a² + b² + c²)`. -/
def archimedes (a b c : K) : K := (a + b + c) ^ 2 - 2 * (a ^ 2 + b ^ 2 + c ^ 2)

/-- `gram2` is the determinant of the Gram matrix (given symmetry). -/
theorem gram2_eq_det (hB : ∀ x y, B x y = B y x) (u v : V) :
    gram2 B u v = Matrix.det !![B u u, B u v; B v u, B v v] := by
  rw [Matrix.det_fin_two_of, hB v u]; simp only [gram2, quad]; ring

variable {B}

/-- Quadrance of a difference. -/
theorem quad_sub (hB : ∀ x y, B x y = B y x) (u v : V) :
    quad B (u - v) = quad B u + quad B v - 2 * B u v := by
  simp only [quad, map_sub, LinearMap.sub_apply, hB v u]; ring

/-- Polarization, without dividing by 2. -/
theorem two_mul_inner (hB : ∀ x y, B x y = B y x) (u v : V) :
    2 * B u v = quad B u + quad B v - quad B (u - v) := by
  rw [quad_sub hB]; ring

/-- **Heron / Archimedes.** For a triangle with edge vectors `u, v, u - v`:
`4 G(u, v) = A(Q₁, Q₂, Q₃)`. Collinearity is `A = 0`; classically `16 area² = A`. -/
theorem four_mul_gram2 (hB : ∀ x y, B x y = B y x) (u v : V) :
    4 * gram2 B u v = archimedes (quad B u) (quad B v) (quad B (u - v)) := by
  rw [quad_sub hB]; simp only [gram2, archimedes]; ring

/-- The Gram determinant of a triangle does not depend on which two edges are used. -/
theorem gram2_sub_right (hB : ∀ x y, B x y = B y x) (u v : V) :
    gram2 B u (u - v) = gram2 B u v := by
  simp only [gram2, quad, map_sub, LinearMap.sub_apply, hB v u]; ring

theorem gram2_sub_left (hB : ∀ x y, B x y = B y x) (u v : V) :
    gram2 B v (u - v) = gram2 B u v := by
  simp only [gram2, quad, map_sub, LinearMap.sub_apply, hB v u]; ring

/-- `sin² + cos² = 1`. -/
theorem spread_add_cross {u v : V} (hu : quad B u ≠ 0) (hv : quad B v ≠ 0) :
    spread B u v + cross B u v = 1 := by
  simp only [spread, cross, gram2]; field_simp; ring

/-- **Cross law** (cosine law): `(Q₁ + Q₂ - Q₃)² = 4 Q₁ Q₂ (1 - s₃)`. -/
theorem cross_law (hB : ∀ x y, B x y = B y x) {u v : V}
    (hu : quad B u ≠ 0) (hv : quad B v ≠ 0) :
    (quad B u + quad B v - quad B (u - v)) ^ 2
      = 4 * quad B u * quad B v * (1 - spread B u v) := by
  rw [← two_mul_inner hB]; simp only [spread, gram2]; field_simp; ring

/-- **Spread law** (sine law): the three spreads of a triangle satisfy
`s₃ · Q₁ Q₂ = s₂ · Q₁ Q₃ = s₁ · Q₂ Q₃ = G`. -/
theorem spread_law (hB : ∀ x y, B x y = B y x) {u v : V}
    (hu : quad B u ≠ 0) (hv : quad B v ≠ 0) (hw : quad B (u - v) ≠ 0) :
    spread B u v * (quad B u * quad B v) = gram2 B u v ∧
    spread B u (u - v) * (quad B u * quad B (u - v)) = gram2 B u v ∧
    spread B v (u - v) * (quad B v * quad B (u - v)) = gram2 B u v := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [spread]; field_simp
  · simp only [spread]; rw [gram2_sub_right hB]; field_simp
  · simp only [spread]; rw [gram2_sub_left hB]; field_simp

/-- Pure algebra behind the triple spread formula. -/
theorem archimedes_spreads {Q₁ Q₂ Q₃ G s₁ s₂ s₃ : K}
    (h₁ : Q₁ ≠ 0) (h₂ : Q₂ ≠ 0) (h₃ : Q₃ ≠ 0)
    (hG : 4 * G = archimedes Q₁ Q₂ Q₃)
    (e₁ : s₁ * (Q₂ * Q₃) = G) (e₂ : s₂ * (Q₁ * Q₃) = G) (e₃ : s₃ * (Q₁ * Q₂) = G) :
    archimedes s₁ s₂ s₃ = 4 * s₁ * s₂ * s₃ := by
  have hP : Q₁ * Q₂ * Q₃ ≠ 0 := mul_ne_zero (mul_ne_zero h₁ h₂) h₃
  set t := G / (Q₁ * Q₂ * Q₃) with ht
  have r₁ : s₁ = Q₁ * t := by rw [ht, ← e₁]; field_simp
  have r₂ : s₂ = Q₂ * t := by rw [ht, ← e₂]; field_simp
  have r₃ : s₃ = Q₃ * t := by rw [ht, ← e₃]; field_simp
  have hGt : G = t * (Q₁ * Q₂ * Q₃) := by rw [ht]; field_simp
  have hA : archimedes s₁ s₂ s₃ = t ^ 2 * archimedes Q₁ Q₂ Q₃ := by
    rw [r₁, r₂, r₃]; simp only [archimedes]; ring
  rw [hA, ← hG, r₁, r₂, r₃]
  linear_combination (4 * t ^ 2) * hGt

/-- **Triple spread formula** (angle sum of a triangle), for a triangle with edge vectors
`u, v, u - v`: `(s₁ + s₂ + s₃)² = 2 (s₁² + s₂² + s₃²) + 4 s₁ s₂ s₃`. -/
theorem triple_spread (hB : ∀ x y, B x y = B y x) {u v : V}
    (hu : quad B u ≠ 0) (hv : quad B v ≠ 0) (hw : quad B (u - v) ≠ 0) :
    archimedes (spread B v (u - v)) (spread B u (u - v)) (spread B u v)
      = 4 * spread B v (u - v) * spread B u (u - v) * spread B u v := by
  obtain ⟨e₃, e₂, e₁⟩ := spread_law hB hu hv hw
  exact archimedes_spreads hu hv hw (four_mul_gram2 hB u v) e₁ e₂ e₃

end Trig

section Ordered

variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]
variable {V : Type*} [AddCommGroup V] [Module K V] {B : V →ₗ[K] V →ₗ[K] K}

/-- **Hadamard** in rank 2: `G(u, v) ≤ Q(u) Q(v)`; equivalently spread ≤ 1. -/
theorem gram2_le (u v : V) : gram2 B u v ≤ quad B u * quad B v := by
  simp only [gram2]; nlinarith [sq_nonneg (B u v)]

/-- **Cauchy–Schwarz** for a positive semidefinite form: `0 ≤ G(u, v)`. -/
theorem gram2_nonneg (hB : ∀ x y, B x y = B y x) (hpos : ∀ x, 0 ≤ B x x) (u v : V) :
    0 ≤ gram2 B u v := by
  have key : ∀ a b : K, 0 ≤ a ^ 2 * B u u + 2 * (a * b) * B u v + b ^ 2 * B v v := by
    intro a b
    have h := hpos (a • u + b • v)
    simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, smul_eq_mul,
      hB v u] at h
    nlinarith [h]
  have hQu := hpos u
  have hQv := hpos v
  simp only [gram2, quad]
  rcases eq_or_lt_of_le hQv with h0 | hpv
  · -- `B v v = 0` forces `B u v = 0`
    have hz : B u v = 0 := by
      by_contra hne
      have h1 := key 1 (-(B u u + 1) / (2 * B u v))
      have e : 2 * (1 * (-(B u u + 1) / (2 * B u v))) * B u v = -(B u u + 1) := by
        field_simp
      rw [← h0] at h1
      nlinarith [h1, e]
    rw [hz, ← h0]; simp
  · have h1 := key (B v v) (-(B u v))
    have e : B v v ^ 2 * B u u + 2 * (B v v * -(B u v)) * B u v + (-(B u v)) ^ 2 * B v v
        = B v v * (B u u * B v v - B u v ^ 2) := by ring
    rw [e] at h1
    exact nonneg_of_mul_nonneg_right h1 hpv

/-- Spread lies in `[0, 1]` for a positive form: half the height defect of the plane
`⟨u, v⟩` against its two lines is `≤ 0`. -/
theorem spread_mem_Icc (hB : ∀ x y, B x y = B y x) (hpos : ∀ x, 0 ≤ B x x) {u v : V}
    (hu : 0 < quad B u) (hv : 0 < quad B v) :
    0 ≤ spread B u v ∧ spread B u v ≤ 1 := by
  have hp : 0 < quad B u * quad B v := mul_pos hu hv
  refine ⟨div_nonneg (gram2_nonneg hB hpos u v) hp.le, ?_⟩
  rw [spread, div_le_one hp]; exact gram2_le u v

end Ordered

/-! ## Part 2 — heights of lattices, multiplicatively -/

section Gram

variable {R : Type*} [CommRing R]
variable {ι κ ι' κ' : Type*} [Fintype ι] [Fintype κ] [Fintype ι'] [Fintype κ']

/-- Gram matrix of the columns of `V` for the form `G`. Its determinant is the squared
covolume of the sublattice they span. -/
def gram (G : Matrix ι ι R) (V : Matrix ι κ R) : Matrix κ κ R := Vᵀ * G * V

/-- The form `⟨x, y⟩_G = xᵀ G y`. -/
def form (G : Matrix ι ι R) (x y : ι → R) : R := x ⬝ᵥ G *ᵥ y

/-- The pure tensor `x ⊗ y`. -/
def tprod (x : ι → R) (y : ι' → R) : ι × ι' → R := fun p => x p.1 * y p.2

omit [Fintype κ] [Fintype κ'] in
/-- **Gram matrices of tensor products are Kronecker products.** -/
theorem gram_kronecker (G₁ : Matrix ι ι R) (G₂ : Matrix ι' ι' R)
    (V₁ : Matrix ι κ R) (V₂ : Matrix ι' κ' R) :
    gram (G₁ ⊗ₖ G₂) (V₁ ⊗ₖ V₂) = gram G₁ V₁ ⊗ₖ gram G₂ V₂ := by
  simp only [gram, mul_kronecker_mul]
  rfl

omit [Fintype ι] [Fintype κ] [Fintype κ'] in
/-- `(G₁ ⊗ G₂)(y₁ ⊗ y₂) = G₁ y₁ ⊗ G₂ y₂`. -/
theorem kronecker_mulVec_tprod (G₁ : Matrix κ ι R) (G₂ : Matrix κ' ι' R) [Fintype ι]
    (y₁ : ι → R) (y₂ : ι' → R) :
    (G₁ ⊗ₖ G₂) *ᵥ tprod y₁ y₂ = tprod (G₁ *ᵥ y₁) (G₂ *ᵥ y₂) := by
  funext p
  simp only [mulVec, dotProduct, tprod, kroneckerMap_apply, Fintype.sum_prod_type]
  rw [Finset.sum_mul_sum]
  exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring

omit [Fintype κ] [Fintype κ'] in
/-- `⟨x₁ ⊗ x₂, a ⊗ b⟩ = ⟨x₁, a⟩ ⟨x₂, b⟩` for the standard dot product. -/
theorem tprod_dotProduct_tprod (x₁ a : ι → R) (x₂ b : ι' → R) :
    tprod x₁ x₂ ⬝ᵥ tprod a b = (x₁ ⬝ᵥ a) * (x₂ ⬝ᵥ b) := by
  simp only [dotProduct, tprod, Fintype.sum_prod_type]
  rw [Finset.sum_mul_sum]
  exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring

omit [Fintype κ] [Fintype κ'] in
/-- The form on pure tensors is the product of the forms: the cross of two rank-one
tensors is the product of the crosses of their factors. -/
theorem form_kronecker_tprod (G₁ : Matrix ι ι R) (G₂ : Matrix ι' ι' R)
    (x₁ y₁ : ι → R) (x₂ y₂ : ι' → R) :
    form (G₁ ⊗ₖ G₂) (tprod x₁ x₂) (tprod y₁ y₂) = form G₁ x₁ y₁ * form G₂ x₂ y₂ := by
  simp only [form, kronecker_mulVec_tprod, tprod_dotProduct_tprod]

variable [DecidableEq ι] [DecidableEq κ] [DecidableEq ι'] [DecidableEq κ']

omit [DecidableEq ι] [DecidableEq ι'] in
/-- **Covolume of a decomposable sublattice.** In height form:
`h(M₁ ⊗ M₂) = k₂ · h(M₁) + k₁ · h(M₂)`. -/
theorem det_gram_kronecker (G₁ : Matrix ι ι R) (G₂ : Matrix ι' ι' R)
    (V₁ : Matrix ι κ R) (V₂ : Matrix ι' κ' R) :
    (gram (G₁ ⊗ₖ G₂) (V₁ ⊗ₖ V₂)).det
      = (gram G₁ V₁).det ^ Fintype.card κ' * (gram G₂ V₂).det ^ Fintype.card κ := by
  rw [gram_kronecker, det_kronecker]

/-- **Slope additivity**: `μ(Λ₁ ⊗ Λ₂) = μ(Λ₁) + μ(Λ₂)`, as
`det (G₁ ⊗ G₂) = det G₁ ^ n₂ · det G₂ ^ n₁`. -/
theorem det_kronecker_form (G₁ : Matrix ι ι R) (G₂ : Matrix ι' ι' R) :
    (G₁ ⊗ₖ G₂).det = G₁.det ^ Fintype.card ι' * G₂.det ^ Fintype.card ι :=
  det_kronecker G₁ G₂

end Gram

section Floor

variable {ι κ : Type*} [Fintype ι] [Fintype κ] [DecidableEq κ]

/-- **Integrality floor** (Liouville in Gram form): a sublattice of an integral lattice
with positive Gram determinant has Gram determinant `≥ 1`, i.e. height `≥ 0`. -/
theorem one_le_det_gram_int (G : Matrix ι ι ℤ) (V : Matrix ι κ ℤ)
    (h : 0 < (gram G V).det) : 1 ≤ (gram G V).det := h

/-- The same floor after embedding in an ordered field. -/
theorem one_le_det_gram_cast {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]
    (G : Matrix ι ι ℤ) (V : Matrix ι κ ℤ)
    (h : 0 < (gram (G.map (Int.cast : ℤ → K)) (V.map (Int.cast : ℤ → K))).det) :
    1 ≤ (gram (G.map (Int.cast : ℤ → K)) (V.map (Int.cast : ℤ → K))).det := by
  have e : gram (G.map (Int.cast : ℤ → K)) (V.map (Int.cast : ℤ → K))
      = (gram G V).map (Int.castRingHom K) := by
    simp only [gram, Matrix.map_mul, Matrix.transpose_map]
    rfl
  rw [e, ← RingHom.mapMatrix_apply, ← RingHom.map_det] at h ⊢
  simp only [eq_intCast] at h ⊢
  have h' : (0 : ℤ) < (gram G V).det := by exact_mod_cast h
  exact_mod_cast h'

end Floor

/-! ## Semistability and tensor products -/

section Semistable

variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]

/-- Positive definite symmetric form (stated by hand to avoid analysis imports). -/
def IsPosDef {ι : Type*} [Fintype ι] (G : Matrix ι ι K) : Prop :=
  Gᵀ = G ∧ ∀ x : ι → K, x ≠ 0 → 0 < form G x x

/-- **Semistable lattice**, multiplicatively: every sublattice `M` of rank `k` with
nonzero covolume satisfies `covol(Λ)^k ≤ covol(M)^n`, i.e. `μ(M) ≤ μ(Λ)`. -/
def Semistable {ι : Type*} [Fintype ι] [DecidableEq ι] (G : Matrix ι ι K) : Prop :=
  ∀ (k : ℕ) (V : Matrix ι (Fin k) ℤ),
    0 < (gram G (V.map (Int.cast : ℤ → K))).det →
      G.det ^ k ≤ (gram G (V.map (Int.cast : ℤ → K))).det ^ Fintype.card ι

variable {ι κ ι' κ' : Type*} [Fintype ι] [Fintype κ] [Fintype ι'] [Fintype κ']
variable [DecidableEq ι] [DecidableEq κ] [DecidableEq ι'] [DecidableEq κ']

/-- **Decomposable sublattices never destabilize.** If `M₁ ⊆ Λ₁` and `M₂ ⊆ Λ₂` each satisfy
the semistability inequality, so does `M₁ ⊗ M₂ ⊆ Λ₁ ⊗ Λ₂`. The content of Bost's conjecture
is therefore entirely in the sublattices that are not of this form. -/
theorem decomposable_slope_le (G₁ : Matrix ι ι K) (G₂ : Matrix ι' ι' K)
    (V₁ : Matrix ι κ K) (V₂ : Matrix ι' κ' K)
    (hD₁ : 0 ≤ G₁.det) (hD₂ : 0 ≤ G₂.det)
    (h₁ : G₁.det ^ Fintype.card κ ≤ (gram G₁ V₁).det ^ Fintype.card ι)
    (h₂ : G₂.det ^ Fintype.card κ' ≤ (gram G₂ V₂).det ^ Fintype.card ι') :
    (G₁ ⊗ₖ G₂).det ^ (Fintype.card κ * Fintype.card κ')
      ≤ (gram (G₁ ⊗ₖ G₂) (V₁ ⊗ₖ V₂)).det ^ (Fintype.card ι * Fintype.card ι') := by
  rw [det_gram_kronecker, det_kronecker]
  set n₁ := Fintype.card ι
  set n₂ := Fintype.card ι'
  set k₁ := Fintype.card κ
  set k₂ := Fintype.card κ'
  set D₁ := G₁.det
  set D₂ := G₂.det
  set d₁ := (gram G₁ V₁).det
  set d₂ := (gram G₂ V₂).det
  have a₁ : (D₁ ^ k₁) ^ (n₂ * k₂) ≤ (d₁ ^ n₁) ^ (n₂ * k₂) :=
    pow_le_pow_left₀ (pow_nonneg hD₁ _) h₁ _
  have a₂ : (D₂ ^ k₂) ^ (n₁ * k₁) ≤ (d₂ ^ n₂) ^ (n₁ * k₁) :=
    pow_le_pow_left₀ (pow_nonneg hD₂ _) h₂ _
  have hm := mul_le_mul a₁ a₂ (pow_nonneg (pow_nonneg hD₂ _) _)
    (le_trans (pow_nonneg (pow_nonneg hD₁ _) _) a₁)
  calc (D₁ ^ n₂ * D₂ ^ n₁) ^ (k₁ * k₂)
      = (D₁ ^ k₁) ^ (n₂ * k₂) * (D₂ ^ k₂) ^ (n₁ * k₁) := by ring
    _ ≤ (d₁ ^ n₁) ^ (n₂ * k₂) * (d₂ ^ n₂) ^ (n₁ * k₁) := hm
    _ = (d₁ ^ k₂ * d₂ ^ k₁) ^ (n₁ * n₂) := by ring

/-- **Bost's tensor-product conjecture** (open in general; the intended field is `ℝ`):
the tensor product of semistable lattices is semistable. A `Prop`, not a theorem. -/
def BostTensorConjecture (K : Type*) [Field K] [LinearOrder K] [IsStrictOrderedRing K] : Prop :=
  ∀ (n₁ n₂ : ℕ) (G₁ : Matrix (Fin n₁) (Fin n₁) K) (G₂ : Matrix (Fin n₂) (Fin n₂) K),
    IsPosDef G₁ → IsPosDef G₂ → Semistable G₁ → Semistable G₂ → Semistable (G₁ ⊗ₖ G₂)

/-- **Submodularity of height** (Koteljanskii's inequality): for a positive definite form
and index sets `S, T`, `det G[S ∪ T] · det G[S ∩ T] ≤ det G[S] · det G[T]`.
Known theorem; NOT proved here (needs Schur complements for positive forms). -/
theorem det_submatrix_union_mul_inter_le {ι : Type*} [Fintype ι] [DecidableEq ι]
    (G : Matrix ι ι K) (hG : IsPosDef G) (S T : Finset ι) :
    (G.submatrix (Subtype.val : ↥(S ∪ T) → ι) Subtype.val).det
        * (G.submatrix (Subtype.val : ↥(S ∩ T) → ι) Subtype.val).det
      ≤ (G.submatrix (Subtype.val : ↥S → ι) Subtype.val).det
        * (G.submatrix (Subtype.val : ↥T → ι) Subtype.val).det := by
  sorry

end Semistable

end ArithmeticGram
