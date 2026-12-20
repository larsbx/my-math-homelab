/-
# Cloud-constant maps obstruct one-step contraction

The normalisations are exactly `varE`, `energy`, `inner`, `permM`, `repl`, and
`Realises` from the existing development.  A map which is constant on each cloud
has the same variance as its base map.  Its balanced-replacement energy is half
the base energy; its standard zig-zag energy is exactly the base energy.

These are identities for arbitrary metric targets, not estimates requiring
CAT(0).  Consequently a bound for balanced replacement induces a base bound
divided by two, whereas a bound for zig-zag induces the same base bound.
-/
import C2Core.Replacement

namespace C2Core

open Finset Matrix

variable {V W : Type*} [Fintype V] [DecidableEq V] [Fintype W] [DecidableEq W]
  {X : Type*} [MetricSpace X]

/-- Pull a base map back to the ports, making it constant on each cloud. -/
def cloudLift (x : V → X) : V × W → X := fun p => x p.1

private theorem sum_fst (f : V → ℝ) :
    ∑ p : V × W, f p.1 = (Fintype.card W : ℝ) * ∑ u, f u := by
  simp only [Fintype.sum_prod_type, sum_const, card_univ, nsmul_eq_mul, ← mul_sum]

private theorem sum_fst_pair (f : V → V → ℝ) :
    ∑ p : V × W, ∑ q : V × W, f p.1 q.1 =
      (Fintype.card W : ℝ) ^ 2 * ∑ u, ∑ v, f u v := by
  calc ∑ p : V × W, ∑ q : V × W, f p.1 q.1
      = ∑ p : V × W, (Fintype.card W : ℝ) * ∑ v, f p.1 v :=
        sum_congr rfl fun p _ => sum_fst (f p.1)
    _ = (Fintype.card W : ℝ) * ∑ u, (Fintype.card W : ℝ) * ∑ v, f u v :=
        sum_fst (fun u => (Fintype.card W : ℝ) * ∑ v, f u v)
    _ = _ := by rw [← mul_sum]; ring

