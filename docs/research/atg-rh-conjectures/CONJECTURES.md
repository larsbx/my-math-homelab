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
| R3 | OpenAI ATG (dated 9 Dec 2026, posted 11 Dec): a shared index on `S` costs `W(S)·log q`, `W` the Gaussian mean width (`= ½·Per` in ℝ²), stable under two simultaneous errors | **preprint source read**; definitions and theorem statements below; proofs not checked |
| R4 | OpenAI adelic comparison preprint: an adelic product inequality for placed tensors | **preprint source read**. It does **not** mention RH, ERH, L-functions or abc, and neither does R3. The ERH/abc claims come only from secondary expositions, and no primary source for them was found |
| R5 | OpenAI, *Euclidean geometry in the asymptotic spectrum of tensors* (24 Nov 2026): over every field, compatible spectral points with wires priced at Euclidean length and labels at `W(S)·log q` | **introduction read** (`build/intro.tex`); the construction is not checked. Its line case follows from laminar points (Botero et al. 2026). Its planar case needs wire metrics that are not tree metrics, which no known point gives; that part is proved by contradiction in Parts II–III; audited in [R5-PLANAR-AUDIT.md](R5-PLANAR-AUDIT.md): no demonstrable error, not verified, non-constructive |

## The extracted ATG model

Sources: `openai/math` at `preprints/<dir>/build/main.tex`, for
`Arithmetic-tensor-geometry-December-11-2026` (428,909 bytes, SHA-256 `e2535996…ee23`)
and `Adelic-comparison-for-tensors-and-Hodge-filtrations-December-11-2026` (864,284
bytes, SHA-256 `d64a5cd8…f9c`). The definitions and theorem statements cited here were
read in the source; the rest of each file and all proofs were not. Labels are the preprints' own.

**Objects.** A *placed tensor* has legs at points of an auxiliary Euclidean space, each
leg a based vector space. A *restriction* applies one linear map per point. For
`∅ ≠ I ⊆ S` the shared index is `D_I(d) = Σ_{j≤d} ⊗_{x∈I} e_j`, called a *wire* when
`|I| = 2`. Its cost is

> `H(D_I(d)) = W(I)·log d`,  `W(I) = √(2π)·𝔼 max_{x∈I} ⟨G, x⟩`,  `G ~ N(0, I_D)`,

and for products `w(Y) = Σ_ν W(I_ν)·log d_ν`. `W` is the Bryant–Tupper mean-width
diversity: `½·Per` in the plane and `V₁` in general. Functionals `H` are monotone under
restriction, additive on `⊗`, and combine direct sums by `soft_{W(S)}`, where
`soft_w(a) = w·log Σ e^{a_j/w}`.

**Arithmetic preprint.** Its main theorem is `thm:geometric-cost`, stated in the plane
with the two errors at the end. For `Y = Z + G + L` with `Z ∈ 2^{−b}ℤ`, `G ∈ 2^qℤ`,
`α = log(1 + 3‖L‖_F/‖Y‖_F)` and `β = b/(b+q)` with `α + β < 1`:
`(1−α−β)(𝒫(Y) − 𝒫(Z)) ≤ (α+β)·diam(S)·log D_Y + Δ(S)·log 3`. The corollary
`cor:no-saving` gives `liminf 𝒫(Z_n)/n ≥ w(Y)`. The flat diagonal law
`spatial:thm:flatlaw` says `δ(V) = Δ(V) = W(V)` on any convex region of `ℝ^D` that embeds
in a spectral space, and `modular:thm:flat` provides such flats in every dimension.

**Adelic preprint.** The main theorem is `thm:Aprices`, over a totally imaginary `K` with
`n_v = [K_v:ℚ_{v₀}]/[K:ℚ]`. For each `λ > 0` it gives local functionals `P_v`:
- `P_v(c) = λ·log|c|_v` on scalars, and direct sums combine by `soft_{W(S)}` at finite
  places and `soft_{W(S)+λ/2}` at infinity;
- `P_v(T) ≤ H(T) + λ·log F_v(T)` and `Σ_v n_v(𝔼P_v(T) − H(T)) ≥ 0`, where `F_v` is the
  Euclidean norm at infinity and the max norm at finite places.

