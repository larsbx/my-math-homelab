/-
# Alexandrov angles in CAT(0) spaces, and the Flat Triangle Lemma by angle (KLEINER-PLAN, K2)

For geodesics `γ, σ` from one point `x`, `cosCmp γ σ s t` is the cosine of the comparison angle
at `x` of the triangle `x, γ s, σ t`. Cosines avoid `arccos` until the last step.

* `cosCmp_le_one`, `neg_one_le_cosCmp`: it is a cosine, in every metric space.
* `CAT0.cosCmp_anti`: in a CAT(0) space it is antitone in `s` and `t` [BH, II.3.1].
* **`CAT0.tendsto_cosAngle`**: so it converges as `s, t → 0⁺`: the Alexandrov angle `alexAngle`
  exists, as a limit and not only as a `limsup` [BH, I.1.12, II.3.1].
* **`CAT0.alexAngle_le`**: the angle is at most the comparison angle [BH, II.1.7(4)].
* `CAT0.sharp_of_cosAngle`: equality there makes the triangle sharp at every interior point
  of a side, hence **`CAT0.flat_triangle_of_angle`**, the Flat Triangle Lemma as [BH, II.2.9]
  states it. `CAT0.flat_triangle_of_pair`: one sharp pair of points on two sides suffices too.
-/
import C2Core.FlatTriangle

namespace C2Core

open Set Filter Topology

variable {X : Type*} [MetricSpace X]

/-- Cosine of the comparison angle at `γ 0 = σ 0` of `γ s` and `σ t`. -/
noncomputable def cosCmp (γ σ : ℝ → X) (s t : ℝ) : ℝ :=
  (s ^ 2 + t ^ 2 - dist (γ s) (σ t) ^ 2) / (2 * s * t)

theorem cosCmp_comm (γ σ : ℝ → X) (s t : ℝ) : cosCmp γ σ s t = cosCmp σ γ t s := by
  unfold cosCmp
  rw [dist_comm (σ t), add_comm (t ^ 2), mul_right_comm 2 t s]

/-- `cosCmp` determines the distance (law of cosines). -/
theorem dist_sq_eq_cosCmp (γ σ : ℝ → X) {s t : ℝ} (hs : 0 < s) (ht : 0 < t) :
    dist (γ s) (σ t) ^ 2 = s ^ 2 + t ^ 2 - 2 * s * t * cosCmp γ σ s t := by
  unfold cosCmp
  rw [mul_div_cancel₀ _ (show 2 * s * t ≠ 0 by positivity)]
  ring

/-- Filter of small positive parameters `(s, t)`. -/
noncomputable def smallPos : Filter (ℝ × ℝ) := 𝓝[>] (0 : ℝ) ×ˢ 𝓝[>] (0 : ℝ)

instance : NeBot smallPos := by unfold smallPos; infer_instance

theorem Ioo_mem_smallPos {a b : ℝ} (ha : 0 < a) (hb : 0 < b) :
    Ioo 0 a ×ˢ Ioo 0 b ∈ smallPos :=
  Filter.prod_mem_prod (Ioo_mem_nhdsGT ha) (Ioo_mem_nhdsGT hb)

/-- Cosine of the Alexandrov angle: the limit of `cosCmp` at `0⁺`, when it exists. -/
noncomputable def cosAngle (γ σ : ℝ → X) : ℝ :=
  limUnder smallPos fun p : ℝ × ℝ => cosCmp γ σ p.1 p.2

/-- The Alexandrov angle between two geodesics from one point. **Review:** [BH, I.1.12] takes
the `limsup` of comparison angles; in a CAT(0) space this is a limit (`tendsto_cosAngle`). -/
noncomputable def alexAngle (γ σ : ℝ → X) : ℝ := Real.arccos (cosAngle γ σ)

section

variable {x y z : X} {γ σ : ℝ → X} (hγ : IsGeod x y γ) (hσ : IsGeod x z σ)
include hγ hσ

