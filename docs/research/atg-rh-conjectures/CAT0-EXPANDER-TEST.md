# Testing R5's implied CAT(0) expander statement

[R5-PLANAR-AUDIT.md](R5-PLANAR-AUDIT.md) noted that R5's §11 (Proposition 11.2, "port
graphs from cube exclusion") uses nothing about spectral spaces beyond three properties:
CAT(0), closure under rescaled ultralimits, and exclusion of a cube. This file states the
resulting metric theorem, places it in the literature, and tests it with what is provable
or computable now. Code and tests: [`checks/cat0_expanders.py`](checks/cat0_expanders.py),
plus nine tests in `checks/test_checks.py`.

## The statement

For a regular graph G with normalized adjacency, and x : V → X, write

    V(x) = |V|⁻² Σ_{i,j} d(x_i,x_j)²,     E_G(x) = |V|⁻¹ Σ_{i,j} G_ij d(x_i,x_j)²,

and let γ(G, 𝒳) be the least γ with V ≤ γ·E_G for every x into every X ∈ 𝒳.

**S_ℓ.** Let 𝒳 be a class of complete CAT(0) spaces, closed under rescaling and
ultralimits, none of which contains an isometric copy of Q_ℓ = {0,1}^ℓ ⊂ ℝ^ℓ. Then there
are d-regular graphs G_n with |G_n| → ∞ and sup_n γ(G_n, 𝒳) < ∞.

R5 proves S_ℓ for its class of spectral spaces (§11.1). The proof uses the class only
through barycentres and Lemma 11.3, and Lemma 11.3 uses only the CAT(0) quadrilateral
inequality, its equality case and ultralimit closure.

