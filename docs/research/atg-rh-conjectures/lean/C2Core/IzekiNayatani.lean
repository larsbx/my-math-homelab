/-
# Uniform Izeki–Nayatani classes: linear gaps are nonlinear gaps (SMALL-CLOUD-CONTINUATION §8.4)

The Izeki–Nayatani invariant `δ(X) ∈ [0, 1]` measures how far finitely supported measures on a
CAT(0) space are from having `1`-Lipschitz "tangent" models in Hilbert space balanced at the
barycentre [Toyoda, arXiv:1102.0729, Def. 3.1]. This file proves, in the pairwise
normalisation of `varE` and `energy`, with loops and multiple edges allowed:

* `hasBound_euclidean`: a bound on `ℝ` is a bound on every `EuclideanSpace`, same constant.
* **`HasBound.of_IN`**: if `δ(X) ≤ δ₀ < 1`, a bound `γ` on `ℝ` is a bound `2γ/(1 − δ₀)` on `X`.
  This is [Toyoda, (1.3) and (1.10)]; the factor `2` comes from the pairwise variance.
* **`isExpanderSeq_IN`**: hence one expander sequence serves all spaces with `δ(X) ≤ δ₀`, and
  `isExpanderSeq_IN_of_real`: every classical expander sequence does.
* `inBound_euclidean`: Euclidean spaces have `δ = 0`, a check on the definition.

The class is a restriction of the target. Nothing here bounds `δ` on the Jung class.
-/
import C2Core.Lemma34
import C2Core.FixedCalculusObstruction

namespace C2Core

open Finset

universe u

/-! ### The invariant -/

/-- `δ(X) ≤ δ₀`. For positive weights `w` on points `yᵢ` with barycentre `b`, `δ(w, y)` is the
infimum of `‖∑ wᵢ φᵢ‖² / ∑ wᵢ ‖φᵢ‖²` over `φᵢ` in Hilbert space with `‖φᵢ‖ = d(b, yᵢ)` and
`‖φᵢ − φⱼ‖ ≤ d(yᵢ, yⱼ)`; `δ(X)` is the supremum over `(w, y)`. The infimum is spelled out as
"`≤ δ` for every `δ > δ₀`". **Review:** [Toyoda, Def. 3.1] uses measures, i.e. distinct `yᵢ`
(repeated points get equal `φᵢ` here, by the Lipschitz condition), at least two of them (for
one point `φ = 0` works), and any Hilbert space (finitely many `φᵢ` span a Euclidean one). -/
def INBound (δ₀ : ℝ) (X : Type*) [MetricSpace X] : Prop :=
  ∀ (n : ℕ) (w : Fin n → ℝ) (y : Fin n → X), IsProb w → (∀ i, 0 < w i) →
    ∃ b, (∀ z, Fw w y b ≤ Fw w y z) ∧ ∀ δ > δ₀,
      ∃ (m : ℕ) (φ : Fin n → EuclideanSpace ℝ (Fin m)),
        (∀ i, ‖φ i‖ = dist b (y i)) ∧ (∀ i j, ‖φ i - φ j‖ ≤ dist (y i) (y j)) ∧
        ‖∑ i, w i • φ i‖ ^ 2 ≤ δ * ∑ i, w i * ‖φ i‖ ^ 2

/-! ### From the line to Euclidean space -/

section

variable {V : Type*} [Fintype V] {ι : Type*} [Fintype ι]

theorem euclidean_dist_sq (p q : EuclideanSpace ℝ ι) :
    dist p q ^ 2 = ∑ k, dist (p k) (q k) ^ 2 := by
  rw [EuclideanSpace.dist_eq, Real.sq_sqrt (sum_nonneg fun _ _ => sq_nonneg _)]

theorem varE_euclidean (x : V → EuclideanSpace ℝ ι) :
    varE x = ∑ k, varE fun v => x v k := by
  simp only [varE, euclidean_dist_sq, ← sum_div]
  congr 1
  exact (sum_congr rfl fun i _ => sum_comm).trans sum_comm

theorem energy_euclidean (M : Matrix V V ℝ) (x : V → EuclideanSpace ℝ ι) :
    energy M x = ∑ k, energy M fun v => x v k := by
  simp only [energy, euclidean_dist_sq, ← sum_div, mul_sum]
  congr 1
  exact (sum_congr rfl fun i _ => sum_comm).trans sum_comm

