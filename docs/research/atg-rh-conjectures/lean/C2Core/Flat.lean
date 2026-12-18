/-
# C2-NOTE (P1′): the equality case of (P1)

In a CAT(0) space, sharp (P1) at the midpoint `m` of `[x, y]` makes the triangle flat: the
distance between any point of `[x, y]` and any point of `[x, z]` (or of `[z, m]`) is the
distance in the comparison triangle. Instead of Alexandrov angles [BH, II.1.7, II.2.9]
the proof uses one convexity fact: along a geodesic `β`, `s ↦ d(q, β s)² − s²` is convex
(`convex_dist_sq`). The comparison bound makes `d² − model²` a convex function `≤ 0`,
so one interior zero forces it to vanish (`flat_line`).
-/
import C2Core.CAT0
import C2Core.Rectangle

namespace C2Core

open Set

variable {X : Type*} [MetricSpace X]

/-! ### Segments in `ℂ` -/

theorem seg_zero (P Q : ℂ) (L : ℝ) : seg P Q L 0 = P := by simp [seg]

theorem seg_len {P Q : ℂ} {L : ℝ} (h : ‖Q - P‖ = L) : seg P Q L L = Q := by
  rcases eq_or_ne L 0 with rfl | hL
  · have : Q = P := sub_eq_zero.1 (norm_eq_zero.1 h)
    simp [seg, this]
  · simp [seg, div_self hL]

/-- `‖q − seg A B L s‖² = ‖q − A‖² − 2(s/L)⟨q − A, B − A⟩ + s²` when `‖B − A‖ = L`. -/
theorem norm_sub_seg_sq {A B : ℂ} {L : ℝ} (h : ‖B - A‖ = L) (hL : L ≠ 0) (q : ℂ) (s : ℝ) :
    ‖q - seg A B L s‖ ^ 2 = ‖q - A‖ ^ 2 -
      2 * (s / L) * ((q - A).re * (B - A).re + (q - A).im * (B - A).im) + s ^ 2 := by
  have hD : (B - A).re ^ 2 + (B - A).im ^ 2 = L ^ 2 := by rw [← normSq_eq, h]
  simp only [seg, normSq_eq, Complex.sub_re, Complex.add_re, Complex.mul_re,
    Complex.ofReal_re, Complex.ofReal_im, Complex.sub_im, Complex.add_im, Complex.mul_im,
    zero_mul, sub_zero, add_zero] at hD ⊢
  field_simp
  linear_combination (s ^ 2) * hD

/-- Points of segments with `‖B − A‖ = L` are at distance `|s − t|`. -/
theorem norm_seg_sub {A B : ℂ} {L : ℝ} (h : ‖B - A‖ = L) (hL : L ≠ 0) (s t : ℝ) :
    ‖seg A B L s - seg A B L t‖ = |s - t| := by
  have : seg A B L s - seg A B L t = (((s - t) / L : ℝ) : ℂ) * (B - A) := by
    simp only [seg]; push_cast; ring
  rw [this, norm_mul, Complex.norm_real, Real.norm_eq_abs, h, abs_div,
    abs_of_pos (lt_of_le_of_ne (h ▸ norm_nonneg _) (Ne.symm hL)), div_mul_cancel₀ _ hL]

/-! ### Comparison in any placement -/

