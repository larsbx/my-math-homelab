/-
# C2-NOTE Lemma 5.1: the lazy Cesàro bound

Let `G` be symmetric stochastic with bound `γ ≥ 0` on a complete CAT(0) space `X`, put
`A = (I + G)/2` and, for `t = 2τ`, `S = t⁻¹ ∑_{h=1}^{t} Aʰ`. Then `S` has bound
`max{12, 48γ/t}` on `X` (`CAT0.lazy_cesaro`).

Proof as in the note, in unnormalised sums (`n = |V|`):
* **Barycentric flow** (`CAT0.flow`): `x⁰ = x`, `x^{g+1}_i` the barycentre of `(x^g_j)_j`
  with weights `A_{ij}` (`CAT0.bary`, (P2)).
* **Flow inequality** (`CAT0.flow_ineq`): `∑_{ij} (Aʰ)_{ij} d(xᵢ, xⱼ)² ≥ ∑_{g<h} e_g + D_h`,
  with `e_g = ∑ₗ ∑ⱼ A_{lj} d(x^{g+1}_l, x^g_j)²` and `D_h = ∑ᵢ d(xᵢ, xʰᵢ)²`: (P2) at each
  row's barycentre (`CAT0.flow_step`), and column sums `1`.
* **Choosing g** (`CAT0.exists_good`): some `g < τ` has `D_g + τ e_g ≤ 2 ∑ S_{ij} d²`.
* **Laziness** (`CAT0.lazy_energy`): `∑ G_{ij} d(x^g_i, x^g_j)² ≤ 4 e_g`.
* **Assembly**: `∑ d(xᵢ, xⱼ)² ≤ n (6 D_g + 12 γ e_g)`, and the cases `γ ≤ t/4`, `γ > t/4`.
-/
import C2Core.Statement
import C2Core.Bary

namespace C2Core

open Finset Matrix

variable {V : Type*} [Fintype V] [DecidableEq V] {X : Type*} [MetricSpace X]

/-! ### Symmetric stochastic matrices -/

theorem IsSymmStoch.prob {M : Matrix V V ℝ} (h : IsSymmStoch M) (i : V) : IsProb (M i) :=
  ⟨h.nonneg i, h.row i⟩

theorem IsSymmStoch.col {M : Matrix V V ℝ} (h : IsSymmStoch M) (j : V) : ∑ i, M i j = 1 := by
  simp_rw [h.symm _ j]; exact h.row j

theorem isSymmStoch_one : IsSymmStoch (1 : Matrix V V ℝ) where
  nonneg i j := by rw [one_apply]; split <;> norm_num
  symm i j := by simp only [one_apply, eq_comm]
  row i := by simp [one_apply]

