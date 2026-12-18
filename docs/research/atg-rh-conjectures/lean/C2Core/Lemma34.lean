/-
# C2-NOTE Lemma 3.4 (gap), for C₂, and C₂ in Jung form

Lemma 3.4 for `m = 4` on the class of CAT(0) spaces with the 2-dimensional Jung bound:
there is `η > 0` with `B₄(f) ≤ (4 − η)·B₁(f)` for every such space and every
`f : Sub 8 → X`. The proof is the note's compactness argument:

* `B_le_mul`: Lemma 3.1 chained through the certificates, `B_k ≤ k·B₁`.
* `sqd_le_B1`: every pair of 4-dimensional subspaces has `d² ≤ |GL|·4·B₁`, so after
  rescaling to `B₁ = 1` the data are bounded.
* `lemma34`: if the gap failed for `η = 1/(k+1)` in `X k`, rescale to `B₁ = 1`; in the
  ultralimit (CAT(0) by `UData.cat0`, Jung by `UData.jung`) `B₁ = 1` and `B₄ = 4`,
  which `no_gap_zero` forbids.

`jungC2` then follows from `jungC2_of_gap`: **C₂ in Jung form is proved.**
-/
import C2Core.TheoremA
import C2Core.UltraCAT0
import C2Core.UltraJung

namespace C2Core

open Filter Topology Module

universe u

section Bounds

variable {X : Type*} [MetricSpace X] {n : ℕ}

/-- `B_k ≤ k·B₁`: Lemma 3.1 for type `(k, 1)`, chained through certificates. -/
theorem B_le_mul (S : MidpointSpace X) (f : Sub n → X) {m : ℕ}
    (c : ∀ k, 0 < k → k < m → CoordCert n m k) {x1 : Pair n} (hx1 : ClassR m 1 x1) :
    ∀ k, 1 ≤ k → k ≤ m → ∀ x, ClassR m k x → B f x ≤ k * B f x1 := by
  intro k hk
  induction k, hk using Nat.le_induction with
  | base => intro _ x hx; rw [B_class f hx hx1]; simp
  | succ k hk ih =>
    intro hkm y hy
    have ck := c k (by omega) (by omega)
    have := ck.step_le f S ck.classR hy ck.cls_side
    rw [B_class f ck.cls_side hx1] at this
    have := ih (by omega) _ ck.classR
    push_cast; linarith

/-- One term of the average: `sqd f x ≤ |GL|·B f x`. -/
theorem sqd_le_B (f : Sub n → X) (x : Pair n) :
    sqd f x ≤ Fintype.card (GL (Fin n) (ZMod 2)) * B f x := by
  unfold B
  rw [mul_div_cancel₀ _ (Nat.cast_ne_zero.2 Fintype.card_ne_zero)]
  have := Finset.single_le_sum (f := fun g => sqd f (actP g x))
    (fun g _ => sq_nonneg _) (Finset.mem_univ 1)
  simpa only [actP_one] using this

/-- Two `m`-dimensional subspaces of `𝔽₂^{m+m}` are equal or of some class `1 ≤ r ≤ m`. -/
theorem eq_or_class {m : ℕ} {U V : Sub (m + m)} (hU : finrank (ZMod 2) U = m)
    (hV : finrank (ZMod 2) V = m) : U = V ∨ ∃ r, 1 ≤ r ∧ r ≤ m ∧ ClassR m r (U, V) := by
  have h1 : m ≤ finrank (ZMod 2) ↥(U ⊔ V) := by
    have := Submodule.finrank_mono (R := ZMod 2) (le_sup_left : U ≤ U ⊔ V); omega
  have h2 : finrank (ZMod 2) ↥(U ⊔ V) ≤ m + m := by
    simpa [Vec] using Submodule.finrank_le (U ⊔ V)
  by_cases h : finrank (ZMod 2) ↥(U ⊔ V) = m
  · left
    exact (Submodule.eq_of_le_of_finrank_eq (le_sup_left : U ≤ U ⊔ V) (by rw [hU, h])).trans
      (Submodule.eq_of_le_of_finrank_eq (le_sup_right : V ≤ U ⊔ V) (by rw [hV, h])).symm
  · exact Or.inr ⟨finrank (ZMod 2) ↥(U ⊔ V) - m, by omega, by omega, hU, hV, show _ = _ by
      simp only; omega⟩

