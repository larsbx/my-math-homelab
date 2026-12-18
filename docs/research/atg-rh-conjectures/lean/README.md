# C2Core: the finite core of C₂ in Lean

A Lean 4 + Mathlib formalization of the finite and algebraic steps of
[C2-NOTE.md](../C2-NOTE.md). It builds with no `sorry` and no `native_decide`: every
theorem below depends only on `propext`, `Classical.choice` and `Quot.sound`
(`lake env lean Axioms.lean`). The repository's CI does **not** build it.

```sh
lake exe cache get   # prebuilt Mathlib (v4.24.0, pinned in lake-manifest.json)
lake build           # about 12 min, almost all in C2Core/Certificate.lean
lake env lean Axioms.lean
```

## What is proved

| Note | Lean | Statement |
| --- | --- | --- |
| Lemma 2.1 | `quad_ineq`, `quad_eq` | In any metric space with unique midpoints satisfying (P1) (`MidpointSpace`), AC² + BD² ≤ AB² + BC² + CD² + DA²; at equality the diagonals share their midpoint and opposite sides are equal |
| Lemma 3.2, group step | `eq_top_of_transvections` | A subgroup of GL(n, 𝔽₂) containing every elementary transvection is everything (via Mathlib's Gauss reduction) |
| Lemma 3.2, certificate | `CertMR.generate`, m ≤ 4, 0 < r < m | The elementary transvections fixing P and P′ (`stab`), with the move g (`move`), generate GL(2m, 𝔽₂). Every elementary transvection is checked to be an explicit word of length ≤ 9 in them, by the kernel |
| Lemma 3.2, setting | `CertMR.dims`, `CertMR.move`, `mapsInto_iff` | (P, P′) has class r; g sends (K+R₀+S₀, K+R₁+S₀) to (K+R₀+S₁, K+R₁+S₁); the entrywise "maps 𝔽₂^S into 𝔽₂^T" test is equivalent to the vector statement |
| Coordinate subspaces | `finrank_coordSub`, `coordSub_union`, `smul_coordSub` | dim 𝔽₂^S = \|S\|; 𝔽₂^S + 𝔽₂^T = 𝔽₂^{S∪T}; an invertible matrix with `MapsInto S T`, \|S\| = \|T\|, carries 𝔽₂^S onto 𝔽₂^T |
| Lemma 3.2, transitivity | `exists_equiv_pair` (any field) | Pairs (P, P′), (Q, Q′) with equal dim P, dim P′, dim P ∩ P′ are related by a linear automorphism; hence GL(2m, 𝔽₂) is transitive on class r |
| Lemma 3.2, reduction | `star_act`, `orbit_const`, `lemma32`, `lemma32_coord` | (★) and class r are GL-invariant; if δ cannot tell w·x₀ from w·(u·x₀) for generators u, it is constant on the orbit; so any δ equal on (★)-related pairs is constant on class r |
| **Lemma 3.2** | `lemma32_m_r`, m ≤ 4, 0 < r < m | For every class: any δ on pairs of m-subspaces of 𝔽₂^{2m} with δ x = δ y for (★)-related x, y is constant on class r |
| CAT(0) ⇒ (P1) | `CAT0`, `comparison_vertex`, `CAT0.cn`, `CAT0.midpointSpace` | CAT(0) defined by comparison triangles in ℂ [BH II.1.1]; comparison triangles exist; the CN inequality follows from comparing a vertex with the opposite midpoint (Apollonius); so every CAT(0) space, complete or not, is a `MidpointSpace` |
| **(P1′)** | `CAT0.comp'`, `CAT0.stewart`, `CAT0.convex_dist_sq`, `CAT0.flat_line`, `CAT0.flat_vertex`, `CAT0.flat_cevian`, `CAT0.flat`, `CAT0.p1_eq` | Sharp (P1) at the midpoint of [x, y] puts every point of [x, y] at its comparison distance from every point of [x, z] and of [y, z]. No angles: along a geodesic, d(q, β s)² − s² is convex, so d² − model² is convex and ≤ 0, and one interior zero forces it to vanish; cevians, then a limit along [z, m], carry this to [x, z] |
| Definition check | `geod_real`, `comparison_real`, `cat0_real` | ℝ is CAT(0), with equality in every comparison: its geodesics are affine and its comparison triangles are affine isometric images |
| Lemma 3.1, type (k, 1) | `B_class`, `B_quad`, `CoordCert.step_le` | B f x, the GL-mean of d(f(gU), f(gV))², depends only on the class of x; averaging Lemma 2.1 gives B_{k+1} ≤ B_k + B_1 |
| Lemma 3.2, averaging | `B_quad_eq`, `lemma32_avg` | Equality of the averages makes every quadrilateral g·(P, P′, gP′, gP) flat; with B₁ = 1 and B_m = m, B_k = k for 1 ≤ k ≤ m and every class-r pair has d² = r |
| **Lemma 3.2, complete** | `lemma32_full_m`, m = 2, 3, 4 | For any f from subspaces of 𝔽₂^{2m} to a `MidpointSpace`: B₁ = 1 and B_m = m imply d(f(U), f(V))² = r for every class-r pair, 0 < r < m |
| Lemma 3.3, counts | `cube_classes`, ℓ < m ≤ 4 | P_σ has m coordinates, P_σ ∪ P_τ has m + Hamming(σ, τ), and Hamming(σ, τ) < m |
| **Lemma 3.3** | `cube_classR`, `lemma33`, `cube_4_3` | (P_σ, P_τ) has class Hamming(σ, τ), and class 0 means equal; so under Lemma 3.2's conclusion d(f(P_σ), f(P_τ))² = Hamming(σ, τ). For C₂ (m = 4, ℓ = 3): B₁ = 1 and B₄ = 4 give an isometric Q₃, in any CAT(0) space (`cube_4_3_cat0`) |
| R5 §4.4 | `Rectangle.slacks` | Every bound the filling uses is an equality in the model rectangle, for all real a, b, s, t |
| R5 §4.4 | `Rectangle.convex_of_cat0`, `Rectangle.convex_zero` | The CAT(0) inequality along a geodesic makes d(z, γt)² − L²t² convex; a convex function on [0, 1] vanishing at 0, s, 1 vanishes identically |
| R5 §4.4 | `CAT0.rect_mid`, `CAT0.rect_corner`, `CAT0.rectangle` | Rectangle step: four points with rectangle side and diagonal lengths in a CAT(0) space have a common diagonal midpoint, and for geodesics α = [A, B], δ = [D, C], d(αp, δq)² = (q − p)² + b² for all p, q ∈ [0, a]. So [A, B] ∪ [D, C] spans a flat rectangle |
| **R5 §4.4, cube filling** | `CAT0.fill`, `CAT0.fill_iso`, `CAT0.cube_fill`, `cube_4_3_fill` | In a CAT(0) space, any g : {0,1}ⁿ → X with d(gσ, gτ)² = Hamming(σ, τ) extends to F : [0,1]ⁿ → X with d(Fu, Fv)² = ‖u − v‖². Proof by stages: coordinate k is filled along geodesics, and `fill_iso` keeps the map isometric by the rectangle step. For C₂: B₁ = 1 and B₄ = 4 give an isometric solid [0,1]³ |
| **B is the class mean** | `orbit`, `card_fibre`, `sum_orbit`, `B_eq_orbit`, `B_class_mean` | Orbit–stabilizer for `actP`: the class of x is its GL-orbit, each fibre of g ↦ g·x has the size of the stabilizer, so `B f x` (mean over GL) equals the mean of d² over the class-r pairs, the note's B_r |
| **Cor. B, Jung step (n = 2)** | `p1_twice`, `CAT0.mid_eq_avg`, `CAT0.tet_jung`, `cube_4_3_jung` | In a CAT(0) space, the tetrahedron 000, 110, 101, 011 of an isometric Q₃ has diam² = 2 and, for every y in the whole space, max d(y, T)² ≥ 3/4 > c₂²·diam² = 2/3. By (P1) three times at the centre, the midpoint of the face-diagonal midpoints, which the filled cube puts 1 apart. For C₂: B₁ = 1 and B₄ = 4 give this Jung violation |
| Cor. B, Jung | `jung_strict`, `cube_le_jung`, `simplex_centroid`, `simplex_edge`, `cube_centre` | c_n² < c_{n+1}² and 1/4 ≤ c_n² (n ≥ 1); centroid and edge distances of the regular simplex and the cube |

`C2Core/Certificate.lean` and `C2Core/Lemma32.lean` are generated by
`checks/lean_certs.py`; a test in `checks/test_checks.py` fails if they drift from it.

## What is *not* proved here (hypotheses of the whole argument)

- **Lemma 3.2 for m > 4**: the certificate is only generated for m ≤ 4 (all C₂ needs).
- **Lemma 3.1 beyond type (k, 1)**: only the (k, 1) quadrilaterals of the certificates
  are formalized; they are all Lemma 3.2 needs (B_m ≤ B_{m−1} + B_1 ≤ … replaces
  B_m ≤ B_r + B_{m−r}).
- **More CAT(0) geometry**: R5 §4.4 is now formal in full. (P1′) is proved in the form §4.4 uses (side-to-side distances), not as BH's full
  Flat Triangle Lemma (interior points, isometric convex hull). (`CAT0` is defined here, by comparison triangles, since
  Mathlib has no CAT(0) spaces; `cat0_real` checks it on the line.)
- **Everything analytic**: Lemma 3.4 (compactness, ultralimits), Lemmas 4.1–5.2,
  Theorem A, the ultralimit dimension bound and the Jung criterion itself (Caprace–Lytchak:
  dim ≤ n ⇔ rad ≤ c_n·diam). Lean proves the violation (`cube_4_3_jung`); that a
  violation forces dim > 2 is cited.
- **Corollary B for n ≠ 2**: the Jung step is proved only for n = 2, the case C₂ uses
  (there the regular simplex is a vertex tetrahedron of Q₃).
