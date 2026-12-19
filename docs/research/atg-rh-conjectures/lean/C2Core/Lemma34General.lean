/-
# C2-NOTE Lemmas 3.3–3.4 for every (m, n), and Corollary B from the cube obstruction

* `gmask`, `gcube_ok`: in `𝔽₂^{m+m}` with `a_i = i`, `b_i = ℓ + i` (`i < ℓ`) and
  `c = [2ℓ, m + ℓ)`, the coordinate subspaces `P_σ = ⟨c, σ_i ? b_i : a_i⟩` have dimension
  `m` and `dim(P_σ + P_τ) = m + |σ − τ|`, for **every** `ℓ < m` (`Cube.lean` checks
  `ℓ < m ≤ 4` by `decide`).
* `lemma33_gen`: hence Lemma 3.2's conclusion embeds `Q_ℓ` isometrically, and
  `cube_of_gap_zero`: `B₁ = 1`, `B_m = m` give an isometric `Q_ℓ` in any `MidpointSpace`.
* `UCond 𝒳 ℓ`: the note's condition (U), with ultralimits along free ultrafilters.
* `lemma34_U`, `theoremA_U`: **Lemma 3.4 and Theorem A for every class of complete CAT(0)
  spaces with (U)**, every `m > ℓ`.
* `uCond_of_noCube`, `lemma34_gen`, `jungCn_of_noCube`: on the Jung class (U) is `NoCube n ℓ`
  (no such space contains an isometric `Q_ℓ`), so `NoCube n ℓ` gives an expander sequence
  for `JungCAT0 n`.
  `jungC2'` rederives `jungC2` this way from `no_cube_of_jung` (`ℓ = 3`).

What remains of Corollary B (Jung form, every `n`) is exactly `NoCube n ℓ` for some `ℓ`.
-/
import C2Core.Lemma34
import C2Core.Lemma32General

namespace C2Core

open Filter Topology Module

universe u

/-! ### The cube in `𝔽₂^{m+m}`, for every `ℓ < m` -/

section Cube

variable {ℓ : ℕ}

/-- `a_i = i` if `σ i = false`, `b_i = ℓ + i` if `σ i = true`. -/
def ecoord (σ : Fin ℓ → Bool) (i : Fin ℓ) : ℕ := if σ i then ℓ + i.val else i.val

theorem ecoord_lt (σ : Fin ℓ → Bool) (i : Fin ℓ) : ecoord σ i < 2 * ℓ := by
  unfold ecoord; split_ifs <;> omega

theorem ecoord_eq {σ τ : Fin ℓ → Bool} {i j : Fin ℓ} (h : ecoord σ i = ecoord τ j) :
    i = j ∧ σ i = τ j := by
  unfold ecoord at h
  have hi := i.2; have hj := j.2
  split_ifs at h with h1 h2 h2
  · have : i = j := Fin.ext (by omega)
    subst this; exact ⟨rfl, h1.trans h2.symm⟩
  · omega
  · omega
  · have : i = j := Fin.ext (by omega)
    subst this
    simp only [Bool.not_eq_true] at h1 h2
    exact ⟨rfl, h1.trans h2.symm⟩

theorem ecoord_inj (σ : Fin ℓ → Bool) : Function.Injective (ecoord σ) :=
  fun _ _ h => (ecoord_eq h).1

/-- The coordinates of `P_σ` in `Fin (m + m)`. -/
def gmask (m ℓ : ℕ) (σ : Fin ℓ → Bool) : Finset (Fin (m + m)) :=
  Finset.univ.filter fun k => (2 * ℓ ≤ k.val ∧ k.val < m + ℓ) ∨ ∃ i, k.val = ecoord σ i

