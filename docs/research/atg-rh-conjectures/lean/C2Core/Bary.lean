/-
# C2-NOTE (P2): barycentres in complete CAT(0) spaces [Stu03]

For probability weights `w` on finitely many points `yᵢ`, `F(z) = ∑ wᵢ d(z, yᵢ)²` has a
minimiser `b` (`CAT0.exists_min`), unique (`CAT0.min_unique`), and for every `z`

  `F(z) ≥ d(z, b)² + F(b)`  (`CAT0.variance`),

which is (P2). Proof: (P1) in its general form (`CAT0.stewart`), summed with the weights,
makes `F` uniformly convex along geodesics (`Fw_stewart`); so a minimising sequence is
Cauchy and, `X` being complete, converges to a minimiser. Comparing `F` along the geodesic
from `b` towards `z` with a small step gives the variance inequality.
-/
import C2Core.Flat

namespace C2Core

open Filter Topology Set

variable {X : Type*} [MetricSpace X] {ι : Type*} [Fintype ι]

/-- Probability weights. -/
structure IsProb (w : ι → ℝ) : Prop where
  nonneg : ∀ i, 0 ≤ w i
  sum : ∑ i, w i = 1

/-- `F(z) = ∑ wᵢ d(z, yᵢ)²`. -/
noncomputable def Fw (w : ι → ℝ) (y : ι → X) (z : X) : ℝ := ∑ i, w i * dist z (y i) ^ 2

theorem Fw_nonneg {w : ι → ℝ} (hw : IsProb w) (y : ι → X) (z : X) : 0 ≤ Fw w y z :=
  Finset.sum_nonneg fun i _ => mul_nonneg (hw.nonneg i) (sq_nonneg _)

theorem continuous_Fw (w : ι → ℝ) (y : ι → X) : Continuous (Fw w y) := by
  unfold Fw
  fun_prop

namespace CAT0

variable (hX : CAT0 X) {w : ι → ℝ} (hw : IsProb w) (y : ι → X)
include hX hw

