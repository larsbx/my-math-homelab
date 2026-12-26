# Small-cloud amplification: a positive tensor bound and a stronger obstruction

**Research continuation, 20 December 2026 (America/New_York).**
The standard zig-zag and balanced replacement products cannot supply the
unrestricted affine estimate proposed in M7. A fixed positive number of
unrounded lazy Cesàro steps does not repair that obstruction. A concrete
CAT(0) tensor construction does have an absolute-coefficient additive bound,
but its degree is too large for the current amplifier's sufficient port-room
condition. The next substantive requirement is degree reduction, or a
precisely restricted product family.

This continuation starts from PR #57 at
`50acf9ce7d4f661fac83a392784bf378ed273180`. That existing proposal includes
PR #56 at `90ff6848a6344a427ca3f3b9221b9fde584bb11e`, following merged
#54 and #55. During preparation, the inspected main was
`66e8df0e6be3795f426532cf299873f532b5de91`, and the continuation was
verified locally without publishing changes. Before publication, PR #57
was confirmed merged as `78ef1608ff97a2dd7a9f2693d30308ac757b8a4a`.
Its tree is identical to the prepared baseline, so this continuation adds
only the new work below. Hosted verification of the published continuation
is recorded separately from the local results in this report.

## 1. Definitions and inherited projection results

All statements use the existing `C2Core` definitions:

\[
\mathcal V(x)=\frac1{|V|^2}\sum_{u,v}d(x_u,x_v)^2,
\qquad
\mathcal E_M(x)=\frac1{|V|}\sum_{u,v}M_{uv}d(x_u,x_v)^2.
\]

`HasBound M X κ` is the assertion that
`𝒱(x) ≤ κ ℰ_M(x)` for every map. It is an upper-bound predicate, not
a definition of an optimal constant. Every counterexample therefore needs
both a valid all-map input upper certificate and an output lower witness.

Let `B = inner H`, `P = permM μ`, `R = (B+P)/2`, and `Z = BPB`.
For a nonempty cloud and `Realises μ S`, the existing projection proofs give

\[
\mathcal V(\widehat x)=\mathcal V(x),\qquad
\mathcal E_R(\widehat x)=\tfrac12\mathcal E_S(x),\qquad
\mathcal E_Z(\widehat x)=\mathcal E_S(x),
\]

where `x̂(u,q)=x(u)` and the zig-zag identity assumes a symmetric
stochastic cloud. Hence

```lean
HasBound (repl H μ) X γ   → HasBound S X (γ / 2)
HasBound (zigzag H μ) X γ → HasBound S X γ
```

These statements are metric identities and need no CAT(0) assumption.
The complete-cloud two-state family has all-metric input upper bound
`κ=Q/2`, sharp on `ℝ`, and cloud bound `β=1`. It excludes a leading affine coefficient below
one for zig-zag and below two for balanced replacement. The sharper
restriction for replacement comes from its literal factor `1/2`.

The inherited slow-cloud family uses

\[
S_Q=\begin{pmatrix}1-1/Q&1/Q\\1/Q&1-1/Q\end{pmatrix},
\qquad H_{Q,p}=(1-p)I+pJ/Q,\quad 0<p\le1.
\]

The base has all-metric upper bound `κ=Q/2`; the cloud satisfies
`ℰ_H=p𝒱` for every map, so `β=1/p` is a valid upper bound. A matching
exchanges one distinguished port between the two clouds. The real witness
is zero at the distinguished ports and minus/plus one on the other ports.
For `Q≥2`, existing Lean theorems give

\[
\gamma(R,\mathbb R)\ge4\beta\kappa,
\qquad \gamma(Z,\mathbb R)\ge\tfrac12\beta\kappa.
\]

The latter lower bound is deliberately coarse. These inequalities exclude
any absolute coefficient `C` in a universal `Cκ+c(β)` bound: choose
`β` sufficiently large relative to `C`, then increase `Q` with that
`β` and the finite number `c(β)` held fixed. Integral `β` gives rational
transition matrices and ordinary regular multigraph realizations.

