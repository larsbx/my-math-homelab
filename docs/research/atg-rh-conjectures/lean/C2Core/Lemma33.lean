/-
# C2-NOTE Lemma 3.3: the isometric cube

With `P_σ = 𝔽₂^{cubeMask σ}`, `(P_σ, P_τ)` has class `|σ − τ|` (`cube_classR`). So if
`d(f(U), f(V))² = r` on every class `0 < r < m`, then `d(f(P_σ), f(P_τ))² = |σ − τ|`:
`σ ↦ f(P_σ)` embeds the Hamming cube `Q_ℓ`, with metric `√|σ − τ|`, isometrically
(`lemma33`). With `lemma32_full_m` this is the whole of Lemmas 3.2–3.3 for `ℓ < m ≤ 4`;
`cube_4_3_cat0` states it for C₂ in any CAT(0) space.
-/
import C2Core.Cube
import C2Core.Lemma32
import C2Core.CAT0

namespace C2Core

variable {X : Type*} [MetricSpace X] {m ℓ : ℕ}

/-- `P_σ`. -/
def cubeSub (m ℓ : ℕ) (σ : Fin ℓ → Bool) : Sub (2 * m) := coordSub (cubeMask m ℓ σ)

theorem cube_classR (h : CubeOK m ℓ) (σ τ : Fin ℓ → Bool) :
    ClassR m (hamming σ τ) (cubeSub m ℓ σ, cubeSub m ℓ τ) :=
  classR_coord (h σ τ).1 (h τ σ).1 (h σ τ).2.1

/-- Class 0 means equal. -/
theorem cubeSub_eq (h : CubeOK m ℓ) {σ τ : Fin ℓ → Bool} (h0 : hamming σ τ = 0) :
    cubeSub m ℓ σ = cubeSub m ℓ τ := by
  obtain ⟨c1, cu, -⟩ := h σ τ
  have c2 := (h τ σ).1
  rw [h0, add_zero] at cu
  have e1 : cubeMask m ℓ σ ∪ cubeMask m ℓ τ = cubeMask m ℓ σ :=
    (Finset.eq_of_subset_of_card_le Finset.subset_union_left (by omega)).symm
  have e2 : cubeMask m ℓ τ = cubeMask m ℓ σ :=
    Finset.eq_of_subset_of_card_le (e1 ▸ Finset.subset_union_right) (by omega)
  rw [cubeSub, cubeSub, e2]

/-- **Lemma 3.3.** -/
theorem lemma33 (h : CubeOK m ℓ) (f : Sub (2 * m) → X)
    (hf : ∀ r, 0 < r → r < m → ∀ x, ClassR m r x → sqd f x = r) (σ τ : Fin ℓ → Bool) :
    dist (f (cubeSub m ℓ σ)) (f (cubeSub m ℓ τ)) ^ 2 = hamming σ τ := by
  rcases Nat.eq_zero_or_pos (hamming σ τ) with h0 | hpos
  · rw [cubeSub_eq h h0, h0, dist_self]; simp
  · exact hf _ hpos (h σ τ).2.2 _ (cube_classR h σ τ)

/-- Lemmas 3.2–3.3 for `m = 4`, `ℓ = 3` (C₂): `B₁ = 1` and `B₄ = 4` give an isometric `Q₃`. -/
theorem cube_4_3 (S : MidpointSpace X) (f : Sub (2 * 4) → X)
    (hB1 : ∀ x, ClassR 4 1 x → B f x = 1) (hBm : ∀ x, ClassR 4 4 x → B f x = 4)
    (σ τ : Fin 3 → Bool) :
    dist (f (cubeSub 4 3 σ)) (f (cubeSub 4 3 τ)) ^ 2 = hamming σ τ :=
  lemma33 cube_classes.2.2.2.2.2 f (lemma32_full_4 S f hB1 hBm) σ τ

/-- `cube_4_3` in a CAT(0) space (`CAT0.midpointSpace`). -/
theorem cube_4_3_cat0 (hX : CAT0 X) (f : Sub (2 * 4) → X)
    (hB1 : ∀ x, ClassR 4 1 x → B f x = 1) (hBm : ∀ x, ClassR 4 4 x → B f x = 4)
    (σ τ : Fin 3 → Bool) :
    dist (f (cubeSub 4 3 σ)) (f (cubeSub 4 3 τ)) ^ 2 = hamming σ τ :=
  cube_4_3 hX.midpointSpace f hB1 hBm σ τ

end C2Core