**The placement geometry is the same at every place.** Arithmetic enters only through
the coefficients, via `λ·log|c|_v`.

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

**Status: settled by R3, except the equality clause, which is false.** By the flat
diagonal law (Gaussian formula), `H(D_S(q)) = W(S)·log q` with `W = V₁(conv S)`
exactly, in every dimension. Equality holds for **every** `S`: hull points cost nothing,
so the "iff convex position" clause is wrong. The approximate version is `cor:no-saving`.

> `cost(S, q) ≥ (1 − o(1))·V₁(conv S)·log₂ q` for `S ⊂ ℝ^d`, with equality to leading
> order iff `S` is in convex position.

- **Why:** `½·Per = V₁` in ℝ², and `V₁` is the only intrinsic volume that is positive on
  segments and stable under adding interior points; both are properties the planar bound has.
- **Refuted by:** a configuration in ℝ³ whose relative gap `1 − cost/(V₁·log₂ q)` stays
  bounded away from 0 as `q → ∞`. A finite-`q` shortfall that vanishes relative to `log q`
  is allowed; `persistent_deficits` flags only candidates with a gap along a growing tail.
- **Harness:** `checks/geometry.py`. `V₁` is computed from the mean width and tested
  against Cauchy's formula, segments and the unit cube (`V₁ = 3`). `gaussian_mean_width`
  is the paper's `W`, tested equal to `V₁` for `d = 2, 3`. `ghz_value` is the extracted
  oracle: `persistent_deficits` finds no deficit, and the paper's triangle example gives
  3/2 bits per shared bit.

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

An earlier revision conjectured `cost_v(S, q) ~ W_v(S)·log₂ q`, with the log-image width
as the local cost. **The extracted model refutes it.** In R4 the placement and its width
`W(S)` are the same at every place, and the local cost of `D_S(q)` is `W(S)·log q`
(plus `λ/2·log q` at infinity), not a log-image width. The log image enters through the
coefficients instead, as follows.

### The bridge to the model (proved from the rules of `thm:Aprices`; tested)

Let `T_c = Σ_i c_i ⊗_{x∈S} e_i` be a weighted GHZ tensor: the direct sum on `S` of the
scalars `c_1, …, c_r ∈ K^*`. Item 2's rules force `H(T_c) = W(S)·log r` and

> `P_v(T_c) = soft_{w_v}(λ·log|c_i|_v)`,  `w_v = W(S)` at finite `v`, `W(S) + λ/2` at `∞`,

a log-partition function of the log image `L_v(c)` at inverse temperature `β_v = λ/w_v`.
Hence, with `M_β(a) = β^{−1}·log mean_i e^{β a_i}`,

> `h_λ(c) := λ^{−1}·Σ_v n_v (P_v(T_c) − H(T_c)) = ½·log r + Σ_v n_v·M_{β_v}(L_v(c))`,

and it has three properties when `W(S) > 0`:
1. It is nondecreasing in `λ`, by the power-mean inequality.
2. As `λ → 0` it tends to `½·log r`: the means cancel by the product formula, so the
   product inequality holds with margin `½·log r`.
3. As `λ → ∞` it tends to the height with the Euclidean norm at infinity. For
   `c = S^u` this is `h_Π(S)(u)` up to an error in `[0, ½·log r]`, which comes only from
   the archimedean place.

When `W(S) = 0` (all points coincide), `soft_0 = max` makes `β_v = ∞` at finite places
and `β_∞ = 2` for every `λ`, so `h_λ(c)` is constant and equals that Euclidean height.

So **`Π(S)` is the zero-temperature limit of the ATG adelic functionals on weighted GHZ
tensors**, and the geometry `W(S)` sets the temperature.

### Beyond weighted GHZ tensors (proved from the rules of `thm:Aprices`; tested)

Two mechanisms in item 2 determine `P_v` on much more than weighted GHZ tensors.

- **Local isometries.** A map at one point with `‖g‖_v ≤ 1` and `‖g^{−1}‖_v ≤ 1`
  cannot change `P_v`: apply item 2 both ways. At `p` these are `GL(𝒪_v)` for the max
  norm; at `∞` they are the unitary groups.
