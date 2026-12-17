# R5 Lemma 11.3: the connectivity step, checked by machine

**Scope.** This checks the equality case of Lemma 11.3, the last unchecked link in R5's §11
(L2880–2925 of `paper.txt`). The rest of §11.1 is checked in
[R5-PORTS-CHECK.md](R5-PORTS-CHECK.md). Code: [`checks/lemma113.py`](checks/lemma113.py),
with six tests.

## What the step claims

Take W = F₂^{2m}. Say an ordered pair (P, P′) of m-subspaces has class r if
dim(P + P′) = m + r, and let δ(P, P′) be the squared image distance.

Suppose B₁ = 1 and B_m = m. Then every averaged quadrilateral inequality is an equality, so
every quadrilateral K + R_i + S_j of type (r, 1) has equal opposite sides:

    δ(K+R₀+S₀, K+R₁+S₀) = δ(K+R₀+S₁, K+R₁+S₁).                      (★)

**Claim (R5):** for 0 < r < m, the identities (★) force δ to be constant on class r, and
hence equal to B_r = r. R5 argues through moves on column tuples: replace one free column
by a vector outside the current span. The argument needs tuples of length < 2m.

## Checks

| Check | Method | Result |
| --- | --- | --- |
| Equality case of (4.5): opposite sides equal | by hand, from the CAT(0) midpoint inequality (4.3) | ✓; valid in every CAT(0) space |
| Tuple moves connect independent extensions of a fixed prefix, length < n | exhaustive BFS, n = 4 (all 6 cases) and n = 6 (5 cases, up to 161,280 tuples) | ✓ connected |
| Control: at length n the moves do nothing | exhaustive, n = 4 | ✓ disconnected, as it must be |
| (★) makes class r a single component | direct union-find over all class-1 pairs, m = 2 (every (1,1) quadrilateral) | ✓ one component |
| Same, for every 0 < r < m and m = 2, 3, 4 | transvection certificate (below) | ✓ for all 6 classes |
| Control: the stabiliser alone is a proper subgroup | certificate without the move | ✓ fails, as it must |
| Cube presentation: the 2^ℓ spaces have class = Hamming distance, < m | exhaustive, m ≤ 4, ℓ < m | ✓ |

**How the certificate works.** The graph on class-r pairs joined by (★) is invariant under
GL(2m, 2), which acts transitively on class r. Let x₀ be a pair and C its component. Then
H = {h : h x₀ ∈ C} is a subgroup. It contains Stab(x₀), and it contains g, an element
sending x₀ to a (★)-neighbour (here g swaps S₀ and S₁). So C is the whole class whenever
⟨Stab(x₀), g⟩ = GL.

To show that, start from the elementary transvections that fix both P and P′. Close them
under conjugation by those transvections and g. If every one of the
(2^{2m} − 1)(2^{2m−1} − 1) transvections is reached, then the generated group contains
SL(2m, 2) = GL(2m, 2). This happens for every class with m ≤ 4, in under a second; for
m = 4 there are 32,385 transvections. The m = 2 certificate agrees with the direct
union-find.

**Why this covers what R5 uses.** In the planar case ℓ = 2, and §11.1 takes a power of
two m > ℓ, so m = 4. The corollary C₂ of [CAT0-EXPANDER-TEST.md](CAT0-EXPANDER-TEST.md)
(dimension ≤ 2, so ℓ = 3) also needs only m = 4. For general m, R5's tuple argument is
right; I re-derived it. Any single-column change that keeps independence is simulated by
at most two out-of-span moves, and such changes connect all extensions, because
elementary column operations on extended bases generate the stabiliser of the prefix.

## Consequence

Every step of R5's §11.1 has now been checked:
- Lemma 11.3: the averaging, the equality case, the connectivity, the cube and the compactness;
- §11.1.2: the sparse matrices;
- §11.1.3: the amplification.

So the metric corollary is checked end to end in its combinatorial and analytic core:

> **C₂.** There are bounded-degree regular graphs G_k with |G_k| → ∞ and
> sup_k γ(G_k, d_X²) < ∞, uniformly over all complete CAT(0) spaces X of geometric
> dimension ≤ 2.

This includes Kondo's and Mendel–Naor's cones. The same holds for C_n for every n, using
R5's general connectivity argument. It rests on two cited facts, since checked at source in
[CITED-FACTS-CHECK.md](CITED-FACTS-CHECK.md):
1. Ultralimits of CAT(0) spaces of dimension ≤ n have dimension ≤ n (Lytchak, GAFA 2005,
   Lemma 11.1, as restated by Caprace–Lytchak; an earlier citation here named the wrong paper).
2. An isometric Q_ℓ in a CAT(0) space spans a flat ℓ-cube. This is R5 §4.4, audited sound;
   for ℓ = 2 it is the classical flat-rectangle theorem.

Eskenazis's 2022 Bourbaki survey ([2201.12620](https://arxiv.org/abs/2201.12620),
Question 5) lists the strong form of this question as open, and a quick search found no
later answer. **This would be a new result. It should go to experts as a standalone
statement, separate from R5's spectral claims, with R5's §11.1 as the proof.**
