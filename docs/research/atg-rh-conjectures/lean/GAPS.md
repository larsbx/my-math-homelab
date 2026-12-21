# Open gaps in the C₂ / Corollary B formalization

A register of what is **not** established, for future work. Each entry says what is missing,
why it matters, and where to start. Proved results are listed in [README.md](README.md).

**State (19 December 2026).** Proved in Lean, using only the standard axioms:
- `theoremA_U`: Theorem A for every class of complete CAT(0) spaces with (U).
- `jungCn`, `jungCn_esk`: Corollary B in Jung form, for every n.
- `jungC2`: C₂.

## 1. Formal gaps: statements we rely on but have not proved in Lean

| # | Gap | Needed for | Status / next step |
| --- | --- | --- | --- |
| F1 | **dim ≤ n ⇒ Jung bound** (Lang–Schroeder 1997; one half of CL10 Thm 1.3), with Kleiner's geometric dimension | Corollary B stated with *dimension* rather than the Jung bound. Without it, the Lean theorems are about `JungCAT0 n` | Cited. Plan in [KLEINER-PLAN.md](KLEINER-PLAN.md): K0 sources → K1 typed hypothesis (≈ 1 day) → K2–K4 angles, links, cones, CAT(1), Lang–Schroeder (months) |
| F2 | Kleiner's geometric dimension = sup of topological dimensions of compact subsets | Reading "dim" as topological dimension | Cited, only as quoted by CL10. Optional milestone K5; Mathlib has no covering dimension or Lebesgue covering theorem |
| F3 | Lemma 3.1 for all types, B_{r+s} ≤ B_r + B_s | Completeness of the note's §3 only; the proof uses type (k, 1) | Not formalized. Average Lemma 2.1 over (r, s) quadrilaterals as in `CoordCert.step_le` |
| F4 | Full Flat Triangle Lemma (interior points, isometric convex hull) | Nothing in the proof: only the side-to-side form (`CAT0.p1_eq`) is used | Not formalized |
| F5 | The note's Lemma 3.2 proof (Claim T, tuple moves) as written | Nothing: Lean uses a different proof (Steinberg commutators, `GenCert.generate`) | The note's §3 could cite the Lean argument instead |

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
| M7 | **Small clouds: product obstruction.** `Projection.lean` transfers every balanced-replacement bound `γ` to a base bound `γ/2`, and every standard zig-zag bound to the same base bound. Exact two-state bases with complete clouds (`β=1`) exclude a uniform one-step coefficient below `2` and `1`, respectively. `SlowCloud.lean` also excludes an absolute `C` in `Cκ+c(β)` for all clouds; a separate exact path-family argument keeps cloud degree two. PR #56's worst-case `1/t` lower rate remains relevant. | **Open target:** a modified product or explicitly restricted cloud/routing/base family, with a proved degree-resetting bound. `AdditiveProduct.amplifier` supplies conditional assembly: `t≥192C`, bound `24C+2c(β)`, room `Q≥2t(2b)^t`. The all-metric Cartesian bound `4κ+4β` is valid but does not reset degree. See [the obstruction and obligations](SMALL-CLOUD-OBSTRUCTION.md). No small cloud is newly certified. Nor can any be certified by canonical paths, at any size: with room, every routing bound is `≥ 2τ²` (`routing_floor`), so the cloud's bound must be proved on the CAT(0) class itself. |

## 4. Infrastructure

| # | Gap | Status |
| --- | --- | --- |
| I1 | CI for the Lean tree | `.github/workflows/c2-lean.yml` (build, no `sorry`, axiom audit, `Statements.lean`). First run is on the PR that adds it |
| I2 | `paper/c2-expanders.tex` predates the general-n results | Update its Lean section: Lemma 3.2 for all m, `theoremA_U`, `jungCn` |
| I3 | Conjectures C1–C5 (`Statements.lean`) | They elaborate, but nothing is proved. C1's axiom audit (`AxiomAudit.lean`) awaits the RH archive's identifiers |
