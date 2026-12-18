/-
# CAT(0) spaces are `MidpointSpace`s

A CAT(0) space here is a geodesic metric space in which every geodesic triangle is no
fatter than its comparison triangle in the Euclidean plane `ℂ` [BH, II.1.1]: for any two
points on its sides, their distance is at most that of the corresponding comparison
points. Completeness is not needed.

* `comparison_vertex`: side lengths obeying the triangle inequality have a comparison
  triangle `0, c, Z` in `ℂ`.
* `CAT0.cn`: the Bruhat–Tits CN inequality, i.e. (P1), from the comparison of a vertex
  with the midpoint of the opposite side and Apollonius' identity in `ℂ` [BH, II.1.9].
* `CAT0.midpointSpace`: midpoints of geodesics are the unique midpoints and satisfy (P1),
  so everything proved for a `MidpointSpace` (Lemmas 2.1, 3.2, 3.3) holds in CAT(0) spaces.
* `cat0_real`: the line `ℝ` is CAT(0), with equality in every comparison. A check that the
  definition is not vacuous and its vertices and sides are labelled consistently.
-/
import C2Core.Quadrilateral

namespace C2Core

variable {X : Type*} [MetricSpace X]

/-- `γ` is a geodesic from `x` to `y`, parametrized by arc length on `[0, d(x, y)]`.
**Review:** `γ` is unconstrained outside `[0, d(x, y)]`; every use must stay inside. -/
def IsGeod (x y : X) (γ : ℝ → X) : Prop :=
  γ 0 = x ∧ γ (dist x y) = y ∧
    ∀ s t, 0 ≤ s → s ≤ dist x y → 0 ≤ t → t ≤ dist x y → dist (γ s) (γ t) = |s - t|

/-- The point at arc length `t` on the segment from `P` to `Q`, of length `L`. -/
noncomputable def seg (P Q : ℂ) (L t : ℝ) : ℂ := P + ((t / L : ℝ) : ℂ) * (Q - P)

/-- CAT(0): geodesic, and every geodesic triangle `x, y, z` with sides `γ₁ : x → y`,
`γ₂ : y → z`, `γ₃ : z → x` satisfies the comparison inequality against any comparison
triangle `0, d(x, y), Z` in `ℂ`.
**Review:** the central modelling choice. To check against [BH, II.1.1]: the side
labels `![γ₁, γ₂, γ₃]` against `![seg …]` (orientation of each side), the quantification
over *all* geodesics and *all* `Z` with the right side lengths, degenerate triangles, and
that completeness is not included (it is added separately, e.g. in `JungCAT0`). Tested
on `ℝ` (`cat0_real`), the plane (`cat0_complex`, `Plane.lean`), every ℝ-tree and the
tripod (`cat0_of_fourPoint`, `cat0_tripod`, `Trees.lean`, `Tripod.lean`); it rejects the
ℓ∞ plane (`not_cat0_sup`) and every non-inner-product normed space, such as the
uniquely geodesic ℓ⁴ plane (`not_cat0_l4`, `Normed.lean`). -/
structure CAT0 (X : Type*) [MetricSpace X] : Prop where
  geod : ∀ x y : X, ∃ γ, IsGeod x y γ
  comp : ∀ (x y z : X) (γ₁ γ₂ γ₃ : ℝ → X), IsGeod x y γ₁ → IsGeod y z γ₂ → IsGeod z x γ₃ →
    ∀ Z : ℂ, ‖Z‖ = dist z x → ‖Z - (dist x y : ℂ)‖ = dist y z →
    ∀ (i j : Fin 3) (s t : ℝ),
      0 ≤ s → s ≤ ![dist x y, dist y z, dist z x] i →
      0 ≤ t → t ≤ ![dist x y, dist y z, dist z x] j →
      dist (![γ₁, γ₂, γ₃] i s) (![γ₁, γ₂, γ₃] j t) ≤
        ‖![seg 0 (dist x y) (dist x y), seg (dist x y) Z (dist y z), seg Z 0 (dist z x)] i s -
          ![seg 0 (dist x y) (dist x y), seg (dist x y) Z (dist y z), seg Z 0 (dist z x)] j t‖

