/-
# C2-NOTE Lemma 3.2: the averaging step

`B f x` is the mean of `d(f(g·U), f(g·V))²` over `g ∈ GL(n, 𝔽₂)`, for `x = (U, V)`. It
depends only on the class of `x` (`B_class`); by orbit–stabilizer it is the note's `B_r(f)`,
the mean over class `r`. Averaging Lemma 2.1 over `GL` gives Lemma 3.1 for the
quadrilaterals of type `(k, 1)`; with `B₁ = 1` and `B_m = m` every inequality is forced to
equality, every single quadrilateral is flat, and the orbit argument makes `d² = r` on
class `r` (`lemma32_avg`).
-/
import C2Core.Quadrilateral
import C2Core.Reduction

namespace C2Core

open Module

variable {n : ℕ} {X : Type*} [MetricSpace X]

/-- Squared distance of the images. -/
def sqd (f : Sub n → X) (x : Pair n) : ℝ := dist (f x.1) (f x.2) ^ 2

/-- The mean of `sqd f (g·x)` over `g ∈ GL(n, 𝔽₂)`. It equals the note's class mean `B_r`
by orbit–stabilizer (`B_class_mean`). -/
noncomputable def B (f : Sub n → X) (x : Pair n) : ℝ :=
  (∑ g : GL (Fin n) (ZMod 2), sqd f (actP g x)) / Fintype.card (GL (Fin n) (ZMod 2))

theorem B_act (f : Sub n → X) (h : GL (Fin n) (ZMod 2)) (x : Pair n) :
    B f (actP h x) = B f x := by
  unfold B
  congr 1
  simp_rw [← actP_mul]
  exact Fintype.sum_equiv (Equiv.mulRight h) _ _ fun _ => rfl

theorem B_class (f : Sub n → X) {m r : ℕ} {x y : Pair n} (hx : ClassR m r x)
    (hy : ClassR m r y) : B f x = B f y := by
  obtain ⟨u, rfl⟩ := exists_actP hx hy
  exact (B_act f u x).symm