The quantifier boundary matters. This argument varies cloud size and
degree. The separate reflecting-path argument in the original report keeps
cloud degree two and has exact finite replay, but still lacks a general
parameterized Lean proof. Neither argument rules out a suitable explicitly
restricted family or a coefficient allowed to depend on additional cloud
parameters. For one fixed cloud, saying only that a coefficient is independent
of its one fixed `β` is not a uniformity theorem.

## 2. New result: every fixed-length unrounded calculus stage still fails

Write

\[
L_t(M)=\frac1t\sum_{h=1}^t\left(\frac{I+M}{2}\right)^h,
\qquad t\in\mathbb N,\quad t>0.
\]

For symmetric stochastic matrices `A,M`, `FixedCalculusObstruction.lean`
proves, for every metric target,

\[
\mathcal E_{A^t}(x)\le t^2\mathcal E_A(x),
\qquad
\boxed{\mathcal E_{L_t(M)}(x)\le\frac{t^2}{2}\mathcal E_M(x)}.
\]

The first inequality is a path-energy estimate. The proof applies the
weighted squared triangle inequality to two successive stochastic steps,
uses row and column stochasticity, and inducts on the number of steps.
The second follows by averaging and using
`ℰ_lazy(M)=ℰ_M/2`.

Consequently, a nonnegative post-calculus bound transfers back:

```lean
HasBound (cesaro (lazy M) t) X γ
  → HasBound M X (γ * ((t : ℝ)^2 / 2))
```

The source theorem explicitly assumes `0≤γ` for this comparison. In the
universal counterexample theorems, that sign is derived from the nonconstant
real witness. The universal negations therefore allow arbitrary real `C`
and arbitrary real-valued functions `c` without an unstated sign restriction.

Applied to the slow-cloud family, the new lower bounds are

\[
\boxed{\gamma(L_t(R),\mathbb R)\ge\frac{8\beta\kappa}{t^2}},
\qquad
\boxed{\gamma(L_t(Z),\mathbb R)\ge\frac{\beta\kappa}{t^2}}.
\]

Thus **for every fixed positive `t`**, neither product followed by
`L_t` admits a universal cloud-independent coefficient in `Cκ+c(β)`.
The Lean endpoints are
`no_uniform_repl_additive_after_cesaro` and
`no_uniform_zigzag_additive_after_cesaro`.

This is an obstruction for the actual **unrounded** average. It does not
assert an energy comparison for an additional rounding operation, forbid
lengths growing with `β`, or exclude a modified or restricted product.
The `t²` estimate is sufficient for the quantifier argument and is not
claimed to be sharp on the real line. PR #56's eigenvector result remains
the sharper `1/t` lower-rate statement in its own hypotheses.

## 3. The known two-map zig-zag theorem now has a direct Lean proof

The literature's `γ₊` uses independently chosen maps. The existing
`HasTwoMapBound` predicate records exactly that normalization:

\[
\frac1{N^2}\sum_{i,j}d(x_i,y_j)^2
\le \frac{\gamma_+}{N}\sum_{i,j}M_{ij}d(x_i,y_j)^2.
\]

`TwoMapProduct.lean` formalizes the known product estimate

\[
\boxed{\gamma_+(Z,X)\le\kappa_+\beta_+^2}
\]

for arbitrary metric targets, a nonempty base and cloud, nonnegative input
constants, a symmetric stochastic cloud, and an involution realizing the
base matrix. No CAT(0), completeness, spectral decomposition, or imported
analytic axiom is needed.

The proof averages the base inequality over cloud labels, uses the literal
port-count equality in `Realises`, applies the cloud inequality, reindexes
through the involution, and applies the cloud inequality again. A proved
finite-mixture lemma justifies the independently sampled values in the
second application. Each cloud step contributes a factor `β₊`; every
vertex-count factor is retained until the final normalization.

This is a formalization of Mendel–Naor, *Nonlinear spectral calculus and
super-expanders*, Theorem 1.3, rather than a novelty claim.

The one-map corollary uses the existing bridge
`HasBound M X γ → HasTwoMapBound (lazy M) X (8γ+4)` and proves

\[
\gamma(\operatorname{zigzag}(\operatorname{lazy}H,\mu),X)
\le(8\kappa+4)(8\beta+4)^2,
\]