theorem IsSymmStoch.pow {A : Matrix V V ℝ} (hA : IsSymmStoch A) (h : ℕ) :
    IsSymmStoch (A ^ h) := by
  induction h with
  | zero => simpa using isSymmStoch_one
  | succ h ih =>
    refine ⟨fun i j => ?_, fun i j => ?_, fun i => ?_⟩
    · rw [pow_succ, mul_apply]
      exact sum_nonneg fun l _ => mul_nonneg (ih.nonneg _ _) (hA.nonneg _ _)
    · calc (A ^ (h + 1)) i j = ∑ l, (A ^ h) i l * A l j := by rw [pow_succ, mul_apply]
        _ = ∑ l, A j l * (A ^ h) l i :=
          sum_congr rfl fun l _ => by rw [ih.symm i l, hA.symm l j, mul_comm]
        _ = (A ^ (h + 1)) j i := by rw [pow_succ', mul_apply]
    · simp_rw [pow_succ, mul_apply]
      rw [sum_comm]
      simp_rw [← mul_sum, hA.row, mul_one, ih.row]

/-- The lazy walk `(I + G)/2`. -/
noncomputable def lazy (G : Matrix V V ℝ) : Matrix V V ℝ := fun i j => ((1 : Matrix V V ℝ) i j + G i j) / 2

theorem IsSymmStoch.lazy {G : Matrix V V ℝ} (hG : IsSymmStoch G) : IsSymmStoch (lazy G) where
  nonneg i j := by
    unfold C2Core.lazy
    have := isSymmStoch_one.nonneg (V := V) i j
    linarith [hG.nonneg i j]
  symm i j := by unfold C2Core.lazy; rw [isSymmStoch_one.symm i j, hG.symm i j]
  row i := by
    unfold C2Core.lazy
    rw [← sum_div, sum_add_distrib, isSymmStoch_one.row, hG.row]; norm_num

/-- The Cesàro average `S = t⁻¹ ∑_{h=1}^{t} Aʰ`. -/
noncomputable def cesaro (A : Matrix V V ℝ) (t : ℕ) : Matrix V V ℝ :=
  (1 / (t : ℝ)) • ∑ h ∈ Icc 1 t, A ^ h

theorem sq_tri (a b c : X) : dist a c ^ 2 ≤ 2 * dist a b ^ 2 + 2 * dist b c ^ 2 := by
  nlinarith [dist_triangle a b c, dist_nonneg (x := a) (y := c), sq_nonneg (dist a b - dist b c)]

theorem sq_tri3 (a b c d : X) :
    dist a d ^ 2 ≤ 3 * (dist a b ^ 2 + dist b c ^ 2 + dist c d ^ 2) := by
  have h := dist_triangle4 a b c d
  nlinarith [dist_nonneg (x := a) (y := d), dist_nonneg (x := a) (y := b),
    dist_nonneg (x := b) (y := c), dist_nonneg (x := c) (y := d),
    sq_nonneg (dist a b - dist b c), sq_nonneg (dist b c - dist c d),
    sq_nonneg (dist a b - dist c d)]

namespace CAT0

variable (hX : CAT0 X) [CompleteSpace X] {A : Matrix V V ℝ} (hA : IsSymmStoch A) (x : V → X)

/-- The barycentric flow: `x⁰ = x`, `x^{g+1}_i = bary(A_{i·}, x^g)`. -/
noncomputable def flow : ℕ → V → X
  | 0 => x
  | g + 1 => fun i => hX.bary (hA.prob i) (flow g)

/-- `e_g = ∑ₗ ∑ⱼ A_{lj} d(x^{g+1}_l, x^g_j)²`. -/
noncomputable def eflow (g : ℕ) : ℝ := ∑ l, Fw (A l) (hX.flow hA x g) (hX.flow hA x (g + 1) l)

/-- `D_g = ∑ᵢ d(xᵢ, x^g_i)²`. -/
noncomputable def dflow (g : ℕ) : ℝ := ∑ i, dist (x i) (hX.flow hA x g i) ^ 2

/-- `Φ(k, m) = ∑ᵢ ∑ⱼ (Aᵐ)_{ij} d(xᵢ, x^k_j)²`. -/
noncomputable def phi (k m : ℕ) : ℝ := ∑ i, ∑ j, (A ^ m) i j * dist (x i) (hX.flow hA x k j) ^ 2

theorem eflow_nonneg (g : ℕ) : 0 ≤ hX.eflow hA x g :=
  sum_nonneg fun l _ => Fw_nonneg (hA.prob l) _ _

theorem dflow_nonneg (g : ℕ) : 0 ≤ hX.dflow hA x g := sum_nonneg fun _ _ => sq_nonneg _

theorem dflow_zero : hX.dflow hA x 0 = 0 := by simp [dflow, flow]

theorem phi_zero (k : ℕ) : hX.phi hA x k 0 = hX.dflow hA x k := by
  simp [phi, dflow, one_apply]

/-- One step of the flow inequality: (P2) at each row's barycentre. -/
theorem flow_step (k m : ℕ) :
    hX.eflow hA x k + hX.phi hA x (k + 1) m ≤ hX.phi hA x k (m + 1) := by
  have hP := hA.pow m
  have h1 : hX.phi hA x k (m + 1) =
      ∑ i, ∑ l, (A ^ m) i l * Fw (A l) (hX.flow hA x k) (x i) := by
    unfold phi Fw
    refine sum_congr rfl fun i _ => ?_
    simp_rw [pow_succ, mul_apply, sum_mul, mul_sum]
    rw [sum_comm]
    exact sum_congr rfl fun l _ => sum_congr rfl fun j _ => by ring
  have h2 : ∀ i l, Fw (A l) (hX.flow hA x k) (hX.flow hA x (k + 1) l) +
      dist (x i) (hX.flow hA x (k + 1) l) ^ 2 ≤ Fw (A l) (hX.flow hA x k) (x i) :=
    fun i l => hX.p2 (hA.prob l) (hX.flow hA x k) (x i)
  rw [h1]
  calc hX.eflow hA x k + hX.phi hA x (k + 1) m
      = ∑ i, ∑ l, (A ^ m) i l * (Fw (A l) (hX.flow hA x k) (hX.flow hA x (k + 1) l) +
          dist (x i) (hX.flow hA x (k + 1) l) ^ 2) := by
        simp_rw [mul_add, sum_add_distrib]
        congr 1
        rw [sum_comm]
        simp_rw [← sum_mul, hP.col, one_mul]
        rfl
    _ ≤ _ := sum_le_sum fun i _ => sum_le_sum fun l _ =>
        mul_le_mul_of_nonneg_left (h2 i l) (hP.nonneg i l)

/-- **The flow inequality**: `Φ(k, h) ≥ ∑_{g<h} e_{k+g} + D_{k+h}`. -/
theorem flow_ineq (h k : ℕ) :
    ∑ g ∈ range h, hX.eflow hA x (k + g) + hX.dflow hA x (k + h) ≤ hX.phi hA x k h := by
  induction h generalizing k with
  | zero => simp [phi_zero]
  | succ h ih =>
    have := ih (k + 1)
    have := hX.flow_step hA x k h
    rw [sum_range_succ']
    simp only [add_zero, show k + 1 + h = k + (h + 1) by ring] at *
    have e : ∑ g ∈ range h, hX.eflow hA x (k + (g + 1)) =
        ∑ g ∈ range h, hX.eflow hA x (k + 1 + g) :=
      sum_congr rfl fun g _ => by rw [add_assoc, add_comm g 1]
    linarith

/-- **Choosing g**: some `g < τ` has `D_g + τ e_g ≤ τ⁻¹ ∑_{h=1}^{2τ} Φ(0, h)`. -/
theorem exists_good {τ : ℕ} (hτ : 0 < τ) :
    ∃ g < τ, τ * (hX.dflow hA x g + τ * hX.eflow hA x g) ≤
      ∑ h ∈ Icc 1 (2 * τ), hX.phi hA x 0 h := by
  have hL : ∀ h, ∑ g ∈ range h, hX.eflow hA x g + hX.dflow hA x h ≤ hX.phi hA x 0 h :=
    fun h => by simpa using hX.flow_ineq hA x h 0
  -- `∑_{g<τ} D_g ≤ ∑_{h=1}^{2τ} D_h`
  have hD : ∑ g ∈ range τ, hX.dflow hA x g ≤ ∑ h ∈ Icc 1 (2 * τ), hX.dflow hA x h := by
    obtain ⟨k, rfl⟩ : ∃ k, τ = k + 1 := ⟨τ - 1, by omega⟩
    rw [sum_range_succ', dflow_zero, add_zero]
    have e : ∑ g ∈ range k, hX.dflow hA x (g + 1) = ∑ h ∈ Ico 1 (k + 1), hX.dflow hA x h := by
      rw [sum_Ico_eq_sum_range]; exact sum_congr (by simp) fun g _ => by rw [add_comm]
    rw [e]
    exact sum_le_sum_of_subset_of_nonneg (fun h hh => by rw [mem_Ico] at hh; rw [mem_Icc]; omega)
      fun _ _ _ => hX.dflow_nonneg hA x _
  -- `τ ∑_{g<τ} e_g ≤ ∑_{h=1}^{2τ} ∑_{g<h} e_g`
  have hE : τ * ∑ g ∈ range τ, hX.eflow hA x g ≤
      ∑ h ∈ Icc 1 (2 * τ), ∑ g ∈ range h, hX.eflow hA x g := by
    calc (τ : ℝ) * ∑ g ∈ range τ, hX.eflow hA x g
        = ∑ _h ∈ Icc (τ + 1) (2 * τ), ∑ g ∈ range τ, hX.eflow hA x g := by
          rw [sum_const, Nat.card_Icc, show 2 * τ + 1 - (τ + 1) = τ by omega, nsmul_eq_mul]
      _ ≤ ∑ h ∈ Icc (τ + 1) (2 * τ), ∑ g ∈ range h, hX.eflow hA x g :=
          sum_le_sum fun h hh => sum_le_sum_of_subset_of_nonneg
            (fun g hg => by rw [mem_range] at hg ⊢; rw [mem_Icc] at hh; omega) fun _ _ _ => hX.eflow_nonneg hA x _
      _ ≤ _ := sum_le_sum_of_subset_of_nonneg (fun h hh => by rw [mem_Icc] at hh ⊢; omega)
          fun _ _ _ => sum_nonneg fun _ _ => hX.eflow_nonneg hA x _
  have hsum : ∑ g ∈ range τ, (τ * (hX.dflow hA x g + τ * hX.eflow hA x g)) ≤
      ∑ _g ∈ range τ, ((1 / τ : ℝ) * (τ * ∑ h ∈ Icc 1 (2 * τ), hX.phi hA x 0 h)) := by
    have hτ' : (τ : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hτ.ne'
    rw [sum_const, card_range, nsmul_eq_mul, ← mul_sum, sum_add_distrib, ← mul_sum]
    field_simp
    have := sum_le_sum fun h (_ : h ∈ Icc 1 (2 * τ)) => hL h
    rw [sum_add_distrib] at this
    nlinarith [hD, hE]
  obtain ⟨g, hg, hle⟩ := exists_le_of_sum_le (nonempty_range_iff.2 hτ.ne') hsum
  refine ⟨g, mem_range.1 hg, hle.trans (le_of_eq ?_)⟩
  field_simp

/-- **Laziness**: `∑ G_{ij} d(x^g_i, x^g_j)² ≤ 4 e_g` for `A = (I + G)/2`. -/
theorem lazy_energy {G : Matrix V V ℝ} (hG : IsSymmStoch G) (g : ℕ) :
    ∑ i, ∑ j, G i j * dist (hX.flow hG.lazy x g i) (hX.flow hG.lazy x g j) ^ 2 ≤
      4 * hX.eflow hG.lazy x g := by
  have he : hX.eflow hG.lazy x g =
      (∑ i, dist (hX.flow hG.lazy x (g + 1) i) (hX.flow hG.lazy x g i) ^ 2 +
        ∑ i, ∑ j, G i j * dist (hX.flow hG.lazy x (g + 1) i) (hX.flow hG.lazy x g j) ^ 2) / 2 := by
    unfold eflow Fw lazy
    have hl : ∀ l, ∑ j, ((1 : Matrix V V ℝ) l j + G l j) / 2 *
        dist (hX.flow hG.lazy x (g + 1) l) (hX.flow hG.lazy x g j) ^ 2 =
        dist (hX.flow hG.lazy x (g + 1) l) (hX.flow hG.lazy x g l) ^ 2 / 2 +
        (∑ j, G l j * dist (hX.flow hG.lazy x (g + 1) l) (hX.flow hG.lazy x g j) ^ 2) / 2 := by
      intro l
      have h1 : ∑ j, (1 : Matrix V V ℝ) l j / 2 *
          dist (hX.flow hG.lazy x (g + 1) l) (hX.flow hG.lazy x g j) ^ 2 =
          dist (hX.flow hG.lazy x (g + 1) l) (hX.flow hG.lazy x g l) ^ 2 / 2 := by
        rw [sum_eq_single l (fun j _ hj => by simp [one_apply, Ne.symm hj]) (by simp)]
        simp [one_apply]; ring
      rw [← h1, sum_div, ← sum_add_distrib]
      exact sum_congr rfl fun j _ => by ring
    rw [sum_congr rfl fun l _ => hl l, sum_add_distrib, ← sum_div, ← sum_div, add_div]
  set y := hX.flow hG.lazy x g
  set z := hX.flow hG.lazy x (g + 1)
  rw [he]
  have key : ∀ i j, G i j * dist (y i) (y j) ^ 2 ≤
      G i j * (2 * dist (z i) (y i) ^ 2 + 2 * dist (z i) (y j) ^ 2) := fun i j =>
    mul_le_mul_of_nonneg_left (by have := sq_tri (y i) (z i) (y j); rw [dist_comm (y i) (z i)] at this; linarith)
      (hG.nonneg i j)
  calc _ ≤ ∑ i, ∑ j, G i j * (2 * dist (z i) (y i) ^ 2 + 2 * dist (z i) (y j) ^ 2) :=
        sum_le_sum fun i _ => sum_le_sum fun j _ => key i j
    _ = 2 * ∑ i, dist (z i) (y i) ^ 2 + 2 * ∑ i, ∑ j, G i j * dist (z i) (y j) ^ 2 := by
        simp_rw [mul_add, sum_add_distrib, mul_sum]
        congr 1
        refine sum_congr rfl fun i _ => ?_
        rw [← sum_mul, hG.row]; ring
        exact sum_congr rfl fun i _ => sum_congr rfl fun j _ => by ring
    _ = _ := by ring

include hX in
/-- **Lemma 5.1 (lazy Cesàro)**: `S = t⁻¹ ∑_{h=1}^{t} ((I + G)/2)ʰ`, `t = 2τ`, has bound
`max{12, 48γ/t}` on a complete CAT(0) space where `G` has bound `γ ≥ 0`. -/
theorem lazy_cesaro {G : Matrix V V ℝ} (hG : IsSymmStoch G) {γ : ℝ} (hγ : 0 ≤ γ)
    (hbd : HasBound G X γ) {τ : ℕ} (hτ : 0 < τ) :
    HasBound (cesaro (lazy G) (2 * τ)) X (max 12 (48 * γ / (2 * τ))) := by
  intro x
  have hA := hG.lazy
  rcases (Nat.cast_nonneg (Fintype.card V) : (0 : ℝ) ≤ _).eq_or_lt with hn | hn
  · simp [varE, energy, ← hn]
  have hτ' : (0 : ℝ) < τ := Nat.cast_pos.2 hτ
  set n : ℝ := (Fintype.card V : ℝ) with hndef
  set c := max 12 (48 * γ / (2 * τ)) with hcdef
  -- `∑_h Φ(0, h) = 2τ ∑ S_{ij} d²`
  have hQ : ∑ h ∈ Icc 1 (2 * τ), hX.phi hA x 0 h =
      2 * τ * ∑ i, ∑ j, cesaro (lazy G) (2 * τ) i j * dist (x i) (x j) ^ 2 := by
    have e1 : ∀ h, hX.phi hA x 0 h = ∑ i, ∑ j, (lazy G ^ h) i j * dist (x i) (x j) ^ 2 :=
      fun h => rfl
    have e2 : ∀ i j, cesaro (lazy G) (2 * τ) i j =
        1 / (2 * τ : ℝ) * ∑ h ∈ Icc 1 (2 * τ), (lazy G ^ h) i j := fun i j => by
      simp [cesaro, Matrix.sum_apply]
    simp_rw [e1, e2, mul_sum, sum_mul]
    rw [sum_comm]
    refine sum_congr rfl fun i _ => ?_
    rw [sum_comm]
    refine sum_congr rfl fun j _ => ?_
    rw [mul_sum]
    refine sum_congr rfl fun h _ => ?_
    field_simp
  obtain ⟨g, -, hg⟩ := hX.exists_good hA x hτ
  rw [hQ] at hg
  set Q := ∑ i, ∑ j, cesaro (lazy G) (2 * τ) i j * dist (x i) (x j) ^ 2 with hQdef
  set D := hX.dflow hA x g with hDdef
  set e := hX.eflow hA x g with hedef
  set y := hX.flow hA x g with hydef
  have hD0 : 0 ≤ D := hX.dflow_nonneg hA x g
  have he0 : 0 ≤ e := hX.eflow_nonneg hA x g
  have hQ0 : 0 ≤ Q := sum_nonneg fun i _ => sum_nonneg fun j _ =>
    mul_nonneg (by unfold cesaro; simp only [smul_apply, Matrix.sum_apply, smul_eq_mul]
                   exact mul_nonneg (by positivity) (sum_nonneg fun h _ => (hA.pow h).nonneg i j))
      (sq_nonneg _)
  -- the bound for `G` at `x^g`
  have hy : ∑ i, ∑ j, dist (y i) (y j) ^ 2 ≤ n * γ * (4 * e) := by
    have h1 := hbd y
    simp only [varE, energy, ← hndef] at h1
    rw [div_le_iff₀ (by positivity)] at h1
    have h3 : γ * ((∑ i, ∑ j, G i j * dist (y i) (y j) ^ 2) / n) * n ^ 2 =
        n * γ * ∑ i, ∑ j, G i j * dist (y i) (y j) ^ 2 := by field_simp
    have h2 := hX.lazy_energy x hG g
    nlinarith [mul_le_mul_of_nonneg_left h2 (mul_nonneg hn.le hγ)]
  -- three segments
  have hP : ∑ i, ∑ j, dist (x i) (x j) ^ 2 ≤
      3 * (2 * n * D + ∑ i, ∑ j, dist (y i) (y j) ^ 2) := by
    calc ∑ i, ∑ j, dist (x i) (x j) ^ 2
        ≤ ∑ i, ∑ j, (3 * dist (x i) (y i) ^ 2 + 3 * dist (y i) (y j) ^ 2 +
            3 * dist (x j) (y j) ^ 2) :=
          sum_le_sum fun i _ => sum_le_sum fun j _ => by
            have := sq_tri3 (x i) (y i) (y j) (x j)
            rw [dist_comm (y j) (x j)] at this
            linarith
      _ = 3 * (2 * n * D + ∑ i, ∑ j, dist (y i) (y j) ^ 2) := by
          simp only [sum_add_distrib, sum_const, card_univ, nsmul_eq_mul, ← mul_sum, ← hndef,
            hDdef, dflow, ← hydef]
          ring
  -- `D + τ e ≤ 2 Q`, then the two cases
  have hDe : D + τ * e ≤ 2 * Q := by
    have : τ * (D + τ * e) ≤ τ * (2 * Q) := by linarith
    exact le_of_mul_le_mul_left this hτ'
  have hmain : 6 * D + 12 * γ * e ≤ c * Q := by
    rcases le_or_gt (12 * γ) (6 * τ) with h | h
    · calc 6 * D + 12 * γ * e ≤ 6 * (D + τ * e) := by nlinarith
        _ ≤ 12 * Q := by linarith
        _ ≤ c * Q := mul_le_mul_of_nonneg_right (le_max_left _ _) hQ0
    · have h6 : 6 ≤ 12 * γ / τ := by rw [le_div_iff₀ hτ']; linarith
      calc 6 * D + 12 * γ * e ≤ 12 * γ / τ * (D + τ * e) := by
            rw [mul_add, show 12 * γ / τ * (τ * e) = 12 * γ * e by field_simp]
            nlinarith
        _ ≤ 12 * γ / τ * (2 * Q) := mul_le_mul_of_nonneg_left hDe (by positivity)
        _ = 48 * γ / (2 * τ) * Q := by field_simp; ring
        _ ≤ c * Q := mul_le_mul_of_nonneg_right (le_max_right _ _) hQ0
  have hfin : ∑ i, ∑ j, dist (x i) (x j) ^ 2 ≤ n * (c * Q) := by nlinarith
  simp only [varE, energy, ← hndef, ← hQdef]
  rw [div_le_iff₀ (by positivity)]
  calc _ ≤ n * (c * Q) := hfin
    _ = c * (Q / n) * n ^ 2 := by field_simp

end CAT0

end C2Core
