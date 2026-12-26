# Small-cloud amplification: the product must be specified more narrowly

**Historical proposal record for PR #57.** The local continuation in
[SMALL-CLOUD-CONTINUATION.md](SMALL-CLOUD-CONTINUATION.md) adds a fixed-length
post-calculus obstruction, formalizes the two-map zig-zag inequality, and
derives a CAT(0) tensor bound with an exact regular-graph realization. Its
verification receipt is separate from the original 81-endpoint receipt below.

**Research continuation, 20 December 2026.** The proposed one-step inequality
`γ(Γ′) ≤ aκ + c(β)`, with `a < 1`, is incompatible with the standard zig-zag
and balanced replacement products. Moreover, allowing an arbitrary absolute
coefficient `C` does not produce an inequality valid for all clouds. A modified
product or an explicitly restricted family is needed. Fixed-length spectral
calculus remains useful once that separate product theorem is supplied.

This work follows main `66e8df0e6be3795f426532cf299873f532b5de91`, including
merged PR #54 and #55, and takes PR #56 head
`90ff6848a6344a427ca3f3b9221b9fde584bb11e` as its local source baseline.
PR #56 was open and draft at inspection. All changes in this continuation are
local proposals.

## 1. What the Lean definitions actually measure

For a finite vertex set `V`, a map `x : V → X`, and a symmetric stochastic
matrix `M`, the existing definitions are

\[
\mathcal V(x)=\frac1{|V|^2}\sum_{u,v}d(x_u,x_v)^2,
\qquad
\mathcal E_M(x)=\frac1{|V|}\sum_{u,v}M_{uv}d(x_u,x_v)^2.
\]

`HasBound M X κ` means that `𝒱(x) ≤ κ ℰ_M(x)` for **every** map `x`.
It is an upper-bound predicate; the repository does not define it as an
optimal constant. A test map gives a lower bound on every valid constant,
and cannot by itself certify an input upper bound. The examples below keep
those two proof obligations separate.

Write `B = inner H = I ⊗ H` and `P = permM μ`. The existing balanced
replacement is `R = (B + P)/2`. The new standard zig-zag matrix is
`Z = B P B`. `Realises μ S` counts the ports routed from each base vertex
to each other base vertex. This is a literal equality of port counts with
`|W| S(u,v)`; it is not a heuristic interpretation of the matching.

For nonempty clouds and the cloud-constant lift `x̂(u,q)=x(u)`, the new
projection lemmas establish

\[
\mathcal V(\widehat x)=\mathcal V(x),\qquad
\mathcal E_B(\widehat x)=0,\qquad
\mathcal E_P(\widehat x)=\mathcal E_S(x),
\]
\[
\boxed{\mathcal E_R(\widehat x)=\tfrac12\mathcal E_S(x)},
\qquad
\boxed{\mathcal E_Z(\widehat x)=\mathcal E_S(x)}.
\]

The zig-zag identity uses stochasticity of the cloud. These identities
hold in every metric target; CAT(0) is unnecessary. The direct logical
consequences are

```
HasBound (repl H μ) X γ  → HasBound S X (γ / 2)
HasBound (zigzag H μ) X γ → HasBound S X γ.
```

Thus an *optimal* base constant is preserved as a lower bound by zig-zag,
and doubled as a lower bound by balanced replacement. The transfer
statements remain meaningful without introducing an infimum definition
of an optimal Poincaré constant. Empty base types are allowed; positivity
of the cloud cardinality is explicit.

## 2. Complete clouds already disprove strict affine contraction

Take the two-state base

\[
S_Q=\begin{pmatrix}1-1/Q&1/Q\\1/Q&1-1/Q\end{pmatrix}.
\]

It is the normalized adjacency of the `Q`-regular graph with one crossing
arc and `Q−1` loops at each vertex. For any two target points at distance
`d`, the variance is `d²/2` and the base energy is `d²/Q`. Consequently
`κ=Q/2` is a valid upper bound in **every metric space**, and is optimal
on the real line.