provided **`Realises μ (lazy S)`**. It does not silently reuse a matching
for `S`: changing the base matrix can change the required integral port
counts. The bound still depends multiplicatively on the cloud constant
and does not instantiate the desired uniform-coefficient standard product.

## 4. A positive CAT(0) bound for a concrete tensor product

Define the simultaneous-coordinate walk

\[
T((u,q),(v,r))=S_{uv}H_{qr}.
\]

For symmetric stochastic `S,H`, `TensorProduct.lean` proves that, in every complete space satisfying the
existing `C2Core.CAT0` predicate, nonnegative two-map input bounds imply

\[
\boxed{\gamma_+(S\otimes H,X)\le2\max\{\kappa_+,\beta_+\}}.
\]

The derivation adapts the variance argument behind Mendel–Naor's Banach-space
Lemma 8.2. The CAT(0) statement is proved directly from the existing barycentre
theorem; it is not quoted from that lemma and carries no originality claim.

For arbitrary maps `f,g`, let `b(v,q)` be the barycentre of `g(v,r)`
with weights `H(q,r)`. The existing CAT(0) variance inequality splits the
tensor cross-energy into two nonnegative pieces:

\[
E_V=\frac1{NQ}\sum_{u,v,q}S_{uv}d(f(u,q),b(v,q))^2,
\quad
E_W=\frac1{NQ}\sum_{v,q,r}H_{qr}d(b(v,q),g(v,r))^2,
\]

\[
E_V+E_W\le E_{S\otimes H}(f,g).
\]

Column stochasticity of `S` is used in the second term. Inserting
`b(v,q)` into each cross-variance distance and applying the two input
inequalities gives

\[
V_\times(f,g)\le2\kappa_+E_V+2\beta_+E_W
\le2\max\{\kappa_+,\beta_+\}(E_V+E_W).
\]

With only one-map inputs, the formal corollary changes both matrices:

\[
\boxed{\gamma(\operatorname{lazy}S\otimes\operatorname{lazy}H,X)
\le16\max\{\kappa,\beta\}+8
\le16\kappa+16\beta+8}.
\]

### Why lazification cannot be omitted

Let `S_swap` denote the two-state swap, with zero diagonal and unit
off-diagonal entries. Each factor has one-map bound `1/2` in every
metric space. Its tensor square has two components. The map

\[
f(0,0)=f(1,1)=0,\qquad f(0,1)=f(1,0)=1
\]

has variance `1/2` and tensor energy zero. Hence the raw tensor has no
finite one-map bound. Opposite labellings also show that the swap itself
has no finite two-map bound. Making both factors lazy gives the complete
matrix with every entry `1/4`, which has all-metric bound one.

All these statements are proved in `ProductCounterexamples.lean`. They
refute a bound for the raw tensor from one-map input bounds alone. Lazifying
both factors is the sufficient repair used by this corollary; the example
does not establish that this repair is minimal.

## 5. Exact graph correspondence identifies the remaining degree problem

`TensorGraph.lean` supplies actual regular multigraphs in the existing
`RegGraph` type. Adding `d` loops to each vertex of a `d`-regular graph
gives degree `2d` and normalized matrix exactly `(I+M)/2`. The tensor
graph uses the product of the integer arc multiplicities and is relabelled
by the existing `finProdFinEquiv`.

For input degrees `d,h`, its lazy tensor has degree `(2d)(2h)=4dh`.
`lazyTensorGraph_M` proves its literal normalized-matrix correspondence;
`lazyTensorGraph_bound` transports the CAT(0) matrix bound through the
relabeling.

For a cloud on `Q` vertices of degree `h`, this yields a concrete instance

```lean
AdditiveProduct 𝒳 ((2*Q)*(2*h)) Q 16 (16*β+8)
```

The operation is chosen before the target space, just as required by the
existing interface. The coefficient is absolute. However, the output degree
`b=4Qh` retains the base degree. For positive `Q,h,t`, the existing sufficient
room condition

\[
Q\ge2t(2b)^t
\]

is impossible; `not_lazyTensor_room` proves this using the existing
`not_additive_room_of_degree_ge` theorem. This is a precise limitation of
the current adapter's sufficient construction. It does not prove that
every conceivable matrix realization is impossible.