- **Algebraic closure.** Additivity on `⊗` and the `soft` rule on `⊕` determine `P_v` on
  every tensor built from scalars.

Throughout, `h_λ(T) := λ^{−1}·Σ_v n_v (P_v(T) − H(T))`, and `h_F(T) = Σ_v n_v·log F_v(T)`
is the preprint's height of the coefficient array.

**Theorem M (matrices).** Let `M` sit on a wire of length `W > 0`, with rank `r`. By
Smith normal form at `p` and the SVD at `∞`, `M` is `v`-isometric to the weighted wire on
its local singular values `σ^{(v)}` (elementary divisors at `p`, singular values at `∞`).
Hence `H(M) = W·log r`, `P_v(M) = soft_{w_v}(λ·log σ^{(v)})`, and

> `h_λ(M) = ½·log r + Σ_v n_v·M_{β_v}(log σ^{(v)}(M))`.

It is nondecreasing in `λ`, with these limits:
- `λ → ∞`: `h_F(M)`, using the Frobenius norm at `∞`.
- `λ → 0`: `½·log r + h(∧^r M)/r`. By Cauchy–Binet, `∏_i σ_i^{(v)} = ‖∧^r M‖_v` (the
  Euclidean norm at `∞`, the max of `|r×r minor|_p` at `p`).

The second term is the Plücker height of the matrix and vanishes for invertible square
`M`. So **the product inequality is strict, by exactly the Plücker height, for
rank-deficient matrices.** The local bound `P_v ≤ H + λ·log F_v` of item 3 holds at every
place; at `∞` it is Hölder's inequality with exponent `β_∞ ≤ 2`.

**Theorem T (tensors built by `⊗` and `⊕`).** Let `T` be built from scalars by products
and direct sums on point sets of width `W > 0`. Its nonzero entries are the products of
leaf scalars, one per position. Then:
1. `P_v` and `H` are computed by the same recursion: leaves give `λ·log|c|_v` and `0`,
   products add, and a direct sum on `S` combines by `soft_{w_v(S)}` (`P_v`) or
   `soft_{W(S)}` (`H`).
2. **Monotone, place by place.** `(P_v − H)/λ` is nondecreasing at every `v`. *Proof:*
   `P_v(λ)` is convex in `λ`. At `p` it is a composition of log-sum-exps at fixed
   temperature with leaves linear in `λ`. At `∞` the temperature `W + λ/2` is affine and
   `(t, x) ↦ t·lse(x/t)` is jointly convex (a perspective) and increasing in `x`. Since
   `P_v(0) = H`, the secant slope from `0` is nondecreasing.
3. `λ → ∞`: `h_λ(T) → h_F(T)`.
4. `λ → 0`: `h_λ(T) → ½·Ent(π_T)` (natural log). Here `π_T` is the `λ = 0` Gibbs measure
   on the entries: at a direct sum on `S`, child `k` has probability
   `∝ exp(H(T_k)/W(S))`, and products multiply. *Proof:* differentiate at `λ = 0`. The
   finite places give `𝔼_π log|T_e|_v`, which cancels by the product formula. `∞` adds
   `½·∂_w soft_w = ½·Ent` at each direct sum, and by the chain rule these sum to
   `½·Ent(π)`.
5. **Expected gaps.** `Σ_v n_v·𝔼[H + λ·log F_v − P_v] = λ·(h_F(T) − h_λ(T))`, which lies
   in `[0, λ·(h_F(T) − ½·Ent(π_T))]`. This is the abstract's "gaps ≤ λ·height", made exact.

Weighted GHZ tensors are the depth-one case: `π` is uniform, `Ent = log r`, and the
earlier closed form is recovered.

### Three points: the W-tensor (bounds proved from the rules; a candidate model; tested)

The rules of `thm:Aprices` do not determine `H` or `P_v` on tensors outside the classes
above. The smallest cases sit on three points: the W-tensor
`W = e₁e₁e₂ + e₁e₂e₁ + e₂e₁e₁` and the little Coppersmith–Winograd tensor `U`. Both are
*free*: any two support entries differ in at least two legs. The **narrowed conjecture**
for them: `h_λ` is still nondecreasing in `λ` and tends to `h_F` as `λ → ∞`.

