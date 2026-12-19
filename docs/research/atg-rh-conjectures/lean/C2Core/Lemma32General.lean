/-
# C2-NOTE Lemma 3.2 for every m

`Lemma32.lean` covers m ≤ 4 with kernel-checked word tables. Here one `CoordCert` is built
for every `0 < r < m`, uniformly, and generation is proved by hand:

* coordinates of `𝔽₂^{2m}` split into `I = [0, q)`, `A = [q, m)`, `B = [m, m+r)`,
  `O = [m+r, 2m)` with `q = m − r`; the base pair is `P = I ∪ A`, `P' = I ∪ B`;
* generators: every elementary transvection fixing `𝔽₂^P` and `𝔽₂^{P'}`, and the swap `g` of
  `s₀ = 0 ∈ I` with `s₁ = m + r ∈ O`, a (★)-move;
* `steinberg`: `[t_{ik}, t_{kj}] = t_{ij}` over `𝔽₂`; with `g t_{s₀s₁} g = t_{s₁s₀}`, three
  rounds of commutators reach every elementary transvection, so `eq_top_of_transvections`
  applies.

`lemma32_full_gen` is then Lemma 3.2 for all `m`, through `lemma32_avg`.
-/
import C2Core.Averaging

open Matrix

namespace C2Core

/-! ### Two identities in `GL(n, 𝔽₂)` -/

theorem two_eq_zero_mat {n : ℕ} (M : Mat n) : M + M = 0 := by
  ext a b; simp only [add_apply, zero_apply]; exact CharTwo.add_self_eq_zero _

/-- The Steinberg relation `[t_{ik}, t_{kj}] = t_{ij}` over `𝔽₂` (every `t` is an involution). -/
theorem steinberg {n : ℕ} {i j k : Fin n} (hij : i ≠ j) (hik : i ≠ k) (hkj : k ≠ j) :
    tGL i k hik * tGL k j hkj * tGL i k hik * tGL k j hkj = tGL i j hij := by
  ext1
  simp only [tGL, Units.val_mul, transvection]
  set X : Mat n := single i k 1
  set Y : Mat n := single k j 1
  set Z : Mat n := single i j 1
  have hXX : X * X = 0 := by simp [X, hik.symm]
  have hYY : Y * Y = 0 := by simp [Y, hkj.symm]
  have hYX : Y * X = 0 := by simp [X, Y, hij.symm]
  have hXY : X * Y = Z := by simp [X, Y, Z]
  have hZX : Z * X = 0 := by simp [X, Z, hij.symm]
  have hZY : Z * Y = 0 := by simp [Y, Z, hkj.symm]
  have hXZ : X * Z = 0 := by simp [X, Z, hik.symm]
  have hYZ : Y * Z = 0 := by simp [Y, Z, hij.symm]
  have hZZ : Z * Z = 0 := by simp [Z, hij.symm]
  simp only [add_mul, mul_add, one_mul, mul_one, hXX, hYY, hYX, hXY, hZX, hZY,
    add_zero]
  calc _ = 1 + Z + (X + X) + (Y + Y) + (Z + Z) := by abel
    _ = 1 + Z := by rw [two_eq_zero_mat, two_eq_zero_mat, two_eq_zero_mat]; simp

/-- A permutation matrix of an involution, as a unit. -/
def permGL {n : ℕ} (σ : Equiv.Perm (Fin n)) (hσ : ∀ a, σ (σ a) = a) : GL (Fin n) (ZMod 2) :=
  invol σ.toPEquiv.toMatrix (by
    rw [PEquiv.toMatrix_toPEquiv_mul]
    ext a b
    simp [PEquiv.toMatrix_apply, hσ, one_apply])

theorem swap_conj {n : ℕ} {s t : Fin n} (hst : s ≠ t) :
    permGL (Equiv.swap s t) (Equiv.swap_apply_self s t) * tGL s t hst *
      permGL (Equiv.swap s t) (Equiv.swap_apply_self s t) = tGL t s hst.symm := by
  ext1
  simp only [permGL, invol, tGL, Units.val_mul, PEquiv.toMatrix_toPEquiv_mul,
    PEquiv.mul_toMatrix_toPEquiv, Equiv.symm_swap]
  ext a b
  simp only [submatrix_apply, id, transvection, add_apply, one_apply, single, of_apply,
    (Equiv.swap s t).injective.eq_iff]
  congr 1
  by_cases ha : a = s <;> by_cases ha' : a = t <;> by_cases hb : b = s <;> by_cases hb' : b = t <;>
    simp_all [Equiv.swap_apply_of_ne_of_ne, eq_comm]

