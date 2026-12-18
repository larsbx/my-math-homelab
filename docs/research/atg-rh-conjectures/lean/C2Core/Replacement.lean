/-
# C2-NOTE Lemma 5.2: the replacement step, its bound

Ports are `V × W` (cloud `u`, port `q`); `m = |W|`. Given `H` on `W` with bound `β ≥ 1`,
`S` on `V` with bound `κ ≥ 0`, and an involution `μ` of the ports that *realises* `S`
(`m · S_{uv}` ports of cloud `u` are sent into cloud `v`), the matrix

  `repl H μ = ½ (I ⊗ H) + ½ P_μ`

is symmetric stochastic (`repl_symmStoch`) and has bound `(12 + 36κ) β` on any complete
CAT(0) space (`CAT0.repl_bound`). With Lemma 5.1's `κ = max{12, 48γ/t}` this is at most the
note's `C₁ β (1 + C₀ (1 + γ/t))`, `C₀ = 48`, `C₁ = 54` (`CAT0.repl_bound_note`).

Proof as in the note, with `y_u` the barycentre of cloud `u` and `V₀ = ∑_p d(x_p, y_{p.1})²`:
* `V₀ ≤ β I_in` by minimisation and the bound of `H` (`CAT0.cloud_le`): linear in `β`;
* `∑ S_{uv} d(y_u, y_v)² ≤ (3/m)(2V₀ + I_match)`, by reindexing through `μ` (`realises_sum`)
  and three segments;
* `∑ d(x_p, x_{p'})² ≤ 3 (2 N V₀ + m² ∑ d(y_u, y_{u'})²)`, by three segments.
-/
import C2Core.Cesaro

namespace C2Core

open Finset Matrix

variable {V W : Type*} [Fintype V] [DecidableEq V] [Fintype W] [DecidableEq W]
  {X : Type*} [MetricSpace X]

/-- `I ⊗ H` on the ports. -/
def inner (H : Matrix W W ℝ) : Matrix (V × W) (V × W) ℝ :=
  fun p p' => if p.1 = p'.1 then H p.2 p'.2 else 0

/-- The permutation matrix of `μ`. -/
def permM (μ : V × W ≃ V × W) : Matrix (V × W) (V × W) ℝ :=
  fun p p' => if μ p = p' then 1 else 0

/-- `½ (I ⊗ H) + ½ P_μ`. -/
noncomputable def repl (H : Matrix W W ℝ) (μ : V × W ≃ V × W) : Matrix (V × W) (V × W) ℝ :=
  fun p p' => (inner H p p' + permM μ p p') / 2

/-- `μ` realises `S`: `m S_{uv}` ports of cloud `u` go into cloud `v`. -/
def Realises (μ : V × W ≃ V × W) (S : Matrix V V ℝ) : Prop :=
  ∀ u v, ((univ.filter fun q => (μ (u, q)).1 = v).card : ℝ) = Fintype.card W * S u v

