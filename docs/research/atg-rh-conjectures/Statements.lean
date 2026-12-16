/-
# ATG × RH follow-on conjectures — statement skeleton

STATUS: NOT YET TYPE-CHECKED. Written against Mathlib names as of mid-2026; expect small
elaboration fixes. Every statement is a `def … : Prop`; nothing is proved and nothing is
asserted as an axiom. Not built by CI.

Only C5 is stated fully in Mathlib terms. C1–C4 need objects Mathlib lacks (Iwasawa μ,
the ATG cost, local hull widths, an effective abc constant); they appear as named
hypotheses over opaque parameters so the logical shape is fixed before the objects exist.
-/
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.NumberTheory.ArithmeticFunction
import Mathlib.Analysis.Convex.Hull

open Complex Real ArithmeticFunction

namespace AtgRh

/-- Nontrivial zeros of ζ (Mathlib's `RiemannHypothesis` uses the same exclusions). -/
def NontrivialZero (s : ℂ) : Prop :=
  riemannZeta s = 0 ∧ (¬ ∃ n : ℕ, s = -2 * (n + 1)) ∧ s ≠ 1

/-! ## C5 — what RH does not settle -/

/-- C5a: every nontrivial zero is simple. -/
def SimpleZeros : Prop :=
  ∀ s, NontrivialZero s → deriv riemannZeta s ≠ 0

/-- C5b (LI): positive ordinates of nontrivial zeros are ℚ-linearly independent. -/
def LinearIndependence : Prop :=
  LinearIndependent ℚ (fun γ : {γ : ℝ // 0 < γ ∧ NontrivialZero ((1 / 2 : ℂ) + γ * I)} => (γ : ℝ))

/-- Mertens function `M(x) = Σ_{n ≤ x} μ(n)`. -/
def mertens (x : ℕ) : ℤ := ∑ n ∈ Finset.Icc 1 x, (μ n : ℤ)

/-- C5c (Gonek): `M(x) = O(√x · (log log log x)^{5/4})`. -/
def GonekMertens : Prop :=
  ∃ C : ℝ, ∀ x : ℕ, 16 ≤ x →
    |(mertens x : ℝ)| ≤ C * Real.sqrt x * (Real.log (Real.log (Real.log x))) ^ (5 / 4 : ℝ)

/-! ## C1 — Iwasawa μ as the GRH bottleneck (shape only) -/

/-- C1, schematically: for a number field `K` and prime `p`, vanishing of the cyclotomic
Iwasawa μ-invariant implies GRH for finite-order Hecke characters of `K`.
`MuVanishes` and `HeckeGRH` are placeholders until Mathlib has the objects. -/
def MuBottleneck (Field : Type) (MuVanishes : Field → ℕ → Prop) (HeckeGRH : Field → Prop) : Prop :=
  ∀ K p, p.Prime → MuVanishes K p → HeckeGRH K

/-! ## C2 — the ATG bound is the first intrinsic volume -/

/-- C2: `cost S q ≥ V₁(conv S) · log₂ q − o(log q)`, with `V₁` and `cost` supplied. -/
def IntrinsicVolumeBound (d : ℕ) (cost : Finset (EuclideanSpace ℝ (Fin d)) → ℕ → ℝ)
    (V₁ : Set (EuclideanSpace ℝ (Fin d)) → ℝ) : Prop :=
  ∀ S : Finset (EuclideanSpace ℝ (Fin d)), ∀ ε > 0, ∃ q₀ : ℕ, ∀ q ≥ q₀,
    (1 - ε) * V₁ (convexHull ℝ (S : Set _)) * Real.logb 2 q ≤ cost S q

/-! ## C3 — the adelic log polytope

The literal form `Σ_v W_v = h + O(1)` is false (factor 2 on `P¹`; see CONJECTURES.md).
What holds is that the support function of `Π(S) = Σ_v conv L_v(S)` is the height of
monomial images. Stated over abstract places, with `logAbs v x = log|x|_v`. -/

/-- C3 item 1: `Σ_v max_i Σ_j u_j·log|s_ij|_v = h(S^u)` for every integer direction `u`,
where `monoHeight u` is the Weil height of `[s_0^u : … : s_m^u]`. -/
def SupportIsMonomialHeight {Pt Place : Type} {m d : ℕ} (places : Finset Place)
    (logAbs : Place → Pt → ℝ) (S : Fin (m + 1) → Fin d → Pt)
    (monoHeight : (Fin d → ℤ) → ℝ) : Prop :=
  ∀ u : Fin d → ℤ,
    (∑ v ∈ places, Finset.univ.sup' Finset.univ_nonempty
        (fun i => ∑ j, (u j : ℝ) * logAbs v (S i j))) = monoHeight u

/-- C3 bridge (proved from the rules of the adelic comparison theorem, item 2): on the
weighted GHZ tensor `T_c`, the normalized adelic gap sum equals `½ log r` plus a sum of
power means of the local log images, at inverse temperatures `β v lam`. Stated over
abstract places, with `M β a = β⁻¹ log (mean exp (β a))`. -/
def LambdaHeightClosedForm {Place : Type} {r : ℕ} (places : Finset Place)
    (gapSum : ℝ → ℝ) (β : Place → ℝ → ℝ) (logImage : Place → Fin (r + 1) → ℝ) : Prop :=
  ∀ lam > 0, gapSum lam / lam = (1 / 2) * Real.log (r + 1) +
    ∑ v ∈ places, (β v lam)⁻¹ *
      Real.log ((∑ i, Real.exp (β v lam * logImage v i)) / (r + 1))

/-! ## C4 — effective abc with exp(O(1/ε)) constant -/

/-- Radical of `n`: product of its distinct prime factors. -/
def rad (n : ℕ) : ℕ := ∏ p ∈ n.primeFactors, p

/-- C4: `c < K(ε) · rad(abc)^{1+ε}` with `K(ε) ≤ exp(A/ε)` for an absolute `A`. -/
def EffectiveAbc : Prop :=
  ∃ A : ℝ, ∀ ε : ℝ, 0 < ε → ε ≤ 1 → ∀ a b c : ℕ, 0 < a → 0 < b → a + b = c → Nat.Coprime a b →
    (c : ℝ) < Real.exp (A / ε) * (rad (a * b * c) : ℝ) ^ (1 + ε)

end AtgRh
