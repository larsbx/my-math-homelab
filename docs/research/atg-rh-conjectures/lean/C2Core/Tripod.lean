/-
# The tripod is `CAT0`

The tripod: three copies of `[0, ∞)` glued at `0`, realized as the union of the coordinate
rays `t • eᵢ` in `ℓ¹(Fin 3)`. It is the simplest space that branches, so `cat0_tripod` tests
`CAT0` where `cat0_real` cannot: on `ℝ` every comparison is an equality, while a tripod
triangle with one vertex per leg is strictly thinner than its comparison triangle.
-/
import C2Core.Trees

namespace C2Core

/-- Points `t • eᵢ`, `t ≥ 0`, with the `ℓ¹` metric. -/
@[ext] structure Tripod where
  v : Fin 3 → ℝ
  spec : ∃ i, ∃ t, 0 ≤ t ∧ v = Pi.single i t

namespace Tripod

instance : MetricSpace Tripod where
  dist p q := ∑ k, |p.v k - q.v k|
  dist_self p := by simp
  dist_comm p q := by simp only [abs_sub_comm]
  dist_triangle p q r := by
    rw [← Finset.sum_add_distrib]; exact Finset.sum_le_sum fun k _ => abs_sub_le _ _ _
  eq_of_dist_eq_zero {p q} h := by
    have h0 := (Finset.sum_eq_zero_iff_of_nonneg fun k _ => abs_nonneg _).1 h
    exact Tripod.ext (funext fun k => sub_eq_zero.1 (abs_eq_zero.1 (h0 k (Finset.mem_univ k))))

/-- The point at distance `t` along leg `i`. -/
def pt (i : Fin 3) (t : ℝ) (ht : 0 ≤ t) : Tripod := ⟨Pi.single i t, ⟨i, t, ht, rfl⟩⟩

/-- Gromov product at the centre. -/
noncomputable def g (i j : Fin 3) (t s : ℝ) : ℝ := if i = j then min t s else 0

theorem dist_mk {i j : Fin 3} {t s : ℝ} (ht : 0 ≤ t) (hs : 0 ≤ s) :
    dist (pt i t ht) (pt j s hs) = t + s - 2 * g i j t s := by
  change ∑ k, |(Pi.single i t : Fin 3 → ℝ) k - (Pi.single j s : Fin 3 → ℝ) k| = _
  have hm : |t - s| = t + s - 2 * min t s := by
    rcases le_total t s with h | h
    · rw [min_eq_left h, abs_of_nonpos (by linarith)]; ring
    · rw [min_eq_right h, abs_of_nonneg (by linarith)]; ring
  fin_cases i <;> fin_cases j <;>
    simp [g, Fin.sum_univ_three, Pi.single_apply, abs_of_nonneg ht, abs_of_nonneg hs, hm] <;>
    ring

theorem exists_mk (p : Tripod) : ∃ i t, ∃ ht : 0 ≤ t, p = pt i t ht := by
  obtain ⟨i, t, ht, h⟩ := p.spec
  exact ⟨i, t, ht, Tripod.ext h⟩

set_option maxHeartbeats 4000000 in
/-- Gromov's four-point condition for the Gromov products `g`. -/
theorem four_g (i₁ i₂ i₃ i₄ : Fin 3) {t₁ t₂ t₃ t₄ : ℝ} (h₁ : 0 ≤ t₁) (h₂ : 0 ≤ t₂) (h₃ : 0 ≤ t₃)
    (h₄ : 0 ≤ t₄) :
    min (g i₁ i₃ t₁ t₃ + g i₂ i₄ t₂ t₄) (g i₁ i₄ t₁ t₄ + g i₂ i₃ t₂ t₃) ≤
      g i₁ i₂ t₁ t₂ + g i₃ i₄ t₃ t₄ := by
  fin_cases i₁ <;> fin_cases i₂ <;> fin_cases i₃ <;> fin_cases i₄ <;>
    simp only [g, Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, Fin.isValue, Fin.reduceEq,
      if_true, if_false, add_zero, zero_add] <;>
    simp only [min_def] <;> split_ifs <;> linarith