/-- `gmask` read in `ℕ`. -/
theorem gmask_map {m : ℕ} (hℓ : ℓ ≤ m) (σ : Fin ℓ → Bool) :
    (gmask m ℓ σ).map Fin.valEmbedding =
      Finset.Ico (2 * ℓ) (m + ℓ) ∪ Finset.univ.image (ecoord σ) := by
  ext x
  simp only [gmask, Finset.mem_map, Finset.mem_filter, Finset.mem_univ, true_and,
    Fin.valEmbedding_apply, Finset.mem_union, Finset.mem_Ico, Finset.mem_image]
  constructor
  · rintro ⟨k, hk, rfl⟩
    rcases hk with hk | ⟨i, hi⟩
    · exact Or.inl hk
    · exact Or.inr ⟨i, hi.symm⟩
  · rintro (hx | ⟨i, rfl⟩)
    · exact ⟨⟨x, by omega⟩, Or.inl hx, rfl⟩
    · exact ⟨⟨ecoord σ i, by have := ecoord_lt σ i; omega⟩, Or.inr ⟨i, rfl⟩, rfl⟩

theorem disj_Ico_image (σ τ : Fin ℓ → Bool) {a : ℕ} :
    Disjoint (Finset.Ico (2 * ℓ) a) (Finset.univ.image (ecoord σ) ∪ Finset.univ.image (ecoord τ)) :=
  Finset.disjoint_left.2 fun x hx hy => by
    simp only [Finset.mem_Ico, Finset.mem_union, Finset.mem_image, Finset.mem_univ,
      true_and] at hx hy
    rcases hy with ⟨i, rfl⟩ | ⟨i, rfl⟩
    · have := ecoord_lt σ i; omega
    · have := ecoord_lt τ i; omega

theorem card_gmask {m : ℕ} (hℓ : ℓ ≤ m) (σ : Fin ℓ → Bool) : (gmask m ℓ σ).card = m := by
  rw [← Finset.card_map Fin.valEmbedding, gmask_map hℓ,
    Finset.card_union_of_disjoint (by simpa using disj_Ico_image σ σ),
    Nat.card_Ico, Finset.card_image_of_injective _ (ecoord_inj σ)]
  simp; omega

/-- The `b`/`a` coordinates of `P_σ ∪ P_τ` number `ℓ + |σ − τ|`. -/
theorem card_image_union (σ τ : Fin ℓ → Bool) :
    (Finset.univ.image (ecoord σ) ∪ Finset.univ.image (ecoord τ)).card = ℓ + hamming σ τ := by
  classical
  have hsd : Finset.univ.image (ecoord σ) ∪ Finset.univ.image (ecoord τ) =
      Finset.univ.image (ecoord σ) ∪
        (Finset.univ.filter fun i => σ i ≠ τ i).image (ecoord τ) := by
    ext x
    simp only [Finset.mem_union, Finset.mem_image, Finset.mem_univ, true_and,
      Finset.mem_filter]
    constructor
    · rintro (h | ⟨i, rfl⟩)
      · exact Or.inl h
      · by_cases h : σ i = τ i
        · exact Or.inl ⟨i, by simp [ecoord, h]⟩
        · exact Or.inr ⟨i, h, rfl⟩
    · rintro (h | ⟨i, -, rfl⟩)
      · exact Or.inl h
      · exact Or.inr ⟨i, rfl⟩
  rw [hsd, Finset.card_union_of_disjoint, Finset.card_image_of_injective _ (ecoord_inj σ),
    Finset.card_image_of_injective _ (ecoord_inj τ)]
  · simp [hamming]
  · refine Finset.disjoint_left.2 fun x hx hy => ?_
    simp only [Finset.mem_image, Finset.mem_univ, true_and, Finset.mem_filter] at hx hy
    obtain ⟨i, rfl⟩ := hx
    obtain ⟨j, hj, he⟩ := hy
    obtain ⟨rfl, h⟩ := ecoord_eq he
    exact hj h.symm

theorem hamming_le (σ τ : Fin ℓ → Bool) : hamming σ τ ≤ ℓ := by
  unfold hamming
  exact (Finset.card_filter_le _ _).trans (by simp)