Use the complete cloud `H_Q=J/Q`, whose bound is one in every metric
space. A port involution realizing the base exists by the repository's
`exists_realising` construction; equivalently, exchange one port between
the two clouds and fix the other ports. Projection gives

\[
\gamma(Z,\mathbb R)\ge Q/2,\qquad
\gamma(R,\mathbb R)\ge Q.
\]

For each `a<1` and each finite `c`, sufficiently large `Q` therefore
refutes `aκ+c` for zig-zag. For balanced replacement the same argument
refutes every coefficient `a<2`. Here `β=1` throughout, so the additive
term is a single number `c(1)`, not a hidden function of `Q`.

`ProjectionExamples.lean` supplies the all-map upper certificate,
sharp real lower certificate, regular graph, realizing involution, and
the quantified affine counterexamples. Its `pairMatrix_cesaro_lower`
also instantiates PR #56's `le_bound_cesaro_lazy` on the exact two-state
family. If the switching probability is `p`, then the input constant is
exactly `1/(2p)` and every bound for the lazy Cesàro average of length
`t>0` is at least `1/(tp)`. This is a concrete worst-case `2/t` ratio,
with an independently certified optimal input.

## 3. Slowly mixing clouds rule out a universal coefficient C

Projection only examines maps constant within clouds. A different map
shows why the cloud can enter the leading coefficient.

Keep the two-state base with `Q` ports and set

\[
H_{Q,p}=(1-p)I+pJ/Q,\qquad 0<p\le1.
\]

For every map into every metric space,
`ℰ_H(x)=p 𝒱(x)`. Hence `β=1/p` is an upper certificate, and a nonconstant
real map proves it is optimal when `Q≥2`.

The port involution exchanges only the distinguished port. Define a
real map on ports that is zero at those two distinguished ports, minus
one elsewhere in the first cloud, and plus one elsewhere in the second.
The matching has zero energy on this map. Directly,

\[
\mathcal V(x)=\frac{2(Q-1)}Q,\qquad
\mathcal E_B(x)=\frac{2p(Q-1)}{Q^2},\qquad
\mathcal E_R(x)=\frac{p(Q-1)}{Q^2}.
\]

Therefore

\[
\boxed{\gamma(R,\mathbb R)\ge\frac{2Q}{p}=4\beta\kappa}.
\]

For any map invariant under the matching, a two-segment squared triangle
inequality gives `ℰ_Z(x) ≤ 4 ℰ_B(x)`. This implies the sufficient lower
bound

\[
\gamma(Z,\mathbb R)\ge\frac{Q}{4p}=\frac{\beta\kappa}{2}.
\]

These bounds already disprove a universal `Cκ+c(β)`: fix `β` large
enough relative to `C`, then increase `Q` while that `β` and `c(β)` stay
fixed. `SlowCloud.lean` formalizes this literal family with ports
`Option (Fin m)`, where `Q=m+1`. Its generic zig-zag lower bound is
sufficient for the obstruction; it is not advertised as the exact
zig-zag quotient.

**Quantifier boundary.** This family varies cloud size and may vary
cloud degree when realized by rational regular multigraphs. It rules
out an absolute `C` across all clouds. It does not alone rule out a
coefficient that depends on cloud degree, size, or topology. The next
family keeps the cloud degree fixed and addresses the degree loophole.

## 4. A fixed-degree family, with exact rational replay

Let the base be a reflecting path on `n≥2` vertices, made `Q`-regular
by loops, with one arc to each existing neighbor. Let the cloud be the
reflecting path on `Q≥2` vertices of degree two. Match
`(u,Q−1)` to `(u+1,0)` and fix all other ports. Define the integer map

\[
x(u,q)=(Q-1)u+q.
\]

This map has the same value at both ends of each matching edge. The
normalized variance and energies are

