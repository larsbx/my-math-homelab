/-
# Alexandrov angles: pseudometric and first variation (KLEINER-PLAN, K2)

What the space of directions needs from angles, in a CAT(0) space:

* `CAT0.cosAngle_comm`, `CAT0.cosAngle_self`: symmetry, and angle `0` from a geodesic to itself.
* **`CAT0.alexAngle_triangle`**: `∠(γ₁, γ₃) ≤ ∠(γ₁, γ₂) + ∠(γ₂, γ₃)` [BH, I.1.14]. So the angle is a
  pseudometric on geodesics issuing from one point.
* `cosCmp_sub_le`: `cosCmp s t − s/(2t) ≤ cosCmp s (d(x, z))`, so the angle can be read off with
  one endpoint fixed (`CAT0.tendsto_cosCmp_left`) [BH, II.3.5].
* **`CAT0.first_variation`**: `(d(x, z) − d(γ s, z))/s → cos ∠` as `s → 0⁺` [BH, II.3.6].

The angle triangle inequality uses no plane geometry beyond one configuration: with
`s = 2k sin b`, `t = 2k sin a`, `r = k sin (a + b)`, the point at distance `r` on the middle ray is
the midpoint of the points at distance `s`, `t` on the outer rays (`midpoint_config`).
-/
import C2Core.Angle

namespace C2Core

open Set Filter Topology

variable {X : Type*} [MetricSpace X]

