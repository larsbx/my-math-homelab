/-
# C2-NOTE Lemma 3.2: from the certificate to "δ is constant on class r"

* Coordinate subspaces `coordSub S = 𝔽₂^S`: `finrank = |S|`, `𝔽₂^S ⊔ 𝔽₂^T = 𝔽₂^{S∪T}`,
  and an invertible matrix with `MapsInto S T` carries `𝔽₂^S` onto `𝔽₂^T` when `|S| = |T|`.
* `GL(n, 𝔽₂)` acts on subspaces (and pairs) by images; class `r` and the (★) relation are
  invariant, and the action is transitive on class-`r` pairs (`Transitivity`).
* `orbit_const`: if no `δ`-value tells `w·x₀` from `w·(u·x₀)` for generators `u`, then `δ` is
  constant on the orbit of `x₀` (the `u` with this property form a subgroup).
* `lemma32`: hence any `δ` with `δ x = δ y` for (★)-related `x, y` is constant on class `r`.
* `CoordCert`: a certificate bundled with its finite checks, for `lemma32_coord` and
  `Averaging.lemma32_avg`.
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

/-- `(P, P')` has class `r` among `m`-dimensional subspaces.
**Review:** the note's class is `dim(U + V) = m + r` with `U, V ∈ Gr(m, 𝔽₂^{2m})`; here
the ambient dimension is the type's `n`, and C₂ uses `n = 2m`. -/
def ClassR (m r : ℕ) (x : Pair n) : Prop :=
  finrank (ZMod 2) x.1 = m ∧ finrank (ZMod 2) x.2 = m ∧ finrank (ZMod 2) ↥(x.1 ⊔ x.2) = m + r

theorem classR_act {m r : ℕ} (u : GL (Fin n) (ZMod 2)) {x : Pair n} (h : ClassR m r x) :
    ClassR m r (actP u x) := by
  obtain ⟨h1, h2, h3⟩ := h
  exact ⟨by rw [actP, finrank_act, h1], by rw [actP, finrank_act, h2],
    by rw [actP, ← act_sup, finrank_act, h3]⟩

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

theorem actP_one (x : Pair n) : actP 1 x = x := by simp [actP, act_one]

theorem actP_mul (a b : GL (Fin n) (ZMod 2)) (x : Pair n) :
    actP (a * b) x = actP a (actP b x) := by simp [actP, act_mul]

/-- `GL(n, 𝔽₂)` is transitive on class `r`. -/
theorem exists_actP {m r : ℕ} {x y : Pair n} (hx : ClassR m r x) (hy : ClassR m r y) :
    ∃ u, actP u x = y := by
  obtain ⟨a1, a2, a3⟩ := hx
  obtain ⟨b1, b2, b3⟩ := hy
  have i1 := finrank_sup_add_finrank_inf_eq x.1 x.2
  have i2 := finrank_sup_add_finrank_inf_eq y.1 y.2
  obtain ⟨e, he1, he2⟩ := exists_equiv_pair x.1 x.2 y.1 y.2 (by omega) (by omega) (by omega)
  obtain ⟨u, hu⟩ := exists_gl e
  exact ⟨u, Prod.ext (by simp [actP, hu, he1]) (by simp [actP, hu, he2])⟩

/-- If no `δ`-value tells `w·x₀` from `w·(u·x₀)`, for any `w` and generator `u`, then `δ` is
constant on the orbit of `x₀`. -/
theorem orbit_const {α : Type*} (x₀ : Pair n) {gens : Set (GL (Fin n) (ZMod 2))}
    (hgen : Subgroup.closure gens = ⊤) (δ : Pair n → α)
    (h : ∀ u ∈ gens, ∀ w, δ (actP w (actP u x₀)) = δ (actP w x₀)) (u : GL (Fin n) (ZMod 2)) :
    δ (actP u x₀) = δ x₀ := by
  let H : Subgroup (GL (Fin n) (ZMod 2)) :=
    { carrier := {a | ∀ w, δ (actP w (actP a x₀)) = δ (actP w x₀)}
      one_mem' := fun w => by rw [actP_one]
      mul_mem' := fun {a b} ha hb w =>
        calc δ (actP w (actP (a * b) x₀)) = δ (actP (w * a) (actP b x₀)) := by
              rw [actP_mul, actP_mul]
          _ = δ (actP (w * a) x₀) := hb _
          _ = δ (actP w x₀) := by rw [actP_mul]; exact ha w
      inv_mem' := fun {a} ha w =>
        calc δ (actP w (actP a⁻¹ x₀)) = δ (actP (w * a⁻¹) x₀) := by rw [actP_mul]
          _ = δ (actP (w * a⁻¹) (actP a x₀)) := (ha _).symm
          _ = δ (actP w x₀) := by rw [actP_mul, ← actP_mul a⁻¹, inv_mul_cancel, actP_one] }
  have := (hgen ▸ (Subgroup.closure_le H).2 h) (Subgroup.mem_top u) 1
  simpa [actP_one] using this

