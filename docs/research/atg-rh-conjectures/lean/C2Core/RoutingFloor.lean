/-
# Routing certificates never qualify a cloud for `roundAmplifier`

`checks/cayley_search.py` certifies a cloud's bound by canonical paths (`hasBound_of_routing`):
`β = K h / Q`. `roundAmplifier` needs `3504 β ≤ 2τ` and room `Q ≥ 4τ (4h)^{2τ}`. These are
incompatible for **every** `h`-regular graph and **every** routing, whatever the group:

* `Routing.sum_load`: the loads add up to `∑_{i,j} len(i, j)²`.
* `Routing.arc_of_step`: a routing with `load ≤ K A` walks along arcs only.
* `reach`, `card_reach_le`, `path_mem_reach`: from one vertex, walks of length `k` end in at
  most `hᵏ` vertices (Moore bound), and every routed walk stays in these sets.
* **`routing_floor`**: with room, fewer than half the walks from a vertex are shorter than
  `2τ`, so `K h / Q ≥ 2τ²`, and `3504 · K h / Q > 2τ`.

So a computer search for clouds certified in every metric space cannot feed `roundAmplifier`,
for groups of any size: its clouds need a bound proved on the CAT(0) class itself.
-/
import C2Core.Routing

namespace C2Core

open Finset

variable {N b : ℕ}

/-! ### Loads add up to squared lengths -/

/-- Each walk of length `L` puts `L` on each of its `L` steps. -/
theorem Routing.sum_load (R : Routing N) :
    ∑ u, ∑ v, (R.load u v : ℝ) = ∑ i, ∑ j, (R.len i j : ℝ) ^ 2 := by
  have h1 : ∀ i j k, ∑ u, ∑ v,
      (if R.path i j (k + 1) = v ∧ R.path i j k = u then 1 else 0 : ℝ) = 1 := fun i j k => by
    simp only [ite_and, sum_ite_eq, mem_univ, if_true]
  calc ∑ u, ∑ v, (R.load u v : ℝ)
      = ∑ u, ∑ v, ∑ i, ∑ j, (R.len i j : ℝ) * ∑ k ∈ range (R.len i j),
          (if R.path i j (k + 1) = v ∧ R.path i j k = u then 1 else 0 : ℝ) := by
        simp only [Routing.load, Nat.cast_sum, Nat.cast_mul, Nat.cast_ite, Nat.cast_one,
          Nat.cast_zero]
    _ = ∑ i, ∑ j, ∑ u, ∑ v, (R.len i j : ℝ) * ∑ k ∈ range (R.len i j),
          (if R.path i j (k + 1) = v ∧ R.path i j k = u then 1 else 0 : ℝ) :=
        (sum_comm_pairs _).symm
    _ = ∑ i, ∑ j, (R.len i j : ℝ) ^ 2 := by
        refine sum_congr rfl fun i _ => sum_congr rfl fun j _ => ?_
        simp_rw [← mul_sum]
        have hk : ∑ u, ∑ v, ∑ k ∈ range (R.len i j),
            (if R.path i j (k + 1) = v ∧ R.path i j k = u then 1 else 0 : ℝ) = R.len i j :=
          calc _ = ∑ u, ∑ k ∈ range (R.len i j), ∑ v,
                (if R.path i j (k + 1) = v ∧ R.path i j k = u then 1 else 0 : ℝ) :=
                sum_congr rfl fun _ _ => sum_comm
            _ = ∑ k ∈ range (R.len i j), ∑ u, ∑ v,
                (if R.path i j (k + 1) = v ∧ R.path i j k = u then 1 else 0 : ℝ) := sum_comm
            _ = ∑ _k ∈ range (R.len i j), (1 : ℝ) := sum_congr rfl fun k _ => h1 i j k
            _ = R.len i j := by simp
        rw [hk, sq]

/-! ### Routed walks follow arcs, and arcs branch at most `b` ways -/

