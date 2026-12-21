/-
# Reflecting paths with exact integer adjacency

The degree-`d` reflecting path has one arc in each direction along each
consecutive pair and enough loops to make every row sum `d`.  The graph and
its Poincaré certificates are uniform in the number of vertices.  These are
input upper certificates for every metric target, distinct from real-valued
lower witnesses for a graph product.
-/
import C2Core.GraphCore

namespace C2Core.ReflectingPath

open Finset

def neighborCount {N : ℕ} (i : Fin N) : ℕ :=
  (if 0 < i.val then 1 else 0) + (if i.val + 1 < N then 1 else 0)

def adjacency (N d : ℕ) (i j : Fin N) : ℕ :=
  (if i.val + 1 = j.val then 1 else 0) +
  (if j.val + 1 = i.val then 1 else 0) +
  (if i = j then d - neighborCount i else 0)

theorem neighborCount_le_two {N : ℕ} (i : Fin N) : neighborCount i ≤ 2 := by
  unfold neighborCount
  split_ifs <;> omega

theorem adjacency_symm (N d : ℕ) (i j : Fin N) : adjacency N d i j = adjacency N d j i := by
  by_cases hij : i = j
  · subst j; rfl
  · simp [adjacency, hij, Ne.symm hij, Nat.add_comm]

theorem sum_next {N : ℕ} (i : Fin N) :
    (∑ j : Fin N, if i.val + 1 = j.val then 1 else 0 : ℕ) =
      if i.val + 1 < N then 1 else 0 := by
  by_cases hi : i.val + 1 < N
  · rw [if_pos hi]
    let j : Fin N := ⟨i.val + 1, hi⟩
    rw [sum_eq_single j]
    · simp [j]
    · intro k _ hkj
      rw [if_neg]
      intro hk
      apply hkj
      apply Fin.ext
      exact hk.symm
    · simp
  · rw [if_neg hi]
    apply sum_eq_zero
    intro j _
    rw [if_neg]
    omega

theorem sum_prev {N : ℕ} (i : Fin N) :
    (∑ j : Fin N, if j.val + 1 = i.val then 1 else 0 : ℕ) =
      if 0 < i.val then 1 else 0 := by
  by_cases hi : 0 < i.val
  · rw [if_pos hi]
    let j : Fin N := ⟨i.val - 1, by omega⟩
    rw [sum_eq_single j]
    · simp only [j]
      rw [if_pos (by omega)]
    · intro k _ hkj
      rw [if_neg]
      intro hk
      apply hkj
      apply Fin.ext
      dsimp [j]
      omega
    · simp
  · rw [if_neg hi]
    apply sum_eq_zero
    intro j _
    rw [if_neg]
    omega

theorem adjacency_row {N d : ℕ} (hd : 2 ≤ d) (i : Fin N) :
    ∑ j, adjacency N d i j = d := by
  simp only [adjacency, sum_add_distrib, sum_next, sum_prev,
    Finset.sum_ite_eq, Finset.mem_univ, if_true]
  have h := neighborCount_le_two i
  unfold neighborCount at h ⊢
  omega

/-- The integer reflecting path, with loops counted as one arc. -/
def graph (N d : ℕ) (_hN : 2 ≤ N) (hd : 2 ≤ d) : RegGraph N d where
  A := adjacency N d
  symm := adjacency_symm N d
  reg := adjacency_row hd

theorem graph_A (N d : ℕ) (hN : 2 ≤ N) (hd : 2 ≤ d) (i j : Fin N) :
    (graph N d hN hd).A i j = adjacency N d i j := rfl

theorem adjacency_diag (N d : ℕ) (i : Fin N) :
    adjacency N d i i = d - neighborCount i := by
  simp [adjacency]

theorem adjacency_offdiag (N d : ℕ) (i j : Fin N) (hij : i ≠ j) :
    adjacency N d i j =
      (if i.val + 1 = j.val then 1 else 0) +
      (if j.val + 1 = i.val then 1 else 0) := by
  simp [adjacency, hij]

def edgeLeft {N : ℕ} (k : Fin (N - 1)) : Fin N := ⟨k.val, by omega⟩

def edgeRight {N : ℕ} (k : Fin (N - 1)) : Fin N := ⟨k.val + 1, by omega⟩

noncomputable def edgeSum {N : ℕ} {X : Type*} [MetricSpace X] (x : Fin N → X) : ℝ :=
  ∑ k : Fin (N - 1), dist (x (edgeLeft k)) (x (edgeRight k)) ^ 2

theorem edgeSum_nonneg {N : ℕ} {X : Type*} [MetricSpace X] (x : Fin N → X) :
    0 ≤ edgeSum x := sum_nonneg fun _ _ => sq_nonneg _

