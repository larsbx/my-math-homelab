/-
# C2-NOTE Lemma 2.1: the quadrilateral inequality and its equality case

Abstract setting: a metric space with a midpoint map that is the unique midpoint and
satisfies the midpoint inequality (P1). Complete CAT(0) spaces are such spaces
[BH, II.1.4, II.1.9].
-/
import Mathlib

namespace C2Core

/-- Unique midpoints satisfying (P1). -/
structure MidpointSpace (X : Type*) [MetricSpace X] where
  mid : X → X → X
  dist_left : ∀ x y, dist x (mid x y) = dist x y / 2
  dist_right : ∀ x y, dist (mid x y) y = dist x y / 2
  unique : ∀ x y m, dist x m = dist x y / 2 → dist m y = dist x y / 2 → m = mid x y
  p1 : ∀ x y z, dist z (mid x y) ^ 2 ≤ dist z x ^ 2 / 2 + dist z y ^ 2 / 2 - dist x y ^ 2 / 4

/-! ### The real-arithmetic core -/

theorem quad_alg {ab bc cd da ac bd bm dm : ℝ} (hbm : 0 ≤ bm) (hdm : 0 ≤ dm) (hbd : 0 ≤ bd)
    (hB : bm ^ 2 ≤ ab ^ 2 / 2 + bc ^ 2 / 2 - ac ^ 2 / 4)
    (hD : dm ^ 2 ≤ da ^ 2 / 2 + cd ^ 2 / 2 - ac ^ 2 / 4) (hT : bd ≤ bm + dm) :
    ac ^ 2 + bd ^ 2 ≤ ab ^ 2 + bc ^ 2 + cd ^ 2 + da ^ 2 := by
  nlinarith [sq_nonneg (bm - dm), mul_le_mul hT hT hbd (by linarith)]

theorem quad_alg_eq {ab bc cd da ac bd bm dm : ℝ} (hbm : 0 ≤ bm) (hdm : 0 ≤ dm)
    (hbd : 0 ≤ bd) (hB : bm ^ 2 ≤ ab ^ 2 / 2 + bc ^ 2 / 2 - ac ^ 2 / 4)
    (hD : dm ^ 2 ≤ da ^ 2 / 2 + cd ^ 2 / 2 - ac ^ 2 / 4) (hT : bd ≤ bm + dm)
    (h : ac ^ 2 + bd ^ 2 = ab ^ 2 + bc ^ 2 + cd ^ 2 + da ^ 2) :
    bm = bd / 2 ∧ dm = bd / 2 := by
  have h1 : bm = dm := by
    nlinarith [sq_nonneg (bm - dm), mul_le_mul hT hT hbd (by linarith)]
  subst h1
  constructor <;> nlinarith [mul_le_mul hT hT hbd (by linarith)]

theorem eq_of_sq_eq {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) (h : x ^ 2 = y ^ 2) : x = y := by
  nlinarith [sq_nonneg (x - y), sq_nonneg (x + y)]

/-! ### Lemma 2.1 -/

variable {X : Type*} [MetricSpace X]

/-- (4.5): `AC² + BD² ≤ AB² + BC² + CD² + DA²`. -/
theorem quad_ineq (S : MidpointSpace X) (A B C D : X) :
    dist A C ^ 2 + dist B D ^ 2 ≤
      dist A B ^ 2 + dist B C ^ 2 + dist C D ^ 2 + dist D A ^ 2 := by
  have hB := S.p1 A C B
  have hD := S.p1 A C D
  have hT := dist_triangle B (S.mid A C) D
  rw [dist_comm (S.mid A C) D] at hT
  rw [dist_comm B A] at hB
  rw [dist_comm D C] at hD
  exact quad_alg dist_nonneg dist_nonneg dist_nonneg hB hD hT

/-- Equality case: the diagonals bisect each other, and opposite sides are equal. -/
theorem quad_eq (S : MidpointSpace X) (A B C D : X)
    (h : dist A C ^ 2 + dist B D ^ 2 =
      dist A B ^ 2 + dist B C ^ 2 + dist C D ^ 2 + dist D A ^ 2) :
    S.mid A C = S.mid B D ∧ dist A B = dist C D ∧ dist B C = dist D A := by
  have hB := S.p1 A C B
  have hD := S.p1 A C D
  have hT := dist_triangle B (S.mid A C) D
  rw [dist_comm (S.mid A C) D] at hT
  rw [dist_comm B A] at hB
  rw [dist_comm D C] at hD
  obtain ⟨e1, e2⟩ := quad_alg_eq dist_nonneg dist_nonneg dist_nonneg hB hD hT h
  have hM : S.mid A C = S.mid B D :=
    S.unique B D _ e1 (by rw [dist_comm, e2])
  have hA := S.p1 B D A
  have hC := S.p1 B D C
  rw [← hM, S.dist_left] at hA
  rw [← hM, dist_comm C, S.dist_right] at hC
  rw [dist_comm A D] at hA
  rw [dist_comm C B] at hC
  refine ⟨hM, eq_of_sq_eq dist_nonneg dist_nonneg ?_, ?_⟩
  · rw [e1] at hB; rw [e2] at hD; nlinarith
  · refine eq_of_sq_eq dist_nonneg dist_nonneg ?_
    rw [e1] at hB; rw [e2] at hD; nlinarith

end C2Core
