# Small-cloud formal gaps: fixed degree and integer zig-zag graphs

This continuation starts from main
`9e5b869001f723aefdf8ef240e059b3736b9269b`, after merged
[PR #59](https://github.com/larsbx/my-math-homelab/pull/59) and
[PR #58](https://github.com/larsbx/my-math-homelab/pull/58).
It addresses the parameterized fixed-degree family left in
[the preceding continuation](SMALL-CLOUD-CONTINUATION.md), and the missing
integer-graph realization of the two-map zig-zag theorem. M7 remains open.

## 1. Definitions and input upper certificates

The energies are the existing definitions in `C2Core/GraphCore.lean`:

\[
V(f)=\frac{1}{|V|^2}\sum_{u,v}d(f(u),f(v))^2,
\qquad
E_A(f)=\frac{1}{|V|}\sum_{u,v}A_{uv}d(f(u),f(v))^2.
\]

`HasBound A X κ` quantifies over **every** map into the target. A ratio
from one chosen map supplies a lower bound and is not an input upper
certificate. `RegGraph` counts a loop as one arc and normalizes its natural
adjacency matrix by its degree.

`ReflectingPath.graph N d` is the path on `Fin N`, with one arc in each
direction between consecutive vertices and enough loops to make every row
sum to `d`. The hypotheses are `2 ≤ N` and `2 ≤ d`. Its energy is exactly

\[
E_G(x)=\frac{2}{dN}\sum_{i=0}^{N-2}d(x_i,x_{i+1})^2.
\]

The triangle inequality and finite Cauchy inequality give

\[
d(x_i,x_j)^2\le N\sum_{k=0}^{N-2}d(x_k,x_{k+1})^2,
\qquad V(x)\le \frac{dN^2}{2}E_G(x).
\]

This proves `ReflectingPath.hasBound_half` for every metric target, without
a CAT(0) assumption. The weaker `hasBound` and the degree-two specialization
`hasBound_two` provide the convenient certificates used below. The proof
does not depend on an exact canonical-routing load formula.

For the base `G = ReflectingPath.graph n Q` and cloud
`H = ReflectingPath.graph Q 2`, `FixedDegree.input_bounds` therefore gives

\[
\kappa=Qn^2,\qquad \beta=Q^2,
\]

with both bounds valid for every metric target. Neither is asserted optimal.

## 2. Matching and lower witness

`PathPortWitness.matching` exchanges
`(u,Q−1)` with `(u+1,0)` for each consecutive pair of base vertices and fixes
every other port. `matching_involutive`, `ports_card`, and `realises` prove
that this is an involution with exactly the port counts required by the
existing `Realises` predicate. In particular, the two endpoint cases and
`Q = 2` use the same graph definition.

The real-valued map is

\[
f(u,a)=(Q-1)u+a.
\]

The exchanged ports have equal values. Thus `witness_matching` gives zero
matching energy. `PathMoments` proves the finite first and second moments
used to compute its variance; no limit or numerical approximation enters:

\[
V(f)=\frac{(Q-1)^2(n^2-1)+Q^2-1}{6}>0.
\]

Each internal path edge changes this witness by one. Consequently

\[
E_{I\otimes H}(f)=\frac{Q-1}{Q},\qquad
E_{\mathrm{repl}}(f)=\frac{Q-1}{2Q}.
\]

For every valid replacement bound `γ`, `replacement_lower` gives the exact
test-map lower ratio

\[
\frac{Q((Q-1)n^2+2)}{3}\le\gamma.
\]

For zig-zag, the formal proof uses the existing matching-invariance estimate
`energy_zigzag_le_four_inner`. It proves the sufficient lower bound

\[
\frac{Q((Q-1)n^2+2)}{24}\le\gamma.
\]

This is one eighth of the replacement ratio. The sharper formula
`E_zigzag(f) = (2nQ−n−2)/(nQ)` remains an exact rational replay result in
`checks/small_cloud_obstruction.py`; this continuation does not claim a Lean
proof of that sharper equality. It was proved later:
`FixedDegree.energy_zigzag_witness` in `PathSharp.lean`.

## 3. No uniform affine coefficient, even at cloud degree two

For every real `C` and every real-valued function `c`, the family refutes
the assertion that all its products satisfy

\[
\gamma\le C\kappa+c(\beta).
\]

The order of choices matters. For the replacement lower ratio put `r = 3`;
for the sufficient zig-zag ratio put `r = 24`. Choose
`Q > max(2,rC+1)`. The coefficient

\[
k=\frac{Q(Q-1-rC)}r
\]

is positive. Now **fix that cloud**, so `β = Q²` and `c(β)` are fixed, and
choose `n` large enough that `kn² > c(Q²)`. The difference between the
lower ratio and the proposed upper value is

\[
kn^2+\frac{2Q}{r}-c(Q^2)>0.
\]

`no_uniform_replacement` and `no_uniform_zigzag` formalize this argument.
It allows arbitrary signs of `C` and `c`; there is no concealed positivity
assumption on the proposed coefficient or additive term.

The outputs are actual integer multigraphs. `replacementGraph` reuses
`replGraph`, and `zigzagRegGraph` uses the new integer zig-zag construction.
Both have type `RegGraph (n * Q) 4`. Their normalized matrices are exactly
the product matrices after `finProdFinEquiv` relabelling. The bound
equivalences, graph lower bounds, and `no_uniform_*Graph` endpoints transport
the obstruction to these literal degree-four graphs.

### Concrete instance

For `n = 4`, `Q = 50`, the input certificates are `κ = 800` and `β = 2500`.
The candidate with `C = 1` and `c(β) = 100` is `900`.

| Quantity | Exact value |
| --- | ---: |
| Cloud degree | 2 |
| Each output degree | 4 |
| Output vertices | 200 |
| Variance | 6419 |
| Internal energy | 49/50 |
| Matching energy | 0 |
| Replacement energy | 49/100 |
| Replacement lower ratio | 13100 |
| Sufficient zig-zag lower ratio | 3275/2 |
| Sharper replayed zig-zag ratio | 641900/197 |

`concrete_input_bounds` states both all-map upper certificates.
`concrete_replacement_counterexample` and `concrete_zigzag_counterexample`
state that the corresponding integer graphs do not have bound `900` on
the real line. The conservative zig-zag inequality already suffices.

## 4. Every fixed positive unrounded calculus length

The existing `FixedCalculusObstruction` proves, in every metric target,

\[
E_{L_t(A)}(f)\le\frac{t^2}{2}E_A(f),\qquad
L_t(A)=\frac1t\sum_{j=1}^t\left(\frac{I+A}{2}\right)^j,
\quad t>0.
\]

The new `no_uniform_replacement_after_cesaro` and
`no_uniform_zigzag_after_cesaro` reuse `HasBound.of_cesaro_lazy`. A proposed
upper bound after this stage would give a raw-product bound with both `C`
and `c` multiplied by `t²/2`, contradicting section 3. Positive variance
first forces any actual proposed bound to be nonnegative, as required by
the reverse transfer lemma.

Here `t` is fixed before varying the graph family. This does not exclude
lengths depending on `Q` or `β`, different products, or a restricted
admissible family. The negative witnesses are real-valued; the repository
separately proves `cat0_real`.

### The actual rounding step also preserves this obstruction

`RoundingUpper.lean` supplies the missing upper comparison for the existing
rounding operation. Suppose `M` is symmetric stochastic, `D > 0`, and
`D M` is a natural matrix. If the rounded degree `h` satisfies `h ≥ 2D`,
then a nonzero entry obeys `D M_uv ≥ 1`, hence `h M_uv / 2 ≥ 1`. Therefore

\[
\lceil h M_{uv}/2\rceil\le h M_{uv}/2+1\le h M_{uv}.
\]

The off-diagonal rounded weight is at most `M_uv`, and diagonal padding
costs no energy. Together with the existing lower comparison, this gives

\[
\tfrac12 E_M(f)\le E_{\mathrm{roundGraph}}(f)\le E_M(f).
\]

**This upper comparison uses the denominator hypothesis; support alone
is insufficient.** The new exact negative
control uses the two-state matrix with crossing probability `1/10` and
rounded degree `4`. The support condition holds, but rounding changes the
crossing probability to `1/4`, increasing the witness energy from `1/10`
to `1/4`. Claiming denominator `2`, or using degree `4` with the valid
denominator `10`, is rejected by the controlled replay.

For a degree-`b` graph and length `t`, `cesaro_int` already provides the
explicit common denominator `D = t(2b)^t`. It need not be the minimal
denominator. The actual `additivePrep` uses `t = 2τ` and requires rounded
degree at least `2D`, so `HasBound.of_additivePrep` transfers any nonnegative
rounded bound `γ` back to the original graph with bound `γ·2τ²`.

`FixedDegreeRounded.lean` applies this to both degree-four path products.
The required room is exactly

\[
Q\ge 2\bigl(2\tau\,8^{2\tau}\bigr).
\]

`choose_parameters_above` chooses the cloud beyond this threshold before
increasing `n`. For every fixed positive `τ`, `no_uniform_rounded_replacement`
and `no_uniform_rounded_zigzag` exclude a cloud-independent coefficient in
`Cκ+c(β)` for this actual calculus-and-rounding operation. Their sufficient
lower ratios are respectively

\[
\frac{Q((Q-1)n^2+2)}{6\tau^2},\qquad
\frac{Q((Q-1)n^2+2)}{48\tau^2}.
\]

The rounded graphs have **degree `Q`**, while the raw product graphs have
degree four. For `τ = 1`, `Q = 256`, `n = 2`, room holds at equality;
the input certificates are `κ = 1024`, `β = 65536`. The two sufficient
lower ratios are `130816/3` and `16352/3`, both above `κ+100 = 1124`.
The concrete Lean endpoints and the exact rational replay use those values.

Meeting room is not the separate, β-dependent seed condition required by
the existing `roundAmplifier`; this example is not asserted to be an
admissible amplifier seed. The result concerns this specified rounding
rule and common-denominator construction, not every possible rounding
procedure.

## 5. Positive result: the two-map theorem on an integer graph

`ZigzagGraph.lean` counts the two internal arcs in natural numbers:

\[
A_Z(p,q)=\sum_a B(p,a)B(\mu a,q),\qquad
B((u,i),(v,j))=\mathbf 1_{u=v}A_H(i,j).
\]

Its row sum is `h²`; symmetry follows from the involutive matching.
`zigzagGraph_M` proves that dividing this natural adjacency by `h²`
gives precisely `inner H.M * permM μ * inner H.M`, after relabelling.

`exists_zigzagGraph_twoMap` chooses a graph
`Z : RegGraph (n * Q) (h * h)` before the metric target. The existing
two-map hypotheses on the base and cloud imply

\[
\gamma_+(Z)\le\kappa_+\beta_+^2.
\]

The one-map corollary `exists_lazy_zigzagGraph` correctly matches the ports
of the existing lazy-base realization. A degree-`Q` base becomes a
degree-`2Q` graph; the hypothesis therefore supplies a cloud on `2Q`
vertices. Lazifying that cloud gives output degree `(2h)²`, with bound

\[
(8\kappa+4)(8\beta+4)^2.
\]

This port doubling describes this particular realization. It is not a
minimality theorem for all possible realizations. The cloud factor remains
multiplicative, so this result does not instantiate the additive amplifier.

## 6. Verification and remaining work

Local verification used Lean 4.24.0 and Mathlib commit
`f897ebcf72cd16f89ab4577d0c826cd14afaafc7`; the existing toolchain, dependency
manifest, and Lake configuration are unchanged.

| Check | Result |
| --- | --- |
| Seven new Lean modules | All compile successfully |
| Existing imported prerequisites | 22 modules compile successfully |
| New public theorem endpoints | 70, each registered exactly once in `Axioms.lean` |
| Scoped recursive axiom audit | 246 expected, 246 reported; no errors, missing reports, or nonstandard axioms |
| Exact rational regressions | 30 passed: 24 existing and six new rounding controls |
| Independent `n=4`, `Q=50` certificate replay | Passed, including natural degree-four arc counts |
| Workspace conformance | 69 tests and 10 subtests passed |
| Import/source-lock verification | All 18 sources match their locks |

The allowed axioms in the scoped audit are exactly `propext`,
`Classical.choice`, and `Quot.sound`. No proof holes, new axioms, native
evaluation, or changes to existing mathematical definitions were introduced.
Some local compiler logs contain ordinary tactic-style linter suggestions.

The local Lean claim covers the 29-module import closure of the new graph
and calculus results. It does not stand in for a local rebuild of the
unrelated finite Jung-certificate chain. The existing hosted workflow
retains the full `lake build`, complete axiom registry (now 448 entries),
proof-hole scan, and conjecture-statement elaboration gates. It also runs
the new rounding controls. The accompanying verification bundle records
source hashes, compiler receipts, the scoped audit input/output, and exact
replay results.

The direct module build is reproducible with:

```sh
lake exe cache get
lake build C2Core.FixedDegreeRounded
python3 -m pytest -q ../checks/test_small_cloud_obstruction.py \
  ../checks/test_fixed_calculus_obstruction.py ../checks/test_integral_rounding.py
```

The complete-library and full-registry commands remain in
`.github/workflows/c2-lean.yml`.

M7 still needs a modified product, or an explicitly restricted family with
an adequate estimate and degree reduction. The existing `Amplifier`,
`Powering`, `AdditiveProduct`, calculus, and rounding adapters remain the
interfaces for such a result. The routing floor from PR #58 is already
formalized and is not counted again as new work here. The general sharp
path-routing loads and the exact zig-zag path energy are also not claimed
as newly formalized results here; `PathSharp.lean` proves both.