**Point weights.** For three points the Gromov products
`θ_x = (|xy| + |xz| − |yz|)/2 ≥ 0` satisfy `θ_x + θ_y = W({x, y})` and
`θ_x + θ_y + θ_z = ½·Per = W(S)`. So `W` is additive over points on every subset of size
at least 2. This fails for four points: for the unit square, the side equations force the
diagonal weights to sum to `2 − √2` instead of `√2`.

**Proved for `W` (over `K`, unit coefficients, `h(1/3) = log 3 − ⅔·log 2`).**
- `max(h(1/3)·W(S), max_e |e|·log 2) ≤ H(W) ≤ W(S)·log 2`.
  - Lower bound: the asymptotic subrank of `W` is `2^{h(1/3)}`, and a degeneration of order
    `e` costs only `log(e+1)` under additivity. Alternatively, one coordinate functional at
    a point leaves a rank-2 wire.
  - Upper bound: border rank 2, transferred the same way.
- *Collinear points determine it:* with `y` between `x` and `z`, both bounds equal
  `|xz|·log 2`.
- `(|e| + δ_v)·log 2 ≤ P_v(W) ≤ H(W) + λ·log F_v(W)`, where `δ_∞ = λ/2`, `δ_p = 0`,
  `F_∞ = √3` and `F_p = 1`. The coordinate functional has norm 1 at every place. The
  GHZ-rate lower bound is *not* claimed for `P_v`, because its extraction maps are not known
  to have norm `≤ 1`.
- Hence `h_λ(W) ∈ [0, ½·log 3]`. If moreover `P_p = H` at every `p` (as for trees with unit
  entries), then `liminf_{λ→∞} h_λ(W) ≥ ½·log 2`. **The rules leave the `λ → ∞` limit
  anywhere in `[½·log 2, ½·log 3]`.** The narrowed conjecture predicts the top, `h_F = ½·log 3`.

**Candidate.** For a tensor `T` written in a free basis, let `P` range over probability
measures on its support, with marginals `P_i`. Define

> `H_θ(T) = max_P Σ_i θ_i·H(P_i)`,
> `P_p^θ(T) = max_P [Σ_i θ_i·H(P_i) + λ·𝔼_P log|T_e|_p]`,
> `P_∞^θ(T) = max_P [Σ_i θ_i·H(P_i) + (λ/2)·H(P) + λ·𝔼_P log|T_e|]`.

`H_θ` is Strassen's support functional with weights `θ`, rescaled to total weight `W(S)`.
By Christandl–Vrana–Zuiddam (*Universal points in the asymptotic spectrum of tensors*,
JAMS 2023), it equals `|θ|·log F^{θ/|θ|}` on free tensors, a quantum functional. That
makes it monotone under restriction there and additive on `⊗`.
1. **It extends the proved part.** On every `⊗`/`⊕` tree, with block sums on point sets of
   size at least 2, the formulas reproduce `tree_H` and `tree_P` exactly. On a block sum
   the chain rule splits off `(Σ_{i∈I} θ_i + δ_v)·H(q) = w_v(I)·H(q)`. On products,
   subadditivity of entropy is tight for product measures.
2. **Everything in the narrowed conjecture holds for the candidate**, on every free
   three-point tensor:
   - Each `P_v^θ` is a maximum of functions affine in `λ`, so it is convex. Since
     `P_v^θ(0) = H_θ`, `h_λ` is nondecreasing.
   - As `λ → ∞`, `h_λ → h_F`, by the Gibbs principle `max_P [½·H(P) + 𝔼_P log|T_e|] = log‖T‖₂`.
   - As `λ → 0`, `h_λ → ½·max{H(P) : P maximises Σθ_i H(P_i)}`. This follows from Danskin's
     theorem, with the coefficient terms cancelling by the product formula. Since this
     limit is positive, the product inequality holds with margin.
