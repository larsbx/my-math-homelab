/-
# The fixed-degree obstruction through the actual rounded preparation

The output of each raw path product has degree four.  Its lazy Cesàro
matrix of length `2τ` has natural denominator `2τ * 8^(2τ)`.  The existing
`additivePrep` room hypothesis therefore supplies exactly the denominator
condition used by `RoundingUpper`, and transfers a bound back to the raw
graph.  The cloud size can be chosen beyond this room threshold before
the base path grows.
-/
import C2Core.FixedDegreeObstruction
import C2Core.RoundingUpper

namespace C2Core.FixedDegree

open PathPortWitness

variable {n Q τ : ℕ}

/-- Apply the existing calculus and rounding operation to the degree-four
replacement graph.  The output degree is the cloud size `Q`. -/
noncomputable def roundedReplacement (n : ℕ) (hQ : 2 ≤ Q) (hτ : 0 < τ)
    (hroom : 2 * (2 * τ * 8 ^ (2 * τ)) ≤ Q) : RegGraph (n * Q) Q :=
  additivePrep (replacementGraph n hQ) (by decide) hτ hroom

/-- The same actual preparation of the degree-four integer zig-zag graph. -/
noncomputable def roundedZigzag (n : ℕ) (hQ : 2 ≤ Q) (hτ : 0 < τ)
    (hroom : 2 * (2 * τ * 8 ^ (2 * τ)) ≤ Q) : RegGraph (n * Q) Q :=
  additivePrep (zigzagRegGraph n hQ) (by decide) hτ hroom

private theorem witness_reindex_pos (hn : 2 ≤ n) (hQ : 2 ≤ Q) :
    0 < varE (witness (n := n) (Q := Q) ∘ finProdFinEquiv.symm) := by
  rw [varE_comp_equiv]
  exact varE_witness_pos hn hQ

