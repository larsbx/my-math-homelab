/-
# Theorem A as a modular interface: base graph × amplification

Theorem A only uses its cloud `H` through two numbers: its degree `h` and its bound `β` on
the class. This file states that, with explicit constants, and separates the cloud from
the amplification step, so that a new base graph or a new graph product slots in without
touching the rest of the proof.

* `ExpanderSeqWith 𝒳 b γ`: an expander sequence with *given* degree `b` and bound `γ`
  (`IsExpanderSeq` hides both behind `∃`).
* `Amplifier 𝒳 b Q Γ`: any operation `RegGraph n b → RegGraph (n Q) b` that keeps the bound
  `Γ` on `𝒳`. Iterating it from one vertex gives `ExpanderSeqWith 𝒳 b Γ`
  (`Amplifier.expanderSeqWith`). Lemma 5.2 is one instance (`replAmplifier`); any other
  product proved to keep a bound (zig-zag, derandomised squaring, lifts) is another.
* **`expanderSeqWith_of_cloud`**: an `h`-regular cloud on `Q` vertices with bound `β ≥ 1` on a
  class of complete CAT(0) spaces, and `τ` with `5184 β ≤ 2τ` and `2τ (4h)^{2τ} ∣ Q`, give
  degree `b = 2h` and `γ = 5292 β`. `theoremA` is this, with the cloud from Lemmas 4.1–4.2.
* `le_of_hasBound`: any `x` with positive energy bounds `β` below by `varE x / energy x`.
  With `X = ℝ` in the class (`real_mem_jungCAT0`), numerical eigenvectors give lower bounds
  on `β`, never upper ones; `C2Core/Routing.lean` gives upper bounds.
-/
import C2Core.Lemma52

namespace C2Core

open Filter

universe u

/-! ### Monotonicity, the one-vertex graph and iteration -/

theorem RegGraph.energy_nonneg {N b : ℕ} (G : RegGraph N b) {X : Type*} [MetricSpace X]
    (x : Fin N → X) : 0 ≤ energy G.M x := by
  unfold energy RegGraph.M
  positivity

