/-
# Monotone routing along a Hamiltonian path: an all-metric bound `N² b`

SMALL-CLOUD-OBSTRUCTION §4 uses reflecting paths, with all-metric upper bounds from
canonical paths, but only as finite certificates and an analytic argument. This file proves
the routing half for every size:

* `monoWalk`, `monoRouting`: on `Fin N`, walk from `i` to `j` one unit at a time.
* `monoRouting_count`: such a walk uses a given arc at most once, and only an arc between
  consecutive vertices.
* `monoRouting_load_le`: so every load is at most `N³`, and zero off the path's arcs.
* **`hasBound_of_path`**: any `b`-regular graph on `Fin N` with an arc each way between `i` and
  `i + 1` has bound `N² b` on every metric space (`hasBound_of_routing`).

For the reflecting-path base (`n` vertices, degree `Q`) this is `κ ≤ Q n²`, and for the
degree-two path cloud on `Q` vertices `β ≤ 2Q²`: the inputs the fixed-degree obstruction uses.
-/
import C2Core.Routing

namespace C2Core

open Finset

/-! ### The monotone walk on `ℕ` -/

/-- The walk from `i` to `j`, one unit per step, stopping at `j`. -/
def monoWalk (i j k : ℕ) : ℕ := if i ≤ j then min (i + k) j else max (i - k) j

/-- `|i − j|`. -/
def gap (i j : ℕ) : ℕ := if i ≤ j then j - i else i - j

theorem monoWalk_le (i j k : ℕ) : monoWalk i j k ≤ max i j := by
  unfold monoWalk; split_ifs <;> omega

theorem monoWalk_zero (i j : ℕ) : monoWalk i j 0 = i := by
  unfold monoWalk; split_ifs <;> omega

theorem monoWalk_gap (i j : ℕ) : monoWalk i j (gap i j) = j := by
  unfold monoWalk gap; split_ifs <;> omega

theorem monoWalk_step {i j k : ℕ} (hk : k < gap i j) :
    monoWalk i j (k + 1) = monoWalk i j k + 1 ∨ monoWalk i j k = monoWalk i j (k + 1) + 1 := by
  unfold monoWalk gap at *; split_ifs at * <;> omega

theorem monoWalk_inj {i j a b : ℕ} (ha : a ≤ gap i j) (hb : b ≤ gap i j)
    (h : monoWalk i j a = monoWalk i j b) : a = b := by
  unfold monoWalk gap at *; split_ifs at * <;> omega

theorem gap_le {N : ℕ} (i j : Fin N) : gap i j ≤ N := by
  have := i.isLt; have := j.isLt
  unfold gap; split_ifs <;> omega

/-! ### The routing and its loads -/

/-- Monotone routing on `Fin N`. -/
def monoRouting (N : ℕ) : Routing N where
  len i j := gap i j
  path i j k := ⟨monoWalk i j k, lt_of_le_of_lt (monoWalk_le i j k) (max_lt i.isLt j.isLt)⟩
  start i j := Fin.ext (monoWalk_zero i j)
  stop i j := Fin.ext (monoWalk_gap i j)

/-- A monotone walk crosses a given arc at most once, and only between consecutive vertices. -/
theorem monoRouting_count (N : ℕ) (i j u v : Fin N) :
    ∑ k ∈ range ((monoRouting N).len i j), (if (monoRouting N).path i j (k + 1) = v ∧
      (monoRouting N).path i j k = u then 1 else 0) ≤
      if u.val + 1 = v.val ∨ v.val + 1 = u.val then 1 else 0 := by
  rw [← card_filter]
  split_ifs with hadj
  · refine card_le_one.2 fun a ha b hb => ?_
    simp only [mem_filter, mem_range] at ha hb
    have h1 : monoWalk i j a = monoWalk i j b := congrArg Fin.val (ha.2.2.trans hb.2.2.symm)
    exact monoWalk_inj ha.1.le hb.1.le h1
  · rw [Nat.le_zero, card_eq_zero, filter_eq_empty_iff]
    intro k hk ⟨hv, hu⟩
    have hv' : v.val = monoWalk i j (k + 1) := (congrArg Fin.val hv).symm
    have hu' : u.val = monoWalk i j k := (congrArg Fin.val hu).symm
    have hst := monoWalk_step (i := i) (j := j) (k := k) (mem_range.1 hk)
    exact hadj (by omega)

