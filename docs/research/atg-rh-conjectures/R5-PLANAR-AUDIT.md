# Audit: R5's planar case (spectral flats of dimension ≥ 2)

**Subject.** OpenAI, *Euclidean geometry in the asymptotic spectrum of tensors*, 24 Nov 2026
(R5 in [CONJECTURES.md](CONJECTURES.md)). Unrefereed. `thm:flats` claims spectral flats of
every dimension over every field. Dimension 1 follows from `thm:extension` (§3), checked
earlier; see C3, Proposition Q. This audit covers dimension ≥ 2, the only part of R5 that
is new on spectral points. Its wire metrics fail the four-point condition, so no singleton
or laminar quantum functional realises them.

**Sources audited.**
- `paper.pdf`: 86 pp., created 2026-11-24, SHA-256 `7800f8d8…e5`. Its `pdftotext -layout`
  rendering is SHA-256 `477e8489…fe9`; line numbers below (`L1234`) refer to that rendering.
- The LaTeX in `build/` matches the PDF except that it lacks §11 and three lemmas: see
  "Packaging" below.

## Verdict

**No demonstrable error found.** The planar case is a long chain of individually plausible
steps, and no reviewer could break any link. But it is not verified. About a quarter of the
load-bearing combinatorics was only skimmed, every constant is non-effective, and the
chained confidence is well below any single link's. Treat R5's planar claim as **open but
not refuted**.

Even if correct, it does not answer the explicit-construction question. Every step is
existential: compactness, ultralimits, Strassen duality, and a proof by contradiction.

## How the proof runs (k = 1)

Assume no spectral plane exists over a finite field `F` (§7, field transfer). Then:
1. **§4 + §7 — square exclusion.** Every spectral space embeds in a complete CAT(0) one
   (Thm 4.3). Near-realisations of the unit square's six distances, at any scale, are
   uniformly excluded (ε = ε(F) > 0, non-effective).
2. **§8–9 — routing.** The exclusion forces local Euclidean coordinates in the ultralimit:
   a strip R × [0, ε] would contain an ε-square. That yields an exact multidirectional
   routing identity over `F` with a combinatorial charge.
3. **§10 + §14 — tagged permutations.** Tagged-permutation gates get approximations with a
   price gap (§10). An exact descent shrinks any trivalent network by a factor `h^a` per copy
   using those gates (§14).
4. **§11–13 — port graphs and compression.** Square exclusion gives bounded-degree graphs
   with a Poincaré inequality into every admissible CAT(0) space (§11, via the
   `Gr(4, F₂⁸)` graph, 200,787 vertices, degree 450). Metric inequalities give exact wire
   identities (§12), and a wire network compresses by `4^{−T}` in energy (§13).
5. **§15 — amortized simulation.** `q` copies of any tick of size `V = 2^w` with few pins
   are approximated at size `qV/w^A`, with gap `V^{1−o(1)}`.
6. **§16 — diagonal.** A grid of universal weighted-RAM ticks runs, within its own time
   budget, the evaluator of its compressed copy. That gives `Z(a) − Ẑ(a) = I` while
   `H(Z(a) − Ẑ(a)) < H(I) = 2RE`. Contradiction.

So the theorem is a hierarchy-style lower bound in disguise: wherever spectral flats stop,
universal computation would admit a polylogarithmic amortized speed-up, which
diagonalisation forbids. The hypothesis enters only through the exclusion of step 1. The
§15–16 reviewer confirmed that dropping it leaves no saving, so the argument does not
"prove too much".

## Findings by part

Five independent readings of the PDF text; each reviewer reported only line-cited issues,
and the coordinator re-checked every concrete flag against the source.

| Part | Main claims | Verdict | Confidence | Read line by line |
| --- | --- | --- | --- | --- |
| §4, §7 geometry | shifted crossing (Thm 4.1), CAT(0) (Thm 4.3), rectangle/cube filling, cube exclusion | sound | 85–90 % | all but Wick signs, formal series |
| §8–9 routing | substitution (Lemma 8.2), local coordinates (Lemma 9.5), protocol (Thm 9.2) | no error | 65–90 % | §8, §9.1, §9.3–9.5 |
| §10, §14 tagged permutations | Thm 10.1, Prop 14.1 | no error | medium–high | exponent arithmetic, inductions |
| §11–13 compression | port graphs (Prop 11.2, Lemma 11.3), Thm 12.1, Thm 13.1 | no error | 70–95 % | §11.1, §12, §13.3–13.5 |
| §15–16 diagonal | Thm 15.1, lens, grid reuse, final contradiction | no error | 75–85 % | all but Lemma 16.1's proof |

