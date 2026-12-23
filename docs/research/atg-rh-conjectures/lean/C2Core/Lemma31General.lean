/-
# C2-NOTE Lemma 3.1 for every type: `B_{r+s} ≤ B_r + B_s`

`CoordCert.step_le` gives Lemma 3.1 for type `(k, 1)`, which is all Lemma 3.2 uses. Here is
the note's proof for every `r + s ≤ m` on `Gr(m, 𝔽₂^{2m})`, with coordinate blocks

  `K = [0, a)`, `R₀ = [a, a+r)`, `S₀ = [a+r, m)`, `R₁ = [m, m+r)`, `S₁ = [m+r, m+r+s)`,

`a = m − r − s`. The four spaces `A = K+R₀+S₀`, `B′ = K+R₁+S₀`, `C = K+R₁+S₁`,
`D = K+R₀+S₁` form a quadrilateral with diagonals of class `r + s` and sides of classes
`r, s, r, s`; Lemma 2.1 averaged over `GL(2m, 𝔽₂)` (`B_quad`) and `B_class` give

* **`lemma31`**: `B_{r+s} ≤ B_r + B_s`, for maps into any `MidpointSpace`;
* **`lemma31_linear`**: hence `B_r ≤ r B₁` for `1 ≤ r ≤ m`.
-/
import C2Core.Lemma32General

namespace C2Core

namespace Quad31

/-- `A = K + R₀ + S₀ = [0, m)`. -/
def A (m : ℕ) : Finset (Fin (m + m)) := iv (m + m) 0 m

/-- `B′ = K + S₀ + R₁ = [0, m−r−s) ∪ [m−s, m+r)`. -/
def B' (m r s : ℕ) : Finset (Fin (m + m)) := iv (m + m) 0 (m - r - s) ∪ iv (m + m) (m - s) (m + r)

/-- `C = K + R₁ + S₁ = [0, m−r−s) ∪ [m, m+r+s)`. -/
def C (m r s : ℕ) : Finset (Fin (m + m)) := iv (m + m) 0 (m - r - s) ∪ iv (m + m) m (m + r + s)

/-- `D = K + R₀ + S₁ = [0, m−s) ∪ [m+r, m+r+s)`. -/
def D (m r s : ℕ) : Finset (Fin (m + m)) := iv (m + m) 0 (m - s) ∪ iv (m + m) (m + r) (m + r + s)

variable {m r s : ℕ} (h : r + s ≤ m)
include h

theorem cA : (A m).card = m := by rw [A, card_iv (by omega)]; omega

theorem cB : (B' m r s).card = m := by
  rw [B', card_iv2 (by omega) (by omega) (by omega)]; omega

theorem cC : (C m r s).card = m := by
  rw [C, card_iv2 (by omega) (by omega) (by omega)]; omega

theorem cD : (D m r s).card = m := by
  rw [D, card_iv2 (by omega) (by omega) (by omega)]; omega

theorem uAC : (A m ∪ C m r s).card = m + (r + s) := by
  rw [show A m ∪ C m r s = iv (m + m) 0 (m + r + s) by ext k; simp [A, C]; omega,
    card_iv (by omega)]; omega

theorem uBD : (B' m r s ∪ D m r s).card = m + (r + s) := by
  rw [show B' m r s ∪ D m r s = iv (m + m) 0 (m + r + s) by ext k; simp [B', D]; omega,
    card_iv (by omega)]; omega

theorem uAB : (A m ∪ B' m r s).card = m + r := by
  rw [show A m ∪ B' m r s = iv (m + m) 0 (m + r) by ext k; simp [A, B']; omega,
    card_iv (by omega)]; omega

theorem uBC : (B' m r s ∪ C m r s).card = m + s := by
  rw [show B' m r s ∪ C m r s = iv (m + m) 0 (m - r - s) ∪ iv (m + m) (m - s) (m + r + s) by
    ext k; simp [B', C]; omega, card_iv2 (by omega) (by omega) (by omega)]; omega

theorem uCD : (C m r s ∪ D m r s).card = m + r := by
  rw [show C m r s ∪ D m r s = iv (m + m) 0 (m - s) ∪ iv (m + m) m (m + r + s) by
    ext k; simp [C, D]; omega, card_iv2 (by omega) (by omega) (by omega)]; omega

theorem uDA : (D m r s ∪ A m).card = m + s := by
  rw [show D m r s ∪ A m = iv (m + m) 0 m ∪ iv (m + m) (m + r) (m + r + s) by
    ext k; simp [A, D]; omega, card_iv2 (by omega) (by omega) (by omega)]; omega

end Quad31

open Quad31

variable {X : Type*} [MetricSpace X]

/-- **Lemma 3.1, every type.** On `Gr(m, 𝔽₂^{2m})`, `B_{r+s} ≤ B_r + B_s` for `r + s ≤ m`,
for any map into a `MidpointSpace` (in particular any CAT(0) space). -/
theorem lemma31 (S : MidpointSpace X) {m r s : ℕ} (h : r + s ≤ m) (f : Sub (m + m) → X)
    {x y z : Pair (m + m)} (hx : ClassR m (r + s) x) (hy : ClassR m r y)
    (hz : ClassR m s z) : B f x ≤ B f y + B f z := by
  have hq := B_quad S f (coordSub (A m)) (coordSub (B' m r s)) (coordSub (C m r s))
    (coordSub (D m r s))
  rw [B_class f (classR_coord (cA h) (cC h) (uAC h)) hx,
    B_class f (classR_coord (cB h) (cD h) (uBD h)) hx,
    B_class f (classR_coord (cA h) (cB h) (uAB h)) hy,
    B_class f (classR_coord (cB h) (cC h) (uBC h)) hz,
    B_class f (classR_coord (cC h) (cD h) (uCD h)) hy,
    B_class f (classR_coord (cD h) (cA h) (uDA h)) hz] at hq
  linarith

/-- **Lemma 3.1, second half.** `B_r ≤ r B₁` for `1 ≤ r ≤ m`. -/
theorem lemma31_linear (S : MidpointSpace X) {m : ℕ} (f : Sub (m + m) → X) {y : Pair (m + m)}
    (hy : ClassR m 1 y) : ∀ r, 1 ≤ r → r ≤ m → ∀ x, ClassR m r x → B f x ≤ r * B f y := by
  intro r hr
  induction r, hr using Nat.le_induction with
  | base => intro _ x hx; rw [B_class f hx hy]; simp
  | succ r hr ih =>
    intro hm x hx
    have hstd : ClassR m r (coordSub (A m), coordSub (B' m r 0)) :=
      classR_coord (cA (r := r) (s := 0) (by omega)) (cB (by omega)) (uAB (by omega))
    have h1 := lemma31 S (r := r) (s := 1) (by omega) f hx hstd hy
    have h2 := ih (by omega) _ hstd
    push_cast
    linarith

end C2Core
