/-
# Ultralimits of rescaled metric spaces

Lemma 3.4 passes to an ultralimit of rescaled spaces. Mathlib has no ultralimits of metric
spaces, so they are built here, in the one form the argument needs.

* `ulim`: the `ω`-limit of a bounded real sequence (`tendsto_ulim`).
* `UData`: spaces `X k`, an ultrafilter `ω` on `ℕ`, scales `r k > 0`, base points `o k`.
* `UData.Seq`: sequences with `r k · d(x k, o k)` bounded, with the pseudometric
  `ω-lim r k · d(x k, y k)`; `UData.Ult` is its metric quotient, and `UData.pt` the class
  of a sequence.

**Review:** this is the standard ultralimit `ω-lim (X k, r k · d, o k)` [BH, I.5.53]
restricted to sequences bounded *for every* `k` rather than `ω`-almost every `k`. Every
point of the usual ultralimit has such a representative (change it on an `ω`-null set),
so the two spaces agree; only bounded-for-all sequences are used below.
-/
import C2Core.Statement

namespace C2Core

open Filter Topology

/-! ### `ω`-limits of bounded sequences -/

/-- The `ω`-limit of `u`; meaningful for bounded `u` (`tendsto_ulim`). -/
noncomputable def ulim (ω : Ultrafilter ℕ) (u : ℕ → ℝ) : ℝ := limUnder (ω : Filter ℕ) u

theorem tendsto_ulim (ω : Ultrafilter ℕ) {u : ℕ → ℝ} {R : ℝ} (h : ∀ k, |u k| ≤ R) :
    Tendsto u ω (𝓝 (ulim ω u)) := by
  obtain ⟨x, -, hx⟩ := (isCompact_Icc (a := -R) (b := R)).ultrafilter_le_nhds (ω.map u)
    (by
      rw [Ultrafilter.coe_map, le_principal_iff]
      exact Filter.mem_map.2 (univ_mem' fun k => abs_le.1 (h k)))
  exact tendsto_nhds_limUnder ⟨x, hx⟩

universe u

/-- The data of an ultralimit: spaces, ultrafilter, scales and base points. -/
structure UData where
  X : ℕ → Type u
  [inst : ∀ k, MetricSpace (X k)]
  ω : Ultrafilter ℕ
  r : ℕ → ℝ
  hr : ∀ k, 0 < r k
  o : ∀ k, X k

attribute [instance] UData.inst

namespace UData

variable (D : UData.{u})

/-- `r k · d(x k, o k)` is bounded. -/
def Bdd (x : ∀ k, D.X k) : Prop := ∃ R, ∀ k, D.r k * dist (x k) (D.o k) ≤ R

/-- Bounded sequences. -/
def Seq := {x : ∀ k, D.X k // D.Bdd x}

variable {D}

theorem rdist_nonneg (k : ℕ) (a b : D.X k) : 0 ≤ D.r k * dist a b :=
  mul_nonneg (D.hr k).le dist_nonneg

theorem rdist_triangle (k : ℕ) (a b c : D.X k) :
    D.r k * dist a c ≤ D.r k * dist a b + D.r k * dist b c := by
  rw [← mul_add]; exact mul_le_mul_of_nonneg_left (dist_triangle _ _ _) (D.hr k).le

theorem bdd_pair {x y : ∀ k, D.X k} (hx : D.Bdd x) (hy : D.Bdd y) :
    ∃ R, ∀ k, |D.r k * dist (x k) (y k)| ≤ R := by
  obtain ⟨R, hR⟩ := hx
  obtain ⟨S, hS⟩ := hy
  refine ⟨R + S, fun k => ?_⟩
  rw [abs_of_nonneg (rdist_nonneg k _ _)]
  have := rdist_triangle k (x k) (D.o k) (y k)
  rw [dist_comm (D.o k)] at this
  linarith [hR k, hS k]

variable (D)

/-- The pseudodistance `ω-lim r k · d(x k, y k)`. -/
noncomputable def sd (x y : D.Seq) : ℝ := ulim D.ω fun k => D.r k * dist (x.1 k) (y.1 k)

theorem tendsto_sd (x y : D.Seq) :
    Tendsto (fun k => D.r k * dist (x.1 k) (y.1 k)) D.ω (𝓝 (D.sd x y)) :=
  let ⟨_, h⟩ := bdd_pair x.2 y.2
  tendsto_ulim _ h

noncomputable instance : PseudoMetricSpace D.Seq where
  dist := D.sd
  dist_self x := tendsto_nhds_unique (D.tendsto_sd x x) (by simp)
  dist_comm x y := tendsto_nhds_unique (D.tendsto_sd x y) (by
    simpa only [dist_comm] using D.tendsto_sd y x)
  dist_triangle x y z := le_of_tendsto_of_tendsto' (D.tendsto_sd x z)
    ((D.tendsto_sd x y).add (D.tendsto_sd y z)) fun k => rdist_triangle k _ _ _

/-- The ultralimit. -/
abbrev Ult := SeparationQuotient D.Seq

variable {D}

/-- The class of a bounded sequence. -/
def pt (x : ∀ k, D.X k) (hx : D.Bdd x) : D.Ult := SeparationQuotient.mk ⟨x, hx⟩

theorem tendsto_dist {x y : ∀ k, D.X k} (hx : D.Bdd x) (hy : D.Bdd y) :
    Tendsto (fun k => D.r k * dist (x k) (y k)) D.ω (𝓝 (dist (pt x hx) (pt y hy))) :=
  D.tendsto_sd ⟨x, hx⟩ ⟨y, hy⟩

theorem tendsto_dist_sq {x y : ∀ k, D.X k} (hx : D.Bdd x) (hy : D.Bdd y) :
    Tendsto (fun k => D.r k ^ 2 * dist (x k) (y k) ^ 2) D.ω
      (𝓝 (dist (pt x hx) (pt y hy) ^ 2)) := by
  simpa only [mul_pow] using (tendsto_dist hx hy).pow 2

theorem dist_pt_eq {x y : ∀ k, D.X k} (hx : D.Bdd x) (hy : D.Bdd y) {L : ℝ}
    (h : Tendsto (fun k => D.r k * dist (x k) (y k)) D.ω (𝓝 L)) :
    dist (pt x hx) (pt y hy) = L :=
  tendsto_nhds_unique (tendsto_dist hx hy) h

theorem exists_pt (p : D.Ult) : ∃ x hx, p = pt (D := D) x hx := by
  obtain ⟨⟨x, hx⟩, rfl⟩ := SeparationQuotient.surjective_mk p
  exact ⟨x, hx, rfl⟩

theorem pt_congr {x y : ∀ k, D.X k} (hx : D.Bdd x) (hy : D.Bdd y) (h : x = y) :
    pt x hx = pt y hy := by subst h; rfl

end UData

end C2Core
