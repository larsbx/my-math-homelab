/-
# C2-NOTE Lemma 3.2: from the certificate to "δ is constant on class r"

* Coordinate subspaces `coordSub S = 𝔽₂^S`: `finrank = |S|`, `𝔽₂^S ⊔ 𝔽₂^T = 𝔽₂^{S∪T}`,
  and an invertible matrix with `MapsInto S T` carries `𝔽₂^S` onto `𝔽₂^T` when `|S| = |T|`.
* `GL(n, 𝔽₂)` acts on subspaces (and pairs) by images; class `r` and the (★) relation are
  invariant, and the action is transitive on class-`r` pairs (`Transitivity`).
* `eqvGen_orbit`: if generators of `G` send `x₀` into its (★)-component, so does all of `G`.
* `lemma32`: hence any `δ` with `δ x = δ y` for (★)-related `x, y` is constant on class `r`.
-/
import C2Core.Grassmann
import C2Core.Transitivity

open Matrix Submodule Module

namespace C2Core

variable {n : ℕ}

abbrev Vec (n : ℕ) := Fin n → ZMod 2
abbrev Sub (n : ℕ) := Submodule (ZMod 2) (Vec n)

/-! ### Coordinate subspaces -/

/-- `𝔽₂^S = {v | v i = 0 for i ∉ S}`. -/
def coordSub (S : Finset (Fin n)) : Sub n where
  carrier := coord S
  add_mem' ha hb i hi := by simp [ha i hi, hb i hi]
  zero_mem' i _ := rfl
  smul_mem' c v hv i hi := by simp [hv i hi]

theorem mem_coordSub {S : Finset (Fin n)} {v : Vec n} : v ∈ coordSub S ↔ ∀ i ∉ S, v i = 0 :=
  Iff.rfl

/-- Restriction to the coordinates in `S`. -/
def coordEquiv (S : Finset (Fin n)) : coordSub S ≃ₗ[ZMod 2] (S → ZMod 2) where
  toFun v k := (v : Vec n) k
  invFun w := ⟨fun i => if h : i ∈ S then w ⟨i, h⟩ else 0, fun i hi => by simp [hi]⟩
  map_add' _ _ := rfl
  map_smul' _ _ := rfl
  left_inv v := by
    ext i
    by_cases h : i ∈ S
    · simp [h]
    · simp [h, v.2 i h]
  right_inv w := by ext k; simp [k.2]

theorem finrank_coordSub (S : Finset (Fin n)) : finrank (ZMod 2) (coordSub S) = S.card := by
  rw [(coordEquiv S).finrank_eq]; simp

theorem coordSub_union (S T : Finset (Fin n)) :
    coordSub (S ∪ T) = coordSub S ⊔ coordSub T := by
  apply le_antisymm
  · intro v hv
    rw [mem_sup]
    refine ⟨fun i => if i ∈ S then v i else 0, fun i hi => by simp [hi],
      fun i => if i ∈ S then 0 else v i, fun i hi => ?_, by ext i; by_cases h : i ∈ S <;> simp [h]⟩
    by_cases h : i ∈ S
    · simp [h]
    · simp [h, hv i (by simp [h, hi])]
  · exact sup_le (fun v hv i hi => hv i fun h => hi (Finset.mem_union_left _ h))
      (fun v hv i hi => hv i fun h => hi (Finset.mem_union_right _ h))

/-! ### The action of `GL(n, 𝔽₂)` -/

/-- `u` as a linear automorphism of `𝔽₂ⁿ`. -/
def linEquiv (u : GL (Fin n) (ZMod 2)) : Vec n ≃ₗ[ZMod 2] Vec n :=
  LinearEquiv.ofLinear (toLin' u.1) (toLin' u⁻¹.1)
    (by rw [← toLin'_mul, ← Units.val_mul, mul_inv_cancel, Units.val_one, toLin'_one])
    (by rw [← toLin'_mul, ← Units.val_mul, inv_mul_cancel, Units.val_one, toLin'_one])

