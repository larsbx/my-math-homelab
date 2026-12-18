/-
# C2-NOTE Theorem A: the assembly

From Lemma 3.4's gap, Lemmas 4.1, 4.2 and 5.2 give one expander sequence for a class of
complete CAT(0) spaces. Lemma 3.4 itself (an ultralimit argument) enters as the hypothesis
`hgap`; everything else is proved.

* `exists_class_pairs`: pairs of classes `m` and `1` exist in `𝔽₂^{m+m}`, so `hgap` is not
  vacuous for want of pairs.
* `exists_scale`: a scale `j` with `16·5184·C′αʲ ≤ mʲ` and `8·5184 ≤ mʲ`, from `α < m`.
* `iterGraph`: `Γ₀ = ` one vertex, `Γ_{k+1} = ` Lemma 5.2 applied to `Γ_k` and the cloud `H`.
* `theoremA`: `IsExpanderSeq 𝒳`, degree `2h`, sizes `Qᵏ`, bound `5292·β` for all `k`.

**Review:** the constants (`t = 2τ ≥ 5184·β`, `Γ* = 5292·β`) are those of `lemma52`'s
bound `54β(1 + 48(1 + γ/2τ))`; the note's Theorem A states only that some uniform bound
exists, so no constant here needs to match the note.
-/
import C2Core.VertexLaw
import C2Core.Rounding
import C2Core.Lemma52

namespace C2Core

open Finset Filter Topology

universe u

/-! ### Monotonicity and the one-vertex graph -/

theorem RegGraph.energy_nonneg {N b : ℕ} (G : RegGraph N b) {X : Type*} [MetricSpace X]
    (x : Fin N → X) : 0 ≤ energy G.M x := by
  unfold energy RegGraph.M
  positivity

