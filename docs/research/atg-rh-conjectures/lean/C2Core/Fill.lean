/-
# R5 §4.4: the rectangle step

Four points `A, B, C, D` of a CAT(0) space with the side lengths `a, b, a, b` and the
diagonals `√(a² + b²)` of a rectangle span a flat rectangle: for geodesics `α : A → B` and
`δ : D → C`, `d(α p, δ q)² = (q − p)² + b²` (`CAT0.rectangle`). The proof follows R5:
Lemma 2.1 is sharp, so the diagonals share their midpoint `m` and (P1) is sharp at `m`;
(P1′) puts each side at its model distance from the far corners (`CAT0.rect_corner`);
Lemma 2.1 on `A, α p, δ p, D` bounds `d(α p, δ p)` below by `b`; and along `[D, C]` the
convex function `d(α p, δ q)² − (q − p)² − b²` vanishes at `0`, `p` and `a`.
-/
import C2Core.Flat

namespace C2Core

open Set

variable {X : Type*} [MetricSpace X]

/-- The rectangle hypotheses. -/
structure IsRect (A B C D : X) (a b : ℝ) : Prop where
  pos : 0 < a
  hb : 0 ≤ b
  ab : dist A B = a
  bc : dist B C = b
  cd : dist C D = a
  da : dist D A = b
  ac : dist A C ^ 2 = a ^ 2 + b ^ 2
  bd : dist B D ^ 2 = a ^ 2 + b ^ 2

/-- Relabelling `D, C, B, A` keeps a rectangle. -/
theorem IsRect.flip {A B C D : X} {a b : ℝ} (h : IsRect A B C D a b) : IsRect D C B A a b :=
  ⟨h.pos, h.hb, by rw [dist_comm, h.cd], by rw [dist_comm, h.bc], by rw [dist_comm, h.ab],
    by rw [dist_comm, h.da], by rw [dist_comm, h.bd], by rw [dist_comm, h.ac]⟩

/-- In `ℂ`: if `|Z| = a`, `|Z − c| = b` and `c² = a² + b²`, then `|c − (t/a) Z|² = c² − 2ta + t²`. -/
theorem corner_alg {Z : ℂ} {a b c : ℝ} (ha : 0 < a) (hZ1 : ‖Z‖ = a)
    (hZ2 : ‖Z - (c : ℂ)‖ = b) (hc : c ^ 2 = a ^ 2 + b ^ 2) (t : ℝ) :
    ‖(c : ℂ) - seg 0 Z a t‖ ^ 2 = c ^ 2 - 2 * t * a + t ^ 2 := by
  have n1 := congrArg (· ^ 2) hZ1
  have n2 := congrArg (· ^ 2) hZ2
  simp only [normSq_eq, Complex.sub_re, Complex.sub_im, Complex.ofReal_re,
    Complex.ofReal_im, sub_zero] at n1 n2
  have hre : c * Z.re = a ^ 2 := by nlinarith
  obtain ⟨μ, rfl⟩ : ∃ μ, t = μ * a := ⟨t / a, by field_simp⟩
  simp only [seg, mul_div_cancel_right₀ _ ha.ne', normSq_eq, Complex.sub_re, Complex.sub_im,
    Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, sub_zero, zero_add, zero_mul]
  linear_combination (-2 * μ) * hre + μ ^ 2 * n1

namespace CAT0

variable (hX : CAT0 X) {A B C D : X} {a b : ℝ} (h : IsRect A B C D a b)
include hX h

/-- The diagonals share their midpoint. -/
theorem rect_mid : hX.mid A C = hX.mid B D :=
  (quad_eq hX.midpointSpace A B C D (by rw [h.ac, h.bd, h.ab, h.bc, h.cd, h.da]; ring)).1

