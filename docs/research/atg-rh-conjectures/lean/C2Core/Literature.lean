/-
# C₂ in the literature's own terms

Three bridges from the definitions in `Statement.lean` to the sources:

* **[Esk22, (eq:nsg)]**: `γ(A, d²)` is the least `γ` with
  `∑ πᵢπⱼ d(xᵢ, xⱼ)² ≤ γ ∑ πᵢ aᵢⱼ d(xᵢ, xⱼ)²`, and for a `d`-regular graph `A_G = 1_E / d`
  with uniform `π`. `hasBound_iff_esk`: `HasBound M X γ` is exactly this inequality.
* **[MN15, (eq:def gamma)]** normalises by the number of edges:
  `|V|⁻² ∑ d² ≤ γ |E|⁻¹ ∑_{{u,v}∈E} d²`. `hasBound_iff_mn`: the two `γ` differ by the factor
  `|E| / (N b / 2) ∈ [1, 2]` (`one_le_mnFactor`, `mnFactor_le_two`), which is `1` for graphs
  without loops; loops (one arc each, as in `RegGraph`) are counted once in `|E|`. So bounded
  `γ` and expander sequences are the same notion under both normalisations.
* **[Esk22, Question 5]** asks for one sequence of `O(1)`-regular graphs with
  `sup_n γ(A_{G_n}, d²) < ∞` for *every* CAT(0) space, the bound allowed to depend on the
  space. `jungC2_esk` gives this, with one bound for all spaces, for every CAT(0) space in
  the sense of [Esk22, §5.3] (`EskCAT0`, equivalent to `CAT0` by `eskCAT0_iff`) that
  satisfies the 2-dimensional Jung bound.
-/
import C2Core.CN
import C2Core.Lemma34

namespace C2Core

open Filter

/-! ### [Esk22]: the same inequality -/

/-- `HasBound` is [Esk22, (eq:nsg)] with `p = 2` and uniform `π`. -/
theorem hasBound_iff_esk {V : Type*} [Fintype V] [Nonempty V] (M : Matrix V V ℝ)
    (X : Type*) [MetricSpace X] (γ : ℝ) :
    HasBound M X γ ↔ ∀ x : V → X,
      ∑ i, ∑ j, (1 / Fintype.card V : ℝ) * (1 / Fintype.card V) * dist (x i) (x j) ^ 2 ≤
        γ * ∑ i, ∑ j, (1 / Fintype.card V : ℝ) * M i j * dist (x i) (x j) ^ 2 := by
  have hN : (Fintype.card V : ℝ) ≠ 0 := Nat.cast_ne_zero.2 Fintype.card_ne_zero
  refine forall_congr' fun x => ?_
  have e1 : ∑ i, ∑ j, (1 / Fintype.card V : ℝ) * (1 / Fintype.card V) * dist (x i) (x j) ^ 2 =
      varE x := by
    rw [varE]; simp only [mul_assoc, ← Finset.mul_sum]; field_simp
  have e2 : ∑ i, ∑ j, (1 / Fintype.card V : ℝ) * M i j * dist (x i) (x j) ^ 2 =
      energy M x := by
    rw [energy]; simp only [mul_assoc, ← Finset.mul_sum]; field_simp
  rw [e1, e2]

/-! ### [MN15]: normalising by the number of edges -/

variable {N b : ℕ}

/-- `|E_G|`: a non-loop edge `{i, j}` of multiplicity `A i j`, a loop of multiplicity
`A i i`, each counted once. -/
noncomputable def RegGraph.edgeNum (G : RegGraph N b) : ℝ :=
  ((∑ i, ∑ j, (G.A i j : ℝ)) + ∑ i, (G.A i i : ℝ)) / 2

/-- `∑_{{u,v} ∈ E} d(x_u, x_v)²`: each non-loop edge appears twice among ordered pairs;
loops contribute `0`. -/
noncomputable def RegGraph.edgeSum {X : Type*} [MetricSpace X] (G : RegGraph N b)
    (x : Fin N → X) : ℝ :=
  (∑ i, ∑ j, (G.A i j : ℝ) * dist (x i) (x j) ^ 2) / 2