theorem linEquiv_apply (u : GL (Fin n) (ZMod 2)) (v : Vec n) : linEquiv u v = u.1 *ᵥ v := by
  simp [linEquiv, toLin'_apply]

/-- `u • P`, written explicitly (Mathlib's pointwise instances would compete). -/
def act (u : GL (Fin n) (ZMod 2)) (P : Sub n) : Sub n := P.map (linEquiv u)

theorem act_one (P : Sub n) : act 1 P = P := by
  ext v; simp [act, mem_map, linEquiv_apply]

theorem act_mul (u w : GL (Fin n) (ZMod 2)) (P : Sub n) : act (u * w) P = act u (act w P) := by
  ext v; simp [act, mem_map, linEquiv_apply, mulVec_mulVec]

theorem act_sup (u : GL (Fin n) (ZMod 2)) (P Q : Sub n) : act u (P ⊔ Q) = act u P ⊔ act u Q :=
  Submodule.map_sup _ _ _

theorem finrank_act (u : GL (Fin n) (ZMod 2)) (P : Sub n) :
    finrank (ZMod 2) ↥(act u P) = finrank (ZMod 2) P :=
  (linEquiv u).finrank_map_eq P

/-- Every linear automorphism is some `u ∈ GL(n, 𝔽₂)`. -/
theorem exists_gl (e : Vec n ≃ₗ[ZMod 2] Vec n) : ∃ u : GL (Fin n) (ZMod 2), ∀ P : Sub n,
    act u P = P.map e := by
  let u : GL (Fin n) (ZMod 2) :=
    ⟨LinearMap.toMatrix' e.toLinearMap, LinearMap.toMatrix' e.symm.toLinearMap,
      by rw [← LinearMap.toMatrix'_comp]; simp,
      by rw [← LinearMap.toMatrix'_comp]; simp⟩
  refine ⟨u, fun P => ?_⟩
  have : ∀ v, linEquiv u v = e v := fun v => by
    simp [linEquiv, u, toLin'_toMatrix']
  ext v; simp [act, mem_map, this]

theorem smul_coordSub {u : GL (Fin n) (ZMod 2)} {S T : Finset (Fin n)}
    (h : MapsInto S T u.1) (hc : S.card = T.card) : act u (coordSub S) = coordSub T := by
  have hle : act u (coordSub S) ≤ coordSub T := by
    rintro _ ⟨v, hv, rfl⟩
    rw [linEquiv_apply]
    exact (mapsInto_iff S T u.1).1 h v hv
  exact eq_of_le_of_finrank_eq hle (by rw [finrank_act, finrank_coordSub, finrank_coordSub, hc])

/-! ### Class `r` and the (★) relation -/

abbrev Pair (n : ℕ) := Sub n × Sub n

def actP (u : GL (Fin n) (ZMod 2)) (x : Pair n) : Pair n := (act u x.1, act u x.2)

/-- `(P, P')` has class `r` among `m`-dimensional subspaces. -/
def ClassR (m r : ℕ) (x : Pair n) : Prop :=
  finrank (ZMod 2) x.1 = m ∧ finrank (ZMod 2) x.2 = m ∧ finrank (ZMod 2) ↥(x.1 ⊔ x.2) = m + r

/-- (★): `x = (K+R₀+S₀, K+R₁+S₀)` and `y = (K+R₀+S₁, K+R₁+S₁)` for a direct sum
`K ⊕ R₀ ⊕ R₁ ⊕ S₀ ⊕ S₁` of dimensions `m−r−1, r, r, 1, 1` (a quadrilateral of type (r, 1)). -/
def Star (m r : ℕ) (x y : Pair n) : Prop :=
  ∃ K R₀ R₁ S₀ S₁ : Sub n,
    finrank (ZMod 2) K + r + 1 = m ∧ finrank (ZMod 2) R₀ = r ∧ finrank (ZMod 2) R₁ = r ∧
    finrank (ZMod 2) S₀ = 1 ∧ finrank (ZMod 2) S₁ = 1 ∧
    finrank (ZMod 2) ↥(K ⊔ R₀ ⊔ R₁ ⊔ S₀ ⊔ S₁) = m + r + 1 ∧
    x = (K ⊔ R₀ ⊔ S₀, K ⊔ R₁ ⊔ S₀) ∧ y = (K ⊔ R₀ ⊔ S₁, K ⊔ R₁ ⊔ S₁)

theorem star_act {m r : ℕ} (u : GL (Fin n) (ZMod 2)) {x y : Pair n} (h : Star m r x y) :
    Star m r (actP u x) (actP u y) := by
  obtain ⟨K, R₀, R₁, S₀, S₁, hK, h0, h1, h2, h3, hsum, rfl, rfl⟩ := h
  refine ⟨act u K, act u R₀, act u R₁, act u S₀, act u S₁, by rw [finrank_act, hK],
    by rw [finrank_act, h0], by rw [finrank_act, h1], by rw [finrank_act, h2],
    by rw [finrank_act, h3], by rw [← act_sup, ← act_sup, ← act_sup, ← act_sup, finrank_act, hsum],
    by simp only [actP, act_sup], by simp only [actP, act_sup]⟩

/-! ### The orbit argument -/

section orbit

variable {G X : Type*} [Group G] (act : G → X → X) (h1 : ∀ x, act 1 x = x)
  (hmul : ∀ a b x, act (a * b) x = act a (act b x)) {R : X → X → Prop}
  (hR : ∀ g x y, R x y → R (act g x) (act g y))

omit [Group G] in
include hR in
theorem eqvGen_act (g : G) {x y : X} (h : Relation.EqvGen R x y) :
    Relation.EqvGen R (act g x) (act g y) := by
  induction h with
  | rel x y h => exact .rel _ _ (hR g x y h)
  | refl x => exact .refl _
  | symm x y _ ih => exact .symm _ _ ih
  | trans x y z _ _ ih1 ih2 => exact .trans _ _ _ ih1 ih2

include h1 hmul hR in
/-- If every generator sends `x₀` into its `R`-component, every group element does. -/
theorem eqvGen_orbit (x₀ : X) {gens : Set G} (hgen : Subgroup.closure gens = ⊤)
    (hstep : ∀ g ∈ gens, Relation.EqvGen R x₀ (act g x₀)) (g : G) :
    Relation.EqvGen R x₀ (act g x₀) := by
  let H : Subgroup G :=
    { carrier := {g | Relation.EqvGen R x₀ (act g x₀)}
      one_mem' := by simp only [Set.mem_setOf_eq, h1]; exact .refl x₀
      mul_mem' := fun {a b} ha hb => by
        simp only [Set.mem_setOf_eq, hmul] at *
        exact .trans _ _ _ ha (eqvGen_act act hR a hb)
      inv_mem' := fun {a} ha => by
        simp only [Set.mem_setOf_eq] at *
        have := eqvGen_act act hR a⁻¹ ha
        rw [← hmul, inv_mul_cancel, h1] at this
        exact .symm _ _ this }
  have : Subgroup.closure gens ≤ H := (Subgroup.closure_le H).2 hstep
  exact (hgen ▸ this) (Subgroup.mem_top g)

end orbit

theorem eqvGen_const {X α : Type*} {R : X → X → Prop} {δ : X → α}
    (hδ : ∀ x y, R x y → δ x = δ y) {a b : X} (h : Relation.EqvGen R a b) : δ a = δ b := by
  induction h with
  | rel _ _ h => exact hδ _ _ h
  | refl => rfl
  | symm _ _ _ ih => exact ih.symm
  | trans _ _ _ _ _ ih1 ih2 => exact ih1.trans ih2

/-! ### Lemma 3.2 -/

/-- Lemma 3.2, given a pair `x₀` of class `r` and generators of `GL(n, 𝔽₂)` each of which
fixes `x₀` or makes a (★)-move from it: any `δ` that the (★) identities make equal on
(★)-related pairs is constant on class `r`. -/
theorem lemma32 {α : Type*} {m r : ℕ} (x₀ : Pair n) (hx₀ : ClassR m r x₀)
    (gens : List (Mat n)) (hgen : Subgroup.closure {u : GL (Fin n) (ZMod 2) | u.1 ∈ gens} = ⊤)
    (hstep : ∀ u : GL (Fin n) (ZMod 2), u.1 ∈ gens → actP u x₀ = x₀ ∨ Star m r x₀ (actP u x₀))
    (δ : Pair n → α) (hδ : ∀ x y, Star m r x y → δ x = δ y) :
    ∀ x, ClassR m r x → δ x = δ x₀ := by
  intro x hx
  obtain ⟨a1, a2, a3⟩ := hx₀
  obtain ⟨b1, b2, b3⟩ := hx
  have i1 := finrank_sup_add_finrank_inf_eq x₀.1 x₀.2
  have i2 := finrank_sup_add_finrank_inf_eq x.1 x.2
  obtain ⟨e, he1, he2⟩ := exists_equiv_pair x₀.1 x₀.2 x.1 x.2 (by omega) (by omega) (by omega)
  obtain ⟨u, hu⟩ := exists_gl e
  have hux : actP u x₀ = x := Prod.ext (by simp [actP, hu, he1]) (by simp [actP, hu, he2])
  have key := eqvGen_orbit actP (fun x => by simp [actP, act_one])
    (fun a b x => by simp [actP, act_mul]) (fun g _ _ h => star_act g h) x₀ hgen
    (fun v hv => (hstep v hv).elim (fun h => by rw [h]; exact .refl _) (.rel _ _)) u
  rw [hux] at key
  exact (eqvGen_const hδ key).symm

/-! ### Lemma 3.2 from a coordinate certificate -/

/-- `lemma32` with `x₀ = (𝔽₂^P, 𝔽₂^P')` and generators given as a certificate: the first `N`
fix `P` and `P'` entrywise, the last is a move `g` with `gP = K ∪ R₀ ∪ {s₁}`, etc. All
hypotheses but `hgen` are finite checks. -/
theorem lemma32_coord {α : Type*} {m r : ℕ} (P P' gP gP' Kc R0 R1 : Finset (Fin n))
    (s₀ s₁ : Fin n) (gens : List (Mat n)) (N : ℕ) (g : Mat n)
    (hlen : gens.length = N + 1) (hlast : gens.getD N 0 = g)
    (hstab : ∀ k < N, MapsInto P P (gens.getD k 0) ∧ MapsInto P' P' (gens.getD k 0))
    (hmP : MapsInto P gP g) (hmP' : MapsInto P' gP' g)
    (hgen : Subgroup.closure {u : GL (Fin n) (ZMod 2) | u.1 ∈ gens} = ⊤)
    (hP : P = Kc ∪ R0 ∪ {s₀}) (hP' : P' = Kc ∪ R1 ∪ {s₀}) (hgP : gP = Kc ∪ R0 ∪ {s₁})
    (hgP' : gP' = Kc ∪ R1 ∪ {s₁}) (hK : Kc.card + r + 1 = m) (h0 : R0.card = r)
    (h1 : R1.card = r) (hsum : (Kc ∪ R0 ∪ R1 ∪ {s₀} ∪ {s₁}).card = m + r + 1)
    (hc : P.card = m) (hc' : P'.card = m) (hcu : (P ∪ P').card = m + r) (hgc : gP.card = m)
    (hgc' : gP'.card = m) (δ : Pair n → α) (hδ : ∀ x y, Star m r x y → δ x = δ y) :
    ∀ x, ClassR m r x → δ x = δ (coordSub P, coordSub P') := by
  refine lemma32 _ ⟨by rw [finrank_coordSub, hc], by rw [finrank_coordSub, hc'],
    by rw [← coordSub_union, finrank_coordSub, hcu]⟩ gens hgen ?_ δ hδ
  intro u hu
  obtain ⟨k, hk, hku⟩ := List.mem_iff_getElem.1 hu
  have hget : gens.getD k 0 = u.1 := by rw [List.getD_eq_getElem _ _ hk, hku]
  rcases Nat.lt_or_ge k N with hkN | hkN
  · left
    obtain ⟨a, b⟩ := hstab k hkN
    rw [hget] at a b
    exact Prod.ext (smul_coordSub a rfl) (smul_coordSub b rfl)
  · right
    have hkN' : k = N := by omega
    subst hkN'
    rw [hlast] at hget
    rw [hget] at hmP hmP'
    refine ⟨coordSub Kc, coordSub R0, coordSub R1, coordSub {s₀}, coordSub {s₁},
      by rw [finrank_coordSub, hK], by rw [finrank_coordSub, h0], by rw [finrank_coordSub, h1],
      by rw [finrank_coordSub, Finset.card_singleton],
      by rw [finrank_coordSub, Finset.card_singleton],
      by rw [← coordSub_union, ← coordSub_union, ← coordSub_union, ← coordSub_union,
        finrank_coordSub, hsum], ?_, ?_⟩
    · rw [← coordSub_union, ← coordSub_union, ← coordSub_union, ← coordSub_union, ← hP, ← hP']
    · rw [actP, smul_coordSub hmP (hc.trans hgc.symm), smul_coordSub hmP' (hc'.trans hgc'.symm),
        ← coordSub_union, ← coordSub_union, ← coordSub_union, ← coordSub_union, ← hgP, ← hgP']