The inherited conditional adapters remain valid. If a different product
with suitable degree supplies `Cκ+d`, the rounded pre-product ordering
preserves `24C+2d` for even `t≥192C`; the rounded post-product ordering
preserves `24+192d/t` under the same length and room conditions. The new
tensor instance cannot supply those room hypotheses, so no expander sequence
is obtained by simply plugging it into either adapter.

## 6. Exact counterexamples and reproducible controls

The existing rational verifier was replayed for the projection and
fixed-degree path families. The new `fixed_calculus_obstruction.py` computes
each power and average using `fractions.Fraction`, checks the actual matrices,
and independently compares the raw slow-cloud energies with closed formulas.

| Certificate | Valid input upper bounds | Candidate upper value | Replacement witness ratio | Zig-zag witness ratio |
| --- | --- | --- | --- | --- |
| Complete cloud, `Q=20` | `κ=10`, `β=1` | `κ/2+2=7` | `20` | `10` |
| Degree-two reflecting cloud, `n=4,Q=20` | `κ=320`, `β=400` | `κ+100=420` | `2040` | `38760/77` |
| Slow cloud, `Q=8,β=4`, then `L₄` | `κ=4`, `β=4` | `κ+4=8` | `2097152/38969` | `8589934592/708521639` |

Both ratios in every row strictly exceed the candidate. The last row uses
the exact unrounded post-calculus matrices. Its raw product ratios are
`64` and `512/35`. These are witness lower bounds, not claims that the
entire product's optimal constant has been computed. The specific rational
post-calculus ratios are verified by the Python replay; the general Lean
obstruction uses its independently proved, coarser energy comparison.

The new negative controls reject an altered walk length without recomputed
powers, an understated cloud upper certificate, omitted lazification, and
an inverted strict-refutation flag. Tests also check the inclusive power
range `1,…,t`, invalid lengths, floating-point evidence, equality versus
strict refutation, and tensor zero-energy evidence. Together with the
original suite there are 24 tests. No finite replay is represented as a
universal theorem.

## 7. Further primary-source routes and their limits

The following results provide research directions, with their actual parameters.

| Route | What the primary source supplies | Remaining requirement for this project |
| --- | --- | --- |
| Nonlinear zig-zag | Mendel–Naor Theorem 1.3: `γ₊(G zigzag H) ≤ γ₊(G)γ₊(H)²`; now formalized in this notation | It retains the multiplicative cloud dependence; lazy one-map inputs require matching/degree correspondence |
| Derandomized squaring | Mendel–Naor Theorem 1.13(III), Proposition 8.10: `γ₊(G DS H) ≤ γ₊(G²)γ₊(H)` | Same vertex count and degree `d_G d_H`; a separate iteration and degree budget are needed |
| Established CAT(0) seed iteration | *Expanders with respect to Hadamard spaces and random graphs*, Theorems 3.2 and 3.4 | The seed condition relates its gap to `m≈log n/(3 log d)`; it does not remove the cloud-size/gap tradeoff |
| Uniform Izeki–Nayatani target class | Under `δ(X)≤δ₀<1`, nonlinear and linear gaps are uniformly comparable | This restricts the target class and needs a weighted/loop normalization bridge; it is not the full C2 class |

For the last route, Toyoda's equations (1.3) and (1.10) give the safe
translation to this pairwise normalization

\[
\gamma(G,X)\le\frac{2}{1-\delta_0}\gamma(G,\mathbb R).
\]

The factor two is retained because the Wang and pairwise/Gromov nonlinear
gaps have different denominators. This comparison is not yet formalized
here. The source initially treats weighted simple connected graphs; the
repository admits loops and multiedges, so that interface must be proved
rather than assumed. Uniformity over a class requires one common `δ₀`.

Primary sources inspected:

