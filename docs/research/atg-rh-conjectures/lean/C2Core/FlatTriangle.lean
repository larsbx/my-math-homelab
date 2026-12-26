/-
# The Flat Triangle Lemma [BH, II.2.9], with interior points

`CAT0.flat` compares sides with sides. This file fills the triangle in. In a CAT(0) space, if
comparison is sharp between a vertex `z` and one interior point of the opposite side `[x, y]`,
then the solid comparison triangle embeds isometrically, onto the geodesic convex hull:

* `CAT0.geod_unique`: geodesics of a CAT(0) space are unique.
* `CAT0.flat_apex`: the two sides at the apex `z` are at their comparison distances too.
* `CAT0.flat_cevians`: so are any two cevians from `z`, since each sub-triangle
  `z, γ s, γ s'` is again sharp.
* **`CAT0.flat_triangle`**: some `J : ℂ → X` with `A, B, C ↦ x, y, z` is isometric on
  `convexHull ℝ {A, B, C}` and maps it onto `geodHull {x, y, z}` (`IsFlatTriangle`).

`Angle.lean` has the same conclusion from one vertex angle, the hypothesis [BH] states.
-/
import C2Core.Flat

namespace C2Core

open Set

variable {X : Type*} [MetricSpace X]

/-! ### More segment algebra -/