3. **Values for `W`.** `H_θ(W)/W(S)` covers the whole proved range: `h(1/3)` for the
   equilateral triangle (exactly the subrank bound) up to `log 2` for collinear points
   (the determined value). The table gives `h_λ(W)` at `λ = 10⁻⁴, 1, 10⁴`:

   | placement | `H_θ(W)/W(S)` | `h_λ(W)` at `λ = 10⁻⁴, 1, 10⁴` |
   | --- | --- | --- |
   | equilateral | 0.6365 | 0.5493, 0.5493, 0.5493 (constant `½·log 3`) |
   | right 3-4-5 | 0.6462 | 0.5377, 0.5398, 0.5493 |
   | obtuse (0,0),(2,0),(1,0.3) | 0.6813 | 0.4397, 0.5028, 0.5493 |
   | collinear | 0.6931 | 0.3471, 0.4875, 0.5493 |

**Not shown.** `P_∞^θ` uses the joint entropy `H(P)`, which depends on the basis. So the
candidate is defined only on tensors given in a free basis. Whether it extends to a
functional satisfying item 2 at infinity, which requires invariance under local unitaries,
is open. So is the moving-leg Lipschitz rule.

**What the preprints say `H` is.** Neither paper fixes a single `H`. R3's
`thm:geometric-cost` says compatible complex systems *exist*, of the form
`H = Δ(S)·log φ_S` with `φ_S` a Strassen spectral point on the grouped sites. It requires
`φ_S(V ⊗ 1) = φ_I(V)^{Δ(I)/Δ(S)}` on subsets, and it writes `𝒫` for the pointwise supremum
over all such systems. R4's `thm:Aprices` says "there is a geometric tensor functional
`H`", and its introduction names "the singleton quantum functionals of Christandl, Vrana
and Zuiddam" as an example. Both cite R5 for the existence. R5 is OpenAI's *Euclidean
geometry in the asymptotic spectrum of tensors* (24 Nov 2026); `build/intro.tex` (SHA-256 `d954afc0…5ccf`) and `build/prices.tex`
(SHA-256 `46297bc9…0243`, including `thm:extension` and its proof) were read; the rest was not. R5's `thm:main` claims that over every field and in every
real Hilbert space there are compatible spectral points `F_S` with
`H = W(S)·log F_S` and `H(D_S(q)) = W(S)·log q`. Its `thm:flats` claims spectral flats in
every dimension.

**Proposition Q (quantum functionals fit only three sites; proved, tested).** A quantum
functional `F^ϑ` (`ϑ` in the simplex on the sites) prices a label on `I` at
`Σ_{i∈I} ϑ_i·log q`, because the GHZ state on `I` has maximally mixed marginals exactly
there. Compatibility with `H(D_I(q)) = W(I)·log q` therefore needs **point weights**
`θ = W(S)·ϑ` with `W(I) = Σ_{i∈I} θ_i` for every `|I| ≥ 2`. Then:
- **Three points:** the Gromov products are the unique solution. So among quantum
  functionals, the compatible system on three sites is unique, and it is `H_θ`.
- **Four distinct points in the plane:** there is no solution, by cases.
  - Convex position: the diagonals sum to strictly more than either pair of opposite
    sides, but the pair sums would all have to equal `Σθ`.
  - One point inside the triangle of the others: `W(S) = W(triangle)` forces the inner
    weight to vanish. The inner point would then lie on all three sides.
  - Three collinear points: the middle weight vanishes, which puts the middle point on a
    segment that leaves the line.
  - Four collinear points: the two inner weights vanish, which makes the inner points
    coincide.
  - Wire prices alone don't decide this: the centred equilateral triangle *is* a star
    metric, and fails only on the full set.