theorem cosCmp_le_one {s t : ℝ} (hs : 0 < s) (hs' : s ≤ dist x y) (ht : 0 < t)
    (ht' : t ≤ dist x z) : cosCmp γ σ s t ≤ 1 := by
  have a := hγ.dist_left hs.le hs'
  have b := hσ.dist_left ht.le ht'
  have h1 := dist_triangle x (σ t) (γ s)
  have h2 := dist_triangle x (γ s) (σ t)
  rw [dist_comm (σ t)] at h1
  rw [a, b] at h1 h2
  rw [cosCmp, div_le_one (by positivity)]
  nlinarith [sq_le_sq' (by linarith : -dist (γ s) (σ t) ≤ s - t) (by linarith)]

theorem neg_one_le_cosCmp {s t : ℝ} (hs : 0 < s) (hs' : s ≤ dist x y) (ht : 0 < t)
    (ht' : t ≤ dist x z) : -1 ≤ cosCmp γ σ s t := by
  have h := dist_triangle_left (γ s) (σ t) x
  rw [hγ.dist_left hs.le hs', hσ.dist_left ht.le ht'] at h
  rw [cosCmp, le_div_iff₀ (by positivity)]
  nlinarith [pow_le_pow_left₀ dist_nonneg h 2]

variable (hX : CAT0 X)
include hX

/-- Shrinking `s` opens no angle: Stewart's inequality on `[x, γ s]`. -/
theorem CAT0.cosCmp_anti_left {s s' t : ℝ} (hs' : 0 < s') (hss : s' ≤ s) (hs : s ≤ dist x y)
    (ht : 0 < t) (ht' : t ≤ dist x z) : cosCmp γ σ s t ≤ cosCmp γ σ s' t := by
  have hs0 : 0 < s := hs'.trans_le hss
  have hd := hγ.dist_left hs0.le hs
  have key := hX.stewart (hγ.restrict hs0.le hs) (σ t) hs'.le (by rwa [hd])
  rw [hd, dist_comm (σ t) x, hσ.dist_left ht.le ht', dist_comm (σ t), dist_comm (σ t)] at key
  obtain ⟨u, hu⟩ : ∃ u, s' / s = u := ⟨_, rfl⟩
  have hsu : s' = u * s := by rw [← hu, div_mul_cancel₀ _ hs0.ne']
  rw [hu] at key
  rw [cosCmp, cosCmp, div_le_div_iff₀ (by positivity) (by positivity)]
  generalize dist (γ s') (σ t) = d' at key ⊢
  generalize dist (γ s) (σ t) = d at key ⊢
  rw [hsu]
  nlinarith [mul_le_mul_of_nonneg_left key (show 0 ≤ 2 * s * t by positivity)]

/-- **Monotonicity** [BH, II.3.1]: the comparison angle at `x` shrinks with `s` and `t`. -/
theorem CAT0.cosCmp_anti {s s' t t' : ℝ} (hs' : 0 < s') (hss : s' ≤ s) (hs : s ≤ dist x y)
    (ht' : 0 < t') (htt : t' ≤ t) (ht : t ≤ dist x z) :
    cosCmp γ σ s t ≤ cosCmp γ σ s' t' :=
  (CAT0.cosCmp_anti_left hγ hσ hX hs' hss hs (ht'.trans_le htt) ht).trans <| by
    rw [cosCmp_comm γ σ, cosCmp_comm γ σ]
    exact CAT0.cosCmp_anti_left hσ hγ hX ht' htt ht hs' (hss.trans hs)

variable (hxy : 0 < dist x y) (hxz : 0 < dist x z)
include hxy hxz

/-- **The Alexandrov angle exists** in a CAT(0) space, as a limit. -/
theorem CAT0.tendsto_cosAngle :
    Tendsto (fun p : ℝ × ℝ => cosCmp γ σ p.1 p.2) smallPos (𝓝 (cosAngle γ σ)) := by
  set S : Set (ℝ × ℝ) := Ioc 0 (dist x y) ×ˢ Ioc 0 (dist x z)
  set f : ℝ × ℝ → ℝ := fun p => cosCmp γ σ p.1 p.2
  have hne : (f '' S).Nonempty :=
    ⟨_, (dist x y, dist x z), ⟨⟨hxy, le_rfl⟩, ⟨hxz, le_rfl⟩⟩, rfl⟩
  have hbd : BddAbove (f '' S) := ⟨1, by
    rintro _ ⟨p, ⟨hp, hq⟩, rfl⟩
    exact cosCmp_le_one hγ hσ hp.1 hp.2 hq.1 hq.2⟩
  have hlim : Tendsto f smallPos (𝓝 (sSup (f '' S))) := by
    refine tendsto_order.2 ⟨fun a ha => ?_, fun a ha => ?_⟩
    · obtain ⟨_, ⟨p, ⟨hp, hq⟩, rfl⟩, hap⟩ := exists_lt_of_lt_csSup hne ha
      filter_upwards [Ioo_mem_smallPos hp.1 hq.1] with q hq'
      exact hap.trans_le (CAT0.cosCmp_anti hγ hσ hX hq'.1.1 hq'.1.2.le hp.2 hq'.2.1
        hq'.2.2.le hq.2)
    · filter_upwards [Ioo_mem_smallPos hxy hxz] with q hq
      exact (le_csSup hbd ⟨q, ⟨⟨hq.1.1, hq.1.2.le⟩, ⟨hq.2.1, hq.2.2.le⟩⟩, rfl⟩).trans_lt ha
  have e : cosAngle γ σ = sSup (f '' S) := hlim.limUnder_eq
  rw [e]; exact hlim

/-- Every comparison cosine is at most that of the Alexandrov angle. -/
theorem CAT0.cosCmp_le_cosAngle {s t : ℝ} (hs : 0 < s) (hs' : s ≤ dist x y) (ht : 0 < t)
    (ht' : t ≤ dist x z) : cosCmp γ σ s t ≤ cosAngle γ σ :=
  ge_of_tendsto (CAT0.tendsto_cosAngle hγ hσ hX hxy hxz) <| by
    filter_upwards [Ioo_mem_smallPos hs ht] with q hq
    exact CAT0.cosCmp_anti hγ hσ hX hq.1.1 hq.1.2.le hs' hq.2.1 hq.2.2.le ht'

theorem CAT0.cosAngle_mem : cosAngle γ σ ∈ Icc (-1 : ℝ) 1 := by
  have hev := Ioo_mem_smallPos hxy hxz
  constructor
  · refine ge_of_tendsto (CAT0.tendsto_cosAngle hγ hσ hX hxy hxz) ?_
    filter_upwards [hev] with q hq
    exact neg_one_le_cosCmp hγ hσ hq.1.1 hq.1.2.le hq.2.1 hq.2.2.le
  · refine le_of_tendsto (CAT0.tendsto_cosAngle hγ hσ hX hxy hxz) ?_
    filter_upwards [hev] with q hq
    exact cosCmp_le_one hγ hσ hq.1.1 hq.1.2.le hq.2.1 hq.2.2.le

/-- **The Alexandrov angle is at most the comparison angle** [BH, II.1.7(4)]. -/
theorem CAT0.alexAngle_le :
    alexAngle γ σ ≤ Real.arccos (cosCmp γ σ (dist x y) (dist x z)) :=
  Real.arccos_le_arccos (CAT0.cosCmp_le_cosAngle hγ hσ hX hxy hxz hxy le_rfl hxz le_rfl)

omit hX hxz in
/-- If shrinking `s` alone keeps the comparison angle of the whole triangle, then `z` is sharp
against `γ s`: both distances obey the law of cosines with one angle. -/
theorem sharp_of_cosCmp {A B C : ℂ} (hAB : ‖B - A‖ = dist x y) (hBC : ‖C - B‖ = dist y z)
    (hCA : ‖A - C‖ = dist z x) (hxz : 0 < dist x z) {s : ℝ} (hs : 0 < s)
    (h : cosCmp γ σ s (dist x z) = cosCmp γ σ (dist x y) (dist x z)) :
    dist z (γ s) = ‖C - seg A B (dist x y) s‖ := by
  have hCA' : ‖C - A‖ = dist x z := by rw [norm_sub_rev, hCA, dist_comm]
  have d1 := dist_sq_eq_cosCmp γ σ hs hxz
  have d2 := dist_sq_eq_cosCmp γ σ hxy hxz
  rw [h, hσ.2.1] at d1
  rw [hγ.2.1, hσ.2.1] at d2
  have e1 := norm_sub_seg_sq hAB hxy.ne' C s
  have e2 := norm_sub_seg_sq hAB hxy.ne' C (dist x y)
  rw [seg_len hAB, hBC, div_self hxy.ne'] at e2
  refine eq_of_sq_eq dist_nonneg (norm_nonneg _) ?_
  rw [dist_comm z (γ s), d1, e1, hCA']
  rw [hCA', d2] at e2
  generalize (C - A).re * (B - A).re + (C - A).im * (B - A).im = κ at e2 ⊢
  have hκ : κ = dist x y * dist x z * cosCmp γ σ (dist x y) (dist x z) := by linarith
  rw [hκ]
  linear_combination (2 * dist x z * cosCmp γ σ (dist x y) (dist x z)) *
    (div_mul_cancel₀ s hxy.ne')

/-- **Equality of angles is sharpness**: if the Alexandrov angle at `x` is the comparison
angle, `z` is sharp against every point of `[x, y]`. -/
theorem CAT0.sharp_of_cosAngle {A B C : ℂ} (hAB : ‖B - A‖ = dist x y)
    (hBC : ‖C - B‖ = dist y z) (hCA : ‖A - C‖ = dist z x)
    (h : cosAngle γ σ = cosCmp γ σ (dist x y) (dist x z)) {s : ℝ} (hs : 0 < s)
    (hs' : s ≤ dist x y) : dist z (γ s) = ‖C - seg A B (dist x y) s‖ :=
  sharp_of_cosCmp hγ hσ hxy hAB hBC hCA hxz hs <| le_antisymm
    ((CAT0.cosCmp_le_cosAngle hγ hσ hX hxy hxz hs hs' hxz le_rfl).trans h.le)
    (CAT0.cosCmp_anti hγ hσ hX hs hs' le_rfl hxz le_rfl le_rfl)

/-- **The Flat Triangle Lemma, by angle** [BH, II.2.9]. If the Alexandrov angle at `x` equals
the comparison angle, the triangle bounds a solid flat triangle. -/
theorem CAT0.flat_triangle_of_angle {A B C : ℂ} (hAB : ‖B - A‖ = dist x y)
    (hBC : ‖C - B‖ = dist y z) (hCA : ‖A - C‖ = dist z x)
    (h : alexAngle γ σ = Real.arccos (cosCmp γ σ (dist x y) (dist x z))) :
    IsFlatTriangle A B C x y z := by
  have hmem := CAT0.cosAngle_mem hγ hσ hX hxy hxz
  have hcos := congrArg Real.cos h
  rw [alexAngle, Real.cos_arccos hmem.1 hmem.2, Real.cos_arccos
    (neg_one_le_cosCmp hγ hσ hxy le_rfl hxz le_rfl)
    (cosCmp_le_one hγ hσ hxy le_rfl hxz le_rfl)] at hcos
  exact hX.flat_triangle hγ hAB hBC hCA (half_pos hxy) (half_lt_self hxy)
    (CAT0.sharp_of_cosAngle hγ hσ hX hxy hxz hAB hBC hCA hcos (half_pos hxy)
      (half_lt_self hxy).le)

/-- The same conclusion from **one sharp pair**: points `γ s`, `σ t` other than `x`, with `γ s`
interior, at their comparison distance. -/
theorem CAT0.flat_triangle_of_pair {A B C : ℂ} (hAB : ‖B - A‖ = dist x y)
    (hBC : ‖C - B‖ = dist y z) (hCA : ‖A - C‖ = dist z x) {s t : ℝ} (hs : 0 < s)
    (hs' : s < dist x y) (ht : 0 < t) (ht' : t ≤ dist x z)
    (h : cosCmp γ σ s t = cosCmp γ σ (dist x y) (dist x z)) :
    IsFlatTriangle A B C x y z :=
  hX.flat_triangle hγ hAB hBC hCA hs hs' <|
    sharp_of_cosCmp hγ hσ hxy hAB hBC hCA hxz hs <| le_antisymm
      ((CAT0.cosCmp_anti hγ hσ hX hs le_rfl hs'.le ht ht' le_rfl).trans h.le)
      (CAT0.cosCmp_anti hγ hσ hX hs hs'.le le_rfl hxz le_rfl le_rfl)

end

end C2Core
