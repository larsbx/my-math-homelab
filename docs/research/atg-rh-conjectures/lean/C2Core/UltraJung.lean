/-
# The Jung bound passes to ultralimits

`JungBound n` is stated with a slack `ε` and only for finite sets, so it passes to
ultralimits: for finitely many points, `ω`-almost every `X k` has a near-centre, and those
near-centres converge (`UData.jung`). Corollary B's first step ("dim Y ≤ n") in the form the
argument uses; [CL10, Thm 1.3] relates it to Kleiner dimension (cited, not formalized).
-/
import C2Core.Ultra

namespace C2Core

open Filter Topology

theorem jungSq_nonneg (n : ℕ) : 0 ≤ jungSq n := by unfold jungSq; positivity

theorem jungSq_le_one (n : ℕ) : jungSq n ≤ 1 := by
  unfold jungSq
  rw [div_le_one (by positivity)]
  linarith [(Nat.cast_nonneg n : (0 : ℝ) ≤ n)]

universe u

namespace UData

variable {D : UData.{u}}

/-- **The Jung bound passes to the ultralimit.** -/
theorem jung {n : ℕ} (hJ : ∀ k, JungBound n (D.X k)) : JungBound n D.Ult := by
  classical
  intro B Dm hB ε hε
  choose rep hrep hrep_eq using fun p : D.Ult => exists_pt p
  rcases B.eq_empty_or_nonempty with rfl | ⟨a₀, ha₀⟩
  · exact ⟨pt D.o ⟨0, fun k => by simp⟩, by simp⟩
  set ε' := ε / 2
  set J := jungSq n * (Dm + ε') + ε'
  have hε' : 0 < ε' := by positivity
  have hDm : 0 ≤ Dm := by simpa using hB a₀ ha₀ a₀ ha₀
  have hJ0 : 0 ≤ J := by have := jungSq_nonneg n; positivity
  -- `ω`-almost every `k` has all pairs within `Dm + ε'`
  set good : ℕ → Prop :=
    fun k => ∀ a ∈ B, ∀ b ∈ B, D.r k ^ 2 * dist (rep a k) (rep b k) ^ 2 ≤ Dm + ε'
  have hev : ∀ᶠ k in (D.ω : Filter ℕ), good k :=
    (eventually_all_finset B).2 fun a ha => (eventually_all_finset B).2 fun b hb => by
      have hab := hB a ha b hb
      rw [hrep_eq a, hrep_eq b] at hab
      exact ((tendsto_dist_sq (hrep a) (hrep b)).eventually
        (Iio_mem_nhds (by linarith : _ < Dm + ε'))).mono fun k hk => hk.le
  -- near-centres in each good `X k`
  have hc : ∀ k, ∃ y : D.X k, (good k → ∀ a ∈ B, D.r k ^ 2 * dist y (rep a k) ^ 2 ≤ J) ∧
      (¬ good k → y = D.o k) := by
    intro k
    by_cases hk : good k
    · have hr := D.hr k
      obtain ⟨y, hy⟩ := hJ k (B.image fun a => rep a k) ((Dm + ε') / D.r k ^ 2) (by
          simp only [Finset.mem_image]
          rintro _ ⟨a, ha, rfl⟩ _ ⟨b, hb, rfl⟩
          rw [le_div_iff₀ (by positivity), mul_comm]
          exact hk a ha b hb) (ε' / D.r k ^ 2) (by positivity)
      refine ⟨y, fun _ a ha => ?_, fun h => absurd hk h⟩
      have := hy _ (Finset.mem_image_of_mem _ ha)
      rw [mul_div_assoc', ← add_div, le_div_iff₀ (by positivity)] at this
      linarith
    · exact ⟨D.o k, fun h => absurd h hk, fun _ => rfl⟩
  choose y hyg hyb using hc
  obtain ⟨R₀, hR₀⟩ := hrep a₀
  have hy : D.Bdd y := ⟨√J + R₀, fun k => by
    by_cases hk : good k
    · have h1 : D.r k * dist (y k) (rep a₀ k) ≤ √J :=
        (Real.le_sqrt (rdist_nonneg k _ _) hJ0).2 (by rw [mul_pow]; exact hyg k hk a₀ ha₀)
      linarith [rdist_triangle k (y k) (rep a₀ k) (D.o k), hR₀ k]
    · rw [hyb k hk, dist_self, mul_zero]
      linarith [Real.sqrt_nonneg J, (D.hr k).le, hR₀ k, rdist_nonneg k (rep a₀ k) (D.o k)]⟩
  refine ⟨pt y hy, fun b hb => ?_⟩
  rw [hrep_eq b]
  have := le_of_tendsto (tendsto_dist_sq hy (hrep b)) (hev.mono fun k hk => hyg k hk b hb)
  have hj := jungSq_le_one n
  have hj0 := jungSq_nonneg n
  simp only [J, ε'] at this
  nlinarith

end UData

end C2Core
