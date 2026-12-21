/-
# The explicit path-port matching

The last port of cloud `u` is paired with the first port of cloud `u+1`.
Every other port is fixed.  The integer-valued map `(Q-1)u+a` is constant
on these matching pairs.  This supplies the literal port correspondence
needed by the fixed-degree path obstruction.
-/
import C2Core.ReflectingPath
import C2Core.Replacement

namespace C2Core.PathPortWitness

open Finset

variable {n Q : ℕ}

/-- Move across an endpoint matching edge, or keep an unpaired port fixed. -/
def step (hQ : 2 ≤ Q) (p : Fin n × Fin Q) : Fin n × Fin Q :=
  if hl : p.2.val = 0 ∧ 0 < p.1.val then
    (⟨p.1.val - 1, by omega⟩, ⟨Q - 1, by omega⟩)
  else if hr : p.2.val + 1 = Q ∧ p.1.val + 1 < n then
    (⟨p.1.val + 1, hr.2⟩, ⟨0, by omega⟩)
  else p

private theorem step_left (hQ : 2 ≤ Q) (u : Fin n) (a : Fin Q)
    (ha : a.val = 0) (hu : 0 < u.val) :
    step hQ (u, a) = (⟨u.val - 1, by omega⟩, ⟨Q - 1, by omega⟩) := by
  simp [step, ha, hu]

private theorem step_right (hQ : 2 ≤ Q) (u : Fin n) (a : Fin Q)
    (ha : a.val + 1 = Q) (hu : u.val + 1 < n) :
    step hQ (u, a) = (⟨u.val + 1, hu⟩, ⟨0, by omega⟩) := by
  have hz : a.val ≠ 0 := by omega
  simp [step, hz, ha, hu]

private theorem step_fixed (hQ : 2 ≤ Q) (u : Fin n) (a : Fin Q)
    (hl : ¬ (a.val = 0 ∧ 0 < u.val))
    (hr : ¬ (a.val + 1 = Q ∧ u.val + 1 < n)) :
    step hQ (u, a) = (u, a) := by
  simp [step, hl, hr]

/-- Every nontrivial matching edge is reversed by the second application. -/
theorem step_involutive (hQ : 2 ≤ Q) : Function.Involutive (step (n := n) hQ) := by
  rintro ⟨u, a⟩
  by_cases hl : a.val = 0 ∧ 0 < u.val
  · rw [step_left hQ u a hl.1 hl.2]
    rw [step_right hQ _ _ (by simp; omega) (by simp; omega)]
    apply Prod.ext <;> apply Fin.ext <;> simp <;> omega
  · by_cases hr : a.val + 1 = Q ∧ u.val + 1 < n
    · rw [step_right hQ u a hr.1 hr.2]
      rw [step_left hQ _ _ rfl (by simp)]
      apply Prod.ext <;> apply Fin.ext
      · simp
      · simp
        omega
    · rw [step_fixed hQ u a hl hr, step_fixed hQ u a hl hr]

/-- The explicit path-port involution as an equivalence. -/
def matching (hQ : 2 ≤ Q) : (Fin n × Fin Q) ≃ (Fin n × Fin Q) :=
  (step_involutive (n := n) hQ).toPerm

@[simp] theorem matching_apply (hQ : 2 ≤ Q) (p : Fin n × Fin Q) :
    matching hQ p = step hQ p := rfl

theorem matching_involutive (hQ : 2 ≤ Q) :
    Function.Involutive (matching (n := n) hQ) := step_involutive hQ

private theorem indicator_step (hQ : 2 ≤ Q) (u v : Fin n) (a : Fin Q) :
    (if (step hQ (u, a)).1 = v then (1 : ℝ) else 0) =
      (if u = v then 1 else 0) +
      (if a.val = 0 then 1 else 0) *
        ((if v.val + 1 = u.val then 1 else 0) -
          (if 0 < u.val then 1 else 0) * (if u = v then 1 else 0)) +
      (if a.val + 1 = Q then 1 else 0) *
        ((if u.val + 1 = v.val then 1 else 0) -
          (if u.val + 1 < n then 1 else 0) * (if u = v then 1 else 0)) := by
  by_cases hl : a.val = 0 ∧ 0 < u.val
  · rw [step_left hQ u a hl.1 hl.2]
    have hQ1 : 1 ≠ Q := by omega
    have hpred : (⟨u.val - 1, by omega⟩ : Fin n) = v ↔ v.val + 1 = u.val := by
      rw [Fin.ext_iff]
      change u.val - 1 = v.val ↔ v.val + 1 = u.val
      omega
    simp only [hpred, hl.1, hl.2, Nat.zero_add, hQ1, ↓reduceIte, one_mul, zero_mul]
    ring
  · by_cases hr : a.val + 1 = Q ∧ u.val + 1 < n
    · rw [step_right hQ u a hr.1 hr.2]
      have hz : a.val ≠ 0 := by omega
      have hsucc : (⟨u.val + 1, hr.2⟩ : Fin n) = v ↔ u.val + 1 = v.val := by
        rw [Fin.ext_iff]
      simp only [hsucc, hz, hr.1, hr.2, ↓reduceIte, one_mul, zero_mul]
      ring
    · rw [step_fixed hQ u a hl hr]
      by_cases hz : a.val = 0
      · have hu : ¬ 0 < u.val := by omega
        have hp : v.val + 1 ≠ u.val := by omega
        have hQ1 : 1 ≠ Q := by omega
        simp [hz, hu, hp, hQ1]
      · by_cases hlast : a.val + 1 = Q
        · have hu : ¬ u.val + 1 < n := by omega
          have hp : u.val + 1 ≠ v.val := by omega
          simp [hz, hu, hp, hlast]
        · simp [hz, hlast]