/-- Rounding under the actual room condition cannot remove the replacement
lower bound; fixed-length calculus costs only the factor `2τ²`. -/
theorem rounded_replacement_lower (hn : 2 ≤ n) (hQ : 2 ≤ Q) (hτ : 0 < τ)
    (hroom : 2 * (2 * τ * 8 ^ (2 * τ)) ≤ Q) {γ : ℝ}
    (hγ : HasBound (roundedReplacement n hQ hτ hroom).M ℝ γ) :
    (Q : ℝ) * (((Q : ℝ) - 1) * (n : ℝ) ^ 2 + 2) /
      (6 * (τ : ℝ) ^ 2) ≤ γ := by
  have hγ0 := (hγ.pos_of_varE_pos
    ((roundedReplacement n hQ hτ hroom).symmStoch (by omega))
    (witness_reindex_pos hn hQ)).le
  have hb := HasBound.of_additivePrep (replacementGraph n hQ)
    (by decide) hτ hroom hγ0 hγ
  have hlow := replacementGraph_lower hn hQ hb
  have hτR : (0 : ℝ) < τ := Nat.cast_pos.2 hτ
  have hf : 0 < (2 * (τ : ℝ)) ^ 2 / 2 := by positivity
  have h := (div_le_iff₀ hf).2 hlow
  convert h using 1 <;> field_simp [hτR.ne'] <;> ring

/-- The conservative zig-zag lower ratio also survives actual rounding. -/
theorem rounded_zigzag_lower (hn : 2 ≤ n) (hQ : 2 ≤ Q) (hτ : 0 < τ)
    (hroom : 2 * (2 * τ * 8 ^ (2 * τ)) ≤ Q) {γ : ℝ}
    (hγ : HasBound (roundedZigzag n hQ hτ hroom).M ℝ γ) :
    (Q : ℝ) * (((Q : ℝ) - 1) * (n : ℝ) ^ 2 + 2) /
      (48 * (τ : ℝ) ^ 2) ≤ γ := by
  have hγ0 := (hγ.pos_of_varE_pos
    ((roundedZigzag n hQ hτ hroom).symmStoch (by omega))
    (witness_reindex_pos hn hQ)).le
  have hb := HasBound.of_additivePrep (zigzagRegGraph n hQ)
    (by decide) hτ hroom hγ0 hγ
  have hlow := zigzagRegGraph_lower hn hQ hb
  have hτR : (0 : ℝ) < τ := Nat.cast_pos.2 hτ
  have hf : 0 < (2 * (τ : ℝ)) ^ 2 / 2 := by positivity
  have h := (div_le_iff₀ hf).2 hlow
  convert h using 1 <;> field_simp [hτR.ne'] <;> ring

/-- Even among clouds satisfying the actual room condition, no coefficient
independent of the cloud bound works after fixed-length rounded preparation. -/
theorem no_uniform_rounded_replacement (τ : ℕ) (hτ : 0 < τ)
    (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ (Q : ℕ) (hQ : 2 ≤ Q) (hroom : 2 * (2 * τ * 8 ^ (2 * τ)) ≤ Q)
      (n : ℕ) (_hn : 2 ≤ n),
      HasBound (roundedReplacement n hQ hτ hroom).M ℝ
        (C * ((Q : ℝ) * (n : ℝ) ^ 2) + c ((Q : ℝ) ^ 2))) := by
  intro hall
  obtain ⟨Q, hQ, hroom, n, hn, hlt⟩ :=
    choose_parameters_above C c (2 * (2 * τ * 8 ^ (2 * τ)))
      (r := 6 * (τ : ℝ) ^ 2) (by positivity)
  exact (not_lt_of_ge (rounded_replacement_lower hn hQ hτ hroom
    (hall Q hQ hroom n hn))) hlt

/-- The same unrestricted affine estimate fails for rounded zig-zag,
with the walk length fixed before the cloud and base are chosen. -/
theorem no_uniform_rounded_zigzag (τ : ℕ) (hτ : 0 < τ)
    (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ (Q : ℕ) (hQ : 2 ≤ Q) (hroom : 2 * (2 * τ * 8 ^ (2 * τ)) ≤ Q)
      (n : ℕ) (_hn : 2 ≤ n),
      HasBound (roundedZigzag n hQ hτ hroom).M ℝ
        (C * ((Q : ℝ) * (n : ℝ) ^ 2) + c ((Q : ℝ) ^ 2))) := by
  intro hall
  obtain ⟨Q, hQ, hroom, n, hn, hlt⟩ :=
    choose_parameters_above C c (2 * (2 * τ * 8 ^ (2 * τ)))
      (r := 48 * (τ : ℝ) ^ 2) (by positivity)
  exact (not_lt_of_ge (rounded_zigzag_lower hn hQ hτ hroom
    (hall Q hQ hroom n hn))) hlt

/-- Exact input certificates for the rounded example below. -/
theorem concrete_rounded_input_bounds (X : Type*) [MetricSpace X] :
    HasBound (ReflectingPath.graph 2 256 (by decide) (by decide)).M X 1024 ∧
      HasBound (cloud 256 (by decide)).M X 65536 := by
  convert input_bounds (n := 2) (Q := 256) (by decide) (by decide) X using 1 <;> norm_num

/-- Here `τ = 1`, `Q = 256 = 2 * (2 * 8²)` meets room exactly. -/
theorem concrete_rounded_replacement_counterexample :
    ¬ HasBound (roundedReplacement 2 (Q := 256) (τ := 1)
      (by decide) (by decide) (by decide)).M ℝ 1124 := by
  intro h
  have hlow := rounded_replacement_lower (by decide) (by decide)
    (by decide) (by decide) h
  norm_num at hlow

/-- The conservative bound already refutes `κ + 100 = 1124` after rounding. -/
theorem concrete_rounded_zigzag_counterexample :
    ¬ HasBound (roundedZigzag 2 (Q := 256) (τ := 1)
      (by decide) (by decide) (by decide)).M ℝ 1124 := by
  intro h
  have hlow := rounded_zigzag_lower (by decide) (by decide)
    (by decide) (by decide) h
  norm_num at hlow

end C2Core.FixedDegree
