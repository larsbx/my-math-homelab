# Follow-on conjectures to ATG and the Alpöge RH proof

Six conjectures (C1–C6) prompted by two reported results of late 2026: Alpöge's Lean
proof of RH and GRH for Dirichlet L-functions, and OpenAI's arithmetic tensor geometry
(ATG). Statements, rationale and refutation tests are in [CONJECTURES.md](CONJECTURES.md).

**Neither result is accepted here.** Both are reported by sources this workspace has not
verified; the RH proof has no human referee and Clay lists RH as open; the ATG paper
itself has not been read, only its README abstract. Every conjecture is conditional on
the reports or is about where their methods lead.

| File | Content | Status |
| --- | --- | --- |
| `CONJECTURES.md` | C1–C6: statement, rationale, refutation, harness | prose |
| `Statements.lean` | C1–C5 as `Prop`s (C5 in Mathlib terms, C1–C4 over placeholders) | **not type-checked** |
| `AxiomAudit.lean` | `#print axioms` template for the RH archive (C1's first question) | identifiers to fill in |
| `checks/geometry.py` | C2: `V₁` via mean width, ATG bound, persistent-deficit search | tested; no cost oracle yet |
| `checks/heights.py` | C3: Weil height, adelic log-widths `W_v`, adelic log polytope `Π(S)` | tested; local ATG cost undefined |
| `checks/abc_quality.py` | C4: empirical `K(ε)` and slope against `1/ε` | `python3 abc_quality.py 5000` (~15 s) |
| `checks/zeta_frontier.py` | C5: Gonek ratio, Chebyshev bias | `python3 zeta_frontier.py 1000000` (<1 s) |
| `checks/axiom_audit.py` | C1: parse `#print axioms`; fail on Lean errors, missing theorems, non-standard axioms | tested on fixtures |
| `checks/test_checks.py` | self-tests for all harnesses | `cd checks && python3 -m pytest -q` |

Checks are stdlib-only Python. Next steps, in order of cost: run the axiom audit (C1),
extract the ATG cost model to give `persistent_deficits` an oracle (C2), extract the
non-archimedean ATG cost from the adelic comparison preprint (revised C3).

## Sources

- [Wikipedia: Alpöge's proof of the Riemann hypothesis](https://en.wikipedia.org/wiki/Alp%C3%B6ge's_proof_of_the_Riemann_hypothesis)
- [nasqret/riemann-rev](https://github.com/nasqret/riemann-rev): reading map; source of R2
- [Banks, arXiv 2612.09198](https://arxiv.org/abs/2612.09198): expository account (Dirichlet L-functions)
- [OpenAI ATG README](https://github.com/openai/math/blob/main/preprints/Arithmetic-tensor-geometry-December-11-2026/README.md): source of R3
- [Eto, Reading OpenAI's proof of abc](https://hexagonmath.org/2612.01760v1): self-described as primarily AI-generated

This directory is documentation, like `docs/research/all-pencils-f2`: not a locked
programme root, no claim namespace, not run by this repository's CI. If it grows into a
programme it moves to its own source repository and is imported through
`policy/source-locks.toml`.