/-- [MN15, (eq:def gamma)] with constant `γ'`. **Review:** a transcription; `edgeNum`
counts each loop once, a convention [MN15] leaves implicit. -/
def MNBound (G : RegGraph N b) (X : Type*) [MetricSpace X] (γ' : ℝ) : Prop :=
  ∀ x : Fin N → X, varE x ≤ γ' / G.edgeNum * G.edgeSum x

/-- The ratio of the two normalisations, `|E| / (N b / 2)`. -/
noncomputable def RegGraph.mnFactor (G : RegGraph N b) : ℝ := G.edgeNum / (N * b / 2)

theorem RegGraph.sum_A (G : RegGraph N b) : ∑ i, ∑ j, (G.A i j : ℝ) = N * b := by
  have : ∑ i, ∑ j, G.A i j = N * b := by simp [G.reg]
  exact_mod_cast this

theorem RegGraph.trace_le (G : RegGraph N b) : ∑ i, (G.A i i : ℝ) ≤ N * b := by
  rw [← G.sum_A]
  exact Finset.sum_le_sum fun i _ => Finset.single_le_sum (f := fun j => (G.A i j : ℝ))
    (fun _ _ => Nat.cast_nonneg _) (Finset.mem_univ i)

theorem RegGraph.one_le_mnFactor (G : RegGraph N b) (hN : 0 < N) (hb : 0 < b) :
    1 ≤ G.mnFactor := by
  have : (0 : ℝ) < N * b := by positivity
  rw [RegGraph.mnFactor, le_div_iff₀ (by positivity), RegGraph.edgeNum, G.sum_A]
  have : 0 ≤ ∑ i, (G.A i i : ℝ) := Finset.sum_nonneg fun _ _ => Nat.cast_nonneg _
  linarith

theorem RegGraph.mnFactor_le_two (G : RegGraph N b) (hN : 0 < N) (hb : 0 < b) :
    G.mnFactor ≤ 2 := by
  rw [RegGraph.mnFactor, div_le_iff₀ (by positivity), RegGraph.edgeNum, G.sum_A]
  linarith [G.trace_le]

/-- **The two normalisations differ by `mnFactor`**: `γ` for `G.M` (ours, [Esk22]) is
`γ · mnFactor` for [MN15]. -/
theorem hasBound_iff_mn (G : RegGraph N b) (hN : 0 < N) (hb : 0 < b) (X : Type*)
    [MetricSpace X] (γ : ℝ) : HasBound G.M X γ ↔ MNBound G X (γ * G.mnFactor) := by
  have hE : 0 < G.edgeNum := by
    have := G.one_le_mnFactor hN hb
    rw [RegGraph.mnFactor, le_div_iff₀ (by positivity)] at this
    have : (0 : ℝ) < N * b := by positivity
    linarith
  refine forall_congr' fun x => ?_
  have : γ * G.mnFactor / G.edgeNum * G.edgeSum x = γ * energy G.M x := by
    simp only [RegGraph.mnFactor, RegGraph.edgeSum, energy, RegGraph.M, Fintype.card_fin]
    have hNb : (N : ℝ) * b ≠ 0 := by positivity
    rw [show ∑ i, ∑ j, (G.A i j : ℝ) / b * dist (x i) (x j) ^ 2 =
      (∑ i, ∑ j, (G.A i j : ℝ) * dist (x i) (x j) ^ 2) / b by
        rw [Finset.sum_div]; congr 1; ext; rw [Finset.sum_div]; congr 1; ext; ring]
    field_simp
  rw [this]

/-! ### [Esk22, Question 5] -/

/-- **C₂ answers [Esk22, Q5] on the Jung class**, in [Esk22]'s own definitions: one
sequence of `b`-regular graphs, `N k → ∞`, and one `γ` with
`γ(A_{Γ_k}, d_X²) ≤ γ` for every CAT(0) space `X` in the sense of [Esk22, §5.3] that has the
2-dimensional Jung bound. -/
theorem jungC2_esk : ∃ (b : ℕ) (N : ℕ → ℕ) (Γ : ∀ k, RegGraph (N k) b) (γ : ℝ),
    0 < b ∧ Tendsto N atTop atTop ∧ ∀ (X : Type u) [MetricSpace X], EskCAT0 X →
      JungBound 2 X → ∀ k (x : Fin (N k) → X),
        ∑ i, ∑ j, (1 / N k : ℝ) * (1 / N k) * dist (x i) (x j) ^ 2 ≤
          γ * ∑ i, ∑ j, (1 / N k : ℝ) * (Γ k).M i j * dist (x i) (x j) ^ 2 := by
  obtain ⟨b, N, Γ, γ, hb, hN, h⟩ := jungC2.{u}
  refine ⟨b, N, Γ, γ, hb, hN, fun X _ hE hJ k x => ?_⟩
  obtain ⟨hX, hC⟩ := eskCAT0_iff.1 hE
  rcases Nat.eq_zero_or_pos (N k) with h0 | h0
  · simp [h0] at x ⊢
  haveI : Nonempty (Fin (N k)) := ⟨⟨0, h0⟩⟩
  have := (hasBound_iff_esk (Γ k).M X γ).1 (h k X ⟨hX, hC, hJ⟩) x
  simpa [Fintype.card_fin] using this

end C2Core
