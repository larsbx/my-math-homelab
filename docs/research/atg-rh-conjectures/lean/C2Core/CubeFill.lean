/-
# R5 §4.4: filling the cube

An isometric `Qₙ` in a CAT(0) space (squared distance = Hamming distance) extends to an
isometric solid cube `[0, 1]ⁿ` (`CAT0.cube_fill`). Following R5, the cube is filled one
coordinate at a time: at stage `k` the map is isometric on points whose first `k`
coordinates lie in `[0, 1]` and whose others lie in `{0, 1}`. Filling coordinate `k`
along geodesics (`CAT0.fill`) keeps it isometric, since any two filled segments have the
corners of a Euclidean rectangle as endpoints (`CAT0.rectangle`). With Lemmas 3.2–3.3
this gives C₂'s isometric solid `[0, 1]³` (`cube_4_3_fill`).
-/
import C2Core.Fill
import C2Core.Lemma33

namespace C2Core

open Set Function

variable {X : Type*} [MetricSpace X] {n : ℕ}

/-- Squared Euclidean distance on `ℝⁿ`. -/
def esq (u v : Fin n → ℝ) : ℝ := ∑ i, (u i - v i) ^ 2

theorem esq_nonneg (u v : Fin n → ℝ) : 0 ≤ esq u v :=
  Finset.sum_nonneg fun _ _ => sq_nonneg _

theorem esq_self (u : Fin n → ℝ) : esq u u = 0 := by simp [esq]

