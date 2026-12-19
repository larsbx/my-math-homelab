/-
# Corollary B (Jung form) for every n

The Jung step `NoCube n ℓ` of `Lemma34General`, for `ℓ = 2^k ≥ n + 2`:

* `dyadic_var`: in a CAT(0) space with an isometric solid cube `F : [0, 1]^ℓ → X`, any
  `2^k` cube points `w : Q_k → [0, 1]^ℓ` satisfy, for **every** `y ∈ X`,
  `Σ_x ‖w x − c‖² ≤ Σ_x d(y, F(w x))²`, where `c` is their Euclidean centroid. Induction on
  `k`: pair `w (0σ)` with `w (1σ)`; (P1) at the midpoint, which the filled cube puts at
  `F` of the Euclidean midpoint (`mid_eq_avg`); the Euclidean identity
  `‖a − c‖² + ‖b − c‖² = 2‖(a+b)/2 − c‖² + ‖a − b‖²/2` closes the step. (`tet_jung` is the
  case `k = 2`.)
* `noCube_pow`: the `ℓ = 2^k` weight-one vertices `e_j` of `Q_ℓ` form a regular simplex with
  `diam² = 2` and Euclidean variance sum `ℓ − 1`. So every `y` has some
  `d(y, e_j)² ≥ (ℓ − 1)/ℓ > n/(n + 1) = c_n² · 2` once `ℓ > n + 1`: the Jung bound fails.
* `jungCn`, `jungCn_esk`: **Corollary B in Jung form, every `n`**, also in [Esk22]'s terms.
-/
import C2Core.Lemma34General
import C2Core.Jung
import C2Core.Literature

namespace C2Core

open Set Filter

universe u

/-! ### Sums over `Q_{k+1}` -/