1. Mendel–Naor, [Nonlinear spectral calculus and super-expanders](https://web.math.princeton.edu/~naor/homepage%20files/calculus.pdf), Theorem 1.3, Lemma 8.2, Proposition 8.10.
2. Mendel–Naor, [Spectral calculus and Lipschitz extension for barycentric metric spaces](https://web.math.princeton.edu/~naor/homepage%20files/cat0-extension.pdf), CAT(0) barycentric calculus.
3. Mendel–Naor, [Expanders with respect to Hadamard spaces and random graphs](https://arxiv.org/pdf/1306.5434), Theorems 3.2 and 3.4.
4. Toyoda, [Fixed point property for a CAT(0) space which admits a proper cocompact group action](https://arxiv.org/pdf/1102.0729), definitions 1.1–1.2 and equations (1.3), (1.10).

The search did not identify an existing theorem that supplies the excluded
unrestricted standard-product estimate. No exhaustive-literature or novelty
claim is made.

## 8. Next obligations

1. **Degree reduction with an energy proof.** Start from the explicit tensor
   construction and provide a lower-degree graph operation with a proved
   CAT(0) energy comparison, a target-independent graph choice, and an actual
   port budget. An analytic bound alone is insufficient.
2. **A restricted standard-product invariant.** Specify a cloud family, port
   routing, and base-graph invariant that exclude or quantitatively control
   the slow-cloud and fixed-degree path mechanisms. Prove preservation under
   iteration. A bound only on the iterated family may be enough; the universal
   affine target was stronger.
3. **Parameterized fixed-degree formalization.** Convert the reflecting-path
   routing/load and witness formulas into general Lean theorems. Existing
   exact finite certificates and the analytic argument remain separate evidence.
   **Done:** `ReflectingPath.lean` to `FixedDegreeObstruction.lean`, with the sharp loads and
   the exact zig-zag energy in `PathSharp.lean`.
4. **An optional restricted-target branch.** Formalize the uniform
   Izeki–Nayatani comparison and its graph normalization before applying a
   classical spectral construction to that explicitly smaller class.
   **Done:** `IzekiNayatani.lean` (`HasBound.of_IN`, `isExpanderSeq_IN_of_real`), for
   regular multigraphs with loops.

M7 remains open. No new admissible small cloud, degree-reducing amplifier,
or completed small-cloud expander construction is claimed.

## 9. Replay and verification boundary

Completed local verification:

- All five new Lean modules compiled on Lean 4.24.0 with their actual
  repository imports and produced compiled objects.
- The combined scoped axiom audit passed for 118 endpoints: 37 new and
  81 inherited. Every reported dependency was one of `propext`,
  `Classical.choice`, and `Quot.sound`; no endpoint was missing.
- All 24 Python tests passed from the Lean working directory used by the
  CI command, including the 15 inherited tests and nine new cases.
- Three exact JSON reports were generated and replayed, covering the
  projection, fixed-degree path, post-calculus slow-cloud, and tensor
  periodicity scenarios. The stated negative controls were rejected.
- The added Lean sources contain no proof holes, new axiom declarations,
  or native evaluation. Patch replay and source-hash receipts accompany
  the delivery.

Use the pinned Lean 4.24.0 and the Mathlib revision in `lake-manifest.json`.
The delivery receipt records actual compilation commands, source hashes,
compiler output, axiom-audit endpoints, exact certificates, and test results.
The five new Lean modules use the genuine repository imports. The original
and new public proof endpoints are registered in `Axioms.lean`.

The existing full-library build, whole-library axiom audit, and conjecture
statement gates are preserved. The previous local full build terminated in
the unchanged geometric `Certificate.lean` module with exit 137; this
continuation does not treat that earlier run as a success. Hosted CI on the
existing PR #57 was still queued at 19:30 EST on 20 December 2026, with
head `50acf9ce7d4f661fac83a392784bf378ed273180`. Compilation of the
scoped graph layer is distinct from a completed full-library or hosted run.

From the checks directory, replay the tests with

```sh
python3 -m pytest -q test_small_cloud_obstruction.py test_fixed_calculus_obstruction.py
python3 fixed_calculus_obstruction.py > fixed-calculus.json
python3 fixed_calculus_obstruction.py --verify fixed-calculus.json
```

From the Lean directory, normal builds of the five new targets are

```sh
lake build C2Core.FixedCalculusObstruction C2Core.TwoMapProduct \
  C2Core.TensorProduct C2Core.TensorGraph C2Core.ProductCounterexamples
```

The normal full gate remains `lake build`, followed by the existing
`Axioms.lean` parser. No separate graph-layer check replaces that gate.