/-- Every load is at most `N³`, and zero off the arcs `i ↔ i + 1`. -/
theorem monoRouting_load_le (N : ℕ) (u v : Fin N) :
    ((monoRouting N).load u v : ℝ) ≤
      (N : ℝ) ^ 3 * (if u.val + 1 = v.val ∨ v.val + 1 = u.val then 1 else 0) := by
  have hterm : ∀ i j : Fin N, (monoRouting N).len i j * ∑ k ∈ range ((monoRouting N).len i j),
      (if (monoRouting N).path i j (k + 1) = v ∧ (monoRouting N).path i j k = u then 1 else 0) ≤
      N * (if u.val + 1 = v.val ∨ v.val + 1 = u.val then 1 else 0) := fun i j =>
    Nat.mul_le_mul (gap_le i j) (monoRouting_count N i j u v)
  have hnat : (monoRouting N).load u v ≤
      N * (N * (N * (if u.val + 1 = v.val ∨ v.val + 1 = u.val then 1 else 0))) := by
    unfold Routing.load
    calc _ ≤ ∑ _i : Fin N, ∑ _j : Fin N,
          N * (if u.val + 1 = v.val ∨ v.val + 1 = u.val then 1 else 0) :=
          sum_le_sum fun i _ => sum_le_sum fun j _ => hterm i j
      _ = _ := by simp only [sum_const, card_univ, Fintype.card_fin, smul_eq_mul]
  have hR : ((monoRouting N).load u v : ℝ) ≤
      (N : ℝ) * (N * (N * (if u.val + 1 = v.val ∨ v.val + 1 = u.val then 1 else 0))) := by
    exact_mod_cast hnat
  calc _ ≤ _ := hR
    _ = _ := by ring

/-! ### The bound -/

/-- **Paths certify.** A `b`-regular graph on `Fin N` with an arc each way between `i` and
`i + 1` has bound `N² b` on every metric space. -/
theorem hasBound_of_path {N b : ℕ} (G : RegGraph N b) (hb : 0 < b)
    (hpath : ∀ u v : Fin N, u.val + 1 = v.val ∨ v.val + 1 = u.val → 1 ≤ G.A u v)
    (X : Type*) [MetricSpace X] : HasBound G.M X (N ^ 2 * b) := by
  have hK : ∀ u v, ((monoRouting N).load u v : ℝ) ≤ (N : ℝ) ^ 3 * G.A u v := fun u v => by
    refine (monoRouting_load_le N u v).trans ?_
    split_ifs with hadj
    · have h1 : (1 : ℝ) ≤ G.A u v := Nat.one_le_cast.2 (hpath u v hadj)
      rw [mul_one]
      exact le_mul_of_one_le_right (by positivity) h1
    · rw [mul_zero]; positivity
  have h := hasBound_of_routing G hb (monoRouting N) hK X
  have e : (N : ℝ) ^ 3 * b / N = N ^ 2 * b := by
    rcases Nat.eq_zero_or_pos N with h0 | h0
    · subst h0; simp
    · have hN : (N : ℝ) ≠ 0 := Nat.cast_ne_zero.2 h0.ne'
      rw [div_eq_iff hN]; ring
  rwa [e] at h

/-- The same bound on any class of spaces. -/
theorem boundOn_of_path.{u} {N b : ℕ} (G : RegGraph N b) (hb : 0 < b)
    (hpath : ∀ u v : Fin N, u.val + 1 = v.val ∨ v.val + 1 = u.val → 1 ≤ G.A u v)
    (𝒳 : SpaceClass.{u}) : BoundOn G.M 𝒳 (N ^ 2 * b) :=
  fun X _ _ => hasBound_of_path G hb hpath X

end C2Core