theorem sum_cube_succ {k : ℕ} (f : (Fin (k + 1) → Bool) → ℝ) :
    ∑ τ, f τ = ∑ σ : Fin k → Bool, (f (Fin.cons false σ) + f (Fin.cons true σ)) := by
  rw [← Fintype.sum_equiv (Fin.consEquiv fun _ => Bool) (fun p => f (Fin.consEquiv _ p)) f
    (fun _ => rfl), Fintype.sum_prod_type, Fintype.sum_bool, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun σ _ => ?_
  simp [Fin.consEquiv, add_comm]

/-! ### Euclidean centroids -/

variable {ℓ : ℕ}

/-- The centroid of `2^k` points of `ℝ^ℓ`. -/
noncomputable def cen {k : ℕ} (w : (Fin k → Bool) → Fin ℓ → ℝ) : Fin ℓ → ℝ :=
  fun i => (∑ x, w x i) / 2 ^ k

/-- Halving: `w ↦ x ↦ avg (w (0x)) (w (1x))`. -/
noncomputable def halve {k : ℕ} (w : (Fin (k + 1) → Bool) → Fin ℓ → ℝ) :
    (Fin k → Bool) → Fin ℓ → ℝ :=
  fun σ => avg (w (Fin.cons false σ)) (w (Fin.cons true σ))

theorem cen_halve {k : ℕ} (w : (Fin (k + 1) → Bool) → Fin ℓ → ℝ) : cen (halve w) = cen w := by
  funext i
  simp only [cen, halve, avg]
  rw [sum_cube_succ (fun τ => w τ i), ← Finset.sum_div, pow_succ]
  field_simp

/-- `‖a − c‖² + ‖b − c‖² = 2‖(a+b)/2 − c‖² + ‖a − b‖²/2`. -/
theorem esq_par (a b c : Fin ℓ → ℝ) :
    esq a c + esq b c = 2 * esq (avg a b) c + esq a b / 2 := by
  simp only [esq, avg, Finset.mul_sum, Finset.sum_div, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ => by ring

/-! ### CAT(0) variance dominates Euclidean variance on a flat cube -/

variable {X : Type*} [MetricSpace X]

namespace CAT0

variable (hX : CAT0 X)
include hX

/-- **Dyadic variance bound.** -/
theorem dyadic_var {F : (Fin ℓ → ℝ) → X}
    (hF : ∀ u v, (∀ i, u i ∈ Icc (0 : ℝ) 1) → (∀ i, v i ∈ Icc (0 : ℝ) 1) →
      dist (F u) (F v) ^ 2 = esq u v) :
    ∀ (k : ℕ) (w : (Fin k → Bool) → Fin ℓ → ℝ), (∀ x i, w x i ∈ Icc (0 : ℝ) 1) → ∀ y : X,
      ∑ x, esq (w x) (cen w) ≤ ∑ x, dist y (F (w x)) ^ 2 := by
  intro k
  induction k with
  | zero =>
    intro w _ y
    refine le_trans (le_of_eq ?_) (Finset.sum_nonneg fun _ _ => sq_nonneg _)
    refine Finset.sum_eq_zero fun x _ => ?_
    have hx : ∀ x' : Fin 0 → Bool, x' = x := fun _ => Subsingleton.elim _ _
    simp only [esq, cen, pow_zero, div_one]
    refine Finset.sum_eq_zero fun i _ => ?_
    rw [Fintype.sum_eq_single x fun x' h => absurd (hx x') h]; ring
  | succ k ih =>
    intro w hw y
    have hv : ∀ σ i, halve w σ i ∈ Icc (0 : ℝ) 1 := fun σ =>
      avg_mem (hw _) (hw _)
    have step : ∀ σ : Fin k → Bool,
        2 * dist y (F (halve w σ)) ^ 2 + esq (w (Fin.cons false σ)) (w (Fin.cons true σ)) / 2
          ≤ dist y (F (w (Fin.cons false σ))) ^ 2 + dist y (F (w (Fin.cons true σ))) ^ 2 := by
      intro σ
      have hm := hX.mid_eq_avg hF (hw (Fin.cons false σ)) (hw (Fin.cons true σ))
      have p := hX.midpointSpace.p1 (F (w (Fin.cons false σ))) (F (w (Fin.cons true σ))) y
      change _ ≤ _ - dist _ _ ^ 2 / 4 at p
      rw [show hX.midpointSpace.mid _ _ = hX.mid _ _ from rfl, hm,
        hF _ _ (hw _) (hw _)] at p
      simp only [halve]
      linarith
    have ih' := ih (halve w) hv y
    rw [sum_cube_succ (fun τ => esq (w τ) (cen w)), sum_cube_succ (fun τ => dist y (F (w τ)) ^ 2)]
    simp only [esq_par, ← cen_halve w]
    calc ∑ σ, (2 * esq (halve w σ) (cen (halve w)) +
            esq (w (Fin.cons false σ)) (w (Fin.cons true σ)) / 2)
        = 2 * ∑ σ, esq (halve w σ) (cen (halve w)) +
            ∑ σ, esq (w (Fin.cons false σ)) (w (Fin.cons true σ)) / 2 := by
          rw [Finset.sum_add_distrib, Finset.mul_sum]
      _ ≤ 2 * ∑ σ, dist y (F (halve w σ)) ^ 2 +
            ∑ σ, esq (w (Fin.cons false σ)) (w (Fin.cons true σ)) / 2 := by gcongr
      _ = ∑ σ, (2 * dist y (F (halve w σ)) ^ 2 +
            esq (w (Fin.cons false σ)) (w (Fin.cons true σ)) / 2) := by
          rw [Finset.sum_add_distrib, Finset.mul_sum]
      _ ≤ _ := Finset.sum_le_sum fun σ _ => step σ

end CAT0

/-! ### The weight-one simplex of `Q_ℓ` -/

/-- The vertex `e_j` of `Q_ℓ`. -/
def evert (j : Fin ℓ) : Fin ℓ → Bool := fun i => decide (i = j)

theorem hamming_evert {i j : Fin ℓ} (h : i ≠ j) : hamming (evert i) (evert j) = 2 := by
  unfold hamming
  rw [show (Finset.univ.filter fun t => evert i t ≠ evert j t) = {i, j} by
    ext t; simp only [evert, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert,
      Finset.mem_singleton, ne_eq, decide_eq_decide]
    constructor
    · intro ht; by_contra hc; push_neg at hc; exact ht ⟨fun h' => absurd h' hc.1,
        fun h' => absurd h' hc.2⟩
    · rintro (rfl | rfl) <;> simp [h, Ne.symm h]]
  exact Finset.card_pair h

theorem esq_evert_const (j : Fin ℓ) (c : ℝ) :
    esq (ind (evert j)) (fun _ => c) = 1 - 2 * c + ℓ * c ^ 2 := by
  have : ∀ i, (ind (evert j) i - c) ^ 2 = (if i = j then 1 - 2 * c else 0) + c ^ 2 := fun i => by
    by_cases h : i = j <;> simp [ind, evert, h] <;> ring
  simp only [esq, this, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_univ, if_true,
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]

/-- **The Jung step for `ℓ = 2^k ≥ n + 2`.** -/
theorem noCube_pow {n k ℓ : ℕ} (hℓdef : ℓ = 2 ^ k) (hk : n + 2 ≤ ℓ) : NoCube.{u} n ℓ := by
  classical
  intro X _ hX hJ g hg
  have hℓpos : (0 : ℝ) < ℓ := by rw [hℓdef]; push_cast; positivity
  have hℓR : (ℓ : ℝ) = 2 ^ k := by rw [hℓdef]; push_cast; ring
  obtain ⟨F, hFv, hF⟩ := hX.cube_fill g hg
  let π : (Fin k → Bool) ≃ Fin ℓ := Fintype.equivFinOfCardEq (by simp [hℓdef])
  let w : (Fin k → Bool) → Fin ℓ → ℝ := fun x => ind (evert (π x))
  have hw : ∀ x i, w x i ∈ Icc (0 : ℝ) 1 := fun x => ind_mem _
  -- the centroid is constant `1/ℓ`, so the variance sum is `ℓ − 1`
  have hcen : cen w = fun _ => (1 : ℝ) / ℓ := by
    funext i
    simp only [cen, w, ind, evert]
    rw [π.sum_comp (fun j => if decide (i = j) = true then (1 : ℝ) else 0)]
    simp [hℓR]
  have hvar : ∑ x, esq (w x) (cen w) = ℓ - 1 := by
    simp only [hcen, w, esq_evert_const, Finset.sum_const, Finset.card_univ,
      Fintype.card_fun, Fintype.card_bool, Fintype.card_fin, nsmul_eq_mul]
    push_cast
    rw [← hℓR]; field_simp; ring
  -- the Jung bound at the simplex
  set δ : ℝ := ((ℓ - 1) / ℓ - n / (n + 1)) / 2
  have hn1 : (n : ℝ) + 2 ≤ ℓ := by exact_mod_cast hk
  have hlt : (n : ℝ) / (n + 1) < (ℓ - 1) / ℓ := by
    rw [div_lt_div_iff₀ (by positivity) hℓpos]; nlinarith
  have hδ : 0 < δ := by
    simp only [δ]; linarith [hlt]
  obtain ⟨y, hy⟩ := hJ (Finset.univ.image fun j => g (evert j)) 2 (by
    simp only [Finset.mem_image, Finset.mem_univ, true_and]
    rintro _ ⟨i, rfl⟩ _ ⟨j, rfl⟩
    rcases eq_or_ne i j with rfl | h
    · simp
    · rw [hg, hamming_evert h]; norm_num) δ hδ
  have hyb : ∀ x, dist y (F (w x)) ^ 2 ≤ n / (n + 1) + δ := fun x => by
    have := hy _ (Finset.mem_image_of_mem _ (Finset.mem_univ (π x)))
    simp only [w, hFv]
    convert this using 2
    simp only [jungSq]; field_simp
  have hsum := (hX.dyadic_var hF k w hw y).trans
    (Finset.sum_le_sum fun x _ => hyb x)
  rw [hvar, Finset.sum_const, Finset.card_univ, Fintype.card_fun, Fintype.card_bool,
    Fintype.card_fin, nsmul_eq_mul] at hsum
  push_cast at hsum
  rw [← hℓR] at hsum
  -- `ℓ − 1 ≤ ℓ (n/(n+1) + δ)` contradicts the choice of `δ`
  have : (ℓ : ℝ) * ((ℓ - 1) / ℓ) = ℓ - 1 := by field_simp
  have key : (ℓ : ℝ) * (n / (n + 1)) < ℓ - 1 := by
    rw [← this]; exact mul_lt_mul_of_pos_left hlt hℓpos
  have e : (ℓ : ℝ) * (n / (n + 1) + δ) = (ℓ * (n / (n + 1)) + ℓ * ((ℓ - 1) / ℓ)) / 2 := by
    simp only [δ]; ring
  rw [e, this] at hsum
  linarith

theorem noCube_exists (n : ℕ) : NoCube.{u} n (2 ^ (n + 1)) :=
  noCube_pow rfl (by
    have := Nat.lt_two_pow_self (n := n + 1)
    omega)

/-- **Corollary B, Jung form, every `n`.** One sequence of bounded-degree graphs is an
expander sequence, with one constant, for every complete CAT(0) space with the
`n`-dimensional Jung bound. -/
theorem jungCn (n : ℕ) : IsExpanderSeq (JungCAT0.{u} n) :=
  jungCn_of_noCube (noCube_exists n)

/-- **[Esk22, Q5] on the `n`-dimensional Jung class, every `n`**, in [Esk22]'s definitions. -/
theorem jungCn_esk (n : ℕ) : ∃ (b : ℕ) (N : ℕ → ℕ) (Γ : ∀ k, RegGraph (N k) b) (γ : ℝ),
    0 < b ∧ Tendsto N atTop atTop ∧ ∀ (X : Type u) [MetricSpace X], EskCAT0 X →
      JungBound n X → ∀ k (x : Fin (N k) → X),
        ∑ i, ∑ j, (1 / N k : ℝ) * (1 / N k) * dist (x i) (x j) ^ 2 ≤
          γ * ∑ i, ∑ j, (1 / N k : ℝ) * (Γ k).M i j * dist (x i) (x j) ^ 2 := by
  obtain ⟨b, N, Γ, γ, hb, hN, h⟩ := jungCn.{u} n
  refine ⟨b, N, Γ, γ, hb, hN, fun X _ hE hJ k x => ?_⟩
  obtain ⟨hX, hC⟩ := eskCAT0_iff.1 hE
  rcases Nat.eq_zero_or_pos (N k) with h0 | h0
  · simp [h0] at x ⊢
  haveI : Nonempty (Fin (N k)) := ⟨⟨0, h0⟩⟩
  have := (hasBound_iff_esk (Γ k).M X γ).1 (h k X ⟨hX, hC, hJ⟩) x
  simpa [Fintype.card_fin] using this

end C2Core