/-- Every pair of `m`-dimensional subspaces has `d² ≤ |GL|·m·B₁`. -/
theorem sqd_le_B1 (S : MidpointSpace X) {m : ℕ} (f : Sub (m + m) → X)
    (c : ∀ k, 0 < k → k < m → CoordCert (m + m) m k) {x1 : Pair (m + m)}
    (hx1 : ClassR m 1 x1) {U V : Sub (m + m)} (hU : finrank (ZMod 2) U = m)
    (hV : finrank (ZMod 2) V = m) :
    sqd f (U, V) ≤ Fintype.card (GL (Fin (m + m)) (ZMod 2)) * m * B f x1 := by
  have hB := B_nonneg f x1
  rcases eq_or_class hU hV with rfl | ⟨r, h1, h2, hr⟩
  · simp only [sqd, dist_self]; norm_num; positivity
  · have := B_le_mul S f c hx1 r h1 h2 _ hr
    have hr' : (r : ℝ) ≤ m := by exact_mod_cast h2
    calc sqd f (U, V) ≤ _ * B f (U, V) := sqd_le_B f _
      _ ≤ Fintype.card (GL (Fin (m + m)) (ZMod 2)) * (m * B f x1) := by
        gcongr; exact this.trans (by gcongr)
      _ = _ := by ring

end Bounds

/-- The certificates for `m = 4`. -/
def cert4 : ∀ k, 0 < k → k < 4 → CoordCert (4 + 4) 4 k := fun k _ hk =>
  if h1 : k = 1 then h1 ▸ Cert41.cc else if h2 : k = 2 then h2 ▸ Cert42.cc
  else if h3 : k = 3 then h3 ▸ Cert43.cc else absurd hk (by omega)

