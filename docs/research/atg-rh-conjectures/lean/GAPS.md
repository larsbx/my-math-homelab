# Open gaps in the C₂ / Corollary B formalization

A register of what is **not** established, for future work. Each entry says what is missing,
why it matters, and where to start. Proved results are listed in [README.md](README.md).

**State (26 December 2026).** Proved in Lean, using only the standard axioms:
- `theoremA_U`: Theorem A for every class of complete CAT(0) spaces with (U).
- `jungCn`, `jungCn_esk`: Corollary B in Jung form, for every n.
- `jungC2`: C₂.

## 1. Formal gaps: statements we rely on but have not proved in Lean

| # | Gap | Needed for | Status / next step |
| --- | --- | --- | --- |
| F1 | **dim ≤ n ⇒ Jung bound** (Lang–Schroeder 1997; one half of CL10 Thm 1.3), with Kleiner's geometric dimension | Corollary B stated with *dimension* rather than the Jung bound. Without it, the Lean theorems are about `JungCAT0 n` | Cited. Plan in [KLEINER-PLAN.md](KLEINER-PLAN.md): K0 sources → K1 typed hypothesis (≈ 1 day) → K2–K4 angles, links, cones, CAT(1), Lang–Schroeder (months). **K1 done** (`corollaryB_of_jung`): for any dimension predicate `D`, the implication `D ⇒ JungBound n` on complete CAT(0) spaces is now the only hypothesis; fixing `D` as Kleiner's geometric dimension waits on K0. **K2 done** (`Angle.lean`, `AngleMetric.lean`): Alexandrov angles exist as limits, are at most comparison angles, form a pseudometric on geodesics from a point, and give the first variation formula. **Missing:** K0 (Kleiner's definition checked at source), then K3: spaces of directions, Euclidean cones, CAT(1), Berestovskii's theorem; then K4, the Lang–Schroeder induction on them |
| F2 | Kleiner's geometric dimension = sup of topological dimensions of compact subsets | Reading "dim" as topological dimension | Cited, only as quoted by CL10. Optional milestone K5; Mathlib has no covering dimension or Lebesgue covering theorem |
| F3 | Lemma 3.1 for all types, B_{r+s} ≤ B_r + B_s | Completeness of the note's §3 only; the proof uses type (k, 1) | **Closed.** `lemma31`: `B_{r+s} ≤ B_r + B_s` for every `r + s ≤ m` on `Gr(m, 𝔽₂^{2m})`, by the note's quadrilateral `K+R_i+S_j` averaged over `GL`; `lemma31_linear`: `B_r ≤ r B₁` |
| F4 | Full Flat Triangle Lemma (interior points, isometric convex hull) | Nothing in the proof: only the side-to-side form (`CAT0.p1_eq`) is used | **Closed.** `CAT0.flat_triangle`: one sharp comparison between a vertex and an interior point of the opposite side makes the solid comparison triangle isometric to the geodesic convex hull, vertices to vertices. `CAT0.flat_triangle_of_angle` is [BH, II.2.9] as stated, from one Alexandrov angle equal to its comparison angle |
| F5 | The note's Lemma 3.2 proof (Claim T, tuple moves) as written | Nothing: Lean uses a different proof (Steinberg commutators, `GenCert.generate`) | **Closed.** Lemma 3.2 is proved for every `m` by Steinberg generation (`lemma32_full_gen`); the note's §3 now cites this route, so Claim T is not needed |

## 2. Definitions awaiting independent human review

Lean proves only what the definitions say. Details are in [README.md](README.md),
"Definitions to review"; these are the ones the headline theorems depend on.

| # | Definition | What to check |
| --- | --- | --- |
| R1 | `CAT0`, `EskCAT0` | `EskCAT0` transcribes [Esk22, §5.3]; `eskCAT0_iff` proves the link. Untested on a strictly negatively curved space (e.g. the hyperbolic plane) |
| R2 | `JungBound` | Finite-set form of the Jung bound; equivalent to the bounded-set form only via CL10's proof (checked at source) |
| R3 | `varE`, `energy`, `HasBound`, `IsExpanderSeq` | `hasBound_iff_esk` transcribes [Esk22, (eq:nsg)]; the uniform-γ requirement is stronger than Q5 asks |
| R4 | `UCond` | Matches the note's (U): any scales, base points, and a free ultrafilter (`ω ≤ atTop`) |
| R5 | `UData`, `Seq` | Ultralimit built from sequences bounded for every k; agrees with [BH, I.5.53] |
| R6 | `GeomDimLE` (future, F1) | Must match Kleiner's definition exactly |

## 3. Mathematical gaps (research, not formalization)

| # | Question | Remarks |
| --- | --- | --- |
| M1 | **Source correctness.** The argument is R5 §11.1 (OpenAI preprint, unrefereed) | Lean removes doubt about the steps *given* the definitions (§2); expert review of the note is still wanted |
| M2 | **Effective constants.** η in Lemma 3.4 comes from compactness, so the degree b(n) and the constant γ(n) are not explicit | An effective Lemma 3.4 on the Jung class would give explicit bounds. Hilbert-space analogue: sup B_m/B₁ = 2 − 2^{1−m} |
| M3 | **Uniformity in n.** Is there one degree b with sup_n γ_b(n) < ∞ over all finite-dimensional CAT(0) spaces? | If the infinite-dimensional obstruction claimed by Wang–Wu (hexagon:2612.02768, unverified) is a limit of finite-dimensional convex pieces, the answer is no |
| M4 | **Weakening (U).** Is a quantitative local condition enough? Is Q_ℓ-freeness the right obstruction? | Hilbert space contains every cube, yet has a large gap; the sharp obstruction is building-like (note, §3 sharpness) |
| M5 | **Dimension dependence of the construction.** The proof needs m > ℓ ≥ n + 1, and the degree grows with \|GL(2m, 𝔽₂)\| | Is growth of b(n) necessary? |
| M6 | Do the Γ_k of C₂ also work for some infinite-dimensional CAT(0) spaces? | Note, §6 |
| M7 | **Small clouds: product obstruction.** Exact projection identities are in `Projection.lean`. `SlowCloud.lean` excludes unrestricted `Cκ+c(β)` with cloud-independent `C`; `FixedDegreeObstruction.lean` now proves the parameterized path-family obstruction with cloud degree two and literal degree-four output graphs. The obstruction survives every fixed positive unrounded length, and the actual even-length `additivePrep` calculus-and-rounding operation under its room condition (`RoundingUpper.lean`, `FixedDegreeRounded.lean`). `ZigzagGraph.lean` realizes the known two-map estimate as an integer graph chosen before the target. | **Open target:** a modified product or explicitly restricted cloud/base family with an adequate inequality and proved degree reduction. The CAT(0) tensor bound has an exact `AdditiveProduct` instance but degree `4Qh` fails the current sufficient room condition. The conditional adapters remain available with `t≥192C` and room `Q≥2t(2b)^t`. See [the formal-gap continuation](SMALL-CLOUD-FORMAL-GAPS.md). No small cloud is newly certified. `PathSharp.lean` proves the family's sharp formulas for every size: inputs `κ=Q⌊n²/4⌋/2`, `β=⌊Q²/4⌋`, the path's own lower bound `dN(N+1)/12`, and zig-zag witness energy exactly `2−1/Q−2/(nQ)`. For targets with Izeki–Nayatani invariant `≤δ₀<1` no small cloud is needed: `isExpanderSeq_IN_of_real` turns any classical expander into one for the whole class, with bound `2γ/(1−δ₀)`; this restricts the target and says nothing about the Jung class. Under the current `roundAmplifier` room and seed requirements, canonical-path certificates cannot qualify: `routing_floor` forces their bounds to be `≥2τ²`. Meeting the rounding room condition alone does not meet the separate β-dependent seed inequality. |

## 4. Infrastructure

| # | Gap | Status |
| --- | --- | --- |
| I1 | CI for the Lean tree | `.github/workflows/c2-lean.yml` (build, no `sorry`, axiom audit, `Statements.lean`). First run is on the PR that adds it |
| I2 | `paper/c2-expanders.tex` predates the general-n results | Update its Lean section: Lemma 3.2 for all m, `theoremA_U`, `jungCn` |
| I3 | Conjectures C1–C5 (`Statements.lean`) | They elaborate, but nothing is proved. C1's axiom audit (`AxiomAudit.lean`) awaits the RH archive's identifiers |
