/-
# Testing the definition `CAT0`: trees are CAT(0), the ℓ∞ plane is not

`CAT0` (in `CAT0.lean`) is the central modelling choice. `cat0_real` only tests it on the
line, where every comparison is an equality. Here:

* **Positive (branching):** every geodesic space satisfying Gromov's four-point condition
  (an ℝ-tree) is `CAT0` (`cat0_of_fourPoint`), so the definition admits spaces that branch.
  The proof is the standard one: geodesics from a common vertex agree up to the Gromov
  product (`FourPoint.fellow`), and a tree triangle is no fatter than its comparison
  triangle (`FourPoint.vertex`). The tripod instance is in `Tripod.lean`.
* **Negative:** the plane with the sup metric is not `CAT0` (`not_cat0_sup`): a geodesic
  through `(1, 1)` from `(0, 0)` to `(2, 0)` violates the CN inequality at `(1, −1)`. So the
  definition is not vacuous on non-unique geodesics.
-/
import C2Core.Flat

namespace C2Core

variable {X : Type*} [MetricSpace X]

/-- Gromov's four-point condition with `δ = 0`. -/
def FourPoint (X : Type*) [MetricSpace X] : Prop :=
  ∀ p q r u : X, dist p q + dist r u ≤ max (dist p r + dist q u) (dist p u + dist q r)

