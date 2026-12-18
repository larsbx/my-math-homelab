/-
# Testing `CAT0` on normed spaces: only inner-product norms pass

A normed space satisfies `CAT0` only if its norm obeys the parallelogram law
(`CAT0.parallelogram`), i.e. only if it is an inner-product space
(`CAT0.innerProductSpaceable`, by Fréchet–von Neumann–Jordan). So the definition rejects
the `ℓ⁴` plane (`not_cat0_l4`), which is **uniquely geodesic**: its norm is strictly convex
(classical; not formalized here). This complements `not_cat0_sup`, whose space has many
geodesics: `CAT0` rejects a space for its curvature, not only for branching geodesics.
-/
import C2Core.Flat
import Mathlib.Analysis.InnerProductSpace.OfNorm
import Mathlib.Analysis.Normed.Lp.PiLp

namespace C2Core

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- The straight segment is a geodesic in any normed space. -/
theorem isGeod_line (x y : E) :
    IsGeod x y (fun t => x + (t / dist x y) • (y - x)) := by
  refine ⟨by simp, ?_, fun s t _ _ _ _ => ?_⟩
  · rcases (dist_nonneg (x := x) (y := y)).eq_or_lt with h | h
    · simp [(dist_eq_zero.1 h.symm)]
    · simp [div_self h.ne']
  · rcases (dist_nonneg (x := x) (y := y)).eq_or_lt with h | h
    · have hs : s = 0 := by linarith
      have ht : t = 0 := by linarith
      simp [hs, ht]
    · rw [dist_eq_norm, add_sub_add_left_eq_sub, ← sub_smul, norm_smul, Real.norm_eq_abs,
        ← dist_eq_norm', ← sub_div, abs_div, abs_of_pos h, div_mul_cancel₀ _ h.ne']

/-- **A `CAT0` normed space obeys the parallelogram inequality** (CN at the midpoint of a
straight segment). -/
theorem CAT0.parallelogram_le (hX : CAT0 E) (u v : E) :
    ‖u + v‖ ^ 2 + ‖u - v‖ ^ 2 ≤ 2 * ‖u‖ ^ 2 + 2 * ‖v‖ ^ 2 := by
  have h := hX.cn (-u) (-v) 0 _ (isGeod_line (-u) (-v))
  have hm : (-u) + (dist (-u) (-v) / 2 / dist (-u) (-v)) • (-v - -u) = -((1 / 2 : ℝ) • (u + v)) := by
    rcases (dist_nonneg (x := -u) (y := -v)).eq_or_lt with h0 | h0
    · have : u = v := neg_injective (dist_eq_zero.1 h0.symm)
      subst this; simp [← two_smul ℝ u, smul_smul]
    · rw [show dist (-u) (-v) / 2 / dist (-u) (-v) = (1 / 2 : ℝ) by field_simp]
      module
  rw [hm, dist_zero_left, norm_neg, norm_smul, dist_zero_left, dist_zero_left, norm_neg,
    norm_neg, dist_eq_norm, show -u - -v = -(u - v) by abel, norm_neg] at h
  rw [Real.norm_eq_abs, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)] at h
  nlinarith [h]

/-- …hence the parallelogram **law**, by applying the inequality to `u + v` and `u − v`. -/
theorem CAT0.parallelogram (hX : CAT0 E) (u v : E) :
    ‖u + v‖ * ‖u + v‖ + ‖u - v‖ * ‖u - v‖ = 2 * (‖u‖ * ‖u‖ + ‖v‖ * ‖v‖) := by
  have h1 := hX.parallelogram_le u v
  have h2 := hX.parallelogram_le (u + v) (u - v)
  rw [show u + v + (u - v) = (2 : ℝ) • u by rw [two_smul]; abel,
    show u + v - (u - v) = (2 : ℝ) • v by rw [two_smul]; abel, norm_smul, norm_smul,
    Real.norm_two] at h2
  nlinarith [h1, h2]

/-- **A `CAT0` normed space is an inner-product space.** -/
theorem CAT0.innerProductSpaceable (hX : CAT0 E) : InnerProductSpaceable E :=
  ⟨hX.parallelogram⟩

instance fact_one_le_four : Fact ((1 : ENNReal) ≤ 4) := ⟨by norm_num⟩

/-- The `ℓ⁴` plane. -/
abbrev L4 := PiLp 4 (fun _ : Fin 2 => ℝ)

theorem norm_l4 (a b : ℝ) :
    ‖(WithLp.toLp 4 ![a, b] : L4)‖ = (a ^ 4 + b ^ 4) ^ (1 / 4 : ℝ) := by
  rw [PiLp.norm_eq_sum (by norm_num)]
  simp [Fin.sum_univ_two, Real.norm_eq_abs]
  norm_num
  rw [Even.pow_abs ⟨2, rfl⟩, Even.pow_abs ⟨2, rfl⟩]

/-- **`CAT0` rejects the `ℓ⁴` plane**: with `u = (1, 1)`, `v = (1, −1)` the parallelogram
law reads `4 + 4 = 2(√2 + √2)`. -/
theorem not_cat0_l4 : ¬ CAT0 L4 := by
  intro hX
  have h := hX.parallelogram (WithLp.toLp 4 ![1, 1]) (WithLp.toLp 4 ![1, -1])
  rw [← WithLp.toLp_add, ← WithLp.toLp_sub] at h
  simp only [Matrix.cons_add_cons, Matrix.cons_sub_cons, Matrix.empty_add_empty,
    Matrix.empty_sub_empty, norm_l4] at h
  norm_num at h
  have h2 : ((2 : ℝ) ^ (1 / 4 : ℝ)) ^ 4 = 2 := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul (by norm_num)]; norm_num
  have h16 : ((16 : ℝ) ^ (1 / 4 : ℝ)) = 2 := by
    rw [show (16 : ℝ) = 2 ^ (4 : ℝ) by norm_num, ← Real.rpow_mul (by norm_num)]; norm_num
  rw [h16] at h
  set r := (2 : ℝ) ^ (1 / 4 : ℝ)
  have hr : 0 ≤ r := by positivity
  nlinarith [h2, h, sq_nonneg (r * r - 2), sq_nonneg (r * r + 2)]

end C2Core