theorem normSq_eq (w : ℂ) : ‖w‖ ^ 2 = w.re ^ 2 + w.im ^ 2 := by
  rw [Complex.sq_norm, Complex.normSq_apply]; ring

/-- Lengths `a = |Z|`, `b = |Z − c|`, `c` obeying the triangle inequality are realized. -/
theorem comparison_vertex {a b c : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (h1 : a ≤ b + c) (h2 : b ≤ a + c) (h3 : c ≤ a + b) :
    ∃ Z : ℂ, ‖Z‖ = a ∧ ‖Z - (c : ℂ)‖ = b := by
  rcases hc.eq_or_lt with rfl | hc
  · exact ⟨a, by simp [abs_of_nonneg ha], by simp [abs_of_nonneg ha]; linarith⟩
  obtain ⟨u, hu⟩ : ∃ u, u * (2 * c) = a ^ 2 - b ^ 2 + c ^ 2 :=
    ⟨_, div_mul_cancel₀ _ (by positivity : (2 * c) ≠ 0)⟩
  have hv : 0 ≤ a ^ 2 - u ^ 2 := by
    have key : (2 * c) ^ 2 * (a ^ 2 - u ^ 2) =
        (b ^ 2 - (a - c) ^ 2) * ((a + c) ^ 2 - b ^ 2) := by
      have : (2 * c) ^ 2 * u ^ 2 = (a ^ 2 - b ^ 2 + c ^ 2) ^ 2 := by rw [← hu]; ring
      linear_combination (-1 : ℝ) * this
    have e1 : b ^ 2 - (a - c) ^ 2 = (b - a + c) * (b + a - c) := by ring
    have e2 : (a + c) ^ 2 - b ^ 2 = (a + c - b) * (a + c + b) := by ring
    have : 0 ≤ (2 * c) ^ 2 * (a ^ 2 - u ^ 2) := by
      rw [key, e1, e2]
      exact mul_nonneg (mul_nonneg (by linarith) (by linarith)) (mul_nonneg (by linarith) (by linarith))
    exact (mul_nonneg_iff_of_pos_left (by positivity)).1 this
  refine ⟨⟨u, √(a ^ 2 - u ^ 2)⟩, ?_, ?_⟩ <;>
    refine (sq_eq_sq₀ (norm_nonneg _) ‹_›).1 ?_ <;>
    simp only [normSq_eq, Complex.sub_re, Complex.sub_im, Complex.ofReal_re,
      Complex.ofReal_im, sub_zero, Real.sq_sqrt hv]
  · ring
  · linear_combination (-1 : ℝ) * hu

/-- Apollonius' identity in `ℂ`. -/
theorem apollonius (Z : ℂ) (c : ℝ) :
    ‖Z - ((c / 2 : ℝ) : ℂ)‖ ^ 2 = ‖Z‖ ^ 2 / 2 + ‖Z - (c : ℂ)‖ ^ 2 / 2 - c ^ 2 / 4 := by
  simp only [normSq_eq, Complex.sub_re, Complex.sub_im, Complex.ofReal_re, Complex.ofReal_im]
  ring

namespace CAT0

variable (hX : CAT0 X)
include hX

/-- The CN inequality (P1) at the midpoint of any geodesic. -/
theorem cn (x y z : X) (γ : ℝ → X) (hγ : IsGeod x y γ) :
    dist z (γ (dist x y / 2)) ^ 2 ≤
      dist z x ^ 2 / 2 + dist z y ^ 2 / 2 - dist x y ^ 2 / 4 := by
  obtain ⟨γ₂, h₂⟩ := hX.geod y z
  obtain ⟨γ₃, h₃⟩ := hX.geod z x
  obtain ⟨Z, hZ1, hZ2⟩ := comparison_vertex (a := dist z x) (b := dist y z) (c := dist x y)
    dist_nonneg dist_nonneg dist_nonneg
    (by linarith [dist_triangle z y x, dist_comm z y, dist_comm y x])
    (by linarith [dist_triangle y x z, dist_comm y x, dist_comm x z])
    (by linarith [dist_triangle x z y, dist_comm x z, dist_comm z y])
  have hd := dist_nonneg (x := x) (y := y)
  have := hX.comp x y z γ γ₂ γ₃ hγ h₂ h₃ Z hZ1 hZ2 2 0 0 (dist x y / 2) le_rfl
    dist_nonneg (by positivity)
    (by simp only [Matrix.cons_val_zero]; linarith)
  simp only [Matrix.cons_val_two, Matrix.tail_cons, Matrix.head_cons, Matrix.cons_val_zero,
    seg, h₃.1, zero_div, Complex.ofReal_zero, zero_mul, add_zero,
    zero_add, sub_zero] at this
  have hm : ((dist x y / 2 / dist x y : ℝ) : ℂ) * (dist x y : ℂ) = ((dist x y / 2 : ℝ) : ℂ) := by
    rw [← Complex.ofReal_mul]; congr 1
    rcases hd.eq_or_lt with h | h
    · rw [← h]; simp
    · field_simp
  rw [hm] at this
  have hsq := pow_le_pow_left₀ dist_nonneg this 2
  rw [apollonius, hZ1, hZ2, dist_comm y z] at hsq
  exact hsq

/-- Midpoint along a chosen geodesic. -/
noncomputable def mid (x y : X) : X := (hX.geod x y).choose (dist x y / 2)

theorem dist_mid_left (x y : X) : dist x (hX.mid x y) = dist x y / 2 := by
  obtain ⟨h0, -, h⟩ := (hX.geod x y).choose_spec
  have hd := dist_nonneg (x := x) (y := y)
  have := h 0 (dist x y / 2) le_rfl hd (by positivity) (by linarith)
  rw [h0, zero_sub, abs_neg, abs_of_nonneg (by positivity)] at this
  exact this

theorem dist_mid_right (x y : X) : dist (hX.mid x y) y = dist x y / 2 := by
  obtain ⟨-, h1, h⟩ := (hX.geod x y).choose_spec
  have hd := dist_nonneg (x := x) (y := y)
  have := h (dist x y / 2) (dist x y) (by positivity) (by linarith) hd le_rfl
  rw [h1, abs_of_nonpos (by linarith)] at this
  rw [mid, this]; ring

/-- **CAT(0) spaces are `MidpointSpace`s.** -/
noncomputable def midpointSpace : MidpointSpace X where
  mid := hX.mid
  dist_left := hX.dist_mid_left
  dist_right := hX.dist_mid_right
  p1 x y z := hX.cn x y z _ (hX.geod x y).choose_spec
  unique x y m h1 h2 := by
    have : dist m (hX.mid x y) ^ 2 ≤
        dist m x ^ 2 / 2 + dist m y ^ 2 / 2 - dist x y ^ 2 / 4 :=
      hX.cn x y m _ (hX.geod x y).choose_spec
    rw [dist_comm m x, h1, h2] at this
    have h0 : dist m (hX.mid x y) ^ 2 ≤ 0 := by linarith
    exact dist_eq_zero.1 (pow_eq_zero_iff two_ne_zero |>.1 (le_antisymm h0 (sq_nonneg _)))

end CAT0

/-! ### The line is CAT(0) -/

/-- Geodesics in `ℝ` are affine. -/
theorem geod_real {x y : ℝ} {γ : ℝ → ℝ} (h : IsGeod x y γ) {s : ℝ} (hs : 0 ≤ s)
    (hs' : s ≤ dist x y) : γ s = x + s / dist x y * (y - x) := by
  obtain ⟨h0, h1, h⟩ := h
  set d := dist x y with hdd
  have hd : 0 ≤ d := dist_nonneg
  have e0 := h s 0 hs hs' le_rfl hd
  have e1 := h s d hs hs' hd le_rfl
  rw [h0, Real.dist_eq, sub_zero, abs_of_nonneg hs] at e0
  rw [h1, Real.dist_eq, abs_of_nonpos (show s - d ≤ 0 by linarith), neg_sub] at e1
  rcases hd.eq_or_lt with h' | h'
  · have : s = 0 := le_antisymm (h' ▸ hs') hs
    subst this; rw [h0]; simp
  have hv : (y - x) ^ 2 = d ^ 2 := by rw [hdd, Real.dist_eq, sq_abs]; ring
  have hw : (γ s - x) ^ 2 = s ^ 2 := by rw [← sq_abs, e0]
  have hw' : (γ s - y) ^ 2 = (d - s) ^ 2 := by rw [← sq_abs, e1]
  have key : ((γ s - x) * d - s * (y - x)) * (y - x) = 0 := by
    linear_combination (d / 2) * hw - (d / 2) * hw' + (d / 2 - s) * hv
  have hne : y - x ≠ 0 := by
    intro e; rw [e] at hv; nlinarith
  have := (mul_eq_zero.1 key).resolve_right hne
  field_simp
  linarith

/-- An affine isometry `ℝ → ℂ`. -/
def aff (A u : ℂ) (w : ℝ) : ℂ := A + (w : ℂ) * u

theorem seg_aff (A u : ℂ) (a b L s : ℝ) :
    seg (aff A u a) (aff A u b) L s = aff A u (a + s / L * (b - a)) := by
  simp only [seg, aff]; push_cast; ring

/-- A comparison triangle of three points of `ℝ` is their image under an affine isometry. -/
theorem comparison_real (x y z : ℝ) (Z : ℂ) (h1 : ‖Z‖ = dist z x)
    (h2 : ‖Z - (dist x y : ℂ)‖ = dist y z) :
    ∃ A u : ℂ, ‖u‖ = 1 ∧ aff A u x = 0 ∧ aff A u y = (dist x y : ℂ) ∧ aff A u z = Z := by
  simp only [Real.dist_eq] at h1 h2 ⊢
  by_cases hxy : x = y
  · subst hxy
    simp only [sub_self, abs_zero, Complex.ofReal_zero, sub_zero] at h1 h2 ⊢
    by_cases hzx : z = x
    · subst hzx
      simp only [sub_self, abs_zero, norm_eq_zero] at h1
      exact ⟨-(z : ℂ), 1, by simp, by simp [aff], by simp [aff], by simp [aff, h1]⟩
    · have hz : ((z - x : ℝ) : ℂ) ≠ 0 := by exact_mod_cast sub_ne_zero.2 hzx
      refine ⟨-(x : ℂ) * (Z / ((z - x : ℝ) : ℂ)), Z / ((z - x : ℝ) : ℂ), ?_, by simp [aff],
        by simp [aff], ?_⟩
      · rw [norm_div, h1, Complex.norm_real, Real.norm_eq_abs,
          div_self (abs_ne_zero.2 (sub_ne_zero.2 hzx))]
      · simp only [aff]; field_simp; push_cast; ring
  · have hc : 0 < |x - y| := abs_pos.2 (sub_ne_zero.2 hxy)
    have hyx : y - x ≠ 0 := sub_ne_zero.2 (Ne.symm hxy)
    set e := |x - y| / (y - x)
    have he : e ^ 2 = 1 := by
      rw [div_pow, sq_abs, div_eq_one_iff_eq (pow_ne_zero 2 hyx)]; ring
    have hce : |x - y| = (y - x) * e := by rw [mul_div_cancel₀ _ hyx]
    have n1 := congrArg (· ^ 2) h1
    have n2 := congrArg (· ^ 2) h2
    simp only [normSq_eq, Complex.sub_re, Complex.sub_im, Complex.ofReal_re,
      Complex.ofReal_im, sub_zero, sq_abs] at n1 n2
    have hre : Z.re = (z - x) * e := by
      have hcsq : |x - y| ^ 2 = (x - y) ^ 2 := sq_abs _
      have h3 : 2 * |x - y| * Z.re = 2 * (z - x) * (y - x) := by
        linear_combination (n1 - n2) + hcsq
      have h4 : 2 * |x - y| * ((z - x) * e) = 2 * (z - x) * (y - x) := by
        linear_combination 2 * (z - x) * e * hce + 2 * (z - x) * (y - x) * he
      exact mul_left_cancel₀ (by positivity) (h3.trans h4.symm)
    have him : Z.im = 0 := by
      have : Z.im ^ 2 = 0 := by rw [hre] at n1; nlinarith [he]
      exact pow_eq_zero_iff two_ne_zero |>.1 this
    refine ⟨-(x : ℂ) * e, e, ?_, by simp [aff], ?_, ?_⟩
    · rw [Complex.norm_real, Real.norm_eq_abs]
      exact (sq_eq_sq₀ (abs_nonneg e) zero_le_one).1 (by rw [sq_abs, he, one_pow])
    · simp only [aff, hce]; push_cast; ring
    · apply Complex.ext <;> simp [aff, hre, him]
      ring

/-- **The line is CAT(0)**, with equality in every comparison. -/
theorem cat0_real : CAT0 ℝ where
  geod x y := by
    refine ⟨fun t => x + t / dist x y * (y - x), by simp, ?_, fun s t _ hs _ ht => ?_⟩
    · rcases (dist_nonneg (x := x) (y := y)).eq_or_lt with h | h
      · simp [(dist_eq_zero.1 h.symm)]
      · simp [div_self h.ne']
    · rcases (dist_nonneg (x := x) (y := y)).eq_or_lt with h | h
      · have : s = 0 := by linarith [‹0 ≤ s›]
        have : t = 0 := by linarith [‹0 ≤ t›]
        subst_vars; simp
      · simp only [Real.dist_eq] at h ⊢
        rw [show x + s / |x - y| * (y - x) - (x + t / |x - y| * (y - x)) =
          (s - t) * ((y - x) / |x - y|) by ring, abs_mul, abs_div, abs_sub_comm y x,
          abs_abs, div_self h.ne', mul_one]
  comp x y z γ₁ γ₂ γ₃ h₁ h₂ h₃ Z hZ1 hZ2 i j s t hs hs' ht ht' := by
    obtain ⟨A, u, hu, hx, hy, hz⟩ := comparison_real x y z Z hZ1 hZ2
    have bar : ∀ (k : Fin 3) (r : ℝ), 0 ≤ r → r ≤ ![dist x y, dist y z, dist z x] k →
        ![seg 0 (dist x y) (dist x y), seg (dist x y) Z (dist y z), seg Z 0 (dist z x)] k r =
          aff A u (![γ₁, γ₂, γ₃] k r) := by
      intro k r hr hr'
      fin_cases k <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, Matrix.cons_val_zero,
          Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons] at hr' ⊢
      · rw [geod_real h₁ hr hr', ← hx, ← hy, seg_aff]
      · rw [geod_real h₂ hr hr', ← hy, ← hz, seg_aff]
      · rw [geod_real h₃ hr hr', ← hz, ← hx, seg_aff]
    rw [bar i s hs hs', bar j t ht ht', aff, aff, add_sub_add_left_eq_sub, ← sub_mul, norm_mul,
      hu, mul_one, ← Complex.ofReal_sub, Complex.norm_real, Real.dist_eq, Real.norm_eq_abs]

end C2Core