theorem card_gmask_union {m : ℕ} (hℓ : ℓ ≤ m) (σ τ : Fin ℓ → Bool) :
    (gmask m ℓ σ ∪ gmask m ℓ τ).card = m + hamming σ τ := by
  rw [← Finset.card_map Fin.valEmbedding, Finset.map_union, gmask_map hℓ, gmask_map hℓ,
    show Finset.Ico (2 * ℓ) (m + ℓ) ∪ Finset.univ.image (ecoord σ) ∪
        (Finset.Ico (2 * ℓ) (m + ℓ) ∪ Finset.univ.image (ecoord τ)) =
      Finset.Ico (2 * ℓ) (m + ℓ) ∪
        (Finset.univ.image (ecoord σ) ∪ Finset.univ.image (ecoord τ)) by
      ext; simp only [Finset.mem_union]; tauto,
    Finset.card_union_of_disjoint (disj_Ico_image σ τ), Nat.card_Ico, card_image_union]
  omega

/-- `P_σ`. -/
def gcube (m ℓ : ℕ) (σ : Fin ℓ → Bool) : Sub (m + m) := coordSub (gmask m ℓ σ)

theorem gcube_classR {m : ℕ} (hℓ : ℓ ≤ m) (σ τ : Fin ℓ → Bool) :
    ClassR m (hamming σ τ) (gcube m ℓ σ, gcube m ℓ τ) :=
  classR_coord (card_gmask hℓ σ) (card_gmask hℓ τ) (card_gmask_union hℓ σ τ)

theorem gcube_eq {m : ℕ} (hℓ : ℓ ≤ m) {σ τ : Fin ℓ → Bool} (h0 : hamming σ τ = 0) :
    gcube m ℓ σ = gcube m ℓ τ := by
  have cu := card_gmask_union (m := m) hℓ σ τ
  have c1 := card_gmask (m := m) hℓ σ
  have c2 := card_gmask (m := m) hℓ τ
  rw [h0, add_zero] at cu
  have e1 : gmask m ℓ σ ∪ gmask m ℓ τ = gmask m ℓ σ :=
    (Finset.eq_of_subset_of_card_le Finset.subset_union_left (by omega)).symm
  have e2 : gmask m ℓ τ = gmask m ℓ σ :=
    Finset.eq_of_subset_of_card_le (e1 ▸ Finset.subset_union_right) (by omega)
  rw [gcube, gcube, e2]

variable {X : Type*} [MetricSpace X]

/-- **Lemma 3.3, every `ℓ < m`.** -/
theorem lemma33_gen {m : ℕ} (hℓ : ℓ < m) (f : Sub (m + m) → X)
    (hf : ∀ r, 0 < r → r < m → ∀ x, ClassR m r x → sqd f x = r) (σ τ : Fin ℓ → Bool) :
    dist (f (gcube m ℓ σ)) (f (gcube m ℓ τ)) ^ 2 = hamming σ τ := by
  rcases Nat.eq_zero_or_pos (hamming σ τ) with h0 | hpos
  · rw [gcube_eq hℓ.le h0, h0, dist_self]; simp
  · exact hf _ hpos (by have := hamming_le σ τ; omega) _ (gcube_classR hℓ.le σ τ)

/-- **Lemmas 3.2–3.3, every `ℓ < m`.** `B₁ = 1` and `B_m = m` give an isometric `Q_ℓ`. -/
theorem cube_of_gap_zero (S : MidpointSpace X) {m : ℕ} (hℓ : ℓ < m) (f : Sub (m + m) → X)
    (hB1 : ∀ x, ClassR m 1 x → B f x = 1) (hBm : ∀ x, ClassR m m x → B f x = m)
    (σ τ : Fin ℓ → Bool) :
    dist (f (gcube m ℓ σ)) (f (gcube m ℓ τ)) ^ 2 = hamming σ τ :=
  lemma33_gen hℓ f (lemma32_full_gen S f hB1 hBm) σ τ

end Cube

/-! ### Lemma 3.4, every `(m, n)` -/