/-- A routing whose loads are dominated by the arcs only steps along arcs. -/
theorem Routing.arc_of_step (R : Routing N) (G : RegGraph N b) {K : ℝ}
    (hK : ∀ u v, (R.load u v : ℝ) ≤ K * G.A u v) {i j : Fin N} {k : ℕ} (hk : k < R.len i j) :
    G.A (R.path i j k) (R.path i j (k + 1)) ≠ 0 := by
  intro h0
  have hle : 1 ≤ R.load (R.path i j k) (R.path i j (k + 1)) := by
    unfold Routing.load
    have hin : 1 ≤ ∑ k' ∈ range (R.len i j), (if R.path i j (k' + 1) = R.path i j (k + 1) ∧
        R.path i j k' = R.path i j k then 1 else 0) := by
      have := single_le_sum (f := fun k' => if R.path i j (k' + 1) = R.path i j (k + 1) ∧
        R.path i j k' = R.path i j k then 1 else 0) (fun _ _ => Nat.zero_le _) (mem_range.2 hk)
      simpa using this
    have hij : 1 ≤ R.len i j * ∑ k' ∈ range (R.len i j), (if R.path i j (k' + 1) =
        R.path i j (k + 1) ∧ R.path i j k' = R.path i j k then 1 else 0) :=
      Nat.one_le_iff_ne_zero.2 (Nat.mul_ne_zero (by omega) (by omega))
    calc 1 ≤ R.len i j * ∑ k' ∈ range (R.len i j), (if R.path i j (k' + 1) =
          R.path i j (k + 1) ∧ R.path i j k' = R.path i j k then 1 else 0) := hij
      _ ≤ ∑ j', R.len i j' * ∑ k' ∈ range (R.len i j'), (if R.path i j' (k' + 1) =
          R.path i j (k + 1) ∧ R.path i j' k' = R.path i j k then 1 else 0) :=
        single_le_sum (f := fun j' => R.len i j' * ∑ k' ∈ range (R.len i j'),
          (if R.path i j' (k' + 1) = R.path i j (k + 1) ∧ R.path i j' k' = R.path i j k
            then 1 else 0)) (fun _ _ => Nat.zero_le _) (mem_univ j)
      _ ≤ ∑ i', ∑ j', R.len i' j' * ∑ k' ∈ range (R.len i' j'), (if R.path i' j' (k' + 1) =
          R.path i j (k + 1) ∧ R.path i' j' k' = R.path i j k then 1 else 0) :=
        single_le_sum (f := fun i' => ∑ j', R.len i' j' * ∑ k' ∈ range (R.len i' j'),
          (if R.path i' j' (k' + 1) = R.path i j (k + 1) ∧ R.path i' j' k' = R.path i j k
            then 1 else 0)) (fun _ _ => Nat.zero_le _) (mem_univ i)
  have := hK (R.path i j k) (R.path i j (k + 1))
  rw [h0, Nat.cast_zero, mul_zero] at this
  have h1 : (1 : ℝ) ≤ R.load (R.path i j k) (R.path i j (k + 1)) := by exact_mod_cast hle
  linarith

/-- Vertices reachable from `i` by arc-walks of length `k`. -/
def reach (G : RegGraph N b) (i : Fin N) : ℕ → Finset (Fin N)
  | 0 => {i}
  | k + 1 => (reach G i k).biUnion fun u => univ.filter fun v => G.A u v ≠ 0

/-- **Moore bound**: at most `bᵏ` endpoints. -/
theorem card_reach_le (G : RegGraph N b) (i : Fin N) : ∀ k, (reach G i k).card ≤ b ^ k
  | 0 => by simp [reach]
  | k + 1 => by
    have hdeg : ∀ u, (univ.filter fun v => G.A u v ≠ 0).card ≤ b := fun u => by
      calc (univ.filter fun v => G.A u v ≠ 0).card
          ≤ ∑ v ∈ univ.filter (fun v => G.A u v ≠ 0), G.A u v := by
            rw [card_eq_sum_ones]
            exact sum_le_sum fun v hv => Nat.one_le_iff_ne_zero.2 (mem_filter.1 hv).2
        _ ≤ ∑ v, G.A u v := sum_le_sum_of_subset (filter_subset _ _)
        _ = b := G.reg u
    calc (reach G i (k + 1)).card
        ≤ ∑ u ∈ reach G i k, (univ.filter fun v => G.A u v ≠ 0).card := card_biUnion_le
      _ ≤ ∑ _u ∈ reach G i k, b := sum_le_sum fun u _ => hdeg u
      _ = (reach G i k).card * b := by rw [sum_const, smul_eq_mul]
      _ ≤ b ^ k * b := Nat.mul_le_mul_right _ (card_reach_le G i k)
      _ = b ^ (k + 1) := (pow_succ b k).symm

theorem path_mem_reach (R : Routing N) (G : RegGraph N b) {K : ℝ}
    (hK : ∀ u v, (R.load u v : ℝ) ≤ K * G.A u v) (i j : Fin N) :
    ∀ k, k ≤ R.len i j → R.path i j k ∈ reach G i k
  | 0, _ => by simp [reach, R.start]
  | k + 1, hk => by
    simp only [reach, mem_biUnion, mem_filter, mem_univ, true_and]
    exact ⟨R.path i j k, path_mem_reach R G hK i j k (by omega),
      R.arc_of_step G hK (by omega)⟩

/-! ### The floor -/

/-- Few short walks: from each vertex, fewer than `r bʳ` routed walks have length `< r`. -/
theorem card_short_le (R : Routing N) (G : RegGraph N b) (hb : 0 < b) {K : ℝ}
    (hK : ∀ u v, (R.load u v : ℝ) ≤ K * G.A u v) (i : Fin N) (r : ℕ) :
    (univ.filter fun j => R.len i j < r).card ≤ r * b ^ r := by
  have hsub : (univ.filter fun j => R.len i j < r) ⊆ (range r).biUnion (reach G i) := by
    intro j hj
    have hlt := (mem_filter.1 hj).2
    have := path_mem_reach R G hK i j (R.len i j) le_rfl
    rw [R.stop] at this
    exact mem_biUnion.2 ⟨R.len i j, mem_range.2 hlt, this⟩
  calc _ ≤ ((range r).biUnion (reach G i)).card := card_le_card hsub
    _ ≤ ∑ k ∈ range r, (reach G i k).card := card_biUnion_le
    _ ≤ ∑ _k ∈ range r, b ^ r := sum_le_sum fun k hk =>
        (card_reach_le G i k).trans (Nat.pow_le_pow_right hb (mem_range.1 hk).le)
    _ = r * b ^ r := by rw [sum_const, card_range, smul_eq_mul]

/-- **No routing certificate qualifies a cloud for `roundAmplifier`.** If `H` is `h`-regular on
`Q ≥ 4τ (4h)^{2τ}` vertices and a routing has `load ≤ K A`, its bound `K h / Q` is at least
`2τ²`, so `3504 β ≤ 2τ` fails. -/
theorem routing_floor {h Q τ : ℕ} (H : RegGraph Q h) (hh : 0 < h) (R : Routing Q) {K : ℝ}
    (hK : ∀ u v, (R.load u v : ℝ) ≤ K * H.A u v) (hτ : 0 < τ)
    (hQ : 2 * (2 * τ * (2 * (2 * h)) ^ (2 * τ)) ≤ Q) :
    2 * (τ : ℝ) ^ 2 ≤ K * h / Q ∧ (2 * τ : ℝ) < 3504 * (K * h / Q) := by
  set m := 2 * τ * h ^ (2 * τ) with hm
  -- room: twice the short walks fit
  have hroom : 2 * m ≤ Q := by
    have h4 : h ^ (2 * τ) ≤ (2 * (2 * h)) ^ (2 * τ) := Nat.pow_le_pow_left (by omega) _
    calc 2 * m = 2 * (2 * τ * h ^ (2 * τ)) := by rw [hm]
      _ ≤ 2 * (2 * τ * (2 * (2 * h)) ^ (2 * τ)) := by gcongr
      _ ≤ Q := hQ
  have hQ0 : 0 < Q := by
    have : 0 < m := Nat.mul_pos (by omega) (pow_pos hh _)
    omega
  have hQR : (0 : ℝ) < Q := Nat.cast_pos.2 hQ0
  -- each row: at least `Q - m ≥ Q/2` walks of length `≥ 2τ`
  have hrow : ∀ i, (Q : ℝ) / 2 * (2 * τ) ^ 2 ≤ ∑ j, (R.len i j : ℝ) ^ 2 := fun i => by
    have hshort := card_short_le R H hh hK i (2 * τ)
    rw [← hm] at hshort
    have hsplit := filter_card_add_filter_neg_card_eq_card (s := (univ : Finset (Fin Q)))
      (fun j => R.len i j < 2 * τ)
    rw [card_univ, Fintype.card_fin] at hsplit
    set L := univ.filter fun j => ¬ R.len i j < 2 * τ
    have hL : (Q : ℝ) / 2 ≤ L.card := by
      have : Q ≤ 2 * L.card := by omega
      have : (Q : ℝ) ≤ 2 * L.card := by exact_mod_cast this
      linarith
    calc (Q : ℝ) / 2 * (2 * τ) ^ 2 ≤ L.card * (2 * τ) ^ 2 :=
          mul_le_mul_of_nonneg_right hL (sq_nonneg _)
      _ = ∑ _j ∈ L, (2 * (τ : ℝ)) ^ 2 := by rw [sum_const, nsmul_eq_mul]
      _ ≤ ∑ j ∈ L, (R.len i j : ℝ) ^ 2 := sum_le_sum fun j hj => by
          have h2 : 2 * τ ≤ R.len i j := not_lt.1 (mem_filter.1 hj).2
          have h3 : 2 * (τ : ℝ) ≤ R.len i j := by exact_mod_cast h2
          gcongr
      _ ≤ ∑ j, (R.len i j : ℝ) ^ 2 :=
          sum_le_sum_of_subset_of_nonneg (filter_subset _ _) fun _ _ _ => sq_nonneg _
  -- total: `K Q h ≥ ∑ load = ∑ len² ≥ Q²(2τ)²/2`
  have hA : ∑ u, ∑ v, (H.A u v : ℝ) = Q * h := by
    have hr : ∀ u, ∑ v, (H.A u v : ℝ) = h := fun u => by exact_mod_cast H.reg u
    simp only [hr, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
  have htot : (Q : ℝ) * ((Q : ℝ) / 2 * (2 * τ) ^ 2) ≤ K * (Q * h) := by
    calc (Q : ℝ) * ((Q : ℝ) / 2 * (2 * τ) ^ 2) = ∑ _i : Fin Q, (Q : ℝ) / 2 * (2 * τ) ^ 2 := by
          rw [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
      _ ≤ ∑ i, ∑ j, (R.len i j : ℝ) ^ 2 := sum_le_sum fun i _ => hrow i
      _ = ∑ u, ∑ v, (R.load u v : ℝ) := R.sum_load.symm
      _ ≤ ∑ u, ∑ v, K * (H.A u v : ℝ) := sum_le_sum fun u _ => sum_le_sum fun v _ => hK u v
      _ = K * (Q * h) := by rw [← hA, mul_sum]; simp_rw [mul_sum]
  have hfl : 2 * (τ : ℝ) ^ 2 ≤ K * h / Q := by
    rw [le_div_iff₀ hQR]
    nlinarith
  refine ⟨hfl, ?_⟩
  have hτR : (1 : ℝ) ≤ τ := by exact_mod_cast hτ
  nlinarith

end C2Core
