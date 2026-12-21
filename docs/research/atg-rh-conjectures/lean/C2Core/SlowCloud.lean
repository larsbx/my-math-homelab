/-
# Slowly mixing clouds obstruct a cloud-independent multiplicative coefficient

The base has two vertices and switching probability `1/(m+1)`, hence exact bound
`κ=(m+1)/2`.  Its ports are `Option (Fin m)`: the `none` port crosses to the other
cloud and all other ports stay put.  The cloud is `(1-p)I+pJ/(m+1)`, with bound
`β=1/p` on every metric space.

The real-valued witness is zero at each crossing port, minus one at the remaining
ports of the first cloud, and plus one at the remaining ports of the second cloud.
It is invariant under the matching.  Its variance is `2m/(m+1)` and its replacement
energy is `pm/(m+1)^2`, giving the exact test ratio `2(m+1)/p = 4βκ` for `m>0`.

These are exact finite witnesses for the repository's normalized energy.  A finite
cloud-independent coefficient in `Cκ+c(β)` cannot hold uniformly for the standard
balanced replacement product across this family.
-/
import C2Core.ProjectionExamples
import C2Core.Amplify

namespace C2Core

open Finset

/-! ### A lazy complete cloud, with an all-metric upper certificate -/

/-- `(1-p)I+pJ/|W|`; laziness changes the Poincaré bound by exactly `1/p`. -/
noncomputable def slowCloudMatrix {W : Type*} [Fintype W] [DecidableEq W] (p : ℝ) :
    Matrix W W ℝ :=
  fun i j => (1 - p) * (if i = j then 1 else 0) + p / Fintype.card W

