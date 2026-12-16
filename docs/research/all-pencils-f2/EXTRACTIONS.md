# Pure extractions for Lean

Source: Gowers-U4-F2 Frontier Map v1.0. Companion skeleton: `AllPencils.lean`.

Selection rule: a statement is included only if it is (i) pure mathematics with a complete
proof in the notes, (ii) independent of any reading of the literature, and (iii) still
load-bearing or reusable. Everything source-traced, estimated or modelled is excluded
(list at the end).

Setting: `S ≤ Mat_{m×n}(𝔽₂)`, `B(S) = 𝔼_{A∈S} 2^{-rank A}`,
`ρ(S) = min_{U,W} codim U + codim W + dim res_{U,W}(S)`.

## Three design decisions

1. **`ρ` is a definition, not a theorem.** Define it by the two-subspace formula. Its
   identification with slice/partition rank of the 3-tensor is a cited fact; formalizing
   it buys nothing for this development.
2. **`B` is the rank average.** `Pr_{x,z}[xᵀAz = 0 ∀A∈S]` is an optional lemma (E1).
3. **No induction for dim ≤ 3.** The notes prove the theorem by "proper amortized step +
   telescoping". At this size a direct split on `(dim S, ρ(S))` is shorter:

   | dim | ρ | needed | why |
   |---|---|---|---|
   | any | 1 | `B ≤ 3/4` | B1 |
   | 2 | 2 | `Σ ≤ 5/4` | not all three rank one (else ρ = 1) |
   | 3 | 2 | `Σ ≤ 7/2` | trivial: every nonzero rank ≥ 1 |
   | 3 | 3 | `Σ ≤ 19/8` | B3 (the only hard case) |

   with `Σ = Σ_{A≠0} 2^{-rank A}`, `B = (1+Σ)/2^{dim S}`.

## Tier 0 — infrastructure

| # | Statement | Route |
|---|---|---|
| I1 | `ρ(S) ≤ dim S` | `U = W = ⊤` |
| I2 | `ρ(S) = 0 ↔ S = 0` | cost 0 forces `U = W = ⊤`, `res = 0` |
| I3 | `S ≤ T ⟹ ρ(S) ≤ ρ(T)` | `res` is monotone |
| I4 | `ρ(PSQ) = ρ(S)`, `B(PSQ) = B(S)` for `P, Q` invertible | transport `U, W` |
| I5 | `ρ(S) ≤ dim colSpace(S)`, `≤ dim rowSpace(S)` | `U = colSpace(S)^⊥`, `W = ⊤`, `res = 0` |

I4 is not in the notes as a lemma but every "after row/column change" step uses it.

## Tier A — rank-one (Segre) geometry

| # | Statement | Field | Route |
|---|---|---|---|
| A1 | `rank A = 1 ↔ A = uvᵀ`, `u, v ≠ 0` | any | column space is a line |
| A2 | `Σ_{i<k} uᵢvᵢᵀ = 0 ⟹ dim⟨uᵢ⟩ + dim⟨vᵢ⟩ ≤ k` | any | `UVᵀ = 0`, rank–nullity |
| A3 | `u,u',v,w ≠ 0`: `rank(uvᵀ + u'wᵀ) ≤ 1 ↔ u = u' ∨ v = w` | 𝔽₂ | A2 with k = 3, or a 2×2 minor |
| A4 | four distinct nonzero vectors span dim ≥ 3 | 𝔽₂ | a plane has 3 nonzero points |
| A5 | four distinct rank-one matrices with sum 0 contain a pair with rank-one sum | 𝔽₂ | A2 (k = 4) + A4 + A3 |
| A6 | `dim S = 3` with four distinct rank-one members has a ruling pair | 𝔽₂ | collinear triple → A3; else 4-arc, sum 0 → A5 |
| A7 | ruling pair in `S` ⟹ `ρ(S) ≤ dim S − 1` | 𝔽₂ | `R = u⊗V₀`: take `U = u^⊥`, `W = ⊤` |

A6 needs one Fano fact: four points of `PG(2,2)` with no three collinear sum to zero
(they are the complement of a line: `c, c+a, c+b, c+a+b`).

A2 is the reusable one. Over a general field A3 reads "`u ∥ u'` or `v ∥ w`".

## Tier B — the inequality

| # | Statement | Route |
|---|---|---|
| B1 | `ρ(S) = 1 ⟹ B(S) ≤ 3/4`, equality iff `S = ⟨A⟩`, `rank A = 1` | one of codim U, codim W, res is 1; row/column-supported gives all ranks 1 and `B = ½ + 1/(2\|S\|)` |
| B2 | `dim S = 2, ρ = 2 ⟹ B ≤ (3/4)²` | A3 + I5 |
| B3 | `dim S = 3, ρ = 3 ⟹ B ≤ (3/4)³` | below |
| B4 | **`dim S ≤ 3 ⟹ B(S) ≤ (3/4)^{ρ(S)}`** | table above |
| B5 | equality in B4 iff `S = ⟨uᵢvᵢᵀ⟩` with `(uᵢ)`, `(vᵢ)` each independent | B1–B3 equality cases + I4 + C1, C2 |