/-- Each point of `[A, B]` is at its model distance from `C` and from `D`. -/
theorem rect_corner {α : ℝ → X} (hα : IsGeod A B α) {p : ℝ} (hp : 0 ≤ p) (hp' : p ≤ a) :
    dist (α p) C ^ 2 = (a - p) ^ 2 + b ^ 2 ∧ dist (α p) D ^ 2 = p ^ 2 + b ^ 2 := by
  have hc0 : 0 < dist A C := by
    have := h.ac; nlinarith [dist_nonneg (x := A) (y := C), h.pos, sq_nonneg b]
  have hd0 : 0 < dist B D := by
    have := h.bd; nlinarith [dist_nonneg (x := B) (y := D), h.pos, sq_nonneg b]
  have hBD : dist B D = dist A C := by
    nlinarith [h.ac, h.bd, dist_nonneg (x := A) (y := C), dist_nonneg (x := B) (y := D)]
  constructor
  · -- triangle `A, C, B`, sharp at the midpoint of `[A, C]`
    obtain ⟨γ, hγ⟩ := hX.geod A C
    have hγ' := (hX.geod A C).choose_spec
    obtain ⟨σ', hσ'⟩ := hX.geod C B
    obtain ⟨Z, hZ1, hZ2⟩ := comparison_vertex (a := dist B A) (b := dist C B) (c := dist A C)
      dist_nonneg dist_nonneg dist_nonneg
      (by linarith [dist_triangle B C A, dist_comm C A, dist_comm B C])
      (by linarith [dist_triangle C A B, dist_comm A B, dist_comm C A])
      (by linarith [dist_triangle A B C, dist_comm A B, dist_comm B C])
    have heq : dist B ((hX.geod A C).choose (dist A C / 2)) ^ 2 =
        dist B A ^ 2 / 2 + dist B C ^ 2 / 2 - dist A C ^ 2 / 4 := by
      change dist B (hX.mid A C) ^ 2 = _
      rw [hX.rect_mid h, hX.dist_mid_left, hBD, dist_comm B A, h.ab, h.bc]
      nlinarith [h.ac]
    have := (hX.p1_eq hγ' hα hσ' hZ1 hZ2 hc0 heq).1 (dist A C) hc0.le le_rfl p hp
      (by rw [h.ab]; exact hp')
    rw [hγ'.2.1, dist_comm] at this
    rw [this, dist_comm B A, h.ab] at *
    rw [corner_alg h.pos hZ1 (by rw [hZ2, dist_comm, h.bc]) h.ac p, h.ac]
    ring
  · -- triangle `B, D, A`, sharp at the midpoint of `[B, D]`
    have hγ' := (hX.geod B D).choose_spec
    obtain ⟨σ', hσ'⟩ := hX.geod D A
    have hσ := hα.symm
    rw [dist_comm A B] at hσ
    obtain ⟨Z, hZ1, hZ2⟩ := comparison_vertex (a := dist A B) (b := dist D A) (c := dist B D)
      dist_nonneg dist_nonneg dist_nonneg
      (by linarith [dist_triangle A D B, dist_comm D B, dist_comm A D])
      (by linarith [dist_triangle D B A, dist_comm B A, dist_comm D B])
      (by linarith [dist_triangle B A D, dist_comm B A, dist_comm A D])
    have heq : dist A ((hX.geod B D).choose (dist B D / 2)) ^ 2 =
        dist A B ^ 2 / 2 + dist A D ^ 2 / 2 - dist B D ^ 2 / 4 := by
      change dist A (hX.mid B D) ^ 2 = _
      rw [← hX.rect_mid h, hX.dist_mid_left, ← hBD, h.ab, dist_comm A D, h.da]
      nlinarith [h.bd]
    have := (hX.p1_eq hγ' hσ hσ' (by rw [hZ1, dist_comm]) hZ2 hd0 heq).1 (dist B D) hd0.le
      le_rfl (a - p) (by linarith) (by rw [dist_comm, h.ab]; linarith)
    rw [hγ'.2.1, dist_comm B A, h.ab, sub_sub_cancel, dist_comm] at this
    rw [this, corner_alg h.pos (by rw [hZ1, h.ab]) (by rw [hZ2, h.da]) h.bd (a - p), h.bd]
    ring

/-- **The rectangle step** [R5, §4.4]. -/
theorem rectangle {α δ : ℝ → X} (hα : IsGeod A B α) (hδ : IsGeod D C δ) :
    ∀ p, 0 ≤ p → p ≤ a → ∀ q, 0 ≤ q → q ≤ a →
      dist (α p) (δ q) ^ 2 = (q - p) ^ 2 + b ^ 2 := by
  have hDC : dist D C = a := by rw [dist_comm, h.cd]
  intro p hp hp' q hq hq'
  -- `δ q` against the corners `A`, `B`
  have hF : ∀ q, 0 ≤ q → q ≤ a →
      dist (δ q) B ^ 2 = (a - q) ^ 2 + b ^ 2 ∧ dist (δ q) A ^ 2 = q ^ 2 + b ^ 2 :=
    fun q hq hq' => hX.rect_corner h.flip hδ hq hq'
  -- the endpoints `p = 0` and `p = a`
  rcases hp.eq_or_lt with rfl | hp0
  · rw [hα.1, dist_comm, (hF q hq hq').2]; ring
  rcases hp'.eq_or_lt with rfl | hpa
  · rw [show p = dist A B from h.ab.symm, hα.2.1, dist_comm, (hF q hq hq').1, h.ab]
    ring
  -- `φ q = d(α p, δ q)² − (q − p)² − b²` is convex on `[0, a]`
  have hφ : ConvexOn ℝ (Icc 0 a) fun q => dist (α p) (δ q) ^ 2 - (q - p) ^ 2 - b ^ 2 := by
    have hlin : ConvexOn ℝ (Icc 0 a) fun q => 2 * p * q - p ^ 2 - b ^ 2 := by
      refine ⟨convex_Icc _ _, fun x _ y _ s t _ _ hst => le_of_eq ?_⟩
      simp only [smul_eq_mul]
      linear_combination (p ^ 2 + b ^ 2) * hst
    have := hX.convex_dist_sq hδ (α p)
    rw [hDC] at this
    exact (this.add hlin).congr fun q _ => by simp only [Pi.add_apply]; ring
  have hE := hX.rect_corner h hα hp hp'
  have z0 : dist (α p) (δ 0) ^ 2 - (0 - p) ^ 2 - b ^ 2 = 0 := by
    rw [hδ.1, hE.2]; ring
  have za : dist (α p) (δ a) ^ 2 - (a - p) ^ 2 - b ^ 2 = 0 := by
    rw [← hDC, hδ.2.1, hE.1, hDC]; ring
  -- below by Lemma 2.1 on `A, α p, δ p, D`
  have hlow : b ^ 2 ≤ dist (α p) (δ p) ^ 2 := by
    have q4 := quad_ineq hX.midpointSpace A (α p) (δ p) D
    have e1 := hα.dist_left hp (by rw [h.ab]; exact hp')
    have e2 := hδ.dist_left hp (by rw [hDC]; exact hp')
    have f1 := (hF p hp hp').2
    rw [dist_comm A (δ p), f1, hE.2, e1, dist_comm (δ p) D, e2, h.da] at q4
    linarith
  -- above by convexity, so `φ p = 0`, so `φ ≡ 0`
  have m0 : (0 : ℝ) ∈ Icc 0 a := ⟨le_rfl, h.pos.le⟩
  have ma : a ∈ Icc 0 a := ⟨h.pos.le, le_rfl⟩
  have hup := Rectangle.three_point hφ m0 ma hp0 hpa
  simp only at hup
  rw [z0, za] at hup
  have zp : dist (α p) (δ p) ^ 2 - (p - p) ^ 2 - b ^ 2 = 0 := by
    apply le_antisymm
    · nlinarith [h.pos]
    · nlinarith [hlow]
  have := zero_of_convex_nonpos hφ (fun q hq => by
      rcases hq.1.eq_or_lt with rfl | hq0
      · exact z0.le
      rcases hq.2.eq_or_lt with rfl | hqa
      · exact za.le
      have := Rectangle.three_point hφ m0 ma hq0 hqa
      simp only at this
      rw [z0, za] at this
      nlinarith [h.pos]) hp0 hpa zp q ⟨hq, hq'⟩
  simp only at this
  linarith

end CAT0

end C2Core