theorem fourPoint : FourPoint Tripod := by
  intro p q r u
  obtain ⟨i₁, t₁, h₁, rfl⟩ := exists_mk p
  obtain ⟨i₂, t₂, h₂, rfl⟩ := exists_mk q
  obtain ⟨i₃, t₃, h₃, rfl⟩ := exists_mk r
  obtain ⟨i₄, t₄, h₄, rfl⟩ := exists_mk u
  simp only [dist_mk]
  rcases min_le_iff.1 (four_g i₁ i₂ i₃ i₄ h₁ h₂ h₃ h₄) with h | h
  · exact le_max_of_le_left (by linarith)
  · exact le_max_of_le_right (by linarith)

/-- The line through legs `i` (negative half) and `j` (positive half). -/
noncomputable def line (i j : Fin 3) (r : ℝ) : Tripod :=
  if h : r ≤ 0 then pt i (-r) (by linarith) else pt j r (by linarith)

theorem dist_line {i j : Fin 3} (hij : i ≠ j) (r r' : ℝ) :
    dist (line i j r) (line i j r') = |r - r'| := by
  unfold line
  split_ifs with h h' h' <;> rw [dist_mk] <;> simp only [g, hij, hij.symm, if_true, if_false]
  · rcases le_total (-r) (-r') with k | k
    · rw [min_eq_left k, abs_of_nonneg (by linarith)]; ring
    · rw [min_eq_right k, abs_of_nonpos (by linarith)]; ring
  · rw [abs_of_neg (by linarith)]; ring
  · rw [abs_of_pos (by linarith)]; ring
  · rcases le_total r r' with k | k
    · rw [min_eq_left k, abs_of_nonpos (by linarith)]; ring
    · rw [min_eq_right k, abs_of_nonneg (by linarith)]; ring

/-- Every pair of points lies on one line. -/
theorem exists_line (p q : Tripod) :
    ∃ i j, i ≠ j ∧ ∃ a b, p = line i j a ∧ q = line i j b := by
  obtain ⟨i, t, ht, rfl⟩ := exists_mk p
  obtain ⟨j, s, hs, rfl⟩ := exists_mk q
  have hl : ∀ {i j : Fin 3} {t : ℝ} (ht : 0 ≤ t), line i j (-t) = pt i t ht := by
    intro i j t ht
    unfold line; rw [dif_pos (by linarith)]; simp only [neg_neg]
  have hr : ∀ {i j : Fin 3} {t : ℝ} (ht : 0 ≤ t), line i j t = pt j t ht := by
    intro i j t ht
    unfold line
    split_ifs with h
    · have : t = 0 := le_antisymm h ht
      subst this; ext k; simp [pt]
    · rfl
  by_cases hij : i = j
  · subst hij
    obtain ⟨k, hk⟩ : ∃ k : Fin 3, i ≠ k := by fin_cases i <;> decide
    exact ⟨i, k, hk, -t, -s, (hl ht).symm, (hl hs).symm⟩
  · exact ⟨i, j, hij, -t, s, (hl ht).symm, (hr hs).symm⟩

end Tripod

/-- Geodesics along an isometric line. -/
theorem IsGeod.of_line {X : Type*} [MetricSpace X] {L : ℝ → X}
    (hL : ∀ r r', dist (L r) (L r') = |r - r'|) (a b : ℝ) :
    IsGeod (L a) (L b) (fun u => L (a + u * (if a ≤ b then 1 else -1))) := by
  have hab := hL a b
  refine ⟨by simp, ?_, fun s t _ _ _ _ => ?_⟩
  · rw [hab]; congr 1
    split_ifs with h
    · rw [abs_of_nonpos (by linarith)]; ring
    · rw [abs_of_pos (by linarith)]; ring
  · rw [hL]
    split_ifs <;> [rw [show a + s * 1 - (a + t * 1) = s - t by ring];
      rw [show a + s * -1 - (a + t * -1) = -(s - t) by ring, abs_neg]]

theorem Tripod.geod (p q : Tripod) : ∃ γ, IsGeod p q γ := by
  obtain ⟨i, j, hij, a, b, rfl, rfl⟩ := Tripod.exists_line p q
  exact ⟨_, IsGeod.of_line (Tripod.dist_line hij) a b⟩

/-- **The tripod is `CAT0`.** -/
theorem cat0_tripod : CAT0 Tripod := cat0_of_fourPoint Tripod.geod Tripod.fourPoint

end C2Core