/-- An elementary transvection fixes `𝔽₂^S` unless it moves a column of `S` out of `S`. -/
theorem mapsInto_transvection {n : ℕ} {S : Finset (Fin n)} {a b : Fin n}
    (h : b ∈ S → a ∈ S) : MapsInto S S (transvection a b 1) := by
  intro k hk i hi
  have hik : i ≠ k := by rintro rfl; exact hi hk
  simp only [transvection, add_apply, one_apply, single, of_apply, if_neg hik, zero_add]
  split_ifs with h'
  · obtain ⟨rfl, rfl⟩ := h'; exact absurd (h hk) hi
  · rfl

/-! ### Intervals of coordinates -/

/-- The coordinates `[a, b)` of `𝔽₂^N`. -/
def iv (N a b : ℕ) : Finset (Fin N) := Finset.univ.filter fun k => a ≤ k.val ∧ k.val < b

@[simp] theorem mem_iv {N a b : ℕ} {k : Fin N} : k ∈ iv N a b ↔ a ≤ k.val ∧ k.val < b := by
  simp [iv]

theorem card_iv {N a b : ℕ} (h : b ≤ N) : (iv N a b).card = b - a := by
  rw [← Nat.card_Ico, ← Finset.card_map Fin.valEmbedding]
  congr 1
  ext x
  simp only [Finset.mem_map, mem_iv, Fin.valEmbedding_apply, Finset.mem_Ico]
  exact ⟨by rintro ⟨k, hk, rfl⟩; exact hk, fun hx => ⟨⟨x, by omega⟩, hx, rfl⟩⟩

theorem card_iv2 {N a b c d : ℕ} (hbc : b ≤ c) (hcd : c ≤ d) (hd : d ≤ N) :
    (iv N a b ∪ iv N c d).card = (b - a) + (d - c) := by
  rw [Finset.card_union_of_disjoint
    (Finset.disjoint_left.2 fun k h1 h2 => by simp only [mem_iv] at h1 h2<;> omega),
    card_iv (by omega), card_iv hd]

/-! ### The uniform certificate -/

namespace GenCert

variable (m r : ℕ)

def P : Finset (Fin (m + m)) := iv (m + m) 0 m
def P' : Finset (Fin (m + m)) := iv (m + m) 0 (m - r) ∪ iv (m + m) m (m + r)
def Kc : Finset (Fin (m + m)) := iv (m + m) 1 (m - r)
def R0 : Finset (Fin (m + m)) := iv (m + m) (m - r) m
def R1 : Finset (Fin (m + m)) := iv (m + m) m (m + r)

variable {m r}

def s₀ (h1 : r < m) : Fin (m + m) := ⟨0, by omega⟩
def s₁ (h1 : r < m) : Fin (m + m) := ⟨m + r, by omega⟩

def gP (h1 : r < m) : Finset (Fin (m + m)) := iv (m + m) 1 m ∪ {s₁ h1}
variable (m r) in
def gP' : Finset (Fin (m + m)) := iv (m + m) 1 (m - r) ∪ iv (m + m) m (m + r + 1)

/-- The (★)-move: the swap of `s₀` and `s₁`. -/
def σ (h1 : r < m) : Equiv.Perm (Fin (m + m)) := Equiv.swap (s₀ h1) (s₁ h1)

def g (h1 : r < m) : Mat (m + m) := (σ h1).toPEquiv.toMatrix

def gGL (h1 : r < m) : GL (Fin (m + m)) (ZMod 2) := permGL (σ h1) (Equiv.swap_apply_self _ _)

variable (m r) in
/-- The transvections fixing `𝔽₂^P` and `𝔽₂^{P'}`. -/
def stabPairs : List (Fin (m + m) × Fin (m + m)) :=
  (List.finRange (m + m) ×ˢ List.finRange (m + m)).filter fun p =>
    p.1 ≠ p.2 ∧ MapsInto (P m) (P m) (transvection p.1 p.2 1) ∧
      MapsInto (P' m r) (P' m r) (transvection p.1 p.2 1)

variable (m r) in
def L : List (Mat (m + m)) := (stabPairs m r).map fun p => transvection p.1 p.2 1

def gens (h1 : r < m) : List (Mat (m + m)) := L m r ++ [g h1]

/-! #### Membership in `P`, `P'` by coordinates -/

theorem mem_P {k : Fin (m + m)} : k ∈ P m ↔ k.val < m := by simp [P]