/-- A bound on the line is a bound on every Euclidean space: sum over coordinates. -/
theorem hasBound_euclidean {M : Matrix V V ℝ} {γ : ℝ} (h : HasBound M ℝ γ) :
    HasBound M (EuclideanSpace ℝ ι) γ := fun x => by
  rw [varE_euclidean, energy_euclidean, mul_sum]
  exact sum_le_sum fun k _ => h _

end

/-! ### The comparison -/

/-- `∑_{i,j} ‖φᵢ − φⱼ‖² = 2N ∑ ‖φᵢ‖² − 2 ‖∑ φᵢ‖²`. -/
theorem sum_norm_sub_sq {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] {N : ℕ}
    (φ : Fin N → E) :
    ∑ i, ∑ j, ‖φ i - φ j‖ ^ 2 = 2 * N * ∑ i, ‖φ i‖ ^ 2 - 2 * ‖∑ i, φ i‖ ^ 2 := by
  have e : ∀ i j, ‖φ i - φ j‖ ^ 2 =
      ‖φ i‖ ^ 2 - 2 * _root_.inner ℝ (φ i) (φ j) + ‖φ j‖ ^ 2 := fun i j => norm_sub_sq_real _ _
  have h : ‖∑ i, φ i‖ ^ 2 = ∑ i, ∑ j, _root_.inner ℝ (φ i) (φ j) := by
    rw [← real_inner_self_eq_norm_sq, sum_inner]
    exact sum_congr rfl fun i _ => inner_sum _ _ _
  simp only [e, sum_add_distrib, sum_sub_distrib, ← mul_sum, sum_const, card_univ,
    Fintype.card_fin, nsmul_eq_mul, h]
  ring