/-- Repeating each point a nonzero, uniform number of times preserves variance. -/
theorem varE_cloudLift (hW : 0 < Fintype.card W) (x : V → X) :
    varE (cloudLift (W := W) x) = varE x := by
  have hm : (Fintype.card W : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hW.ne'
  unfold varE cloudLift
  rw [sum_fst_pair (W := W) (fun u v => dist (x u) (x v) ^ 2),
    Fintype.card_prod, Nat.cast_mul, mul_pow]
  rw [mul_comm ((Fintype.card V : ℝ) ^ 2) ((Fintype.card W : ℝ) ^ 2)]
  exact mul_div_mul_left _ _ (pow_ne_zero 2 hm)

/-- Internal cloud steps spend no energy on a cloud-constant map. -/
theorem energy_inner_cloudLift (H : Matrix W W ℝ) (x : V → X) :
    energy (inner H) (cloudLift x) = 0 := by
  have hz : ∀ p q : V × W,
      inner H p q * dist (cloudLift x p) (cloudLift x q) ^ 2 = 0 := by
    intro p q
    unfold inner cloudLift
    split_ifs with h
    · simp [h]
    · simp
  simp only [energy, hz, sum_const_zero, zero_div]

/-- A realising port permutation has precisely the base energy on a lifted map. -/
theorem energy_permM_cloudLift (hW : 0 < Fintype.card W)
    {μ : V × W ≃ V × W} {S : Matrix V V ℝ} (hμ : Realises μ S) (x : V → X) :
    energy (permM μ) (cloudLift x) = energy S x := by
  have hm : (Fintype.card W : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hW.ne'
  have hrow (u : V) :
      ∑ q : W, dist (x u) (x (μ (u, q)).1) ^ 2 =
        (Fintype.card W : ℝ) * ∑ v, S u v * dist (x u) (x v) ^ 2 := by
    rw [realises_sum hμ hW]
    field_simp [hm]
  unfold energy
  simp only [permM, ite_mul, one_mul, zero_mul, sum_ite_eq, mem_univ, if_true,
    cloudLift]
  rw [Fintype.sum_prod_type]
  simp only [hrow, ← mul_sum, Fintype.card_prod, Nat.cast_mul]
  rw [mul_comm (Fintype.card V : ℝ) (Fintype.card W : ℝ)]
  exact mul_div_mul_left _ _ hm

/-- The energy of balanced replacement is the arithmetic mean of its two parts. -/
theorem energy_repl (H : Matrix W W ℝ) (μ : V × W ≃ V × W)
    (x : V × W → X) :
    energy (repl H μ) x = (energy (inner H) x + energy (permM μ) x) / 2 := by
  unfold energy repl
  simp only [add_div, add_mul, div_mul_eq_mul_div, sum_add_distrib, ← sum_div]
  ring

/-- A map constant along a matching spends no matching energy. -/
theorem energy_permM_of_invariant (μ : V × W ≃ V × W) (x : V × W → X)
    (hx : ∀ p, x (μ p) = x p) : energy (permM μ) x = 0 := by
  simp [energy, permM, hx]

/-- Balanced replacement halves base energy on a cloud-constant map. -/
theorem energy_repl_cloudLift (hW : 0 < Fintype.card W)
    (H : Matrix W W ℝ) {μ : V × W ≃ V × W} {S : Matrix V V ℝ}
    (hμ : Realises μ S) (x : V → X) :
    energy (repl H μ) (cloudLift x) = energy S x / 2 := by
  rw [energy_repl, energy_inner_cloudLift, energy_permM_cloudLift hW hμ, zero_add]

/-- Every replacement bound is at least twice a valid base bound in the precise
transfer sense: a replacement bound `γ` forces the base bound `γ / 2`. -/
theorem HasBound.of_repl (hW : 0 < Fintype.card W)
    {H : Matrix W W ℝ} {μ : V × W ≃ V × W} {S : Matrix V V ℝ}
    (hμ : Realises μ S) {γ : ℝ} (hγ : HasBound (repl H μ) X γ) :
    HasBound S X (γ / 2) := by
  intro x
  have h := hγ (cloudLift x)
  rw [varE_cloudLift hW, energy_repl_cloudLift hW H hμ] at h
  convert h using 1 <;> ring

/-! ### The standard zig-zag product -/

/-- One internal cloud step, the port permutation, then another internal step. -/
noncomputable def zigzag (H : Matrix W W ℝ) (μ : V × W ≃ V × W) :
    Matrix (V × W) (V × W) ℝ := inner H * permM μ * inner H

/-- Sum over the port after the first internal step. -/
theorem zigzag_apply (H : Matrix W W ℝ) (μ : V × W ≃ V × W)
    (p q : V × W) :
    zigzag H μ p q = ∑ a, inner H p a * inner H (μ a) q := by
  rw [zigzag, Matrix.mul_assoc, Matrix.mul_apply]
  refine sum_congr rfl fun a _ => ?_
  simp [Matrix.mul_apply, permM]

private theorem inner_sum_row {H : Matrix W W ℝ} (hH : IsSymmStoch H)
    (p : V × W) (f : V → ℝ) :
    ∑ q, inner H p q * f q.1 = f p.1 := by
  rw [Fintype.sum_prod_type]
  have e (u : V) : ∑ r : W, inner H p (u, r) * f u =
      if p.1 = u then f u else 0 := by
    by_cases h : p.1 = u
    · simp only [inner, h, if_true, ← sum_mul, hH.row, one_mul]
    · simp [inner, h]
  simp only [e, sum_ite_eq, mem_univ, if_true]

private theorem inner_sum_col {H : Matrix W W ℝ} (hH : IsSymmStoch H)
    (p : V × W) (f : V → ℝ) :
    ∑ q, inner H q p * f q.1 = f p.1 := by
  rw [Fintype.sum_prod_type]
  have e (u : V) : ∑ r : W, inner H (u, r) p * f u =
      if u = p.1 then f u else 0 := by
    by_cases h : u = p.1
    · simp only [inner, h, if_true, ← sum_mul, hH.col, one_mul]
    · simp [inner, h]
  simp only [e, sum_ite_eq', mem_univ, if_true]

/-- Internal cloud transition matrices inherit symmetry and stochasticity. -/
theorem inner_symmStoch {H : Matrix W W ℝ} (hH : IsSymmStoch H) :
    IsSymmStoch (inner (V := V) H) where
  nonneg p q := by
    unfold inner
    split_ifs
    · exact hH.nonneg _ _
    · exact le_rfl
  symm p q := by simp only [inner, eq_comm (a := p.1), hH.symm p.2 q.2]
  row p := by simpa using inner_sum_row hH p (fun _ => 1)

/-- An involutive permutation has a symmetric stochastic permutation matrix. -/
theorem permM_symmStoch {μ : V × W ≃ V × W} (hμ : ∀ p, μ (μ p) = p) :
    IsSymmStoch (permM μ) where
  nonneg p q := by unfold permM; split_ifs <;> norm_num
  symm p q := by
    have hiff : μ p = q ↔ μ q = p :=
      ⟨fun h => by rw [← h, hμ], fun h => by rw [← h, hμ]⟩
    simp only [permM, hiff]
  row p := by simp [permM]

private theorem rows_mul_one {U : Type*} [Fintype U]
    {A B : Matrix U U ℝ} (hA : ∀ i, ∑ j, A i j = 1)
    (hB : ∀ i, ∑ j, B i j = 1) (i : U) : ∑ j, (A * B) i j = 1 := by
  simp only [Matrix.mul_apply]
  rw [sum_comm]
  simp only [← mul_sum, hB, mul_one, hA]

private theorem mul_nonneg_entries {U : Type*} [Fintype U]
    {A B : Matrix U U ℝ} (hA : ∀ i j, 0 ≤ A i j)
    (hB : ∀ i j, 0 ≤ B i j) (i j : U) : 0 ≤ (A * B) i j := by
  exact sum_nonneg fun k _ => mul_nonneg (hA i k) (hB k j)

/-- The standard zig-zag matrix is symmetric stochastic. -/
theorem zigzag_symmStoch {H : Matrix W W ℝ} (hH : IsSymmStoch H)
    {μ : V × W ≃ V × W} (hμ : ∀ p, μ (μ p) = p) :
    IsSymmStoch (zigzag H μ) := by
  have hI := inner_symmStoch (V := V) hH
  have hP := permM_symmStoch hμ
  have hIt : (inner (V := V) H).transpose = inner H := by
    funext p q
    exact hI.symm q p
  have hPt : (permM μ).transpose = permM μ := by
    funext p q
    exact hP.symm q p
  have hZt : (zigzag H μ).transpose = zigzag H μ := by
    simp only [zigzag, Matrix.transpose_mul, hIt, hPt, Matrix.mul_assoc]
  refine ⟨?_, ?_, ?_⟩
  · exact mul_nonneg_entries (mul_nonneg_entries hI.nonneg hP.nonneg) hI.nonneg
  · intro p q
    exact congrFun (congrFun hZt q) p
  · exact rows_mul_one (rows_mul_one hI.row hP.row) hI.row

private theorem energy_inner_mul_cloudLift {H : Matrix W W ℝ} (hH : IsSymmStoch H)
    (M : Matrix (V × W) (V × W) ℝ) (x : V → X) :
    energy (inner H * M) (cloudLift x) = energy M (cloudLift x) := by
  unfold energy
  congr 1
  simp only [Matrix.mul_apply, sum_mul, cloudLift]
  calc ∑ p, ∑ q, ∑ a, inner H p a * M a q * dist (x p.1) (x q.1) ^ 2
      = ∑ p, ∑ a, ∑ q, inner H p a * M a q * dist (x p.1) (x q.1) ^ 2 :=
        sum_congr rfl fun _ _ => sum_comm
    _ = ∑ a, ∑ p, ∑ q, inner H p a * M a q * dist (x p.1) (x q.1) ^ 2 := sum_comm
    _ = ∑ a, ∑ q, ∑ p, inner H p a * M a q * dist (x p.1) (x q.1) ^ 2 :=
        sum_congr rfl fun _ _ => sum_comm
    _ = ∑ a, ∑ q, M a q * (∑ p, inner H p a * dist (x p.1) (x q.1) ^ 2) := by
        refine sum_congr rfl fun a _ => sum_congr rfl fun q _ => ?_
        rw [mul_sum]
        exact sum_congr rfl fun p _ => by ring
    _ = ∑ a, ∑ q, M a q * dist (x a.1) (x q.1) ^ 2 := by
        refine sum_congr rfl fun a _ => sum_congr rfl fun q _ => ?_
        rw [inner_sum_col hH a (fun u => dist (x u) (x q.1) ^ 2)]

private theorem energy_mul_inner_cloudLift {H : Matrix W W ℝ} (hH : IsSymmStoch H)
    (M : Matrix (V × W) (V × W) ℝ) (x : V → X) :
    energy (M * inner H) (cloudLift x) = energy M (cloudLift x) := by
  unfold energy
  congr 1
  simp only [Matrix.mul_apply, sum_mul, cloudLift]
  calc ∑ p, ∑ q, ∑ a, M p a * inner H a q * dist (x p.1) (x q.1) ^ 2
      = ∑ p, ∑ a, ∑ q, M p a * inner H a q * dist (x p.1) (x q.1) ^ 2 :=
        sum_congr rfl fun _ _ => sum_comm
    _ = ∑ p, ∑ a, M p a * (∑ q, inner H a q * dist (x p.1) (x q.1) ^ 2) := by
        refine sum_congr rfl fun p _ => sum_congr rfl fun a _ => ?_
        rw [mul_sum]
        exact sum_congr rfl fun q _ => by ring
    _ = ∑ p, ∑ a, M p a * dist (x p.1) (x a.1) ^ 2 := by
        refine sum_congr rfl fun p _ => sum_congr rfl fun a _ => ?_
        rw [inner_sum_row hH a (fun u => dist (x p.1) (x u) ^ 2)]

/-- Standard zig-zag preserves base energy on every cloud-constant map. -/
theorem energy_zigzag_cloudLift (hW : 0 < Fintype.card W)
    {H : Matrix W W ℝ} (hH : IsSymmStoch H)
    {μ : V × W ≃ V × W} {S : Matrix V V ℝ} (hμ : Realises μ S) (x : V → X) :
    energy (zigzag H μ) (cloudLift x) = energy S x := by
  rw [zigzag, energy_mul_inner_cloudLift hH, energy_inner_mul_cloudLift hH,
    energy_permM_cloudLift hW hμ]

/-- Every zig-zag bound also bounds the base. -/
theorem HasBound.of_zigzag (hW : 0 < Fintype.card W)
    {H : Matrix W W ℝ} (hH : IsSymmStoch H)
    {μ : V × W ≃ V × W} {S : Matrix V V ℝ} (hμ : Realises μ S)
    {γ : ℝ} (hγ : HasBound (zigzag H μ) X γ) : HasBound S X γ := by
  intro x
  have h := hγ (cloudLift x)
  rwa [varE_cloudLift hW, energy_zigzag_cloudLift hW hH hμ] at h

/-- For a matching-invariant map, only the two internal steps can contribute
to zig-zag energy.  The factor four is the squared two-segment triangle bound.
This uses no curvature assumption and no involutivity assumption on `μ`. -/
theorem energy_zigzag_le_four_inner {H : Matrix W W ℝ} (hH : IsSymmStoch H)
    (μ : V × W ≃ V × W) (x : V × W → X) (hx : ∀ p, x (μ p) = x p) :
    energy (zigzag H μ) x ≤ 4 * energy (inner H) x := by
  have hI := inner_symmStoch (V := V) hH
  let I : ℝ := ∑ p, ∑ q, inner H p q * dist (x p) (x q) ^ 2
  have hfirst :
      ∑ p, ∑ q, ∑ a, inner H p a * inner H (μ a) q * dist (x p) (x a) ^ 2 = I := by
    calc ∑ p, ∑ q, ∑ a, inner H p a * inner H (μ a) q * dist (x p) (x a) ^ 2
        = ∑ p, ∑ a, ∑ q, inner H p a * inner H (μ a) q * dist (x p) (x a) ^ 2 :=
          sum_congr rfl fun _ _ => sum_comm
      _ = ∑ p, ∑ a, inner H p a * dist (x p) (x a) ^ 2 := by
          refine sum_congr rfl fun p _ => sum_congr rfl fun a _ => ?_
          calc ∑ q, inner H p a * inner H (μ a) q * dist (x p) (x a) ^ 2
              = (inner H p a * dist (x p) (x a) ^ 2) * ∑ q, inner H (μ a) q := by
                rw [mul_sum]
                exact sum_congr rfl fun q _ => by ring
            _ = _ := by rw [hI.row, mul_one]
      _ = I := rfl
  have hsecond :
      ∑ p, ∑ q, ∑ a, inner H p a * inner H (μ a) q * dist (x (μ a)) (x q) ^ 2 = I := by
    calc ∑ p, ∑ q, ∑ a, inner H p a * inner H (μ a) q * dist (x (μ a)) (x q) ^ 2
        = ∑ p, ∑ a, ∑ q, inner H p a * inner H (μ a) q * dist (x (μ a)) (x q) ^ 2 :=
          sum_congr rfl fun _ _ => sum_comm
      _ = ∑ a, ∑ p, ∑ q, inner H p a * inner H (μ a) q * dist (x (μ a)) (x q) ^ 2 := sum_comm
      _ = ∑ a, ∑ q, ∑ p, inner H p a * inner H (μ a) q * dist (x (μ a)) (x q) ^ 2 :=
          sum_congr rfl fun _ _ => sum_comm
      _ = ∑ a, ∑ q, inner H (μ a) q * dist (x (μ a)) (x q) ^ 2 := by
          refine sum_congr rfl fun a _ => sum_congr rfl fun q _ => ?_
          calc ∑ p, inner H p a * inner H (μ a) q * dist (x (μ a)) (x q) ^ 2
              = (∑ p, inner H p a) * (inner H (μ a) q * dist (x (μ a)) (x q) ^ 2) := by
                rw [sum_mul]
                exact sum_congr rfl fun p _ => by ring
            _ = _ := by rw [hI.col, one_mul]
      _ = I := Equiv.sum_comp μ fun a => ∑ q, inner H a q * dist (x a) (x q) ^ 2
  have hs : ∑ p, ∑ q, zigzag H μ p q * dist (x p) (x q) ^ 2 ≤ 4 * I := by
    simp only [zigzag_apply, sum_mul]
    calc ∑ p, ∑ q, ∑ a, inner H p a * inner H (μ a) q * dist (x p) (x q) ^ 2
        ≤ ∑ p, ∑ q, ∑ a, inner H p a * inner H (μ a) q *
            (2 * dist (x p) (x a) ^ 2 + 2 * dist (x (μ a)) (x q) ^ 2) := by
          refine sum_le_sum fun p _ => sum_le_sum fun q _ => sum_le_sum fun a _ => ?_
          apply mul_le_mul_of_nonneg_left _ (mul_nonneg (hI.nonneg p a) (hI.nonneg (μ a) q))
          simpa only [hx a] using sq_tri (x p) (x a) (x q)
      _ = 4 * I := by
          have e (p q a : V × W) :
              inner H p a * inner H (μ a) q *
                  (2 * dist (x p) (x a) ^ 2 + 2 * dist (x (μ a)) (x q) ^ 2) =
                2 * (inner H p a * inner H (μ a) q * dist (x p) (x a) ^ 2) +
                2 * (inner H p a * inner H (μ a) q * dist (x (μ a)) (x q) ^ 2) := by ring
          simp only [e, sum_add_distrib, ← mul_sum, hfirst, hsecond]
          ring
  calc energy (zigzag H μ) x
      ≤ (4 * I) / (Fintype.card (V × W) : ℝ) :=
        div_le_div_of_nonneg_right hs (Nat.cast_nonneg _)
    _ = 4 * energy (inner H) x := by unfold energy; dsimp [I]; ring

end C2Core
