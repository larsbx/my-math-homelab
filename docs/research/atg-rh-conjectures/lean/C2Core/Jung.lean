/-
# C2-NOTE Corollary B, n = 2: the Jung violation

C₂ applies Corollary B with `n = 2`, `ℓ = 3`. Its contradiction is the Jung criterion
[CL10, Thm 1.3]: a CAT(0) space of dimension `≤ 2` has `rad(B) ≤ c₂ · diam(B)` for every
bounded `B`, where `c₂² = 2 / (2 · 3) = 1/3`. Here we prove the violation: the four
alternate vertices `000, 110, 101, 011` of an isometric `Q₃` (a regular tetrahedron,
`diam² = 2`) have `rad² ≥ 3/4 > c₂² · 2`, with the radius taken over the whole space.

The bound uses only (P1): the centre `(½, ½, ½)` is the midpoint of the face-diagonal
midpoints `(½, ½, 0)` and `(½, ½, 1)`, so (P1) three times (`p1_twice`) bounds the mean of
`d(y, ·)²` over the tetrahedron below, for every `y`. The filled cube (`CAT0.cube_fill`)
identifies those midpoints and puts them at distance `1`.
-/
import C2Core.CubeFill

namespace C2Core

open Set Function

variable {X : Type*} [MetricSpace X]

/-- (P1) at the midpoint of two midpoints. -/
theorem p1_twice (S : MidpointSpace X) (a b c d y : X) :
    dist y (S.mid (S.mid a b) (S.mid c d)) ^ 2 ≤
      (dist y a ^ 2 + dist y b ^ 2 + dist y c ^ 2 + dist y d ^ 2) / 4
        - (dist a b ^ 2 + dist c d ^ 2) / 8 - dist (S.mid a b) (S.mid c d) ^ 2 / 4 := by
  have h1 := S.p1 a b y
  have h2 := S.p1 c d y
  have h3 := S.p1 (S.mid a b) (S.mid c d) y
  linarith

/-- The regular tetrahedron `000, 110, 101, 011` in `Q₃`. -/
def tet : Fin 4 → Fin 3 → Bool :=
  ![![false, false, false], ![true, true, false], ![true, false, true], ![false, true, true]]

theorem tet_hamming (i j : Fin 4) (h : i ≠ j) : hamming (tet i) (tet j) = 2 := by
  fin_cases i <;> fin_cases j <;> first | exact absurd rfl h | decide

variable {n : ℕ}

/-- The midpoint of `u` and `v` in `ℝⁿ`. -/
noncomputable def avg (u v : Fin n → ℝ) : Fin n → ℝ := fun k => (u k + v k) / 2

theorem esq_avg_left (u v : Fin n → ℝ) : esq u (avg u v) = esq u v / 4 := by
  simp only [esq, avg, Finset.sum_div]
  exact Finset.sum_congr rfl fun _ _ => by ring

theorem esq_avg_right (u v : Fin n → ℝ) : esq (avg u v) v = esq u v / 4 := by
  simp only [esq, avg, Finset.sum_div]
  exact Finset.sum_congr rfl fun _ _ => by ring

theorem ind_mem (σ : Fin n → Bool) (k : Fin n) : ind σ k ∈ Icc (0 : ℝ) 1 := by
  unfold ind; split <;> simp

theorem avg_mem {u v : Fin n → ℝ} (hu : ∀ k, u k ∈ Icc (0 : ℝ) 1)
    (hv : ∀ k, v k ∈ Icc (0 : ℝ) 1) (k : Fin n) : avg u v k ∈ Icc (0 : ℝ) 1 :=
  ⟨by unfold avg; linarith [(hu k).1, (hv k).1], by unfold avg; linarith [(hu k).2, (hv k).2]⟩

namespace CAT0

variable (hX : CAT0 X)
include hX