theorem RegGraph.mono {N b : ℕ} {G : RegGraph N b} {X : Type*} [MetricSpace X] {γ γ' : ℝ}
    (h : HasBound G.M X γ) (hγ : γ ≤ γ') : HasBound G.M X γ' := fun x =>
  (h x).trans (mul_le_mul_of_nonneg_right hγ (G.energy_nonneg x))

/-- One vertex carrying `b` loops. -/
def pointGraph (b : ℕ) : RegGraph 1 b where
  A _ _ := b
  symm _ _ := rfl
  reg _ := by simp

theorem pointGraph_bound (b : ℕ) (X : Type*) [MetricSpace X] :
    HasBound (pointGraph b).M X 0 := fun x => by
  have : varE x = 0 := by
    unfold varE
    simp
  rw [this, zero_mul]

/-- `Γ₀` is one vertex; `Γ_{k+1} = step Γ_k`. -/
noncomputable def iterGraph {b Q : ℕ} (step : ∀ n, RegGraph n b → RegGraph (n * Q) b) :
    ∀ k, RegGraph (Q ^ k) b
  | 0 => pointGraph b
  | k + 1 => step _ (iterGraph step k)

theorem iterGraph_bound (𝒳 : SpaceClass.{u}) {b Q : ℕ}
    (step : ∀ n, RegGraph n b → RegGraph (n * Q) b) {Γ : ℝ} (hΓ : 0 ≤ Γ)
    (hstep : ∀ n (G : RegGraph n b), BoundOn G.M 𝒳 Γ → BoundOn (step n G).M 𝒳 Γ) :
    ∀ k, BoundOn (iterGraph step k).M 𝒳 Γ
  | 0 => fun X _ _ => RegGraph.mono (pointGraph_bound b X) hΓ
  | k + 1 => hstep _ _ (iterGraph_bound 𝒳 step hΓ hstep k)

/-! ### Expander sequences with explicit constants -/

/-- An expander sequence for `𝒳` of degree `b` and bound `γ`. -/
def ExpanderSeqWith (𝒳 : SpaceClass.{u}) (b : ℕ) (γ : ℝ) : Prop :=
  ∃ (N : ℕ → ℕ) (Γ : ∀ k, RegGraph (N k) b), Tendsto N atTop atTop ∧ ∀ k, BoundOn (Γ k).M 𝒳 γ

theorem ExpanderSeqWith.isExpanderSeq {𝒳 : SpaceClass.{u}} {b : ℕ} {γ : ℝ} (hb : 0 < b)
    (h : ExpanderSeqWith 𝒳 b γ) : IsExpanderSeq 𝒳 :=
  let ⟨N, Γ, hN, hΓ⟩ := h
  ⟨b, N, Γ, γ, hb, hN, hΓ⟩

theorem isExpanderSeq_iff (𝒳 : SpaceClass.{u}) :
    IsExpanderSeq 𝒳 ↔ ∃ (b : ℕ) (γ : ℝ), 0 < b ∧ ExpanderSeqWith 𝒳 b γ :=
  ⟨fun ⟨b, N, Γ, γ, hb, hN, hΓ⟩ => ⟨b, γ, hb, N, Γ, hN, hΓ⟩,
    fun ⟨_, _, hb, h⟩ => h.isExpanderSeq hb⟩

/-- Larger bounds are bounds. -/
theorem ExpanderSeqWith.mono {𝒳 : SpaceClass.{u}} {b : ℕ} {γ γ' : ℝ}
    (h : ExpanderSeqWith 𝒳 b γ) (hγ : γ ≤ γ') : ExpanderSeqWith 𝒳 b γ' :=
  let ⟨N, Γ, hN, hΓ⟩ := h
  ⟨N, Γ, hN, fun k X _ hX => RegGraph.mono (hΓ k X hX) hγ⟩

/-! ### Amplifiers -/

/-- **An amplifier**: a size-multiplying operation on `b`-regular graphs keeping the bound
`Γ` on `𝒳`. The interface for any graph product. -/
structure Amplifier (𝒳 : SpaceClass.{u}) (b Q : ℕ) (Γ : ℝ) where
  step : ∀ n, RegGraph n b → RegGraph (n * Q) b
  keeps : ∀ n (G : RegGraph n b), BoundOn G.M 𝒳 Γ → BoundOn (step n G).M 𝒳 Γ

/-- Iterating an amplifier from one vertex: sizes `Qᵏ`, degree `b`, bound `Γ`. -/
theorem Amplifier.expanderSeqWith {𝒳 : SpaceClass.{u}} {b Q : ℕ} {Γ : ℝ}
    (A : Amplifier 𝒳 b Q Γ) (hQ : 1 < Q) (hΓ : 0 ≤ Γ) : ExpanderSeqWith 𝒳 b Γ :=
  ⟨fun k => Q ^ k, iterGraph A.step, Nat.tendsto_pow_atTop_atTop_of_one_lt hQ,
    iterGraph_bound 𝒳 A.step hΓ A.keeps⟩

/-- Lemma 5.2's bound is a contraction once `t ≥ 5184β`: it maps `5292β` into itself. -/
theorem lemma52_fixed {β t : ℝ} (hβ : 0 ≤ β) (ht : 5184 * β ≤ t) (ht0 : 0 < t) :
    54 * β * (1 + 48 * (1 + 5292 * β / t)) ≤ 5292 * β := by
  have hu : 48 * (5292 * β / t) ≤ 49 := by
    rw [← mul_div_assoc, div_le_iff₀ ht0]
    nlinarith
  nlinarith

/-- **Lemma 5.2 as an amplifier.** A cloud `H` (`h`-regular on `Q` vertices, bound `β ≥ 1`
on a class of complete CAT(0) spaces) with `5184 β ≤ 2τ` and `2τ (4h)^{2τ} ∣ Q` keeps
`5292 β` at degree `2h`. -/
noncomputable def replAmplifier (𝒳 : SpaceClass.{u})
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    {h Q τ : ℕ} (hh : 0 < h) (hτ : 0 < τ) (hQ : 0 < Q)
    (hdiv : 2 * τ * (2 * (2 * h)) ^ (2 * τ) ∣ Q) (H : RegGraph Q h) {β : ℝ} (hβ : 1 ≤ β)
    (hH : BoundOn H.M 𝒳 β) (ht : 5184 * β ≤ 2 * τ) : Amplifier 𝒳 (2 * h) Q (5292 * β) where
  step n G := (lemma52 hh hτ hQ hdiv G H).choose
  keeps n G hG X _ hX := by
    obtain ⟨hc, hcomp⟩ := h𝒳 X hX
    have hτ' : (0 : ℝ) < 2 * τ := by have : (0 : ℝ) < τ := Nat.cast_pos.2 hτ; linarith
    exact RegGraph.mono ((lemma52 hh hτ hQ hdiv G H).choose_spec X hc hcomp
      (by linarith) hβ (hG X hX) (hH X hX)) (lemma52_fixed (by linarith) ht hτ')

/-- **Theorem A from a cloud, with explicit constants**: degree `2h`, bound `5292 β`. -/
theorem expanderSeqWith_of_cloud (𝒳 : SpaceClass.{u})
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    {h Q τ : ℕ} (hh : 0 < h) (hτ : 0 < τ) (hQ : 1 < Q)
    (hdiv : 2 * τ * (2 * (2 * h)) ^ (2 * τ) ∣ Q) (H : RegGraph Q h) {β : ℝ} (hβ : 1 ≤ β)
    (hH : BoundOn H.M 𝒳 β) (ht : 5184 * β ≤ 2 * τ) :
    ExpanderSeqWith 𝒳 (2 * h) (5292 * β) :=
  (replAmplifier 𝒳 h𝒳 hh hτ (by omega) hdiv H hβ hH ht).expanderSeqWith hQ (by linarith)

/-! ### Lower bounds from witnesses -/

/-- A witness `x` with positive energy bounds every bound below: `varE x / energy x ≤ γ`.
With `X = ℝ` this is what an eigenvector computation certifies, and all it certifies. -/
theorem le_of_hasBound {V : Type*} [Fintype V] {M : Matrix V V ℝ} {X : Type*}
    [MetricSpace X] {γ : ℝ} (h : HasBound M X γ) (x : V → X) (hx : 0 < energy M x) :
    varE x / energy M x ≤ γ :=
  (div_le_iff₀ hx).2 (h x)

end C2Core
