# Conjectures C1–C6

Each entry gives the statement, why it is plausible given the reported results, the test
that would refute it, and the harness here. "Reported" means the claim exists in the
sources listed in [README.md](README.md) and has not been checked by this workspace.

Notation: `S ⊂ ℝ^d` finite, `q` the index alphabet size, `V₁` the first intrinsic volume
(`V₁ = ½·Per` in ℝ², `V₁ = length` for a segment), `rad(n) = ∏_{p|n} p`.

## Reported inputs

| # | Input | Status |
| --- | --- | --- |
| R1 | Alpöge (20 Nov 2026): Lean proof of RH and GRH for Dirichlet L-functions | kernel-checked by third parties; no human referee; Clay: open |
| R2 | The R1 route depends on Ferrero–Washington (μ = 0, abelian fields over ℚ), "cited in neither edition" | reported by the riemann-rev map |
| R3 | OpenAI ATG (11 Dec 2026): sharing an index among planar `S` costs ≳ `½·Per(conv S)·log₂ q` | README abstract only; paper not read |
| R4 | OpenAI: an "adelic comparison theorem" applies R3 over a number field and its completions; claimed ERH and abc | secondary expositions, partly AI-generated |

## C1 — Iwasawa μ is the bottleneck for GRH over number fields

> For a number field `K` and prime `p`, `μ_p(K_∞^{cyc}/K) = 0 ⟹ GRH` for every
> finite-order Hecke L-function of `K`.

- **Why:** if R2 is right, μ = 0 is the one input special to abelian fields over ℚ. If
  nothing else is special to ℚ, Iwasawa's μ-conjecture becomes the obstacle.
- **Refuted by:** a second step in the R1 proof that is specific to ℚ (class number one,
  the explicit cyclotomic units, the archimedean shape of `ℚ ⊗ ℝ`).
- **First check:** does the formal proof take μ = 0 as an axiom? `AxiomAudit.lean` +
  `checks/axiom_audit.py`, which also fails on any Lean error and on any named theorem
  without a report. A clean audit means it is formalized; then locate its use.

## C2 — the ATG bound is the first intrinsic volume in every dimension

> `cost(S, q) ≥ (1 − o(1))·V₁(conv S)·log₂ q` for `S ⊂ ℝ^d`, with equality to leading
> order iff `S` is in convex position.

- **Why:** `½·Per = V₁` in ℝ², and `V₁` is the only intrinsic volume that is positive on
  segments and stable under adding interior points; both are properties the planar bound has.
- **Refuted by:** a configuration in ℝ³ whose relative gap `1 − cost/(V₁·log₂ q)` stays
  bounded away from 0 as `q → ∞`. A finite-`q` shortfall that vanishes relative to `log q`
  is allowed; `persistent_deficits` flags only candidates with a gap along a growing tail.
- **Harness:** `checks/geometry.py` computes `V₁` from the mean width and is tested
  against Cauchy's formula, segments and the unit cube (`V₁ = 3`). **Missing:** a cost
  oracle; it must be extracted from the ATG paper.

## C3 — the adelic sum of local widths is a height

### Definition of `W_v`

Let `S = (s_0, …, s_m)` with `s_i ∈ (K^*)^d`. At each place `v` take the **log image**
`L_v(s) = (log|s_1|_v, …, log|s_d|_v) ∈ ℝ^d` and set

> `W_v(S) := V₁(conv L_v(S))`,  `Π(S) := Σ_v n_v · conv L_v(S)`  (Minkowski sum).

The definition is the same at every place: the C2 width of a point set in `ℝ^d`. At `p`
the log image is `−v_p(·)·log p`, so `conv L_p(S)` is the valuation (Newton) hull. Only
finitely many places contribute: at `p` where every coordinate is a unit, `L_p(S) = {0}`.
`Π(S)` is the **adelic log polytope**.

### What the definition gives (proved; tested in `checks/test_checks.py`)

Write `S^u = [s_0^u : … : s_m^u]` for `u ∈ ℤ^d`, with `s^u = ∏_j s_j^{u_j}`. Over `ℚ`
(`n_v = 1`; over `K` multiply by `[K:ℚ]`):

1. **Support function = height.** `h_{Π(S)}(u) = h(S^u)` for `u ∈ ℤ^d`.
   *Proof:* `h_Π(u) = Σ_v max_i ⟨u, L_v(s_i)⟩ = Σ_v max_i log|s_i^u|_v`, the Weil height.
2. **Torus invariance.** `Π(λS) = Π(S)` for `λ ∈ (K^*)^d`: each local hull translates by
   `L_v(λ)`, and `Σ_v L_v(λ) = 0` is the product formula. Also `0 ∈ Π(S)`.