/-- **The cube obstruction.** No CAT(0) space with the `n`-dimensional Jung bound contains
an isometric `Q_ℓ` (Hamming cube with metric `√|σ − τ|`). This is condition (U) of the note
on the Jung class, since that class is closed under rescaled ultralimits (`UData.cat0`,
`UData.jung`). -/
def NoCube (n ℓ : ℕ) : Prop :=
  ∀ (X : Type u) [MetricSpace X], CAT0 X → JungBound n X →
    ∀ g : (Fin ℓ → Bool) → X, (∀ σ τ, dist (g σ) (g τ) ^ 2 = hamming σ τ) → False

/-- The uniform certificates of `Lemma32General`. -/
def certGen (m : ℕ) : ∀ k, 0 < k → k < m → CoordCert (m + m) m k :=
  fun _ _ hk => GenCert.cert hk

/-- **Condition (U)** of the note, for a class `𝒳`: for spaces `X k ∈ 𝒳`, scales `r k > 0`,
base points and a free ultrafilter `ω` on `ℕ` (`ω ≤ atTop`), the ultralimit contains no
isometric `Q_ℓ`. -/
def UCond (𝒳 : SpaceClass.{u}) (ℓ : ℕ) : Prop :=
  ∀ D : UData.{u}, (∀ k, 𝒳 (D.X k)) → (D.ω : Filter ℕ) ≤ atTop →
    ∀ g : (Fin ℓ → Bool) → D.Ult, (∀ σ τ, dist (g σ) (g τ) ^ 2 = hamming σ τ) → False

