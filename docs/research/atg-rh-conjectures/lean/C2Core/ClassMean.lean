/-
# C2-NOTE §3: `B` is the class mean

Lean's `B f x` averages `sqd f` over `g ∈ GL(n, 𝔽₂)` acting on `x`; the note's `B_r(f)`
averages over the class-`r` pairs. They agree: the class of `x` is its orbit
(`mem_orbit_iff`, by transitivity), and each fibre of `g ↦ g·x` has the size of the
stabilizer (`card_fibre`), so the mean over `GL` is the mean over the orbit
(`B_eq_orbit`). This is orbit–stabilizer, written out for the action `actP`.
-/
import C2Core.Averaging

namespace C2Core

open Classical

variable {n : ℕ} {X : Type*} [MetricSpace X]

/-- The `GL(n, 𝔽₂)`-orbit of `x`. -/
noncomputable def orbit (x : Pair n) : Finset (Pair n) :=
  Finset.univ.image fun g : GL (Fin n) (ZMod 2) => actP g x

theorem mem_orbit (x : Pair n) (g : GL (Fin n) (ZMod 2)) : actP g x ∈ orbit x :=
  Finset.mem_image_of_mem _ (Finset.mem_univ g)

/-- The orbit of a class-`r` pair is the class. -/
theorem mem_orbit_iff {m r : ℕ} {x y : Pair n} (hx : ClassR m r x) :
    y ∈ orbit x ↔ ClassR m r y := by
  simp only [orbit, Finset.mem_image, Finset.mem_univ, true_and]
  exact ⟨fun ⟨g, hg⟩ => hg ▸ classR_act g hx, fun hy => exists_actP hx hy⟩

/-- The stabilizer of `x`. -/
noncomputable def stab (x : Pair n) : Finset (GL (Fin n) (ZMod 2)) :=
  Finset.univ.filter fun g => actP g x = x

/-- Each fibre of `g ↦ g·x` is a coset of the stabilizer. -/
theorem card_fibre (x : Pair n) (h : GL (Fin n) (ZMod 2)) :
    (Finset.univ.filter fun g => actP g x = actP h x).card = (stab x).card := by
  refine Finset.card_bij (fun g _ => h⁻¹ * g) (fun g hg => ?_) (fun a _ b _ e => mul_left_cancel e)
    (fun g hg => ⟨h * g, ?_, by simp⟩)
  · simp only [stab, Finset.mem_filter, Finset.mem_univ, true_and] at hg ⊢
    rw [actP_mul, hg, ← actP_mul, inv_mul_cancel, actP_one]
  · simp only [stab, Finset.mem_filter, Finset.mem_univ, true_and] at hg ⊢
    rw [actP_mul, hg]

/-- A sum over `GL` of a function of `g·x` is `|stab x|` times the sum over the orbit. -/
theorem sum_orbit (φ : Pair n → ℝ) (x : Pair n) :
    ∑ g : GL (Fin n) (ZMod 2), φ (actP g x) = (stab x).card * ∑ y ∈ orbit x, φ y := by
  rw [← Finset.sum_fiberwise_of_maps_to (t := orbit x) (g := fun g => actP g x)
    (fun g _ => mem_orbit x g), Finset.mul_sum]
  refine Finset.sum_congr rfl fun y hy => ?_
  obtain ⟨h, -, rfl⟩ := Finset.mem_image.1 hy
  rw [Finset.sum_congr rfl fun g hg => by rw [(Finset.mem_filter.1 hg).2], Finset.sum_const,
    card_fibre, nsmul_eq_mul]

/-- `B` is the mean of `sqd f` over the orbit. -/
theorem B_eq_orbit (f : Sub n → X) (x : Pair n) :
    B f x = (∑ y ∈ orbit x, sqd f y) / (orbit x).card := by
  have hcard := sum_orbit (fun _ => (1 : ℝ)) x
  simp only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one] at hcard
  have hs : ((stab x).card : ℝ) ≠ 0 := Nat.cast_ne_zero.2 (Finset.card_ne_zero_of_mem
    (by simp [stab, actP_one] : (1 : GL (Fin n) (ZMod 2)) ∈ stab x))
  rw [B, sum_orbit, hcard, mul_div_mul_left _ _ hs]

/-- **`B` is the note's class mean `B_r(f)`.** -/
theorem B_class_mean (f : Sub n → X) {m r : ℕ} {x : Pair n} (hx : ClassR m r x) :
    ∃ C : Finset (Pair n), (∀ y, y ∈ C ↔ ClassR m r y) ∧
      B f x = (∑ y ∈ C, sqd f y) / C.card :=
  ⟨orbit x, fun _ => mem_orbit_iff hx, B_eq_orbit f x⟩

end C2Core