/-- An isometric map on `[0, 1]ⁿ` sends midpoints to midpoints. -/
theorem mid_eq_avg {F : (Fin n → ℝ) → X}
    (hF : ∀ u v, (∀ i, u i ∈ Icc (0 : ℝ) 1) → (∀ i, v i ∈ Icc (0 : ℝ) 1) →
      dist (F u) (F v) ^ 2 = esq u v)
    {u v : Fin n → ℝ} (hu : ∀ k, u k ∈ Icc (0 : ℝ) 1) (hv : ∀ k, v k ∈ Icc (0 : ℝ) 1) :
    hX.mid (F u) (F v) = F (avg u v) := by
  have hw := avg_mem hu hv
  have huv := hF u v hu hv
  refine (hX.midpointSpace.unique _ _ _ ?_ ?_).symm <;>
    refine eq_of_sq_eq dist_nonneg (by positivity) ?_
  · rw [hF u _ hu hw, esq_avg_left, div_pow, huv]; ring
  · rw [hF _ v hw hv, esq_avg_right, div_pow, huv]; ring

/-- **The Jung violation for `n = 2`**: for every `y`, some vertex of the tetrahedron of an
isometric `Q₃` is at squared distance `≥ 3/4` from `y`. -/
theorem tet_jung (g : (Fin 3 → Bool) → X)
    (hg : ∀ σ τ, dist (g σ) (g τ) ^ 2 = hamming σ τ) (y : X) :
    ∃ i, 3 / 4 ≤ dist y (g (tet i)) ^ 2 := by
  obtain ⟨F, hFv, hF⟩ := hX.cube_fill g hg
  have hv := fun i => ind_mem (tet i)
  have hm : ∀ i j, hX.mid (g (tet i)) (g (tet j)) = F (avg (ind (tet i)) (ind (tet j))) :=
    fun i j => by rw [← hFv, ← hFv]; exact hX.mid_eq_avg hF (hv i) (hv j)
  have e2 : ∀ i j, i ≠ j → dist (g (tet i)) (g (tet j)) ^ 2 = 2 := fun i j h => by
    rw [hg, tet_hamming i j h]; norm_num
  have e1 : dist (F (avg (ind (tet 0)) (ind (tet 1)))) (F (avg (ind (tet 2)) (ind (tet 3)))) ^ 2
      = 1 := by
    rw [hF _ _ (avg_mem (hv 0) (hv 1)) (avg_mem (hv 2) (hv 3))]
    simp [esq, avg, ind, tet, Fin.sum_univ_three]
  have q := p1_twice hX.midpointSpace (g (tet 0)) (g (tet 1)) (g (tet 2)) (g (tet 3)) y
  change _ ≤ _ - (_ + _) / 8 - dist (hX.mid _ _) (hX.mid _ _) ^ 2 / 4 at q
  rw [hm 0 1, hm 2 3, e1, e2 0 1 (by decide), e2 2 3 (by decide)] at q
  have q0 := le_trans (sq_nonneg _) q
  by_contra hc
  push_neg at hc
  linarith [hc 0, hc 1, hc 2, hc 3]

end CAT0

/-- C₂'s Jung violation in a CAT(0) space: under `B₁ = 1`, `B₄ = 4`, the tetrahedron
`T` of the isometric `Q₃` has `diam² = 2` and, for every `y`, `max d(y, T)² > c₂² · diam²`
with `c₂² = 2 / (2 · (2 + 1))`. -/
theorem cube_4_3_jung (hX : CAT0 X) (f : Sub (2 * 4) → X)
    (hB1 : ∀ x, ClassR 4 1 x → B f x = 1) (hBm : ∀ x, ClassR 4 4 x → B f x = 4) :
    (∀ i j, i ≠ j → dist (f (cubeSub 4 3 (tet i))) (f (cubeSub 4 3 (tet j))) ^ 2 = 2) ∧
      ∀ y, ∃ i, (2 : ℝ) / (2 * (2 + 1)) * 2 < dist y (f (cubeSub 4 3 (tet i))) ^ 2 := by
  have hg := cube_4_3_cat0 hX f hB1 hBm
  refine ⟨fun i j h => by rw [hg, tet_hamming i j h]; norm_num, fun y => ?_⟩
  obtain ⟨i, hi⟩ := hX.tet_jung _ hg y
  exact ⟨i, by norm_num at hi ⊢; linarith⟩

end C2Core
