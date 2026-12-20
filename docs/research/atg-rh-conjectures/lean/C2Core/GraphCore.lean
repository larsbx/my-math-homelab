/-
# Poincaré energies, regular graphs and expander interfaces

These definitions and `complete_bound` are moved verbatim from `Statement.lean`.
They have no Jung or finite-certificate dependency. `Statement.lean` imports this
module and adds the Jung-class target, preserving every public `C2Core` name.
The calculus and graph-product modules can therefore import their actual graph
prerequisites without importing the unrelated finite Jung certificate chain.
-/
import Mathlib

namespace C2Core

open Filter

universe u

/-! ### Energies and bounds -/

section Energy

variable {V : Type*} [Fintype V] {X : Type*} [MetricSpace X]

/-- `𝒱(x) = |V|⁻² ∑_{i,j} d(xᵢ, xⱼ)²`. **Review:** normalisation as in the note §1, to be
matched against `γ(A_G, d_X²)` of [MN15, Esk22]. -/
noncomputable def varE (x : V → X) : ℝ :=
  (∑ i, ∑ j, dist (x i) (x j) ^ 2) / (Fintype.card V : ℝ) ^ 2

/-- `ℰ_M(x) = |V|⁻¹ ∑_{i,j} M_{ij} d(xᵢ, xⱼ)²`. **Review:** as for `varE`. -/
noncomputable def energy (M : Matrix V V ℝ) (x : V → X) : ℝ :=
  (∑ i, ∑ j, M i j * dist (x i) (x j) ^ 2) / Fintype.card V

/-- Symmetric stochastic matrices. -/
structure IsSymmStoch (M : Matrix V V ℝ) : Prop where
  nonneg : ∀ i j, 0 ≤ M i j
  symm : ∀ i j, M i j = M j i
  row : ∀ i, ∑ j, M i j = 1

/-- `M` has bound `γ` on `X`: `𝒱(x) ≤ γ ℰ_M(x)` for every `x : V → X`. -/
def HasBound (M : Matrix V V ℝ) (X : Type*) [MetricSpace X] (γ : ℝ) : Prop :=
  ∀ x : V → X, varE x ≤ γ * energy M x

end Energy

/-- A class of metric spaces. **Review:** classes live in one universe `u`; C₂ is meant
for all CAT(0) spaces, so the statement should be read with `u` arbitrary. -/
def SpaceClass := (X : Type u) → [MetricSpace X] → Prop

/-- `M` has bound `γ` on every space of the class. -/
def BoundOn {V : Type*} [Fintype V] (M : Matrix V V ℝ) (𝒳 : SpaceClass.{u}) (γ : ℝ) :
    Prop :=
  ∀ (X : Type u) [MetricSpace X], 𝒳 X → HasBound M X γ

/-! ### Graphs -/

/-- A `b`-regular multigraph on `Fin N`: `A i j` arcs from `i` to `j`; `A i i` counts loops,
each loop as one arc. **Review:** loop convention, as in the note §1. -/
structure RegGraph (N b : ℕ) where
  A : Matrix (Fin N) (Fin N) ℕ
  symm : ∀ i j, A i j = A j i
  reg : ∀ i, ∑ j, A i j = b

/-- The normalised adjacency matrix `A / b`. -/
noncomputable def RegGraph.M {N b : ℕ} (G : RegGraph N b) : Matrix (Fin N) (Fin N) ℝ :=
  fun i j => G.A i j / b

theorem RegGraph.symmStoch {N b : ℕ} (G : RegGraph N b) (hb : 0 < b) : IsSymmStoch G.M where
  nonneg _ _ := by unfold RegGraph.M; positivity
  symm i j := by simp [RegGraph.M, G.symm i j]
  row i := by
    simp only [RegGraph.M, ← Finset.sum_div]
    rw [← Nat.cast_sum, G.reg i, div_self (Nat.cast_ne_zero.2 hb.ne')]

/-- **An expander sequence for `𝒳`**: `b`-regular graphs `Γ_k` with `|Γ_k| → ∞` and one
bound `γ` on all of `𝒳`. **Review:** fixed degree `b`, `|Γ_k| → ∞`, a uniform `γ`; no
connectedness is required (a finite bound forces it on any class containing a space with
two points). -/
def IsExpanderSeq (𝒳 : SpaceClass.{u}) : Prop :=
  ∃ (b : ℕ) (N : ℕ → ℕ) (Γ : ∀ k, RegGraph (N k) b) (γ : ℝ),
    0 < b ∧ Tendsto N atTop atTop ∧ ∀ k, BoundOn (Γ k).M 𝒳 γ

/-- `J/N` is symmetric stochastic, and its energy is the variance, so it has bound `1`. -/
theorem complete_bound {N : ℕ} (hN : 0 < N) {X : Type*} [MetricSpace X] :
    IsSymmStoch (fun _ _ => (1 / N : ℝ) : Matrix (Fin N) (Fin N) ℝ) ∧
      HasBound (fun _ _ => (1 / N : ℝ) : Matrix (Fin N) (Fin N) ℝ) X 1 := by
  have hN' : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hN.ne'
  refine ⟨⟨fun _ _ => by positivity, fun _ _ => rfl, fun _ => ?_⟩, fun x => le_of_eq ?_⟩
  · simp [Finset.sum_const, Finset.card_univ]; field_simp
  · simp only [varE, energy, Fintype.card_fin, ← Finset.mul_sum, one_mul]
    field_simp


end C2Core
