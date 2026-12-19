# Follow-on conjectures to ATG and the Alpöge RH proof

Six conjectures (C1–C6) prompted by two reported results of late 2026: Alpöge's Lean
proof of RH and GRH for Dirichlet L-functions, and OpenAI's arithmetic tensor geometry
(ATG). Statements, rationale and refutation tests are in [CONJECTURES.md](CONJECTURES.md).

**Neither result is accepted here.** Both are reported by sources this workspace has not
verified. The RH proof has no human referee, and Clay lists RH as open. The two ATG
preprints have been read (definitions and theorem statements, not proofs; see "The
extracted ATG model" in CONJECTURES.md). **Neither preprint claims RH, ERH or abc**:
those claims come only from secondary sources. Every conjecture is conditional on the
reports or is about where their methods lead.

| File | Content | Status |
| --- | --- | --- |
| `CONJECTURES.md` | C1–C6: statement, rationale, refutation, harness | prose |
| `Statements.lean` | C1–C5 as `Prop`s (C5 in Mathlib terms, C1–C4 over placeholders) | elaborates; checked by CI |
| `AxiomAudit.lean` | `#print axioms` template for the RH archive (C1's first question) | identifiers to fill in |
| `checks/geometry.py` | C2: `V₁` via mean width, the paper's Gaussian `W`, extracted cost oracle `ghz_value` | tested; C2 settled except its equality clause |
| `checks/heights.py` | C3: Weil height, adelic log-widths `W_v`, adelic log polytope `Π(S)` | tested |
| `checks/adelic.py` | C3: extracted local functionals `P_v`; `λ`-height on weighted GHZ tensors, all matrices (local Smith/SVD) and `⊗/⊕` trees | tested, including the preprint's example |
| `checks/threepoint.py` | C3′: Gromov point weights and the four-site obstruction (Proposition Q); support-functional candidate for `H`, `P_v` on free three-point tensors (W, little CW); proved bounds for `W` | tested; the candidate matches every tree |
| `checks/abc_quality.py` | C4: empirical `K(ε)` and slope against `1/ε` | `python3 abc_quality.py 5000` (~15 s) |
| `checks/zeta_frontier.py` | C5: Gonek ratio, Chebyshev bias | `python3 zeta_frontier.py 1000000` (<1 s) |
| `checks/axiom_audit.py` | C1: parse `#print axioms`; fail on Lean errors, missing theorems, non-standard axioms | tested on fixtures |
| `R5-PLANAR-AUDIT.md` | audit of R5's planar case (§4, §7–16): proof map, per-part verdicts, weakest links, minor defects | no demonstrable error; not verified |
| `CAT0-EXPANDER-TEST.md`, `checks/cat0_expanders.py` | R5 §11's implied metric statement: trees (δ = 0), girth obstruction for 2-dim cones, Grassmannian gap in Hilbert space and in a Bruhat–Tits building | no counterexample; hypothesis shown sharp |
| `R5-PORTS-CHECK.md`, `checks/r5_ports.py` | R5 §11.1.2–11.1.3 re-derived and checked step by step on trees, against Mendel–Naor | correct given Lemma 11.3; MN's published product bound would not suffice |
| `LEMMA113-CHECK.md`, `checks/lemma113.py` | Lemma 11.3's equality case: tuple-move connectivity (exhaustive), pair-level connectivity (union-find, m = 2; transvection certificate, m ≤ 4) | ✓; §11.1 now checked end to end |
| `C2-NOTE.md` | Standalone note for experts: Theorem A (universal expanders under (U)), Corollary C₂, full proofs, sharpness, verification table; `pandoc -s C2-NOTE.md -o C2-NOTE.tex` | written; argument credited to R5 §11.1 |
| `paper/c2-expanders.tex` (+ `.pdf`) | Pedagogical exposition of C₂: definitions with examples first, a roadmap, then every proof with its intuition and motivation, and a section on the Lean formalization; `latexmk -pdf c2-expanders.tex` | draft, 23 pp.; authors to be added |
| `CITED-FACTS-CHECK.md`, `checks/cited_facts.py` | C₂'s two cited facts at source: ultralimit dimension bound (corrected citation, direct proof via the Jung criterion), R5 §4.4 cube filling line by line | ✓ both hold |
| `lean/` (`C2Core`), `checks/lean_certs.py` | Lean 4 + Mathlib proofs of C₂'s finite core: Lemma 2.1, Lemma 3.2 in full (m ≤ 4: certificate, transitivity, orbit argument, averaging), Lemma 3.1 for type (k, 1), coordinate dimensions, Lemma 3.3 (the isometric cube), CAT(0) ⇒ (P1) and its equality case (P1′), R5 §4.4 (cube filling: rectangle step and the stagewise filling), Jung constants. Not built by CI | ✓ builds, standard axioms only |
| `checks/cayley_search.py` | C₂ clouds: Cayley-generator search over small groups (cyclic, dihedral, Sₙ, AGL₁(p), SL₂(p), PSL₂(p)). Brackets the cloud bound β: exact Euclidean witness and Euclidean-cone ratio below, canonical-path bound (valid in every metric space, `hasBound_of_routing`) above; reports Theorem A's (b, γ) for each amplifier: (2h, 5292·max(1, β)) by exact replacement, (2h, 876·max(1, β)) by rounded replacement, with the cloud size each needs | tested; `python3 cayley_search.py psl2 7 --h 4` |
| `checks/test_checks.py` | self-tests for all harnesses | `cd checks && python3 -m pytest -q` |

Checks are stdlib-only Python. Next steps, in order of cost:
1. Run the axiom audit (C1).
2. Find a primary source for the reported ERH and abc claims, if one exists.
3. R5's planar case is audited in [R5-PLANAR-AUDIT.md](R5-PLANAR-AUDIT.md): no
   demonstrable error, not verified. Its implied metric theorem is tested in
   [CAT0-EXPANDER-TEST.md](CAT0-EXPANDER-TEST.md): consistent with every known constraint,
   and it would give universal expanders for all CAT(0) spaces of dimension ≤ n.
   §11.1.2–11.1.3 check out ([R5-PORTS-CHECK.md](R5-PORTS-CHECK.md)), and so does Lemma
   11.3's connectivity step ([LEMMA113-CHECK.md](LEMMA113-CHECK.md)). The corollary C₂,
   universal expanders for all CAT(0) spaces of dimension ≤ 2, is written up for experts
   in [C2-NOTE.md](C2-NOTE.md), and its two cited facts check out at source
   ([CITED-FACTS-CHECK.md](CITED-FACTS-CHECK.md)). Its finite core is proved in Lean
   ([lean/README.md](lean/README.md)), including all of Lemma 3.2 for m ≤ 4: B₁ = 1 and
   B_m = m force d² = r on class r, for any map into a space with unique midpoints and
   (P1). Lemma 3.3 follows: B₁ = 1 and B₄ = 4 give an
   isometric Q₃. CAT(0) spaces, defined by comparison
   triangles, have unique midpoints and satisfy (P1), so this holds in every CAT(0)
   space. Its equality case (P1′) is proved too, without angles. So is R5 §4.4 in
   full: an isometric Qₙ spans an isometric solid [0,1]ⁿ (`CAT0.cube_fill`), so
   B₁ = 1 and B₄ = 4 give an isometric solid cube (`cube_4_3_fill`). So is
   Corollary B's Jung step for n = 2 (`cube_4_3_jung`): the cube's vertex
   tetrahedron has rad² ≥ 3/4 > c₂²·diam² in the whole space. And Lean's B is the
   note's class mean (`B_class_mean`). What is left is analytic (ultralimits, Lemma
   3.4, the assembly of Theorem A) or cited (the Jung criterion, Kleiner dimension). C₂ is now
   *stated* in Lean (`JungC2`, Jung form), with checks that its class is non-empty and
   that J/N has bound 1. Its definitions need independent review before a proof of it
   can be cited as C₂: see "Definitions to review" in [lean/README.md](lean/README.md).
   (P2) is proved for complete CAT(0) spaces (`CAT0.p2`),
   and so is Lemma 5.1 (`CAT0.lazy_cesaro`). So is Lemma 5.2, as a graph statement with Γ′ independent of the space (`lemma52`). So is Lemma 4.2, rounding (`round_bound`), and Lemma 4.1 from Lemma 3.4's gap (`lemma41_of_gap`, vertex laws included). So is Theorem A's assembly from Lemmas 4.1, 4.2 and 5.2 (`theoremA`), with Lemma 3.4's gap as its one hypothesis, and `jungC2_of_gap` reduces C₂ (Jung form) to that gap. Lemma 3.4 (m = 4) is now proved too (`lemma34`), with ultralimits of rescaled metric spaces built here (Mathlib has none), and with it **C₂ in Jung form (`jungC2`)**, using only Lean's standard axioms. What remains is review: of the definitions (`lean/README.md`, "Definitions to review"; `CAT0` first) and of the cited translation from the Jung bound to Kleiner dimension [CL10]. Expert review of the analytic steps (Lemmas 3.4 and 5.2) is deferred.

## Sources

- [Wikipedia: Alpöge's proof of the Riemann hypothesis](https://en.wikipedia.org/wiki/Alp%C3%B6ge's_proof_of_the_Riemann_hypothesis)
- [nasqret/riemann-rev](https://github.com/nasqret/riemann-rev): reading map; source of R2
- [Banks, arXiv 2612.09198](https://arxiv.org/abs/2612.09198): expository account (Dirichlet L-functions)
- [OpenAI ATG README](https://github.com/openai/math/blob/main/preprints/Arithmetic-tensor-geometry-December-11-2026/README.md)
- [OpenAI, Arithmetic tensor geometry (LaTeX source)](https://github.com/openai/math/blob/main/preprints/Arithmetic-tensor-geometry-December-11-2026/build/main.tex): R3, read
- [OpenAI, Adelic comparison for tensors and Hodge filtrations (LaTeX source)](https://github.com/openai/math/blob/main/preprints/Adelic-comparison-for-tensors-and-Hodge-filtrations-December-11-2026/build/main.tex): R4, read
- [OpenAI, Euclidean geometry in the asymptotic spectrum of tensors (LaTeX intro)](https://github.com/openai/math/blob/main/preprints/Euclidean-geometry-in-the-asymptotic-spectrum-of-tensors-November-24-2026/build/intro.tex): R5, introduction read
- [Botero, Christandl, Fraser, Leigh, Nieuwboer, On quantum functionals for higher-order tensors (arXiv 2604.18283)](https://arxiv.org/abs/2604.18283): laminar quantum functionals anchor new spectral points
- [Alman, Li, Pratt, The edge of the asymptotic spectrum of tensors (arXiv 2604.01386)](https://arxiv.org/abs/2604.01386)
- [Vrana, Zuiddam, The asymptotic spectrum of tensors is connected (arXiv 2611.34664)](https://arxiv.org/abs/2611.34664)
- [Christandl, Vrana, Zuiddam, Universal points in the asymptotic spectrum of tensors (JAMS 2023)](https://arxiv.org/abs/1709.07851): quantum functionals equal support functionals on free tensors
- [Eto, Reading OpenAI's proof of abc](https://hexagonmath.org/2612.01760v1): self-described as primarily AI-generated

This directory is documentation, like `docs/research/all-pencils-f2`: not a locked
programme root, no claim namespace, not run by this repository's CI. If it grows into a
programme it moves to its own source repository and is imported through
`policy/source-locks.toml`.