B3, with `k` = number of rank-one members:
- `k ≤ 2`: `Σ ≤ 2·½ + 5·¼ = 9/4`.
- `k ≥ 4`: A6 then A7 give `ρ ≤ 2`, contradiction.
- `k = 3`: no ruling pair (it would make a fourth rank-one member), so the three are a
  basis `uᵢvᵢᵀ` with pairwise sums of rank 2. I5 forces `(uᵢ)` and `(vᵢ)` independent, so
  the total sum has rank 3: `Σ = 3/2 + 3/4 + 1/8 = 19/8`.

The `k = 3` step needs the rank-3 conclusion: a total of rank 2 would give `Σ = 5/2 > 19/8`.

## Tier C — calibration

| # | Statement | Route |
|---|---|---|
| C1 | `ρ(⟨E₁₁,…,Eₙₙ⟩) = n` | direct, below |
| C2 | `B(⟨E₁₁,…,Eₙₙ⟩) = (3/4)ⁿ` | product over coordinates |
| C3 | `#{(M₁..Mₙ) : ρ < n} / 2^{n³} ≤ 42·n²·2^{-(n²−n+1)}` | union bound + D1 |
| C4 | `𝔼 bias = 2^{-n}(3 − 3·2^{-n} + 2^{-2n})` for a uniform pencil | `𝔼\|ker M\| = 2 − 2^{-n}` |

C1 without slice-rank theory (new; not in the notes, which cite it): fix `U, W` of
codimension `a, b`. `c ∈ K := ker(c ↦ Σ cᵢEᵢᵢ|_{U×W})` iff `c∘z ∈ U^⊥` for all `z ∈ W`.
Put `W` in reduced echelon form with pivots `P`, non-pivots `Q` (`|Q| = b`). If `c|_Q = 0`
then `c∘w_p = c_p e_p ∈ U^⊥` for each pivot `p`, and at most `a` of the `e_p` lie in `U^⊥`.
So `dim K ≤ a + b`, i.e. `a + b + dim res ≥ n`. Any field.

C3 ingredients: for fixed `U, W, K` with `dim K = k`, `Pr[K ⊆ ker L_{U,W}] = 2^{-abk}`;
Gaussian binomial `≤ 3.47·2^{j(n−j)}`; `3.47³ < 42`. This is the heaviest item; do it last.

C4's concentration statement (`arank = n − log₂3 + o(1)` w.h.p.) is asymptotic and not
worth formalizing; the exact expectation is.

## Tier D — bookkeeping (proved in the skeleton)

| # | Statement |
|---|---|
| D1 | `p,q ≥ 0`, `p+q < n`, `n ≥ 2`: `E(p,q) ≤ −n²+n−1`, via `E = −n²+n−1 − (r−1)pq − r(n−2)(n−1−r)`, `r = p+q` |
| D2 | threshold: `r ≤ C·L ⟹ p^{K r} ≤ (p^L)^{K C}` |
| D3 | affine stages `r' ≤ a r + b L` preserve `r ≤ C·L` |
| D4 | `β·(β·(β+1)) = β³+β²` (exponent composition only) |

D1's factored form is cleaner than the notes' version and makes the equality cases
`(0,0), (0,n−1), (n−1,0)` immediate.

## Optional

| # | Statement |
|---|---|
| E1 | `B(S) = #{(x,z) : xᵀAz = 0 ∀A∈S} / 2^{m+n}` |

## Suggested order

I1–I5 → A1, A2 → A3, A4 → A5 → A6, A7 → B1, B2 → B3 → B4 → C2, C1 → B5 → D1 → C3.

## Excluded, and why

| Item | Reason |
|---|---|
| `ρ` = partition rank of the tensor | cited standard fact; made a definition |
| "proper amortized step" + telescoping | superseded by the direct case split for dim ≤ 3 |
| `dim S ≥ 4` | open |
| "linear rank budget ⟹ polynomial U⁴" as a theorem about the pipeline | its hypothesis is a reading of a paper; only the arithmetic (D2, D3) is pure |
| `F_HL(β) = β²(β+1)` as a statement about Hosseini–Lovett | source-traced; only D4 is pure |
| selector-compression problem | open problem statement, not a theorem |
| BSG toy model, Lemma 2.1 probe, selector probe, word accumulation | models; two were invalid |
| `arank` concentration, "ratio → 1" | asymptotic; C3 + C4 carry the content |
| n = 3 exhaustive counts | evidence, not statements; could become `decide` tests later |

## Evidence behind the general-n statements

The proofs are for all `n`; machine checks so far: exhaustive/broad at `n = 3` (earlier),
and a fresh independent check at `n = 4` (`check_n4.py`, `check_misc.py`): 2,482 random
subspaces of dim ≤ 3 with no violation of B4; all 1,011 sampled equality cases of the B5
form; C1, C2 for `k ≤ 4`; D1 for `n < 40`.