/-- **Lemma 3.4 (gap), for C₂.** There is `η > 0` with `B₄(f) ≤ (4 − η)·B₁(f)` for every
CAT(0) space `X` with the 2-dimensional Jung bound and every `f : Sub 8 → X`. -/
theorem lemma34 : ∃ η > 0, ∀ (X : Type u) [MetricSpace X], CAT0 X → JungBound 2 X →
    ∀ f : Sub (4 + 4) → X, ∀ x4 x1 : Pair (4 + 4), ClassR 4 4 x4 → ClassR 4 1 x1 →
      B f x4 ≤ (4 - η) * B f x1 := by
  by_contra hcon
  push_neg at hcon
  choose X inst hcat hjung f x4 x1 hx4 hx1 hlt using
    fun k : ℕ => hcon (1 / (k + 1)) (by positivity)
  obtain ⟨P4, P1, hP4, hP1⟩ := exists_class_pairs (m := 4) (by norm_num)
  have hB1 : ∀ k, B (f k) (x1 k) = B (f k) P1 := fun k => B_class _ (hx1 k) hP1
  have hB4 : ∀ k, B (f k) (x4 k) = B (f k) P4 := fun k => B_class _ (hx4 k) hP4
  have hle : ∀ k, B (f k) P4 ≤ 4 * B (f k) P1 := fun k => by
    have := B_le_mul (hcat k).midpointSpace (f k) cert4 hP1 4 (by norm_num) le_rfl P4 hP4
    exact_mod_cast this
  have hpos : ∀ k, 0 < B (f k) P1 := fun k => by
    by_contra h
    have h0 : B (f k) P1 = 0 := le_antisymm (not_lt.1 h) (B_nonneg _ _)
    have := hlt k
    rw [hB1, hB4, h0, mul_zero] at this
    linarith [hle k]
  -- rescale to `B₁ = 1`
  set r : ℕ → ℝ := fun k => 1 / √(B (f k) P1)
  have hr : ∀ k, 0 < r k := fun k => by have := hpos k; positivity
  have hr2 : ∀ k, r k ^ 2 * B (f k) P1 = 1 := fun k => by
    simp only [r, div_pow, one_pow, Real.sq_sqrt (hpos k).le]
    exact div_mul_cancel₀ _ (hpos k).ne'
  set U0 := P4.1
  have hU0 : finrank (ZMod 2) U0 = 4 := hP4.1
  let D : UData.{u} :=
    { X := X, inst := inst, ω := Ultrafilter.of atTop, r := r, hr := hr, o := fun k => f k U0 }
  set K : ℝ := (Fintype.card (GL (Fin (4 + 4)) (ZMod 2)) : ℝ)
  have hbdd : ∀ U : Sub (4 + 4), finrank (ZMod 2) U = 4 → D.Bdd fun k => f k U :=
    fun U hU => ⟨√(K * 4), fun k => by
      have := sqd_le_B1 (hcat k).midpointSpace (f k) cert4 hP1 hU hU0
      simp only [sqd] at this
      refine (Real.le_sqrt (mul_nonneg (hr k).le dist_nonneg) (by positivity)).2 ?_
      show (r k * dist (f k U) (f k U0)) ^ 2 ≤ K * 4
      calc (r k * dist (f k U) (f k U0)) ^ 2
          ≤ r k ^ 2 * (K * (4 : ℕ) * B (f k) P1) := by
            rw [mul_pow]; exact mul_le_mul_of_nonneg_left this (sq_nonneg _)
        _ = K * 4 := by rw [← mul_one (K * 4), ← hr2 k]; push_cast; ring⟩
  let F : Sub (4 + 4) → D.Ult := fun U =>
    if h : finrank (ZMod 2) U = 4 then UData.pt (fun k => f k U) (hbdd U h)
    else UData.pt (fun k => f k U0) (hbdd U0 hU0)
  have hF : ∀ (U : Sub (4 + 4)) (h : finrank (ZMod 2) U = 4), F U = UData.pt (fun k => f k U) (hbdd U h) :=
    fun U h => dif_pos h
  -- `B` passes to the limit
  have hBlim : ∀ {x : Pair (4 + 4)} {s : ℕ}, ClassR 4 s x →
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
  have lim4 : B F P4 = 4 := by
    refine le_antisymm (le_of_tendsto' (hBlim hP4) fun k => ?_) ?_
    · have := mul_le_mul_of_nonneg_left (hle k) (sq_nonneg (r k))
      nlinarith [hr2 k]
    · refine le_of_forall_pos_le_add fun ε hε => ?_
      obtain ⟨N, hN⟩ := exists_nat_one_div_lt hε
      have hev : ∀ᶠ k in (D.ω : Filter ℕ), 4 - ε ≤ r k ^ 2 * B (f k) P4 :=
        ((eventually_ge_atTop N).filter_mono hω).mono fun k hk => by
          have h := hlt k
          rw [hB1, hB4] at h
          have h' := mul_lt_mul_of_pos_left h (pow_pos (hr k) 2)
          have hk' : (1 : ℝ) / (k + 1) ≤ 1 / (N + 1) :=
            one_div_le_one_div_of_le (by positivity) (by exact_mod_cast Nat.succ_le_succ hk)
          have := hr2 k
          nlinarith
      have := ge_of_tendsto (hBlim hP4) hev
      linarith
  exact no_gap_zero (UData.cat0 (D := D) hcat) (UData.jung (D := D) hjung) F
    (fun x hx => (B_class F hx hP1).trans lim1)
    (fun x hx => (B_class F hx hP4).trans lim4)

/-- **Corollary C₂, Jung form.** One sequence of bounded-degree graphs is an expander
sequence, with one constant, for every complete CAT(0) space with the 2-dimensional Jung
bound. -/
theorem jungC2 : JungC2.{u} := by
  obtain ⟨η, hη, h⟩ := lemma34.{u}
  obtain ⟨P4, P1, hP4, hP1⟩ := exists_class_pairs (m := 4) (by norm_num)
  exact jungC2_of_gap (by norm_num) (κ := 4 - η) (by push_cast; linarith) hP4 hP1
    fun X _ hX f => h X hX.1 hX.2.2 f P4 P1 hP4 hP1

end C2Core