/-- `norm_seg_sub` inside the segment, degenerate or not. -/
theorem norm_seg_sub_of_mem {A B : ℂ} {L : ℝ} (h : ‖B - A‖ = L) {s t : ℝ} (hs : 0 ≤ s)
    (hs' : s ≤ L) (ht : 0 ≤ t) (ht' : t ≤ L) : ‖seg A B L s - seg A B L t‖ = |s - t| := by
  rcases (hs.trans hs').eq_or_lt with hL | hL
  · have h1 : s = 0 := by linarith
    have h2 : t = 0 := by linarith
    simp [h1, h2]
  · exact norm_seg_sub h hL.ne' s t

theorem seg_seg (A B : ℂ) (L : ℝ) {s s' : ℝ} (h : s' - s ≠ 0) (r : ℝ) :
    seg (seg A B L s) (seg A B L s') (s' - s) r = seg A B L (s + r) := by
  have h' : (s' : ℂ) - s ≠ 0 := by exact_mod_cast h
  simp only [seg]; push_cast
  linear_combination ((r : ℂ) / L * (B - A)) * (div_self h')

theorem seg_mem {S : Set ℂ} (hS : Convex ℝ S) {P Q : ℂ} (hP : P ∈ S) (hQ : Q ∈ S) {L t : ℝ}
    (h0 : 0 ≤ t) (h1 : t ≤ L) : seg P Q L t ∈ S := by
  have := hS.add_smul_sub_mem hP hQ (t := t / L)
    ⟨div_nonneg h0 (h0.trans h1), div_le_one_of_le₀ h1 (h0.trans h1)⟩
  simpa only [seg, Complex.real_smul] using this

theorem exists_seg {U V P : ℂ} {L : ℝ} (h : ‖V - U‖ = L) (hP : P ∈ segment ℝ U V) :
    ∃ t, 0 ≤ t ∧ t ≤ L ∧ seg U V L t = P := by
  rw [segment_eq_image'] at hP
  obtain ⟨θ, ⟨h0, h1⟩, rfl⟩ := hP
  have hL : 0 ≤ L := h ▸ norm_nonneg _
  exact ⟨θ * L, mul_nonneg h0 hL, mul_le_of_le_one_left hL h1, by
    simp only [seg_mul h, Complex.real_smul]⟩

/-- Every point of a triangle lies on a cevian from `C`. -/
theorem exists_cevian {A B C P : ℂ} (hP : P ∈ convexHull ℝ ({A, B, C} : Set ℂ)) :
    ∃ W ∈ segment ℝ A B, P ∈ segment ℝ C W := by
  have e : ({A, B, C} : Set ℂ) = insert C {A, B} := by
    ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto
  rw [e, convexHull_insert (insert_nonempty _ _), convexHull_pair, mem_convexJoin] at hP
  obtain ⟨c, hc, W, hW, hP⟩ := hP
  rw [mem_singleton_iff.1 hc] at hP
  exact ⟨W, hW, hP⟩

/-! ### Uniqueness of geodesics, and the geodesic hull -/

/-- **Geodesics of a CAT(0) space are unique**, by Stewart's inequality. -/
theorem CAT0.geod_unique (hX : CAT0 X) {a b : X} {β β' : ℝ → X} (h : IsGeod a b β)
    (h' : IsGeod a b β') {s : ℝ} (hs : 0 ≤ s) (hs' : s ≤ dist a b) : β s = β' s := by
  rcases (hs.trans hs').eq_or_lt with hL | hL
  · have : s = 0 := by linarith
    rw [this, h.1, h'.1]
  have key := hX.stewart h' (β s) hs hs'
  rw [dist_comm (β s) a, h.dist_left hs hs', h.dist_right hs hs'] at key
  have e : ∀ u L : ℝ, (1 - u) * (u * L) ^ 2 + u * (L - u * L) ^ 2 - u * (1 - u) * L ^ 2 = 0 :=
    fun u L => by ring
  have e' := e (s / dist a b) (dist a b)
  rw [div_mul_cancel₀ _ hL.ne'] at e'
  rw [e'] at key
  exact dist_eq_zero.1 ((pow_eq_zero_iff two_ne_zero).1 (le_antisymm key (sq_nonneg _)))

/-- `S` contains every geodesic between its points. -/
def GeodConvex (S : Set X) : Prop :=
  ∀ p ∈ S, ∀ q ∈ S, ∀ γ, IsGeod p q γ → ∀ t, 0 ≤ t → t ≤ dist p q → γ t ∈ S

/-- The geodesic convex hull. -/
def geodHull (S : Set X) : Set X := ⋂₀ {T | GeodConvex T ∧ S ⊆ T}

/-- The solid triangle `A, B, C` of the plane maps isometrically onto the geodesic convex hull
of `x, y, z`, vertices to vertices. -/
def IsFlatTriangle (A B C : ℂ) (x y z : X) : Prop :=
  ∃ J : ℂ → X, J A = x ∧ J B = y ∧ J C = z ∧
    (∀ P ∈ convexHull ℝ ({A, B, C} : Set ℂ), ∀ Q ∈ convexHull ℝ ({A, B, C} : Set ℂ),
      dist (J P) (J Q) = ‖P - Q‖) ∧
    J '' convexHull ℝ ({A, B, C} : Set ℂ) = geodHull {x, y, z}

/-! ### Flatness seen from the apex -/

section

variable (hX : CAT0 X) {x y z : X} {γ : ℝ → X} (hγ : IsGeod x y γ) {A B C : ℂ}
  (hAB : ‖B - A‖ = dist x y) (hBC : ‖C - B‖ = dist y z) (hCA : ‖A - C‖ = dist z x)
  {s₀ : ℝ} (h0 : 0 < s₀) (h1 : s₀ < dist x y)
  (hz : dist z (γ s₀) = ‖C - seg A B (dist x y) s₀‖)
include hX hγ hAB hBC hCA h0 h1 hz

/-- The sides at the apex: `flat` makes `y` sharp against the midpoint of `[z, x]`, and
`flat` again, from `z`, compares `[z, x]` with `[z, y]`. -/
theorem CAT0.flat_apex {ρ ρ' : ℝ → X} (hρ : IsGeod z x ρ) (hρ' : IsGeod z y ρ') :
    ∀ r, 0 ≤ r → r ≤ dist z x → ∀ t, 0 ≤ t → t ≤ dist z y →
      dist (ρ r) (ρ' t) = ‖seg C A (dist z x) r - seg C B (dist z y) t‖ := by
  have hBC' : ‖B - C‖ = dist z y := by rw [norm_sub_rev, hBC, dist_comm]
  rcases (dist_nonneg (x := z) (y := x)).eq_or_lt with hzx | hzx
  · intro r hr hr' t ht ht'
    have : r = 0 := by linarith
    rw [this, hρ.1, seg_zero, hρ'.dist_left ht ht', norm_sub_rev, norm_seg_start hBC' ht ht']
  · have hy := hX.flat hγ hρ.symm hAB hBC hCA h0 h1 hz (dist x y) dist_nonneg le_rfl
      (dist z x - dist z x / 2) (by linarith) (by rw [dist_comm x z]; linarith)
    simp only [sub_sub_cancel, hγ.2.1, seg_len hAB, dist_comm x z, seg_symm hCA] at hy
    exact hX.flat hρ hρ' hCA hAB hBC (half_pos hzx) (half_lt_self hzx) hy

/-- **Any two cevians from the apex** are at their comparison distances. -/
theorem CAT0.flat_cevians {s s' : ℝ} (hs : 0 ≤ s) (hs' : s ≤ dist x y) (ht : 0 ≤ s')
    (ht' : s' ≤ dist x y) {ρ ρ' : ℝ → X} (hρ : IsGeod z (γ s) ρ) (hρ' : IsGeod z (γ s') ρ') :
    ∀ r, 0 ≤ r → r ≤ dist z (γ s) → ∀ t, 0 ≤ t → t ≤ dist z (γ s') →
      dist (ρ r) (ρ' t) = ‖seg C (seg A B (dist x y) s) (dist z (γ s)) r -
        seg C (seg A B (dist x y) s') (dist z (γ s')) t‖ := by
  have hL : dist x y ≠ 0 := by linarith
  have hvert := hX.flat_vertex hγ hAB hBC hCA h0 h1 hz
  have key : ∀ a b : ℝ, 0 ≤ a → a < b → b ≤ dist x y → ∀ σ σ' : ℝ → X,
      IsGeod z (γ a) σ → IsGeod z (γ b) σ' →
      ∀ r, 0 ≤ r → r ≤ dist z (γ a) → ∀ t, 0 ≤ t → t ≤ dist z (γ b) →
        dist (σ r) (σ' t) = ‖seg C (seg A B (dist x y) a) (dist z (γ a)) r -
          seg C (seg A B (dist x y) b) (dist z (γ b)) t‖ := by
    intro a b ha hab hb σ σ' hσ hσ'
    obtain ⟨hd, hg⟩ := hγ.sub ha hab.le hb
    have hb0 : 0 ≤ b := ha.trans hab.le
    refine hX.flat_apex hg (A := seg A B (dist x y) a) (B := seg A B (dist x y) b) (C := C)
      ?_ ?_ ?_ (s₀ := (b - a) / 2) (by linarith) (by rw [hd]; linarith) ?_ hσ hσ'
    · rw [norm_seg_sub hAB hL, hd, abs_of_pos (by linarith)]
    · rw [← hvert b hb0 hb, dist_comm]
    · rw [norm_sub_rev, ← hvert a ha (hab.le.trans hb)]
    · rw [hd, seg_seg _ _ _ (sub_pos.2 hab).ne']
      exact hvert _ (by linarith) (by linarith)
  intro r hr hr' t htt htt'
  rcases lt_trichotomy s s' with h | h | h
  · exact key _ _ hs h ht' _ _ hρ hρ' r hr hr' t htt htt'
  · subst h
    have hCW : ‖seg A B (dist x y) s - C‖ = dist z (γ s) := by
      rw [norm_sub_rev, ← hvert s hs hs']
    rw [← hX.geod_unique hρ hρ' htt htt', hρ.2.2 r t hr hr' htt htt',
      norm_seg_sub_of_mem hCW hr hr' htt htt']
  · rw [dist_comm, norm_sub_rev]
    exact key _ _ ht h hs' _ _ hρ' hρ t htt htt' r hr hr'

/-- **The Flat Triangle Lemma** [BH, II.2.9]. If comparison is sharp between `z` and one
interior point of `[x, y]`, the triangle `x, y, z` bounds a solid flat triangle. -/
theorem CAT0.flat_triangle : IsFlatTriangle A B C x y z := by
  have hc : 0 ≤ dist x y := dist_nonneg
  have hW : ∀ s, 0 ≤ s → s ≤ dist x y → ‖seg A B (dist x y) s - C‖ = dist z (γ s) :=
    fun s hs hs' => by
      rw [norm_sub_rev, hX.flat_vertex hγ hAB hBC hCA h0 h1 hz s hs hs']
  have hconv : Convex ℝ (convexHull ℝ ({A, B, C} : Set ℂ)) := convex_convexHull ℝ _
  have hA : A ∈ convexHull ℝ ({A, B, C} : Set ℂ) := subset_convexHull ℝ _ (by simp)
  have hB : B ∈ convexHull ℝ ({A, B, C} : Set ℂ) := subset_convexHull ℝ _ (by simp)
  have hC : C ∈ convexHull ℝ ({A, B, C} : Set ℂ) := subset_convexHull ℝ _ (by simp)
  choose ρ hρ using fun s => hX.geod z (γ s)
  -- polar coordinates `(s, r)`: the point at arc length `r` on the cevian to `γ s`
  have hrep : ∀ P ∈ convexHull ℝ ({A, B, C} : Set ℂ), ∃ s r, 0 ≤ s ∧ s ≤ dist x y ∧ 0 ≤ r ∧
      r ≤ dist z (γ s) ∧ seg C (seg A B (dist x y) s) (dist z (γ s)) r = P := by
    intro P hP
    obtain ⟨W, hWs, hPs⟩ := exists_cevian hP
    obtain ⟨s, hs, hs', rfl⟩ := exists_seg hAB hWs
    obtain ⟨r, hr, hr', hrP⟩ := exists_seg (hW s hs hs') hPs
    exact ⟨s, r, hs, hs', hr, hr', hrP⟩
  choose! s r hs hs' hr hr' hP using hrep
  have hJ : ∀ a b, 0 ≤ a → a ≤ dist x y → 0 ≤ b → b ≤ dist z (γ a) → ∀ P,
      seg C (seg A B (dist x y) a) (dist z (γ a)) b = P → ρ (s P) (r P) = ρ a b := by
    rintro a b ha ha' hb hb' P rfl
    have hm : seg C (seg A B (dist x y) a) (dist z (γ a)) b ∈
        convexHull ℝ ({A, B, C} : Set ℂ) :=
      seg_mem hconv hC (seg_mem hconv hA hB ha ha') hb hb'
    refine dist_eq_zero.1 ?_
    rw [hX.flat_cevians hγ hAB hBC hCA h0 h1 hz (hs _ hm) (hs' _ hm) ha ha' (hρ _) (hρ _) _
      (hr _ hm) (hr' _ hm) _ hb hb', hP _ hm, sub_self, norm_zero]
  have hiso : ∀ P ∈ convexHull ℝ ({A, B, C} : Set ℂ),
      ∀ Q ∈ convexHull ℝ ({A, B, C} : Set ℂ),
      dist (ρ (s P) (r P)) (ρ (s Q) (r Q)) = ‖P - Q‖ := fun P hPT Q hQT => by
    rw [hX.flat_cevians hγ hAB hBC hCA h0 h1 hz (hs P hPT) (hs' P hPT) (hs Q hQT) (hs' Q hQT)
      (hρ _) (hρ _) _ (hr P hPT) (hr' P hPT) _ (hr Q hQT) (hr' Q hQT), hP P hPT, hP Q hQT]
  have JA : ρ (s A) (r A) = x := by
    rw [hJ 0 (dist z (γ 0)) le_rfl hc dist_nonneg le_rfl A
      (by rw [seg_len (hW 0 le_rfl hc), seg_zero]), (hρ 0).2.1, hγ.1]
  have JB : ρ (s B) (r B) = y := by
    rw [hJ (dist x y) (dist z (γ (dist x y))) hc le_rfl dist_nonneg le_rfl B
      (by rw [seg_len (hW _ hc le_rfl), seg_len hAB]), (hρ _).2.1, hγ.2.1]
  have JC : ρ (s C) (r C) = z := by
    rw [hJ 0 0 le_rfl hc le_rfl dist_nonneg C (seg_zero _ _ _), (hρ 0).1]
  refine ⟨fun P => ρ (s P) (r P), JA, JB, JC, hiso, Subset.antisymm ?_ ?_⟩
  · -- every point of the image is on a cevian, so in every convex set containing `x, y, z`
    rintro _ ⟨P, hPT, rfl⟩
    refine mem_sInter.2 fun S hS => ?_
    obtain ⟨hS, hsub⟩ := hS
    have hγS : γ (s P) ∈ S :=
      hS x (hsub (by simp)) y (hsub (by simp)) γ hγ _ (hs P hPT) (hs' P hPT)
    exact hS z (hsub (by simp)) _ hγS _ (hρ _) _ (hr P hPT) (hr' P hPT)
  · -- the image is convex: segments go to geodesics, which are unique
    intro p hp
    refine mem_sInter.1 hp _ ⟨?_, ?_⟩
    · rintro _ ⟨P, hPT, rfl⟩ _ ⟨Q, hQT, rfl⟩ σ hσ t ht ht'
      have hPQ : ‖Q - P‖ = dist (ρ (s P) (r P)) (ρ (s Q) (r Q)) := by
        rw [hiso P hPT Q hQT, norm_sub_rev]
      have hg : IsGeod (ρ (s P) (r P)) (ρ (s Q) (r Q)) (fun a =>
          (fun P => ρ (s P) (r P)) (seg P Q (dist (ρ (s P) (r P)) (ρ (s Q) (r Q))) a)) := by
        refine ⟨by simp only [seg_zero], by simp only [seg_len hPQ],
          fun a b ha ha' hb hb' => ?_⟩
        exact (hiso _ (seg_mem hconv hPT hQT ha ha') _ (seg_mem hconv hPT hQT hb hb')).trans
          (norm_seg_sub_of_mem hPQ ha ha' hb hb')
      exact ⟨_, seg_mem hconv hPT hQT ht ht', hX.geod_unique hg hσ ht ht'⟩
    · intro w hw
      simp only [mem_insert_iff, mem_singleton_iff] at hw
      rcases hw with h | h | h
      · exact ⟨A, hA, JA.trans h.symm⟩
      · exact ⟨B, hB, JB.trans h.symm⟩
      · exact ⟨C, hC, JC.trans h.symm⟩

end

end C2Core
