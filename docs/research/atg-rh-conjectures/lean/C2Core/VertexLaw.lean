/-
# C2-NOTE Lemma 4.1: the vertex laws

`E = 𝔽₂ᵏ`, `N = 2ᵏ`, `Ω = Eᵐ`, `φ` uniform among linear maps `𝔽₂ⁿ → E`. Each `U` with
`dim U = m` carries a fixed basis (`bas`), and `ω_U(φ) = (φ u₁, …, φ u_m) ∈ Ω`.

* **Image** (`pair_range`): `(a, b)` is `(ω_U φ, ω_V φ)` for some `φ` iff the linear maps
  `U → E`, `V → E` with coordinates `a`, `b` agree on `U ∩ V` (`r_U a = r_V b`). One way:
  both restrict `φ`. The other: glue (`LinearPMap.sup`) and extend (`LinearMap.exists_extend`).
* **Equal fibres** (`sum_pair`): `φ ↦ (ω_U φ, ω_V φ)` is additive, so all its non-empty
  fibres have one size `c`: `∑_φ F(ω_U φ, ω_V φ) = c ∑_{a,b} [r_U a = r_V b] F(a, b)`.
* **Fibrations** (`exists_fibration`): `r_U : Ω → Hom(U ∩ V, E)` is additive and onto,
  so for `dim U ∩ V = m − 1` its fibres have size `N`, giving `Ω ≃ Eᵐ⁻¹ × Fin N`.
-/
import C2Core.Lemma41
import C2Core.Averaging

namespace C2Core

open Finset Module

variable {n k m : ℕ}

/-- Linear maps `𝔽₂ⁿ → 𝔽₂ᵏ`. -/
abbrev Lin (n k : ℕ) := Vec n →ₗ[ZMod 2] (Fin k → ZMod 2)