**The concrete consequence C_n.** Fix n. Let 𝒳_n be the class of complete CAT(0) spaces
of geometric dimension ≤ n.
- 𝒳_n is closed under rescaling.
- It is closed under ultralimits: dimension does not increase in the limit (Lytchak's
  Lemma 11.1, as cited in [2404.19273](https://arxiv.org/abs/2404.19273); not re-checked here).
- It excludes Q_{n+1}: an isometric cube in a CAT(0) space spans a flat cube (R5 §4/§7,
  audited sound), which has dimension n + 1.

So S_{n+1} gives **C_n: for every n there are bounded-degree graphs that are uniform
expanders for every CAT(0) space of dimension ≤ n.**

## Where this sits in the literature

- **Open in general.** Whether every CAT(0) space admits regular expanders, and whether
  one sequence works for all of them, is Question 5 in Eskenazis's 2022 Bourbaki survey
  ([2201.12620](https://arxiv.org/abs/2201.12620), §6.4). C_n would answer the strong form
  for finite dimension.
- **Known positive cases.** Every classical expander works, with constant ≲ 1/λ₁, for any
  family with Izeki–Nayatani invariant sup δ < 1. Examples:
  - smooth Hadamard manifolds (Wang);
  - spaces with proper cocompact actions (Toyoda, [1102.0729](https://arxiv.org/abs/1102.0729));
  - spaces whose tangent cones are products of cones over a GH-precompact family
    (Toyoda, [1010.1963](https://arxiv.org/abs/1010.1963)).
- **Where those tools stop.** Kondo (Math. Z. 2012) built a CAT(0) space with δ = 1: the
  Euclidean cone over expanders, which contains some classical expanders bi-Lipschitzly.
  Mendel–Naor ([1306.5434](https://arxiv.org/abs/1306.5434), Thm 1.1) showed that random
  regular graphs fail against cones over random graphs, with γ ≳ (log n)², while specially
  built zigzag graphs succeed. All of these spaces are 2-dimensional. So C_2 is already
  beyond the δ method and covers both examples.

## Results

| Test | What it checks | Outcome |
| --- | --- | --- |
| T1 | S_2 on R-trees (dimension 1) | **holds for every graph**: γ ≤ 2/λ₁ (proved and tested) |
| T2 | C_2 against cones over graphs | **necessary condition**: the graphs must have bounded girth (proved; cages tested) |
| T3 | Lemma 11.3 without cube exclusion | **hypothesis is sharp**: η = 0 in a Bruhat–Tits building; η_Hilbert = m − 2 + 2^{1−m} (computed exactly) |

No counterexample was found. Every known constraint is consistent with S_ℓ.

### T1: trees have δ = 0, so classical expanders already suffice

*Claim.* For every finite measure μ on an R-tree T with barycentre b, there is a map
φ : supp μ → ℝ² such that:
- φ is 1-Lipschitz;
- |φ(x)| = d(x, b);
- ∫φ dμ = 0.

*Proof.* Put φ(x) = d(x,b)·u_B for x in the branch B at b, with u_B a unit vector.
- **Same branch:** d(x,y) ≥ |d(x,b) − d(y,b)|.
- **Different branches:** d(x,y) = d(x,b) + d(y,b) ≥ |φ(x) − φ(y)|, for any choice of unit vectors.

The first variation of Σ d(·,p)² at b shows that no branch weight a_B = ∫_B d(x,b) dμ
exceeds half the total. These are exactly the side lengths of a closed polygon, so unit
vectors with Σ a_B u_B = 0 exist (`closure`). ∎

Applying the spectral gap to φ∘f gives, for every graph G and every f into every tree,
Var_b ≤ E_G/(2λ₁) and hence V ≤ 4·Var_b ≤ (2/λ₁)·E_G. The factor 4 is attained by a star.
Hilbert space has V ≤ E_G/λ₁. So for ℓ = 2 restricted to trees, S_2 holds with any
classical expander, and no special construction is needed. Tests:
`test_tree_barycenter_and_zero_izeki_nayatani_embedding` (60 random trees and measures)
and `test_every_expander_is_a_tree_expander_with_twice_the_hilbert_constant`.

### T2: the girth obstruction in dimension 2

*Lemma.* Let G be d-regular with girth g, and put θ = 2π/g.
- The metric graph with edge length θ has every cycle of length ≥ 2π. It is therefore
  CAT(1), and its Euclidean cone Cone_θ(G) is a 2-dimensional CAT(0) space.
- Send each vertex to radius 1. Edges then have squared length 2 − 2cos θ ≤ θ².
- Pairs at graph distance ≥ g/4 subtend angle ≥ π/2, so their squared distance is ≥ 2.

Hence

    γ(G, Cone_θ(G)) ≥ (1 − β)·g²/(2π²),     β = P[d_G(i,j) < g/4].

The Moore bound n ≥ (d−1)^{⌊(g−1)/2⌋} makes β → 0 as g → ∞. **So any family witnessing
C_2 must have bounded girth.** Mendel–Naor add that it cannot be random either.

| graph | n | girth | 1/λ₁ (Hilbert) | cone V/E | lemma's bound |
| --- | --- | --- | --- | --- | --- |
| Heawood | 14 | 6 | 1.89 | 2.64 | 1.30 |
| McGee | 24 | 7 | 3.00 | 3.90 | 2.07 |
| Tutte–Coxeter | 30 | 8 | 3.00 | 4.94 | 2.81 |
| Tutte 12-cage | 126 | 12 | 5.45 | 12.14 | 6.72 |

R5's port graphs meet this condition by design: they are built from Grassmann graphs,
holding arcs and parallel edges, which are full of short cycles. I have not computed
their girth.

### T3: Lemma 11.3 needs its hypothesis, and Hilbert space doesn't

Lemma 11.3 claims B_m ≤ (m − η)·B_1 uniformly on Gr(m, F₂^{2m}), where B_r is the mean
squared distance over pairs with dim(U + V) = m + r. For a single CAT(0) space this is a
property of the distance-regular Grassmann graph J₂(2m, m).

- **Hilbert space.** The supremum of B_m/B_1 over all Hilbert-valued maps is
  max_{j≥1} (1 − ω_j(m))/(1 − ω_j(1)), where the ω_j are spherical functions from the
  intersection array. Computed in exact rationals for m ≤ 6, it equals **2 − 2^{1−m}**,
  attained at j = 1. So η_Hilbert = m − 2 + 2^{1−m} > 0, even though Hilbert space
  contains every cube. As a sanity check, the Hamming scheme gives exactly m (η = 0), as
  it must, since √Hamming is the cube itself.
- **A space with η = 0.** Let K = F₂((t)), O = F₂[[t]], L₀ = O^{2m}, and
  L_U = tL₀ + Ũ·O. Given U and U′, choose an F₂-basis adapted to both, lift it to an
  O-basis e of L₀, and write U = ⟨e_I⟩, U′ = ⟨e_J⟩.
  - Then L_U = ⊕_{i∈I} O e_i ⊕ ⊕_{i∉I} tO e_i lies in the apartment of e, at the vertex
    1 − 1_I ∈ ℤ^{2m}/ℤ𝟙.
  - The difference 1_J − 1_I has coordinate sum zero and squared norm 2|I∖J| = 2r.
  - So U ↦ L_U embeds (Gr, √(2r)) isometrically in the Bruhat–Tits building of
    PGL_{2m}(K), which is CAT(0). There B_r = 2r exactly, so B_m = m·B_1 and η = 0.
  - The building has flats of dimension 2m − 1 and contains Q_ℓ, just as R5's equality
    argument predicts.

So the gain in Lemma 11.3 is not uniform over all CAT(0) spaces, and R5's route cannot
give universal Hadamard expanders: cube exclusion, or something like it, is needed. That
matches Question 5 staying open. R5's statement is consistent with it, and does not
overreach.

## Verdict and next steps

- **Status of S_ℓ:** untested beyond these checks, but consistent with every known
  constraint:
  - trees, where it is proved outright;
  - Kondo and Mendel–Naor cones, which are 2-dimensional and defeat only large-girth or
    random graphs;
  - the building, where the hypothesis is sharp.
- **The open part:** C_2 would be a new theorem: universal expanders for all 2-dimensional
  CAT(0) spaces, including every cone over a graph. Unless §11 contains an error, R5
  proves it in passing.
- **Next check:** §11.1.2–11.1.3 are now verified in [R5-PORTS-CHECK.md](R5-PORTS-CHECK.md):
  correct, and self-contained rather than reliant on Mendel–Naor. Lemma 11.3's connectivity
  step is checked by machine in [LEMMA113-CHECK.md](LEMMA113-CHECK.md). C_n is therefore
  checked end to end; its two cited facts are checked at source in
  [CITED-FACTS-CHECK.md](CITED-FACTS-CHECK.md).
- **Not done:** the girth of R5's actual port graphs, and any explicit η for a
  2-dimensional class. R5's η is obtained by compactness and is not effective.