**Weakest links** (sketched in the paper, not verified here):
- Lemma 11.3's connectivity argument (L2900–2912), the crux of the port graphs; η is
  non-effective.
  Now checked by machine for m ≤ 4 ([LEMMA113-CHECK.md](LEMMA113-CHECK.md)), as is the rest of
  §11.1 ([R5-PORTS-CHECK.md](R5-PORTS-CHECK.md)). §11 is no longer a weak link.
- Lemma 13.2's tag-offset and role counting (L3365–3395).
- Prop 9.3's neighbourhood/finite-subcover step (L1901) and the stopping-rule round bounds
  (L1944–1968).
- Lemma 16.1's proof (L4211–4289) and the claim that the exponents `c₀, c₁, c₂` do not
  depend on `A` (L4096–4208). The time budget rests entirely on that claim.

**Minor defects found** (none affects validity):
- L4105: the sample choice `P = ⌊D*/(Q²√w)⌋` meets `P·w^c = o(V)` for every `c` only if
  `Q` outgrows every power of `w`. That is unstated, but fixable because `Q` is only an
  upper bound (e.g. `Q = 2^{√w}`).
- L3704 vs L3777: Prop 14.1 states `log₂ d = O((log h)²)`, but its proof gives
  `d = h^{O(1)}`. The statement is just weaker than what the proof shows.
- False alarm: Lemma 9.5(3) reads one-sided in the PDF text, but the LaTeX
  (`protocol.tex:370`) has `|v_i − ⟨z_c − z_b, α⟩₊| ≤ η`.

**Packaging.** The released LaTeX `build/` omits §11 and leaves `sec:ports`, `def:ports`,
`lem:compressor-slots`, `lem:slack-compaction` and `lem:subdivision` undefined. The
compiled PDF contains them, so it is the authoritative text.

## Context a reader should weigh

- **Citations of extraordinary claims.** R5 cites "Claude (Anthropic), *A 2^{o(n)} time
  algorithm for 3-SAT*" (Hexagon 2610.00577, [12]) and "OpenAI, *The Exponential Time
  Hypothesis is False*" (Oct 2026, [23]). Both are for related compression and crossing
  methods (L153, L209, L794, L3172), not as premises. The crossing construction (Thm 4.1)
  is reproved in full. Still, R5's §10–14 machinery belongs to the same family as these
  unrefereed ETH-refuting claims, so an error common to that family would likely
  propagate.
- **An implied metric theorem to test.** §11 uses nothing spectral beyond CAT(0), closure
  under rescaled ultralimits and cube exclusion. It therefore implies the following
  statement: *a family of complete CAT(0) spaces closed under rescaled ultralimits and
  uniformly excluding the `(k+1)`-cube has common bounded-degree expanders.* For k = 1
  this is plausible: the spaces are tree-like, and trees embed in L¹. For larger k it
  should be checked against Kondo's CAT(0) spaces, which defeat some expander families,
  and against the Mendel–Naor programme. This is the cheapest independent test of R5. It is now tested in
  [CAT0-EXPANDER-TEST.md](CAT0-EXPANDER-TEST.md): no counterexample, and Lemma 11.3's
  hypothesis is sharp (η = 0 in a Bruhat–Tits building).
- **Non-effectivity.** ε in step 1, η in Lemma 11.3 and the routing menus all come from
  compactness. No quantity in the proof can be computed, so numerical spot checks of the
  core are impossible.

## Method and limits

The audit used five parallel readings, each scoped to one part and asked to separate
"error" from "could not verify". Every concrete flag was then re-checked here against
`paper.txt` or the LaTeX: L4105, L3704/3777, Lemma 9.5(3), refs [12] and [23], and the
Grassmannian counts. Reviewer confidence figures are their own estimates, not
measurements. Nothing here is a referee report. An expert should look at the four weakest
links above first.