/-- One tangent model with ratio `δ` gives `(1 − δ) 𝒱(x) ≤ 2γ ℰ_M(x)`. -/
theorem varE_le_of_model {X : Type*} [MetricSpace X] {N m : ℕ} (hN : 0 < N)
    {M : Matrix (Fin N) (Fin N) ℝ} (hM : ∀ i j, 0 ≤ M i j) {γ : ℝ} (hγ : 0 ≤ γ)
    (h : HasBound M ℝ γ) (x : Fin N → X) (b : X) (φ : Fin N → EuclideanSpace ℝ (Fin m))
    (hφ : ∀ i, ‖φ i‖ = dist b (x i)) (hL : ∀ i j, ‖φ i - φ j‖ ≤ dist (x i) (x j)) {δ : ℝ}
    (hδ : δ ≤ 1) (hs : ‖∑ i, φ i‖ ^ 2 ≤ δ * (N * ∑ i, ‖φ i‖ ^ 2)) :
    (1 - δ) * varE x ≤ 2 * γ * energy M x := by
  have hN' : (0 : ℝ) < N := Nat.cast_pos.2 hN
  have hvar := sum_norm_sub_sq φ
  obtain ⟨F, hF⟩ : ∃ F, ∑ i, ‖φ i‖ ^ 2 = F := ⟨_, rfl⟩
  rw [hF] at hs hvar
  -- `𝒱(x) ≤ 4F/N`
  have h1 : varE x ≤ 4 * F / N := by
    have hsum : ∑ i, ∑ j, dist (x i) (x j) ^ 2 ≤ 4 * N * F := by
      calc ∑ i, ∑ j, dist (x i) (x j) ^ 2
          ≤ ∑ i, ∑ j, (2 * ‖φ i‖ ^ 2 + 2 * ‖φ j‖ ^ 2) :=
            sum_le_sum fun i _ => sum_le_sum fun j _ => by
              have ht := dist_triangle_left (x i) (x j) b
              rw [← hφ, ← hφ] at ht
              nlinarith [pow_le_pow_left₀ dist_nonneg ht 2, sq_nonneg (‖φ i‖ - ‖φ j‖)]
        _ = 4 * N * F := by
            simp only [sum_add_distrib, ← mul_sum, sum_const, card_univ, Fintype.card_fin,
              nsmul_eq_mul, hF]
            ring
    rw [varE, Fintype.card_fin, div_le_div_iff₀ (by positivity) hN']
    nlinarith [mul_le_mul_of_nonneg_right hsum hN'.le]
  -- `2(1 − δ)F/N ≤ 𝒱(φ)`
  have h2 : (1 - δ) * (4 * F / N) ≤ 2 * varE φ := by
    have e : varE φ = (2 * N * F - 2 * ‖∑ i, φ i‖ ^ 2) / (N : ℝ) ^ 2 := by
      simp only [varE, Fintype.card_fin, dist_eq_norm, hvar]
    rw [e, mul_div_assoc', mul_div_assoc', div_le_div_iff₀ hN' (by positivity)]
    nlinarith [mul_le_mul_of_nonneg_right hs hN'.le]
  -- `ℰ(φ) ≤ ℰ(x)`
  have h3 : energy M φ ≤ energy M x := by
    refine div_le_div_of_nonneg_right (sum_le_sum fun i _ => sum_le_sum fun j _ =>
      mul_le_mul_of_nonneg_left (pow_le_pow_left₀ dist_nonneg ?_ 2) (hM i j)) (Nat.cast_nonneg _)
    rw [dist_eq_norm]; exact hL i j
  calc (1 - δ) * varE x ≤ (1 - δ) * (4 * F / N) :=
        mul_le_mul_of_nonneg_left h1 (by linarith)
    _ ≤ 2 * varE φ := h2
    _ ≤ 2 * (γ * energy M φ) := by linarith [hasBound_euclidean h φ]
    _ ≤ 2 * γ * energy M x := by nlinarith [mul_le_mul_of_nonneg_left h3 hγ]

/-- **Uniform Izeki–Nayatani comparison** [Toyoda, (1.3), (1.10)]. If `δ(X) ≤ δ₀ < 1`, a bound
`γ` on the line is a bound `2γ/(1 − δ₀)` on `X`. -/
theorem HasBound.of_IN {X : Type*} [MetricSpace X] {N : ℕ} {M : Matrix (Fin N) (Fin N) ℝ}
    (hM : ∀ i j, 0 ≤ M i j) {γ δ₀ : ℝ} (hγ : 0 ≤ γ) (h : HasBound M ℝ γ) (hδ₀ : δ₀ < 1)
    (hX : INBound δ₀ X) : HasBound M X (2 * γ / (1 - δ₀)) := by
  intro x
  rcases Nat.eq_zero_or_pos N with rfl | hN
  · simp [varE, energy]
  have hN' : (0 : ℝ) < N := Nat.cast_pos.2 hN
  have hN0 := hN'.ne'
  obtain ⟨b, -, hb⟩ := hX N (fun _ => 1 / N) x
    ⟨fun _ => by positivity, by
      rw [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one_div_cancel hN'.ne']⟩
    (fun _ => by positivity)
  have hmodel : ∀ δ, δ₀ < δ → δ ≤ 1 → (1 - δ) * varE x ≤ 2 * γ * energy M x := by
    intro δ hδ hδ1
    obtain ⟨m, φ, hφ, hL, hs⟩ := hb δ hδ
    refine varE_le_of_model hN hM hγ h x b φ hφ hL hδ1 ?_
    rw [← smul_sum, norm_smul, Real.norm_of_nonneg (show (0 : ℝ) ≤ 1 / N by positivity),
      ← mul_sum, mul_pow] at hs
    have := mul_le_mul_of_nonneg_left hs (sq_nonneg (N : ℝ))
    have e1 : (N : ℝ) ^ 2 * ((1 / N) ^ 2 * ‖∑ i, φ i‖ ^ 2) = ‖∑ i, φ i‖ ^ 2 := by
      field_simp
    have e2 : (N : ℝ) ^ 2 * (δ * (1 / N * ∑ i, ‖φ i‖ ^ 2)) = δ * (N * ∑ i, ‖φ i‖ ^ 2) := by
      field_simp
    rwa [e1, e2] at this
  -- let `δ → δ₀`
  have hV : 0 ≤ varE x := div_nonneg
    (sum_nonneg fun _ _ => sum_nonneg fun _ _ => sq_nonneg _) (sq_nonneg _)
  have hV1 : 0 < varE x + 1 := by linarith
  have hlim : (1 - δ₀) * varE x ≤ 2 * γ * energy M x := by
    refine le_of_forall_pos_le_add fun ε hε => ?_
    set η := min (1 - δ₀) (ε / (varE x + 1))
    have hη : 0 < η := lt_min (by linarith) (div_pos hε hV1)
    have hη' : η * varE x ≤ ε := by
      have h1 : η * (varE x + 1) ≤ ε :=
        (le_div_iff₀ hV1).1 (min_le_right _ _)
      nlinarith
    have := hmodel (δ₀ + η) (by linarith) (by linarith [min_le_left (1 - δ₀) (ε / (varE x + 1))])
    nlinarith
  rw [div_mul_eq_mul_div, le_div_iff₀ (by linarith)]
  linarith

/-! ### Expander sequences -/

/-- **Classical expanders serve every uniform Izeki–Nayatani class**: `b`-regular graphs with
one bound on `ℝ` are an expander sequence for the spaces with `δ(X) ≤ δ₀`. -/
theorem isExpanderSeq_IN_of_real {b : ℕ} (hb : 0 < b) {N : ℕ → ℕ}
    (hN : Filter.Tendsto N Filter.atTop Filter.atTop) (Γ : ∀ k, RegGraph (N k) b) {γ : ℝ}
    (hγ : ∀ k, HasBound (Γ k).M ℝ γ) {δ₀ : ℝ} (hδ₀ : δ₀ < 1) :
    IsExpanderSeq.{u} (fun X _ => INBound δ₀ X) :=
  ⟨b, N, Γ, 2 * max γ 0 / (1 - δ₀), hb, hN, fun k X _ hX =>
    HasBound.of_IN ((Γ k).symmStoch hb).nonneg (le_max_right _ _)
      (RegGraph.mono (hγ k) (le_max_left _ _)) hδ₀ hX⟩

/-- **One expander sequence for all spaces with `δ(X) ≤ δ₀ < 1`**, of any dimension. The graphs
are those of `jungC2`, which are expanders on `ℝ`. -/
theorem isExpanderSeq_IN {δ₀ : ℝ} (hδ₀ : δ₀ < 1) :
    IsExpanderSeq.{u} (fun X _ => INBound δ₀ X) :=
  let ⟨_, _, Γ, _, hb, hN, hΓ⟩ := jungC2.{0}
  isExpanderSeq_IN_of_real hb hN Γ (fun k => hΓ k ℝ real_mem_jungCAT0) hδ₀

/-! ### A check on the definition -/

/-- Euclidean spaces have `δ = 0`: `φᵢ = yᵢ − b` is balanced at the mean `b`. -/
theorem inBound_euclidean (m : ℕ) : INBound 0 (EuclideanSpace ℝ (Fin m)) := by
  intro n w y hw _
  set b := ∑ i, w i • y i with hbdef
  have hz : ∑ i, w i • (y i - b) = 0 := by
    simp only [smul_sub, sum_sub_distrib, ← sum_smul, hw.sum, one_smul, ← hbdef, sub_self]
  refine ⟨b, fun z => ?_, fun δ hδ => ⟨m, fun i => y i - b, fun i => ?_, fun i j => ?_, ?_⟩⟩
  · have e : ∀ i, w i * dist z (y i) ^ 2 =
        w i * ‖z - b‖ ^ 2 - 2 * _root_.inner ℝ (z - b) (w i • (y i - b)) + w i * dist b (y i) ^ 2 := by
      intro i
      rw [dist_eq_norm, dist_comm b, dist_eq_norm, inner_smul_right,
        show z - y i = (z - b) - (y i - b) by abel, norm_sub_sq_real]
      ring
    simp only [Fw, e, sum_add_distrib, sum_sub_distrib, ← mul_sum, ← sum_mul, ← inner_sum, hz,
      hw.sum, inner_zero_right]
    nlinarith [sq_nonneg ‖z - b‖]
  · rw [dist_comm, dist_eq_norm]
  · show ‖(y i - b) - (y j - b)‖ ≤ _
    rw [sub_sub_sub_cancel_right, dist_eq_norm]
  · show ‖∑ i, w i • (y i - b)‖ ^ 2 ≤ δ * ∑ i, w i * ‖y i - b‖ ^ 2
    rw [hz, norm_zero]
    have : 0 ≤ ∑ i, w i * ‖y i - b‖ ^ 2 :=
      sum_nonneg fun i _ => mul_nonneg (hw.nonneg i) (sq_nonneg _)
    have := mul_nonneg hδ.le this
    simpa using this

end C2Core
