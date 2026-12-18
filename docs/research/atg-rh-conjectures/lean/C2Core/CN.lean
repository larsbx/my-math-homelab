/-
# `CAT0` is the literature's CAT(0): the CN-inequality definition

[Esk22, §5.3] (following Bruhat–Tits) defines a CAT(0) space as a complete geodesic
metric space in which every metric midpoint `m` of `x, y` satisfies, for every `z`,
  `d(z, m)² ≤ ½ d(z, x)² + ½ d(z, y)² − ¼ d(x, y)²`        (CN).
`eskCAT0_iff` proves this is exactly `CAT0 X ∧ CompleteSpace X`. So the comparison-triangle
definition used throughout `C2Core` agrees, provably, with the source's definition.

* `⇐`: CN at the midpoint of a geodesic is `CAT0.cn`; a metric midpoint lies on the
  geodesic obtained by concatenation (`IsGeod.concat`).
* `⇒` (Bruhat–Tits): CN on every subsegment makes `s ↦ d(q, β s)² − s²` midpoint convex;
  it is continuous, hence below its chord (`chord_of_midpoint`), which is Stewart's
  inequality (`stewart_of_cn`). Two applications of Stewart compare points on two
  consecutive sides, since the same two Stewart relations hold with equality in the plane
  (`pairComp_of_stewart`); `cat0_of_pair` finishes.
-/
import C2Core.Trees

namespace C2Core

open Set

variable {X : Type*} [MetricSpace X]

/-- CN at every metric midpoint, as in [Esk22, §5.3]. -/
def CNMid (X : Type*) [MetricSpace X] : Prop :=
  ∀ x y z m : X, dist m x = dist x y / 2 → dist m y = dist x y / 2 →
    dist z m ^ 2 ≤ dist z x ^ 2 / 2 + dist z y ^ 2 / 2 - dist x y ^ 2 / 4