private theorem sum_forward {m : ℕ} {X : Type*} [MetricSpace X]
    (x : Fin (m + 1) → X) :
    (∑ i, ∑ j, if i.val + 1 = j.val then dist (x i) (x j) ^ 2 else 0) =
      ∑ k : Fin m, dist (x k.castSucc) (x k.succ) ^ 2 := by
  rw [Fin.sum_univ_castSucc]
  have hlast : (∑ j : Fin (m + 1),
      if (Fin.last m).val + 1 = j.val then dist (x (Fin.last m)) (x j) ^ 2 else 0) = 0 := by
    apply sum_eq_zero
    intro j _
    rw [if_neg]
    simp only [Fin.val_last]
    omega
  rw [hlast, add_zero]
  apply sum_congr rfl
  intro k _
  rw [sum_eq_single k.succ]
  · simp
  · intro j _ hj
    rw [if_neg]
    intro h
    apply hj
    apply Fin.ext
    simpa using h.symm
  · simp

private theorem weighted_sum {m d : ℕ} {X : Type*} [MetricSpace X]
    (x : Fin (m + 1) → X) :
    (∑ i, ∑ j, (adjacency (m + 1) d i j : ℝ) * dist (x i) (x j) ^ 2) =
      2 * ∑ k : Fin m, dist (x k.castSucc) (x k.succ) ^ 2 := by
  have hs (i j : Fin (m + 1)) :
      (adjacency (m + 1) d i j : ℝ) * dist (x i) (x j) ^ 2 =
        (if i.val + 1 = j.val then dist (x i) (x j) ^ 2 else 0) +
        (if j.val + 1 = i.val then dist (x i) (x j) ^ 2 else 0) := by
    by_cases hij : i = j
    · subst j; simp [adjacency]
    · simp only [adjacency, if_neg hij, Nat.cast_add, Nat.cast_ite,
        Nat.cast_one, Nat.cast_zero, add_zero, add_mul, ite_mul, one_mul, zero_mul]
  simp_rw [hs, sum_add_distrib]
  rw [sum_forward x]
  have hr : (∑ i : Fin (m + 1), ∑ j : Fin (m + 1),
      if j.val + 1 = i.val then dist (x i) (x j) ^ 2 else 0) =
      ∑ k : Fin m, dist (x k.castSucc) (x k.succ) ^ 2 := by
    rw [sum_comm]
    simpa only [dist_comm] using sum_forward x
  rw [hr]
  ring

/-- Only the nonloop path edges contribute to the normalized energy. -/
theorem energy_graph {N d : ℕ} (hN : 2 ≤ N) (hd : 2 ≤ d)
    {X : Type*} [MetricSpace X] (x : Fin N → X) :
    energy (graph N d hN hd).M x = 2 * edgeSum x / ((d : ℝ) * N) := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (show N ≠ 0 by omega)
  simp only [energy, RegGraph.M, graph, Fintype.card_fin,
    div_mul_eq_mul_div, ← sum_div, div_div]
  rw [weighted_sum x]
  rfl