theorem mem_P' {k : Fin (m + m)} : k ∈ P' m r ↔ k.val < m - r ∨ (m ≤ k.val ∧ k.val < m + r) := by
  simp [P']

/-! #### Generation -/

def Hs (h1 : r < m) : Subgroup (GL (Fin (m + m)) (ZMod 2)) :=
  Subgroup.closure {u | u.1 ∈ gens h1}

variable (h1 : r < m)

/-- Stabilising transvections are generators. -/
theorem mem_stab {a b : Fin (m + m)} (hab : a ≠ b) (hP : b.val < m → a.val < m)
    (hP' : (b.val < m - r ∨ (m ≤ b.val ∧ b.val < m + r)) →
      (a.val < m - r ∨ (m ≤ a.val ∧ a.val < m + r))) : tGL a b hab ∈ Hs h1 :=
  Subgroup.subset_closure <| List.mem_append_left _ <| List.mem_map.2
    ⟨(a, b), List.mem_filter.2 ⟨List.mem_product.2 ⟨List.mem_finRange _, List.mem_finRange _⟩,
      by simpa using ⟨hab, mapsInto_transvection fun h => mem_P.2 (hP (mem_P.1 h)),
        mapsInto_transvection fun h => mem_P'.2 (hP' (mem_P'.1 h))⟩⟩, rfl⟩

theorem g_mem : gGL h1 ∈ Hs h1 :=
  Subgroup.subset_closure <| List.mem_append_right _ (List.mem_singleton.2 rfl)

theorem s01 : s₀ h1 ≠ s₁ h1 := by simp [s₀, s₁, Fin.ext_iff]; omega

/-- `t_{s₁ s₀} = g t_{s₀ s₁} g`. -/
theorem t10 : tGL (s₁ h1) (s₀ h1) (s01 h1).symm ∈ Hs h1 := by
  rw [← swap_conj (s01 h1)]
  refine (Hs h1).mul_mem ((Hs h1).mul_mem (g_mem h1) (mem_stab h1 _ ?_ ?_)) (g_mem h1) <;>
    simp [s₁] <;> omega

/-- `t_{a s₀}` for `a ∈ O`. -/
theorem tO0 {a : Fin (m + m)} (ha : m + r ≤ a.val) (h : a ≠ s₀ h1) : tGL a (s₀ h1) h ∈ Hs h1 := by
  by_cases has : a = s₁ h1
  · subst has; exact t10 h1
  have h' : s₁ h1 ≠ s₀ h1 := (s01 h1).symm
  rw [← steinberg h has h']
  have ha1 := mem_stab (m := m) (r := r) h1 has (by simp [s₁]) (by simp [s₁] <;> omega)
  exact (Hs h1).mul_mem ((Hs h1).mul_mem ((Hs h1).mul_mem ha1 (t10 h1)) ha1) (t10 h1)

/-- `t_{ab}` for `a ∈ O`, `b ∈ I`. -/
theorem tOI {a b : Fin (m + m)} (ha : m + r ≤ a.val) (hb : b.val < m - r) (h : a ≠ b) :
    tGL a b h ∈ Hs h1 := by
  by_cases hbs : b = s₀ h1
  · subst hbs; exact tO0 h1 ha h
  have has : a ≠ s₀ h1 := by simp [s₀, Fin.ext_iff]; omega
  rw [← steinberg h has (Ne.symm hbs)]
  have hsb := mem_stab (m := m) (r := r) h1 (Ne.symm hbs) (by simp [s₀]<;> omega)
    (by simp [s₀]<;> omega)
  exact (Hs h1).mul_mem ((Hs h1).mul_mem ((Hs h1).mul_mem (tO0 h1 ha has) hsb) (tO0 h1 ha has)) hsb

/-- `t_{ab}` for `b ∈ I`, `a ∉ I`. -/
theorem tI {a b : Fin (m + m)} (ha : m - r ≤ a.val) (hb : b.val < m - r) (h : a ≠ b) :
    tGL a b h ∈ Hs h1 := by
  by_cases haO : m + r ≤ a.val
  · exact tOI h1 haO hb h
  have has : a ≠ s₁ h1 := by simp [s₁, Fin.ext_iff]; omega
  have hsb : s₁ h1 ≠ b := by simp [s₁, Fin.ext_iff]; omega
  rw [← steinberg h has hsb]
  have has' := mem_stab (m := m) (r := r) h1 has (by simp [s₁]) (by simp [s₁] <;> omega)
  have hsb' := tOI h1 (a := s₁ h1) (by simp [s₁]) hb hsb
  exact (Hs h1).mul_mem ((Hs h1).mul_mem ((Hs h1).mul_mem has' hsb') has') hsb'

theorem generate : Hs h1 = ⊤ := by
  refine eq_top_of_transvections _ fun a b h => ?_
  by_cases haI : a.val < m - r
  · exact mem_stab h1 h (fun _ => by omega) (fun _ => by omega)
  by_cases hbO : m + r ≤ b.val
  · exact mem_stab h1 h (fun _ => by omega) (fun _ => by omega)
  by_cases hbI : b.val < m - r
  · exact tI h1 (by omega) hbI h
  -- `b ∈ A ∪ B`: through `s₀`
  have has : a ≠ s₀ h1 := by simp [s₀, Fin.ext_iff]; omega
  have hsb : s₀ h1 ≠ b := by simp [s₀, Fin.ext_iff]; omega
  rw [← steinberg h has hsb]
  have has' := tI h1 (a := a) (b := s₀ h1) (by omega) (by simp [s₀]<;> omega) has
  have hsb' := mem_stab (m := m) (r := r) h1 hsb (by simp [s₀]<;> omega) (by simp [s₀]<;> omega)
  exact (Hs h1).mul_mem ((Hs h1).mul_mem ((Hs h1).mul_mem has' hsb') has') hsb'

/-! #### The certificate -/

theorem g_apply (i k : Fin (m + m)) : g h1 i k = if (σ h1) i = k then 1 else 0 := by
  simp [g, PEquiv.toMatrix_apply, eq_comm]

/-- The uniform certificate for class `r` of `Gr(m, 𝔽₂^{2m})`. -/
def cert : CoordCert (m + m) m r where
  P := P m
  P' := P' m r
  gP := gP h1
  gP' := gP' m r
  Kc := Kc m r
  R0 := R0 m r
  R1 := R1 m r
  s₀ := s₀ h1
  s₁ := s₁ h1
  gens := gens h1
  N := (L m r).length
  g := g h1
  hlen := by simp [gens]
  hlast := by simp [gens, List.getD_eq_getElem?_getD]
  hstab k hk := by
    rw [gens, List.getD_eq_getElem?_getD, List.getElem?_append_left hk, List.getElem?_eq_getElem hk,
      Option.getD_some]
    obtain ⟨p, hp, hpk⟩ := List.mem_map.1 (List.getElem_mem hk)
    rw [← hpk]
    have := (List.mem_filter.1 hp).2
    simp only [decide_eq_true_eq] at this
    exact this.2
  hmP := fun k hk i hi => by
    rw [g_apply]
    split_ifs with he
    swap; · rfl
    exfalso
    have hik : i = σ h1 k := by rw [← he]; exact (Equiv.swap_apply_self _ _ _).symm
    rcases eq_or_ne k (s₀ h1) with rfl | h0'
    · rw [σ, Equiv.swap_apply_left] at hik; subst hik; simp [gP, s₁] at hi
    rcases eq_or_ne k (s₁ h1) with rfl | h1'
    · simp [P, s₁] at hk
    rw [σ, Equiv.swap_apply_of_ne_of_ne h0' h1'] at hik; subst hik
    simp [P, gP, s₀, s₁, Fin.ext_iff] at hk hi h0'; omega
  hmP' := fun k hk i hi => by
    rw [g_apply]
    split_ifs with he
    swap; · rfl
    exfalso
    have hik : i = σ h1 k := by rw [← he]; exact (Equiv.swap_apply_self _ _ _).symm
    rcases eq_or_ne k (s₀ h1) with rfl | h0'
    · rw [σ, Equiv.swap_apply_left] at hik; subst hik; simp [gP', s₁] at hi
    rcases eq_or_ne k (s₁ h1) with rfl | h1'
    · simp [P', s₁] at hk; omega
    rw [σ, Equiv.swap_apply_of_ne_of_ne h0' h1'] at hik; subst hik
    simp [P', gP', s₀, Fin.ext_iff] at hk hi h0'; omega
  hgen := generate h1
  hP := by ext k; simp [P, Kc, R0, s₀, Fin.ext_iff]; omega
  hP' := by ext k; simp [P', Kc, R1, s₀, Fin.ext_iff]; omega
  hgP := by ext k; simp [gP, Kc, R0, s₁, Fin.ext_iff]; omega
  hgP' := by ext k; simp [gP', Kc, R1, s₁, Fin.ext_iff]; omega
  hK := by rw [Kc, card_iv (by omega)]; omega
  h0 := by rw [R0, card_iv (by omega)]; omega
  h1 := by rw [R1, card_iv (by omega)]; omega
  hsum := by
    rw [show Kc m r ∪ R0 m r ∪ R1 m r ∪ {s₀ h1} ∪ {s₁ h1} = iv (m + m) 0 (m + r + 1) by
      ext k; simp [Kc, R0, R1, s₀, s₁, Fin.ext_iff]; omega, card_iv (by omega)]; omega
  hc := by rw [P, card_iv (by omega)]; omega
  hc' := by rw [P', card_iv2 (by omega) (by omega) (by omega)]; omega
  hgc := by
    rw [gP, show ({s₁ h1} : Finset (Fin (m + m))) = iv (m + m) (m + r) (m + r + 1) by
      ext k; simp [s₁, Fin.ext_iff]; omega, card_iv2 (by omega) (by omega) (by omega)]; omega
  hgc' := by rw [gP', card_iv2 (by omega) (by omega) (by omega)]; omega
  hPP' := by
    rw [show P m ∪ P' m r = iv (m + m) 0 (m + r) by ext k; simp [P, P']; omega, card_iv (by omega)]
    omega
  hgg := by
    rw [show gP' m r ∪ gP h1 = iv (m + m) 1 (m + r + 1) by
      ext k; simp [gP, gP', s₁]; omega, card_iv (by omega)]; omega
  hP'g := by
    rw [show P' m r ∪ gP' m r = iv (m + m) 0 (m - r) ∪ iv (m + m) m (m + r + 1) by
      ext k; simp [P', gP']; omega, card_iv2 (by omega) (by omega) (by omega)]; omega
  hgP0 := by
    rw [show gP h1 ∪ P m = iv (m + m) 0 m ∪ iv (m + m) (m + r) (m + r + 1) by
      ext k; simp [P, gP, s₁, Fin.ext_iff]; omega, card_iv2 (by omega) (by omega) (by omega)]; omega
  hPg := by
    rw [show P m ∪ gP' m r = iv (m + m) 0 (m + r + 1) by
      ext k; simp [P, gP']; omega, card_iv (by omega)]; omega
  hP'g' := by
    rw [show P' m r ∪ gP h1 = iv (m + m) 0 (m + r + 1) by
      ext k; simp [P', gP, s₁, Fin.ext_iff]; omega, card_iv (by omega)]; omega

end GenCert

/-- **Lemma 3.2, connectivity, every `m`.** Any δ equal on (★)-related pairs is constant on
class `r` of `Gr(m, 𝔽₂^{2m})`, for `r < m`. -/
theorem lemma32_gen {α : Type*} {m r : ℕ} (h1 : r < m) (δ : Pair (m + m) → α)
    (hδ : ∀ x y, Star m r x y → δ x = δ y) :
    ∀ x y, ClassR m r x → ClassR m r y → δ x = δ y := fun x y hx hy => by
  have := lemma32_coord (GenCert.cert (r := r) h1) δ hδ
  rw [this x hx, this y hy]

/-- **Lemma 3.2, every `m`.** For any `f` from subspaces of `𝔽₂^{2m}` to a `MidpointSpace`,
`B₁ = 1` and `B_m = m` force `d(f(U), f(V))² = r` on every class-`r` pair, `0 < r < m`. -/
theorem lemma32_full_gen {X : Type*} [MetricSpace X] (S : MidpointSpace X) {m : ℕ}
    (f : Sub (m + m) → X) (hB1 : ∀ x, ClassR m 1 x → B f x = 1)
    (hBm : ∀ x, ClassR m m x → B f x = m) :
    ∀ r, 0 < r → r < m → ∀ x, ClassR m r x → sqd f x = r :=
  lemma32_avg S f (fun _ _ hk => GenCert.cert hk) hB1 hBm

/-- Consistency: the general theorem recovers the certificate-based `lemma32_full_4`. -/
example {X : Type*} [MetricSpace X] (S : MidpointSpace X) (f : Sub 8 → X)
    (hB1 : ∀ x, ClassR 4 1 x → B f x = 1) (hBm : ∀ x, ClassR 4 4 x → B f x = 4) :
    ∀ r, 0 < r → r < 4 → ∀ x, ClassR 4 r x → sqd f x = r :=
  lemma32_full_gen (m := 4) S f hB1 (by exact_mod_cast hBm)

end C2Core