/-- `CAT0.comp` with the comparison triangle `A, B, C` placed anywhere in `ℂ`. -/
theorem CAT0.comp' (hX : CAT0 X) {x y z : X} {γ₁ γ₂ γ₃ : ℝ → X} (h₁ : IsGeod x y γ₁)
    (h₂ : IsGeod y z γ₂) (h₃ : IsGeod z x γ₃) {A B C : ℂ} (hAB : ‖B - A‖ = dist x y)
    (hBC : ‖C - B‖ = dist y z) (hCA : ‖A - C‖ = dist z x) (i j : Fin 3) (s t : ℝ)
    (hs : 0 ≤ s) (hs' : s ≤ ![dist x y, dist y z, dist z x] i)
    (ht : 0 ≤ t) (ht' : t ≤ ![dist x y, dist y z, dist z x] j) :
    dist (![γ₁, γ₂, γ₃] i s) (![γ₁, γ₂, γ₃] j t) ≤
      ‖![seg A B (dist x y), seg B C (dist y z), seg C A (dist z x)] i s -
        ![seg A B (dist x y), seg B C (dist y z), seg C A (dist z x)] j t‖ := by
  obtain ⟨e, he1, he⟩ : ∃ e : ℂ, ‖e‖ = 1 ∧ (B - A) * e = (dist x y : ℂ) := by
    by_cases hBA : B = A
    · refine ⟨1, by simp, ?_⟩
      rw [hBA, sub_self, norm_zero] at hAB
      simp [hBA, ← hAB]
    · have hn : ‖B - A‖ ≠ 0 := norm_ne_zero_iff.2 (sub_ne_zero.2 hBA)
      refine ⟨(starRingEnd ℂ) (B - A) / (‖B - A‖ : ℂ), ?_, ?_⟩
      · rw [norm_div, Complex.norm_conj, Complex.norm_real, Real.norm_eq_abs,
          abs_norm, div_self hn]
      · rw [← mul_div_assoc, Complex.mul_conj, Complex.normSq_eq_norm_sq, ← hAB,
          Complex.ofReal_pow]
        field_simp
  set Z := (C - A) * e
  have hZ1 : ‖Z‖ = dist z x := by rw [norm_mul, he1, mul_one, norm_sub_rev, hCA]
  have hZ2 : ‖Z - (dist x y : ℂ)‖ = dist y z := by
    rw [← he, ← sub_mul, norm_mul, he1, mul_one, sub_sub_sub_cancel_right, hBC]
  have key := hX.comp x y z γ₁ γ₂ γ₃ h₁ h₂ h₃ Z hZ1 hZ2 i j s t hs hs' ht ht'
  have hbar : ∀ (k : Fin 3) (r : ℝ),
      ![seg 0 (dist x y) (dist x y), seg (dist x y) Z (dist y z), seg Z 0 (dist z x)] k r =
        (![seg A B (dist x y), seg B C (dist y z), seg C A (dist z x)] k r - A) * e := by
    intro k r
    fin_cases k <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, Matrix.cons_val_zero,
      Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons, seg, Z]
    · linear_combination (-((r / dist x y : ℝ) : ℂ)) * he
    · linear_combination (((r / dist y z : ℝ) : ℂ) - 1) * he
    · ring
  rw [hbar, hbar, ← sub_mul, norm_mul, he1, mul_one, sub_sub_sub_cancel_right] at key
  exact key

/-! ### Geodesics -/

theorem IsGeod.dist_left {x y : X} {γ : ℝ → X} (h : IsGeod x y γ) {s : ℝ} (hs : 0 ≤ s)
    (hs' : s ≤ dist x y) : dist x (γ s) = s := by
  have := h.2.2 0 s le_rfl dist_nonneg hs hs'
  rwa [h.1, zero_sub, abs_neg, abs_of_nonneg hs] at this

theorem IsGeod.dist_right {x y : X} {γ : ℝ → X} (h : IsGeod x y γ) {s : ℝ} (hs : 0 ≤ s)
    (hs' : s ≤ dist x y) : dist (γ s) y = dist x y - s := by
  have := h.2.2 s (dist x y) hs hs' dist_nonneg le_rfl
  rwa [h.2.1, abs_of_nonpos (by linarith), neg_sub] at this

/-- The piece of a geodesic between parameters `s₁ ≤ s₂`. -/
theorem IsGeod.sub {x y : X} {γ : ℝ → X} (h : IsGeod x y γ) {s₁ s₂ : ℝ} (h1 : 0 ≤ s₁)
    (h12 : s₁ ≤ s₂) (h2 : s₂ ≤ dist x y) :
    dist (γ s₁) (γ s₂) = s₂ - s₁ ∧ IsGeod (γ s₁) (γ s₂) (fun r => γ (s₁ + r)) := by
  have hd : dist (γ s₁) (γ s₂) = s₂ - s₁ := by
    rw [h.2.2 _ _ h1 (h12.trans h2) (h1.trans h12) h2, abs_of_nonpos (by linarith), neg_sub]
  refine ⟨hd, by simp, by rw [hd]; ring_nf, fun r r' hr hr' hq hq' => ?_⟩
  rw [hd] at hr' hq'
  rw [h.2.2 _ _ (by linarith) (by linarith) (by linarith) (by linarith)]
  ring_nf

/-- A geodesic run backwards. -/
theorem IsGeod.symm {x y : X} {γ : ℝ → X} (h : IsGeod x y γ) :
    IsGeod y x (fun r => γ (dist x y - r)) := by
  refine ⟨by simp [h.2.1], by simp [dist_comm y x, h.1], fun r r' hr hr' hq hq' => ?_⟩
  rw [dist_comm y x] at hr' hq'
  rw [h.2.2 _ _ (by linarith) (by linarith) (by linarith) (by linarith), abs_sub_comm]
  ring_nf

/-! ### Convexity along a geodesic -/

/-- (P1) in its general form: `d(q, β s)²` is at most Stewart's value. -/
theorem CAT0.stewart (hX : CAT0 X) {a b : X} {β : ℝ → X} (hβ : IsGeod a b β) (q : X)
    {s : ℝ} (hs : 0 ≤ s) (hs' : s ≤ dist a b) :
    dist q (β s) ^ 2 ≤ (1 - s / dist a b) * dist q a ^ 2 + s / dist a b * dist q b ^ 2 -
      s / dist a b * (1 - s / dist a b) * dist a b ^ 2 := by
  obtain ⟨γ₂, h₂⟩ := hX.geod b q
  obtain ⟨γ₃, h₃⟩ := hX.geod q a
  obtain ⟨Z, hZ1, hZ2⟩ := comparison_vertex (a := dist q a) (b := dist b q) (c := dist a b)
    dist_nonneg dist_nonneg dist_nonneg
    (by linarith [dist_triangle q b a, dist_comm b q, dist_comm b a])
    (by linarith [dist_triangle b a q, dist_comm b a, dist_comm a q])
    (by linarith [dist_triangle a q b, dist_comm a q, dist_comm q b])
  have := hX.comp a b q β γ₂ γ₃ hβ h₂ h₃ Z hZ1 hZ2 2 0 0 s le_rfl dist_nonneg hs hs'
  simp only [Matrix.cons_val_two, Matrix.tail_cons, Matrix.head_cons, Matrix.cons_val_zero,
    seg, h₃.1, zero_div, Complex.ofReal_zero, zero_mul, add_zero, zero_add, sub_zero] at this
  have hsq := pow_le_pow_left₀ dist_nonneg this 2
  have e : ‖Z - ((s / dist a b : ℝ) : ℂ) * (dist a b : ℂ)‖ ^ 2 =
      (1 - s / dist a b) * ‖Z‖ ^ 2 + s / dist a b * ‖Z - (dist a b : ℂ)‖ ^ 2 -
        s / dist a b * (1 - s / dist a b) * dist a b ^ 2 := by
    simp only [normSq_eq, Complex.sub_re, Complex.sub_im, Complex.mul_re, Complex.mul_im,
      Complex.ofReal_re, Complex.ofReal_im]
    ring
  rw [e, hZ1, hZ2, dist_comm b q] at hsq
  exact hsq

/-- Along a geodesic, `s ↦ d(q, β s)² − s²` is convex. -/
theorem CAT0.convex_dist_sq (hX : CAT0 X) {a b : X} {β : ℝ → X} (hβ : IsGeod a b β)
    (q : X) : ConvexOn ℝ (Icc 0 (dist a b)) fun s => dist q (β s) ^ 2 - s ^ 2 := by
  have key : ∀ s₁ s₂ w, 0 ≤ s₁ → s₁ ≤ s₂ → s₂ ≤ dist a b → 0 ≤ w → w ≤ 1 →
      dist q (β ((1 - w) * s₁ + w * s₂)) ^ 2 - ((1 - w) * s₁ + w * s₂) ^ 2 ≤
        (1 - w) * (dist q (β s₁) ^ 2 - s₁ ^ 2) + w * (dist q (β s₂) ^ 2 - s₂ ^ 2) := by
    intro s₁ s₂ w h1 h12 h2 hw hw'
    obtain ⟨hd, hg⟩ := hβ.sub h1 h12 h2
    rcases h12.eq_or_lt with rfl | hlt
    · rw [show (1 - w) * s₁ + w * s₁ = s₁ by ring]; linarith
    have hl : (0 : ℝ) < s₂ - s₁ := by linarith
    have := hX.stewart hg q (s := w * (s₂ - s₁)) (by positivity) (by rw [hd]; nlinarith)
    rw [hd, mul_div_assoc, div_self hl.ne', mul_one] at this
    rw [show s₁ + w * (s₂ - s₁) = (1 - w) * s₁ + w * s₂ by ring] at this
    nlinarith [this]
  refine ⟨convex_Icc _ _, fun s₁ h1 s₂ h2 p w hp hw hpw => ?_⟩
  obtain rfl : p = 1 - w := by linarith
  simp only [smul_eq_mul]
  rcases le_total s₁ s₂ with h | h
  · exact key s₁ s₂ w h1.1 h h2.2 hw (by linarith)
  · have := key s₂ s₁ (1 - w) h2.1 h h1.2 (by linarith) (by linarith)
    rw [show (1 - (1 - w)) * s₂ + (1 - w) * s₁ = (1 - w) * s₁ + w * s₂ by ring] at this
    linarith

/-- A convex function `≤ 0` on `[0, L]` vanishing at an interior point vanishes. -/
theorem zero_of_convex_nonpos {φ : ℝ → ℝ} {L s₀ : ℝ} (hφ : ConvexOn ℝ (Icc 0 L) φ)
    (hle : ∀ s ∈ Icc 0 L, φ s ≤ 0) (h0 : 0 < s₀) (h1 : s₀ < L) (hz : φ s₀ = 0) :
    ∀ s ∈ Icc 0 L, φ s = 0 := by
  intro s hs
  refine le_antisymm (hle s hs) ?_
  have m0 : (0 : ℝ) ∈ Icc 0 L := ⟨le_rfl, by linarith⟩
  have mL : L ∈ Icc 0 L := ⟨by linarith, le_rfl⟩
  rcases lt_trichotomy s s₀ with h | rfl | h
  · have := Rectangle.three_point hφ hs mL h h1
    nlinarith [hle L mL]
  · exact hz.ge
  · have := Rectangle.three_point hφ m0 hs h0 h
    nlinarith [hle 0 m0]

/-- **Flatness along a line.** If `d(q, β s) ≤ ‖q̄ − β̄ s‖` along `β`, with equality at one
interior point, then equality holds along all of `β`. -/
theorem CAT0.flat_line (hX : CAT0 X) {a b : X} {β : ℝ → X} (hβ : IsGeod a b β) {A B : ℂ}
    (hAB : ‖B - A‖ = dist a b) (q : X) (Q : ℂ)
    (hle : ∀ s, 0 ≤ s → s ≤ dist a b → dist q (β s) ≤ ‖Q - seg A B (dist a b) s‖)
    {s₀ : ℝ} (h0 : 0 < s₀) (h1 : s₀ < dist a b)
    (hz : dist q (β s₀) = ‖Q - seg A B (dist a b) s₀‖) :
    ∀ s, 0 ≤ s → s ≤ dist a b → dist q (β s) = ‖Q - seg A B (dist a b) s‖ := by
  have hL : dist a b ≠ 0 := by linarith
  set κ := (Q - A).re * (B - A).re + (Q - A).im * (B - A).im
  have hφ : ConvexOn ℝ (Icc 0 (dist a b)) fun s =>
      dist q (β s) ^ 2 - ‖Q - seg A B (dist a b) s‖ ^ 2 := by
    have hlin : ConvexOn ℝ (Icc 0 (dist a b)) fun s =>
        -‖Q - A‖ ^ 2 + 2 * (s / dist a b) * κ := by
      refine ⟨convex_Icc _ _, fun x _ y _ p w _ _ hpw => le_of_eq ?_⟩
      simp only [smul_eq_mul]
      field_simp
      linear_combination (‖Q - A‖ ^ 2 * dist a b) * hpw
    refine (hX.convex_dist_sq hβ q |>.add hlin).congr fun s _ => ?_
    simp only [Pi.add_apply, norm_sub_seg_sq hAB hL, κ]; ring
  intro s hs hs'
  have := zero_of_convex_nonpos hφ (fun s hs => by
      have := hle s hs.1 hs.2
      nlinarith [dist_nonneg (x := q) (y := β s)]) h0 h1 (by simp [hz]) s ⟨hs, hs'⟩
  exact eq_of_sq_eq dist_nonneg (norm_nonneg _) (by linarith)

/-! ### More segment algebra -/

theorem norm_seg_start {V W : ℂ} {ℓ : ℝ} (h : ‖W - V‖ = ℓ) {r : ℝ} (hr : 0 ≤ r)
    (hr' : r ≤ ℓ) : ‖seg V W ℓ r - V‖ = r := by
  rcases (hr.trans hr').eq_or_lt with hl | hl
  · have : r = 0 := by linarith
    subst this; simp [seg]
  · rw [show seg V W ℓ r - V = seg V W ℓ r - seg V W ℓ 0 by rw [seg_zero],
      norm_seg_sub h hl.ne', sub_zero, abs_of_nonneg hr]

theorem norm_seg_end {V W : ℂ} {ℓ : ℝ} (h : ‖W - V‖ = ℓ) {r : ℝ} (hr : 0 ≤ r)
    (hr' : r ≤ ℓ) : ‖seg V W ℓ r - W‖ = ℓ - r := by
  rcases (hr.trans hr').eq_or_lt with hl | hl
  · have : r = 0 := by linarith
    have hWV : W = V := sub_eq_zero.1 (norm_eq_zero.1 (h.trans hl.symm))
    subst this; simp [seg, hWV, ← hl]
  · rw [show seg V W ℓ r - W = seg V W ℓ r - seg V W ℓ ℓ by rw [seg_len h],
      norm_seg_sub h hl.ne', abs_of_nonpos (by linarith), neg_sub]

theorem seg_symm {V W : ℂ} {ℓ : ℝ} (h : ‖W - V‖ = ℓ) (r : ℝ) :
    seg W V ℓ (ℓ - r) = seg V W ℓ r := by
  rcases eq_or_ne ℓ 0 with rfl | hl
  · have : W = V := sub_eq_zero.1 (norm_eq_zero.1 h)
    simp [seg, this]
  · simp only [seg]; rw [sub_div, div_self hl]; push_cast; ring

theorem seg_left (A B : ℂ) (L : ℝ) {s₀ : ℝ} (h : s₀ ≠ 0) (s : ℝ) :
    seg A (seg A B L s₀) s₀ s = seg A B L s := by
  have h' : (s₀ : ℂ) ≠ 0 := by exact_mod_cast h
  simp only [seg]; push_cast
  linear_combination ((s : ℂ) / L * (B - A)) * (div_self h')

theorem seg_right (A B : ℂ) {L s₀ : ℝ} (hL : L ≠ 0) (h : L - s₀ ≠ 0) (s : ℝ) :
    seg (seg A B L s₀) B (L - s₀) (s - s₀) = seg A B L s := by
  simp only [seg]; push_cast
  have : (L : ℂ) - s₀ ≠ 0 := by exact_mod_cast h
  have hL' : (L : ℂ) ≠ 0 := by exact_mod_cast hL
  field_simp; ring

theorem seg_mul {A Q : ℂ} {L : ℝ} (h : ‖Q - A‖ = L) (μ : ℝ) :
    seg A Q L (μ * L) = A + (μ : ℂ) * (Q - A) := by
  rcases eq_or_ne L 0 with rfl | hl
  · have : Q = A := sub_eq_zero.1 (norm_eq_zero.1 h)
    simp [seg, this]
  · simp only [seg, mul_div_assoc, div_self hl, mul_one]

theorem IsGeod.restrict {x y : X} {γ : ℝ → X} (h : IsGeod x y γ) {s₀ : ℝ} (h0 : 0 ≤ s₀)
    (h1 : s₀ ≤ dist x y) : IsGeod x (γ s₀) γ := by
  have hd := h.dist_left h0 h1
  refine ⟨h.1, by rw [hd], fun r r' hr hr' hq hq' => ?_⟩
  rw [hd] at hr' hq'
  exact h.2.2 _ _ hr (by linarith) hq (by linarith)

/-! ### Flat triangles -/

section flat

variable (hX : CAT0 X) {a b v : X} {β : ℝ → X} (hβ : IsGeod a b β) {A B V : ℂ}
  (hAB : ‖B - A‖ = dist a b) (hBV : ‖V - B‖ = dist b v) (hVA : ‖A - V‖ = dist v a)
  {s₀ : ℝ} (h0 : 0 < s₀) (h1 : s₀ < dist a b)
  (hz : dist v (β s₀) = ‖V - seg A B (dist a b) s₀‖)
include hX hβ hAB hBV hVA h0 h1 hz

/-- Sharp comparison at one interior point of `[a, b]` makes the vertex `v` flat against
all of `[a, b]`. -/
theorem CAT0.flat_vertex :
    ∀ s, 0 ≤ s → s ≤ dist a b → dist v (β s) = ‖V - seg A B (dist a b) s‖ := by
  refine hX.flat_line hβ hAB v V (fun s hs hs' => ?_) h0 h1 hz
  obtain ⟨γ₂, h₂⟩ := hX.geod b v
  obtain ⟨γ₃, h₃⟩ := hX.geod v a
  have := hX.comp' hβ h₂ h₃ hAB hBV hVA 2 0 0 s le_rfl dist_nonneg hs hs'
  simpa [h₃.1, seg_zero] using this

/-- …and every cevian `[v, β s₀]` flat against all of `[a, b]`. -/
theorem CAT0.flat_cevian {ρ : ℝ → X} (hρ : IsGeod v (β s₀) ρ) :
    ∀ s, 0 ≤ s → s ≤ dist a b → ∀ r, 0 ≤ r → r ≤ dist v (β s₀) →
      dist (ρ r) (β s) = ‖seg V (seg A B (dist a b) s₀) (dist v (β s₀)) r -
        seg A B (dist a b) s‖ := by
  set L := dist a b
  set W := seg A B L s₀
  set ℓ := dist v (β s₀)
  have hL : L ≠ 0 := by linarith
  have hvert := hX.flat_vertex hβ hAB hBV hVA h0 h1 hz
  have hVW : ‖W - V‖ = ℓ := by rw [norm_sub_rev, ← hz]
  have hWA : ‖W - A‖ = s₀ := by
    rw [show W - A = W - seg A B L 0 by rw [seg_zero], norm_seg_sub hAB hL, sub_zero,
      abs_of_pos h0]
  have hBW : ‖B - W‖ = L - s₀ := by
    rw [show B - W = seg A B L L - W by rw [seg_len hAB], norm_seg_sub hAB hL,
      abs_of_pos (by linarith)]
  have hwa := hβ.dist_left h0.le h1.le
  have hwb := hβ.dist_right h0.le h1.le
  intro s hs hs' r hr hr'
  refine hX.flat_line hβ hAB (ρ r) (seg V W ℓ r) (fun s hs hs' => ?_) h0 h1 ?_ s hs hs'
  · rcases le_total s s₀ with hss | hss
    · -- the sub-triangle `a, β s₀, v`
      obtain ⟨γ₃, h₃⟩ := hX.geod v a
      have := hX.comp' (hβ.restrict h0.le h1.le) hρ.symm h₃ (by rw [hWA, hwa])
        (by rw [norm_sub_rev, hVW, dist_comm]) hVA 0 1 s (ℓ - r) hs (by simpa [hwa] using hss)
        (by linarith) (by simp [dist_comm (β s₀) v]; linarith)
      simp only [Matrix.cons_val_zero, Matrix.cons_val_one, hwa,
        dist_comm (β s₀) v] at this
      rw [sub_sub_cancel, seg_left A B L h0.ne', seg_symm hVW, dist_comm, norm_sub_rev] at this
      exact this
    · -- the sub-triangle `β s₀, b, v`
      obtain ⟨γ₂, h₂⟩ := hX.geod b v
      have hg := (hβ.sub h0.le h1.le le_rfl).2
      rw [hβ.2.1] at hg
      have := hX.comp' hg h₂ hρ (by rw [hBW, hwb]) hBV (by rw [hVW]) 0 2 (s - s₀) r
        (by linarith) (by simp [hwb]; linarith) hr (by simpa using hr')
      simp only [Matrix.cons_val_zero, Matrix.cons_val_two, Matrix.tail_cons,
        Matrix.head_cons, hwb, add_sub_cancel] at this
      rw [seg_right A B hL (by linarith), dist_comm, norm_sub_rev] at this
      exact this
  · rw [hρ.dist_right hr hr', norm_seg_end hVW hr hr']

end flat

/-- **Flat triangles.** If comparison is sharp between `z` and one interior point of
`[x, y]`, then every point of `[x, y]` is at its comparison distance from every point of
`[x, z]`. -/
theorem CAT0.flat (hX : CAT0 X) {x y z : X} {γ σ : ℝ → X} (hγ : IsGeod x y γ)
    (hσ : IsGeod x z σ) {A B C : ℂ} (hAB : ‖B - A‖ = dist x y) (hBC : ‖C - B‖ = dist y z)
    (hCA : ‖A - C‖ = dist z x) {s₀ : ℝ} (h0 : 0 < s₀) (h1 : s₀ < dist x y)
    (hz : dist z (γ s₀) = ‖C - seg A B (dist x y) s₀‖) :
    ∀ s, 0 ≤ s → s ≤ dist x y → ∀ t, 0 ≤ t → t ≤ dist x z →
      dist (γ s) (σ t) = ‖seg A B (dist x y) s - seg A C (dist x z) t‖ := by
  set c := dist x y
  set a := dist x z
  set W := seg A B c s₀
  have hc : c ≠ 0 := by linarith
  have hCA' : ‖C - A‖ = a := by rw [norm_sub_rev, hCA, dist_comm]
  have hWA : ‖W - A‖ = s₀ := by
    rw [show W - A = W - seg A B c 0 by rw [seg_zero], norm_seg_sub hAB hc, sub_zero,
      abs_of_pos h0]
  have hwx := hγ.dist_left h0.le h1.le
  have hzx : dist z x = a := dist_comm z x
  obtain ⟨ρ, hρ⟩ := hX.geod z (γ s₀)
  set ℓ := dist z (γ s₀)
  have hCW : ‖W - C‖ = ℓ := by rw [norm_sub_rev, ← hz]
  -- `σ t` at its comparison distance from `w = γ s₀`
  have hw : ∀ t, 0 ≤ t → t ≤ a → dist (σ t) (γ s₀) = ‖seg A C a t - W‖ := by
    intro t ht ht'
    rcases (dist_nonneg (x := z) (y := γ s₀)).eq_or_lt with hl | hl
    · -- `z = γ s₀`
      have hzw : z = γ s₀ := dist_eq_zero.1 hl.symm
      have hCW0 : C = W := (sub_eq_zero.1 (norm_eq_zero.1 (hCW.trans hl.symm))).symm
      rw [← hzw, ← hCW0, hσ.dist_right ht ht', norm_seg_end hCA' ht ht']
    -- the limit along `[z, w]`: `q = ρ u → z`
    have cev := hX.flat_cevian hγ hAB hBC (by rwa [norm_sub_rev, dist_comm]) h0 h1 hz hρ
    have key : ∀ u, 0 < u → u < ℓ →
        |dist (σ t) (γ s₀) - ‖seg A C a t - W‖| ≤ 2 * u := by
      intro u hu hu'
      set Q := seg C W ℓ u
      have hxq : dist x (ρ u) = ‖Q - A‖ := by
        have := cev 0 le_rfl dist_nonneg u hu.le hu'.le
        rw [hγ.1, seg_zero, dist_comm] at this; exact this
      obtain ⟨τ, hτ⟩ := hX.geod x (ρ u)
      -- flatness of `w` against `[x, ρ u]`, in the triangle `z, w, x`
      have cev' := hX.flat_cevian hρ hCW (by rw [norm_sub_rev, hWA, dist_comm, hwx])
        hCA' hu hu' (by rw [hxq, norm_sub_rev]) hτ
      have hwq : ∀ r, 0 ≤ r → r ≤ dist x (ρ u) →
          dist (τ r) (γ s₀) = ‖seg A Q (dist x (ρ u)) r - W‖ := by
        intro r hr hr'
        have := cev' ℓ (dist_nonneg) le_rfl r hr hr'
        rwa [hρ.2.1, seg_len hCW] at this
      -- `σ t` vs `τ (μ d(x, ρ u))`, in the triangle `x, ρ u, z`
      set μ := t / a
      have hμ : 0 ≤ μ ∧ μ ≤ 1 := by
        rcases (dist_nonneg (x := x) (y := z)).eq_or_lt with ha | ha
        · have : a = 0 := ha.symm
          simp [μ, this]
        · exact ⟨div_nonneg ht ha.le, (div_le_one ha).2 ht'⟩
      have hqz := hρ.dist_left hu.le hu'.le
      have hgq := ((hρ.restrict hu.le hu'.le).symm)
      rw [hqz] at hgq
      have := hX.comp' hτ hgq hσ.symm (by rw [hxq]) (by rw [norm_sub_rev,
          norm_seg_start hCW hu.le hu'.le, dist_comm, hqz]) (by rw [hCA, dist_comm])
        0 2 (μ * dist x (ρ u)) (a - t) (mul_nonneg hμ.1 dist_nonneg)
        (by simp; nlinarith [dist_nonneg (x := x) (y := ρ u)]) (by linarith)
        (by simp [dist_comm z x]; linarith)
      simp only [Matrix.cons_val_zero, Matrix.cons_val_two, Matrix.tail_cons,
        Matrix.head_cons, hzx] at this
      rw [show dist x z - (a - t) = t from sub_sub_cancel _ _, seg_symm hCA', hxq,
        seg_mul rfl] at this
      have hEt : seg A C a t = A + (μ : ℂ) * (C - A) := rfl
      have hgap : ‖A + (μ : ℂ) * (Q - A) - seg A C a t‖ ≤ u := by
        rw [hEt, show A + (μ : ℂ) * (Q - A) - (A + μ * (C - A)) = μ * (Q - C) by ring,
          norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hμ.1,
          norm_seg_start hCW hu.le hu'.le]
        nlinarith
      have hd := hwq (μ * dist x (ρ u)) (mul_nonneg hμ.1 dist_nonneg)
        (by nlinarith [dist_nonneg (x := x) (y := ρ u)])
      rw [hxq, seg_mul rfl] at hd
      have t1 := dist_triangle (σ t) (τ (μ * ‖Q - A‖)) (γ s₀)
      have t2 := dist_triangle (τ (μ * ‖Q - A‖)) (σ t) (γ s₀)
      have t3 := norm_sub_le_norm_sub_add_norm_sub (seg A C a t - W)
        (A + (μ : ℂ) * (Q - A) - W) 0
      have n1 := norm_sub_norm_le (A + (μ : ℂ) * (Q - A) - W) (seg A C a t - W)
      have n2 := norm_sub_norm_le (seg A C a t - W) (A + (μ : ℂ) * (Q - A) - W)
      rw [sub_sub_sub_cancel_right] at n1 n2
      rw [dist_comm] at this
      rw [abs_le]
      constructor <;> nlinarith [norm_sub_rev (A + (μ : ℂ) * (Q - A)) (seg A C a t),
        dist_comm (σ t) (τ (μ * ‖Q - A‖))]
    by_contra hne
    have hδ : 0 < |dist (σ t) (γ s₀) - ‖seg A C a t - W‖| := abs_pos.2 (sub_ne_zero.2 hne)
    set δ := |dist (σ t) (γ s₀) - ‖seg A C a t - W‖|
    have := key (min (ℓ / 2) (δ / 4)) (lt_min (by linarith) (by linarith))
      (lt_of_le_of_lt (min_le_left _ _) (by linarith))
    linarith [min_le_right (ℓ / 2) (δ / 4)]
  -- every `σ t` against all of `[x, y]`
  intro s hs hs' t ht ht'
  obtain ⟨γ₂, h₂⟩ := hX.geod y z
  have := hX.flat_line hγ hAB (σ t) (seg A C a t) (fun s hs hs' => by
      have := hX.comp' hγ h₂ hσ.symm hAB hBC hCA 2 0 (a - t) s (by linarith)
        (by simp [dist_comm z x]; linarith) hs hs'
      simp only [Matrix.cons_val_zero, Matrix.cons_val_two, Matrix.tail_cons,
        Matrix.head_cons, hzx] at this
      rwa [show dist x z - (a - t) = t from sub_sub_cancel _ _, seg_symm hCA'] at this) h0 h1 (by rw [hw t ht ht']) s hs hs'
  rw [dist_comm, this, norm_sub_rev]

/-- **(P1′).** If (P1) is an equality at the midpoint of `[x, y]`, then, in the comparison
triangle `0, d(x, y), Z`, every point of `[x, y]` is at its comparison distance from every
point of `[x, z]` and of `[y, z]`: the triangles `x, m, z` and `m, y, z` are flat as R5 §4.4
uses them. -/
theorem CAT0.p1_eq (hX : CAT0 X) {x y z : X} {γ σ σ' : ℝ → X} (hγ : IsGeod x y γ)
    (hσ : IsGeod x z σ) (hσ' : IsGeod y z σ') {Z : ℂ} (hZ1 : ‖Z‖ = dist z x)
    (hZ2 : ‖Z - (dist x y : ℂ)‖ = dist y z) (hpos : 0 < dist x y)
    (heq : dist z (γ (dist x y / 2)) ^ 2 =
      dist z x ^ 2 / 2 + dist z y ^ 2 / 2 - dist x y ^ 2 / 4) :
    (∀ s, 0 ≤ s → s ≤ dist x y → ∀ t, 0 ≤ t → t ≤ dist x z →
      dist (γ s) (σ t) = ‖(s : ℂ) - seg 0 Z (dist x z) t‖) ∧
    (∀ s, 0 ≤ s → s ≤ dist x y → ∀ t, 0 ≤ t → t ≤ dist y z →
      dist (γ s) (σ' t) = ‖(s : ℂ) - seg (dist x y) Z (dist y z) t‖) := by
  set c := dist x y
  have hc : c ≠ 0 := hpos.ne'
  have hseg : ∀ s : ℝ, seg 0 (c : ℂ) c s = s := fun s => by
    simp only [seg, sub_zero, zero_add, ← Complex.ofReal_mul, div_mul_cancel₀ _ hc]
  have hz : dist z (γ (c / 2)) = ‖Z - seg 0 (c : ℂ) c (c / 2)‖ := by
    rw [hseg]
    refine eq_of_sq_eq dist_nonneg (norm_nonneg _) ?_
    rw [heq, apollonius, hZ1, hZ2, dist_comm z y]
  have hBA : ‖(c : ℂ) - 0‖ = c := by simp [abs_of_pos hpos]
  refine ⟨fun s hs hs' t ht ht' => ?_, fun s hs hs' t ht ht' => ?_⟩
  · have := hX.flat hγ hσ hBA (by rw [hZ2]) (by rw [zero_sub, norm_neg, hZ1])
      (by linarith) (by linarith) hz s hs hs' t ht ht'
    rwa [hseg] at this
  · -- run `[x, y]` backwards
    have hgr := hγ.symm
    have hcy : dist y x = c := dist_comm y x
    have hz' : dist z (γ (c - c / 2)) = ‖Z - seg (c : ℂ) 0 c (c / 2)‖ := by
      have e := seg_symm hBA (c / 2)
      rw [show c - c / 2 = c / 2 by ring] at e ⊢
      rw [e]; exact hz
    have := hX.flat (x := y) (y := x) hgr hσ' (A := c) (B := 0) (C := Z) (s₀ := c / 2)
      (by rw [zero_sub, norm_neg, hcy]; simp [abs_of_pos hpos])
      (by rw [sub_zero, hZ1, dist_comm])
      (by rw [norm_sub_rev, hZ2, dist_comm]) (by linarith) (by rw [hcy]; linarith)
      (by rw [hcy]; exact hz') (c - s) (by linarith) (by rw [hcy]; linarith) t ht ht'
    rw [hcy, show dist x y - (c - s) = s from sub_sub_cancel _ _, seg_symm hBA, hseg] at this
    exact this

end C2Core
