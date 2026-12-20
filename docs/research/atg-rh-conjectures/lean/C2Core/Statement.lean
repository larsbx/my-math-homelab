/-
# C2-NOTE §1: the statement of C₂

Definitions for Theorem A and Corollary C₂: the energies `𝒱` and `ℰ_M`, the bound
`γ(M, 𝒳)`, regular multigraphs, expander sequences, the finite Jung condition, and the
target `JungC2`. `JungC2` is *stated*, not proved; it is the theorem the remaining steps
(Lemmas 3.4–5.2, Theorem A) must prove. Every definition here is a modelling choice: see
"Definitions to review" in `lean/README.md` before trusting that `JungC2` means C₂.

Proved here, as checks on the definitions and as the first pieces of the proof:
* `complete_bound`: the complete matrix `J/N` is symmetric stochastic with bound `1`
  (Lemma 4.1's base case `M_{D,0}`); its energy equals the variance.
* `CAT0.no_cube_of_jung`: a CAT(0) space with the 2-dimensional Jung bound contains no
  isometric `Q₃` (from `CAT0.tet_jung`).
* `jung_real`, `real_mem_jungCAT0`: `ℝ` is in the class, so `JungC2` is not vacuous.
* `no_gap_zero`: in such a space no `f : Sub 8 → X` has `B₁ = 1` and `B₄ = 4`. This is
  Lemma 3.4's contradiction for a single space; Lemma 3.4 needs it in the ultralimit.
-/
import C2Core.GraphCore
import C2Core.Jung

namespace C2Core

open Filter

universe u

/-! ### The Jung condition and the target -/

/-- `c_n² = n / 2(n+1)`. -/
noncomputable def jungSq (n : ℕ) : ℝ := n / (2 * (n + 1))

/-- **The finite Jung bound** `rad(B) ≤ c_n · diam(B)` for finite `B ⊆ X`, with centres in
`X`: if all squared distances in `B` are `≤ D`, then for every `ε > 0` some `y` has
`d(y, b)² ≤ c_n² D + ε` on `B`. **Review:** [CL10, Thm 1.3] states the criterion for all
bounded sets; restricting to finite sets relies on its proof producing a *finite* violating
set (`n + 2` points) when `dim > n` (`CITED-FACTS-CHECK.md`). -/
def JungBound (n : ℕ) (X : Type*) [MetricSpace X] : Prop :=
  ∀ (B : Finset X) (D : ℝ), (∀ a ∈ B, ∀ b ∈ B, dist a b ^ 2 ≤ D) →
    ∀ ε > 0, ∃ y : X, ∀ b ∈ B, dist y b ^ 2 ≤ jungSq n * D + ε

/-- Complete CAT(0) spaces with the `n`-dimensional Jung bound. **Review:** by
[CL10, Thm 1.3] (cited, not formalized) these are the complete CAT(0) spaces of Kleiner
dimension `≤ n`; `CAT0` itself is defined in `CAT0.lean` and needs review. -/
def JungCAT0 (n : ℕ) : SpaceClass.{u} := fun X _ => CAT0 X ∧ CompleteSpace X ∧ JungBound n X

/-- **Target: Corollary C₂** (Jung form). One expander sequence for every complete CAT(0)
space with the 2-dimensional Jung bound. Proved as `jungC2` (`Lemma34.lean`). -/
def JungC2 : Prop := IsExpanderSeq (JungCAT0.{u} 2)

/-! ### Checks and first pieces -/

/-- `ℝ` satisfies the 2-dimensional Jung bound (indeed `rad² ≤ diam²/4`). -/
theorem jung_real : JungBound 2 ℝ := by
  intro B D hD ε hε
  rcases B.eq_empty_or_nonempty with rfl | hne
  · exact ⟨0, by simp⟩
  refine ⟨(B.min' hne + B.max' hne) / 2, fun b hb => ?_⟩
  have h1 := B.min'_le b hb
  have h2 := B.le_max' b hb
  have h3 := hD _ (B.max'_mem hne) _ (B.min'_mem hne)
  rw [Real.dist_eq, sq_abs] at h3 ⊢
  have h4 := mul_nonneg (sub_nonneg.2 h1) (sub_nonneg.2 h2)
  simp only [jungSq]
  norm_num
  nlinarith

/-- Non-vacuity: `ℝ` is in the class of `JungC2`. -/
theorem real_mem_jungCAT0 : JungCAT0.{0} 2 ℝ := ⟨cat0_real, inferInstance, jung_real⟩

namespace CAT0

variable {X : Type*} [MetricSpace X] (hX : CAT0 X)
include hX

/-- A CAT(0) space with the 2-dimensional Jung bound has no isometric `Q₃`. -/
theorem no_cube_of_jung (hJ : JungBound 2 X) (g : (Fin 3 → Bool) → X)
    (hg : ∀ σ τ, dist (g σ) (g τ) ^ 2 = hamming σ τ) : False := by
  classical
  obtain ⟨y, hy⟩ := hJ (Finset.univ.image fun i => g (tet i)) 2 (by
    simp only [Finset.mem_image, Finset.mem_univ, true_and]
    rintro _ ⟨i, rfl⟩ _ ⟨j, rfl⟩
    rcases eq_or_ne i j with rfl | h
    · simp
    · rw [hg, tet_hamming i j h]; norm_num) (1 / 24) (by norm_num)
  obtain ⟨i, hi⟩ := hX.tet_jung g hg y
  have := hy _ (Finset.mem_image_of_mem _ (Finset.mem_univ i))
  norm_num [jungSq] at this
  linarith

end CAT0

/-- In a CAT(0) space with the 2-dimensional Jung bound, no `f : Sub 8 → X` has
`B₁ = 1` and `B₄ = 4`: Lemma 3.4's contradiction, in a single space. -/
theorem no_gap_zero {X : Type*} [MetricSpace X] (hX : CAT0 X) (hJ : JungBound 2 X)
    (f : Sub (2 * 4) → X) (hB1 : ∀ x, ClassR 4 1 x → B f x = 1)
    (hBm : ∀ x, ClassR 4 4 x → B f x = 4) : False :=
  hX.no_cube_of_jung hJ _ (cube_4_3_cat0 hX f hB1 hBm)

end C2Core