/-- **Lemma 3.4 (gap), every `m > ℓ`, for any class of CAT(0) spaces with (U).** There is
`η > 0` with `B_m(f) ≤ (m − η)·B₁(f)` for every `X ∈ 𝒳` and every `f : Sub (m + m) → X`.
The note's compactness argument: rescale counterexamples to `B₁ = 1`, pass to the
ultralimit along `Ultrafilter.of atTop`, where `B₁ = 1`, `B_m = m` give an isometric `Q_ℓ`. -/
theorem lemma34_U (𝒳 : SpaceClass.{u}) (hcat𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X)
    {ℓ m : ℕ} (hℓm : ℓ < m) (hU : UCond 𝒳 ℓ) :
    ∃ η > 0, ∀ (X : Type u) [MetricSpace X], 𝒳 X →
      ∀ f : Sub (m + m) → X, ∀ xm x1 : Pair (m + m), ClassR m m xm → ClassR m 1 x1 →
        B f xm ≤ (m - η) * B f x1 := by
  by_contra hcon
  push_neg at hcon
  choose X inst h𝒳 f xm x1 hxm hx1 hlt using
    fun k : ℕ => hcon (1 / (k + 1)) (by positivity)
  have hcat : ∀ k, CAT0 (X k) := fun k => hcat𝒳 _ (h𝒳 k)
  obtain ⟨Pm, P1, hPm, hP1⟩ := exists_class_pairs (m := m) (by omega)
  have hB1 : ∀ k, B (f k) (x1 k) = B (f k) P1 := fun k => B_class _ (hx1 k) hP1
  have hBm : ∀ k, B (f k) (xm k) = B (f k) Pm := fun k => B_class _ (hxm k) hPm
  have hle : ∀ k, B (f k) Pm ≤ m * B (f k) P1 := fun k =>
    B_le_mul (hcat k).midpointSpace (f k) (certGen m) hP1 m (by omega) le_rfl Pm hPm
  have hpos : ∀ k, 0 < B (f k) P1 := fun k => by
    by_contra h
    have h0 : B (f k) P1 = 0 := le_antisymm (not_lt.1 h) (B_nonneg _ _)
    have := hlt k
    rw [hB1, hBm, h0, mul_zero] at this
    have := hle k
    rw [h0, mul_zero] at this
    linarith
  -- rescale to `B₁ = 1`
  set r : ℕ → ℝ := fun k => 1 / √(B (f k) P1)
  have hr : ∀ k, 0 < r k := fun k => by have := hpos k; positivity
  have hr2 : ∀ k, r k ^ 2 * B (f k) P1 = 1 := fun k => by
    simp only [r, div_pow, one_pow, Real.sq_sqrt (hpos k).le]
    exact div_mul_cancel₀ _ (hpos k).ne'
  set U0 := Pm.1
  have hU0 : finrank (ZMod 2) U0 = m := hPm.1
  let D : UData.{u} :=
    { X := X, inst := inst, ω := Ultrafilter.of atTop, r := r, hr := hr, o := fun k => f k U0 }
  set K : ℝ := (Fintype.card (GL (Fin (m + m)) (ZMod 2)) : ℝ)
  have hbdd : ∀ U : Sub (m + m), finrank (ZMod 2) U = m → D.Bdd fun k => f k U :=
    fun U hU => ⟨√(K * m), fun k => by
      have := sqd_le_B1 (hcat k).midpointSpace (f k) (certGen m) hP1 hU hU0
      simp only [sqd] at this
      refine (Real.le_sqrt (mul_nonneg (hr k).le dist_nonneg) (by positivity)).2 ?_
      show (r k * dist (f k U) (f k U0)) ^ 2 ≤ K * m
      calc (r k * dist (f k U) (f k U0)) ^ 2
          ≤ r k ^ 2 * (K * (m : ℕ) * B (f k) P1) := by
            rw [mul_pow]; exact mul_le_mul_of_nonneg_left this (sq_nonneg _)
        _ = K * m * (r k ^ 2 * B (f k) P1) := by ring
        _ = K * m := by rw [hr2 k, mul_one]⟩
  let F : Sub (m + m) → D.Ult := fun U =>
    if h : finrank (ZMod 2) U = m then UData.pt (fun k => f k U) (hbdd U h)
    else UData.pt (fun k => f k U0) (hbdd U0 hU0)
  have hF : ∀ (U : Sub (m + m)) (h : finrank (ZMod 2) U = m),
      F U = UData.pt (fun k => f k U) (hbdd U h) :=
    fun U h => dif_pos h
  -- `B` passes to the limit
  have hBlim : ∀ {x : Pair (m + m)} {s : ℕ}, ClassR m s x →
      Tendsto (fun k => r k ^ 2 * B (f k) x) (D.ω : Filter ℕ) (𝓝 (B F x)) := by
    intro x s hx
    have hg : ∀ g, Tendsto (fun k => r k ^ 2 * sqd (f k) (actP g x)) (D.ω : Filter ℕ)
        (𝓝 (sqd F (actP g x))) := by
      intro g
      obtain ⟨h1, h2, -⟩ := classR_act g hx
      simp only [sqd, hF _ h1, hF _ h2]
      exact UData.tendsto_dist_sq _ _
    refine ((tendsto_finset_sum Finset.univ fun g _ => hg g).div_const K).congr fun k => ?_
    simp only [B, K, ← Finset.mul_sum, mul_div_assoc]
  have hω : (D.ω : Filter ℕ) ≤ atTop := Ultrafilter.of_le atTop
  have lim1 : B F P1 = 1 :=
    tendsto_nhds_unique (hBlim hP1) (tendsto_const_nhds.congr fun k => (hr2 k).symm)
  have limm : B F Pm = m := by
    refine le_antisymm (le_of_tendsto' (hBlim hPm) fun k => ?_) ?_
    · have := mul_le_mul_of_nonneg_left (hle k) (sq_nonneg (r k))
      nlinarith [hr2 k]
    · refine le_of_forall_pos_le_add fun ε hε => ?_
      obtain ⟨N, hN⟩ := exists_nat_one_div_lt hε
      have hev : ∀ᶠ k in (D.ω : Filter ℕ), m - ε ≤ r k ^ 2 * B (f k) Pm :=
        ((eventually_ge_atTop N).filter_mono hω).mono fun k hk => by
          have h := hlt k
          rw [hB1, hBm] at h
          have h' := mul_lt_mul_of_pos_left h (pow_pos (hr k) 2)
          have hk' : (1 : ℝ) / (k + 1) ≤ 1 / (N + 1) :=
            one_div_le_one_div_of_le (by positivity) (by exact_mod_cast Nat.succ_le_succ hk)
          have := hr2 k
          nlinarith
      have := ge_of_tendsto (hBlim hPm) hev
      linarith
  have hcat' : CAT0 D.Ult := UData.cat0 (D := D) hcat
  exact hU D h𝒳 hω (fun σ => F (gcube m ℓ σ))
    (cube_of_gap_zero hcat'.midpointSpace hℓm F (fun x hx => (B_class F hx hP1).trans lim1)
      (fun x hx => (B_class F hx hPm).trans limm))

/-- **Theorem A.** Every class of complete CAT(0) spaces with (U) has an expander sequence:
one sequence of bounded-degree graphs, with one constant, for all spaces of the class. -/
theorem theoremA_U (𝒳 : SpaceClass.{u})
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ CompleteSpace X) {ℓ : ℕ}
    (hU : UCond 𝒳 ℓ) : IsExpanderSeq 𝒳 := by
  obtain ⟨η, hη, h⟩ := lemma34_U 𝒳 (fun X _ hX => (h𝒳 X hX).1) (m := ℓ + 2) (by omega) hU
  obtain ⟨Pm, P1, hPm, hP1⟩ := exists_class_pairs (m := ℓ + 2) (by omega)
  exact theoremA 𝒳 h𝒳 (m := ℓ + 2) (by omega) (κ := (ℓ + 2 : ℕ) - η) (by linarith) hPm hP1
    fun X _ hX f => h X hX f Pm P1 hPm hP1

