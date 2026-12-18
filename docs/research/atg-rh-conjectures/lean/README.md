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
| **Statement of C₂** (stated, not proved) | `varE`, `energy`, `IsSymmStoch`, `HasBound`, `SpaceClass`, `BoundOn`, `RegGraph`, `IsExpanderSeq`, `jungSq`, `JungBound`, `JungCAT0`, `JungC2` | The note's §1 definitions, and the target `JungC2`: one expander sequence for every complete CAT(0) space satisfying the 2-dimensional Jung bound. **Its definitions need review; see below** |
| Checks on the statement | `RegGraph.symmStoch`, `complete_bound`, `jung_real`, `real_mem_jungCAT0` | A b-regular graph gives a symmetric stochastic matrix; J/N has bound 1 (its energy is the variance; Lemma 4.1's base case); ℝ is in the target class, so `JungC2` is not vacuous |
| Lemma 3.4's contradiction, one space | `CAT0.no_cube_of_jung`, `no_gap_zero` | A CAT(0) space with the 2-dimensional Jung bound has no isometric Q₃, so no f : Sub 8 → X has B₁ = 1 and B₄ = 4. Lemma 3.4 needs this in an ultralimit |
| **(P2), barycentres** | `IsProb`, `Fw`, `CAT0.Fw_stewart`, `CAT0.Fw_mid`, `CAT0.exists_min`, `CAT0.variance`, `CAT0.min_unique`, `CAT0.bary`, `CAT0.p2` | In a complete CAT(0) space, F(z) = Σ wᵢ d(z, yᵢ)² has a unique minimiser b, and F(z) ≥ d(z, b)² + F(b) for every z. (P1) summed with the weights makes F uniformly convex, so a minimising sequence is Cauchy; the variance inequality comes from a small step along [b, z] |
| **Lemma 5.1 (lazy Cesàro)** | `lazy`, `cesaro`, `CAT0.flow`, `CAT0.flow_step`, `CAT0.flow_ineq`, `CAT0.exists_good`, `CAT0.lazy_energy`, `CAT0.lazy_cesaro` | If G is symmetric stochastic with bound γ ≥ 0 on a complete CAT(0) space X, then S = t⁻¹ Σ_{h=1}^{t} ((I + G)/2)ʰ, for t = 2τ, has bound max{12, 48γ/t} on X. The proof follows the note: the barycentric flow, the flow inequality via (P2), the choice of g < τ, laziness (E_G(x^g) ≤ 4E_g), and the two cases γ ≤ t/4 and γ > t/4 |
| **Lemma 4.1 (sparse matrices), from Lemma 3.4's gap** | `SparseStep.lean`: `couple`, `coupling`, `fibre_bound`, `coupleAvg`, `permSym`, `stepM`, `step_symmStoch`, `step_supp`, `step_bound`; `Lemma41.lean`: `GapLaw`, `gam`, `gam_le`, `lemma41`; `VertexLaw.lean`: `Lin`, `bas`, `omega`, `pair_range`, `sum_pair`, `rho_fibre`, `exists_fibration`, `comp_sum`, `adj_sum`, `gapLaw_of_gap`, `lemma41_of_gap` | Suppose B_m(f) ≤ κB₁(f) for all f : 𝒢 → X on the class (Lemma 3.4, as a hypothesis). Then for D = 2^d and every j there is a symmetric stochastic matrix on D^{m^j} points with row support ≤ (3|GL(n, 𝔽₂)|)ʲD and bound gam j ≤ C′αʲ, where α = κ(1+ε) > 1 and C′ = 1 + κ(1+1/ε)/(α−1). The proof follows the note. **Vertex laws:** for linear φ : 𝔽₂ⁿ → E, the image of φ ↦ (ω_U φ, ω_V φ) is {r_U a = r_V b}, by gluing (`LinearPMap.sup`) and extending (`LinearMap.exists_extend`). That map is additive, so its fibres are equal: a class-m pair is uniform on Ω², and a class-1 pair has density [(e a).1 = (e′b).1]/N through fibrations Ω ≃ E^{m−1} × Fin N. **Step:** the triangle inequality through a permutation, the fibres via M's bound (a direct sum of copies of M), then normalisation by c = (1+ε)γ + 1 + 1/ε. **Induction:** γ_{j+1} = κc(γ_j), and the row support grows to |A|(s+2) |
| **Lemma 4.2 (rounding)** | `RowSupp`, `ceilArcs`, `offdiag_le`, `roundGraph`, `energy_round`, `round_bound` | If M is symmetric stochastic with row support ≤ s and h ≥ 2s, h > 0, then ⌈hM_{uv}/2⌉ arcs off the diagonal, padded by loops, form an h-regular graph with bound ≤ 2γ wherever M has bound γ ≥ 0, on any metric space. Before padding a row sums to ≤ h/2 + s ≤ h; off the diagonal the new entries are ≥ M_{uv}/2 and loops cost no energy. The note's h ≤ 4s only controls the degree |
| **Lemma 5.2 (one replacement step)** | `inner`, `permM`, `repl`, `Realises`, `repl_symmStoch`, `exists_port_involution`, `exists_realising`, `CAT0.cloud_le`, `CAT0.repl_bound`, `CAT0.repl_bound_note`; `cesaro_int`, `replArcs`, `replGraph`, `replGraph_M`, `HasBound.reindex`, `lemma52` | Given a 2h-regular Γ on Fin n, an h-regular H on Fin Q, t = 2τ and t(2b)ᵗ ∣ Q (b = 2h), there is **one** b-regular Γ′ on Fin (nQ), chosen before the space, with bound 54β(1 + 48(1 + γ/t)) on every complete CAT(0) space where Γ has bound γ ≥ 0 and H has bound β ≥ 1. The proof follows the note: t(2b)ᵗS is a natural matrix, so the ports carry an involution μ realising S; Γ′ = I ⊗ A_H + hP_μ; the bound (12 + 36κ)β is linear in β, by cloud barycentres (V₀ ≤ βE_in) and three segments, with κ from Lemma 5.1 |
| **Theorem A (assembly), from Lemma 3.4's gap** | `TheoremA.lean`: `RegGraph.mono`, `pointGraph`, `pointGraph_bound`, `B_nonneg`, `exists_class_pairs`, `exists_scale`, `iterGraph`, `iterGraph_bound`, `lemma52_fixed`, `theoremA`, `jungC2_of_gap` | If every space of 𝒳 is complete CAT(0) and B_m(f) ≤ κB₁(f) on 𝒳 for one pair of each class, with 1 < m and κ < m, then `IsExpanderSeq 𝒳`. **Parameters:** κ′ = max κ 1, ε = (m−κ′)/2κ′, so α = (m+κ′)/2 ∈ (1, m); j with 16·5184·C′αʲ ≤ mʲ and 8·5184 ≤ mʲ; β = max(1, 2·gam j); t = 2τ = 2^{⌊log₂ mʲ⌋−2}, so mʲ/8 < t ≤ mʲ/4 and t ≥ 5184β; D = 2^d, h = 2^e large enough that H = round(M_{D,j}) is h-regular and t(4h)ᵗ ∣ Q = D^{mʲ}. **Iteration:** Γ₀ = one vertex with b = 2h loops (bound 0), Γ_{k+1} = Lemma 5.2(Γ_k, H); 5292β is a fixed point of 54β(1+48(1+γ/t)), so every Γ_k has bound 5292β, and \|Γ_k\| = Qᵏ → ∞. `exists_class_pairs` gives coordinate pairs of both classes in 𝔽₂^{m+m}, and `jungC2_of_gap` specialises to `JungC2` |
| Cor. B, Jung | `jung_strict`, `cube_le_jung`, `simplex_centroid`, `simplex_edge`, `cube_centre` | c_n² < c_{n+1}² and 1/4 ≤ c_n² (n ≥ 1); centroid and edge distances of the regular simplex and the cube |

`C2Core/Certificate.lean` and `C2Core/Lemma32.lean` are generated by
`checks/lean_certs.py`; a test in `checks/test_checks.py` fails if they drift from it.

## Definitions to review

Lean proves only what the definitions say. These definitions decide whether the
theorems mean what the note claims; each needs a careful check against the literature
by someone other than its author. Each is also marked **Review:** in its docstring.

| Definition | File | What to check |
| --- | --- | --- |
| `CAT0` | `CAT0.lean` | **Highest priority.** Against [BH, II.1.1]: the side labels `![γ₁, γ₂, γ₃]` against the comparison sides `![seg …]`, including each side's orientation; quantification over all geodesics and all comparison vertices `Z`; degenerate triangles; no completeness (added separately). It has been tested only on `ℝ` (`cat0_real`, no branching). Still missing: a tripod (a branching tree) as a positive example, and a negative example (e.g. a space with non-unique geodesics, or the ℓ∞ plane) shown to fail it |
| `IsGeod` | `CAT0.lean` | Arc length on `[0, d(x, y)]` only; values outside that interval are unconstrained, and no proof may use them |
| `MidpointSpace` | `Quadrilateral.lean` | (P1) is required only at the chosen midpoint; uniqueness makes it every midpoint. Sound as a hypothesis class, but every statement made "for MidpointSpace" should be read with that in mind |
| `ClassR`, `Star` | `Reduction.lean` | Class r means dim U = dim V = m and dim(U + V) = m + r, in ambient dimension `n`; C₂ uses `n = 2m`. Check that (★) matches the note's quadrilaterals of type (r, 1) |
| `cubeMask`, `cubeSub`, `hamming` | `Cube.lean`, `Lemma33.lean` | That `cubeMask` encodes the note's P_σ = ⟨c₁, …, c_{m−ℓ}, e^{σ₁}₁, …, e^{σ_ℓ}_ℓ⟩, with `true` choosing b_i |
| `B` | `Averaging.lean` | The mean over GL, not the class; they agree by `B_class_mean` |
| `varE`, `energy`, `HasBound` | `Statement.lean` | Normalisations: 𝒱 = \|V\|⁻² Σ d², ℰ_M = \|V\|⁻¹ Σ M_ij d², as in the note §1. **Compare with γ(A_G, d_X²) in [MN15] and [Esk22] before citing C₂ as an answer to [Esk22, Q5]**; a factor-of-2 or a 1/b discrepancy would not change C₂ but would change its constants |
| `RegGraph`, `RegGraph.M` | `Statement.lean` | Multigraph conventions: `A i i` counts loops, each loop one arc (the note's convention); `M = A/b`. Check that this is the convention under which expanders are defined in [MN15, Esk22] |
| `IsExpanderSeq` | `Statement.lean` | Fixed degree b > 0, \|Γ_k\| → ∞, one γ for all k and all spaces of the class. No connectedness or simple-graph requirement. Check against [Esk22]'s definition of an expander for a class of spaces |
| `SpaceClass`, `BoundOn` | `Statement.lean` | Classes are of spaces in one universe `u`. C₂ quantifies over all CAT(0) spaces; read `JungC2.{u}` for arbitrary `u` |
| `JungBound` | `Statement.lean` | The finite-set form of rad(B) ≤ c_n·diam(B), with centres in X, via "all squared distances ≤ D" and ε. [CL10, Thm 1.3] is stated for bounded sets; the finite form is equivalent only because its proof produces a *finite* (n + 2 point) violating set when dim > n. **Verify that claim at the source** |
| `lazy`, `cesaro` | `Cesaro.lean` | `lazy G = (I + G)/2` and `cesaro A t = t⁻¹ Σ_{h ∈ [1, t]} Aʰ`, as in Lemma 5.1. Check that Lemma 5.2 and the proof of Theorem A use the same t (even) and the same index range [1, t], not [0, t − 1] |
| `inner`, `permM`, `repl`, `Realises`, `replGraph` | `Replacement.lean`, `Lemma52.lean` | The balanced replacement product of [RVW02, Def. 6.6], as in the note: ½(I ⊗ H) + ½P_μ, with H's normalised matrix A_H/h, and P_μ counted h times so that Γ′ is 2h-regular. Check that `Realises` (m·S_{uv} ports of cloud u matched into cloud v, loops from fixed points when u = v) is the note's port split, and that relabelling by `finProdFinEquiv` is harmless (`HasBound.reindex`) |
| `RowSupp`, `roundGraph` | `Rounding.lean` | Row support counts the nonzero entries of a row, diagonal included. The loops of `roundGraph` are h − Σ_{v≠u}⌈hM_{uv}/2⌉ (natural subtraction, justified by `offdiag_le`), so ⌈hM_{uu}/2⌉ is absorbed into the padding, not added to it. Check this matches the note's "each row padded by loops" |
| `GapLaw`, the gap hypothesis of `lemma41_of_gap` | `Lemma41.lean`, `VertexLaw.lean` | Lemma 3.4 enters as `B f xm ≤ κ * B f x1` for fixed pairs `xm`, `x1` of classes m and 1, with B the GL-average (equal to the class mean by `B_class_mean`). Check: κ = m − η; α = κ(1+ε) > 1 needs ε > 1/(m−η) − 1 (`theoremA` takes ε = (m−κ′)/2κ′ with κ′ = max κ 1). Pairs of both classes exist for n = m + m (`exists_class_pairs`) |
| `theoremA`, `jungC2_of_gap` | `TheoremA.lean` | Takes Lemma 3.4's *conclusion* (the gap, for one fixed pair of each class, with κ < m) rather than the note's hypothesis (U). Check that Lemma 3.4 delivers exactly this: a κ < m uniform over the whole class 𝒳, not one per space. The constants 5184 and 5292 come from `lemma52`'s bound, not from the note. The note's "t = mʲ/4 an even power of two" is replaced by t = 2^{⌊log₂ mʲ⌋−2}: m need not be a power of two |
| `Lin`, `bas`, `omega`, `coupleAvg` | `VertexLaw.lean`, `SparseStep.lean` | φ is uniform over all linear maps 𝔽₂ⁿ → 𝔽₂ᵏ; each m-dimensional U gets one fixed basis (`bas`, chosen through `finBasisOfFinrankEq`), so ω_U is the note's (φu₁, …, φu_m). `coupleAvg` averages the adjacent densities over g ∈ GL, which is the note's "avg over adjacent pairs", weighted as in B₁ |
| `IsProb`, `Fw`, `bary` | `Bary.lean` | Finitely supported probability weights on a `Fintype`; repeated points are allowed, which matches the note's (P2). `bary` is chosen through `Classical.choose` but is unique (`min_unique`) |
| `JungCAT0`, `JungC2` | `Statement.lean` | `JungC2` replaces "CAT(0) of dimension ≤ 2" by the Jung bound. The translation back is [CL10, Thm 1.3] plus Kleiner's dimension [Kle], cited and not formalized. A proof of `JungC2` is a proof of C₂ only modulo that citation |

## What is *not* proved here (hypotheses of the whole argument)

- **Lemma 3.2 for m > 4**: the certificate is only generated for m ≤ 4 (all C₂ needs).
- **Lemma 3.1 beyond type (k, 1)**: only the (k, 1) quadrilaterals of the certificates
  are formalized; they are all Lemma 3.2 needs (B_m ≤ B_{m−1} + B_1 ≤ … replaces
  B_m ≤ B_r + B_{m−r}).
- **More CAT(0) geometry**: R5 §4.4 is now formal in full. (P1′) is proved in the form §4.4 uses (side-to-side distances), not as BH's full
  Flat Triangle Lemma (interior points, isometric convex hull). (`CAT0` is defined here, by comparison triangles, since
  Mathlib has no CAT(0) spaces; `cat0_real` checks it on the line.)
- **The target `JungC2` itself.** It is stated in `Statement.lean` and is not proved. `jungC2_of_gap`
  reduces it to Lemma 3.4's gap on the Jung class, for some m > 1, κ < m.
- **Everything analytic**: Lemma 3.4 (compactness, ultralimits; it enters Lemma 4.1 and `theoremA` as a hypothesis),
  the ultralimit dimension bound and the Jung criterion itself (Caprace–Lytchak:
  dim ≤ n ⇔ rad ≤ c_n·diam). Lean proves the violation (`cube_4_3_jung`); that a
  violation forces dim > 2 is cited.
- **Corollary B for n ≠ 2**: the Jung step is proved only for n = 2, the case C₂ uses
  (there the regular simplex is a vertex tetrahedron of Q₃).