- **What follows, and what doesn't** (corrected; the earlier wording overclaimed). R5's
  `thm:main`, even on a line with four sites, needs spectral points that are not
  *singleton* quantum functionals. That is no longer new.
  - *Literature in 2026.* Botero, Christandl, Fraser, Leigh and Nieuwboer
    (arXiv 2604.18283, Apr 2026) show that *laminar* quantum functionals anchor new spectral
    points on a sub-semiring containing all graph tensors, hence all wires. Alman, Li and
    Pratt (arXiv 2604.01386) prove further higher-mode points exist, and give explicit
    points over arbitrary fields. Vrana and Zuiddam (arXiv 2611.34664) prove the spectrum
    is path-connected for every order `k ≥ 3`.
  - *Why the line case is not new.* A weighting on subsets prices a wire at the total weight
    of the sets separating its ends. A laminar family gives a sum of compatible cuts, which
    is a tree metric (Buneman). Nested prefixes realise any line metric. So spectral lines
    already follow from the laminar points (tested).
  - *What R5's line proof is.* R5 obtains its line from `thm:extension` (prescribed wire
    splits at an inserted site), a Hahn–Banach-type existence argument. Its one-page proof
    was read and checked step by step: compactness gives a finite violated list, strict
    spectral comparison gives a restriction, and contracting at the new site contradicts the
    monomial targets. It is sound as far as read, and nonconstructive.
  - *What would be new.* Flats of dimension ≥ 2 (R5 `thm:flats`). Four planar points in
    convex position violate the four-point condition, so their Euclidean wire metric is not
    a tree metric, and no singleton or laminar point gives it. Crossing weightings are where
    upper and lower quantum functionals separate (Botero et al.). R5's proof of this case is
    a contradiction argument through Parts II–III (≈ 3,500 lines of routing, compression and
    a diagonal argument). It was audited in [R5-PLANAR-AUDIT.md](R5-PLANAR-AUDIT.md): no
    demonstrable error was found, but four sketched steps remain unverified.
  - *So:* R5 does not solve the explicit-construction problem: every step is existential
    (Zorn, compactness, ultralimits, contradiction). Conditional on Parts II–III, it adds
    the existence of spectral points whose wire metrics are not tree metrics. That is the
    claim in R5 to check.

> **C3′ (restated).** On three sites, every compatible system is the quantum functional
> `H_θ`. Equivalently, for every such `H`, and for `𝒫`, `H(W) = W(S)·max_p Σθ_i·h(p_i)`,
> and `P_v` is supported on `P_v^θ`. Consequences:
> - the narrowed conjecture holds for every free three-site tensor, `W` and `U` included;
> - at the equilateral triangle, `𝒫(W) = h(1/3)·W(S)`, the subrank bound.
>
> Proposition Q shows this is special to three sites. From four sites on, R5's systems use
> points beyond the singleton quantum functionals: laminar ones on a line, and on the plane
> points not known to exist outside R5. Their values on `W`-like tensors are unknown.

### abc in this language

For coprime positive `a + b = c` with `a < b`, and `S = (a, b, c)` with `d = 1`:
`W_∞ = log(c/a)`, `Σ_p W_p = log(abc)`, and the primes with `W_p > 0` have
`Σ log p = log rad(abc)`. abc says `log c ≤ (1 + ε)·(that support) + O_ε(1)`: the
largest height of an additive triple is controlled by where `Π` is spread, not by how
far. No ATG abc proof exists in the preprints read (R4), so there is nothing to compare yet.

- **Consequence for Vojta:** Vojta needs heights of points on varieties, and item 1
  realises those as support functions of one polytope. A Vojta-type inequality becomes a
  lower bound on `Π` restricted to the image of the variety under `L`. This is untested.
- **Harness:** `checks/heights.py` provides `W`, `adelic_width`, `adelic_support` and
  `support` (`d ≤ 2` exact, `d = 3` by quadrature). `checks/adelic.py` provides `P`,
  `lambda_height`, its closed form and `euclidean_height`; it is tested on the preprint's
  `diag(1, p^m)` example.

## C4 — effective abc with `log K(ε) = O(1/ε)`

> `c < K(ε)·rad(abc)^{1+ε}` for coprime `a + b = c`, with `K(ε) ≤ exp(A/ε)`.

- **Why:** a combinatorial cost bound with explicit constant ½ should yield explicit,
  single-exponential constants, as Mason–Stothers does over `ℂ[t]`.
- **Premise unsupported:** neither ATG preprint claims abc (R4). C4 stands as a
  conjecture about abc, not about an existing ATG proof.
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