theorem slowCloudMatrix_symmStoch {W : Type*} [Fintype W] [DecidableEq W]
    (hW : 0 < Fintype.card W) {p : ℝ} (hp : 0 ≤ p) (hp1 : p ≤ 1) :
    IsSymmStoch (slowCloudMatrix (W := W) p) where
  nonneg i j := by
    have h1p : 0 ≤ 1 - p := sub_nonneg.2 hp1
    unfold slowCloudMatrix
    split_ifs <;> positivity
  symm i j := by simp [slowCloudMatrix, eq_comm]
  row i := by
    have hm : (Fintype.card W : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hW.ne'
    simp only [slowCloudMatrix, sum_add_distrib, ← mul_sum, sum_ite_eq, mem_univ,
      if_true, mul_one, sum_const, card_univ, nsmul_eq_mul]
    field_simp <;> ring

theorem energy_slowCloudMatrix {W : Type*} [Fintype W] [DecidableEq W]
    (hW : 0 < Fintype.card W) (p : ℝ) {X : Type*} [MetricSpace X] (x : W → X) :
    energy (slowCloudMatrix p) x = p * varE x := by
  have hm : (Fintype.card W : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hW.ne'
  have he : ∀ i j, slowCloudMatrix p i j * dist (x i) (x j) ^ 2 =
      (p / Fintype.card W) * dist (x i) (x j) ^ 2 := by
    intro i j
    by_cases hij : i = j
    · subst j
      simp
    · simp [slowCloudMatrix, hij]
  simp only [energy, varE, he, ← mul_sum]
  field_simp <;> ring

theorem slowCloudMatrix_bound {W : Type*} [Fintype W] [DecidableEq W]
    (hW : 0 < Fintype.card W) {p : ℝ} (hp : 0 < p) (X : Type*) [MetricSpace X] :
    HasBound (slowCloudMatrix (W := W) p) X (1 / p) := by
  intro x
  rw [energy_slowCloudMatrix hW, ← mul_assoc, one_div_mul_cancel hp.ne', one_mul]

/-- One nonzero variance witness also certifies the matching lower bound. -/
theorem slowCloudMatrix_bound_lower {W : Type*} [Fintype W] [DecidableEq W]
    (hW : 0 < Fintype.card W) {p : ℝ} (hp : 0 < p) {X : Type*} [MetricSpace X]
    (x : W → X) (hx : 0 < varE x) {γ : ℝ}
    (hγ : HasBound (slowCloudMatrix (W := W) p) X γ) : 1 / p ≤ γ := by
  have h := hγ x
  rw [energy_slowCloudMatrix hW, ← mul_assoc] at h
  exact (div_le_iff₀ hp).2 ((le_mul_iff_one_le_left hx).1 h)

/-- A nonconstant real map on the cloud whenever `m>0`. -/
def slowCloudMark {m : ℕ} (q : Option (Fin m)) : ℝ :=
  match q with
  | none => 0
  | some _ => 1

theorem varE_slowCloudMark (m : ℕ) :
    varE (slowCloudMark (m := m)) = 2 * m / (m + 1 : ℝ) ^ 2 := by
  simp [varE, Fintype.sum_option, slowCloudMark, Real.dist_eq] <;> ring

/-- Thus `β=1/p` is the optimal cloud constant already for the target `ℝ`. -/
theorem slowCloud_bound_lower {m : ℕ} (hm : 0 < m) {p : ℝ} (hp : 0 < p) {γ : ℝ}
    (hγ : HasBound (slowCloudMatrix (W := Option (Fin m)) p) ℝ γ) : 1 / p ≤ γ := by
  apply slowCloudMatrix_bound_lower (by simp) hp (slowCloudMark (m := m)) _ hγ
  rw [varE_slowCloudMark]
  positivity

/-- For integral `β=r`, the lazy complete cloud is an ordinary regular multigraph:
one arc to every vertex and `(r-1)Q` additional loops at each vertex. -/
def slowCloudGraph (Q r : ℕ) (hr : 0 < r) : RegGraph Q (r * Q) where
  A i j := (r - 1) * Q * (if i = j then 1 else 0) + 1
  symm i j := by simp [eq_comm]
  reg i := by
    simp only [sum_add_distrib, ← mul_sum, sum_ite_eq, mem_univ, if_true, mul_one,
      sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
    have he : r - 1 + 1 = r := Nat.sub_add_cancel (by omega)
    simpa [Nat.add_mul] using congrArg (fun k : ℕ => k * Q) he

theorem slowCloudGraph_M {Q r : ℕ} (hQ : 0 < Q) (hr : 0 < r) :
    (slowCloudGraph Q r hr).M = slowCloudMatrix (W := Fin Q) (1 / r) := by
  have hrR : (r : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hr.ne'
  have hQR : (Q : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hQ.ne'
  ext i j
  simp only [RegGraph.M, slowCloudGraph, slowCloudMatrix, Fintype.card_fin]
  split_ifs <;>
    push_cast [Nat.cast_sub (show 1 ≤ r by omega)] <;>
    field_simp [hrR, hQR] <;> ring

/-! ### Literal ports and an exact witness -/

def slowCloudMove {m : ℕ} (a : Fin 2 × Option (Fin m)) : Fin 2 × Option (Fin m) :=
  match a.2 with
  | none => (Equiv.swap 0 1 a.1, none)
  | some q => (a.1, some q)

theorem slowCloudMove_involutive (m : ℕ) :
    Function.Involutive (slowCloudMove (m := m)) := by
  rintro ⟨u, q⟩
  cases q <;> simp [slowCloudMove]

def slowCloudPerm (m : ℕ) :
    Fin 2 × Option (Fin m) ≃ Fin 2 × Option (Fin m) :=
  (slowCloudMove_involutive m).toPerm

theorem slowCloudPerm_involutive (m : ℕ) :
    ∀ a, slowCloudPerm m (slowCloudPerm m a) = a :=
  slowCloudMove_involutive m

/-- Every cloud has one crossing port and `m` fixed ports. -/
theorem slowCloudPerm_realises (m : ℕ) :
    Realises (slowCloudPerm m) (pairMatrix (1 / (m + 1 : ℝ))) := by
  intro u v
  have hm : (m + 1 : ℝ) ≠ 0 := by positivity
  rw [card_filter, Fintype.sum_option]
  fin_cases u <;> fin_cases v <;>
    simp [slowCloudPerm, Function.Involutive.coe_toPerm, slowCloudMove,
      Fintype.sum_option, pairMatrix] <;> push_cast <;> field_simp <;> ring

/-- The base bound is an upper certificate for every metric target, not only a
lower Rayleigh witness. -/
theorem slowCloud_base_bound (m : ℕ) (X : Type*) [MetricSpace X] :
    HasBound (pairMatrix (1 / (m + 1 : ℝ))) X ((m + 1 : ℝ) / 2) := by
  have hm : (m + 1 : ℝ) ≠ 0 := by positivity
  have h := pairMatrix_bound (p := 1 / (m + 1 : ℝ)) (by positivity) X
  convert h using 1 <;> field_simp <;> ring

/-- Zero on the matched ports; minus/plus one on the other ports. -/
def slowCloudWitness {m : ℕ} (a : Fin 2 × Option (Fin m)) : ℝ :=
  match a.2 with
  | none => 0
  | some _ => if a.1 = 0 then -1 else 1

theorem slowCloudWitness_invariant (m : ℕ) :
    ∀ a, slowCloudWitness (slowCloudPerm m a) = slowCloudWitness a := by
  rintro ⟨u, q⟩
  cases q <;> simp [slowCloudPerm, Function.Involutive.coe_toPerm,
    slowCloudMove, slowCloudWitness]

theorem varE_slowCloudWitness (m : ℕ) :
    varE (slowCloudWitness (m := m)) = 2 * m / (m + 1 : ℝ) := by
  have h0 : ∑ a : Fin 2 × Option (Fin m), slowCloudWitness a = 0 := by
    simp [Fintype.sum_prod_type, Fin.sum_univ_two, Fintype.sum_option, slowCloudWitness]
  have hs : ∑ a : Fin 2 × Option (Fin m), slowCloudWitness a ^ 2 = 2 * (m : ℝ) := by
    simp [Fintype.sum_prod_type, Fin.sum_univ_two, Fintype.sum_option, slowCloudWitness] <;> ring
  rw [varE_real h0, hs]
  simp only [Fintype.card_prod, Fintype.card_fin, Fintype.card_option, Nat.cast_mul,
    Nat.cast_add, Nat.cast_one, Nat.cast_ofNat]
  have hm : (m + 1 : ℝ) ≠ 0 := by positivity
  field_simp
  <;> ring

/-- The only nonzero inner-edge distances connect a cloud's distinguished port to
one of its `m` other ports. -/
theorem energy_inner_slowCloudWitness (m : ℕ) (p : ℝ) :
    energy (inner (slowCloudMatrix (W := Option (Fin m)) p))
      (slowCloudWitness (m := m)) = 2 * p * m / (m + 1 : ℝ) ^ 2 := by
  have hm : (m + 1 : ℝ) ≠ 0 := by positivity
  simp [energy, inner, slowCloudMatrix, slowCloudWitness, Fintype.sum_prod_type,
    Fin.sum_univ_two, Fintype.sum_option, Real.dist_eq]
  field_simp
  <;> ring

theorem energy_repl_slowCloudWitness (m : ℕ) (p : ℝ) :
    energy (repl (slowCloudMatrix (W := Option (Fin m)) p) (slowCloudPerm m))
      (slowCloudWitness (m := m)) = p * m / (m + 1 : ℝ) ^ 2 := by
  rw [energy_repl, energy_inner_slowCloudWitness,
    energy_permM_of_invariant _ _ (slowCloudWitness_invariant m)]
  ring

/-- Every bound of balanced replacement is at least the witness ratio `4βκ`.
This is a lower bound on the product's optimal Poincaré constant. -/
theorem slowCloud_repl_lower {m : ℕ} (hm : 0 < m) {p : ℝ} (hp : 0 < p) {γ : ℝ}
    (hγ : HasBound (repl (slowCloudMatrix (W := Option (Fin m)) p)
      (slowCloudPerm m)) ℝ γ) : 2 * (m + 1 : ℝ) / p ≤ γ := by
  have hE : 0 < energy (repl (slowCloudMatrix (W := Option (Fin m)) p)
      (slowCloudPerm m)) (slowCloudWitness (m := m)) := by
    rw [energy_repl_slowCloudWitness]
    positivity
  have h := le_of_hasBound hγ (slowCloudWitness (m := m)) hE
  rw [varE_slowCloudWitness, energy_repl_slowCloudWitness] at h
  have hm0 : (m : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hm.ne'
  have hm1 : (m + 1 : ℝ) ≠ 0 := by positivity
  have he : (2 * m / (m + 1 : ℝ)) / (p * m / (m + 1 : ℝ) ^ 2) =
      2 * (m + 1 : ℝ) / p := by field_simp [hp.ne', hm0, hm1] <;> ring
  rwa [he] at h

/-- For a fixed cloud mixing parameter `p`, no additive constant can compensate
for a coefficient smaller than `4/p` across all members of this exact family. -/
theorem no_slowCloud_repl_affine {p C : ℝ} (hp : 0 < p) (hC : C < 4 / p) (d : ℝ) :
    ¬ (∀ m : ℕ, 0 < m → HasBound
      (repl (slowCloudMatrix (W := Option (Fin m)) p) (slowCloudPerm m))
      ℝ (C * ((m + 1 : ℝ) / 2) + d)) := by
  intro hall
  have hδ : 0 < 2 / p - C / 2 := by
    have he : 4 / p = 2 * (2 / p) := by ring
    rw [he] at hC
    linarith
  obtain ⟨m, hm⟩ := exists_nat_gt (max 1 (d / (2 / p - C / 2)))
  have hm0 : 0 < m := by
    have : (0 : ℝ) < m := lt_trans (by linarith [le_max_left (1 : ℝ) (d / (2 / p - C / 2))]) hm
    exact_mod_cast this
  have hmd : d < (m : ℝ) * (2 / p - C / 2) :=
    (div_lt_iff₀ hδ).1 ((le_max_right _ _).trans_lt hm)
  have hlower := slowCloud_repl_lower hm0 hp (hall m hm0)
  simp only [div_eq_mul_inv] at hδ hmd hlower
  nlinarith

/-- **No universal cloud-independent `C`.** Even with the valid all-metric
cloud certificate `β`, there is no function `c(β)` making `Cκ+c(β)` an upper
bound for all these balanced replacement products. -/
theorem no_uniform_repl_additive (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ β : ℝ, 1 ≤ β → ∀ m : ℕ, 0 < m → HasBound
      (repl (slowCloudMatrix (W := Option (Fin m)) (1 / β)) (slowCloudPerm m))
      ℝ (C * ((m + 1 : ℝ) / 2) + c β)) := by
  intro hall
  let β := max 1 (C + 1)
  have hβ : 1 ≤ β := le_max_left _ _
  have hβ0 : 0 < β := by linarith
  have hCβ : C < 4 / (1 / β) := by
    have he : 4 / (1 / β) = 4 * β := by field_simp [hβ0.ne'] <;> ring
    rw [he]
    have := le_max_right (1 : ℝ) (C + 1)
    change C + 1 ≤ β at this
    nlinarith
  exact no_slowCloud_repl_affine (by positivity) hCβ (c β) (hall β hβ)

/-- The obstruction already uses integral cloud bounds and rational transition
matrices, so it is not an artefact of allowing arbitrary real edge weights. -/
theorem no_uniform_repl_additive_nat (C : ℝ) (c : ℕ → ℝ) :
    ¬ (∀ r : ℕ, 0 < r → ∀ m : ℕ, 0 < m → HasBound
      (repl (slowCloudMatrix (W := Option (Fin m)) (1 / (r : ℝ))) (slowCloudPerm m))
      ℝ (C * ((m + 1 : ℝ) / 2) + c r)) := by
  intro hall
  obtain ⟨r, hr⟩ := exists_nat_gt (max 1 C)
  have hrR : (0 : ℝ) < r := lt_trans (by linarith [le_max_left (1 : ℝ) C]) hr
  have hr0 : 0 < r := Nat.cast_pos.1 hrR
  have hCr : C < 4 / (1 / (r : ℝ)) := by
    have he : 4 / (1 / (r : ℝ)) = 4 * r := by field_simp [hrR.ne'] <;> ring
    rw [he]
    have := (le_max_right (1 : ℝ) C).trans_lt hr
    linarith
  exact no_slowCloud_repl_affine (by positivity) hCr (c r) (hall r hr0)

/-! ### The same family obstructs a universal zig-zag coefficient -/

/-- The general matching-invariant estimate gives a lower bound `βκ/2` for
zig-zag.  This estimate is sufficient for the universal obstruction; it is not
claimed to be the sharp test ratio. -/
theorem slowCloud_zigzag_lower {m : ℕ} (hm : 0 < m) {p : ℝ} (hp : 0 < p)
    (hp1 : p ≤ 1) {γ : ℝ}
    (hγ : HasBound (zigzag (slowCloudMatrix (W := Option (Fin m)) p)
      (slowCloudPerm m)) ℝ γ) : (m + 1 : ℝ) / (4 * p) ≤ γ := by
  have hH := slowCloudMatrix_symmStoch (W := Option (Fin m)) (by simp) hp.le hp1
  have hZ := zigzag_symmStoch (V := Fin 2) hH (slowCloudPerm_involutive m)
  have hV : 0 < varE (slowCloudWitness (m := m)) := by
    rw [varE_slowCloudWitness]
    positivity
  have hE : 0 ≤ energy (zigzag (slowCloudMatrix (W := Option (Fin m)) p)
      (slowCloudPerm m)) (slowCloudWitness (m := m)) := by
    unfold energy
    exact div_nonneg (sum_nonneg fun i _ => sum_nonneg fun j _ =>
      mul_nonneg (hZ.nonneg i j) (sq_nonneg _)) (Nat.cast_nonneg _)
  have hγ0 : 0 ≤ γ := by
    by_contra hneg
    have hle : γ ≤ 0 := le_of_lt (lt_of_not_ge hneg)
    have := mul_nonpos_of_nonpos_of_nonneg hle hE
    have := hγ (slowCloudWitness (m := m))
    linarith
  have hupper := energy_zigzag_le_four_inner hH (slowCloudPerm m)
    (slowCloudWitness (m := m)) (slowCloudWitness_invariant m)
  have h := (hγ (slowCloudWitness (m := m))).trans
    (mul_le_mul_of_nonneg_left hupper hγ0)
  have hI : 0 < 4 * energy (inner (slowCloudMatrix (W := Option (Fin m)) p))
      (slowCloudWitness (m := m)) := by
    rw [energy_inner_slowCloudWitness]
    positivity
  have hr := (div_le_iff₀ hI).2 h
  rw [varE_slowCloudWitness, energy_inner_slowCloudWitness] at hr
  have hm0 : (m : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hm.ne'
  have hm1 : (m + 1 : ℝ) ≠ 0 := by positivity
  have he : (2 * m / (m + 1 : ℝ)) / (4 * (2 * p * m / (m + 1 : ℝ) ^ 2)) =
      (m + 1 : ℝ) / (4 * p) := by field_simp [hp.ne', hm0, hm1] <;> ring
  rwa [he] at hr

theorem no_slowCloud_zigzag_affine {p C : ℝ} (hp : 0 < p) (hp1 : p ≤ 1)
    (hC : C < 1 / (2 * p)) (d : ℝ) :
    ¬ (∀ m : ℕ, 0 < m → HasBound
      (zigzag (slowCloudMatrix (W := Option (Fin m)) p) (slowCloudPerm m))
      ℝ (C * ((m + 1 : ℝ) / 2) + d)) := by
  intro hall
  have hδ : 0 < 1 / (4 * p) - C / 2 := by
    have he : 1 / (2 * p) = 2 * (1 / (4 * p)) := by field_simp [hp.ne'] <;> ring
    rw [he] at hC
    linarith
  obtain ⟨m, hm⟩ := exists_nat_gt (max 1 (d / (1 / (4 * p) - C / 2)))
  have hm0 : 0 < m := by
    have : (0 : ℝ) < m := lt_trans
      (by linarith [le_max_left (1 : ℝ) (d / (1 / (4 * p) - C / 2))]) hm
    exact_mod_cast this
  have hmd : d < (m : ℝ) * (1 / (4 * p) - C / 2) :=
    (div_lt_iff₀ hδ).1 ((le_max_right _ _).trans_lt hm)
  have hlower := slowCloud_zigzag_lower hm0 hp hp1 (hall m hm0)
  simp only [div_eq_mul_inv, mul_inv_rev] at hδ hmd hlower
  nlinarith

/-- A finite coefficient independent of the cloud's bound also fails for
standard zig-zag products, even on `ℝ`. -/
theorem no_uniform_zigzag_additive (C : ℝ) (c : ℝ → ℝ) :
    ¬ (∀ β : ℝ, 1 ≤ β → ∀ m : ℕ, 0 < m → HasBound
      (zigzag (slowCloudMatrix (W := Option (Fin m)) (1 / β)) (slowCloudPerm m))
      ℝ (C * ((m + 1 : ℝ) / 2) + c β)) := by
  intro hall
  let β := max 1 (2 * C + 1)
  have hβ : 1 ≤ β := le_max_left _ _
  have hβ0 : 0 < β := by linarith
  have hCβ : C < 1 / (2 * (1 / β)) := by
    have he : 1 / (2 * (1 / β)) = β / 2 := by field_simp [hβ0.ne']
    rw [he]
    have := le_max_right (1 : ℝ) (2 * C + 1)
    change 2 * C + 1 ≤ β at this
    linarith
  exact no_slowCloud_zigzag_affine (by positivity) ((div_le_one hβ0).2 hβ)
    hCβ (c β) (hall β hβ)

theorem no_uniform_zigzag_additive_nat (C : ℝ) (c : ℕ → ℝ) :
    ¬ (∀ r : ℕ, 0 < r → ∀ m : ℕ, 0 < m → HasBound
      (zigzag (slowCloudMatrix (W := Option (Fin m)) (1 / (r : ℝ))) (slowCloudPerm m))
      ℝ (C * ((m + 1 : ℝ) / 2) + c r)) := by
  intro hall
  obtain ⟨r, hr⟩ := exists_nat_gt (max 1 (2 * C))
  have hr1 : (1 : ℝ) < r := (le_max_left _ _).trans_lt hr
  have hrR : (0 : ℝ) < r := by linarith
  have hr0 : 0 < r := Nat.cast_pos.1 hrR
  have hCr : C < 1 / (2 * (1 / (r : ℝ))) := by
    have he : 1 / (2 * (1 / (r : ℝ))) = (r : ℝ) / 2 := by field_simp [hrR.ne']
    rw [he]
    have := (le_max_right (1 : ℝ) (2 * C)).trans_lt hr
    linarith
  exact no_slowCloud_zigzag_affine (by positivity) ((div_le_one hrR).2 hr1.le)
    hCr (c r) (hall r hr0)

end C2Core