/-- (P1) in its general form, with weights. -/
theorem Fw_stewart {a b : X} {β : ℝ → X} (hβ : IsGeod a b β) {s : ℝ} (hs : 0 ≤ s)
    (hs' : s ≤ dist a b) :
    Fw w y (β s) ≤ (1 - s / dist a b) * Fw w y a + s / dist a b * Fw w y b -
      s / dist a b * (1 - s / dist a b) * dist a b ^ 2 := by
  set t := s / dist a b
  calc Fw w y (β s) = ∑ i, w i * dist (y i) (β s) ^ 2 := by simp only [Fw, dist_comm]
    _ ≤ ∑ i, w i * ((1 - t) * dist (y i) a ^ 2 + t * dist (y i) b ^ 2 -
          t * (1 - t) * dist a b ^ 2) :=
        Finset.sum_le_sum fun i _ =>
          mul_le_mul_of_nonneg_left (hX.stewart hβ (y i) hs hs') (hw.nonneg i)
    _ = (1 - t) * (∑ i, w i * dist a (y i) ^ 2) + t * (∑ i, w i * dist b (y i) ^ 2) -
          t * (1 - t) * dist a b ^ 2 * ∑ i, w i := by
        rw [Finset.mul_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib,
          ← Finset.sum_sub_distrib]
        exact Finset.sum_congr rfl fun i _ => by rw [dist_comm (y i) a, dist_comm (y i) b]; ring
    _ = _ := by rw [hw.sum, mul_one]; rfl

/-- Uniform convexity at the midpoint. -/
theorem Fw_mid (a b : X) :
    Fw w y (hX.mid a b) ≤ (Fw w y a + Fw w y b) / 2 - dist a b ^ 2 / 4 := by
  rcases eq_or_ne a b with rfl | hab
  · have h0 := hX.dist_mid_left a a
    rw [dist_self, zero_div, dist_eq_zero] at h0
    rw [← h0, dist_self]; ring_nf; rfl
  have hL : dist a b ≠ 0 := dist_ne_zero.2 hab
  have := hX.Fw_stewart hw y (hX.geod a b).choose_spec (s := dist a b / 2) (by positivity)
    (by linarith [dist_nonneg (x := a) (y := b)])
  rw [show dist a b / 2 / dist a b = 1 / 2 by field_simp] at this
  unfold mid
  linarith

/-- **Existence of a minimiser** of `F` in a complete CAT(0) space. -/
theorem exists_min [CompleteSpace X] : ∃ b, ∀ z, Fw w y b ≤ Fw w y z := by
  have hι : Nonempty ι := by
    by_contra h
    have := hw.sum
    rw [not_nonempty_iff] at h
    simp at this
  obtain ⟨i₀⟩ := hι
  haveI : Nonempty X := ⟨y i₀⟩
  have hbdd : BddBelow (range (Fw w y)) := ⟨0, by rintro _ ⟨z, rfl⟩; exact Fw_nonneg hw y z⟩
  set I := ⨅ z, Fw w y z
  have hz : ∀ k : ℕ, ∃ z, Fw w y z < I + 1 / (k + 1) := fun k =>
    exists_lt_of_ciInf_lt (by have : (0 : ℝ) < 1 / (k + 1) := by positivity
                              linarith)
  choose z hz using hz
  have hI : ∀ x, I ≤ Fw w y x := fun x => ciInf_le hbdd x
  -- the minimising sequence is Cauchy
  have hd : ∀ k l, dist (z k) (z l) ^ 2 ≤ 2 / (k + 1) + 2 / (l + 1) := fun k l => by
    have := hX.Fw_mid hw y (z k) (z l)
    have e1 : (2 : ℝ) / (k + 1) = 2 * (1 / (k + 1)) := by ring
    have e2 : (2 : ℝ) / (l + 1) = 2 * (1 / (l + 1)) := by ring
    linarith [hI (hX.mid (z k) (z l)), hz k, hz l]
  have hC : CauchySeq z := by
    refine Metric.cauchySeq_iff'.2 fun ε hε => ?_
    obtain ⟨N, hN⟩ := exists_nat_gt (4 / ε ^ 2)
    refine ⟨N, fun n hn => ?_⟩
    have hN' : (4 : ℝ) / (N + 1) < ε ^ 2 := by
      rw [div_lt_iff₀ (by positivity)]
      rw [div_lt_iff₀ (by positivity)] at hN
      nlinarith
    have hn' : (2 : ℝ) / (n + 1) ≤ 2 / (N + 1) :=
      div_le_div_of_nonneg_left (by norm_num) (by positivity) (by exact_mod_cast Nat.succ_le_succ hn)
    have e : (4 : ℝ) / (N + 1) = 2 * (2 / (N + 1)) := by ring
    exact lt_of_pow_lt_pow_left₀ 2 hε.le (by linarith [hd n N])
  obtain ⟨b, hb⟩ := cauchySeq_tendsto_of_complete hC
  refine ⟨b, fun x => le_trans ?_ (hI x)⟩
  have h1 : Tendsto (fun k => Fw w y (z k)) atTop (𝓝 (Fw w y b)) :=
    ((continuous_Fw w y).tendsto b).comp hb
  have h2 : Tendsto (fun k : ℕ => I + 1 / ((k : ℝ) + 1)) atTop (𝓝 I) := by
    simpa using tendsto_one_div_add_atTop_nhds_zero_nat.const_add I
  exact le_of_tendsto_of_tendsto' h1 h2 fun k => (hz k).le

/-- **(P2), the variance inequality**: at a minimiser `b`, `F(z) ≥ d(z, b)² + F(b)`. -/
theorem variance {b : X} (hb : ∀ z, Fw w y b ≤ Fw w y z) (z : X) :
    Fw w y b + dist z b ^ 2 ≤ Fw w y z := by
  rcases eq_or_ne b z with rfl | hbz
  · simp
  have hL : 0 < dist b z := dist_pos.2 hbz
  set A := Fw w y z - Fw w y b
  have hA : 0 ≤ A := sub_nonneg.2 (hb z)
  by_contra hc
  have hc' : A < dist b z ^ 2 := by rw [dist_comm] at hc; linarith
  set t := (dist b z ^ 2 - A) / (2 * dist b z ^ 2)
  have ht0 : 0 < t := div_pos (by linarith) (by positivity)
  have ht1 : t ≤ 1 := by
    rw [div_le_one (by positivity)]; linarith
  have := hX.Fw_stewart hw y (hX.geod b z).choose_spec (s := t * dist b z)
    (by positivity) (by nlinarith)
  rw [mul_div_cancel_right₀ _ hL.ne'] at this
  have h := le_trans (hb _) this
  -- `0 ≤ t (A − (1 − t) L²)`, so `A ≥ (1 − t) L² = (L² + A)/2 > A`
  have key : 0 ≤ t * (A - (1 - t) * dist b z ^ 2) := by nlinarith
  have key' : (1 - t) * dist b z ^ 2 ≤ A := by
    nlinarith [(mul_nonneg_iff_of_pos_left ht0).1 key]
  have e : (1 - t) * dist b z ^ 2 = (dist b z ^ 2 + A) / 2 := by
    simp only [t]; field_simp; ring
  linarith

/-- The minimiser is unique. -/
theorem min_unique {b b' : X} (hb : ∀ z, Fw w y b ≤ Fw w y z)
    (hb' : ∀ z, Fw w y b' ≤ Fw w y z) : b = b' := by
  have := hX.variance hw y hb b'
  have := hb' b
  exact (dist_eq_zero.1 (by nlinarith [dist_nonneg (x := b') (y := b)])).symm

/-- The barycentre of `(w, y)`. -/
noncomputable def bary [CompleteSpace X] : X := (hX.exists_min hw y).choose

/-- **(P2)** for the barycentre. -/
theorem p2 [CompleteSpace X] (z : X) :
    Fw w y (hX.bary hw y) + dist z (hX.bary hw y) ^ 2 ≤ Fw w y z :=
  hX.variance hw y (hX.exists_min hw y).choose_spec z

end CAT0

end C2Core