\[
\mathcal V(x)=\frac{(Q-1)^2(n^2-1)+Q^2-1}{6},
\quad
\mathcal E_R(x)=\frac{Q-1}{2Q},
\quad
\mathcal E_Z(x)=2-\frac1Q-\frac2{nQ}.
\]

The replacement quotient simplifies to

\[
\boxed{R_{n,Q}=\frac{Q((Q-1)n^2+2)}3}.
\]

For a degree-`d` reflecting path on `N` vertices, the monotone routes
from `i` to `j` have length `|i−j|`. The length-weighted load on the
directed edge `k→k+1` is

\[
\sum_{i\le k<j}(j-i)=\frac{N(k+1)(N-k-1)}2.
\]

Applying the existing routing inequality gives all-metric upper bounds

\[
\gamma(S_{n,Q},X)\le\frac Q2\left\lfloor\frac{n^2}{4}\right\rfloor,
\qquad
\gamma(H_Q,X)\le\left\lfloor\frac{Q^2}{4}\right\rfloor.
\]

For a transparent uniform argument we may deliberately use the looser
valid inputs `κ=Qn²` and `β=Q²`. Then

\[
R_{n,Q}-C\kappa
=Q\left[\left(\frac{Q-1}{3}-C\right)n^2+\frac23\right].
\]

Fix any integer `Q>3C+1`. The cloud, `β`, and `c(β)` are now fixed;
increasing `n` defeats every finite additive term. For zig-zag,

\[
\frac{\mathcal V(x)/\mathcal E_Z(x)}{Qn^2}
\longrightarrow\frac{(Q-1)^2}{6(2Q-1)}.
\]

The limit is unbounded with `Q`, yielding the same conclusion. Cloud
degree is always two, and the replacement and zig-zag outputs both have
degree four. Thus allowing `C` to depend only on cloud degree does not
rescue the unrestricted assertion.

This section is an analytic proof with independently recomputed exact
finite certificates. The general reflecting-path formulas and their
unbounded-parameter argument are **not claimed as Lean theorems** in
this continuation; they were proved later, in `FixedDegreeObstruction.lean` and `PathSharp.lean`. The all-cloud universal obstruction is separately
formalized using the simpler family of Section 3.

### Two concrete refutations

| Family | Input bounds | Candidate | Replacement lower witness | Zig-zag lower witness |
|---|---|---:|---:|---:|
| Complete cloud, `Q=20` | `κ=10`, `β=1` | `κ/2+2=7` | `20` | `10` |
| Degree-two cloud, `n=4,Q=20` | `κ=320`, `β=400` | `κ+100=420` | `2040` | `38760/77` |

The second row uses loose but valid input bounds; its computed routing
certificates are actually `40` and `100`. The verifier records both
numbers and never interprets the lower witness as an upper certificate.

`checks/small_cloud_obstruction.py` uses `fractions.Fraction` throughout.
It reconstructs `B`, `P`, `R`, and `Z`; checks nonnegativity, symmetry,
row sums, the involution and `Realises`; computes pair and edge sums;
and compares them with separate closed-form formulas. It records all
canonical routes and directed loads. Its controls reject an omitted
replacement factor `1/2`, a wrong matching, and a nonstochastic cloud;
tests additionally corrupt routing evidence and strict-refutation flags.

## 5. What the primary literature supplies

The following are sourced results, not new claims of this continuation.

* Mendel–Naor, *Nonlinear spectral calculus and super-expanders*,
  Theorems 1.3 and 1.13, prove
  `γ₊(G zigzag H) ≤ γ₊(G) γ₊(H)²`, and the corresponding balanced
  replacement bound with coefficient `6`. Their ordinary replacement
  bound has coefficient `3(d_H+1)`.
* Mendel–Naor, *Spectral calculus and Lipschitz extension for barycentric
  metric spaces*, Theorem 1.8 and Corollary 1.9, give CAT(0) Cesàro
  control of order `max{1,γ₊/t}`. Their Theorem 1.10 estimates powers
  with an outer exponent `p`; at `p=2` that is quadratic, not geometric
  decay and not an additive product theorem.