/-- On the Jung class, (U) is the cube obstruction: ultralimits of CAT(0) spaces with the
`n`-dimensional Jung bound are again such spaces (`UData.cat0`, `UData.jung`). -/
theorem uCond_of_noCube {n ℓ : ℕ} (𝒳 : SpaceClass.{u})
    (h𝒳 : ∀ (X : Type u) [MetricSpace X], 𝒳 X → CAT0 X ∧ JungBound n X)
    (hno : NoCube.{u} n ℓ) : UCond 𝒳 ℓ := fun D hD _ g hg =>
  hno D.Ult (UData.cat0 (D := D) fun k => (h𝒳 _ (hD k)).1)
    (UData.jung (D := D) fun k => (h𝒳 _ (hD k)).2) g hg

/-- `lemma34_U` on the Jung class. -/
theorem lemma34_gen {n ℓ m : ℕ} (hℓm : ℓ < m) (hno : NoCube.{u} n ℓ) :
    ∃ η > 0, ∀ (X : Type u) [MetricSpace X], CAT0 X → JungBound n X →
      ∀ f : Sub (m + m) → X, ∀ xm x1 : Pair (m + m), ClassR m m xm → ClassR m 1 x1 →
        B f xm ≤ (m - η) * B f x1 := by
  obtain ⟨η, hη, h⟩ := lemma34_U (fun X _ => CAT0 X ∧ JungBound n X) (fun _ _ hX => hX.1) hℓm
    (uCond_of_noCube _ (fun _ _ hX => hX) hno)
  exact ⟨η, hη, fun X _ hX hJ => h X ⟨hX, hJ⟩⟩

/-- **Corollary B (Jung form) from the cube obstruction.** If no CAT(0) space with the
`n`-dimensional Jung bound contains an isometric `Q_ℓ`, then one sequence of bounded-degree
graphs is an expander sequence, with one constant, for all of `JungCAT0 n`. -/
theorem jungCn_of_noCube {n ℓ : ℕ} (hno : NoCube.{u} n ℓ) : IsExpanderSeq (JungCAT0.{u} n) :=
  theoremA_U _ (fun _ _ hX => ⟨hX.1, hX.2.1⟩)
    (uCond_of_noCube _ (fun _ _ hX => ⟨hX.1, hX.2.2⟩) hno)

/-- `NoCube 2 3`, from the vertex tetrahedron of `Q₃` (`no_cube_of_jung`). -/
theorem noCube_2_3 : NoCube.{u} 2 3 := fun _ _ hX hJ g hg => hX.no_cube_of_jung hJ g hg

/-- Consistency: C₂ (Jung form) again, through the general route. -/
theorem jungC2' : JungC2.{u} := jungCn_of_noCube noCube_2_3

end C2Core
