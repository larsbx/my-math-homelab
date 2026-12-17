/-
# R5 §4.4 (rectangle filling): the algebra and the convexity step

* `slacks`: every bound the filling argument uses is an equality in the model rectangle
  `(0,0), (a,0), (a,b), (0,b)`, for all real `a b s t` (symbolically, by `ring`).
* `convex_of_cat0`: the CAT(0) inequality along a geodesic of speed `L` makes
  `t ↦ d(z, γ t)² − L² t²` convex.
* `convex_zero`: a convex function on `[0,1]` vanishing at `0`, `s`, `1` (`0 < s < 1`)
  vanishes on `[0,1]`.
-/
import Mathlib

namespace C2Core.Rectangle

noncomputable section

abbrev P2 := ℝ × ℝ

def d2 (p q : P2) : ℝ := (p.1 - q.1) ^ 2 + (p.2 - q.2) ^ 2
def mid (p q : P2) : P2 := ((p.1 + q.1) / 2, (p.2 + q.2) / 2)
/-- `[x, y]_s`. -/
def lerp (x y : P2) (s : ℝ) : P2 := ((1 - s) * x.1 + s * y.1, (1 - s) * x.2 + s * y.2)
/-- Slack of the midpoint inequality (4.3). -/
def cn (z x y : P2) : ℝ := d2 z x + d2 z y - 2 * d2 z (mid x y) - d2 x y / 2
/-- Slack of the CAT(0) inequality (4.4) at `[x, y]_s`. -/
def chord (z x y : P2) (s : ℝ) : ℝ :=
  (1 - s) * d2 z x + s * d2 z y - s * (1 - s) * d2 x y - d2 z (lerp x y s)
/-- Slack of the quadrilateral inequality (4.5). -/
def quad (A B C D : P2) : ℝ :=
  d2 A B + d2 B C + d2 C D + d2 D A - d2 A C - d2 B D

variable (a b s t : ℝ)

def A : P2 := (0, 0)
def B : P2 := (a, 0)
def C : P2 := (a, b)
def D : P2 := (0, b)
/-- `E_s = [A, B]_s`, `F_t = [D, C]_t`. -/
def E : P2 := lerp (A) (B a) s
def F : P2 := lerp (D b) (C a b) t

theorem slacks :
    quad A (B a) (C a b) (D b) = 0 ∧
    mid A (C a b) = mid (B a) (D b) ∧
    cn (B a) A (C a b) = 0 ∧ cn (D b) A (C a b) = 0 ∧
    cn A (B a) (D b) = 0 ∧ cn (C a b) (B a) (D b) = 0 ∧
    chord (C a b) A (B a) s = 0 ∧ chord (D b) A (B a) s = 0 ∧
    cn (E a s) A (C a b) = 0 ∧ cn (E a s) (B a) (D b) = 0 ∧
    b ^ 2 - d2 (E a s) (F a b s) = 0 ∧
    quad A (E a s) (F a b s) (D b) = 0 ∧
    chord (E a s) (D b) (C a b) t = 0 ∧
    d2 (E a s) (F a b t) - a ^ 2 * (t - s) ^ 2 - b ^ 2 = 0 := by
  simp only [quad, mid, cn, chord, d2, lerp, E, F, A, B, C, D, Prod.mk.injEq]
  and_intros <;> first | ring | trivial

/-- (4.4) along a geodesic of speed `L` makes `h t − L² t²` convex. -/
theorem convex_of_cat0 {h : ℝ → ℝ} {L : ℝ}
    (hc : ∀ x y μ, 0 ≤ μ → μ ≤ 1 →
      h ((1 - μ) * x + μ * y) ≤ (1 - μ) * h x + μ * h y - μ * (1 - μ) * L ^ 2 * (y - x) ^ 2) :
    ConvexOn ℝ Set.univ fun t => h t - L ^ 2 * t ^ 2 := by
  refine ⟨convex_univ, fun x _ y _ p q hp hq hpq => ?_⟩
  obtain rfl : p = 1 - q := by linarith
  have := hc x y q hq (by linarith)
  simp only [smul_eq_mul]
  nlinarith [this]

/-- Three-point form of convexity: `(z−x) f y ≤ (z−y) f x + (y−x) f z` for `x < y < z`. -/
theorem three_point {f : ℝ → ℝ} {I : Set ℝ} (hf : ConvexOn ℝ I f) {x y z : ℝ}
    (hx : x ∈ I) (hz : z ∈ I) (hxy : x < y) (hyz : y < z) :
    (z - x) * f y ≤ (z - y) * f x + (y - x) * f z := by
  have hzx : 0 < z - x := by linarith
  have hab : (z - y) / (z - x) + (y - x) / (z - x) = 1 := by
    rw [← add_div, div_eq_one_iff_eq hzx.ne']; ring
  have key := hf.2 hx hz (div_nonneg (by linarith : (0:ℝ) ≤ z - y) hzx.le)
    (div_nonneg (by linarith : (0:ℝ) ≤ y - x) hzx.le) hab
  have hy : ((z - y) / (z - x)) • x + ((y - x) / (z - x)) • z = y := by
    simp only [smul_eq_mul]; field_simp; ring
  rw [hy, smul_eq_mul, smul_eq_mul] at key
  have := mul_le_mul_of_nonneg_left key hzx.le
  calc (z - x) * f y ≤ (z - x) * ((z - y) / (z - x) * f x + (y - x) / (z - x) * f z) := this
    _ = (z - y) * f x + (y - x) * f z := by field_simp

theorem convex_zero {f : ℝ → ℝ} (hf : ConvexOn ℝ (Set.Icc 0 1) f) {s : ℝ} (hs0 : 0 < s)
    (hs1 : s < 1) (h0 : f 0 = 0) (hs : f s = 0) (h1 : f 1 = 0) :
    ∀ t ∈ Set.Icc (0 : ℝ) 1, f t = 0 := by
  have m0 : (0 : ℝ) ∈ Set.Icc (0 : ℝ) 1 := ⟨le_rfl, zero_le_one⟩
  have m1 : (1 : ℝ) ∈ Set.Icc (0 : ℝ) 1 := ⟨zero_le_one, le_rfl⟩
  have ms : s ∈ Set.Icc (0 : ℝ) 1 := ⟨hs0.le, hs1.le⟩
  rintro t ⟨ht0, ht1⟩
  rcases lt_trichotomy t s with hts | rfl | hts
  · rcases ht0.eq_or_lt with rfl | ht0'
    · exact h0
    have u := three_point hf m0 ms ht0' hts
    have l := three_point hf ⟨ht0, ht1⟩ m1 hts hs1
    rw [h0, hs] at u; rw [hs, h1] at l
    nlinarith
  · exact hs
  · rcases ht1.eq_or_lt with rfl | ht1'
    · exact h1
    have u := three_point hf ms m1 hts ht1'
    have l := three_point hf m0 ⟨ht0, ht1⟩ hs0 hts
    rw [hs, h1] at u; rw [h0, hs] at l
    nlinarith

end

end C2Core.Rectangle