/-- An affine real coordinate has the same squared increment on every path edge. -/
theorem energy_affine {N d : ℕ} (hN : 2 ≤ N) (hd : 2 ≤ d) (a b : ℝ) :
    energy (graph N d hN hd).M (fun i => a + b * (i.val : ℝ)) =
      2 * ((N : ℝ) - 1) * b ^ 2 / ((d : ℝ) * N) := by
  rw [energy_graph hN hd]
  have hs (k : Fin (N - 1)) :
      dist (a + b * ((edgeLeft k).val : ℝ)) (a + b * ((edgeRight k).val : ℝ)) ^ 2 =
        b ^ 2 := by
    rw [Real.dist_eq, sq_abs]
    simp only [edgeLeft, edgeRight, Nat.cast_add, Nat.cast_one]
    ring
  simp only [edgeSum, hs, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
  rw [Nat.cast_sub (by omega : 1 ≤ N)]
  push_cast
  ring

private theorem dist_le_chain {X : Type*} [MetricSpace X] (m : ℕ)
    (x : Fin (m + 1) → X) (i j : Fin (m + 1)) :
    dist (x i) (x j) ≤ ∑ k : Fin m, dist (x k.castSucc) (x k.succ) := by
  induction m with
  | zero =>
    have hij : i = j := Fin.ext (by omega)
    simp [hij]
  | succ m ih =>
    let y : Fin (m + 1) → X := fun k => x k.castSucc
    let E : ℝ := ∑ k : Fin m, dist (y k.castSucc) (y k.succ)
    let e : ℝ := dist (x (Fin.last m).castSucc) (x (Fin.last (m + 1)))
    have he : 0 ≤ e := dist_nonneg
    have hsum : (∑ k : Fin (m + 1), dist (x k.castSucc) (x k.succ)) = E + e := by
      rw [Fin.sum_univ_castSucc]
      congr 1
    have hlast (k : Fin (m + 1)) :
        dist (x k.castSucc) (x (Fin.last (m + 1))) ≤ E + e := by
      calc dist (x k.castSucc) (x (Fin.last (m + 1)))
          ≤ dist (x k.castSucc) (x (Fin.last m).castSucc) + e := dist_triangle _ _ _
        _ ≤ E + e := add_le_add_right (ih y k (Fin.last m)) _
    rw [hsum]
    refine Fin.lastCases ?_ (fun i => ?_) i
    · refine Fin.lastCases ?_ (fun j => ?_) j
      · simp only [dist_self]
        exact add_nonneg (sum_nonneg fun _ _ => dist_nonneg) he
      · simpa only [dist_comm] using hlast j
    · refine Fin.lastCases ?_ (fun j => ?_) j
      · exact hlast i
      · exact (ih y i j).trans (le_add_of_nonneg_right he)

/-- Every pair distance is bounded by the total path energy times the number of edges. -/
theorem dist_sq_le_edgeSum {N : ℕ} (hN : 2 ≤ N)
    {X : Type*} [MetricSpace X] (x : Fin N → X) (i j : Fin N) :
    dist (x i) (x j) ^ 2 ≤ (N : ℝ) * edgeSum x := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (show N ≠ 0 by omega)
  have h := dist_le_chain m x i j
  have hsq : dist (x i) (x j) ^ 2 ≤
      (∑ k : Fin m, dist (x k.castSucc) (x k.succ)) ^ 2 := by gcongr
  have hc : (∑ k : Fin m, dist (x k.castSucc) (x k.succ)) ^ 2 ≤
      (m : ℝ) * ∑ k : Fin m, dist (x k.castSucc) (x k.succ) ^ 2 := by
    simpa only [card_univ, Fintype.card_fin] using
      (sq_sum_le_card_mul_sum_sq (s := (univ : Finset (Fin m)))
        (f := fun k => dist (x k.castSucc) (x k.succ)))
  have hE : edgeSum x = ∑ k : Fin m, dist (x k.castSucc) (x k.succ) ^ 2 := rfl
  rw [hE]
  refine hsq.trans (hc.trans ?_)
  gcongr
  exact_mod_cast Nat.le_succ m

/-- A deliberately simple all-map bound, sufficient for uniform counterexample inputs. -/
theorem varE_le_edgeSum {N : ℕ} (hN : 2 ≤ N)
    {X : Type*} [MetricSpace X] (x : Fin N → X) :
    varE x ≤ (N : ℝ) * edgeSum x := by
  have hN0 : 0 < (N : ℝ) := by exact_mod_cast (show 0 < N by omega)
  have hs : (∑ i, ∑ j, dist (x i) (x j) ^ 2) ≤
      (N : ℝ) ^ 2 * ((N : ℝ) * edgeSum x) := by
    calc (∑ i, ∑ j, dist (x i) (x j) ^ 2)
        ≤ ∑ i : Fin N, ∑ j : Fin N, (N : ℝ) * edgeSum x :=
          sum_le_sum fun i _ => sum_le_sum fun j _ => dist_sq_le_edgeSum hN x i j
      _ = (N : ℝ) ^ 2 * ((N : ℝ) * edgeSum x) := by simp; ring
  unfold varE
  rw [Fintype.card_fin, div_le_iff₀ (sq_pos_of_pos hN0)]
  nlinarith

/-- A path on `N` vertices regularized to degree `d` has all-metric bound `d N² / 2`. -/
theorem hasBound_half {N d : ℕ} (hN : 2 ≤ N) (hd : 2 ≤ d)
    (X : Type*) [MetricSpace X] :
    HasBound (graph N d hN hd).M X ((d : ℝ) * N ^ 2 / 2) := by
  intro x
  have hN0 : (N : ℝ) ≠ 0 := by exact_mod_cast (show N ≠ 0 by omega)
  have hd0 : (d : ℝ) ≠ 0 := by exact_mod_cast (show d ≠ 0 by omega)
  rw [energy_graph hN hd]
  have h := varE_le_edgeSum hN x
  convert h using 1
  field_simp [hN0, hd0]

/-- The looser `d N²` input certificate used for the base path. -/
theorem hasBound {N d : ℕ} (hN : 2 ≤ N) (hd : 2 ≤ d)
    (X : Type*) [MetricSpace X] :
    HasBound (graph N d hN hd).M X ((d : ℝ) * N ^ 2) := by
  intro x
  have h := hasBound_half hN hd X x
  have hE : 0 ≤ energy (graph N d hN hd).M x := by
    rw [energy_graph hN hd]
    exact div_nonneg (mul_nonneg (by norm_num) (edgeSum_nonneg x)) (by positivity)
  have hd0 : 0 ≤ (d : ℝ) * N ^ 2 := by positivity
  nlinarith [mul_nonneg hd0 hE]

/-- Degree two gives the cloud certificate `N²` without changing its degree. -/
theorem hasBound_two {N : ℕ} (hN : 2 ≤ N)
    (X : Type*) [MetricSpace X] :
    HasBound (graph N 2 hN (by omega)).M X ((N : ℝ) ^ 2) := by
  convert hasBound_half hN (show 2 ≤ 2 by omega) X using 1
  norm_num

end C2Core.ReflectingPath
