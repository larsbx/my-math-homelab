/-
# Reflecting paths: sharp routing bound, lower witness, and exact zig-zag energy

The parameterized forms of the formulas in SMALL-CLOUD-OBSTRUCTION §4 that were still finite
certificates (SMALL-CLOUD-CONTINUATION §8.3), for every size.

* `sum_cut`, `monoRouting_load_sharp`: the monotone routing on `Fin N` loads the arcs between `k` and
  `k + 1` by at most `N (k + 1)(N − k − 1)/2`.
* **`hasBound_of_path_sharp`**: so a `b`-regular graph containing the path has bound
  `b ⌊N²/4⌋ / 2` on every metric space, one eighth of `hasBound_of_path`.
* **`ReflectingPath.lower`**: on `ℝ` the reflecting path has no bound below `d N (N + 1)/12`. So
  its constant is known up to a factor `3/2`.
* `energy_zigzag_of_invariant`: the zig-zag energy of a real map constant along the matching,
  `2 ℰ_{I⊗H} − (2/|V×W|) ∑ D(p) D(μ p)` with `D` the drift of the internal step.
* **`FixedDegree.energy_zigzag_witness`**: the path witness has zig-zag energy exactly
  `2 − 1/Q − 2/(nQ)`, and **`FixedDegree.zigzag_lower_sharp`** is the resulting lower bound.
-/
import C2Core.PathRouting
import C2Core.FixedDegreeObstruction

namespace C2Core

open Finset

/-! ### The sharp load -/

/-- `∑_{i<a} (c − i) = ac − a(a − 1)/2`. -/
theorem sum_sub_range (a : ℕ) (c : ℝ) :
    ∑ i ∈ range a, (c - i) = a * c - a * (a - 1) / 2 := by
  induction a with
  | zero => simp
  | succ a ih => rw [sum_range_succ, ih]; push_cast; ring

/-- `∑_{i<a} ∑_{j<B} (a + j − i) = aB(a + B)/2`. -/
theorem sum_cross (a B : ℕ) :
    ∑ j ∈ range B, ∑ i ∈ range a, (((a : ℝ) + j) - i) = a * B * (a + B) / 2 := by
  induction B with
  | zero => simp
  | succ B ih => rw [sum_range_succ, ih, sum_sub_range]; push_cast; ring

/-- A sum over `Fin (a + B)` that vanishes on `[0, a)`, resp. on `[a, a + B)`. -/
theorem sum_fin_tail (a B : ℕ) (f : ℕ → ℝ) (h : ∀ i < a, f i = 0) :
    ∑ i : Fin (a + B), f i = ∑ i ∈ range B, f (a + i) := by
  have z : ∑ i ∈ range a, f i = 0 := sum_eq_zero fun i hi => h i (mem_range.1 hi)
  rw [Fin.sum_univ_eq_sum_range f, sum_range_add, z, zero_add]

theorem sum_fin_head (a B : ℕ) (f : ℕ → ℝ) (h : ∀ i, a ≤ i → f i = 0) :
    ∑ i : Fin (a + B), f i = ∑ i ∈ range a, f i := by
  have z : ∑ i ∈ range B, f (a + i) = 0 := sum_eq_zero fun i _ => h _ (Nat.le_add_right a i)
  rw [Fin.sum_univ_eq_sum_range f, sum_range_add, z, add_zero]

