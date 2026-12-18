/-
# C2-NOTE Lemma 4.2: rounding

Let `M` be symmetric stochastic on `Fin N` with row support `≤ s`, and `h ≥ 2s`, `h > 0`.
The arc counts `⌈h M_{uv}/2⌉` off the diagonal, each row padded by loops to total `h`,
form an `h`-regular multigraph (`roundGraph`) whose normalised matrix has bound `≤ 2γ`
wherever `M` has bound `γ ≥ 0` (`round_bound`), on any metric space.

* Before padding, a row sums to `≤ h/2 + s ≤ h` (`offdiag_le`): `⌈a⌉ < a + 1`, and `⌈0⌉ = 0`
  off the support.
* Off the diagonal the new normalised entries are `≥ M_{uv}/2`; loops cost no energy
  (`energy_round`).

The note's `h ≤ 4s` only controls the degree; the bound does not need it.
-/
import C2Core.Statement

namespace C2Core

open Finset

variable {N s h : ℕ} {M : Matrix (Fin N) (Fin N) ℝ}

/-- Row support `≤ s`. -/
def RowSupp {V : Type*} [Fintype V] (M : Matrix V V ℝ) (s : ℕ) : Prop :=
  ∀ u, (univ.filter fun v => M u v ≠ 0).card ≤ s

/-- Off-diagonal arc counts `⌈h M_{uv}/2⌉`. -/
noncomputable def ceilArcs (M : Matrix (Fin N) (Fin N) ℝ) (h : ℕ) (u v : Fin N) : ℕ :=
  ⌈(h : ℝ) * M u v / 2⌉₊

theorem offdiag_le (hM : IsSymmStoch M) (hs : RowSupp M s) (hh : 2 * s ≤ h) (u : Fin N) :
    ∑ v ∈ univ.erase u, ceilArcs M h u v ≤ h := by
  have key : ∀ v, (ceilArcs M h u v : ℝ) ≤ h * M u v / 2 + if M u v ≠ 0 then 1 else 0 := by
    intro v
    unfold ceilArcs
    by_cases h0 : M u v = 0
    · simp [h0]
    · rw [if_pos h0]
      exact (Nat.ceil_lt_add_one (by have := hM.nonneg u v; positivity)).le
  have hsum : (∑ v ∈ univ.erase u, ceilArcs M h u v : ℝ) ≤ h / 2 + s := by
    calc (∑ v ∈ univ.erase u, ceilArcs M h u v : ℝ)
        ≤ ∑ v, (ceilArcs M h u v : ℝ) :=
          sum_le_sum_of_subset_of_nonneg (erase_subset _ _) fun _ _ _ => Nat.cast_nonneg _
      _ ≤ ∑ v, ((h : ℝ) * M u v / 2 + if M u v ≠ 0 then 1 else 0) := sum_le_sum fun v _ => key v
      _ = h / 2 + (univ.filter fun v => M u v ≠ 0).card := by
          rw [sum_add_distrib, ← sum_div, ← mul_sum, hM.row, sum_boole]; ring
      _ ≤ h / 2 + s := by gcongr; exact_mod_cast hs u
  have : (h : ℝ) / 2 + s ≤ h := by
    have : (2 * s : ℝ) ≤ h := by exact_mod_cast hh
    linarith
  exact_mod_cast hsum.trans this

/-- **The rounded graph**: `⌈h M_{uv}/2⌉` arcs off the diagonal, loops padding to `h`. -/
noncomputable def roundGraph (hM : IsSymmStoch M) (hs : RowSupp M s) (hh : 2 * s ≤ h) :
    RegGraph N h where
  A u v := if u = v then h - ∑ w ∈ univ.erase u, ceilArcs M h u w else ceilArcs M h u v
  symm u v := by
    by_cases huv : u = v
    · subst huv; rfl
    · rw [if_neg huv, if_neg (Ne.symm huv)]; unfold ceilArcs; rw [hM.symm]
  reg u := by
    rw [← add_sum_erase _ _ (mem_univ u), if_pos rfl,
      sum_congr rfl fun v hv => if_neg (Ne.symm (ne_of_mem_erase hv))]
    exact Nat.sub_add_cancel (offdiag_le hM hs hh u)

theorem energy_round (hM : IsSymmStoch M) (hs : RowSupp M s) (hh : 2 * s ≤ h) (h0 : 0 < h)
    {X : Type*} [MetricSpace X] (x : Fin N → X) :
    energy M x ≤ 2 * energy (roundGraph hM hs hh).M x := by
  unfold energy
  rw [← mul_div_assoc]
  gcongr
  rw [mul_sum]
  refine sum_le_sum fun u _ => ?_
  rw [mul_sum]
  refine sum_le_sum fun v _ => ?_
  by_cases huv : u = v
  · subst huv; simp
  · simp only [RegGraph.M, roundGraph, if_neg huv]
    have hc : (h : ℝ) * M u v / 2 ≤ ceilArcs M h u v := Nat.le_ceil _
    have hp : (0 : ℝ) < h := Nat.cast_pos.2 h0
    have : M u v ≤ 2 * (ceilArcs M h u v / h) := by
      rw [mul_div_assoc', le_div_iff₀ hp]; linarith
    calc M u v * dist (x u) (x v) ^ 2 ≤ 2 * (ceilArcs M h u v / h) * dist (x u) (x v) ^ 2 :=
          mul_le_mul_of_nonneg_right this (sq_nonneg _)
      _ = _ := by ring

/-- **Lemma 4.2 (rounding)**: the rounded `h`-regular graph has bound `2γ`. -/
theorem round_bound (hM : IsSymmStoch M) (hs : RowSupp M s) (hh : 2 * s ≤ h) (h0 : 0 < h)
    {X : Type*} [MetricSpace X] {γ : ℝ} (hγ : 0 ≤ γ) (hb : HasBound M X γ) :
    HasBound (roundGraph hM hs hh).M X (2 * γ) := fun x =>
  (hb x).trans (by
    rw [mul_comm 2 γ, mul_assoc]
    exact mul_le_mul_of_nonneg_left (energy_round hM hs hh h0 x) hγ)

end C2Core