/-- Geodesics from a common vertex `v` agree up to the Gromov product `(y|z)_v`. -/
theorem FourPoint.fellow (h4 : FourPoint X) {v y z : X} {γ σ : ℝ → X} (hγ : IsGeod v y γ)
    (hσ : IsGeod v z σ) {s : ℝ} (hs : 0 ≤ s)
    (hg : 2 * s ≤ dist v y + dist v z - dist y z) : γ s = σ s := by
  have t1 := dist_triangle v y z
  have t2 := dist_triangle v z y
  have hsc : s ≤ dist v y := by linarith [dist_comm z y]
  have hse : s ≤ dist v z := by linarith [dist_comm z y]
  have h1 := hγ.dist_left hs hsc
  have h2 := hγ.dist_right hs hsc
  have h3 := hσ.dist_left hs hse
  have h4' := hσ.dist_right hs hse
  have e1 := h4 y (σ s) v z
  have m1 : max (dist y v + dist (σ s) z) (dist y z + dist (σ s) v) ≤
      dist v y + dist v z - s :=
    max_le (by rw [dist_comm y v, h4']; linarith) (by rw [dist_comm (σ s) v, h3]; linarith)
  have e2 := h4 (γ s) (σ s) v y
  have m2 : max (dist (γ s) v + dist (σ s) y) (dist (γ s) y + dist (σ s) v) ≤ dist v y :=
    max_le (by rw [dist_comm (γ s) v, h1, dist_comm (σ s) y]; linarith)
      (by rw [h2, dist_comm (σ s) v, h3]; linarith)
  exact dist_eq_zero.1 (le_antisymm (by linarith) dist_nonneg)

/-- **A tree triangle is no fatter than its comparison triangle**, for points on two sides
from a common vertex `v`, with the comparison triangle `V, Y, Z` anywhere in `ℂ`. -/
theorem FourPoint.vertex (h4 : FourPoint X) {v y z : X} {γ σ : ℝ → X} (hγ : IsGeod v y γ)
    (hσ : IsGeod v z σ) {a b : ℝ} (ha0 : 0 ≤ a) (ha1 : a ≤ dist v y) (hb0 : 0 ≤ b)
    (hb1 : b ≤ dist v z) {V Y Z : ℂ} (hY : ‖Y - V‖ = dist v y) (hZ : ‖Z - V‖ = dist v z)
    (hYZ : ‖Y - Z‖ = dist y z) :
    dist (γ a) (σ b) ≤ ‖seg V Y (dist v y) a - seg V Z (dist v z) b‖ := by
  set c := dist v y
  set e := dist v z
  set f := dist y z
  set g := (c + e - f) / 2
  have t1 := dist_triangle y v z
  have t2 := dist_triangle v y z
  have t3 := dist_triangle v z y
  have hg0 : 0 ≤ g := by simp only [g, c, e, f]; linarith [dist_comm y v]
  have hgc : g ≤ c := by simp only [g, c, e, f]; linarith [dist_comm z y]
  have hge : g ≤ e := by simp only [g, c, e, f]; linarith [dist_comm z y]
  have hP := norm_seg_start hY ha0 ha1
  have hQ := norm_seg_start hZ hb0 hb1
  have hg2 : 2 * g = c + e - f := by simp only [g]; ring
  have hlow := norm_sub_norm_le (seg V Z e b - V) (seg V Y c a - V)
  have hlow' := norm_sub_norm_le (seg V Y c a - V) (seg V Z e b - V)
  rw [hP, hQ, sub_sub_sub_cancel_right, norm_sub_rev] at hlow
  rw [hP, hQ, sub_sub_sub_cancel_right] at hlow'
  by_cases hA : a ≤ g ∧ a ≤ b
  · rw [h4.fellow hγ hσ ha0 (by linarith [hA.1]), hσ.2.2 a b ha0 (hA.2.trans hb1) hb0 hb1,
      abs_of_nonpos (by linarith [hA.2])]
    linarith
  by_cases hB : b ≤ g ∧ b ≤ a
  · rw [← h4.fellow hγ hσ hb0 (by linarith [hB.1]), hγ.2.2 a b ha0 ha1 hb0 (hB.2.trans ha1),
      abs_of_nonneg (by linarith [hB.2])]
    linarith
  have hag : g < a := by
    by_contra h; push_neg at h
    exact hB ⟨by linarith [not_and_or.1 hA |>.resolve_left (not_not.2 h)], by
      linarith [not_and_or.1 hA |>.resolve_left (not_not.2 h)]⟩
  have hbg : g < b := by
    by_contra h; push_neg at h
    exact hB ⟨h, by by_contra h'; push_neg at h'; exact hA ⟨by linarith, h'.le⟩⟩
  have hc : 0 < c := by linarith
  have he : 0 < e := by linarith
  have hm := h4.fellow hγ hσ hg0 (by simp only [g]; linarith)
  have hd : dist (γ a) (σ b) ≤ (a - g) + (b - g) := by
    calc dist (γ a) (σ b) ≤ dist (γ a) (γ g) + dist (γ g) (σ b) := dist_triangle _ _ _
      _ = (a - g) + (b - g) := by
        rw [hγ.2.2 a g ha0 ha1 hg0 hgc, hm, hσ.2.2 g b hg0 hge hb0 hb1,
          abs_of_nonneg (by linarith), abs_of_nonpos (by linarith), neg_sub]
  refine hd.trans ((pow_le_pow_iff_left₀ (by linarith) (norm_nonneg _) two_ne_zero).1 ?_)
  set u := a / c
  set w := b / e
  have hu : a = u * c := (div_mul_cancel₀ _ hc.ne').symm
  have hw : b = w * e := (div_mul_cancel₀ _ he.ne').symm
  have hu1 : u ≤ 1 := (div_le_one hc).2 ha1
  have hw1 : w ≤ 1 := (div_le_one he).2 hb1
  have hdiff : seg V Y c a - seg V Z e b = (u : ℂ) * (Y - V) - (w : ℂ) * (Z - V) := by
    simp only [seg, u, w]; ring
  have hn : ‖(u : ℂ) * (Y - V) - (w : ℂ) * (Z - V)‖ ^ 2 = u ^ 2 * ‖Y - V‖ ^ 2 +
      w ^ 2 * ‖Z - V‖ ^ 2 - u * w * (‖Y - V‖ ^ 2 + ‖Z - V‖ ^ 2 - ‖Y - Z‖ ^ 2) := by
    simp only [normSq_eq, Complex.sub_re, Complex.sub_im, Complex.mul_re, Complex.mul_im,
      Complex.ofReal_re, Complex.ofReal_im]
    ring
  rw [hdiff, hn, hY, hZ, hYZ]
  have hf : f = c + e - 2 * g := by simp only [g]; ring
  have key : u ^ 2 * c ^ 2 + w ^ 2 * e ^ 2 - u * w * (c ^ 2 + e ^ 2 - f ^ 2) -
      (a + b - 2 * g) ^ 2 = 4 * g * ((u * c - g) * (1 - w) + (w * e - g) * (1 - u) +
        g * (1 - u) * (1 - w)) := by
    rw [hf, hu, hw]; ring
  have : 0 ≤ 4 * g * ((u * c - g) * (1 - w) + (w * e - g) * (1 - u) +
      g * (1 - u) * (1 - w)) := by
    have h1 : 0 ≤ u * c - g := by linarith
    have h2 : 0 ≤ w * e - g := by linarith
    have h3 : 0 ≤ 1 - u := by linarith
    have h4 : 0 ≤ 1 - w := by linarith
    positivity
  linarith

/-- Two consecutive sides `[P, Q]`, `[Q, R]` of a tree triangle, comparison `P̄, Q̄, R̄`. -/
theorem FourPoint.pair (h4 : FourPoint X) {P Q R : X} {γ σ : ℝ → X} (hγ : IsGeod P Q γ)
    (hσ : IsGeod Q R σ) {P' Q' R' : ℂ} (hPQ : ‖Q' - P'‖ = dist P Q) (hQR : ‖R' - Q'‖ = dist Q R)
    (hRP : ‖P' - R'‖ = dist R P) {s t : ℝ} (hs0 : 0 ≤ s) (hs1 : s ≤ dist P Q) (ht0 : 0 ≤ t)
    (ht1 : t ≤ dist Q R) :
    dist (γ s) (σ t) ≤ ‖seg P' Q' (dist P Q) s - seg Q' R' (dist Q R) t‖ := by
  have hv := h4.vertex hγ.symm hσ (a := dist P Q - s) (by linarith) (by rw [dist_comm]; linarith)
    ht0 ht1 (V := Q') (Y := P') (Z := R') (by rw [norm_sub_rev, hPQ, dist_comm]) hQR
    (by rw [hRP, dist_comm])
  rw [sub_sub_cancel, dist_comm Q P, seg_symm hPQ] at hv
  exact hv

/-- One side against itself: comparison is an isometry of the side. -/
theorem side_self {P Q : X} {γ : ℝ → X} (hγ : IsGeod P Q γ) {P' Q' : ℂ}
    (hPQ : ‖Q' - P'‖ = dist P Q) {s t : ℝ} (hs0 : 0 ≤ s) (hs1 : s ≤ dist P Q) (ht0 : 0 ≤ t)
    (ht1 : t ≤ dist P Q) :
    dist (γ s) (γ t) ≤ ‖seg P' Q' (dist P Q) s - seg P' Q' (dist P Q) t‖ := by
  rw [hγ.2.2 s t hs0 hs1 ht0 ht1]
  rcases eq_or_ne (dist P Q) 0 with h | h
  · have : s = 0 := by linarith
    have : t = 0 := by linarith
    subst_vars; simp
  · rw [norm_seg_sub hPQ h]

/-- Comparison for two consecutive sides `[P, Q]`, `[Q, R]` of every triangle, with the
comparison triangle `P', Q', R'` anywhere in `ℂ`. -/
def PairComp (X : Type*) [MetricSpace X] : Prop :=
  ∀ (P Q R : X) (γ σ : ℝ → X), IsGeod P Q γ → IsGeod Q R σ → ∀ P' Q' R' : ℂ,
    ‖Q' - P'‖ = dist P Q → ‖R' - Q'‖ = dist Q R → ‖P' - R'‖ = dist R P → ∀ s t : ℝ,
    0 ≤ s → s ≤ dist P Q → 0 ≤ t → t ≤ dist Q R →
    dist (γ s) (σ t) ≤ ‖seg P' Q' (dist P Q) s - seg Q' R' (dist Q R) t‖

/-- **`CAT0` from comparison on consecutive sides**: the other cases are a side against
itself, or a consecutive pair read backwards. -/
theorem cat0_of_pair (hg : ∀ x y : X, ∃ γ, IsGeod x y γ) (hp : PairComp X) : CAT0 X where
  geod := hg
  comp x y z γ₁ γ₂ γ₃ h₁ h₂ h₃ Z hZ1 hZ2 i j s t hs hs' ht ht' := by
    have e0 : ‖((dist x y : ℝ) : ℂ) - 0‖ = dist x y := by simp
    have e1 : ‖Z - ((dist x y : ℝ) : ℂ)‖ = dist y z := hZ2
    have e2 : ‖(0 : ℂ) - Z‖ = dist z x := by rw [zero_sub, norm_neg, hZ1]
    fin_cases i <;> fin_cases j <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
      Matrix.tail_cons] at hs' ht' ⊢
    · exact side_self h₁ e0 hs hs' ht ht'
    · exact hp _ _ _ _ _ h₁ h₂ _ _ _ e0 e1 e2 s t hs hs' ht ht'
    · rw [dist_comm, norm_sub_rev]; exact hp _ _ _ _ _ h₃ h₁ _ _ _ e2 e0 e1 t s ht ht' hs hs'
    · rw [dist_comm, norm_sub_rev]; exact hp _ _ _ _ _ h₁ h₂ _ _ _ e0 e1 e2 t s ht ht' hs hs'
    · exact side_self h₂ e1 hs hs' ht ht'
    · exact hp _ _ _ _ _ h₂ h₃ _ _ _ e1 e2 e0 s t hs hs' ht ht'
    · exact hp _ _ _ _ _ h₃ h₁ _ _ _ e2 e0 e1 s t hs hs' ht ht'
    · rw [dist_comm, norm_sub_rev]; exact hp _ _ _ _ _ h₂ h₃ _ _ _ e1 e2 e0 t s ht ht' hs hs'
    · exact side_self h₃ e2 hs hs' ht ht'

/-- **ℝ-trees are `CAT0`**: a geodesic space with the four-point condition. -/
theorem cat0_of_fourPoint (hg : ∀ x y : X, ∃ γ, IsGeod x y γ) (h4 : FourPoint X) : CAT0 X :=
  cat0_of_pair hg fun _ _ _ _ _ hγ hσ _ _ _ hPQ hQR hRP _ _ hs0 hs1 ht0 ht1 =>
    h4.pair hγ hσ hPQ hQR hRP hs0 hs1 ht0 ht1

/-! ### Non-example: the sup-metric plane -/

theorem dist_sup2 (a b c d : ℝ) :
    dist (![a, b] : Fin 2 → ℝ) ![c, d] = max |a - c| |b - d| := by
  refine le_antisymm ((dist_pi_le_iff (by positivity)).2 fun k => ?_) (max_le ?_ ?_)
  · fin_cases k <;> simp [Real.dist_eq]
  · simpa [Real.dist_eq] using dist_le_pi_dist (![a, b] : Fin 2 → ℝ) ![c, d] 0
  · simpa [Real.dist_eq] using dist_le_pi_dist (![a, b] : Fin 2 → ℝ) ![c, d] 1

/-- **`CAT0` rejects ℓ∞²**: the geodesic `t ↦ (t, min t (2 − t))` from `(0,0)` to `(2,0)` has
midpoint `(1,1)`, at distance `2` from `(1,−1)`, against CN's bound `0`. -/
theorem not_cat0_sup : ¬ CAT0 (Fin 2 → ℝ) := by
  intro hX
  set γ : ℝ → Fin 2 → ℝ := fun t => ![t, min t (2 - t)]
  have hxy : dist (![0, 0] : Fin 2 → ℝ) ![2, 0] = 2 := by rw [dist_sup2]; norm_num
  have hγ : IsGeod ![0, 0] ![2, 0] γ := by
    refine ⟨by simp [γ], by rw [hxy]; simp [γ], fun s t _ _ _ _ => ?_⟩
    simp only [γ]
    rw [dist_sup2, max_eq_left]
    have := abs_min_sub_min_le_max s (2 - s) t (2 - t)
    rwa [show 2 - s - (2 - t) = -(s - t) by ring, abs_neg, max_self] at this
  have h := hX.cn _ _ ![1, -1] γ hγ
  rw [hxy, show (2 : ℝ) / 2 = 1 by norm_num] at h
  simp only [γ, dist_sup2] at h
  norm_num at h

end C2Core