/-- Lemma 3.1's averaged quadrilateral inequality. -/
theorem B_quad (S : MidpointSpace X) (f : Sub n → X) (A B' C D : Sub n) :
    B f (A, C) + B f (B', D) ≤ B f (A, B') + B f (B', C) + B f (C, D) + B f (D, A) := by
  simp only [B, ← add_div, ← Finset.sum_add_distrib]
  exact div_le_div_of_nonneg_right (Finset.sum_le_sum fun g _ => quad_ineq S _ _ _ _)
    (Nat.cast_nonneg _)

/-- Equality in the average forces equality in every quadrilateral `g·(A, B', C, D)`. -/
theorem B_quad_eq (S : MidpointSpace X) (f : Sub n → X) (A B' C D : Sub n)
    (h : B f (A, C) + B f (B', D) = B f (A, B') + B f (B', C) + B f (C, D) + B f (D, A))
    (w : GL (Fin n) (ZMod 2)) :
    dist (f (act w A)) (f (act w B')) = dist (f (act w C)) (f (act w D)) := by
  have hN : (0 : ℝ) < Fintype.card (GL (Fin n) (ZMod 2)) := Nat.cast_pos.2 Fintype.card_pos
  simp only [B, ← add_div, div_left_inj' hN.ne', ← Finset.sum_add_distrib] at h
  have h0 := (Finset.sum_eq_zero_iff_of_nonneg fun g _ => sub_nonneg.2
    (quad_ineq S (f (act g A)) (f (act g B')) (f (act g C)) (f (act g D)))).1
    (by rw [Finset.sum_sub_distrib]; simp only [sqd, actP] at h; linarith) w (Finset.mem_univ _)
  exact (quad_eq S _ _ _ _ (by linarith)).2.1

/-! ### The chain `B_k = k` -/

namespace CoordCert

variable {m k : ℕ} (c : CoordCert n m k) (f : Sub n → X)

/-- The quadrilateral `A = P, B = P', C = gP', D = gP` of type `(k, 1)`. -/
theorem quad (S : MidpointSpace X) :
    B f (coordSub c.P, coordSub c.gP') + B f (coordSub c.P', coordSub c.gP) ≤
      B f c.x₀ + B f (coordSub c.P', coordSub c.gP') + B f (coordSub c.gP', coordSub c.gP) +
        B f (coordSub c.gP, coordSub c.P) :=
  B_quad S f _ _ _ _

theorem cls_diag : ClassR m (k + 1) (coordSub c.P, coordSub c.gP') :=
  classR_coord c.hc c.hgc' c.hPg

theorem cls_diag' : ClassR m (k + 1) (coordSub c.P', coordSub c.gP) :=
  classR_coord c.hc' c.hgc c.hP'g'

theorem cls_side : ClassR m 1 (coordSub c.P', coordSub c.gP') :=
  classR_coord c.hc' c.hgc' c.hP'g

theorem cls_side' : ClassR m 1 (coordSub c.gP, coordSub c.P) :=
  classR_coord c.hgc c.hc c.hgP0

theorem cls_opp : ClassR m k (coordSub c.gP', coordSub c.gP) :=
  classR_coord c.hgc' c.hgc c.hgg

include c in
/-- Lemma 3.1 for `(k, 1)`: `B_{k+1} ≤ B_k + B_1`, on any pairs of those classes. -/
theorem step_le (S : MidpointSpace X) {x y z : Pair n} (hx : ClassR m k x)
    (hy : ClassR m (k + 1) y) (hz : ClassR m 1 z) : B f y ≤ B f x + B f z := by
  have := c.quad f S
  rw [B_class f c.cls_diag hy, B_class f c.cls_diag' hy, B_class f c.classR hx,
    B_class f c.cls_opp hx, B_class f c.cls_side hz, B_class f c.cls_side' hz] at this
  linarith

end CoordCert

/-- **Lemma 3.2** (averaging step and conclusion). Given a certificate for every class
`0 < k < m`, `B₁ = 1` and `B_m = m` force `d(f(U), f(V))² = r` on every class-`r` pair. -/
theorem lemma32_avg (S : MidpointSpace X) (f : Sub n → X) {m : ℕ}
    (c : ∀ k, 0 < k → k < m → CoordCert n m k)
    (hB1 : ∀ x, ClassR m 1 x → B f x = 1) (hBm : ∀ x, ClassR m m x → B f x = m) :
    ∀ r, 0 < r → r < m → ∀ x, ClassR m r x → sqd f x = r := by
  -- `B_k ≤ k`, upward
  have up : ∀ k, 1 ≤ k → k ≤ m → ∀ x, ClassR m k x → B f x ≤ k := by
    intro k hk
    induction k, hk using Nat.le_induction with
    | base => intro _ x hx; rw [hB1 x hx]; simp
    | succ k hk ih =>
      intro hkm y hy
      have ck := c k (by omega) (by omega)
      have := ck.step_le f S ck.classR hy ck.cls_side
      rw [hB1 _ ck.cls_side] at this
      have := ih (by omega) _ ck.classR
      push_cast; linarith
  -- `B_k ≥ k`, downward
  have down : ∀ j k, k + j = m → 1 ≤ k → ∀ x, ClassR m k x → (k : ℝ) ≤ B f x := by
    intro j
    induction j with
    | zero => intro k hk _ x hx; subst hk; rw [hBm x hx]; simp
    | succ j ih =>
      intro k hk h1 x hx
      have ck := c k (by omega) (by omega)
      have := ck.step_le f S hx ck.cls_diag ck.cls_side
      rw [hB1 _ ck.cls_side] at this
      have := ih (k + 1) (by omega) (by omega) _ ck.cls_diag
      push_cast at this; linarith
  have eqk : ∀ k, 1 ≤ k → k ≤ m → ∀ x, ClassR m k x → B f x = k := fun k h1 h2 x hx =>
    le_antisymm (up k h1 h2 x hx) (down (m - k) k (by omega) h1 x hx)
  intro r h0 h1
  let c := c r h0 h1
  -- every quadrilateral `w·(P, P', gP', gP)` is flat
  have flat := B_quad_eq S f (coordSub c.P) (coordSub c.P') (coordSub c.gP') (coordSub c.gP)
    (by rw [eqk _ (by omega) (by omega) _ c.cls_diag, eqk _ (by omega) (by omega) _ c.cls_diag',
      eqk _ (by omega) (by omega) (coordSub c.P, coordSub c.P') c.classR, eqk _ (by omega) (by omega) _ c.cls_opp,
      eqk _ (by omega) (by omega) _ c.cls_side, eqk _ (by omega) (by omega) _ c.cls_side']
        push_cast; ring)
  have hconst := class_const c.classR c.hgen (sqd f) fun u hu w => by
    rcases c.step u hu with e | e
    · rw [e]
    · rw [e]
      simp only [sqd, actP, CoordCert.x₀, CoordCert.y₀]
      rw [flat w, dist_comm]
  have hx₀ : sqd f c.x₀ = r := by
    rw [← eqk r (by omega) (by omega) _ c.classR, B]
    have hN : (Fintype.card (GL (Fin n) (ZMod 2)) : ℝ) ≠ 0 :=
      Nat.cast_ne_zero.2 Fintype.card_ne_zero
    simp only [fun g => hconst _ (classR_act g c.classR), Finset.sum_const, Finset.card_univ,
      nsmul_eq_mul]
    field_simp
  exact fun x hx => (hconst x hx).trans hx₀

end C2Core