private theorem sum_first_port (hQ : 2 ≤ Q) :
    (∑ a : Fin Q, if a.val = 0 then (1 : ℝ) else 0) = 1 := by
  let z : Fin Q := ⟨0, by omega⟩
  have hz (a : Fin Q) : a.val = 0 ↔ a = z := by
    simp [Fin.ext_iff, z]
  simp only [hz, sum_ite_eq', mem_univ, if_true]

private theorem sum_last_port (hQ : 2 ≤ Q) :
    (∑ a : Fin Q, if a.val + 1 = Q then (1 : ℝ) else 0) = 1 := by
  let z : Fin Q := ⟨Q - 1, by omega⟩
  have hz (a : Fin Q) : a.val + 1 = Q ↔ a = z := by
    simp only [Fin.ext_iff, z]
    omega
  simp only [hz, sum_ite_eq', mem_univ, if_true]

/-- The literal number of ports from `u` to `v` is the reflecting-path
adjacency, including the endpoint loops. -/
theorem ports_card (hQ : 2 ≤ Q) (u v : Fin n) :
    (univ.filter fun a : Fin Q => (matching hQ (u, a)).1 = v).card =
      ReflectingPath.adjacency n Q u v := by
  have hr : ((univ.filter fun a : Fin Q => (matching hQ (u, a)).1 = v).card : ℝ) =
      (ReflectingPath.adjacency n Q u v : ℝ) := by
    rw [card_filter]
    simp only [Nat.cast_sum, Nat.cast_ite, Nat.cast_one, Nat.cast_zero, matching_apply,
      indicator_step, sum_add_distrib, ← sum_mul, sum_const, card_univ,
      Fintype.card_fin, nsmul_eq_mul, sum_first_port hQ, sum_last_port hQ, one_mul]
    have hself : u.val + 1 ≠ u.val := by omega
    by_cases huv : u = v
    · subst v
      have hneigh : ReflectingPath.neighborCount u ≤ Q := by
        simp only [ReflectingPath.neighborCount]
        split_ifs <;> omega
      simp only [ReflectingPath.adjacency, hself, if_false, if_true, zero_add]
      rw [Nat.cast_sub hneigh]
      simp only [ReflectingPath.neighborCount, Nat.cast_add,
        Nat.cast_ite, Nat.cast_one, Nat.cast_zero]
      ring
    · simp only [ReflectingPath.adjacency, huv, if_false, Nat.cast_add,
        Nat.cast_ite, Nat.cast_one, Nat.cast_zero, mul_zero, sub_zero, zero_add,
        add_zero]
      ring
  exact_mod_cast hr

/-- The explicit involution realises the actual normalized Q-regular base. -/
theorem realises (hn : 2 ≤ n) (hQ : 2 ≤ Q) :
    Realises (matching hQ) (ReflectingPath.graph n Q hn hQ).M := by
  intro u v
  rw [ports_card]
  simp only [Fintype.card_fin, RegGraph.M, ReflectingPath.graph]
  have hQ0 : (Q : ℝ) ≠ 0 := by exact_mod_cast (by omega : Q ≠ 0)
  field_simp [hQ0]

/-- The path coordinate repeated with the endpoint values identified. -/
def witness (p : Fin n × Fin Q) : ℝ :=
  ((Q : ℝ) - 1) * p.1.val + p.2.val

/-- The matching pairs join equal values of the explicit real witness. -/
theorem witness_matching (hQ : 2 ≤ Q) (p : Fin n × Fin Q) :
    witness (matching hQ p) = witness p := by
  rcases p with ⟨u, a⟩
  rw [matching_apply]
  by_cases hl : a.val = 0 ∧ 0 < u.val
  · rw [step_left hQ u a hl.1 hl.2]
    simp only [witness, Nat.cast_sub (by omega : 1 ≤ u.val),
      Nat.cast_sub (by omega : 1 ≤ Q), Nat.cast_one, hl.1, Nat.cast_zero]
    ring
  · by_cases hr : a.val + 1 = Q ∧ u.val + 1 < n
    · rw [step_right hQ u a hr.1 hr.2]
      have ha' : (a.val : ℝ) + 1 = Q := by exact_mod_cast hr.1
      have ha : (a.val : ℝ) = Q - 1 := by linarith
      simp only [witness, Nat.cast_add, Nat.cast_one, Nat.cast_zero, ha]
      ring
    · rw [step_fixed hQ u a hl hr]

end C2Core.PathPortWitness