noncomputable instance : Fintype (Lin n k) :=
  Fintype.ofEquiv _ (LinearMap.toMatrix' (R := ZMod 2)).symm.toEquiv

/-- The fixed basis of an `m`-dimensional subspace (junk otherwise). -/
noncomputable def bas (m : ℕ) (U : Sub n) : Fin m → Vec n :=
  if h : finrank (ZMod 2) U = m then fun i => (finBasisOfFinrankEq (ZMod 2) U h i : Vec n)
  else 0

/-- `ω_U(φ) = (φ u₁, …, φ u_m)`. -/
noncomputable def omega (m : ℕ) (U : Sub n) (φ : Lin n k) : Fin m → Fin k → ZMod 2 := fun i => φ (bas m U i)

/-- Coordinates: `a ↦` the linear map `U → E` with `uᵢ ↦ aᵢ`. -/
noncomputable def coordL {U : Sub n} (h : finrank (ZMod 2) U = m) :
    (Fin m → Fin k → ZMod 2) ≃ₗ[ZMod 2] (U →ₗ[ZMod 2] (Fin k → ZMod 2)) :=
  (finBasisOfFinrankEq (ZMod 2) U h).constr (ZMod 2)

theorem coordL_omega {U : Sub n} (h : finrank (ZMod 2) U = m) (φ : Lin n k) :
    coordL h (omega m U φ) = φ.comp U.subtype := by
  refine (finBasisOfFinrankEq (ZMod 2) U h).ext fun i => ?_
  simp [coordL, omega, bas, h]

/-- `r_U a`: the restriction to `U ⊓ V` of the map with coordinates `a`. -/
noncomputable def restr {U : Sub n} (V : Sub n) (h : finrank (ZMod 2) U = m)
    (a : Fin m → Fin k → ZMod 2) : ↥(U ⊓ V) →ₗ[ZMod 2] (Fin k → ZMod 2) :=
  (coordL h a).comp (Submodule.inclusion inf_le_left)

/-- `r_V b`, on the same `U ⊓ V`. -/
noncomputable def restr' (U : Sub n) {V : Sub n} (h : finrank (ZMod 2) V = m)
    (b : Fin m → Fin k → ZMod 2) : ↥(U ⊓ V) →ₗ[ZMod 2] (Fin k → ZMod 2) :=
  (coordL h b).comp (Submodule.inclusion inf_le_right)

theorem restr_omega {U V : Sub n} (h : finrank (ZMod 2) U = m) (φ : Lin n k) :
    restr V h (omega m U φ) = φ.comp (U ⊓ V).subtype := by
  ext x; simp [restr, coordL_omega]

theorem restr'_omega {U V : Sub n} (h : finrank (ZMod 2) V = m) (φ : Lin n k) :
    restr' U h (omega m V φ) = φ.comp (U ⊓ V).subtype := by
  ext x; simp [restr', coordL_omega]

/-- **Image of the pair map.** -/
theorem pair_range {U V : Sub n} (hU : finrank (ZMod 2) U = m) (hV : finrank (ZMod 2) V = m)
    (a b : Fin m → Fin k → ZMod 2) :
    (∃ φ : Lin n k, omega m U φ = a ∧ omega m V φ = b) ↔ restr V hU a = restr' U hV b := by
  constructor
  · rintro ⟨φ, rfl, rfl⟩; rw [restr_omega, restr'_omega]
  intro hab
  set α := coordL hU a
  set β := coordL hV b
  have hagree : ∀ (x : (⟨U, α⟩ : Vec n →ₗ.[ZMod 2] (Fin k → ZMod 2)).domain)
      (y : (⟨V, β⟩ : Vec n →ₗ.[ZMod 2] (Fin k → ZMod 2)).domain), (x : Vec n) = y →
      α x = β y := by
    intro x y hxy
    have hx : (x : Vec n) ∈ U ⊓ V := ⟨x.2, hxy ▸ y.2⟩
    have := LinearMap.congr_fun hab ⟨x, hx⟩
    simp only [restr, restr', LinearMap.comp_apply] at this
    convert this using 2
    exact Subtype.ext hxy.symm
  obtain ⟨φ, hφ⟩ := LinearMap.exists_extend ((LinearPMap.sup _ _ hagree).toFun)
  have hU' : φ.comp U.subtype = α := LinearMap.ext fun u => by
    have h1 := LinearMap.congr_fun hφ ⟨u, le_sup_left (b := V) u.2⟩
    have h2 := LinearPMap.sup_apply hagree u (0 : V) ⟨u, le_sup_left (b := V) u.2⟩ (by simp)
    simp only [LinearMap.comp_apply, Submodule.subtype_apply] at h1 ⊢
    rw [h1]; exact h2.trans (by simp)
  have hV' : φ.comp V.subtype = β := LinearMap.ext fun v => by
    have h1 := LinearMap.congr_fun hφ ⟨v, le_sup_right (a := U) v.2⟩
    have h2 := LinearPMap.sup_apply hagree (0 : U) v ⟨v, le_sup_right (a := U) v.2⟩ (by simp)
    simp only [LinearMap.comp_apply, Submodule.subtype_apply] at h1 ⊢
    rw [h1]; exact h2.trans (by simp)
  refine ⟨φ, (coordL hU).injective ?_, (coordL hV).injective ?_⟩
  · rw [coordL_omega, hU']
  · rw [coordL_omega, hV']

open Classical in
/-- **Equal fibres**: averaging over `φ` is a fixed multiple of the restricted sum. -/
theorem sum_pair {U V : Sub n} (hU : finrank (ZMod 2) U = m) (hV : finrank (ZMod 2) V = m) :
    ∃ c : ℕ, 0 < c ∧ ∀ F : (Fin m → Fin k → ZMod 2) → (Fin m → Fin k → ZMod 2) → ℝ,
      ∑ φ : Lin n k, F (omega m U φ) (omega m V φ) =
        c * ∑ a, ∑ b, if restr V hU a = restr' U hV b then F a b else 0 := by
  let T : Lin n k →+ (Fin m → Fin k → ZMod 2) × (Fin m → Fin k → ZMod 2) :=
    { toFun := fun φ => (omega m U φ, omega m V φ)
      map_zero' := by ext <;> simp [omega]
      map_add' := fun φ ψ => by ext <;> simp [omega] }
  refine ⟨#{φ | T φ = 0}, card_pos.2 ⟨0, by simp⟩, fun F => ?_⟩
  have hfib : ∀ y, (#{φ | T φ = y} : ℝ) =
      if y ∈ Set.range T then (#{φ | T φ = 0} : ℝ) else 0 := by
    intro y; split_ifs with hy
    · exact_mod_cast AddMonoidHom.card_fiber_eq_of_mem_range T hy ⟨0, map_zero T⟩
    · rw [Nat.cast_eq_zero, card_eq_zero, filter_eq_empty_iff]
      intro φ _ h; exact hy ⟨φ, h⟩
  have hrange : ∀ a b, (a, b) ∈ Set.range T ↔ restr V hU a = restr' U hV b := fun a b => by
    rw [← pair_range hU hV a b]; simp [T, Prod.ext_iff]
  calc ∑ φ, F (omega m U φ) (omega m V φ) = ∑ φ, (fun y => F y.1 y.2) (T φ) := rfl
    _ = ∑ y, (#{φ | T φ = y} : ℝ) * F y.1 y.2 := by
        rw [← Finset.sum_fiberwise' univ T (fun y => F y.1 y.2)]
        exact sum_congr rfl fun y _ => by rw [sum_const, nsmul_eq_mul]
    _ = _ := by
        rw [Fintype.sum_prod_type, mul_sum]
        refine sum_congr rfl fun a _ => ?_
        rw [mul_sum]
        refine sum_congr rfl fun b _ => ?_
        rw [hfib (a, b)]
        by_cases h : restr V hU a = restr' U hV b
        · rw [if_pos ((hrange a b).2 h), if_pos h]
        · rw [if_neg (mt (hrange a b).1 h), if_neg h]; simp


/-- A map with all fibres of size `N` is a fibration `Ω ≃ R × Fin N`. -/
theorem exists_fibration_of_card {Ω R : Type*} [Fintype Ω] [DecidableEq R] {N : ℕ}
    (r : Ω → R) (hr : ∀ ρ, Fintype.card {a // r a = ρ} = N) :
    ∃ e : Ω ≃ R × Fin N, ∀ a, (e a).1 = r a :=
  ⟨(Equiv.sigmaFiberEquiv r).symm.trans
      ((Equiv.sigmaCongrRight fun ρ => Fintype.equivFinOfCardEq (hr ρ)).trans
        (Equiv.sigmaEquivProd R (Fin N))),
    fun a => by simp⟩

/-- `ρ_I(a)`: coordinates (in the fixed basis of `I`) of the restriction to `I ≤ U` of the map
with coordinates `a`. -/
noncomputable def rho {I U : Sub n} (hle : I ≤ U) (hU : finrank (ZMod 2) U = m)
    (hI : finrank (ZMod 2) I = m - 1) (a : Fin m → Fin k → ZMod 2) : Fin (m - 1) → Fin k → ZMod 2 :=
  (coordL hI).symm ((coordL hU a).comp (Submodule.inclusion hle))

theorem rho_omega {I U : Sub n} (hle : I ≤ U) (hU : finrank (ZMod 2) U = m)
    (hI : finrank (ZMod 2) I = m - 1) (φ : Lin n k) :
    rho hle hU hI (omega m U φ) = (coordL hI).symm (φ.comp I.subtype) := by
  rw [rho, coordL_omega]; congr 1

/-- **Fibres of `ρ_I`** have size `2ᵏ` when `dim I = m − 1`. -/
theorem rho_fibre {I U : Sub n} (hle : I ≤ U) (hU : finrank (ZMod 2) U = m)
    (hI : finrank (ZMod 2) I = m - 1) (hm : 1 ≤ m) (ρ : Fin (m - 1) → Fin k → ZMod 2) :
    Fintype.card {a // rho hle hU hI a = ρ} = 2 ^ k := by
  classical
  let T : (Fin m → Fin k → ZMod 2) →+ (Fin (m - 1) → Fin k → ZMod 2) :=
    { toFun := rho hle hU hI
      map_zero' := by simp [rho]
      map_add' := fun a b => by simp [rho, LinearMap.add_comp] }
  have hsurj : ∀ ρ, ρ ∈ Set.range T := fun ρ => by
    obtain ⟨φ, hφ⟩ := LinearMap.exists_extend (coordL hI ρ)
    exact ⟨omega m U φ, by
      show rho hle hU hI (omega m U φ) = ρ
      rw [rho_omega, hφ, LinearEquiv.symm_apply_apply]⟩
  set c := #{a | T a = 0}
  have hc : ∀ ρ, #{a | T a = ρ} = c := fun ρ =>
    AddMonoidHom.card_fiber_eq_of_mem_range T (hsurj ρ) (hsurj 0)
  have htot : (2 ^ k) ^ m = (2 ^ k) ^ (m - 1) * c := by
    have h1 := Finset.card_eq_sum_card_fiberwise (s := univ) (t := univ) (f := T)
      (fun _ _ => mem_univ _)
    simp only [card_univ, Fintype.card_fun, Fintype.card_fin, ZMod.card] at h1
    rw [h1, sum_congr rfl fun ρ _ => hc ρ, sum_const, card_univ, smul_eq_mul]
    simp [ZMod.card]
  have hc' : c = 2 ^ k := by
    obtain ⟨m', rfl⟩ : ∃ m', m = m' + 1 := ⟨m - 1, by omega⟩
    simp only [add_tsub_cancel_right, pow_succ] at htot
    exact (Nat.eq_of_mul_eq_mul_left (by positivity) htot).symm
  rw [Fintype.card_subtype, ← hc', ← hc ρ]; rfl

/-- **Fibrations**: `Ω ≃ E^{m−1} × Fin 2ᵏ` with first coordinate `ρ_I`. -/
theorem exists_fibration {I U : Sub n} (hle : I ≤ U) (hU : finrank (ZMod 2) U = m)
    (hI : finrank (ZMod 2) I = m - 1) (hm : 1 ≤ m) :
    ∃ e : (Fin m → Fin k → ZMod 2) ≃ (Fin (m - 1) → Fin k → ZMod 2) × Fin (2 ^ k),
      ∀ a, (e a).1 = rho hle hU hI a :=
  exists_fibration_of_card _ (rho_fibre hle hU hI hm)


section Assembly

variable {X : Type*} [MetricSpace X]

/-- The complementary case: `(ω_U, ω_V)` is uniform on `Ω²`. -/
theorem comp_sum {U V : Sub n} (hU : finrank (ZMod 2) U = m) (hV : finrank (ZMod 2) V = m)
    (hbot : U ⊓ V = ⊥) (y : (Fin m → Fin k → ZMod 2) → X) :
    ∑ φ : Lin n k, dist (y (omega m U φ)) (y (omega m V φ)) ^ 2 =
      Fintype.card (Lin n k) * varE y := by
  obtain ⟨c, hc, hF⟩ := sum_pair (k := k) hU hV
  have hcond : ∀ a b : Fin m → Fin k → ZMod 2, restr V hU a = restr' U hV b := fun a b => LinearMap.ext fun z => by
    have hz : z = 0 := Subtype.ext ((Submodule.eq_bot_iff _).1 hbot z z.2)
    simp [hz]
  have h1 := hF fun _ _ => 1
  rw [sum_congr rfl fun a _ => sum_congr rfl fun b _ => if_pos (hcond a b)] at h1
  simp only [sum_const, card_univ, nsmul_eq_mul, mul_one] at h1
  rw [hF fun a b => dist (y a) (y b) ^ 2, varE, h1,
    sum_congr rfl fun a _ => sum_congr rfl fun b _ => if_pos (hcond a b)]
  have : (0 : ℝ) < Fintype.card (Fin m → Fin k → ZMod 2) := by positivity
  field_simp

/-- The adjacent case: `(ω_U, ω_V)` has density `[(e a).1 = (e' b).1] / N`. -/
theorem adj_sum {U V : Sub n} (hU : finrank (ZMod 2) U = m) (hV : finrank (ZMod 2) V = m)
    {R : Type*} [Fintype R] [DecidableEq R]
    (e e' : (Fin m → Fin k → ZMod 2) ≃ R × Fin (2 ^ k))
    (he : ∀ a b, (e a).1 = (e' b).1 ↔ restr V hU a = restr' U hV b)
    (y : (Fin m → Fin k → ZMod 2) → X) :
    ∑ φ : Lin n k, dist (y (omega m U φ)) (y (omega m V φ)) ^ 2 =
      Fintype.card (Lin n k) / (Fintype.card (Fin m → Fin k → ZMod 2) * 2 ^ k) *
        ∑ a, ∑ b, couple e e' a b * dist (y a) (y b) ^ 2 := by
  classical
  obtain ⟨c, hc, hF⟩ := sum_pair (k := k) hU hV
  have hite : ∀ F : (Fin m → Fin k → ZMod 2) → (Fin m → Fin k → ZMod 2) → ℝ,
      (∑ a, ∑ b, if restr V hU a = restr' U hV b then F a b else 0) =
        ∑ a, ∑ b, couple e e' a b * F a b := fun F =>
    sum_congr rfl fun a _ => sum_congr rfl fun b _ => by
      simp only [couple, ← he a b]; split_ifs <;> simp
  have hcount : ∑ a, ∑ b, couple e e' a b * (1 : ℝ) =
      Fintype.card (Fin m → Fin k → ZMod 2) * 2 ^ k := by
    simp only [mul_one]
    rw [sum_congr rfl fun a _ => ?_, sum_const, card_univ, nsmul_eq_mul]
    · simp only [couple, eq_comm (a := (e a).1)]
      exact_mod_cast fibre_card e' (e a).1
  have h1 := hF fun _ _ => 1
  rw [hite, hcount] at h1
  simp only [sum_const, card_univ, nsmul_eq_mul, mul_one] at h1
  rw [hF fun a b => dist (y a) (y b) ^ 2, hite, h1]
  have : (0 : ℝ) < Fintype.card (Fin m → Fin k → ZMod 2) := by positivity
  field_simp

end Assembly


section Gap

universe u

theorem card_omega : Fintype.card (Fin m → Fin k → ZMod 2) = (2 ^ k) ^ m := by
  simp [ZMod.card]

theorem finrank_inf_of_class {r : ℕ} {x : Pair n} (h : ClassR m r x) :
    finrank (ZMod 2) ↥(x.1 ⊓ x.2) = m - r := by
  obtain ⟨h1, h2, h3⟩ := h
  have := Submodule.finrank_sup_add_finrank_inf_eq x.1 x.2
  omega

/-- **The gap law from Lemma 3.4.** If `B_m(f) ≤ κ B₁(f)` for all `f : 𝒢 → X`, `X ∈ 𝒳`
(Lemma 3.4, with `xm`, `x1` pairs of class `m` and `1`), then `GapLaw` holds at every
`N = 2ᵏ`, with `A = GL(n, 𝔽₂)`. -/
theorem gapLaw_of_gap (𝒳 : SpaceClass.{u}) {κ : ℝ} {xm x1 : Pair n}
    (hxm : ClassR m m xm) (hx1 : ClassR m 1 x1) (hm : 1 ≤ m)
    (hgap : ∀ (X : Type u) [MetricSpace X], 𝒳 X → ∀ f : Sub n → X, B f xm ≤ κ * B f x1)
    (k : ℕ) : GapLaw 𝒳 m κ (Fintype.card (GL (Fin n) (ZMod 2))) (2 ^ k) := by
  classical
  have hcls : ∀ g : GL (Fin n) (ZMod 2), ClassR m 1 (actP g x1) := fun g => classR_act g hx1
  have hfib : ∀ g : GL (Fin n) (ZMod 2),
      ∃ e e' : (Fin m → Fin k → ZMod 2) ≃ (Fin (m - 1) → Fin k → ZMod 2) × Fin (2 ^ k),
        ∀ a b, (e a).1 = (e' b).1 ↔
          restr (actP g x1).2 (hcls g).1 a = restr' (actP g x1).1 (hcls g).2.1 b := by
    intro g
    have hI := finrank_inf_of_class (hcls g)
    obtain ⟨e, he⟩ := exists_fibration (k := k) inf_le_left (hcls g).1 hI hm
    obtain ⟨e', he'⟩ := exists_fibration (k := k) inf_le_right (hcls g).2.1 hI hm
    refine ⟨e, e', fun a b => ?_⟩
    rw [he, he']
    exact (coordL hI).symm.injective.eq_iff
  choose e e' he using hfib
  set σ : (Fin m → Fin k → ZMod 2) ≃ Fin ((2 ^ k) ^ m) := Fintype.equivFinOfCardEq card_omega
  refine ⟨GL (Fin n) (ZMod 2), inferInstance, Fin (m - 1) → Fin k → ZMod 2, inferInstance,
    inferInstance, fun g => σ.symm.trans (e g), fun g => σ.symm.trans (e' g),
    Fintype.card_pos, le_rfl, ?_⟩
  intro X _ hX x
  set y : (Fin m → Fin k → ZMod 2) → X := x ∘ σ
  have hσ : Fintype.card (Fin m → Fin k → ZMod 2) = Fintype.card (Fin ((2 ^ k) ^ m)) :=
    Fintype.card_congr σ
  have hV : varE x = varE y := by
    simp only [varE, y, Function.comp, ← hσ]
    rw [sum_sum_equiv σ fun i j => dist (x i) (x j) ^ 2]
  have hE : energy (coupleAvg (fun g => σ.symm.trans (e g)) (fun g => σ.symm.trans (e' g))) x =
      energy (coupleAvg e e') y := by
    simp only [energy, y, Function.comp, ← hσ]
    congr 1
    rw [← sum_sum_equiv σ]
    simp [coupleAvg, couple]
  rw [hV, hE]
  have hsum := sum_le_sum fun (φ : Lin n k) (_ : φ ∈ univ) =>
    hgap X hX (fun U => y (omega m U φ))
  set L := (Fintype.card (Lin n k) : ℝ)
  set G := (Fintype.card (GL (Fin n) (ZMod 2)) : ℝ)
  have hG : 0 < G := Nat.cast_pos.2 Fintype.card_pos
  have hL : ∑ φ : Lin n k, B (fun U => y (omega m U φ)) xm = L * varE y := by
    have hcomp : ∀ g : GL (Fin n) (ZMod 2), ∑ φ : Lin n k,
        dist (y (omega m (actP g xm).1 φ)) (y (omega m (actP g xm).2 φ)) ^ 2 = L * varE y :=
      fun g => by
        have hc := classR_act g hxm
        have hbot : (actP g xm).1 ⊓ (actP g xm).2 = ⊥ :=
          Submodule.finrank_eq_zero.1 (by rw [finrank_inf_of_class hc, Nat.sub_self])
        exact comp_sum hc.1 hc.2.1 hbot y
    simp only [B, sqd, ← sum_div]
    rw [sum_comm, sum_congr rfl fun g _ => hcomp g, sum_const, card_univ, nsmul_eq_mul]
    field_simp
  have hR : ∑ φ : Lin n k, B (fun U => y (omega m U φ)) x1 = L * energy (coupleAvg e e') y := by
    simp only [B, sqd, ← sum_div]
    rw [sum_comm, sum_congr rfl fun g _ => adj_sum (hcls g).1 (hcls g).2.1 (e g) (e' g) (he g) y]
    simp only [energy, coupleAvg, div_mul_eq_mul_div, sum_mul, ← sum_div, ← mul_sum]
    have hsw : ∑ a, ∑ b, ∑ g, couple (e g) (e' g) a b * dist (y a) (y b) ^ 2 =
        ∑ g, ∑ a, ∑ b, couple (e g) (e' g) a b * dist (y a) (y b) ^ 2 := by
      rw [sum_congr rfl fun a _ => sum_comm]; exact sum_comm
    rw [hsw]
    have : (0 : ℝ) < Fintype.card (Fin m → Fin k → ZMod 2) := by positivity
    push_cast
    field_simp
    simp only [L]; ring
  rw [← mul_sum, hL, hR] at hsum
  have hLp : 0 < L := Nat.cast_pos.2 Fintype.card_pos
  nlinarith

/-- **Lemma 4.1 from Lemma 3.4's gap.** If `B_m ≤ κ B₁` on `𝒳`, then for `D = 2^d` and
every `j` there is a symmetric stochastic matrix on `D^{m^j}` points with row support
`≤ (3|GL(n, 𝔽₂)|)ʲ D` and bound `gam κ ε j ≤ C' αʲ` on `𝒳` (`gam_le`). -/
theorem lemma41_of_gap (𝒳 : SpaceClass.{u}) {d : ℕ} (hm : 1 ≤ m) (hd : 1 ≤ d) {κ ε : ℝ}
    (hκ : 0 ≤ κ) (hε : 0 < ε) {xm x1 : Pair n} (hxm : ClassR m m xm) (hx1 : ClassR m 1 x1)
    (hgap : ∀ (X : Type u) [MetricSpace X], 𝒳 X → ∀ f : Sub n → X, B f xm ≤ κ * B f x1) :
    ∀ j, ∃ M : Matrix (Fin ((2 ^ d) ^ m ^ j)) (Fin ((2 ^ d) ^ m ^ j)) ℝ,
      IsSymmStoch M ∧ RowSupp M ((3 * Fintype.card (GL (Fin n) (ZMod 2))) ^ j * 2 ^ d) ∧
        BoundOn M 𝒳 (gam κ ε j) :=
  lemma41 𝒳 hm hd hκ hε fun k _ => gapLaw_of_gap 𝒳 hxm hx1 hm hgap k


end Gap


end C2Core
