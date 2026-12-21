/-
# A degree-two cloud obstructs every uniform affine coefficient

Input upper certificates hold for every metric target.  The lower witnesses
use the explicit path-port matching and the repository's normalized energies.
-/
import C2Core.PathMoments
import C2Core.PathPortWitness
import C2Core.FixedCalculusObstruction
import C2Core.ZigzagGraph

namespace C2Core.FixedDegree

open Finset PathPortWitness

variable {n Q : ℕ}

def cloud (Q : ℕ) (hQ : 2 ≤ Q) : RegGraph Q 2 :=
  ReflectingPath.graph Q 2 hQ (by omega)

noncomputable def replacement (n : ℕ) (hQ : 2 ≤ Q) :
    Matrix (Fin n × Fin Q) (Fin n × Fin Q) ℝ :=
  repl (cloud Q hQ).M (matching hQ)

noncomputable def zigzagProduct (n : ℕ) (hQ : 2 ≤ Q) :
    Matrix (Fin n × Fin Q) (Fin n × Fin Q) ℝ :=
  zigzag (cloud Q hQ).M (matching hQ)

/-- Valid all-map input certificates, distinct from lower test-map ratios. -/
theorem input_bounds (hn : 2 ≤ n) (hQ : 2 ≤ Q)
    (X : Type*) [MetricSpace X] :
    HasBound (ReflectingPath.graph n Q hn hQ).M X ((Q : ℝ) * (n : ℝ) ^ 2) ∧
      HasBound (cloud Q hQ).M X ((Q : ℝ) ^ 2) :=
  ⟨ReflectingPath.hasBound hn hQ X, ReflectingPath.hasBound_two hQ X⟩

/-- Internal energy is the average of the energies of the individual clouds. -/
theorem energy_inner_slices {V W X : Type*} [Fintype V] [DecidableEq V]
    [Fintype W] [DecidableEq W] [MetricSpace X]
    (H : Matrix W W ℝ) (x : V × W → X) :
    energy (inner H) x = (∑ u : V, energy H (fun a => x (u,a))) / Fintype.card V := by
  simp only [energy, inner, Fintype.sum_prod_type, ite_mul, zero_mul,
    sum_ite_irrel, sum_const_zero, sum_ite_eq, mem_univ, if_true,
    Fintype.card_prod, Nat.cast_mul, ← sum_div]
  ring

/-- Exact variance of the integer-valued path witness. -/
theorem varE_witness (hn : 2 ≤ n) (hQ : 2 ≤ Q) :
    varE (witness (n := n) (Q := Q)) =
      (((Q : ℝ) - 1) ^ 2 * ((n : ℝ) ^ 2 - 1) + (Q : ℝ) ^ 2 - 1) / 6 := by
  simpa only [witness] using
    ReflectingPath.varE_affine_grid (n := n) (Q := Q)
      (by omega) (by omega) ((Q : ℝ) - 1)

theorem varE_witness_pos (hn : 2 ≤ n) (hQ : 2 ≤ Q) :
    0 < varE (witness (n := n) (Q := Q)) := by
  rw [varE_witness hn hQ]
  have hnR : (2 : ℝ) ≤ n := by exact_mod_cast hn
  have hQR : (2 : ℝ) ≤ Q := by exact_mod_cast hQ
  have hn2 : 0 ≤ (n : ℝ) ^ 2 - 1 := by nlinarith
  have hprod := mul_nonneg (sq_nonneg ((Q : ℝ) - 1)) hn2
  have hQ2 : 0 < (Q : ℝ) ^ 2 - 1 := by nlinarith
  exact div_pos (by linarith) (by norm_num)

