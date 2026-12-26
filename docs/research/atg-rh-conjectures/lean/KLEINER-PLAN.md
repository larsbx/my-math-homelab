# Plan: removing the last citation (Jung bound ⇐ geometric dimension)

**Status:** K1 and K2 are formalized (`DimensionForm.lean`; `Angle.lean`, `AngleMetric.lean`); K0, K3 and K4 are not. Statements marked *(source)* are as quoted by
CL10 and have not been checked against Kleiner 1999 or Lang–Schroeder 1997; milestone K0
checks them first.

## What is cited today

Everything in `C2Core` is stated for the Jung class `JungCAT0 n` (complete CAT(0) spaces with
rad(B) ≤ c_n·diam(B) on finite B). The bridge to dimension is CL10 Thm 1.3:

> for CAT(0) X: dim X ≤ n ⇔ rad(B) ≤ c_n·diam(B) for every bounded B,

where dim is Kleiner's geometric dimension, which equals the sup of the topological
dimensions of compact subsets [Kle99] *(source)*.

## Only one direction is needed

Corollary B in dimension form, "one expander sequence for all complete CAT(0) X with
dim X ≤ n", follows from what is already proved plus **one** implication:

```
dim X ≤ n  ⇒  JungBound n X               (Lang–Schroeder 1997; CL10 Thm 1.3, ⇒)
JungBound n, CAT0  ⇒  UCond …  (n+1)      (proved: uCond_of_noCube, noCube_pow, UData.jung)
UCond  ⇒  IsExpanderSeq                   (proved: theoremA_U)
```

The converse half (Jung ⇒ dim ≤ n, via Kleiner Thm 7.1) and Lytchak's ultralimit lemma are
**not** needed: the Jung bound already passes to ultralimits (`UData.jung`).

## Two routes for the one implication

| | Route G: geometric dimension via links | Route T: covering dimension |
| --- | --- | --- |
| Definition of dim | Kleiner's inductive GD through spaces of directions *(source)* | sup of Lebesgue covering dimension of compact subsets |
| Missing in Mathlib | Alexandrov angles, spaces of directions, Euclidean cones, CAT(1) / spherical comparison, Berestovskii's cone theorem | covering dimension, Lebesgue's covering theorem (dim [0,1]^k = k), Kleiner's GD = top. dim |
| Proof of dim ≤ n ⇒ Jung | Lang–Schroeder: induction on n at the circumcentre, using the CAT(1) link Σ_c of dimension ≤ n − 1 | needs Route G's argument anyway, plus Kleiner's equivalence |
| Size (rough) | months | Route G plus more |

**Recommendation: Route G**, with GD defined as Kleiner defines it. Route T contains Route G
(Lang–Schroeder argues through links either way) and adds the equivalence GD = topological
dimension, which can stay cited as a remark about the definition rather than a step of the
proof.

## Milestones

- **K0 — sources (days).** Read Kleiner 1999 (definition of GD; Thm A), Lang–Schroeder 1997
  (the Jung theorem and its induction), and CL10's Lemma "nplus" at source. Record exact
  statements and hypotheses (completeness, local compactness, κ) in `CITED-FACTS-CHECK.md`.
  *Exit:* a written proof of dim ≤ n ⇒ Jung_n whose every step names a lemma below.
- **K1 — typed hypothesis (≈ 1 day).** Define `GeomDimLE n X` (Route G definition) and prove
  `corollaryB_of_LS : (∀ X, CAT0 X → CompleteSpace X → GeomDimLE n X → JungBound n X) →
  IsExpanderSeq {X | CAT0 ∧ complete ∧ GeomDimLE n}`. This turns the citation into one
  explicit Lean hypothesis, reviewable on its own.
- **K2 — angles. Done.** `CAT0.tendsto_cosAngle`, `CAT0.alexAngle_le`,
  `CAT0.alexAngle_triangle`, `CAT0.first_variation`. Alexandrov angle in CAT(0) spaces (monotone limit of
  comparison angles), angle ≤ comparison angle, triangle inequality for angles, first
  variation of distance.
- **K3 — links and cones (several weeks).** Space of directions Σ_x (germs, angle metric,
  completion); Euclidean cone over a metric space; CAT(1) via spherical comparison;
  Berestovskii: Cone(Σ) is CAT(0) ⇔ Σ is CAT(1); Σ_x is CAT(1).
- **K4 — Jung in curvature ≤ 1 and ≤ 0 (2–3 weeks).** Circumcentres in complete CAT(0)
  (from `CAT0.p2`-style uniform convexity); the spherical Jung lemma in CAT(1) spaces of
  GD ≤ n − 1; the Lang–Schroeder induction. *Exit:* `LS n` proved, so K1 gives
  Corollary B in dimension form with no citation except "GD = topological dimension".
- **K5 — optional.** Covering dimension and Kleiner's equivalence, to state Corollary B
  with topological dimension. Largest and least necessary piece.

## Risks

- The GD definition must match Kleiner's exactly (K0); a mismatch makes K4 prove the wrong
  statement. It goes on the "Definitions to review" list like `CAT0` and `JungBound`.
- CAT(1) needs the model sphere and spherical trigonometry, which Mathlib lacks in usable
  form; this is the bulk of K3.
- Lang–Schroeder may rely on local compactness or properness not available in general
  CAT(0) spaces; K0 must settle which hypotheses the argument uses.