/-- Total length of the monotone walks across the cut `k | k + 1`. -/
theorem sum_cut {N : ℕ} (k : ℕ) (hk : k + 1 < N) :
    ∑ i : Fin N, ∑ j : Fin N, (if i.val ≤ k ∧ k < j.val then (j.val : ℝ) - i.val else 0) =
      (N : ℝ) * ((k + 1) * (N - k - 1)) / 2 := by
  obtain ⟨B, rfl⟩ : ∃ B, N = (k + 1) + B := ⟨N - (k + 1), by omega⟩
  have e : ∀ i : ℕ, ∑ j : Fin (k + 1 + B), (if i ≤ k ∧ k < j.val then (j.val : ℝ) - i else 0) =
      if i ≤ k then ∑ j ∈ range B, ((((k + 1 : ℕ) : ℝ) + j) - i) else 0 := by
    intro i
    rw [sum_fin_tail (k + 1) B (fun j => if i ≤ k ∧ k < j then (j : ℝ) - i else 0)
      fun j hj => if_neg (by omega)]
    by_cases hi : i ≤ k
    · rw [if_pos hi]
      refine sum_congr rfl fun j _ => ?_
      rw [if_pos ⟨hi, by omega⟩, Nat.cast_add]
    · rw [if_neg hi]
      exact sum_eq_zero fun j _ => if_neg fun h => hi h.1
  have e' : ∑ i ∈ range (k + 1),
      (if i ≤ k then ∑ j ∈ range B, ((((k + 1 : ℕ) : ℝ) + j) - i) else 0) =
      ∑ i ∈ range (k + 1), ∑ j ∈ range B, ((((k + 1 : ℕ) : ℝ) + j) - i) :=
    sum_congr rfl fun i hi => if_pos (Nat.lt_succ_iff.1 (mem_range.1 hi))
  calc _ = ∑ i : Fin (k + 1 + B),
        (if i.val ≤ k then ∑ j ∈ range B, ((((k + 1 : ℕ) : ℝ) + j) - i.val) else 0) :=
        sum_congr rfl fun i _ => e i.val
    _ = ∑ j ∈ range B, ∑ i ∈ range (k + 1), ((((k + 1 : ℕ) : ℝ) + j) - i) := by
        rw [sum_fin_head (k + 1) B
          (fun i => if i ≤ k then ∑ j ∈ range B, ((((k + 1 : ℕ) : ℝ) + j) - i) else 0)
          fun i hi => if_neg (by omega), e', sum_comm]
    _ = _ := by rw [sum_cross]; push_cast; ring

theorem monoWalk_up {i j k u : ℕ} (hk : k < gap i j) (h0 : monoWalk i j k = u)
    (h1 : monoWalk i j (k + 1) = u + 1) : i ≤ u ∧ u < j := by
  unfold monoWalk gap at *; split_ifs at * <;> omega

theorem monoWalk_down {i j k u : ℕ} (hk : k < gap i j) (h0 : monoWalk i j k = u + 1)
    (h1 : monoWalk i j (k + 1) = u) : j ≤ u ∧ u < i := by
  unfold monoWalk gap at *; split_ifs at * <;> omega

/-- The contribution of the walk `i → j` to the load of the arc `(u, v)`. -/
def arcLoad {N : ℕ} (i j u v : Fin N) : ℕ :=
  (monoRouting N).len i j * ∑ k ∈ range ((monoRouting N).len i j),
    if (monoRouting N).path i j (k + 1) = v ∧ (monoRouting N).path i j k = u then 1 else 0

theorem arcLoad_le {N : ℕ} (i j u v : Fin N) (h : u.val + 1 = v.val ∨ v.val + 1 = u.val) :
    arcLoad i j u v ≤ gap i j :=
  (Nat.mul_le_mul_left _ ((monoRouting_count N i j u v).trans_eq (if_pos h))).trans_eq
    (mul_one _)

theorem arcLoad_eq_zero {N : ℕ} {i j u v : Fin N}
    (h : ∀ k < gap i j, monoWalk i j k = u → monoWalk i j (k + 1) ≠ v) : arcLoad i j u v = 0 := by
  have hz : ∀ k ∈ range ((monoRouting N).len i j),
      (if (monoRouting N).path i j (k + 1) = v ∧ (monoRouting N).path i j k = u
        then 1 else 0 : ℕ) = 0 := fun k hk =>
    if_neg fun hvu => h k (mem_range.1 hk) (congrArg Fin.val hvu.2) (congrArg Fin.val hvu.1)
  rw [arcLoad, sum_eq_zero hz, mul_zero]

/-- A walk crossing the arc `u → u + 1` starts at or before `u` and ends after it. -/
theorem arcLoad_up {N : ℕ} (i j u v : Fin N) (huv : u.val + 1 = v.val) :
    (arcLoad i j u v : ℝ) ≤ if i.val ≤ u.val ∧ u.val < j.val then (j.val : ℝ) - i.val else 0 := by
  by_cases h : i.val ≤ u.val ∧ u.val < j.val
  · have hij : i.val ≤ j.val := by omega
    rw [if_pos h, ← Nat.cast_sub hij]
    refine Nat.cast_le.2 ((arcLoad_le i j u v (Or.inl huv)).trans_eq ?_)
    unfold gap; rw [if_pos hij]
  · rw [if_neg h, arcLoad_eq_zero fun k hk h0 h1 => h (monoWalk_up hk h0 (h1.trans huv.symm)),
      Nat.cast_zero]

/-- The same for `v + 1 → v`. -/
theorem arcLoad_down {N : ℕ} (i j u v : Fin N) (huv : v.val + 1 = u.val) :
    (arcLoad i j u v : ℝ) ≤ if j.val ≤ v.val ∧ v.val < i.val then (i.val : ℝ) - j.val else 0 := by
  by_cases h : j.val ≤ v.val ∧ v.val < i.val
  · have hij : j.val ≤ i.val := by omega
    rw [if_pos h, ← Nat.cast_sub hij]
    refine Nat.cast_le.2 ((arcLoad_le i j u v (Or.inr huv)).trans_eq ?_)
    unfold gap; rw [if_neg (by omega)]
  · rw [if_neg h, arcLoad_eq_zero fun k hk h0 h1 => h (monoWalk_down hk (h0.trans huv.symm) h1),
      Nat.cast_zero]

/-- `N (k + 1)(N − k − 1)/2 ≤ N ⌊N²/4⌋/2`. -/
theorem cut_le {N k : ℕ} (hk : k + 1 < N) :
    (N : ℝ) * ((k + 1) * (N - k - 1)) / 2 ≤ N * ((N ^ 2 / 4 : ℕ) : ℝ) / 2 := by
  obtain ⟨B, rfl⟩ : ∃ B, N = (k + 1) + B := ⟨N - (k + 1), by omega⟩
  have h : (k + 1) * B ≤ (k + 1 + B) ^ 2 / 4 := by
    rw [Nat.le_div_iff_mul_le (by norm_num)]
    zify
    nlinarith [sq_nonneg ((k : ℤ) + 1 - B)]
  have h' : ((k + 1 : ℝ) * B) ≤ (((k + 1 + B) ^ 2 / 4 : ℕ) : ℝ) := by exact_mod_cast h
  have e : (((k + 1 + B : ℕ) : ℝ) - k - 1) = B := by push_cast; ring
  rw [e]
  have := mul_le_mul_of_nonneg_left h' (Nat.cast_nonneg (α := ℝ) (k + 1 + B))
  linarith

/-- **Sharp loads**: at most `N ⌊N²/4⌋/2`, and zero off the arcs `i ↔ i + 1`. -/
theorem monoRouting_load_sharp (N : ℕ) (u v : Fin N) :
    ((monoRouting N).load u v : ℝ) ≤ (N * ((N ^ 2 / 4 : ℕ) : ℝ) / 2) *
      (if u.val + 1 = v.val ∨ v.val + 1 = u.val then 1 else 0) := by
  have hcast : ((monoRouting N).load u v : ℝ) =
      ∑ i : Fin N, ∑ j : Fin N, (arcLoad i j u v : ℝ) := by
    simp only [Routing.load, arcLoad, Nat.cast_sum]
  by_cases h : u.val + 1 = v.val ∨ v.val + 1 = u.val
  · rw [if_pos h, mul_one, hcast]
    rcases h with h | h
    · have hk : u.val + 1 < N := by have := v.isLt; omega
      exact (sum_le_sum fun i _ => sum_le_sum fun j _ => arcLoad_up i j u v h).trans
        ((sum_cut u.val hk).trans_le (cut_le hk))
    · have hk : v.val + 1 < N := by have := u.isLt; omega
      refine (sum_le_sum fun i _ => sum_le_sum fun j _ => arcLoad_down i j u v h).trans ?_
      rw [sum_comm]
      exact (sum_cut v.val hk).trans_le (cut_le hk)
  · have h0 := monoRouting_load_le N u v
    rw [if_neg h, mul_zero] at h0 ⊢
    exact h0

/-- **Paths certify, sharply.** A `b`-regular graph on `Fin N` with an arc each way between `i`
and `i + 1` has bound `b ⌊N²/4⌋/2` on every metric space. -/
theorem hasBound_of_path_sharp {N b : ℕ} (G : RegGraph N b) (hb : 0 < b)
    (hpath : ∀ u v : Fin N, u.val + 1 = v.val ∨ v.val + 1 = u.val → 1 ≤ G.A u v)
    (X : Type*) [MetricSpace X] : HasBound G.M X (b * ((N ^ 2 / 4 : ℕ) : ℝ) / 2) := by
  rcases Nat.eq_zero_or_pos N with rfl | hN
  · intro x; simp [varE, energy]
  have hN0 : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hN.ne'
  have hK : ∀ u v, ((monoRouting N).load u v : ℝ) ≤
      (N * ((N ^ 2 / 4 : ℕ) : ℝ) / 2) * G.A u v := fun u v =>
    (monoRouting_load_sharp N u v).trans <| mul_le_mul_of_nonneg_left (by
      split_ifs with h
      · exact_mod_cast hpath u v h
      · positivity) (by positivity)
  have h := hasBound_of_routing G hb (monoRouting N) hK X
  have e : (N * ((N ^ 2 / 4 : ℕ) : ℝ) / 2) * b / N = b * ((N ^ 2 / 4 : ℕ) : ℝ) / 2 := by
    rw [div_eq_iff hN0]; ring
  rwa [e] at h

namespace ReflectingPath

/-- The reflecting path has bound `d ⌊N²/4⌋/2` on every metric space. -/
theorem hasBound_sharp {N d : ℕ} (hN : 2 ≤ N) (hd : 2 ≤ d) (X : Type*) [MetricSpace X] :
    HasBound (graph N d hN hd).M X (d * ((N ^ 2 / 4 : ℕ) : ℝ) / 2) :=
  hasBound_of_path_sharp _ (by omega) (fun u v h => by
    rw [graph_A, adjacency]
    rcases h with h | h
    · rw [if_pos h]; exact (Nat.le_add_right 1 _).trans (Nat.le_add_right _ _)
    · rw [if_pos h]; exact (Nat.le_add_left 1 _).trans (Nat.le_add_right _ _)) X

/-- **Lower witness for the path**: `i ↦ i` forces every bound on `ℝ` to be at least
`d N (N + 1)/12`. -/
theorem lower {N d : ℕ} (hN : 2 ≤ N) (hd : 2 ≤ d) {γ : ℝ}
    (hγ : HasBound (graph N d hN hd).M ℝ γ) : (d : ℝ) * N * (N + 1) / 12 ≤ γ := by
  have hNR : (2 : ℝ) ≤ N := by exact_mod_cast hN
  have hdR : (2 : ℝ) ≤ d := by exact_mod_cast hd
  have hN0 : (N : ℝ) ≠ 0 := by positivity
  have hd0 : (d : ℝ) ≠ 0 := by positivity
  have hV : varE (fun i : Fin N => (0 : ℝ) + 1 * (i.val : ℝ)) = ((N : ℝ) ^ 2 - 1) / 6 := by
    rw [varE_real_moments (by rw [Fintype.card_fin]; omega)]
    simp only [zero_add, one_mul, sum_coord, sum_coord_sq, Fintype.card_fin]
    field_simp
    <;> ring
  have h := hγ fun i => (0 : ℝ) + 1 * (i.val : ℝ)
  rw [hV, energy_affine hN hd 0 1, one_pow, mul_one, mul_div_assoc',
    le_div_iff₀ (by positivity)] at h
  have hN1 : 0 < (N : ℝ) - 1 := by linarith
  refine le_of_mul_le_mul_right ?_ hN1
  nlinarith

end ReflectingPath

/-! ### The zig-zag energy of a matching-invariant map -/

section

variable {V W : Type*} [Fintype V] [DecidableEq V] [Fintype W] [DecidableEq W]

/-- Mean displacement of `x` in one internal step from `p`. -/
noncomputable def drift (H : Matrix W W ℝ) (x : V × W → ℝ) (p : V × W) : ℝ :=
  ∑ q, inner H p q * (x q - x p)

/-- **Zig-zag energy of a real map constant along the matching.** The two internal steps are
independent given the port between them, so only the product of their drifts correlates. -/
theorem energy_zigzag_of_invariant {H : Matrix W W ℝ} (hH : IsSymmStoch H)
    (μ : V × W ≃ V × W) (x : V × W → ℝ) (hx : ∀ p, x (μ p) = x p) :
    energy (zigzag H μ) x = 2 * energy (inner H) x -
      2 * (∑ p, drift H x p * drift H x (μ p)) / Fintype.card (V × W) := by
  have hI := inner_symmStoch (V := V) hH
  set e : V × W → ℝ := fun a => ∑ q, inner H a q * dist (x a) (x q) ^ 2 with he
  have hterm : ∀ a p q, inner H p a * inner H (μ a) q * dist (x p) (x q) ^ 2 =
      inner H a p * dist (x a) (x p) ^ 2 * inner H (μ a) q +
        inner H a p * (inner H (μ a) q * dist (x (μ a)) (x q) ^ 2) -
        2 * (inner H a p * (x p - x a) * (inner H (μ a) q * (x q - x (μ a)))) := by
    intro a p q
    simp only [Real.dist_eq, sq_abs]
    rw [hI.symm p a, hx a]; ring
  have ha : ∀ a, ∑ p, ∑ q, inner H p a * inner H (μ a) q * dist (x p) (x q) ^ 2 =
      e a + e (μ a) - 2 * (drift H x a * drift H x (μ a)) := by
    intro a
    calc _ = ∑ p, (inner H a p * dist (x a) (x p) ^ 2 + inner H a p * e (μ a) -
          2 * (inner H a p * (x p - x a) * drift H x (μ a))) := by
          refine sum_congr rfl fun p _ => ?_
          rw [sum_congr rfl fun q _ => hterm a p q, sum_sub_distrib, sum_add_distrib,
            ← mul_sum, hI.row, mul_one, ← mul_sum, ← mul_sum, ← mul_sum]
          rfl
      _ = _ := by
          rw [sum_sub_distrib, sum_add_distrib, ← sum_mul, hI.row, one_mul, ← mul_sum,
            ← sum_mul]
          rfl
  have hs : ∑ p, ∑ q, zigzag H μ p q * dist (x p) (x q) ^ 2 =
      2 * ∑ a, e a - 2 * ∑ a, drift H x a * drift H x (μ a) := by
    calc _ = ∑ p, ∑ q, ∑ a, inner H p a * inner H (μ a) q * dist (x p) (x q) ^ 2 := by
          simp only [zigzag_apply, sum_mul]
      _ = ∑ p, ∑ a, ∑ q, inner H p a * inner H (μ a) q * dist (x p) (x q) ^ 2 :=
          sum_congr rfl fun p _ => sum_comm
      _ = ∑ a, ∑ p, ∑ q, inner H p a * inner H (μ a) q * dist (x p) (x q) ^ 2 := sum_comm
      _ = ∑ a, (e a + e (μ a) - 2 * (drift H x a * drift H x (μ a))) :=
          sum_congr rfl fun a _ => ha a
      _ = _ := by
          rw [sum_sub_distrib, sum_add_distrib, Equiv.sum_comp μ e, ← mul_sum]; ring
  have hE : energy (inner H) x = (∑ a, e a) / Fintype.card (V × W) := rfl
  rw [hE, energy, hs]
  ring

end

/-! ### The path witness -/

namespace FixedDegree

open PathPortWitness

variable {n Q : ℕ}

/-- The drift of the witness: `±½` at the two ends of a cloud, zero inside. -/
theorem drift_witness (hQ : 2 ≤ Q) (p : Fin n × Fin Q) :
    drift (cloud Q hQ).M witness p =
      ((if p.2.val = 0 then 1 else 0) - (if p.2.val + 1 = Q then 1 else 0)) / 2 := by
  obtain ⟨u, a⟩ := p
  have hterm : ∀ b : Fin Q, (cloud Q hQ).M a b * ((b.val : ℝ) - a.val) =
      (((if a.val + 1 = b.val then 1 else 0 : ℕ) : ℝ) -
        ((if b.val + 1 = a.val then 1 else 0 : ℕ) : ℝ)) / 2 := by
    intro b
    have hA : (cloud Q hQ).M a b = (ReflectingPath.adjacency Q 2 a b : ℝ) / 2 := by
      simp [cloud, RegGraph.M, ReflectingPath.graph_A]
    rw [hA, ReflectingPath.adjacency]
    by_cases h1 : a.val + 1 = b.val
    · have h2 : ¬ b.val + 1 = a.val := by omega
      have h3 : a ≠ b := fun h => by rw [h] at h1; omega
      have hb : (b.val : ℝ) = a.val + 1 := by exact_mod_cast h1.symm
      rw [if_pos h1, if_neg h2, if_neg h3, hb]; push_cast; ring
    · by_cases h2 : b.val + 1 = a.val
      · have h3 : a ≠ b := fun h => by rw [h] at h2; omega
        have hb : (a.val : ℝ) = b.val + 1 := by exact_mod_cast h2.symm
        rw [if_neg h1, if_pos h2, if_neg h3, hb]; push_cast; ring
      · by_cases h3 : a = b
        · subst h3; simp
        · simp [h1, h2, h3]
  calc drift (cloud Q hQ).M witness (u, a)
      = ∑ b : Fin Q, (cloud Q hQ).M a b * ((b.val : ℝ) - a.val) := by
        unfold drift
        rw [Fintype.sum_prod_type, sum_eq_single u]
        · refine sum_congr rfl fun b _ => ?_
          simp only [inner, witness, if_true]; ring
        · intro v _ hv
          exact sum_eq_zero fun b _ => by simp [inner, Ne.symm hv]
        · simp
    _ = (((if a.val + 1 < Q then 1 else 0 : ℕ) : ℝ) -
          ((if 0 < a.val then 1 else 0 : ℕ) : ℝ)) / 2 := by
        rw [sum_congr rfl fun b _ => hterm b, ← sum_div, sum_sub_distrib, ← Nat.cast_sum,
          ← Nat.cast_sum, ReflectingPath.sum_next, ReflectingPath.sum_prev]
    _ = _ := by
        have ha := a.isLt
        rcases Nat.eq_zero_or_pos a.val with h | h
        · simp [h, show 1 < Q by omega, show ¬ 1 = Q by omega]
        · by_cases h' : a.val + 1 = Q
          · simp [h, h', h.ne']
          · simp [h, h', h.ne', show a.val + 1 < Q by omega]

/-- Drifts at the two ends of a matching edge: opposite across clouds, equal at the two fixed
ports of the whole path. -/
theorem drift_mul_matching (hQ : 2 ≤ Q) (u : Fin n) (a : Fin Q) :
    drift (cloud Q hQ).M witness (u, a) * drift (cloud Q hQ).M witness (matching hQ (u, a)) =
      (if a.val = 0 then 1 else 0) * ((if u.val = 0 then 1 else 0) / 2 - 1 / 4) +
      (if a.val + 1 = Q then 1 else 0) * ((if u.val + 1 = n then 1 else 0) / 2 - 1 / 4) := by
  have hu := u.isLt
  have ha := a.isLt
  rw [matching_apply]
  by_cases hl : a.val = 0 ∧ 0 < u.val
  · rw [step_left hQ u a hl.1 hl.2, drift_witness, drift_witness]
    simp [hl.1, hl.2.ne', show Q - 1 ≠ 0 by omega, show ¬ Q ≤ 1 by omega, show Q - 1 + 1 = Q by omega,
      show ¬ 1 = Q by omega]
    <;> norm_num
  · by_cases hr : a.val + 1 = Q ∧ u.val + 1 < n
    · rw [step_right hQ u a hr.1 hr.2, drift_witness, drift_witness]
      simp [hr.1, hr.2.ne, show a.val ≠ 0 by omega, show ¬ 1 = Q by omega]
      <;> norm_num
    · rw [step_fixed hQ u a hl hr, drift_witness]
      by_cases h0 : a.val = 0
      · simp [h0, show u.val = 0 by omega, show ¬ 1 = Q by omega]
        <;> norm_num
      · by_cases h1 : a.val + 1 = Q
        · simp [h0, h1, show u.val + 1 = n by omega]
          <;> norm_num
        · simp [h0, h1]

theorem sum_drift_matching (hn : 2 ≤ n) (hQ : 2 ≤ Q) :
    ∑ p : Fin n × Fin Q, drift (cloud Q hQ).M witness p *
      drift (cloud Q hQ).M witness (matching hQ p) = 1 - (n : ℝ) / 2 := by
  simp only [Fintype.sum_prod_type, drift_mul_matching, sum_add_distrib, ← sum_mul,
    sum_first_port hQ, sum_last_port hQ, one_mul, sum_sub_distrib, ← sum_div,
    sum_first_port hn, sum_last_port hn, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
  ring

/-- **The exact zig-zag energy of the path witness**, `2 − 1/Q − 2/(nQ)`. -/
theorem energy_zigzag_witness (hn : 2 ≤ n) (hQ : 2 ≤ Q) :
    energy (zigzagProduct n hQ) witness = 2 - 1 / Q - 2 / (n * Q) := by
  have hn0 : (n : ℝ) ≠ 0 := Nat.cast_ne_zero.2 (by omega)
  have hQ0 : (Q : ℝ) ≠ 0 := Nat.cast_ne_zero.2 (by omega)
  rw [zigzagProduct, energy_zigzag_of_invariant ((cloud Q hQ).symmStoch (by omega)) _ _
    (witness_matching hQ), energy_inner_witness hn hQ, sum_drift_matching hn hQ,
    Fintype.card_prod, Fintype.card_fin, Fintype.card_fin, Nat.cast_mul]
  field_simp
  <;> ring

/-- **The sharp zig-zag lower bound**: the ratio `𝒱/ℰ` of the witness, for every `n, Q ≥ 2`. -/
theorem zigzag_lower_sharp (hn : 2 ≤ n) (hQ : 2 ≤ Q) {γ : ℝ}
    (hγ : HasBound (zigzagProduct n hQ) ℝ γ) :
    (n : ℝ) * Q * (Q - 1) * ((Q - 1) * n ^ 2 + 2) / (6 * (2 * n * Q - n - 2)) ≤ γ := by
  have hnR : (2 : ℝ) ≤ n := by exact_mod_cast hn
  have hQR : (2 : ℝ) ≤ Q := by exact_mod_cast hQ
  have hnQ : 0 < (n : ℝ) * Q := by positivity
  have hD : 0 < 2 * (n : ℝ) * Q - n - 2 := by
    nlinarith [mul_nonneg (show (0 : ℝ) ≤ n by linarith) (sub_nonneg.2 hQR)]
  have hE : (2 : ℝ) - 1 / Q - 2 / (n * Q) = (2 * n * Q - n - 2) / (n * Q) := by
    field_simp
    <;> ring
  have h := hγ witness
  rw [varE_witness hn hQ, energy_zigzag_witness hn hQ, hE, mul_div_assoc',
    le_div_iff₀ hnQ] at h
  rw [div_le_iff₀ (mul_pos (by norm_num) hD)]
  nlinarith

/-- The sharp lower bound for the literal degree-four zig-zag graph. -/
theorem zigzagRegGraph_lower_sharp (hn : 2 ≤ n) (hQ : 2 ≤ Q) {γ : ℝ}
    (hγ : HasBound (zigzagRegGraph n hQ).M ℝ γ) :
    (n : ℝ) * Q * (Q - 1) * ((Q - 1) * n ^ 2 + 2) / (6 * (2 * n * Q - n - 2)) ≤ γ :=
  zigzag_lower_sharp hn hQ ((zigzagRegGraph_bound_iff n hQ ℝ γ).1 hγ)

/-- Sharp input certificates for the family: `κ = Q⌊n²/4⌋/2`, `β = ⌊Q²/4⌋`. -/
theorem input_bounds_sharp (hn : 2 ≤ n) (hQ : 2 ≤ Q) (X : Type*) [MetricSpace X] :
    HasBound (ReflectingPath.graph n Q hn hQ).M X (Q * ((n ^ 2 / 4 : ℕ) : ℝ) / 2) ∧
      HasBound (cloud Q hQ).M X ((Q ^ 2 / 4 : ℕ) : ℝ) :=
  ⟨ReflectingPath.hasBound_sharp hn hQ X, by
    have h := ReflectingPath.hasBound_sharp hQ (le_refl 2) X
    rw [show ((2 : ℕ) : ℝ) * ((Q ^ 2 / 4 : ℕ) : ℝ) / 2 = ((Q ^ 2 / 4 : ℕ) : ℝ) by
      push_cast; ring] at h
    exact h⟩

/-- The finite certificate `n = 4, Q = 20` of `checks/small_cloud_obstruction.py`, now an
instance: inputs `40` and `100`, zig-zag witness `38760/77`. -/
theorem concrete_sharp (X : Type*) [MetricSpace X] :
    (HasBound (ReflectingPath.graph 4 20 (by decide) (by decide)).M X 40 ∧
      HasBound (cloud 20 (by decide)).M X 100) ∧
    ∀ γ, HasBound (zigzagRegGraph 4 (Q := 20) (by decide)).M ℝ γ → 38760 / 77 ≤ γ := by
  refine ⟨?_, fun γ h => ?_⟩
  · obtain ⟨h1, h2⟩ := input_bounds_sharp (n := 4) (Q := 20) (by decide) (by decide) X
    exact ⟨by convert h1 using 1; norm_num, by convert h2 using 1; norm_num⟩
  · have := zigzagRegGraph_lower_sharp (by decide) (by decide) h
    norm_num at this
    linarith

end FixedDegree

end C2Core