/-- Each cloud-path edge changes the explicit witness by one. -/
theorem energy_inner_witness (hn : 2 ≤ n) (hQ : 2 ≤ Q) :
    energy (inner (cloud Q hQ).M) (witness (n := n)) = ((Q : ℝ) - 1) / Q := by
  have hnR : (2 : ℝ) ≤ n := by exact_mod_cast hn
  have hn0 : (n : ℝ) ≠ 0 := by positivity
  have hs (u : Fin n) :
      energy (cloud Q hQ).M (fun a : Fin Q => witness (u,a)) = ((Q : ℝ) - 1) / Q := by
    have h := ReflectingPath.energy_affine hQ (show 2 ≤ 2 by omega)
      (((Q : ℝ) - 1) * u.val) 1
    calc
      energy (cloud Q hQ).M (fun a : Fin Q => witness (u,a)) =
          2 * ((Q : ℝ) - 1) / (2 * Q) := by
        simpa [cloud, witness] using h
      _ = ((Q : ℝ) - 1) / Q := by ring
  rw [energy_inner_slices]
  simp only [hs, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
  field_simp [hn0]

/-- Exact replacement energy, with the balanced factor one half. -/
theorem energy_replacement_witness (hn : 2 ≤ n) (hQ : 2 ≤ Q) :
    energy (replacement n hQ) (witness (n := n)) = ((Q : ℝ) - 1) / (2 * Q) := by
  rw [replacement, energy_repl, energy_inner_witness hn hQ,
    energy_permM_of_invariant _ _ (witness_matching hQ)]
  ring

/-- The exact replacement test ratio is a lower bound for every valid bound. -/
theorem replacement_lower (hn : 2 ≤ n) (hQ : 2 ≤ Q) {γ : ℝ}
    (hγ : HasBound (replacement n hQ) ℝ γ) :
    (Q : ℝ) * (((Q : ℝ) - 1) * (n : ℝ) ^ 2 + 2) / 3 ≤ γ := by
  have hQR : (2 : ℝ) ≤ Q := by exact_mod_cast hQ
  have hQ0 : (Q : ℝ) ≠ 0 := by positivity
  have hE : 0 < ((Q : ℝ) - 1) / (2 * Q) :=
    div_pos (by linarith) (by linarith)
  have h := hγ (witness (n := n))
  rw [varE_witness hn hQ, energy_replacement_witness hn hQ] at h
  have he : ((Q : ℝ) * (((Q : ℝ) - 1) * (n : ℝ) ^ 2 + 2) / 3) *
      (((Q : ℝ) - 1) / (2 * Q)) =
      (((Q : ℝ) - 1) ^ 2 * ((n : ℝ) ^ 2 - 1) + (Q : ℝ) ^ 2 - 1) / 6 := by
    field_simp [hQ0]
    <;> ring
  rw [← he] at h
  exact (mul_le_mul_iff_left₀ hE).1 h

/-- A sufficient zig-zag lower ratio from matching invariance.
This is an inequality, not the sharper exact zig-zag energy formula. -/
theorem zigzag_lower (hn : 2 ≤ n) (hQ : 2 ≤ Q) {γ : ℝ}
    (hγ : HasBound (zigzagProduct n hQ) ℝ γ) :
    (Q : ℝ) * (((Q : ℝ) - 1) * (n : ℝ) ^ 2 + 2) / 24 ≤ γ := by
  have hQR : (2 : ℝ) ≤ Q := by exact_mod_cast hQ
  have hQ0 : (Q : ℝ) ≠ 0 := by positivity
  have hH := (cloud Q hQ).symmStoch (by omega)
  have hZ : IsSymmStoch (zigzagProduct n hQ) :=
    zigzag_symmStoch hH (matching_involutive hQ)
  have hγ0 : 0 ≤ γ := (hγ.pos_of_varE_pos hZ (varE_witness_pos hn hQ)).le
  have hu := energy_zigzag_le_four_inner hH (matching hQ)
    (witness (n := n)) (witness_matching hQ)
  have h := (hγ (witness (n := n))).trans (mul_le_mul_of_nonneg_left hu hγ0)
  rw [varE_witness hn hQ, energy_inner_witness hn hQ] at h
  have hE : 0 < 4 * (((Q : ℝ) - 1) / Q) :=
    mul_pos (by norm_num) (div_pos (by linarith) (by linarith))
  have he : ((Q : ℝ) * (((Q : ℝ) - 1) * (n : ℝ) ^ 2 + 2) / 24) *
      (4 * (((Q : ℝ) - 1) / Q)) =
      (((Q : ℝ) - 1) ^ 2 * ((n : ℝ) ^ 2 - 1) + (Q : ℝ) ^ 2 - 1) / 6 := by
    field_simp [hQ0]
    <;> ring
  rw [← he] at h
  exact (mul_le_mul_iff_left₀ hE).1 h

/-- Choose a witness beyond any prescribed cloud-size threshold. -/
theorem choose_parameters_above (C : ℝ) (c : ℝ → ℝ) (Qmin : ℕ)
    {r : ℝ} (hr : 0 < r) :
    ∃ (Q : ℕ) (_ : 2 ≤ Q), Qmin ≤ Q ∧ ∃ (n : ℕ) (_ : 2 ≤ n),
      C * ((Q : ℝ) * (n : ℝ) ^ 2) + c ((Q : ℝ) ^ 2) <
        (Q : ℝ) * (((Q : ℝ) - 1) * (n : ℝ) ^ 2 + 2) / r := by
  obtain ⟨Q, hQall⟩ := exists_nat_gt (max (Qmin : ℝ) (max (2 : ℝ) (r * C + 1)))
  have hQmin : Qmin ≤ Q := by
    exact_mod_cast (lt_of_le_of_lt (le_max_left _ _) hQall).le
  have hQ : max (2 : ℝ) (r * C + 1) < Q :=
    lt_of_le_of_lt (le_max_right _ _) hQall
  have hQR : (2 : ℝ) < Q := lt_of_le_of_lt (le_max_left _ _) hQ
  have hQn : 2 ≤ Q := by exact_mod_cast hQR.le
  have hQC : r * C + 1 < (Q : ℝ) := lt_of_le_of_lt (le_max_right _ _) hQ
  let k : ℝ := (Q : ℝ) * ((Q : ℝ) - 1 - r * C) / r
  have hk : 0 < k := div_pos (mul_pos (by linarith) (by linarith)) hr
  obtain ⟨n, hn⟩ := exists_nat_gt (max (2 : ℝ) (c ((Q : ℝ) ^ 2) / k))
  have hnR : (2 : ℝ) < n := lt_of_le_of_lt (le_max_left _ _) hn
  have hnn : 2 ≤ n := by exact_mod_cast hnR.le
  have hcn : c ((Q : ℝ) ^ 2) < k * n := by
    have h := lt_of_le_of_lt (le_max_right _ _) hn
    rw [div_lt_iff₀ hk] at h
    simpa [mul_comm] using h
  have hn2 : (n : ℝ) ≤ (n : ℝ) ^ 2 := by nlinarith
  have hcn2 := hcn.trans_le (mul_le_mul_of_nonneg_left hn2 hk.le)
  refine ⟨Q, hQn, hQmin, n, hnn, ?_⟩
  have he : (Q : ℝ) * (((Q : ℝ) - 1) * (n : ℝ) ^ 2 + 2) / r =
      C * ((Q : ℝ) * (n : ℝ) ^ 2) + k * (n : ℝ) ^ 2 + 2 * Q / r := by
    dsimp [k]
    field_simp [hr.ne']
    ring
  rw [he]
  have hp : 0 ≤ 2 * (Q : ℝ) / r := by positivity
  linarith

/-- The elementary parameter choice behind both fixed-degree obstructions. -/
private theorem choose_parameters (C : ℝ) (c : ℝ → ℝ) {r : ℝ} (hr : 0 < r) :
    ∃ (Q : ℕ) (_ : 2 ≤ Q) (n : ℕ) (_ : 2 ≤ n),
      C * ((Q : ℝ) * (n : ℝ) ^ 2) + c ((Q : ℝ) ^ 2) <
        (Q : ℝ) * (((Q : ℝ) - 1) * (n : ℝ) ^ 2 + 2) / r := by
  obtain ⟨Q, hQ, _, n, hn, h⟩ := choose_parameters_above C c 0 hr
  exact ⟨Q, hQ, n, hn, h⟩

/-- No uniform base coefficient works even when every cloud has degree two. -/
theorem no_uniform_replacement (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ (Q : ℕ) (hQ : 2 ≤ Q) (n : ℕ) (_hn : 2 ≤ n),
      HasBound (replacement n hQ) ℝ (C * ((Q : ℝ) * (n : ℝ) ^ 2) + c ((Q : ℝ) ^ 2))) := by
  intro hall
  obtain ⟨Q, hQ, n, hn, hlt⟩ := choose_parameters C c (r := 3) (by norm_num)
  exact (not_lt_of_ge (replacement_lower hn hQ (hall Q hQ n hn))) hlt

/-- The same fixed-degree family excludes a uniform zig-zag base coefficient. -/
theorem no_uniform_zigzag (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ (Q : ℕ) (hQ : 2 ≤ Q) (n : ℕ) (_hn : 2 ≤ n),
      HasBound (zigzagProduct n hQ) ℝ
        (C * ((Q : ℝ) * (n : ℝ) ^ 2) + c ((Q : ℝ) ^ 2))) := by
  intro hall
  obtain ⟨Q, hQ, n, hn, hlt⟩ := choose_parameters C c (r := 24) (by norm_num)
  exact (not_lt_of_ge (zigzag_lower hn hQ (hall Q hQ n hn))) hlt

/-- Any fixed positive unrounded lazy Cesàro stage retains the degree-two obstruction. -/
theorem no_uniform_replacement_after_cesaro (t : ℕ) (ht : 0 < t)
    (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ (Q : ℕ) (hQ : 2 ≤ Q) (n : ℕ) (_hn : 2 ≤ n),
      HasBound (cesaro (lazy (replacement n hQ)) t) ℝ
        (C * ((Q : ℝ) * (n : ℝ) ^ 2) + c ((Q : ℝ) ^ 2))) := by
  intro hall
  apply no_uniform_replacement (C * ((t : ℝ) ^ 2 / 2))
    (fun β => c β * ((t : ℝ) ^ 2 / 2))
  intro Q hQ n hn
  have hA : IsSymmStoch (replacement n hQ) :=
    repl_symmStoch ((cloud Q hQ).symmStoch (by omega)) (matching_involutive hQ)
  have hb := hall Q hQ n hn
  have hγ0 := (hb.pos_of_varE_pos (hA.lazy.cesaro ht) (varE_witness_pos hn hQ)).le
  have h := hb.of_cesaro_lazy hA ht hγ0
  convert h using 1
  ring

/-- Fixed-length unrounded calculus also retains the degree-two zig-zag obstruction. -/
theorem no_uniform_zigzag_after_cesaro (t : ℕ) (ht : 0 < t)
    (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ (Q : ℕ) (hQ : 2 ≤ Q) (n : ℕ) (_hn : 2 ≤ n),
      HasBound (cesaro (lazy (zigzagProduct n hQ)) t) ℝ
        (C * ((Q : ℝ) * (n : ℝ) ^ 2) + c ((Q : ℝ) ^ 2))) := by
  intro hall
  apply no_uniform_zigzag (C * ((t : ℝ) ^ 2 / 2))
    (fun β => c β * ((t : ℝ) ^ 2 / 2))
  intro Q hQ n hn
  have hA : IsSymmStoch (zigzagProduct n hQ) :=
    zigzag_symmStoch ((cloud Q hQ).symmStoch (by omega)) (matching_involutive hQ)
  have hb := hall Q hQ n hn
  have hγ0 := (hb.pos_of_varE_pos (hA.lazy.cesaro ht) (varE_witness_pos hn hQ)).le
  have h := hb.of_cesaro_lazy hA ht hγ0
  convert h using 1
  ring

/-! ### Literal degree-four output graphs -/

/-- The existing balanced replacement realization has degree four for this cloud. -/
def replacementGraph (n : ℕ) (hQ : 2 ≤ Q) : RegGraph (n * Q) 4 :=
  replGraph (cloud Q hQ) (matching hQ) (matching_involutive hQ)

/-- The integer zig-zag realization also has degree four for this cloud. -/
def zigzagRegGraph (n : ℕ) (hQ : 2 ≤ Q) : RegGraph (n * Q) 4 :=
  zigzagGraph (cloud Q hQ) (matching hQ) (matching_involutive hQ)

theorem replacementGraph_M (n : ℕ) (hQ : 2 ≤ Q) :
    (replacementGraph n hQ).M = fun i j =>
      replacement n hQ (finProdFinEquiv.symm i) (finProdFinEquiv.symm j) := by
  exact replGraph_M (cloud Q hQ) (by omega) (matching hQ) (matching_involutive hQ)

theorem zigzagRegGraph_M (n : ℕ) (hQ : 2 ≤ Q) :
    (zigzagRegGraph n hQ).M = fun i j =>
      zigzagProduct n hQ (finProdFinEquiv.symm i) (finProdFinEquiv.symm j) := by
  exact zigzagGraph_M (cloud Q hQ) (matching hQ) (matching_involutive hQ)

theorem replacementGraph_bound_iff (n : ℕ) (hQ : 2 ≤ Q)
    (X : Type*) [MetricSpace X] (γ : ℝ) :
    HasBound (replacementGraph n hQ).M X γ ↔ HasBound (replacement n hQ) X γ := by
  rw [replacementGraph_M]
  constructor
  · intro h
    simpa only [Equiv.symm_apply_apply] using h.reindex finProdFinEquiv
  · intro h
    exact h.reindex finProdFinEquiv.symm

theorem zigzagRegGraph_bound_iff (n : ℕ) (hQ : 2 ≤ Q)
    (X : Type*) [MetricSpace X] (γ : ℝ) :
    HasBound (zigzagRegGraph n hQ).M X γ ↔ HasBound (zigzagProduct n hQ) X γ := by
  rw [zigzagRegGraph_M]
  constructor
  · intro h
    simpa only [Equiv.symm_apply_apply] using h.reindex finProdFinEquiv
  · intro h
    exact h.reindex finProdFinEquiv.symm

/-- The exact lower ratio applies to the literal natural-arc replacement graph. -/
theorem replacementGraph_lower (hn : 2 ≤ n) (hQ : 2 ≤ Q) {γ : ℝ}
    (hγ : HasBound (replacementGraph n hQ).M ℝ γ) :
    (Q : ℝ) * (((Q : ℝ) - 1) * (n : ℝ) ^ 2 + 2) / 3 ≤ γ :=
  replacement_lower hn hQ ((replacementGraph_bound_iff n hQ ℝ γ).1 hγ)

/-- The sufficient zig-zag lower ratio applies to its literal natural-arc graph. -/
theorem zigzagRegGraph_lower (hn : 2 ≤ n) (hQ : 2 ≤ Q) {γ : ℝ}
    (hγ : HasBound (zigzagRegGraph n hQ).M ℝ γ) :
    (Q : ℝ) * (((Q : ℝ) - 1) * (n : ℝ) ^ 2 + 2) / 24 ≤ γ :=
  zigzag_lower hn hQ ((zigzagRegGraph_bound_iff n hQ ℝ γ).1 hγ)

theorem no_uniform_replacementGraph (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ (Q : ℕ) (hQ : 2 ≤ Q) (n : ℕ) (_hn : 2 ≤ n),
      HasBound (replacementGraph n hQ).M ℝ
        (C * ((Q : ℝ) * (n : ℝ) ^ 2) + c ((Q : ℝ) ^ 2))) := by
  intro hall
  exact no_uniform_replacement C c (fun Q hQ n hn =>
    (replacementGraph_bound_iff n hQ ℝ _).1 (hall Q hQ n hn))

theorem no_uniform_zigzagRegGraph (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ (Q : ℕ) (hQ : 2 ≤ Q) (n : ℕ) (_hn : 2 ≤ n),
      HasBound (zigzagRegGraph n hQ).M ℝ
        (C * ((Q : ℝ) * (n : ℝ) ^ 2) + c ((Q : ℝ) ^ 2))) := by
  intro hall
  exact no_uniform_zigzag C c (fun Q hQ n hn =>
    (zigzagRegGraph_bound_iff n hQ ℝ _).1 (hall Q hQ n hn))

/-! ### A concrete exact instance: κ = 800, β = 2500, Cκ + c(β) = 900 -/

theorem concrete_input_bounds (X : Type*) [MetricSpace X] :
    HasBound (ReflectingPath.graph 4 50 (by decide) (by decide)).M X 800 ∧
      HasBound (cloud 50 (by decide)).M X 2500 := by
  convert input_bounds (n := 4) (Q := 50) (by decide) (by decide) X using 1 <;> norm_num

theorem concrete_replacement_counterexample :
    ¬ HasBound (replacementGraph 4 (Q := 50) (by decide)).M ℝ 900 := by
  intro h
  have hlow := replacementGraph_lower (by decide) (by decide) h
  norm_num at hlow

theorem concrete_zigzag_counterexample :
    ¬ HasBound (zigzagRegGraph 4 (Q := 50) (by decide)).M ℝ 900 := by
  intro h
  have hlow := zigzagRegGraph_lower (by decide) (by decide) h
  norm_num at hlow

end C2Core.FixedDegree