theorem RegGraph.mono {N b : ℕ} {G : RegGraph N b} {X : Type*} [MetricSpace X] {γ γ' : ℝ}
    (h : HasBound G.M X γ) (hγ : γ ≤ γ') : HasBound G.M X γ' := fun x =>
  (h x).trans (mul_le_mul_of_nonneg_right hγ (G.energy_nonneg x))

/-- One vertex carrying `b` loops. -/
def pointGraph (b : ℕ) : RegGraph 1 b where
  A _ _ := b
  symm _ _ := rfl
  reg _ := by simp

theorem pointGraph_bound (b : ℕ) (X : Type*) [MetricSpace X] :
    HasBound (pointGraph b).M X 0 := fun x => by
  have : varE x = 0 := by
    unfold varE
    simp
  rw [this, zero_mul]

theorem B_nonneg {n : ℕ} {X : Type*} [MetricSpace X] (f : Sub n → X) (x : Pair n) :
    0 ≤ B f x := by
  unfold B sqd
  positivity

/-! ### Non-vacuity: coordinate pairs of classes `m` and `1` -/

theorem exists_class_pairs {m : ℕ} (hm : 1 ≤ m) :
    ∃ xm x1 : Pair (m + m), ClassR m m xm ∧ ClassR m 1 x1 := by
  classical
  set P : Finset (Fin (m + m)) := univ.map (Fin.castAddEmb m)
  set R : Finset (Fin (m + m)) := univ.map (Fin.natAddEmb m)
  set o : Fin (m + m) := Fin.natAdd m ⟨0, hm⟩
  set z : Fin (m + m) := Fin.castAdd m ⟨0, hm⟩
  have hP : P.card = m := by simp [P]
  have hR : R.card = m := by simp [R]
  have hoP : o ∉ P := by simp [P, o, Fin.ext_iff]; intro x; omega
  have hzP : z ∈ P := Finset.mem_map.2 ⟨⟨0, hm⟩, mem_univ _, rfl⟩
  have hPR : Disjoint P R := by
    rw [Finset.disjoint_left]
    intro a ha hb
    simp only [P, R, Finset.mem_map, mem_univ, true_and] at ha hb
    obtain ⟨i, rfl⟩ := ha
    obtain ⟨k, hk⟩ := hb
    have := congrArg Fin.val hk
    simp at this
    omega
  refine ⟨(coordSub P, coordSub R), (coordSub P, coordSub (insert o (P.erase z))),
    classR_coord hP hR ?_, classR_coord hP ?_ ?_⟩
  · rw [card_union_of_disjoint hPR, hP, hR]
  · rw [card_insert_of_notMem (fun h => hoP (mem_of_mem_erase h)), card_erase_of_mem hzP, hP]
    omega
  · have : P ∪ insert o (P.erase z) = insert o P := by
      ext a
      simp only [mem_union, mem_insert, mem_erase]
      by_cases ha : a = z <;> by_cases hb : a = o <;> simp_all
    rw [this, card_insert_of_notMem hoP, hP]

/-! ### The scale `j` -/

theorem exists_scale {m : ℕ} {α C : ℝ} (hα : 1 < α) (hαm : α < m) (hC : 0 < C) :
    ∃ j : ℕ, 16 * 5184 * C * α ^ j ≤ (m : ℝ) ^ j ∧ 8 * 5184 ≤ (m : ℝ) ^ j := by
  have hm : (1 : ℝ) < m := hα.trans hαm
  have hm0 : (0 : ℝ) < m := by linarith
  have hr0 : 0 ≤ α / m := by positivity
  have hr1 : α / m < 1 := (div_lt_one hm0).2 hαm
  have hK : (0 : ℝ) < 1 / (16 * 5184 * C) := by positivity
  obtain ⟨j, hj1, hj2⟩ :=
    (((tendsto_pow_atTop_nhds_zero_of_lt_one hr0 hr1).eventually (gt_mem_nhds hK)).and
      ((tendsto_pow_atTop_atTop_of_one_lt hm).eventually_ge_atTop (8 * 5184))).exists
  refine ⟨j, ?_, hj2⟩
  have hmj : (0 : ℝ) < (m : ℝ) ^ j := by positivity
  rw [div_pow, div_lt_div_iff₀ hmj (by positivity)] at hj1
  nlinarith

/-! ### Iterating Lemma 5.2 -/

/-- `Γ₀` is one vertex; `Γ_{k+1} = step Γ_k`. -/
noncomputable def iterGraph {b Q : ℕ} (step : ∀ n, RegGraph n b → RegGraph (n * Q) b) :
    ∀ k, RegGraph (Q ^ k) b
  | 0 => pointGraph b
  | k + 1 => step _ (iterGraph step k)

theorem iterGraph_bound (𝒳 : SpaceClass.{u}) {b Q : ℕ}
    (step : ∀ n, RegGraph n b → RegGraph (n * Q) b) {Γ : ℝ} (hΓ : 0 ≤ Γ)
    (hstep : ∀ n (G : RegGraph n b), BoundOn G.M 𝒳 Γ → BoundOn (step n G).M 𝒳 Γ) :
    ∀ k, BoundOn (iterGraph step k).M 𝒳 Γ
  | 0 => fun X _ _ => RegGraph.mono (pointGraph_bound b X) hΓ
  | k + 1 => hstep _ _ (iterGraph_bound 𝒳 step hΓ hstep k)

/-- Lemma 5.2's bound is a contraction once `t ≥ 5184β`: it maps `5292β` into itself. -/
theorem lemma52_fixed {β t : ℝ} (hβ : 0 ≤ β) (ht : 5184 * β ≤ t) (ht0 : 0 < t) :
    54 * β * (1 + 48 * (1 + 5292 * β / t)) ≤ 5292 * β := by
  have hu : 48 * (5292 * β / t) ≤ 49 := by
    rw [← mul_div_assoc, div_le_iff₀ ht0]
    nlinarith
  nlinarith

/-! ### Theorem A -/

/-- **Theorem A** (from Lemma 3.4's gap). If on a class of complete CAT(0) spaces the gap
`B_m ≤ κ·B₁` holds with `κ < m` for one pair of each class, then the class has an expander
sequence. -/
theorem theoremA (𝒳 : SpaceClass.{u})
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X)
    {n m : ℕ} (hm : 1 < m) {κ : ℝ} (hκm : κ < m) {xm x1 : Pair n}
    (hxm : ClassR m m xm) (hx1 : ClassR m 1 x1)
    (hgap : ∀ (X : Type u) [MetricSpace X], 𝒳 X → ∀ f : Sub n → X, B f xm ≤ κ * B f x1) :
    IsExpanderSeq 𝒳 := by
  -- the gap with `κ' = max κ 1 ≥ 1`
  set κ' := max κ 1
  have hκ'1 : 1 ≤ κ' := le_max_right _ _
  have hκ'm : κ' < m := max_lt hκm (by exact_mod_cast hm)
  have hgap' : ∀ (X : Type u) [MetricSpace X], 𝒳 X → ∀ f : Sub n → X,
      B f xm ≤ κ' * B f x1 := fun X _ hX f =>
    (hgap X hX f).trans (mul_le_mul_of_nonneg_right (le_max_left _ _) (B_nonneg f x1))
  -- `ε` with `α = κ'(1+ε) = (m+κ')/2 ∈ (1, m)`
  set ε := ((m : ℝ) - κ') / (2 * κ')
  have hε : 0 < ε := div_pos (by linarith) (by linarith)
  have hα : κ' * (1 + ε) = ((m : ℝ) + κ') / 2 := by
    simp only [ε]; field_simp; ring
  have hα1 : 1 < κ' * (1 + ε) := by rw [hα]; linarith
  have hαm : κ' * (1 + ε) < m := by rw [hα]; linarith
  set C := 1 + κ' * (1 + 1 / ε) / (κ' * (1 + ε) - 1)
  have hC : 0 < C := by
    have : 0 ≤ κ' * (1 + 1 / ε) / (κ' * (1 + ε) - 1) :=
      div_nonneg (by positivity) (by linarith)
    linarith
  -- the scale `j`, and `N = mʲ`
  obtain ⟨j, hj1, hj2⟩ := exists_scale hα1 hαm hC
  set N := m ^ j with hNdef
  have hNr : ((N : ℕ) : ℝ) = (m : ℝ) ^ j := by simp [N]
  have hN8 : 2 ^ 3 ≤ N := by
    have : (8 : ℝ) ≤ N := by rw [hNr]; linarith
    norm_num; exact_mod_cast this
  -- `τ = 2^q` with `2^{q+3} ≤ N < 2^{q+4}`
  have hlog : 3 ≤ Nat.log 2 N := Nat.le_log_of_pow_le one_lt_two hN8
  set q := Nat.log 2 N - 3
  have hq : q + 3 = Nat.log 2 N := by omega
  have hNle : 2 ^ (q + 3) ≤ N := hq ▸ Nat.pow_log_le_self 2 (by omega)
  have hNlt : N < 2 ^ (q + 4) := by
    have := Nat.lt_pow_succ_log_self one_lt_two N
    rwa [← hq] at this
  -- the cloud: Lemma 4.1 at scale `j`, rounded by Lemma 4.2
  set a := Fintype.card (GL (Fin n) (ZMod 2))
  obtain ⟨L, hL⟩ : ∃ L, 3 * a ≤ 2 ^ L := ⟨3 * a, Nat.lt_two_pow_self.le⟩
  set d := q + j * L + 4
  set e := d + j * L + 1
  obtain ⟨M, hMs, hMr, hMb⟩ :=
    lemma41_of_gap 𝒳 (d := d) hm.le (by omega) (by linarith) hε hxm hx1 hgap' j
  have hs : 2 * ((3 * a) ^ j * 2 ^ d) ≤ 2 ^ e :=
    calc 2 * ((3 * a) ^ j * 2 ^ d) ≤ 2 * ((2 ^ L) ^ j * 2 ^ d) := by gcongr
      _ = 2 ^ e := by rw [← pow_mul]; simp only [e]; ring
  set H := roundGraph hMs hMr hs
  set β := max 1 (2 * gam κ' ε j)
  have hβ1 : 1 ≤ β := le_max_left _ _
  have hHb : ∀ (X : Type u) [MetricSpace X], 𝒳 X → HasBound H.M X β := fun X _ hX =>
    RegGraph.mono (round_bound hMs hMr hs (by positivity) (gam_nonneg (by linarith) hε j)
      (hMb X hX)) (le_max_right _ _)
  -- `t = 2τ ≥ 5184·β`
  have ht : 5184 * β ≤ 2 * ((2 ^ q : ℕ) : ℝ) := by
    have hg := gam_le (by linarith) hε hα1 j
    have hlt : (N : ℝ) < 2 ^ (q + 4) := by exact_mod_cast hNlt
    have h8 : (2 : ℝ) ^ (q + 4) = 8 * (2 * 2 ^ q) := by ring
    push_cast
    rw [mul_max_of_nonneg _ _ (by norm_num : (0 : ℝ) ≤ 5184)]
    refine max_le (by nlinarith) ?_
    nlinarith
  -- divisibility for Lemma 5.2
  have hdiv : 2 * 2 ^ q * (2 * (2 * 2 ^ e)) ^ (2 * 2 ^ q) ∣ (2 ^ d) ^ N := by
    have h1 : 2 * 2 ^ q * (2 * (2 * 2 ^ e)) ^ (2 * 2 ^ q)
        = 2 ^ (q + 1 + (e + 2) * 2 ^ (q + 1)) := by
      rw [show 2 * (2 * 2 ^ e) = 2 ^ (e + 2) by ring, ← pow_mul,
        show 2 * 2 ^ q = 2 ^ (q + 1) by ring, ← pow_add]
    rw [h1, ← pow_mul]
    apply Nat.pow_dvd_pow
    have h2 : (e + 2) * 2 ^ (q + 1) ≤ 2 * d * 2 ^ (q + 1) :=
      Nat.mul_le_mul_right _ (by omega)
    have h3 : 2 ^ (q + 3) = 4 * 2 ^ (q + 1) := by ring
    have h4 : 1 ≤ 2 ^ (q + 1) := Nat.one_le_two_pow
    have hdP : d ≤ d * 2 ^ (q + 1) := Nat.le_mul_of_pos_right _ h4
    have hqd : q + 1 ≤ d := by omega
    calc q + 1 + (e + 2) * 2 ^ (q + 1) ≤ d * 2 ^ (q + 3) := by rw [h3]; nlinarith
      _ ≤ d * N := Nat.mul_le_mul_left _ hNle
  have hQ1 : 1 < (2 ^ d) ^ N := Nat.one_lt_pow (by omega) (Nat.one_lt_two_pow (by omega))
  -- iterate
  have h52 := fun n' (G : RegGraph n' (2 * 2 ^ e)) =>
    lemma52 (by positivity) (by positivity) (by omega) hdiv G H
  let step : ∀ n', RegGraph n' (2 * 2 ^ e) → RegGraph (n' * (2 ^ d) ^ N) (2 * 2 ^ e) :=
    fun n' G => (h52 n' G).choose
  refine ⟨2 * 2 ^ e, fun k => ((2 ^ d) ^ N) ^ k, iterGraph step, 5292 * β, by positivity,
    Nat.tendsto_pow_atTop_atTop_of_one_lt hQ1,
    iterGraph_bound 𝒳 step (by positivity) fun n' G hG X _ hX => ?_⟩
  obtain ⟨hc, hcomp⟩ := h𝒳 X hX
  exact RegGraph.mono ((h52 n' G).choose_spec X hc hcomp (by positivity) hβ1 (hG X hX) (hHb X hX))
    (by have := lemma52_fixed (by linarith) ht (by positivity); push_cast at this ⊢; linarith)

/-- **C₂ from the gap.** Lemma 3.4's gap on the Jung class, for one pair of each class in
`𝔽₂^{m+m}`, gives `JungC2`. What remains of C₂ is exactly this hypothesis. -/
theorem jungC2_of_gap {m : ℕ} (hm : 1 < m) {κ : ℝ} (hκm : κ < m) {xm x1 : Pair (m + m)}
    (hxm : ClassR m m xm) (hx1 : ClassR m 1 x1)
    (hgap : ∀ (X : Type u) [MetricSpace X], JungCAT0.{u} 2 X → ∀ f : Sub (m + m) → X,
      B f xm ≤ κ * B f x1) : JungC2.{u} :=
  theoremA _ (fun _ _ hX => ⟨hX.1, hX.2.1⟩) hm hκm hxm hx1 hgap

end C2Core