3. **Adelic width (Theorem B).** `Σ_v W_v(S) = V₁(Π(S))`, by Minkowski additivity of `V₁`;
   in the plane `= ½∫_0^π H(u_θ) dθ` (Cauchy), with `H(u) = h_Π(u) + h_Π(−u)` positively
   homogeneous and `H(u) = h(S^u) + h(S^{−u})` at `u ∈ ℤ^d`: the adelic width is the
   mean two-sided monomial height.
4. **Theorem A (`d = 1`).** `Σ_v W_v(S) = h(S) + h(S^{−1})`, hence
   `(1 + 1/m)·h(S) ≤ Σ_v W_v(S) ≤ (m + 1)·h(S)`. The upper end is reached asymptotically
   by `[1 : a : b]`, `a < b` coprime and close; for `m = 1` it is exactly `2h`.

### Consequence: the original statement was wrong

The literal form `Σ_v W_v = h + O(1)` is **false**: it is off by the factor 2 on `P¹`,
and for `m ≥ 2` the ratio is not even constant. What holds is item 1, exactly and with
no `O(1)`: the adelic log polytope's support function *is* the height of monomial images.
So the conjectural content of C3 is entirely in the cost, not the width:

> **C3 (revised).** The ATG cost of `S` at `v` satisfies `cost_v(S, q) ~ W_v(S)·log₂ q`,
> so the adelic ATG cost is `V₁(Π(S))·log₂ q = ½∫ (h(S^u) + h(S^{−u})) du · log₂ q`.

Doing this at each place is C2 applied to log images. The non-archimedean ATG cost is
defined only in the adelic comparison preprint, which has not been read here.

### abc in this language

For coprime positive `a + b = c` with `a < b`, and `S = (a, b, c)` with `d = 1`:
`W_∞ = log(c/a)`, `Σ_p W_p = log(abc)`, and the primes with `W_p > 0` have
`Σ log p = log rad(abc)`. abc says `log c ≤ (1 + ε)·(that support) + O_ε(1)`: the
largest height of an additive triple is controlled by where `Π` is spread, not by how
far. This is the form to compare against the ATG abc proof.

- **Consequence for Vojta:** Vojta needs heights of points on varieties, and item 1
  realises those as support functions of one polytope. A Vojta-type inequality becomes a
  lower bound on `Π` restricted to the image of the variety under `L`. This is untested.
- **Harness:** `checks/heights.py`: `W`, `adelic_width`, `adelic_support`, `support`;
  `d ≤ 2` exact, `d = 3` by quadrature.

## C4 — effective abc with `log K(ε) = O(1/ε)`

> `c < K(ε)·rad(abc)^{1+ε}` for coprime `a + b = c`, with `K(ε) ≤ exp(A/ε)`.

- **Why:** a combinatorial cost bound with explicit constant ½ should yield explicit,
  single-exponential constants, as Mason–Stothers does over `ℂ[t]`.
- **Refuted by:** extracting the constant from the formal library and finding it worse.
- **Harness:** `checks/abc_quality.py` computes empirical lower bounds for `K(ε)`.
  At `c ≤ 5000`: `K(0.05) ≥ 15.9`, `K(0.5) ≥ 1.44`; the fitted slope of `log K` against
  `1/ε` is 0.107. Small-range data only; it constrains nothing yet.

## C5 — what RH does not settle

Old conjectures, newly the frontier if R1 stands:

| | Statement | Harness |
| --- | --- | --- |
| C5a | all nontrivial zeros simple | `Statements.lean` |
| C5b | LI: positive ordinates ℚ-linearly independent | `Statements.lean`; zeros need mpmath/LMFDB |
| C5c | Gonek: `M(x) = O(√x·(log log log x)^{5/4})` | `checks/zeta_frontier.py` |
| C5d | Chebyshev bias density `δ(4;3,1) ≈ 0.9959` (needs GRH + LI) | `checks/zeta_frontier.py` |

To `x = 10⁶`: max Gonek ratio on `[10⁴, 10⁶]` is 0.577 (at 24185); bias shares are
0.9952 (natural) and 0.9579 (logarithmic, dominated by ties at small `x`).

## C6 — proof compression

> There is a human-readable proof of R1 of ≲ 100 pages using only Mathlib results and μ = 0.

- **Why:** the compact rewrite is ~150× shorter (17.4M → ~113k lines).
- **Against:** the reported human expositions run to ~700 pages each.
- **Refuted by:** a referee-grade account that needs substantially more.
