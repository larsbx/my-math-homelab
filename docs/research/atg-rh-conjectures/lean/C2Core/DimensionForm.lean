/-
# Corollary B in dimension form, from one explicit hypothesis (KLEINER-PLAN, K1)

`jungCn` proves Corollary B for the class `JungCAT0 n` (the `n`-dimensional Jung bound).
Stating it with *dimension* needs one cited implication, dim ≤ n ⇒ Jung bound
(Lang–Schroeder 1997; one half of [CL10, Thm 1.3]). This file turns that citation into a
single Lean hypothesis, so the rest is proved and only the implication remains to review:

* `IsExpanderSeq.mono`: an expander sequence for a class is one for every smaller class.
* **`corollaryB_of_jung`**: for *any* notion of dimension `D`, if `D` implies the `n`-dimensional
  Jung bound on complete CAT(0) spaces, one expander sequence works for every complete
  CAT(0) space with `D`.

`D` is left abstract on purpose: fixing Kleiner's geometric dimension needs milestone K0 (its
definition checked at source), and the implication itself is K2–K4.
-/
import C2Core.JungGeneral

namespace C2Core

universe u

/-- An expander sequence for `𝒳` is one for every subclass. -/
theorem IsExpanderSeq.mono {𝒳 𝒴 : SpaceClass.{u}} (h : IsExpanderSeq 𝒳)
    (hsub : ∀ (X : Type u) [MetricSpace X], 𝒴 X → 𝒳 X) : IsExpanderSeq 𝒴 :=
  let ⟨b, N, Γ, γ, hb, hN, hΓ⟩ := h
  ⟨b, N, Γ, γ, hb, hN, fun k X _ hX => hΓ k X (hsub X hX)⟩

/-- **Corollary B, dimension form, from the Lang–Schroeder implication.** If a dimension
predicate `D` implies the `n`-dimensional Jung bound on complete CAT(0) spaces, then one
expander sequence has a uniform bound on every complete CAT(0) space satisfying `D`. -/
theorem corollaryB_of_jung (n : ℕ) (D : SpaceClass.{u})
    (hLS : ∀ (X : Type u) [MetricSpace X], CAT0 X → CompleteSpace X → D X → JungBound n X) :
    IsExpanderSeq (fun X _ => CAT0 X ∧ CompleteSpace X ∧ D X) :=
  (jungCn.{u} n).mono fun X _ ⟨hc, hcomp, hD⟩ => ⟨hc, hcomp, hLS X hc hcomp hD⟩

end C2Core