* Naor, *Comparison of metric spectral gaps*, equation (51), proves
  `γ₊((I+A)/2,d^p) ≤ 2^p+2^(2p−1)γ(A,d^p)`. At `p=2`, this is
  `γ₊((I+A)/2) ≤ 8γ(A)+4`.
* Reingold–Vadhan–Wigderson's additive estimate concerns the nontrivial
  eigenvalue/operator-norm parameter `λ`. For instance,
  `λ_Z ≤ λ_G+λ_H+λ_H²` does not turn into `γ_Z ≤ aκ+c(β)` by taking
  reciprocals. The relevant denominator can cease to be positive.

The distinction between `γ` and `γ₊` matters. The repository's
`HasBound` compares one map with itself. The two-map definition of
`γ₊` compares independent maps on the two vertex copies and controls
the absolute spectral gap on the real line. `γ≤γ₊` supplies only one
direction of comparison.

`TwoMap.lean` supplies the missing explicit predicate, `HasTwoMapBound`,
and formalizes the known lazy comparison in the repository's notation:

```
HasTwoMapBound M X γ → HasBound M X γ
HasBound M X γ → HasTwoMapBound (lazy M) X (8*γ+4)
```

The second statement requires a symmetric stochastic `M` and `γ≥0`.
It holds for arbitrary metric targets, including empty vertex types.
The proof inserts an intermediate point twice, bounds the resulting
one-map energy by cross-energy and diagonal discrepancy, and uses
the identity that lazy cross-energy is half their sum.

Lazification is essential. The two-state swap matrix has one-map
constant `1/2`. Taking `x=(0,1)` and `y=(1,0)` gives cross-variance
`1/2` and cross-energy zero, so it has no finite two-map bound.
Its lazy matrix is the complete matrix and has two-map bound one.
Thus the comparison cannot be applied while silently leaving the
matrix unchanged. A graph application must also account for the
changed regular degree and port count. The nonlinear product
theorems themselves have not been imported as assumed axioms.

Primary sources:

1. [Mendel–Naor, nonlinear spectral calculus](https://www.ias.edu/sites/default/files/math/csdm/12-13/mmendel_nonlinear_spectral_calculus_and_super_expanders.pdf).
2. [Mendel–Naor, barycentric spectral calculus](https://web.math.princeton.edu/~naor/homepage%20files/cat0-extension.pdf).
3. [Reingold–Vadhan–Wigderson, Annals article](https://annals.math.princeton.edu/2002/155-1/p04).
4. [Naor, comparison of metric spectral gaps](https://web.math.princeton.edu/~naor/homepage%20files/spectral-compare.pdf).

No novelty claim or exhaustive literature claim is made.

## 6. A valid additive inequality, and its degree limitation

For the normalized Cartesian matrix

\[
T=\tfrac12(S\otimes I)+\tfrac12(I\otimes H),
\]

for nonnegative input bounds `κ,β`, the squared triangle inequality
through `x(v,q)`, followed by the two
coordinate Poincaré inequalities, gives

\[
\boxed{\gamma(T,X)\le4\max\{\kappa,\beta\}\le4\kappa+4\beta}
\]

in every metric space. `Cartesian.lean` formalizes this positive
comparison using the same `varE` and `energy` definitions.

The graph still contains edges in both coordinates. If the input
degrees are `d` and `h`, an exact equal-half realization uses `h`
copies of each base-coordinate arc and `d` copies of each cloud arc,
giving degree `2dh`. This is not generally the unweighted Cartesian
graph of degree `d+h`.

For fixed input degree and cloud size `Q`, this construction can meet
the bare `AdditiveProduct` interface with `b=2Qh`, `C=4`, and `d=4β`.
The obstruction is the amplifier's port-room condition. For positive
`Q,h,t`,

\[
2t(2b)^t=2t(4Qh)^t\ge8Q>Q,
\]

so `Q≥2t(2b)^t` is impossible. The additive inequality is valid, but
this Cartesian realization cannot feed either conditional amplifier
adapter. It retains too much of the input degree.

The scalar theorem `not_additive_room_of_degree_ge` captures a more
general obstruction: for positive `Q,t`, any `b≥Q` makes this sufficient
room condition impossible.

## 7. Conditional fixed-length amplification is reusable

`AdditiveAmplify.lean` records the missing theorem as an explicit
`AdditiveProduct` interface. A record must provide one graph operation,
chosen before the target space, taking `Q`-regular graphs on `n` vertices
to `b`-regular graphs on `nQ` vertices, with a proved bound

\[
\kappa\longmapsto C\kappa+d,\qquad d=c(\beta).
\]

There is no asserted instance for unrestricted standard replacement
or zig-zag. Uniformity of `C` over the intended family is a substantive
premise, not a consequence of the record's syntax.

Using the existing lazy Cesàro theorem, rounding, and size-support
calculation gives the exact recurrence

\[
F(\gamma)=2C\max\{12,48\gamma/t\}+d.
\]

For `C,d≥0` and positive even `t=2τ`,

\[
\boxed{t\ge192C\quad\Longrightarrow\quad
F(24C+2d)\le24C+2d}.
\]

Thus the existing `Amplifier.expanderSeqWith` yields degree `b`, sizes
`Q^k`, and bound `24C+2c(β)` **if the product instance is supplied**.
The port-room condition remains explicit:

\[
Q\ge2t(2b)^t.
\]

The threshold for `t` is independent of `d`; it is independent of
`β` only if `C` truly is. This does not automatically make a particular
small cloud admissible. Without rounding, the scalar threshold is
`t≥96C` with fixed bound `12C+2d`.

The sufficient room estimate is still coarse. For example, even the
hypothetical parameters `C=1`, `b=4`, `t=192` require
`Q≥384·8^192=3·2^583` under this adapter. A sharper support or realization
argument could improve that estimate. Failure of this sufficient test
is not a theorem that every possible port realization fails.

For the ordering requested in which calculus follows the product, the
separate matrix-level recurrence is

\[
\gamma\longmapsto\max\{12,48(C\gamma+d)/t\}.
\]

At `t≥96C`, it preserves `12+96d/t`. Rounding this matrix back to degree
`Q` costs a factor of two. The resulting graph recurrence is

\[
F_{\mathrm{post}}(\gamma)=2\max\{12,48(C\gamma+d)/t\},
\]

and the exact invariant is

\[
\boxed{t\ge192C\quad\Longrightarrow\quad
F_{\mathrm{post}}(24+192d/t)\le24+192d/t}.
\]

`AdditiveProduct.postAmplifier` and `postExpanderSeqWith` implement this
ordering using the same port-room condition `Q≥2t(2b)^t`. They retain
degree `Q`, multiply size by `Q` at each iteration, and have bound
`24+192c(β)/t`. Thus both orderings have a complete conditional graph
assembly. Their degrees and invariant bounds differ; neither supplies
the missing graph-product theorem.

These adapters do not improve the existing replacement constants on
their own. Substituting its current coefficients `C=36β`, `d=12β`
into the preprocessing adapter gives `Γ=888β` and requires
`t≥6912β`. The accepted specialized rounded amplifier already has
better constants (`Γ=876β`, `t≥3504β`). The new interface is useful
only when a different or restricted product supplies the needed
coefficient, rather than when it merely renames the old one.

## 8. Remaining research obligations

The unrestricted M7 target is replaced by three explicit choices.

1. **A restricted standard-product theorem.** Specify the permitted
   cloud family, port routing, and base-graph invariant, and prove a
   bound on that domain. The unbounded slow-cloud and path mechanisms
   must be excluded or quantitatively bounded by actual hypotheses;
   the projection identities impose their own coefficient thresholds.
   A fixed bound preserved only on graphs in an
   iteration could suffice; the universal affine estimate is stronger
   than that need.
2. **A modified product with degree reduction.** Supply a concrete
   `AdditiveProduct` instance with uniform constants and verify its
   cardinality, regular degree, and room conditions. The Cartesian
   inequality isolates what is available analytically and what remains
   combinatorially missing.
3. **A two-map product development.** The predicate and lazy comparison
   are now explicit in `TwoMap.lean`. A route through known nonlinear
   zig-zag or derandomized-square bounds must next formalize those
   product inequalities and account for the matrix, degree, and port
   changes introduced by lazification. It must retain their actual
   multiplicative dependence on the cloud constant.

The existing C2/Jung theorem and the accepted rounded amplifier are
unchanged. This continuation advances the small-cloud obstruction and
the conditional assembly machinery; it does not certify a new small
cloud or close M7.

## 9. Source structure and replay

The eleven shared energy, graph, and upper-bound declarations have been
moved verbatim from `Statement.lean` to `GraphCore.lean`. Their names,
universes, definitions, and proof bodies are preserved. `Statement`
re-exports them and retains its Jung declarations. `Cesaro` and
`Rounding` now import `GraphCore`; `TheoremA` explicitly imports
`Statement` for its Jung specialization. This separates the graph
layer from the independent finite geometric certificate. The extraction
receipt records the exact copied blocks and import-only changes.

The support discussion in `RoundAmplify`, `Powering`, and the README
also distinguishes the actual-support lower bound from the coarse
support upper estimate used by the sufficient construction. An
exponential upper estimate alone is not an exponential lower-bound
theorem for every graph.

Use the pinned Lean 4.24.0 and Mathlib revision from `lake-manifest.json`.
After fetching the Mathlib cache, run `lake build`, then replay
`Axioms.lean` through the existing `checks/axiom_audit.py`. All new
public proof endpoints are included in that audit. No proof may rely
on `sorryAx`, a new axiom, or native evaluation trust.

From `checks`, run `python3 -m pytest -q test_small_cloud_obstruction.py`.
Generate certificates with `python3 small_cloud_obstruction.py`, and
replay a saved report with `python3 small_cloud_obstruction.py --verify
PATH`. The accompanying delivery evidence records which commands were
actually completed; source presence alone is not verification.

## 10. Verification obtained in this workspace

The actual graph-layer build passed on Lean 4.24.0 and the pinned
Mathlib revision. It compiled `GraphCore`, all six new mathematical
modules, and the reused barycentre, Cesàro, replacement, rounding,
Amplifier, and Powering dependencies through their genuine repository
imports. The serial target traversal completed 19 module checks.

The combined axiom audit passed for **81 endpoints: 73 new endpoints
and eight reused endpoints**. Every dependency reported by that audit
was one of `propext`, `Classical.choice`, and `Quot.sound`. The audit
contains the complete pre-product and post-product graph adapters,
not only their scalar recurrences. No `sorry`, `admit`, or
`native_decide` was introduced.

The exact rational verifier replayed both delivered certificates;
all **15 Python tests passed**. The certificate and test logs distinguish
valid all-map input upper certificates from output lower witnesses,
and verify rejection of malformed or falsely labelled evidence.

**Full-library limitation.** The unchanged `Certificate.lean` dependency
was terminated with exit code 137 on two attempts, including one run
alone with explicit `-j1`. Its observed memory growth is consistent
with a resource limit. The full `lake build`, the whole-library
`Axioms.lean` run, and the complete GitHub Actions workflow are therefore
not reported as passed. The graph-layer extraction does not remove
that module from the full library or weaken those gates. Its moved
declarations were checked against their original text, and affected
consumer imports were reviewed separately.

The affected downstream modules `SparseStep` and `Lemma41` also passed
actual-import builds after the extraction. The temporary local
single-worker setting was removed, restoring `lakefile.toml` exactly.

The delivery verification JSON records source hashes, commands, logs,
the separately checked downstream consumers, and this remaining gate
at the time of local replay. The pull request's hosted checks record
the subsequent integration result. M7 remains open.