/-- `orbit_const` on a whole class. -/
theorem class_const {α : Type*} {m r : ℕ} {x₀ : Pair n} (hx₀ : ClassR m r x₀)
    {gens : Set (GL (Fin n) (ZMod 2))} (hgen : Subgroup.closure gens = ⊤) (δ : Pair n → α)
    (h : ∀ u ∈ gens, ∀ w, δ (actP w (actP u x₀)) = δ (actP w x₀)) :
    ∀ x, ClassR m r x → δ x = δ x₀ := fun _ hx => by
  obtain ⟨u, rfl⟩ := exists_actP hx₀ hx
  exact orbit_const x₀ hgen δ h u

/-! ### Lemma 3.2 -/

/-- Lemma 3.2, given a pair `x₀` of class `r` and generators of `GL(n, 𝔽₂)` each of which
fixes `x₀` or makes a (★)-move from it: any `δ` that the (★) identities make equal on
(★)-related pairs is constant on class `r`. -/
theorem lemma32 {α : Type*} {m r : ℕ} (x₀ : Pair n) (hx₀ : ClassR m r x₀)
    (gens : List (Mat n)) (hgen : Subgroup.closure {u : GL (Fin n) (ZMod 2) | u.1 ∈ gens} = ⊤)
    (hstep : ∀ u : GL (Fin n) (ZMod 2), u.1 ∈ gens → actP u x₀ = x₀ ∨ Star m r x₀ (actP u x₀))
    (δ : Pair n → α) (hδ : ∀ x y, Star m r x y → δ x = δ y) :
    ∀ x, ClassR m r x → δ x = δ x₀ :=
  class_const hx₀ hgen δ fun u hu w => (hstep u hu).elim (fun e => by rw [e])
    fun e => (hδ _ _ (star_act w e)).symm

/-! ### Coordinate certificates -/

theorem classR_coord {m r : ℕ} {P Q : Finset (Fin n)} (hP : P.card = m) (hQ : Q.card = m)
    (hu : (P ∪ Q).card = m + r) : ClassR m r (coordSub P, coordSub Q) :=
  ⟨by rw [finrank_coordSub, hP], by rw [finrank_coordSub, hQ],
    by rw [← coordSub_union, finrank_coordSub, hu]⟩

