/-
# Testing `CAT0` on the Euclidean plane

`cat0_real` only meets degenerate triangles. Here `cat0_complex : CAT0 ℂ` meets every
triangle of the plane: each is carried onto its comparison triangle by an isometry
(`exists_cmp`: a rotation, possibly composed with complex conjugation), and every
geodesic of `ℂ` is its straight segment (`geod_complex`), so all comparisons are equalities.
A wrong orientation of a side in `CAT0.comp` would break this for non-isosceles triangles.
-/
import C2Core.Normed
import Mathlib.Analysis.Convex.StrictConvexBetween

namespace C2Core

open Complex ComplexConjugate

/-- **Geodesics of `ℂ` are straight.** -/
theorem geod_complex {x y : ℂ} {γ : ℝ → ℂ} (h : IsGeod x y γ) {r : ℝ} (hr : 0 ≤ r)
    (hr' : r ≤ dist x y) : γ r = seg x y (dist x y) r := by
  rcases (hr.trans hr').eq_or_lt with hL | hL
  · have : r = 0 := by linarith
    subst this; simp [seg, h.1]
  have hw : Wbtw ℝ x (γ r) y :=
    dist_add_dist_eq_iff.1 (by rw [h.dist_left hr hr', h.dist_right hr hr']; ring)
  obtain ⟨μ, ⟨hμ0, -⟩, hμ⟩ := hw
  have hd := dist_left_lineMap (𝕜 := ℝ) x y μ
  rw [hμ, h.dist_left hr hr', Real.norm_eq_abs, abs_of_nonneg hμ0] at hd
  have hμr : μ = r / dist x y := by field_simp; linarith
  rw [← hμ, AffineMap.lineMap_apply_module', hμr, seg, Complex.real_smul]; ring

/-- A real-affine isometry of `ℂ`. -/
def AffIso (f : ℂ → ℂ) : Prop :=
  (∀ p q, ‖f p - f q‖ = ‖p - q‖) ∧ ∀ p q (t : ℝ), f (p + t * (q - p)) = f p + t * (f q - f p)

theorem AffIso.seg {f : ℂ → ℂ} (hf : AffIso f) (P Q : ℂ) (L r : ℝ) :
    _root_.C2Core.seg (f P) (f Q) L r = f (_root_.C2Core.seg P Q L r) := by
  simp only [_root_.C2Core.seg]; rw [hf.2]

theorem affIso_rot (A u : ℂ) (hu : ‖u‖ = 1) : AffIso (fun w => A + u * w) :=
  ⟨fun p q => by rw [add_sub_add_left_eq_sub, ← mul_sub, norm_mul, hu, one_mul],
    fun p q t => by ring⟩

theorem affIso_conj {f : ℂ → ℂ} (hf : AffIso f) : AffIso (fun w => conj (f w)) :=
  ⟨fun p q => by rw [← map_sub, Complex.norm_conj, hf.1],
    fun p q t => by simp only [hf.2, map_add, map_mul, map_sub, Complex.conj_ofReal]⟩

/-- **Every plane triangle is congruent to each of its comparison triangles.** -/
theorem exists_cmp (x y z Z : ℂ) (hZ1 : ‖Z‖ = dist z x)
    (hZ2 : ‖Z - (dist x y : ℂ)‖ = dist y z) :
    ∃ f, AffIso f ∧ f x = 0 ∧ f y = (dist x y : ℂ) ∧ f z = Z := by
  rw [Complex.dist_eq] at hZ1 hZ2 ⊢
  rw [Complex.dist_eq] at hZ2
  rcases eq_or_ne x y with hxy | hxy
  · rcases eq_or_ne z x with hzx | hzx
    · have hZ : Z = 0 := by rw [hzx, sub_self, norm_zero] at hZ1; exact norm_eq_zero.1 hZ1
      refine ⟨fun w => -x + 1 * w, affIso_rot _ _ (by simp), by ring, ?_, ?_⟩
      · simp [hxy]
      · simp [hZ, hzx]
    · set u := Z / (z - x)
      have hzx' : ‖z - x‖ ≠ 0 := norm_ne_zero_iff.2 (sub_ne_zero.2 hzx)
      have hu : ‖u‖ = 1 := by rw [norm_div, hZ1, div_self hzx']
      refine ⟨fun w => -(u * x) + u * w, affIso_rot _ _ hu, by ring, by simp [hxy], ?_⟩
      simp only [u]; field_simp [sub_ne_zero.2 hzx]; ring
  set c : ℂ := (‖x - y‖ : ℂ)
  have hc0 : (‖x - y‖ : ℝ) ≠ 0 := norm_ne_zero_iff.2 (sub_ne_zero.2 hxy)
  set u := c / (y - x)
  have hu : ‖u‖ = 1 := by
    rw [norm_div, Complex.norm_real, Real.norm_eq_abs, abs_norm, norm_sub_rev y x, div_self hc0]
  set g : ℂ → ℂ := fun w => -(u * x) + u * w
  have hg := affIso_rot (-(u * x)) u hu
  have gx : g x = 0 := by simp only [g]; ring
  have gy : g y = c := by
    simp only [g, u]; field_simp [sub_ne_zero.2 hxy.symm]; ring
  have h1 : ‖g z‖ = ‖z - x‖ := by rw [← sub_zero (g z), ← gx, hg.1]
  have h2 : ‖g z - c‖ = ‖y - z‖ := by rw [← gy, hg.1, norm_sub_rev]
  -- `Z` and `g z` are both at distances `‖z − x‖`, `‖y − z‖` from `0`, `c`.
  have key : ∀ w : ℂ, ‖w‖ ^ 2 - ‖w - c‖ ^ 2 = 2 * ‖x - y‖ * w.re - ‖x - y‖ ^ 2 := by
    intro w; rw [normSq_eq, normSq_eq]; simp [c]; ring
  have hre : Z.re = (g z).re := by
    have e1 : ‖Z‖ ^ 2 = ‖g z‖ ^ 2 := by rw [hZ1, h1]
    have e2 : ‖Z - c‖ ^ 2 = ‖g z - c‖ ^ 2 := by rw [hZ2, h2]
    have : 2 * ‖x - y‖ * (Z.re - (g z).re) = 0 := by linarith [key Z, key (g z)]
    rcases mul_eq_zero.1 this with h | h
    · exact absurd (by linarith : ‖x - y‖ = 0) hc0
    · linarith
  have him : Z.im ^ 2 = (g z).im ^ 2 := by
    have a := normSq_eq Z; have b := normSq_eq (g z)
    rw [hZ1] at a; rw [h1] at b; rw [hre] at a; linarith
  rcases sq_eq_sq_iff_eq_or_eq_neg.1 him with him' | him'
  · exact ⟨g, hg, gx, gy, Complex.ext hre.symm him'.symm⟩
  · refine ⟨fun w => conj (g w), affIso_conj hg, by simp [gx], by simp [gy, c], ?_⟩
    exact Complex.ext (by simp [hre]) (by simp [him'])

/-- **The plane is `CAT0`**, with equality in every comparison. -/
theorem cat0_complex : CAT0 ℂ where
  geod x y := ⟨_, isGeod_line x y⟩
  comp x y z γ₁ γ₂ γ₃ h₁ h₂ h₃ Z hZ1 hZ2 i j s t hs hs' ht ht' := by
    obtain ⟨f, hf, fx, fy, fz⟩ := exists_cmp x y z Z hZ1 hZ2
    have bar : ∀ (k : Fin 3) (r : ℝ), 0 ≤ r → r ≤ ![dist x y, dist y z, dist z x] k →
        ![seg 0 (dist x y) (dist x y), seg (dist x y) Z (dist y z), seg Z 0 (dist z x)] k r =
          f (![γ₁, γ₂, γ₃] k r) := by
      intro k r hr hr'
      fin_cases k <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, Matrix.cons_val_zero,
          Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons] at hr' ⊢
      · rw [geod_complex h₁ hr hr', ← fx, ← fy, hf.seg]
      · rw [geod_complex h₂ hr hr', ← fy, ← fz, hf.seg]
      · rw [geod_complex h₃ hr hr', ← fz, ← fx, hf.seg]
    rw [bar i s hs hs', bar j t ht ht', hf.1, Complex.dist_eq]

end C2Core