theorem repl_symmStoch {H : Matrix W W ℝ} (hH : IsSymmStoch H) {μ : V × W ≃ V × W}
    (hμ : ∀ p, μ (μ p) = p) : IsSymmStoch (repl H μ) where
  nonneg p p' := by
    unfold repl inner permM
    have := hH.nonneg p.2 p'.2
    split_ifs <;> linarith
  symm p p' := by
    unfold repl inner permM
    have hiff : μ p = p' ↔ μ p' = p :=
      ⟨fun h => by rw [← h, hμ], fun h => by rw [← h, hμ]⟩
    simp only [eq_comm (a := p.1), hH.symm p.2 p'.2, hiff]
  row p := by
    unfold repl inner permM
    rw [← sum_div, sum_add_distrib, Fintype.sum_prod_type, sum_ite_eq univ (μ p) (fun _ => (1 : ℝ))]
    simp only [sum_ite_irrel, sum_const_zero, mem_univ, if_true]
    rw [Finset.sum_eq_single p.1 (fun u _ hu => by simp [Ne.symm hu]) (by simp)]
    simp [hH.row]

omit [DecidableEq W] in
/-- Reindexing through `μ`: `∑_v S_{uv} f(v) = m⁻¹ ∑_q f((μ (u, q)).1)`. -/
theorem realises_sum {μ : V × W ≃ V × W} {S : Matrix V V ℝ} (hμ : Realises μ S) (hW : 0 < Fintype.card W)
    (u : V) (f : V → ℝ) :
    ∑ v, S u v * f v = (1 / Fintype.card W) * ∑ q, f (μ (u, q)).1 := by
  have hm : (Fintype.card W : ℝ) ≠ 0 := Nat.cast_ne_zero.2 hW.ne'
  rw [← sum_fiberwise (s := univ) (g := fun q => (μ (u, q)).1) (f := fun q => f (μ (u, q)).1)]
  rw [mul_sum]
  refine sum_congr rfl fun v _ => ?_
  rw [sum_congr rfl fun q hq => by rw [(mem_filter.1 hq).2], sum_const, nsmul_eq_mul, hμ u v]
  field_simp


/-! ### The port involution -/

section Ports

variable (N : V → V → ℕ) (hN : ∀ u v, N u v = N v u)

/-- Swap the parts `(u, v, k) ↦ (v, u, k)`. -/
def swapParts : (Σ u, Σ v, Fin (N u v)) → Σ u, Σ v, Fin (N u v) :=
  fun x => ⟨x.2.1, x.1, Fin.cast (hN _ _) x.2.2⟩

omit [Fintype V] [DecidableEq V] in
theorem swapParts_invol : Function.Involutive (swapParts N hN) := fun _ => rfl

include hN in
omit [DecidableEq W] in
/-- **The port involution** [R5, §11.1.3]: if `N` is symmetric with row sums `|W|`, some
involution of the ports sends exactly `N u v` ports of cloud `u` into cloud `v`. -/
theorem exists_port_involution (hrow : ∀ u, ∑ v, N u v = Fintype.card W) :
    ∃ μ : V × W ≃ V × W, (∀ p, μ (μ p) = p) ∧
      ∀ u v, (univ.filter fun q => (μ (u, q)).1 = v).card = N u v := by
  classical
  let e : ∀ u, W ≃ Σ v, Fin (N u v) := fun u =>
    Fintype.equivOfCardEq (by simp [Fintype.card_sigma, hrow u])
  let E : V × W ≃ Σ u, Σ v, Fin (N u v) :=
    (Equiv.sigmaEquivProd V W).symm.trans (Equiv.sigmaCongrRight e)
  let σ := (swapParts_invol N hN).toPerm
  refine ⟨(E.trans σ).trans E.symm, fun p => by
    simp only [Equiv.trans_apply, σ, Function.Involutive.coe_toPerm]
    rw [Equiv.apply_symm_apply, swapParts_invol N hN, Equiv.symm_apply_apply], fun u v => ?_⟩
  have h1 : ∀ q, ((E.trans σ).trans E.symm (u, q)).1 = (e u q).1 := fun q => rfl
  simp only [h1]
  -- count through `e u`
  rw [card_filter, ← (e u).symm.sum_comp]
  simp only [Equiv.apply_symm_apply, Fintype.sum_sigma]
  rw [sum_eq_single v (fun v' _ hv' => by simp [hv']) (by simp)]
  simp

include hN in
omit [DecidableEq W] in
/-- If `|W| · S = N` entrywise, the port involution realises `S`. -/
theorem exists_realising {S : Matrix V V ℝ} (hS : ∀ u v, (Fintype.card W : ℝ) * S u v = N u v)
    (hrow : ∀ u, ∑ v, N u v = Fintype.card W) :
    ∃ μ : V × W ≃ V × W, (∀ p, μ (μ p) = p) ∧ Realises μ S := by
  classical
  obtain ⟨μ, hμ, hc⟩ := exists_port_involution N hN hrow
  refine ⟨μ, hμ, fun u v => ?_⟩
  rw [hS u v]
  convert congrArg (fun k : ℕ => (k : ℝ)) (hc u v)

end Ports

namespace CAT0

variable (hX : CAT0 X) [CompleteSpace X]

omit [DecidableEq W] in
/-- Uniform weights on a nonempty `W`. -/
theorem unif_prob (hW : 0 < Fintype.card W) : IsProb (fun _ : W => (1 / Fintype.card W : ℝ)) :=
  ⟨fun _ => by positivity, by
    rw [sum_const, card_univ, nsmul_eq_mul]; field_simp⟩

omit [DecidableEq W] in
/-- **Minimisation**: `∑_q d(x_q, y)² ≤ β ∑ H_{qq'} d(x_q, x_{q'})²` for the barycentre `y`. -/
theorem cloud_le (hW : 0 < Fintype.card W) {H : Matrix W W ℝ} {β : ℝ} (hHb : HasBound H X β)
    (xu : W → X) :
    ∑ q, dist (xu q) (hX.bary (unif_prob hW) xu) ^ 2 ≤
      β * ∑ q, ∑ q', H q q' * dist (xu q) (xu q') ^ 2 := by
  set m : ℝ := (Fintype.card W : ℝ) with hmdef
  have hm : 0 < m := Nat.cast_pos.2 hW
  set y := hX.bary (unif_prob hW) xu
  have hmin : ∀ z, Fw (fun _ : W => 1 / m) xu y ≤ Fw (fun _ : W => 1 / m) xu z :=
    (hX.exists_min (unif_prob hW) xu).choose_spec
  have h1 : ∀ q', ∑ q, dist (xu q) y ^ 2 ≤ ∑ q, dist (xu q') (xu q) ^ 2 := fun q' => by
    have := hmin (xu q')
    simp only [Fw, ← mul_sum] at this
    simp only [dist_comm (xu _) y]
    exact le_of_mul_le_mul_left this (by positivity)
  have h2 : m * ∑ q, dist (xu q) y ^ 2 ≤ ∑ q', ∑ q, dist (xu q') (xu q) ^ 2 := by
    have := sum_le_sum fun q' (_ : q' ∈ univ) => h1 q'
    rwa [sum_const, card_univ, nsmul_eq_mul] at this
  have h3 := hHb xu
  simp only [varE, energy, ← hmdef] at h3
  rw [div_le_iff₀ (by positivity)] at h3
  have e : β * ((∑ q, ∑ q', H q q' * dist (xu q) (xu q') ^ 2) / m) * m ^ 2 =
      m * (β * ∑ q, ∑ q', H q q' * dist (xu q) (xu q') ^ 2) := by field_simp
  rw [e] at h3
  exact le_of_mul_le_mul_left (h2.trans h3) hm

include hX in
/-- **The bound of the replacement step** (Lemma 5.2, analytic part). -/
theorem repl_bound (hW : 0 < Fintype.card W) {H : Matrix W W ℝ} {β : ℝ} (hβ : 1 ≤ β)
    (hHb : HasBound H X β) {S : Matrix V V ℝ} {κ : ℝ} (hκ : 0 ≤ κ) (hSb : HasBound S X κ)
    (hS : ∀ u v, 0 ≤ S u v) {μ : V × W ≃ V × W} (hμ : Realises μ S) :
    HasBound (repl H μ) X ((12 + 36 * κ) * β) := by
  intro x
  set m : ℝ := (Fintype.card W : ℝ) with hmdef
  have hm : 0 < m := Nat.cast_pos.2 hW
  rcases (Nat.cast_nonneg (Fintype.card V) : (0 : ℝ) ≤ _).eq_or_lt with hn0 | hn
  · have hV : Fintype.card V = 0 := by exact_mod_cast hn0.symm
    have : Fintype.card (V × W) = 0 := by rw [Fintype.card_prod, hV, zero_mul]
    simp [varE, energy, this]
  set n : ℝ := (Fintype.card V : ℝ) with hndef
  have hN : (Fintype.card (V × W) : ℝ) = n * m := by rw [Fintype.card_prod]; push_cast; rfl
  -- barycentres of the clouds
  let y : V → X := fun u => hX.bary (unif_prob hW) fun q => x (u, q)
  set V0 := ∑ p : V × W, dist (x p) (y p.1) ^ 2 with hV0
  set Iin := ∑ u, ∑ q, ∑ q', H q q' * dist (x (u, q)) (x (u, q')) ^ 2 with hIin
  set Im := ∑ p, dist (x p) (x (μ p)) ^ 2 with hIm
  set Y := ∑ u, ∑ u', dist (y u) (y u') ^ 2 with hY
  have hV0' : 0 ≤ V0 := sum_nonneg fun _ _ => sq_nonneg _
  have hIm' : 0 ≤ Im := sum_nonneg fun _ _ => sq_nonneg _
  -- (a) `V₀ ≤ β I_in`
  have ha : V0 ≤ β * Iin := by
    rw [hV0, Fintype.sum_prod_type, hIin, mul_sum]
    exact sum_le_sum fun u _ => hX.cloud_le hW hHb fun q => x (u, q)
  -- (b) `∑ S d(y)² ≤ (3/m)(2V₀ + I_m)`
  have hb : ∑ u, ∑ v, S u v * dist (y u) (y v) ^ 2 ≤ 3 / m * (2 * V0 + Im) := by
    simp_rw [realises_sum hμ hW]
    rw [← mul_sum, ← Fintype.sum_prod_type' (f := fun u q => dist (y u) (y (μ (u, q)).1) ^ 2)]
    have hμV : ∑ p, dist (x (μ p)) (y (μ p).1) ^ 2 = V0 :=
      Equiv.sum_comp μ fun p => dist (x p) (y p.1) ^ 2
    have h3 : ∑ p : V × W, dist (y p.1) (y (μ p).1) ^ 2 ≤ 3 * (2 * V0 + Im) := by
      calc ∑ p : V × W, dist (y p.1) (y (μ p).1) ^ 2
          ≤ ∑ p, 3 * (dist (x p) (y p.1) ^ 2 + dist (x p) (x (μ p)) ^ 2 +
              dist (x (μ p)) (y (μ p).1) ^ 2) := sum_le_sum fun p _ => by
            have := sq_tri3 (y p.1) (x p) (x (μ p)) (y (μ p).1)
            rw [dist_comm (y p.1) (x p)] at this; exact this
        _ = 3 * (2 * V0 + Im) := by
            rw [← mul_sum, sum_add_distrib, sum_add_distrib, hμV]; ring
    calc 1 / m * ∑ p : V × W, dist (y p.1) (y (μ p).1) ^ 2 ≤ 1 / m * (3 * (2 * V0 + Im)) :=
          mul_le_mul_of_nonneg_left h3 (by positivity)
      _ = 3 / m * (2 * V0 + Im) := by ring
  -- (c) three segments for `𝒱(x)`
  have hc : ∑ p : V × W, ∑ p' : V × W, dist (x p) (x p') ^ 2 ≤
      3 * (2 * (n * m) * V0 + m ^ 2 * Y) := by
    have hyy : ∑ p : V × W, ∑ p' : V × W, dist (y p.1) (y p'.1) ^ 2 = m ^ 2 * Y := by
      simp only [Fintype.sum_prod_type, sum_const, card_univ, nsmul_eq_mul, ← hmdef, hY,
        mul_sum]
      refine sum_congr rfl fun u _ => sum_congr rfl fun u' _ => by ring
    calc ∑ p : V × W, ∑ p' : V × W, dist (x p) (x p') ^ 2
        ≤ ∑ p : V × W, ∑ p' : V × W, (3 * dist (x p) (y p.1) ^ 2 +
            3 * dist (y p.1) (y p'.1) ^ 2 + 3 * dist (x p') (y p'.1) ^ 2) :=
          sum_le_sum fun p _ => sum_le_sum fun p' _ => by
            have := sq_tri3 (x p) (y p.1) (y p'.1) (x p')
            rw [dist_comm (y p'.1) (x p')] at this; linarith
      _ = 3 * (2 * (n * m) * V0 + m ^ 2 * Y) := by
          simp only [sum_add_distrib, sum_const, card_univ, nsmul_eq_mul, ← mul_sum, ← hyy,
            ← hV0, hN]
          ring
  -- (d) the bound of `S` at `y`
  have hd : Y ≤ κ * n * ∑ u, ∑ v, S u v * dist (y u) (y v) ^ 2 := by
    have h := hSb y
    simp only [varE, energy, ← hndef] at h
    rw [div_le_iff₀ (by positivity)] at h
    calc Y ≤ _ := h
      _ = _ := by field_simp
  -- the energy of `repl`
  have hZ : ∑ p, ∑ p', repl H μ p p' * dist (x p) (x p') ^ 2 = (Iin + Im) / 2 := by
    have e1 : ∑ p : V × W, ∑ p' : V × W, inner H p p' * dist (x p) (x p') ^ 2 = Iin := by
      simp only [inner, ite_mul, zero_mul, Fintype.sum_prod_type, sum_ite_irrel, sum_const_zero]
      refine sum_congr rfl fun u _ => sum_congr rfl fun q _ => ?_
      rw [sum_ite_eq]; simp
    have e2 : ∑ p : V × W, ∑ p' : V × W, permM μ p p' * dist (x p) (x p') ^ 2 = Im := by
      simp only [permM, ite_mul, one_mul, zero_mul, sum_ite_eq, mem_univ, if_true]
      rfl
    simp only [repl, add_div, add_mul, sum_add_distrib, div_mul_eq_mul_div, ← sum_div, e1, e2]
  -- assemble
  have hSy0 : 0 ≤ ∑ u, ∑ v, S u v * dist (y u) (y v) ^ 2 :=
    sum_nonneg fun u _ => sum_nonneg fun v _ => mul_nonneg (hS u v) (sq_nonneg _)
  have htot : ∑ p : V × W, ∑ p' : V × W, dist (x p) (x p') ^ 2 ≤
      n * m * ((6 + 18 * κ) * V0 + 9 * κ * Im) := by
    have h1 : m ^ 2 * Y ≤ m ^ 2 * (κ * n * (3 / m * (2 * V0 + Im))) :=
      mul_le_mul_of_nonneg_left (hd.trans (mul_le_mul_of_nonneg_left hb (by positivity)))
        (by positivity)
    have e : m ^ 2 * (κ * n * (3 / m * (2 * V0 + Im))) = 3 * κ * n * m * (2 * V0 + Im) := by
      field_simp
    rw [e] at h1
    calc _ ≤ 3 * (2 * (n * m) * V0 + m ^ 2 * Y) := hc
      _ ≤ 3 * (2 * (n * m) * V0 + 3 * κ * n * m * (2 * V0 + Im)) := by linarith
      _ = _ := by ring
  have hfin : ∑ p : V × W, ∑ p' : V × W, dist (x p) (x p') ^ 2 ≤
      n * m * ((12 + 36 * κ) * β * ((Iin + Im) / 2)) := by
    refine htot.trans (mul_le_mul_of_nonneg_left ?_ (by positivity))
    have hIin0 : 0 ≤ Iin := by
      by_contra h
      push_neg at h
      nlinarith [mul_neg_of_pos_of_neg (by linarith : (0 : ℝ) < β) h]
    have h1 := mul_le_mul_of_nonneg_left ha (by positivity : (0 : ℝ) ≤ 6 + 18 * κ)
    have h2 := mul_nonneg (show 0 ≤ (6 + 18 * κ) * β - 9 * κ by nlinarith) hIm'
    nlinarith
  simp only [varE, energy, hZ, hN]
  rw [div_le_iff₀ (by positivity)]
  calc _ ≤ _ := hfin
    _ = _ := by field_simp

/-- Lemma 5.2's bound in the note's form: with `κ ≤ 48 (1 + γ/t)` (Lemma 5.1), the bound is at
most `C₁ β (1 + C₀ (1 + γ/t))`, `C₀ = 48`, `C₁ = 54`. -/
theorem repl_bound_note {β κ γ t : ℝ} (hβ : 1 ≤ β) (hγ : 0 ≤ γ) (ht : 0 < t)
    (hκγ : κ ≤ max 12 (48 * γ / t)) :
    (12 + 36 * κ) * β ≤ 54 * β * (1 + 48 * (1 + γ / t)) := by
  have hg : 0 ≤ γ / t := by positivity
  have h1 : κ ≤ 48 * (1 + γ / t) :=
    hκγ.trans (max_le (by linarith) (by rw [mul_div_assoc]; linarith))
  nlinarith

end CAT0

end C2Core