/-- A certificate for class `r` of `Gr(m, 𝔽₂^n)`: base pair `x₀ = (𝔽₂^P, 𝔽₂^P')`; generators
of `GL(n, 𝔽₂)`, the first `N` fixing `P` and `P'` entrywise and the last a move `g` to
`y₀ = (𝔽₂^gP, 𝔽₂^gP')`, with `P = K ∪ R₀ ∪ {s₀}`, `gP = K ∪ R₀ ∪ {s₁}`, etc. The cards fix
the classes of the quadrilateral `P, P', gP', gP`. All fields but `hgen` are finite checks. -/
structure CoordCert (n m r : ℕ) where
  (P P' gP gP' Kc R0 R1 : Finset (Fin n))
  (s₀ s₁ : Fin n)
  gens : List (Mat n)
  N : ℕ
  g : Mat n
  hlen : gens.length = N + 1
  hlast : gens.getD N 0 = g
  hstab : ∀ k < N, MapsInto P P (gens.getD k 0) ∧ MapsInto P' P' (gens.getD k 0)
  hmP : MapsInto P gP g
  hmP' : MapsInto P' gP' g
  hgen : Subgroup.closure {u : GL (Fin n) (ZMod 2) | u.1 ∈ gens} = ⊤
  hP : P = Kc ∪ R0 ∪ {s₀}
  hP' : P' = Kc ∪ R1 ∪ {s₀}
  hgP : gP = Kc ∪ R0 ∪ {s₁}
  hgP' : gP' = Kc ∪ R1 ∪ {s₁}
  hK : Kc.card + r + 1 = m
  h0 : R0.card = r
  h1 : R1.card = r
  hsum : (Kc ∪ R0 ∪ R1 ∪ {s₀} ∪ {s₁}).card = m + r + 1
  hc : P.card = m
  hc' : P'.card = m
  hgc : gP.card = m
  hgc' : gP'.card = m
  hPP' : (P ∪ P').card = m + r
  hgg : (gP' ∪ gP).card = m + r
  hP'g : (P' ∪ gP').card = m + 1
  hgP0 : (gP ∪ P).card = m + 1
  hPg : (P ∪ gP').card = m + r + 1
  hP'g' : (P' ∪ gP).card = m + r + 1

namespace CoordCert

variable {m r : ℕ} (c : CoordCert n m r)

def x₀ : Pair n := (coordSub c.P, coordSub c.P')

def y₀ : Pair n := (coordSub c.gP, coordSub c.gP')

theorem classR : ClassR m r c.x₀ := classR_coord c.hc c.hc' c.hPP'

/-- Every generator fixes `x₀` or moves it to `y₀`. -/
theorem step (u : GL (Fin n) (ZMod 2)) (hu : u.1 ∈ c.gens) :
    actP u c.x₀ = c.x₀ ∨ actP u c.x₀ = c.y₀ := by
  obtain ⟨k, hk, hku⟩ := List.mem_iff_getElem.1 hu
  have hget : c.gens.getD k 0 = u.1 := by rw [List.getD_eq_getElem _ _ hk, hku]
  rcases Nat.lt_or_ge k c.N with hkN | hkN
  · left
    obtain ⟨a, b⟩ := c.hstab k hkN
    rw [hget] at a b
    exact Prod.ext (smul_coordSub a rfl) (smul_coordSub b rfl)
  · right
    have hkN' : k = c.N := by have := c.hlen; omega
    subst hkN'
    rw [c.hlast] at hget
    have hmP := c.hmP; have hmP' := c.hmP'
    rw [hget] at hmP hmP'
    exact Prod.ext (smul_coordSub hmP (c.hc.trans c.hgc.symm))
      (smul_coordSub hmP' (c.hc'.trans c.hgc'.symm))

/-- `(x₀, y₀)` is a (★) pair. -/
theorem star : Star m r c.x₀ c.y₀ := by
  refine ⟨coordSub c.Kc, coordSub c.R0, coordSub c.R1, coordSub {c.s₀}, coordSub {c.s₁},
    by rw [finrank_coordSub, c.hK], by rw [finrank_coordSub, c.h0],
    by rw [finrank_coordSub, c.h1], by rw [finrank_coordSub, Finset.card_singleton],
    by rw [finrank_coordSub, Finset.card_singleton],
    by rw [← coordSub_union, ← coordSub_union, ← coordSub_union, ← coordSub_union,
      finrank_coordSub, c.hsum], ?_, ?_⟩ <;>
  simp only [x₀, y₀, ← coordSub_union, ← c.hP, ← c.hP', ← c.hgP, ← c.hgP']

end CoordCert

/-- `lemma32` from a coordinate certificate. -/
theorem lemma32_coord {α : Type*} {m r : ℕ} (c : CoordCert n m r) (δ : Pair n → α)
    (hδ : ∀ x y, Star m r x y → δ x = δ y) : ∀ x, ClassR m r x → δ x = δ c.x₀ :=
  lemma32 _ c.classR c.gens c.hgen
    (fun u hu => (c.step u hu).imp_right fun e => by rw [e]; exact c.star) δ hδ
