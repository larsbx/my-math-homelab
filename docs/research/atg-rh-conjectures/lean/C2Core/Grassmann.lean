/-
# Coordinate subspaces of 𝔽₂ⁿ and word certificates

General facts used by the generated certificates in `C2Core.Certificate`:

* `MapsInto S T A`: the matrix `A` maps the coordinate subspace `𝔽₂^S` into `𝔽₂^T`,
  phrased entrywise so it is decidable, and shown equivalent to the vector statement.
* `closure_eq_top_of_words`: if every generator is an involution and every elementary
  transvection is a product of generators, the generators generate `GL(n, 𝔽₂)`.
-/
import C2Core.Generation

open Matrix

namespace C2Core

variable {n : ℕ}

abbrev Mat (n : ℕ) := Matrix (Fin n) (Fin n) (ZMod 2)

/-- The coordinate subspace `{v | v i = 0 for i ∉ S}`, i.e. the span of `e_k`, `k ∈ S`. -/
def coord (S : Finset (Fin n)) : Set (Fin n → ZMod 2) := {v | ∀ i ∉ S, v i = 0}

/-- Entrywise form of `A (𝔽₂^S) ⊆ 𝔽₂^T`: column `k ∈ S` vanishes off `T`. -/
def MapsInto (S T : Finset (Fin n)) (A : Mat n) : Prop := ∀ k ∈ S, ∀ i ∉ T, A i k = 0

instance (S T : Finset (Fin n)) (A : Mat n) : Decidable (MapsInto S T A) := by
  unfold MapsInto; infer_instance

theorem mapsInto_iff (S T : Finset (Fin n)) (A : Mat n) :
    MapsInto S T A ↔ ∀ v ∈ coord S, A *ᵥ v ∈ coord T := by
  constructor
  · intro h v hv i hi
    simp only [mulVec, dotProduct]
    refine Finset.sum_eq_zero fun k _ => ?_
    by_cases hk : k ∈ S
    · simp [h k hk i hi]
    · simp [hv k hk]
  · intro h k hk i hi
    have := h (Pi.single k 1) (fun i' hi' => by
      rw [Pi.single_apply, if_neg (by rintro rfl; exact hi' hk)]) i hi
    simpa [mulVec_single] using this

/-- An involutive matrix as a unit. -/
def invol (M : Mat n) (h : M * M = 1) : GL (Fin n) (ZMod 2) := ⟨M, M, h, h⟩

theorem closure_eq_top_of_words (gens : List (Mat n)) (hinv : ∀ M ∈ gens, M * M = 1)
    (hw : ∀ i j : Fin n, i ≠ j →
      ∃ w : List (Mat n), (∀ M ∈ w, M ∈ gens) ∧ w.prod = transvection i j 1) :
    Subgroup.closure {u : GL (Fin n) (ZMod 2) | u.1 ∈ gens} = ⊤ := by
  set H := Subgroup.closure {u : GL (Fin n) (ZMod 2) | u.1 ∈ gens}
  have lift : ∀ w : List (Mat n), (∀ M ∈ w, M ∈ gens) → ∃ u ∈ H, u.1 = w.prod := by
    intro w
    induction w with
    | nil => exact fun _ => ⟨1, H.one_mem, rfl⟩
    | cons M w ih =>
      intro hMw
      obtain ⟨u, hu, hu'⟩ := ih fun N hN => hMw N (List.mem_cons_of_mem _ hN)
      have hM := hMw M List.mem_cons_self
      exact ⟨invol M (hinv M hM) * u,
        H.mul_mem (Subgroup.subset_closure hM) hu, by simp [invol, hu']⟩
  refine eq_top_of_transvections H fun i j h => ?_
  obtain ⟨w, hwg, hwp⟩ := hw i j h
  obtain ⟨u, hu, hu'⟩ := lift w hwg
  exact (Units.ext (hu'.trans hwp) : u = tGL i j h) ▸ hu

/-- `closure_eq_top_of_words` with words given as index lists into `gens`, so that the
hypothesis is decidable. -/
theorem closure_eq_top_of_table (gens : List (Mat n)) (hinv : ∀ M ∈ gens, M * M = 1)
    (words : Fin n → Fin n → List ℕ)
    (hw : ∀ i j : Fin n, i ≠ j → (∀ k ∈ words i j, k < gens.length) ∧
      ((words i j).map (gens.getD · 0)).prod = transvection i j 1) :
    Subgroup.closure {u : GL (Fin n) (ZMod 2) | u.1 ∈ gens} = ⊤ :=
  closure_eq_top_of_words gens hinv fun i j h => ⟨_, by
    simp only [List.mem_map]
    rintro _ ⟨k, hk, rfl⟩
    rw [List.getD_eq_getElem _ _ ((hw i j h).1 k hk)]
    exact List.getElem_mem _, (hw i j h).2⟩

end C2Core
