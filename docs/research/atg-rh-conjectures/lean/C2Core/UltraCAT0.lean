/-
# Ultralimits of CAT(0) spaces are CAT(0)

[BH, II.3.10], for the `CAT0` of `CAT0.lean`. Every geodesic of the ultralimit is the limit
of chosen geodesics of the `X k` (`geod_eq`, from Stewart's inequality), so its comparison
inequalities are limits of those in the `X k`; the comparison distance is a quadratic form
in the side lengths (`norm_comb_sq`), hence continuous.

* `CAT0.stewart_ratio`: Stewart's inequality at the point at ratio `ρ` of a geodesic.
* `UData.rp`: the point at ratio `ρ` on the chosen geodesics, `UData.geod_exists`.
* `UData.geod_eq`: every geodesic of the ultralimit runs through those points.
* `UData.cat0`: the ultralimit is CAT(0).
-/
import C2Core.Ultra
import C2Core.Flat

namespace C2Core

open Filter Topology

theorem CAT0.stewart_ratio {X : Type*} [MetricSpace X] (hX : CAT0 X) {a b : X} {β : ℝ → X}
    (hβ : IsGeod a b β) (q : X) {ρ : ℝ} (h0 : 0 ≤ ρ) (h1 : ρ ≤ 1) :
    dist q (β (ρ * dist a b)) ^ 2 ≤ (1 - ρ) * dist q a ^ 2 + ρ * dist q b ^ 2 -
      ρ * (1 - ρ) * dist a b ^ 2 := by
  rcases (dist_nonneg (x := a) (y := b)).eq_or_lt with h | h
  · have hab : a = b := dist_eq_zero.1 h.symm
    subst hab
    rw [← h, mul_zero, hβ.1]
    nlinarith
  · have := hX.stewart hβ q (s := ρ * dist a b) (by positivity) (by nlinarith)
    rwa [mul_div_assoc, div_self h.ne', mul_one] at this

/-! ### Comparison triangles by ratios -/

/-- Side `i` of the comparison triangle `0, c, Z` at ratio `ρ` is `cα i ρ · c + cβ i ρ · Z`. -/
def cα : Fin 3 → ℝ → ℝ := ![fun ρ => ρ, fun ρ => 1 - ρ, fun _ => 0]
def cβ : Fin 3 → ℝ → ℝ := ![fun _ => 0, fun ρ => ρ, fun ρ => 1 - ρ]

theorem seg_ratio {c A B : ℝ} {Z : ℂ} (hc : 0 ≤ c) (hA : ‖Z‖ = A) (hB : ‖Z - (c : ℂ)‖ = B)
    (i : Fin 3) (ρ : ℝ) :
    ![seg 0 c c, seg c Z B, seg Z 0 A] i (ρ * ![c, B, A] i) =
      (cα i ρ : ℂ) * c + (cβ i ρ : ℂ) * Z := by
  fin_cases i <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons, cα, cβ]
  · rw [seg_mul (by simp [abs_of_nonneg hc])]; push_cast; ring
  · rw [seg_mul hB]; push_cast; ring
  · rw [seg_mul (by simpa using hA)]; push_cast; ring

/-- The comparison distance as a quadratic form in the side lengths. -/
def Ψ (u v c A B : ℝ) : ℝ := u ^ 2 * c ^ 2 + u * v * (A ^ 2 - B ^ 2 + c ^ 2) + v ^ 2 * A ^ 2

theorem norm_comb_sq (c : ℝ) (Z : ℂ) (u v : ℝ) :
    ‖(u : ℂ) * c + (v : ℂ) * Z‖ ^ 2 = Ψ u v c ‖Z‖ ‖Z - (c : ℂ)‖ := by
  simp only [Ψ, normSq_eq, Complex.add_re, Complex.add_im, Complex.mul_re, Complex.mul_im,
    Complex.sub_re, Complex.sub_im, Complex.ofReal_re, Complex.ofReal_im]
  ring

theorem comb_sub (c : ℝ) (Z : ℂ) (a b a' b' : ℝ) :
    ((a : ℂ) * c + (b : ℂ) * Z) - ((a' : ℂ) * c + (b' : ℂ) * Z) =
      ((a - a' : ℝ) : ℂ) * c + ((b - b' : ℝ) : ℂ) * Z := by push_cast; ring

theorem Ψ_smul (u v c A B r : ℝ) : r ^ 2 * Ψ u v c A B = Ψ u v (r * c) (r * A) (r * B) := by
  simp only [Ψ]; ring

universe u

namespace UData

variable {D : UData.{u}} (hX : ∀ k, CAT0 (D.X k))
include hX

/-- The chosen geodesics of `X k`. -/
noncomputable def geo (k : ℕ) (a b : D.X k) : ℝ → D.X k := ((hX k).geod a b).choose

theorem geo_spec (k : ℕ) (a b : D.X k) : IsGeod a b (geo hX k a b) :=
  ((hX k).geod a b).choose_spec

/-- The point at ratio `ρ` on the chosen geodesics from `x k` to `y k`. -/
noncomputable def rp (x y : ∀ k, D.X k) (ρ : ℝ) : ∀ k, D.X k :=
  fun k => geo hX k (x k) (y k) (ρ * dist (x k) (y k))

theorem dist_rp (x y : ∀ k, D.X k) {ρ ρ' : ℝ} (h0 : 0 ≤ ρ) (h1 : ρ ≤ 1) (h0' : 0 ≤ ρ')
    (h1' : ρ' ≤ 1) (k : ℕ) :
    dist (rp hX x y ρ k) (rp hX x y ρ' k) = |ρ - ρ'| * dist (x k) (y k) := by
  have hd := dist_nonneg (x := x k) (y := y k)
  rw [rp, rp, (geo_spec hX k _ _).2.2 _ _ (by positivity) (by nlinarith) (by positivity)
    (by nlinarith), ← sub_mul, abs_mul, abs_of_nonneg hd]

theorem rp_zero (x y : ∀ k, D.X k) : rp hX x y 0 = x :=
  funext fun k => by simp only [rp, zero_mul]; exact (geo_spec hX k _ _).1

theorem rp_one (x y : ∀ k, D.X k) : rp hX x y 1 = y :=
  funext fun k => by simp only [rp, one_mul]; exact (geo_spec hX k _ _).2.1

theorem bdd_rp {x y : ∀ k, D.X k} (hx : D.Bdd x) (hy : D.Bdd y) {ρ : ℝ} (h0 : 0 ≤ ρ)
    (h1 : ρ ≤ 1) : D.Bdd (rp hX x y ρ) := by
  obtain ⟨S, hS⟩ := bdd_pair hx hy
  obtain ⟨R, hR⟩ := hx
  refine ⟨S + R, fun k => ?_⟩
  have e := dist_rp hX x y le_rfl zero_le_one h0 h1 k
  rw [rp_zero, zero_sub, abs_neg, abs_of_nonneg h0] at e
  have t := rdist_triangle k (rp hX x y ρ k) (x k) (D.o k)
  have hs := (abs_le.1 (hS k)).2
  have : D.r k * dist (rp hX x y ρ k) (x k) ≤ S := by
    rw [dist_comm, e, mul_left_comm]
    nlinarith [rdist_nonneg k (x k) (y k)]
  linarith [hR k]

/-- Clamp to `[0, 1]`. -/
def cl (t : ℝ) : ℝ := max 0 (min 1 t)

omit hX in
theorem cl_nonneg (t : ℝ) : 0 ≤ cl t := le_max_left _ _

omit hX in
theorem cl_le_one (t : ℝ) : cl t ≤ 1 := max_le zero_le_one (min_le_left _ _)

omit hX in
theorem cl_of {t : ℝ} (h0 : 0 ≤ t) (h1 : t ≤ 1) : cl t = t := by
  simp [cl, min_eq_right h1, max_eq_right h0]

/-- The ultralimit is geodesic: limits of the chosen geodesics. -/
theorem geod_exists (p q : D.Ult) : ∃ σ, IsGeod p q σ := by
  obtain ⟨x, hx, rfl⟩ := exists_pt p
  obtain ⟨y, hy, rfl⟩ := exists_pt q
  set L := dist (pt x hx) (pt y hy) with hL
  have hb := fun t => bdd_rp hX hx hy (cl_nonneg (t / L)) (cl_le_one (t / L))
  refine ⟨fun t => pt _ (hb t), ?_, ?_, ?_⟩
  · simp only [zero_div, cl_of le_rfl zero_le_one]
    exact pt_congr _ _ (rp_zero hX x y)
  · rcases (show (0 : ℝ) ≤ L from dist_nonneg).eq_or_lt with h | h
    · have e : cl (L / L) = 0 := by rw [← h, div_zero, cl_of le_rfl zero_le_one]
      show pt (rp hX x y (cl (L / L))) (hb L) = pt y hy
      rw [pt_congr _ hx (show rp hX x y (cl (L / L)) = x by rw [e, rp_zero])]
      exact dist_eq_zero.1 h.symm
    · have e : cl (L / L) = 1 := by rw [div_self h.ne', cl_of zero_le_one le_rfl]
      exact pt_congr _ _ (show rp hX x y (cl (L / L)) = y by rw [e, rp_one])
  · intro s t hs hs' ht ht'
    rcases (show (0 : ℝ) ≤ L from dist_nonneg).eq_or_lt with h | h
    · have : s = 0 := by linarith
      have : t = 0 := by linarith
      subst s t; simp
    · have hsL : 0 ≤ s / L := div_nonneg hs h.le
      have htL : 0 ≤ t / L := div_nonneg ht h.le
      have hs1 : s / L ≤ 1 := (div_le_one h).2 hs'
      have ht1 : t / L ≤ 1 := (div_le_one h).2 ht'
      simp only [cl_of hsL hs1, cl_of htL ht1]
      refine dist_pt_eq _ _ ?_
      have := (tendsto_dist hx hy).const_mul |s / L - t / L|
      rw [← hL, ← sub_div, abs_div, abs_of_pos h, div_mul_cancel₀ _ h.ne'] at this
      refine this.congr fun k => ?_
      rw [dist_rp hX x y hsL hs1 htL ht1, ← sub_div, abs_div, abs_of_pos h]
      ring

/-- **Uniqueness.** Every geodesic of the ultralimit passes through the limit points of the
chosen geodesics, by Stewart's inequality in the `X k`. -/
theorem geod_eq {x y : ∀ k, D.X k} (hx : D.Bdd x) (hy : D.Bdd y) {σ : ℝ → D.Ult}
    (hσ : IsGeod (pt x hx) (pt y hy) σ) {s : ℝ} (hs0 : 0 ≤ s)
    (hs1 : s ≤ dist (pt x hx) (pt y hy)) (h0 : 0 ≤ s / dist (pt x hx) (pt y hy))
    (h1 : s / dist (pt x hx) (pt y hy) ≤ 1) :
    σ s = pt (rp hX x y (s / dist (pt x hx) (pt y hy))) (bdd_rp hX hx hy h0 h1) := by
  set L := dist (pt x hx) (pt y hy) with hL
  set ρ := s / L
  have hsρ : s = ρ * L := by
    rcases (show (0 : ℝ) ≤ L from dist_nonneg).eq_or_lt with h | h
    · have : s = 0 := by linarith
      rw [this, ← h, mul_zero]
    · exact (div_mul_cancel₀ _ h.ne').symm
  obtain ⟨w, hw, hσs⟩ := exists_pt (σ s)
  rw [hσs]
  have hws : dist (pt w hw) (pt x hx) = s := by
    rw [← hσs, ← hσ.1, dist_comm, hσ.2.2 0 s le_rfl dist_nonneg hs0 hs1, zero_sub, abs_neg,
      abs_of_nonneg hs0]
  have hwy : dist (pt w hw) (pt y hy) = L - s := by
    rw [← hσs, ← hσ.2.1, hσ.2.2 s L hs0 hs1 dist_nonneg le_rfl, abs_of_nonpos (by linarith)]
    ring
  have lim := le_of_tendsto_of_tendsto' (tendsto_dist_sq hw (bdd_rp hX hx hy h0 h1))
    ((((tendsto_dist_sq hw hx).const_mul (1 - ρ)).add ((tendsto_dist_sq hw hy).const_mul ρ)).sub
      ((tendsto_dist_sq hx hy).const_mul (ρ * (1 - ρ)))) fun k => by
    have := (hX k).stewart_ratio (geo_spec hX k (x k) (y k)) (w k) h0 h1
    have hr := sq_nonneg (D.r k)
    simp only [rp]
    nlinarith [mul_le_mul_of_nonneg_left this hr]
  rw [hws, hwy, ← hL] at lim
  have : dist (pt w hw) (pt (rp hX x y ρ) (bdd_rp hX hx hy h0 h1)) ^ 2 ≤ 0 := by
    rw [hsρ] at lim; nlinarith
  exact dist_eq_zero.1 (pow_eq_zero_iff two_ne_zero |>.1 (le_antisymm this (sq_nonneg _)))

/-- **The ultralimit of CAT(0) spaces is CAT(0)** [BH, II.3.10]. -/
theorem cat0 : CAT0 D.Ult where
  geod := geod_exists hX
  comp := by
    intro a b c σ₁ σ₂ σ₃ h₁ h₂ h₃ Z hZ1 hZ2 i j s t hs0 hs1 ht0 ht1
    obtain ⟨x, hx, rfl⟩ := exists_pt a
    obtain ⟨y, hy, rfl⟩ := exists_pt b
    obtain ⟨z, hz, rfl⟩ := exists_pt c
    set S : Fin 3 → ∀ k, D.X k := ![x, y, z]
    set E : Fin 3 → ∀ k, D.X k := ![y, z, x]
    have hS : ∀ i, D.Bdd (S i) := by intro i; fin_cases i <;> [exact hx; exact hy; exact hz]
    have hE : ∀ i, D.Bdd (E i) := by intro i; fin_cases i <;> [exact hy; exact hz; exact hx]
    set Lv : Fin 3 → ℝ :=
      ![dist (pt x hx) (pt y hy), dist (pt y hy) (pt z hz), dist (pt z hz) (pt x hx)]
    have hLv : ∀ i, Lv i = dist (pt (S i) (hS i)) (pt (E i) (hE i)) := by
      intro i; fin_cases i <;> rfl
    have hσ : ∀ i, IsGeod (pt (S i) (hS i)) (pt (E i) (hE i)) (![σ₁, σ₂, σ₃] i) := by
      intro i; fin_cases i <;> [exact h₁; exact h₂; exact h₃]
    -- each side point is a limit point at its ratio
    have side : ∀ i (s : ℝ), 0 ≤ s → s ≤ Lv i →
        ∃ (h0 : 0 ≤ s / Lv i) (h1 : s / Lv i ≤ 1), s = s / Lv i * Lv i ∧
          ![σ₁, σ₂, σ₃] i s = pt (rp hX (S i) (E i) (s / Lv i))
            (bdd_rp hX (hS i) (hE i) h0 h1) := by
      intro i s hs0 hs1
      have hL : 0 ≤ Lv i := by rw [hLv]; exact dist_nonneg
      have h0 : 0 ≤ s / Lv i := div_nonneg hs0 hL
      have h1 : s / Lv i ≤ 1 := div_le_one_of_le₀ hs1 hL
      refine ⟨h0, h1, ?_, ?_⟩
      · rcases hL.eq_or_lt with h | h
        · have : s = 0 := by linarith
          rw [this, ← h, mul_zero]
        · exact (div_mul_cancel₀ _ h.ne').symm
      · have := geod_eq hX (hS i) (hE i) (hσ i) hs0 (by rw [← hLv]; exact hs1)
          (by rw [← hLv]; exact h0) (by rw [← hLv]; exact h1)
        simp only [← hLv] at this
        exact this
    obtain ⟨hρ0, hρ1, hsρ, hP⟩ := side i s hs0 hs1
    obtain ⟨hτ0, hτ1, htτ, hQ⟩ := side j t ht0 ht1
    set ρ := s / Lv i
    set τ := t / Lv j
    rw [hP, hQ]
    conv_rhs => rw [hsρ, htτ]
    have hc : (0 : ℝ) ≤ dist (pt x hx) (pt y hy) := dist_nonneg
    rw [seg_ratio hc hZ1 hZ2 i ρ, seg_ratio hc hZ1 hZ2 j τ, comb_sub]
    set u := cα i ρ - cα j τ
    set v := cβ i ρ - cβ j τ
    refine (pow_le_pow_iff_left₀ dist_nonneg (norm_nonneg _) two_ne_zero).1 ?_
    rw [norm_comb_sq, hZ1, hZ2]
    -- the comparison in each `X k`, rescaled
    have hk : ∀ k, D.r k ^ 2 * dist (rp hX (S i) (E i) ρ k) (rp hX (S j) (E j) τ k) ^ 2 ≤
        Ψ u v (D.r k * dist (x k) (y k)) (D.r k * dist (z k) (x k))
          (D.r k * dist (y k) (z k)) := by
      intro k
      obtain ⟨Zk, hZk1, hZk2⟩ := comparison_vertex (a := dist (z k) (x k))
        (b := dist (y k) (z k)) (c := dist (x k) (y k)) dist_nonneg dist_nonneg dist_nonneg
        (by linarith [dist_triangle (z k) (y k) (x k), dist_comm (z k) (y k),
          dist_comm (y k) (x k)])
        (by linarith [dist_triangle (y k) (x k) (z k), dist_comm (y k) (x k),
          dist_comm (x k) (z k)])
        (by linarith [dist_triangle (x k) (z k) (y k), dist_comm (x k) (z k),
          dist_comm (z k) (y k)])
      set Lk : Fin 3 → ℝ := ![dist (x k) (y k), dist (y k) (z k), dist (z k) (x k)]
      have hLk : ∀ i, Lk i = dist (S i k) (E i k) := by intro i; fin_cases i <;> rfl
      have hrp : ∀ i ρ, ![geo hX k (x k) (y k), geo hX k (y k) (z k), geo hX k (z k) (x k)] i
          (ρ * Lk i) = rp hX (S i) (E i) ρ k := by intro i ρ; fin_cases i <;> rfl
      have hb : ∀ i ρ, 0 ≤ ρ → ρ ≤ 1 → 0 ≤ ρ * Lk i ∧ ρ * Lk i ≤ Lk i := fun i ρ h0 h1 => by
        have := hLk i ▸ dist_nonneg (x := S i k) (y := E i k)
        exact ⟨by positivity, by nlinarith⟩
      have := (hX k).comp (x k) (y k) (z k) _ _ _ (geo_spec hX k _ _) (geo_spec hX k _ _)
        (geo_spec hX k _ _) Zk hZk1 hZk2 i j (ρ * Lk i) (τ * Lk j) (hb i ρ hρ0 hρ1).1
        (hb i ρ hρ0 hρ1).2 (hb j τ hτ0 hτ1).1 (hb j τ hτ0 hτ1).2
      rw [hrp, hrp, seg_ratio dist_nonneg hZk1 hZk2 i ρ, seg_ratio dist_nonneg hZk1 hZk2 j τ,
        comb_sub] at this
      have hsq := pow_le_pow_left₀ dist_nonneg this 2
      rw [norm_comb_sq, hZk1, hZk2] at hsq
      rw [← Ψ_smul]
      exact mul_le_mul_of_nonneg_left hsq (sq_nonneg _)
    have hΨ : Continuous fun p : ℝ × ℝ × ℝ => Ψ u v p.1 p.2.1 p.2.2 := by
      unfold Ψ; fun_prop
    exact le_of_tendsto_of_tendsto' (tendsto_dist_sq _ _)
      ((hΨ.tendsto _).comp ((tendsto_dist hx hy).prodMk_nhds
        ((tendsto_dist hz hx).prodMk_nhds (tendsto_dist hy hz)))) hk

end UData

end C2Core