/-- Rays `k ↦ (ck, c'k)` tend to `(0⁺, 0⁺)`. -/
theorem tendsto_ray {c c' : ℝ} (hc : 0 < c) (hc' : 0 < c') :
    Tendsto (fun k : ℝ => (c * k, c' * k)) (𝓝[>] 0) smallPos := by
  have key : ∀ c : ℝ, 0 < c → Tendsto (fun k : ℝ => c * k) (𝓝[>] 0) (𝓝[>] 0) := by
    intro c hc
    refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
    · have h : Tendsto (fun k : ℝ => c * k) (𝓝 0) (𝓝 (c * 0)) := tendsto_id.const_mul c
      rw [mul_zero] at h
      exact h.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with k hk
      exact mul_pos hc hk
  exact (key c hc).prodMk (key c' hc')

/-- The planar configuration behind the angle triangle inequality, as identities. -/
theorem midpoint_config (a b k : ℝ) :
    let s := 2 * Real.sin b * k
    let t := 2 * Real.sin a * k
    let r := Real.sin (a + b) * k
    s ^ 2 + r ^ 2 - 2 * s * r * Real.cos a = t ^ 2 + r ^ 2 - 2 * r * t * Real.cos b ∧
    4 * (s ^ 2 + r ^ 2 - 2 * s * r * Real.cos a) =
      s ^ 2 + t ^ 2 - 2 * s * t * Real.cos (a + b) := by
  intro s t r
  have ha := Real.sin_sq_add_cos_sq a
  have hb := Real.sin_sq_add_cos_sq b
  simp only [s, t, r, Real.sin_add, Real.cos_add]
  set A := Real.sin a
  set B := Real.sin b
  set C := Real.cos a
  set D := Real.cos b
  have hC : C ^ 2 = 1 - A ^ 2 := by linarith
  have hD : D ^ 2 = 1 - B ^ 2 := by linarith
  constructor
  · linear_combination (-4 * B ^ 2 * k ^ 2) * hC + (4 * A ^ 2 * k ^ 2) * hD
  · linear_combination (-12 * B ^ 2 * k ^ 2) * hC + (4 * A ^ 2 * k ^ 2) * hD

/-- The arithmetic of `cosCmp_sub_le`: `D = d(γ s, σ t)`, `d = d(γ s, z)`, `b = d(x, z)`. First
`D ≤ t − s(c − e)`, then `d ≤ D + b − t` in the law of cosines for `q`. -/
theorem cosCmp_sub_le_alg {s t b c e q D d : ℝ} (ht : 0 < t) (hb : 0 < b) (he : 0 < e)
    (hse : s = 2 * t * e) (hD0 : 0 ≤ D) (hd0 : 0 ≤ d) (d1 : D ^ 2 = s ^ 2 + t ^ 2 - 2 * s * t * c)
    (d2 : d ^ 2 = s ^ 2 + b ^ 2 - 2 * s * b * q) (hc : c ≤ 1) (t1 : d ≤ D + (b - t))
    (t2 : t ≤ s + D) (t3 : D ≤ s + t) : c - e ≤ q := by
  have hs : 0 < s := by rw [hse]; positivity
  have hE : D ≤ t - s * (c - e) := by
    have hsc := mul_le_mul_of_nonneg_left hc hs.le
    have hE0 : 0 ≤ t - s * (c - e) := by
      have h : 0 ≤ t * ((1 - e) ^ 2 + e ^ 2) := by positivity
      rw [hse] at hsc ⊢
      linarith
    refine (sq_le_sq₀ hD0 hE0).1 ?_
    have : (t - s * (c - e)) ^ 2 = D ^ 2 + (s * (c - e)) ^ 2 := by rw [d1, hse]; ring
    rw [this]
    linarith [sq_nonneg (s * (c - e))]
  have h3 : d ^ 2 ≤ (b - (t - D)) ^ 2 := pow_le_pow_left₀ hd0 (by linarith) 2
  have h4 : (t - D) ^ 2 ≤ s ^ 2 := sq_le_sq' (by linarith) (by linarith)
  have h5 : 2 * b * (t - D) ≤ 2 * s * b * q := by linarith
  have h6 := mul_le_mul_of_nonneg_left (show s * (c - e) ≤ t - D by linarith)
    (show 0 ≤ 2 * b by positivity)
  exact le_of_mul_le_mul_left (show 2 * s * b * (c - e) ≤ 2 * s * b * q by linarith)
    (by positivity)

namespace CAT0

variable (hX : CAT0 X)
include hX

section

variable {x y z : X} {γ σ : ℝ → X} (hγ : IsGeod x y γ) (hσ : IsGeod x z σ)
  (hxy : 0 < dist x y) (hxz : 0 < dist x z)
include hγ hσ hxy hxz

theorem cosAngle_comm : cosAngle γ σ = cosAngle σ γ := by
  have h1 := (CAT0.tendsto_cosAngle hγ hσ hX hxy hxz).comp (tendsto_ray one_pos one_pos)
  have h2 := (CAT0.tendsto_cosAngle hσ hγ hX hxz hxy).comp (tendsto_ray one_pos one_pos)
  refine tendsto_nhds_unique h1 (h2.congr fun k => ?_)
  exact cosCmp_comm σ γ (1 * k) (1 * k)

theorem alexAngle_comm : alexAngle γ σ = alexAngle σ γ := by
  rw [alexAngle, alexAngle, hX.cosAngle_comm hγ hσ hxy hxz]

omit hX hxy in
/-- Moving the second point out to `z` costs at most `s/(2t)` in the comparison cosine, in every
metric space. -/
theorem _root_.C2Core.cosCmp_sub_le {s t : ℝ} (hs : 0 < s) (hs' : s ≤ dist x y) (ht : 0 < t)
    (ht' : t ≤ dist x z) : cosCmp γ σ s t - s / (2 * t) ≤ cosCmp γ σ s (dist x z) := by
  have a1 := hγ.dist_left hs.le hs'
  have a2 := hσ.dist_left ht.le ht'
  have a3 : dist (σ t) (σ (dist x z)) = dist x z - t := by
    rw [hσ.2.1]; exact hσ.dist_right ht.le ht'
  have t1 := dist_triangle (γ s) (σ t) (σ (dist x z))
  have t2 := dist_triangle x (γ s) (σ t)
  have t3 := dist_triangle_left (γ s) (σ t) x
  rw [a3] at t1
  rw [a1, a2] at t2 t3
  exact cosCmp_sub_le_alg ht hxz (by positivity) (by field_simp) dist_nonneg dist_nonneg
    (dist_sq_eq_cosCmp γ σ hs ht) (dist_sq_eq_cosCmp γ σ hs hxz)
    (cosCmp_le_one hγ hσ hs hs' ht ht') t1 t2 t3

/-- **The angle with one endpoint fixed** [BH, II.3.5]. -/
theorem tendsto_cosCmp_left :
    Tendsto (fun s => cosCmp γ σ s (dist x z)) (𝓝[>] 0) (𝓝 (cosAngle γ σ)) := by
  refine tendsto_order.2 ⟨fun a ha => ?_, fun a ha => ?_⟩
  · -- along `t = Ms`, with `1/(2M) = (cosAngle − a)/2`
    set κ := cosAngle γ σ
    have hκ : 0 < κ - a := sub_pos.2 ha
    have hM : 0 < 1 / (κ - a) := by positivity
    have hlim := (CAT0.tendsto_cosAngle hγ hσ hX hxy hxz).comp (tendsto_ray one_pos hM)
    have h1 := hlim.eventually (lt_mem_nhds (show (κ + a) / 2 < κ by linarith))
    have h2 := (tendsto_ray one_pos hM).eventually (Ioo_mem_smallPos hxy hxz)
    filter_upwards [h1, h2] with s hs hb
    have hs0 : 0 < 1 * s := hb.1.1
    have key := cosCmp_sub_le hγ hσ hxz hs0 hb.1.2.le hb.2.1 hb.2.2.le
    have e : 1 * s / (2 * (1 / (κ - a) * s)) = (κ - a) / 2 := by
      rw [one_mul] at hs0 ⊢
      field_simp
    simp only [Function.comp_apply] at hs
    rw [e] at key
    simp only [one_mul] at key hs
    linarith
  · filter_upwards [Ioo_mem_nhdsGT hxy] with s hs
    exact (CAT0.cosCmp_le_cosAngle hγ hσ hX hxy hxz hs.1 hs.2.le hxz le_rfl).trans_lt ha

/-- **First variation** [BH, II.3.6]: moving from `x` along `γ`, the distance to `z` drops at the
rate `cos ∠`. -/
theorem first_variation :
    Tendsto (fun s => (dist x z - dist (γ s) z) / s) (𝓝[>] 0) (𝓝 (cosAngle γ σ)) := by
  have h0 : Tendsto (fun s : ℝ => s) (𝓝[>] 0) (𝓝 0) :=
    tendsto_id.mono_left nhdsWithin_le_nhds
  have hd : Tendsto (fun s => dist (γ s) z) (𝓝[>] 0) (𝓝 (dist x z)) := by
    refine tendsto_iff_dist_tendsto_zero.2 (squeeze_zero' (.of_forall fun _ => dist_nonneg) ?_ h0)
    filter_upwards [Ioo_mem_nhdsGT hxy] with s hs
    have := dist_dist_dist_le_left (γ s) x z
    rwa [dist_comm (γ s) x, hγ.dist_left hs.1.le hs.2.le] at this
  have hlim := (((hX.tendsto_cosCmp_left hγ hσ hxy hxz).const_mul (2 * dist x z)).sub h0).div
    (hd.const_add (dist x z)) (add_pos hxz hxz).ne'
  have e : (2 * dist x z * cosAngle γ σ - 0) / (dist x z + dist x z) = cosAngle γ σ := by
    rw [sub_zero, ← two_mul]
    exact mul_div_cancel_left₀ _ (mul_pos two_pos hxz).ne'
  rw [e] at hlim
  refine hlim.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with s hs
  have hs0 : (0 : ℝ) < s := hs
  have hq := dist_sq_eq_cosCmp γ σ hs0 hxz
  rw [hσ.2.1] at hq
  have hpos : 0 < dist x z + dist (γ s) z := add_pos_of_pos_of_nonneg hxz dist_nonneg
  show (2 * dist x z * cosCmp γ σ s (dist x z) - s) / (dist x z + dist (γ s) z) =
    (dist x z - dist (γ s) z) / s
  rw [div_eq_div_iff hpos.ne' hs0.ne']
  linear_combination hq

end

theorem cosAngle_self {x y : X} {γ : ℝ → X} (hγ : IsGeod x y γ) (hxy : 0 < dist x y) :
    cosAngle γ γ = 1 := by
  have h := (CAT0.tendsto_cosAngle hγ hγ hX hxy hxy).comp (tendsto_ray one_pos one_pos)
  refine tendsto_nhds_unique h (tendsto_const_nhds.congr' ?_)
  filter_upwards [self_mem_nhdsWithin] with k hk
  have hk0 : k ≠ 0 := ne_of_gt hk
  simp only [Function.comp_apply, cosCmp, one_mul, dist_self]
  field_simp
  ring

theorem alexAngle_self {x y : X} {γ : ℝ → X} (hγ : IsGeod x y γ) (hxy : 0 < dist x y) :
    alexAngle γ γ = 0 := by
  rw [alexAngle, hX.cosAngle_self hγ hxy, Real.arccos_one]

/-- **The triangle inequality for Alexandrov angles** [BH, I.1.14]. -/
theorem alexAngle_triangle {x y₁ y₂ y₃ : X} {γ₁ γ₂ γ₃ : ℝ → X} (h₁ : IsGeod x y₁ γ₁)
    (h₂ : IsGeod x y₂ γ₂) (h₃ : IsGeod x y₃ γ₃) (p₁ : 0 < dist x y₁) (p₂ : 0 < dist x y₂)
    (p₃ : 0 < dist x y₃) : alexAngle γ₁ γ₃ ≤ alexAngle γ₁ γ₂ + alexAngle γ₂ γ₃ := by
  by_contra hlt
  push_neg at hlt
  have m₁₂ := CAT0.cosAngle_mem h₁ h₂ hX p₁ p₂
  have m₂₃ := CAT0.cosAngle_mem h₂ h₃ hX p₂ p₃
  have m₁₃ := CAT0.cosAngle_mem h₁ h₃ hX p₁ p₃
  have n₁₂ : 0 ≤ alexAngle γ₁ γ₂ := Real.arccos_nonneg _
  have n₂₃ : 0 ≤ alexAngle γ₂ γ₃ := Real.arccos_nonneg _
  have hπ : alexAngle γ₁ γ₃ ≤ Real.pi := Real.arccos_le_pi _
  -- widen both angles a little: `a + b` is still below `∠(γ₁, γ₃)`
  obtain ⟨a, b, ha, hb, hab⟩ : ∃ a b, alexAngle γ₁ γ₂ < a ∧ alexAngle γ₂ γ₃ < b ∧
      a + b < alexAngle γ₁ γ₃ := by
    set g := alexAngle γ₁ γ₃ - (alexAngle γ₁ γ₂ + alexAngle γ₂ γ₃) with hg
    exact ⟨alexAngle γ₁ γ₂ + g / 3, alexAngle γ₂ γ₃ + g / 3, by linarith, by linarith, by linarith⟩
  have ca : Real.cos a < cosAngle γ₁ γ₂ := by
    rw [← Real.cos_arccos m₁₂.1 m₁₂.2]
    exact Real.cos_lt_cos_of_nonneg_of_le_pi n₁₂ (by linarith) ha
  have cb : Real.cos b < cosAngle γ₂ γ₃ := by
    rw [← Real.cos_arccos m₂₃.1 m₂₃.2]
    exact Real.cos_lt_cos_of_nonneg_of_le_pi n₂₃ (by linarith) hb
  have cab : cosAngle γ₁ γ₃ < Real.cos (a + b) := by
    rw [← Real.cos_arccos m₁₃.1 m₁₃.2]
    exact Real.cos_lt_cos_of_nonneg_of_le_pi (by linarith) hπ hab
  have sa : 0 < 2 * Real.sin a :=
    mul_pos two_pos (Real.sin_pos_of_pos_of_lt_pi (by linarith) (by linarith))
  have sb : 0 < 2 * Real.sin b :=
    mul_pos two_pos (Real.sin_pos_of_pos_of_lt_pi (by linarith) (by linarith))
  have sab : 0 < Real.sin (a + b) := Real.sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  -- one small `k` at which all three comparison cosines are close to their limits
  have e₁₂ := ((CAT0.tendsto_cosAngle h₁ h₂ hX p₁ p₂).comp (tendsto_ray sb sab)).eventually
    (lt_mem_nhds ca)
  have e₂₃ := ((CAT0.tendsto_cosAngle h₂ h₃ hX p₂ p₃).comp (tendsto_ray sab sa)).eventually
    (lt_mem_nhds cb)
  have e₁₃ := ((CAT0.tendsto_cosAngle h₁ h₃ hX p₁ p₃).comp (tendsto_ray sb sa)).eventually
    (gt_mem_nhds cab)
  have hpos : ∀ᶠ k : ℝ in 𝓝[>] 0, 0 < k := self_mem_nhdsWithin
  obtain ⟨k, ⟨⟨c₁₂, c₂₃⟩, c₁₃⟩, hk0⟩ := (((e₁₂.and e₂₃).and e₁₃).and hpos).exists
  simp only [Function.comp_apply] at c₁₂ c₂₃ c₁₃
  have hs := mul_pos sb hk0
  have ht := mul_pos sa hk0
  have hr := mul_pos sab hk0
  obtain ⟨i1, i2⟩ := midpoint_config a b k
  have d₁₂ := dist_sq_eq_cosCmp γ₁ γ₂ hs hr
  have d₂₃ := dist_sq_eq_cosCmp γ₂ γ₃ hr ht
  have d₁₃ := dist_sq_eq_cosCmp γ₁ γ₃ hs ht
  have tri := dist_triangle (γ₁ (2 * Real.sin b * k)) (γ₂ (Real.sin (a + b) * k))
    (γ₃ (2 * Real.sin a * k))
  have tri2 := pow_le_pow_left₀ dist_nonneg tri 2
  have l₁₂ := mul_lt_mul_of_pos_left c₁₂ (mul_pos (mul_pos two_pos hs) hr)
  have l₂₃ := mul_lt_mul_of_pos_left c₂₃ (mul_pos (mul_pos two_pos hr) ht)
  have l₁₃ := mul_lt_mul_of_pos_left c₁₃ (mul_pos (mul_pos two_pos hs) ht)
  linarith [sq_nonneg (dist (γ₁ (2 * Real.sin b * k)) (γ₂ (Real.sin (a + b) * k)) -
    dist (γ₂ (Real.sin (a + b) * k)) (γ₃ (2 * Real.sin a * k)))]

end CAT0

end C2Core