/-- Changing coordinate `k` changes one summand. -/
theorem esq_update (u v : Fin n → ℝ) (k : Fin n) (c c' : ℝ) :
    esq (update u k c) (update v k c') = esq u v - (u k - v k) ^ 2 + (c - c') ^ 2 := by
  have h1 := Finset.add_sum_erase Finset.univ
    (fun i => (update u k c i - update v k c' i) ^ 2) (Finset.mem_univ k)
  have h2 := Finset.add_sum_erase Finset.univ (fun i => (u i - v i) ^ 2) (Finset.mem_univ k)
  have h3 : ∑ i ∈ Finset.univ.erase k, (update u k c i - update v k c' i) ^ 2 =
      ∑ i ∈ Finset.univ.erase k, (u i - v i) ^ 2 :=
    Finset.sum_congr rfl fun i hi => by
      rw [update_of_ne (Finset.ne_of_mem_erase hi), update_of_ne (Finset.ne_of_mem_erase hi)]
  simp only [update_self] at h1
  unfold esq
  linarith

/-- The vertex `σ ∈ {0, 1}ⁿ` as a point of `ℝⁿ`. -/
def ind (σ : Fin n → Bool) : Fin n → ℝ := fun i => if σ i then 1 else 0

theorem esq_ind (σ τ : Fin n → Bool) : esq (ind σ) (ind τ) = hamming σ τ := by
  simp only [esq, ind, hamming, Finset.card_filter]
  push_cast
  refine Finset.sum_congr rfl fun i _ => ?_
  cases σ i <;> cases τ i <;> norm_num

/-- Stage `k` of the filling: coordinates below `k` in `[0, 1]`, the rest in `{0, 1}`. -/
def Stage (n k : ℕ) (u : Fin n → ℝ) : Prop :=
  ∀ i : Fin n, (i.val < k → u i ∈ Icc (0 : ℝ) 1) ∧ (k ≤ i.val → u i = 0 ∨ u i = 1)

theorem Stage.mono {k k' : ℕ} {u : Fin n → ℝ} (h : Stage n k u) (hk : k ≤ k')
    (h0 : Stage n 0 u) : Stage n k' u := fun i =>
  ⟨fun _ => (h0 i).2 (Nat.zero_le _) |>.elim (fun e => by rw [e]; simp)
      (fun e => by rw [e]; simp),
    fun hi => (h i).2 (hk.trans hi)⟩

theorem Stage.update {k : ℕ} (hk : k < n) {u : Fin n → ℝ} (h : Stage n (k + 1) u) {c : ℝ}
    (hc : c = 0 ∨ c = 1) : Stage n k (update u ⟨k, hk⟩ c) := fun i => by
  by_cases hi : i = ⟨k, hk⟩
  · subst hi; simp only [update_self]; exact ⟨fun h => absurd h (lt_irrefl _), fun _ => hc⟩
  · rw [update_of_ne hi]
    have hne : i.val ≠ k := fun e => hi (Fin.ext e)
    exact ⟨fun h' => (h i).1 (by omega), fun h' => (h i).2 (by omega)⟩

theorem Stage.mem {k : ℕ} (hk : k < n) {u : Fin n → ℝ} (h : Stage n (k + 1) u) :
    u ⟨k, hk⟩ ∈ Icc (0 : ℝ) 1 :=
  (h _).1 (Nat.lt_succ_self k)

theorem update_self_eq {u : Fin n → ℝ} {k : Fin n} {c : ℝ} (h : u k = c) : update u k c = u := by
  rw [← h, update_eq_self]

namespace CAT0

variable (hX : CAT0 X)
include hX

/-- Fill coordinate `k` of `F`: the geodesic from `F u[k:=0]` to `F u[k:=1]`, at time `u k`. -/
noncomputable def fill (k : Fin n) (F : (Fin n → ℝ) → X) (u : Fin n → ℝ) : X :=
  (hX.geod (F (update u k 0)) (F (update u k 1))).choose (u k)

/-- Filling keeps `F` on points whose coordinate `k` is `0` or `1`. -/
theorem fill_eq (k : Fin n) (F : (Fin n → ℝ) → X) {u : Fin n → ℝ} (hu : u k = 0 ∨ u k = 1)
    (h01 : dist (F (update u k 0)) (F (update u k 1)) = 1) : hX.fill k F u = F u := by
  have hγ := (hX.geod (F (update u k 0)) (F (update u k 1))).choose_spec
  unfold fill
  rcases hu with hu | hu
  · rw [hu, hγ.1, update_self_eq hu]
  · have h1 := hγ.2.1
    rw [h01] at h1
    rw [hu, h1, update_self_eq hu]

/-- Filling coordinate `k` keeps an isometry isometric: the rectangle step. -/
theorem fill_iso (k : Fin n) (F : (Fin n → ℝ) → X) (S : Set (Fin n → ℝ))
    (hF : ∀ u ∈ S, ∀ v ∈ S, dist (F u) (F v) ^ 2 = esq u v) {u v : Fin n → ℝ}
    (hu0 : update u k 0 ∈ S) (hu1 : update u k 1 ∈ S) (hv0 : update v k 0 ∈ S)
    (hv1 : update v k 1 ∈ S) (hu : u k ∈ Icc (0 : ℝ) 1) (hv : v k ∈ Icc (0 : ℝ) 1) :
    dist (hX.fill k F u) (hX.fill k F v) ^ 2 = esq u v := by
  set e := esq u v - (u k - v k) ^ 2
  have side : ∀ w ∈ S, ∀ w' ∈ S, esq w w' = 1 → dist (F w) (F w') = 1 := fun w hw w' hw' h =>
    eq_of_sq_eq dist_nonneg zero_le_one (by rw [hF w hw w' hw', h]; norm_num)
  have uu := esq_update u u k 0 1
  have vv := esq_update v v k 0 1
  rw [esq_self] at uu vv
  have hAB := side _ hu0 _ hu1 (by rw [uu]; ring)
  have hDC := side _ hv0 _ hv1 (by rw [vv]; ring)
  have hAD := hF _ hu0 _ hv0
  have hBC := hF _ hu1 _ hv1
  have hAC := hF _ hu0 _ hv1
  have hBD := hF _ hu1 _ hv0
  rw [esq_update] at hAD hBC hAC hBD
  have hR : IsRect (F (update u k 0)) (F (update u k 1)) (F (update v k 1)) (F (update v k 0))
      1 (dist (F (update u k 0)) (F (update v k 0))) :=
    { pos := one_pos
      hb := dist_nonneg
      ab := hAB
      bc := eq_of_sq_eq dist_nonneg dist_nonneg (by rw [hBC, hAD]; ring)
      cd := by rw [dist_comm, hDC]
      da := dist_comm _ _
      ac := by rw [hAC, hAD]; ring
      bd := by rw [hBD, hAD]; ring }
  have := hX.rectangle hR (hX.geod _ _).choose_spec
    ((hX.geod (F (update v k 0)) (F (update v k 1))).choose_spec)
    (u k) hu.1 hu.2 (v k) hv.1 hv.2
  unfold fill
  rw [this, hAD]
  ring

/-- **Cube filling** [R5, §4.4]: an isometric `Qₙ` spans an isometric solid `[0, 1]ⁿ`. -/
theorem cube_fill (g : (Fin n → Bool) → X)
    (hg : ∀ σ τ, dist (g σ) (g τ) ^ 2 = hamming σ τ) :
    ∃ F : (Fin n → ℝ) → X, (∀ σ, F (ind σ) = g σ) ∧
      ∀ u v, (∀ i, u i ∈ Icc (0 : ℝ) 1) → (∀ i, v i ∈ Icc (0 : ℝ) 1) →
        dist (F u) (F v) ^ 2 = esq u v := by
  let F₀ : (Fin n → ℝ) → X := fun u => g fun i => decide (u i = 1)
  have hvert : ∀ u, Stage n 0 u → ind (fun i => decide (u i = 1)) = u := fun u h =>
    funext fun i => by
      rcases (h i).2 (Nat.zero_le _) with e | e <;> simp [ind, e]
  -- the induction over stages
  have key : ∀ k, k ≤ n → ∃ F : (Fin n → ℝ) → X, (∀ u, Stage n 0 u → F u = F₀ u) ∧
      ∀ u v, Stage n k u → Stage n k v → dist (F u) (F v) ^ 2 = esq u v := by
    intro k
    induction k with
    | zero =>
      refine fun _ => ⟨F₀, fun _ _ => rfl, fun u v hu hv => ?_⟩
      rw [hg, ← esq_ind, hvert u hu, hvert v hv]
    | succ k ih =>
      intro hk
      obtain ⟨F, hF0, hF⟩ := ih (Nat.le_of_succ_le hk)
      have hk' : k < n := hk
      set K : Fin n := ⟨k, hk'⟩
      refine ⟨hX.fill K F, fun u hu => ?_, fun u v hu hv => ?_⟩
      · have hu' := hu.mono (Nat.zero_le (k + 1)) hu
        have e0 := hu'.update hk' (Or.inl rfl)
        have e1 := hu'.update hk' (Or.inr rfl)
        rw [hX.fill_eq K F ((hu K).2 (Nat.zero_le _)) (eq_of_sq_eq dist_nonneg zero_le_one
          (by rw [hF _ _ e0 e1, esq_update, esq_self]; ring)), hF0 u hu]
      · exact hX.fill_iso K F (Stage n k) (fun u hu v hv => hF u v hu hv)
          (hu.update hk' (Or.inl rfl)) (hu.update hk' (Or.inr rfl))
          (hv.update hk' (Or.inl rfl)) (hv.update hk' (Or.inr rfl))
          (hu.mem hk') (hv.mem hk')
  obtain ⟨F, hF0, hF⟩ := key n le_rfl
  have hs : ∀ u : Fin n → ℝ, (∀ i, u i ∈ Icc (0 : ℝ) 1) → Stage n n u := fun u h i =>
    ⟨fun _ => h i, fun hi => absurd i.isLt (not_lt.mpr hi)⟩
  refine ⟨F, fun σ => ?_, fun u v hu hv => hF u v (hs u hu) (hs v hv)⟩
  have h0 : Stage n 0 (ind σ) := fun i =>
    ⟨fun h => absurd h (Nat.not_lt_zero _), fun _ => by unfold ind; split <;> simp⟩
  rw [hF0 _ h0]
  show g _ = g σ
  congr 1
  funext i
  unfold ind
  cases σ i <;> simp

end CAT0

/-- C₂ in a CAT(0) space: `B₁ = 1` and `B₄ = 4` give an isometric solid cube `[0, 1]³`. -/
theorem cube_4_3_fill (hX : CAT0 X) (f : Sub (2 * 4) → X)
    (hB1 : ∀ x, ClassR 4 1 x → B f x = 1) (hBm : ∀ x, ClassR 4 4 x → B f x = 4) :
    ∃ F : (Fin 3 → ℝ) → X, (∀ σ, F (ind σ) = f (cubeSub 4 3 σ)) ∧
      ∀ u v, (∀ i, u i ∈ Icc (0 : ℝ) 1) → (∀ i, v i ∈ Icc (0 : ℝ) 1) →
        dist (F u) (F v) ^ 2 = esq u v :=
  hX.cube_fill _ (cube_4_3_cat0 hX f hB1 hBm)

end C2Core
