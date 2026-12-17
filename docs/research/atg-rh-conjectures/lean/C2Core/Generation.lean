/-
# Transvections generate GL(n, 𝔽₂)

A subgroup of `GL (Fin n) (ZMod 2)` that contains every elementary transvection
`1 + E_{ij}` (`i ≠ j`) is the whole group. This is the step that turns the finite
certificate of `C2Core.Certificate` into "⟨Stab(x₀), g⟩ = GL(2m, 2)" (C2-NOTE, Lemma 3.2).
-/
import Mathlib

open Matrix

namespace C2Core

variable {n : ℕ}

theorem inv_self {i j : Fin n} (h : i ≠ j) :
    transvection i j (1 : ZMod 2) * transvection i j 1 = 1 := by
  have := transvection_mul_transvection_same (R := ZMod 2) i j h 1 1
  rwa [show (1 + 1 : ZMod 2) = 0 from rfl, transvection_zero] at this

/-- The elementary transvection `1 + E_{ij}` over `𝔽₂`, as a unit; it is an involution. -/
def tGL (i j : Fin n) (h : i ≠ j) : GL (Fin n) (ZMod 2) where
  val := transvection i j 1
  inv := transvection i j 1
  val_inv := inv_self h
  inv_val := inv_self h

theorem eq_top_of_transvections (H : Subgroup (GL (Fin n) (ZMod 2)))
    (hH : ∀ (i j : Fin n) (h : i ≠ j), tGL i j h ∈ H) : H = ⊤ := by
  let S := H.toSubmonoid.map (Units.coeHom (Matrix (Fin n) (Fin n) (ZMod 2)))
  have hT : ∀ t : TransvectionStruct (Fin n) (ZMod 2), t.toMatrix ∈ S := by
    rintro ⟨i, j, hij, c⟩
    fin_cases c
    · simp [TransvectionStruct.toMatrix, S.one_mem]
    · exact ⟨tGL i j hij, hH i j hij, rfl⟩
  have hL : ∀ L : List (TransvectionStruct (Fin n) (ZMod 2)), (L.map TransvectionStruct.toMatrix).prod ∈ S :=
    fun L => S.list_prod_mem (by simpa using fun t _ => hT t)
  refine eq_top_iff.2 fun g _ => ?_
  obtain ⟨L, L', D, hM⟩ := Pivot.exists_list_transvec_mul_diagonal_mul_list_transvec g.1
  have hD : diagonal D = 1 := by
    have hdet : g.1.det ≠ 0 :=
      (Matrix.isUnits_det_units g).ne_zero
    rw [hM, det_mul, det_mul, det_diagonal] at hdet
    ext i j
    by_cases hij : i = j
    · subst hij
      have : D i ≠ 0 := fun h0 => hdet (by rw [Finset.prod_eq_zero (Finset.mem_univ i) h0]; simp)
      simp only [diagonal_apply_eq, one_apply_eq]
      revert this; generalize D i = x; fin_cases x <;> simp
    · simp [diagonal, hij]
  rw [hD, mul_one] at hM
  obtain ⟨x, hx, hxg⟩ := (show g.1 ∈ S from hM ▸ S.mul_mem (hL L) (hL L'))
  exact Units.ext hxg ▸ hx

end C2Core