/-- CAT(0) as defined in [Esk22, §5.3]: complete, geodesic, and CN. **Review:** a
transcription of [Esk22, §5.3] ("a complete geodesic metric space … for any quadruple
`x, y, z, m` such that `m` is a metric midpoint of `x` and `y` …"); "geodesic" is read as
"any two points are joined by a geodesic" (`IsGeod`). -/
def EskCAT0 (X : Type*) [MetricSpace X] : Prop :=
  CompleteSpace X ∧ (∀ x y : X, ∃ γ, IsGeod x y γ) ∧ CNMid X

/-! ### Midpoint convexity and continuity give the chord inequality -/

/-- A continuous, midpoint-convex function on `[a, b]` lies below its chord. -/
theorem chord_of_midpoint {φ : ℝ → ℝ} {a b : ℝ} (hab : a < b) (hc : ContinuousOn φ (Icc a b))
    (hm : ∀ x ∈ Icc a b, ∀ y ∈ Icc a b, φ ((x + y) / 2) ≤ (φ x + φ y) / 2) :
    ∀ t ∈ Icc a b, φ t ≤ φ a + (t - a) / (b - a) * (φ b - φ a) := by
  set ψ : ℝ → ℝ := fun t => φ t - (φ a + (t - a) / (b - a) * (φ b - φ a))
  have hba : b - a ≠ 0 := by linarith
  have hψc : ContinuousOn ψ (Icc a b) := hc.sub (by fun_prop)
  have hψm : ∀ x ∈ Icc a b, ∀ y ∈ Icc a b, ψ ((x + y) / 2) ≤ (ψ x + ψ y) / 2 := by
    intro x hx y hy
    have key : ψ ((x + y) / 2) - (ψ x + ψ y) / 2 = φ ((x + y) / 2) - (φ x + φ y) / 2 := by
      simp only [ψ]; field_simp; ring
    linarith [hm x hx y hy]
  have hψa : ψ a = 0 := by simp [ψ]
  have hψb : ψ b = 0 := by simp only [ψ]; rw [div_self hba]; ring
  obtain ⟨t₀, ht₀, hmax'⟩ := isCompact_Icc.exists_isMaxOn (nonempty_Icc.2 hab.le) hψc
  have hmax := isMaxOn_iff.1 hmax'
  have hle : ψ t₀ ≤ 0 := by
    by_contra hpos; push_neg at hpos
    rcases le_total (t₀ - a) (b - t₀) with h | h
    · have hy : 2 * t₀ - a ∈ Icc a b := ⟨by linarith [ht₀.1], by linarith⟩
      have := hψm a (left_mem_Icc.2 hab.le) _ hy
      rw [show (a + (2 * t₀ - a)) / 2 = t₀ by ring, hψa] at this
      linarith [hmax _ hy]
    · have hx : 2 * t₀ - b ∈ Icc a b := ⟨by linarith, by linarith [ht₀.2]⟩
      have := hψm _ hx b (right_mem_Icc.2 hab.le)
      rw [show (2 * t₀ - b + b) / 2 = t₀ by ring, hψb] at this
      linarith [hmax _ hx]
  intro t ht
  have := (hmax _ ht).trans hle
  simp only [ψ] at this
  linarith

/-- A geodesic is continuous on its parameter interval. -/
theorem IsGeod.continuousOn {x y : X} {γ : ℝ → X} (h : IsGeod x y γ) :
    ContinuousOn γ (Icc 0 (dist x y)) := by
  refine Metric.continuousOn_iff.2 fun s hs ε hε => ⟨ε, hε, fun t ht hd => ?_⟩
  rw [h.2.2 t s ht.1 ht.2 hs.1 hs.2, ← Real.dist_eq]; exact hd

/-- **Bruhat–Tits: CN gives Stewart's inequality** (the form `CAT0.stewart` has). -/
theorem stewart_of_cn (hc : CNMid X) {a b : X} {β : ℝ → X} (hβ : IsGeod a b β) (q : X)
    {s : ℝ} (hs : 0 ≤ s) (hs' : s ≤ dist a b) :
    dist q (β s) ^ 2 ≤ (1 - s / dist a b) * dist q a ^ 2 + s / dist a b * dist q b ^ 2 -
      s / dist a b * (1 - s / dist a b) * dist a b ^ 2 := by
  set L := dist a b
  rcases (hs.trans hs').eq_or_lt with hL | hL
  · have : s = 0 := by linarith
    subst this; rw [hβ.1]; simp
  set h : ℝ → ℝ := fun r => dist q (β r) ^ 2 - r ^ 2
  have hcont : ContinuousOn h (Icc 0 L) :=
    ((continuous_dist.comp_continuousOn (continuousOn_const.prodMk hβ.continuousOn)).pow 2).sub (continuousOn_id.pow 2)
  have hmid : ∀ x ∈ Icc 0 L, ∀ y ∈ Icc 0 L, h ((x + y) / 2) ≤ (h x + h y) / 2 := by
    have key : ∀ x ∈ Icc 0 L, ∀ y ∈ Icc 0 L, x ≤ y → h ((x + y) / 2) ≤ (h x + h y) / 2 := by
      intro x hx y hy hxy
      have dxy := hβ.2.2 x y hx.1 hx.2 hy.1 hy.2
      have d1 := hβ.2.2 ((x + y) / 2) x (by linarith [hx.1, hy.1]) (by linarith [hx.2, hy.2])
        hx.1 hx.2
      have d2 := hβ.2.2 ((x + y) / 2) y (by linarith [hx.1, hy.1]) (by linarith [hx.2, hy.2])
        hy.1 hy.2
      rw [abs_of_nonpos (by linarith)] at dxy
      rw [abs_of_nonneg (by linarith)] at d1
      rw [abs_of_nonpos (by linarith)] at d2
      have := hc (β x) (β y) q (β ((x + y) / 2)) (by linarith) (by linarith)
      rw [dxy] at this
      simp only [h]; nlinarith [this]
    intro x hx y hy
    rcases le_total x y with hxy | hxy
    · exact key x hx y hy hxy
    · simpa [add_comm] using key y hy x hx hxy
  have := chord_of_midpoint hL hcont hmid s ⟨hs, hs'⟩
  have hb : β L = b := hβ.2.1
  simp only [h, hβ.1, hb, sub_zero] at this
  have hL0 : L ≠ 0 := hL.ne'
  have e : s / L * (1 - s / L) * L ^ 2 = s * L - s ^ 2 := by field_simp
  rw [e]
  have e3 : s / L * L ^ 2 = s * L := by field_simp
  linarith [e3]

/-! ### Stewart twice gives comparison -/

/-- Stewart's relation in the plane, an identity. -/
theorem plane_stewart (P Q R : ℂ) (u : ℝ) :
    ‖R - (P + (u : ℂ) * (Q - P))‖ ^ 2 =
      (1 - u) * ‖R - P‖ ^ 2 + u * ‖R - Q‖ ^ 2 - u * (1 - u) * ‖Q - P‖ ^ 2 := by
  simp only [normSq_eq, Complex.sub_re, Complex.sub_im, Complex.add_re, Complex.add_im,
    Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im]
  ring

/-- **Stewart's inequality on every geodesic gives comparison on consecutive sides.** -/
theorem pairComp_of_stewart
    (hS : ∀ (a b : X) (β : ℝ → X), IsGeod a b β → ∀ (q : X) (s : ℝ), 0 ≤ s → s ≤ dist a b →
      dist q (β s) ^ 2 ≤ (1 - s / dist a b) * dist q a ^ 2 + s / dist a b * dist q b ^ 2 -
        s / dist a b * (1 - s / dist a b) * dist a b ^ 2) :
    PairComp X := by
  intro P Q R γ σ hγ hσ P' Q' R' hPQ hQR hRP s t hs0 hs1 ht0 ht1
  set c := dist P Q
  set a := dist Q R
  set b := dist R P
  set u := s / c
  set v := t / a
  have hu0 : 0 ≤ u := div_nonneg hs0 dist_nonneg
  have hu1 : u ≤ 1 := div_le_one_of_le₀ hs1 dist_nonneg
  have hv0 : 0 ≤ v := div_nonneg ht0 dist_nonneg
  have hv1 : v ≤ 1 := div_le_one_of_le₀ ht1 dist_nonneg
  have hsu : s = u * c := by
    rcases eq_or_ne c 0 with h | h
    · rw [h] at hs1; simp only [u, h, div_zero, zero_mul]; linarith
    · simp only [u]; field_simp
  -- In `X`: Stewart from `R` over `[P, Q]`, then from `γ s` over `[Q, R]`.
  have s1 := hS P Q γ hγ R s hs0 hs1
  have s2 := hS Q R σ hσ (γ s) t ht0 ht1
  rw [hγ.dist_right hs0 hs1, dist_comm (γ s) R] at s2
  rw [dist_comm R Q] at s1
  -- In the plane: the same relations hold with equality.
  set p := seg P' Q' c s
  have hp : p = P' + (u : ℂ) * (Q' - P') := rfl
  have e1 := plane_stewart P' Q' R' u
  rw [← hp, hPQ, norm_sub_rev R' P', hRP, hQR] at e1
  have hpQ : ‖p - Q'‖ = c - s := norm_seg_end hPQ hs0 hs1
  have e2 := plane_stewart Q' R' p v
  rw [hpQ, hQR, norm_sub_rev p R'] at e2
  have hr : seg Q' R' a t = Q' + (v : ℂ) * (R' - Q') := rfl
  rw [← hr] at e2
  have hcs : c - s = (1 - u) * c := by rw [hsu]; ring
  refine (pow_le_pow_iff_left₀ dist_nonneg (norm_nonneg _) two_ne_zero).1 ?_
  rw [e2, e1]
  rw [hcs] at s2 ⊢
  nlinarith [s1, s2, mul_le_mul_of_nonneg_left s1 hv0]

/-! ### The equivalence -/

/-- Concatenating geodesics through a point `m` with `d(x, m) + d(m, y) = d(x, y)`. -/
theorem IsGeod.concat {x m y : X} {γ₁ γ₂ : ℝ → X} (h₁ : IsGeod x m γ₁) (h₂ : IsGeod m y γ₂)
    (hm : dist x m + dist m y = dist x y) :
    IsGeod x y (fun r => if r ≤ dist x m then γ₁ r else γ₂ (r - dist x m)) := by
  set ℓ := dist x m
  have hℓ : 0 ≤ ℓ := dist_nonneg
  have h2 : 0 ≤ dist m y := dist_nonneg
  have cross : ∀ s t, 0 ≤ s → s ≤ ℓ → ℓ < t → t ≤ dist x y →
      dist (γ₁ s) (γ₂ (t - ℓ)) = t - s := by
    intro s t hs hs' ht ht'
    have a1 := h₁.dist_right hs hs'
    have a2 := h₂.dist_left (s := t - ℓ) (by linarith) (by linarith)
    have a3 := h₁.dist_left hs hs'
    have a4 := h₂.dist_right (s := t - ℓ) (by linarith) (by linarith)
    apply le_antisymm
    · calc _ ≤ dist (γ₁ s) m + dist m (γ₂ (t - ℓ)) := dist_triangle _ _ _
        _ = t - s := by rw [a1, a2]; ring
    · have := dist_triangle4 x (γ₁ s) (γ₂ (t - ℓ)) y
      rw [a3, a4] at this; linarith
  refine ⟨by simp [hℓ, h₁.1], ?_, fun s t hs hs' ht ht' => ?_⟩
  · rcases h2.eq_or_lt with h | h
    · have hmy : m = y := dist_eq_zero.1 h.symm
      simp only [show dist x y ≤ ℓ by linarith, if_true]
      rw [show dist x y = ℓ by linarith, h₁.2.1, hmy]
    · simp only [show ¬ dist x y ≤ ℓ by linarith, if_false]
      rw [show dist x y - ℓ = dist m y by linarith, h₂.2.1]
  · by_cases hsℓ : s ≤ ℓ <;> by_cases htℓ : t ≤ ℓ <;> simp only [hsℓ, htℓ, if_true, if_false]
    · exact h₁.2.2 s t hs hsℓ ht htℓ
    · push_neg at htℓ; rw [cross s t hs hsℓ htℓ ht', abs_of_nonpos (by linarith)]; ring
    · push_neg at hsℓ; rw [dist_comm, cross t s ht htℓ hsℓ hs', abs_of_nonneg (by linarith)]
    · push_neg at hsℓ htℓ
      rw [h₂.2.2 _ _ (by linarith) (by linarith) (by linarith) (by linarith)]; ring_nf

/-- A `CAT0` space satisfies CN at every metric midpoint. -/
theorem CAT0.cnMid (hX : CAT0 X) : CNMid X := by
  intro x y z m h1 h2
  obtain ⟨γ₁, g₁⟩ := hX.geod x m
  obtain ⟨γ₂, g₂⟩ := hX.geod m y
  have hxm : dist x m = dist x y / 2 := by rw [dist_comm]; exact h1
  have hc := g₁.concat g₂ (by rw [hxm, h2]; ring)
  have := hX.cn x y z _ hc
  simp only [hxm, le_refl, if_true] at this
  rwa [← hxm, g₁.2.1] at this

/-- **The comparison definition `CAT0` agrees with the CN definition of [Esk22, §5.3].** -/
theorem eskCAT0_iff : EskCAT0 X ↔ CAT0 X ∧ CompleteSpace X :=
  ⟨fun ⟨hC, hg, hc⟩ => ⟨cat0_of_pair hg (pairComp_of_stewart fun _ _ _ hβ q _ hs hs' =>
      stewart_of_cn hc hβ q hs hs'), hC⟩,
    fun ⟨hX, hC⟩ => ⟨hC, hX.geod, hX.cnMid⟩⟩

end C2Core
