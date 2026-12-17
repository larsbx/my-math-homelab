/-
# Linear automorphisms move a pair of subspaces to any pair with the same dimensions

`exists_equiv_pair`: in a finite-dimensional vector space, if `(P, P')` and `(Q, Q')` have
`dim P = dim Q`, `dim P' = dim Q'` and `dim (P ⊓ P') = dim (Q ⊓ Q')`, some linear
automorphism maps `P` to `Q` and `P'` to `Q'`. For `GL(2m, 𝔽₂)` this is the transitivity
on class-`r` pairs used in C2-NOTE Lemma 3.2.
-/
import Mathlib

open Submodule Module

namespace C2Core

variable {K : Type*} [Field K]

section glue

variable {M N : Type*} [AddCommGroup M] [Module K M] [AddCommGroup N] [Module K N]
  {A B : Submodule K M} {A' B' : Submodule K N}

/-- Glue equivalences `A ≃ A'` and `B ≃ B'` along `M = A ⊕ B`, `N = A' ⊕ B'`. -/
noncomputable def glue (h : IsCompl A B) (h' : IsCompl A' B') (eA : A ≃ₗ[K] A')
    (eB : B ≃ₗ[K] B') : M ≃ₗ[K] N :=
  (prodEquivOfIsCompl A B h).symm.trans ((LinearEquiv.prodCongr eA eB).trans (prodEquivOfIsCompl A' B' h'))

theorem glue_left (h : IsCompl A B) (h' : IsCompl A' B') (eA : A ≃ₗ[K] A')
    (eB : B ≃ₗ[K] B') (x : A) : glue h h' eA eB (x : M) = (eA x : N) := by
  simp [glue, LinearEquiv.prodCongr_apply]

theorem glue_right (h : IsCompl A B) (h' : IsCompl A' B') (eA : A ≃ₗ[K] A')
    (eB : B ≃ₗ[K] B') (x : B) : glue h h' eA eB (x : M) = (eB x : N) := by
  simp [glue, LinearEquiv.prodCongr_apply]

theorem map_glue_left (h : IsCompl A B) (h' : IsCompl A' B') (eA : A ≃ₗ[K] A')
    (eB : B ≃ₗ[K] B') (S : Submodule K A) :
    (S.map A.subtype).map (glue h h' eA eB) = (S.map eA).map A'.subtype := by
  ext y
  simp only [mem_map, subtype_apply]
  constructor
  · rintro ⟨_, ⟨x, hx, rfl⟩, rfl⟩; exact ⟨eA x, ⟨x, hx, rfl⟩, (glue_left h h' eA eB x).symm⟩
  · rintro ⟨_, ⟨x, hx, rfl⟩, rfl⟩; exact ⟨x, ⟨x, hx, rfl⟩, glue_left h h' eA eB x⟩

theorem map_glue_right (h : IsCompl A B) (h' : IsCompl A' B') (eA : A ≃ₗ[K] A')
    (eB : B ≃ₗ[K] B') (S : Submodule K B) :
    (S.map B.subtype).map (glue h h' eA eB) = (S.map eB).map B'.subtype := by
  ext y
  simp only [mem_map, subtype_apply]
  constructor
  · rintro ⟨_, ⟨x, hx, rfl⟩, rfl⟩; exact ⟨eB x, ⟨x, hx, rfl⟩, (glue_right h h' eA eB x).symm⟩
  · rintro ⟨_, ⟨x, hx, rfl⟩, rfl⟩; exact ⟨x, ⟨x, hx, rfl⟩, glue_right h h' eA eB x⟩

/-- One subspace: equal ambient and subspace dimensions give an equivalence carrying one to
the other. -/
theorem exists_equiv_map [FiniteDimensional K M] [FiniteDimensional K N] (A : Submodule K M)
    (A' : Submodule K N) (hMN : finrank K M = finrank K N)
    (hA : finrank K A = finrank K A') : ∃ e : M ≃ₗ[K] N, A.map e = A' := by
  obtain ⟨B, hB⟩ := A.exists_isCompl
  obtain ⟨B', hB'⟩ := A'.exists_isCompl
  have hBB : finrank K B = finrank K B' := by
    have := finrank_add_eq_of_isCompl hB; have := finrank_add_eq_of_isCompl hB'; omega
  refine ⟨glue hB hB' (LinearEquiv.ofFinrankEq _ _ hA) (LinearEquiv.ofFinrankEq _ _ hBB), ?_⟩
  have := map_glue_left hB hB' (LinearEquiv.ofFinrankEq _ _ hA) (LinearEquiv.ofFinrankEq _ _ hBB) ⊤
  rwa [map_subtype_top, Submodule.map_top, LinearMap.range_eq_top.2 (LinearEquiv.surjective _), map_subtype_top] at this

end glue

variable {V : Type*} [AddCommGroup V] [Module K V] [FiniteDimensional K V]

omit [FiniteDimensional K V] in
theorem finrank_comap_subtype {p q : Submodule K V} (h : p ≤ q) :
    finrank K (p.comap q.subtype) = finrank K p :=
  (comapSubtypeEquivOfLe h).finrank_eq

/-- Split `P' = (P ⊓ P') ⊕ R` with `R` inside a complement `W` of `P`. -/
theorem split (P P' : Submodule K V) :
    ∃ R W : Submodule K V, R ≤ W ∧ IsCompl P W ∧ (P ⊓ P') ⊔ R = P' ∧
      finrank K R + finrank K ↥(P ⊓ P') = finrank K P' := by
  obtain ⟨R₂, hR₂⟩ := ((P ⊓ P').comap P'.subtype).exists_isCompl
  set R := R₂.map P'.subtype
  have hRle : R ≤ P' := by simp [R, map_subtype_le]
  have hsup : (P ⊓ P') ⊔ R = P' := by
    have := congrArg (map P'.subtype) hR₂.sup_eq_top
    rwa [Submodule.map_sup, map_comap_subtype, map_subtype_top,
      inf_eq_right.2 (inf_le_right : P ⊓ P' ≤ P')] at this
  have hRdim : finrank K R + finrank K ↥(P ⊓ P') = finrank K P' := by
    have h1 := finrank_add_eq_of_isCompl hR₂
    rw [finrank_comap_subtype inf_le_right] at h1
    have h2 : finrank K R = finrank K R₂ :=
      (R₂.equivMapOfInjective _ P'.injective_subtype).finrank_eq.symm
    try simp only [finrank_top] at h1
    omega
  obtain ⟨C, hC⟩ := (P ⊔ P').exists_isCompl
  refine ⟨R, R ⊔ C, le_sup_left, ?_, hsup, hRdim⟩
  have hcod : P ⊔ (R ⊔ C) = ⊤ := by
    refine eq_top_iff.2 (hC.sup_eq_top ▸ sup_le (sup_le le_sup_left ?_) (le_sup_right.trans le_sup_right))
    rw [← hsup]
    exact sup_le (inf_le_left.trans le_sup_left) (le_sup_left.trans le_sup_right)
  have hW : finrank K ↥(R ⊔ C) ≤ finrank K R + finrank K C := finrank_add_le_finrank_add_finrank _ _
  have hC' := finrank_add_eq_of_isCompl hC
  have hPP := finrank_sup_add_finrank_inf_eq P P'
  have hPW := finrank_sup_add_finrank_inf_eq P (R ⊔ C)
  rw [hcod, finrank_top] at hPW
  have h0 : finrank K ↥(P ⊓ (R ⊔ C)) = 0 := by omega
  exact ⟨disjoint_iff.2 (Submodule.finrank_eq_zero.1 h0), codisjoint_iff.2 hcod⟩

theorem exists_equiv_pair (P P' Q Q' : Submodule K V) (h1 : finrank K P = finrank K Q)
    (h2 : finrank K P' = finrank K Q') (h3 : finrank K ↥(P ⊓ P') = finrank K ↥(Q ⊓ Q')) :
    ∃ e : V ≃ₗ[K] V, P.map e = Q ∧ P'.map e = Q' := by
  obtain ⟨R, W, hRW, hPW, hP', hR⟩ := split P P'
  obtain ⟨S, W', hSW, hQW, hQ', hS⟩ := split Q Q'
  obtain ⟨eP, heP⟩ := exists_equiv_map ((P ⊓ P').comap P.subtype) ((Q ⊓ Q').comap Q.subtype) h1
    (by rw [finrank_comap_subtype inf_le_left, finrank_comap_subtype inf_le_left, h3])
  obtain ⟨eW, heW⟩ := exists_equiv_map (R.comap W.subtype) (S.comap W'.subtype)
    (by have := finrank_add_eq_of_isCompl hPW; have := finrank_add_eq_of_isCompl hQW; omega)
    (by rw [finrank_comap_subtype hRW, finrank_comap_subtype hSW]; omega)
  refine ⟨glue hPW hQW eP eW, ?_, ?_⟩
  · have := map_glue_left hPW hQW eP eW ⊤
    rwa [map_subtype_top, Submodule.map_top, LinearMap.range_eq_top.2 (LinearEquiv.surjective _), map_subtype_top] at this
  · have hI := map_glue_left hPW hQW eP eW ((P ⊓ P').comap P.subtype)
    have hRm := map_glue_right hPW hQW eP eW (R.comap W.subtype)
    rw [heP, map_comap_subtype, map_comap_subtype, inf_eq_right.2 inf_le_left,
      inf_eq_right.2 inf_le_left] at hI
    rw [heW, map_comap_subtype, map_comap_subtype, inf_eq_right.2 hRW,
      inf_eq_right.2 hSW] at hRm
    rw [← hP', ← hQ', Submodule.map_sup, hI, hRm]

end C2Core
