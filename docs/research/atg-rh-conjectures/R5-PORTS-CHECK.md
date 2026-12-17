# R5 §11.1.2–11.1.3 checked against Mendel–Naor

**Scope.** This check covers the two pages that turn Lemma 11.3 into bounded-degree port
graphs: §11.1.2, "sparse matrices on rapidly growing sets", and §11.1.3, "bounded-degree
amplification". Line references are to the R5 PDF text (`paper.txt`), L2930–3037; see
[R5-PLANAR-AUDIT.md](R5-PLANAR-AUDIT.md) for the sources.

R5 cites three Mendel–Naor papers:
- [20]: *Spectral calculus and Lipschitz extension for barycentric metric spaces*,
  [1301.3963](https://arxiv.org/abs/1301.3963), Cor 1.9;
- [21]: *Nonlinear spectral calculus and super-expanders*,
  [1207.4705](https://arxiv.org/abs/1207.4705), Thm 1.13(V) and §8;
- [22]: *Expanders with respect to Hadamard spaces and random graphs*,
  [1306.5434](https://arxiv.org/abs/1306.5434), Thm 3.4.

Executable checks are in [`checks/r5_ports.py`](checks/r5_ports.py), with seven tests.

## Verdict

**Correct, line by line, given Lemma 11.3.** I re-derived every inequality and every
constant, and found no gap. The two pages do not rely on Mendel–Naor:
- R5 proves its own one-map versions of the cited estimates.
- Mendel–Naor's balanced-replacement bound as published is quadratic in the cloud
  constant, and it would not close R5's iteration.
- R5's linear bound, which rests on CAT(0) barycentres, does close it.

So §11 now hinges on one step only: Lemma 11.3, specifically its connectivity argument at
L2900–2912. If Lemma 11.3 holds, Prop. 11.2 and the corollary C_n of
[CAT0-EXPANDER-TEST.md](CAT0-EXPANDER-TEST.md) follow. C_n says there are universal
expanders for CAT(0) spaces of dimension ≤ n.

## §11.1.2: sparse matrices

| Claim | Check | Status |
| --- | --- | --- |
| Under a uniform linear φ : F₂^{2m} → E, each ω_U = φ(basis of U) is uniform on Ω = E^m | φ is i.i.d. uniform on a basis | ✓ |
| Complementary U, V give independent ω_U, ω_V | U ⊕ V = W | ✓; exact enumeration, m = 2, N ∈ {2, 4} |
| Adjacent U, V are independent given φ\|_{U∩V}, each uniform on a fiber of size N, and the fibers partition Ω | restriction E^m → E^{m−1} is a surjective linear map | ✓; exact enumeration |
| Averaging Lemma 11.3 over φ gives V(x) ≤ (m − η)·avg_{(U,V) adj} 𝔼 d(x_a, x_b)² | 𝔼_φ B_m = V, 𝔼_φ B_1 = the adjacent average | ✓ |
| 𝔼 d(x_a,x_b)² ≤ (1+ε)γ·E_{G_UV} + (1+1/ε)·E_{P_π} | (u+v)² ≤ (1+ε)u² + (1+1/ε)v²; π⁻¹(b) is uniform in a's fiber and independent of a; E_{P_π} = 𝔼 d(x_{π⁻¹b}, x_b)² | ✓ |
| New bound αγ + (m − η)(1 + 1/ε), and γ_j ≤ C′α^j with C′ independent of j, D | normalise M′ = avg[(1+ε)γG + (1+1/ε)P] by its row sum; γ₀ = 1 for the uniform matrix | ✓ |
| Row support ≤ C_j·D | a fixed number of adjacencies, each adding ≤ old support + 2 | ✓ |
| Rounding to h-regular, with 2C_jD ≤ h ≤ 4C_jD, costs ≤ 2 in the bound | ⌈hG/2⌉/h ≥ G/2 off the diagonal; row sum ≤ h/2 + C_jD ≤ h | ✓; tested |

One small point: the mixing weights of the new matrix depend on the current bound γ. That
is harmless, but R5 doesn't say so.

## §11.1.3: amplification

**Lazy Cesàro lemma.** Let A = (I + G)/2 and S = t⁻¹Σ_{h=1}^t A^h. If G has bound γ ≥ 1,
then S has bound ≤ max{12, 48γ/t}. The proof runs in five steps:
- **Barycentric flow.** Let x^{g+1}_i be the barycentre of the x^g_j under row i of A.
- **Backward conditioning.** Run the walk backward, using the CAT(0) variance inequality
  with x⁰_{i₀} as the test point. This gives E_{A^h} ≥ D_h + Σ_{g<h} E_g. ✓
- **Choosing g.** Summing over h gives t·E_S ≥ Σ_{g<t/2}(D_g + (t/2)E_g), so some
  g < t/2 has D_g + (t/2)E_g ≤ 2E_S. ✓
- **Laziness.** Half of each row of A holds still, so E_G(x^g) ≤ 4E_g. ✓
- **Assembly.** V ≤ 3(2D_g + V(x^g)) ≤ 6D_g + 12γE_g. Splitting into the cases γ ≤ t/4
  and γ > t/4 gives the max{12, 48γ/t} bound. ✓ So C₀ = 48.

Tested on trees, a non-Hilbert CAT(0) space:
- The flow inequality is attained with equality: the worst case of (D_h + ΣE_g)/E_{A^h} is 1.0.
- Replacing barycentres by another point breaks it in 72 of 72 runs.

**Product step.**

| Claim | Check | Status |
| --- | --- | --- |
| Q·S is integral when t(2b)^t \| Q | A has entries in (2b)⁻¹ℤ | ✓ |
| t(2b)^t ≤ Q = D^{4t} for large D | everything is a power of two; 2b ≤ 16C_jD; fix j first, then D | ✓ |
| The port involution realises S: pair part (u,v) with part (v,u), fixed points for u = v | S is symmetric | ✓; tested |
| Degree h + h = b | — | ✓ |
| V₀ ≤ β·E_in | the variance about the barycentre is at most the mean over a cloud | ✓; tested |
| E_S(y) ≤ 3(2V₀ + E_match) and V(x) ≤ 3(2V₀ + V(y)) | three-segment inequality; the involution preserves the uniform law | ✓; tested |
| New bound C₁β(1 + C₀(1 + γ/t)) | E_new = (E_in + E_match)/2 and β ≥ 1 | ✓ |
| Iteration converges | C₁C₀β/t = O((α/m)^j) < ½ for large j, with α < m | ✓ |

## Against Mendel–Naor

1. **Cesàro estimate.** [20, Cor 1.9] and [22, Thm 3.4] give γ₊(Cesàro avg) ≲ max{1, γ₊/t}
   for CAT(0) spaces, where γ₊ is the two-map gap. R5 needs the one-map γ of Definition
   11.1 and proves that version directly for lazy walks, with C₀ = 48. Its argument is a
   short barycentric flow. The statements have the same shape. No step depends on the citation.
2. **Product.** R5's graph is the balanced replacement product (RVW [31, Def 6.6]) of the
   Q-regular multigraph of S with H. [21, Thm 1.13(V)] gives
   γ₊(G₁ Ⓑ G₂) ≤ 6·γ₊(G₁)·γ₊(G₂)². Using it would make the iteration coefficient
   ≍ β²/t ≍ (α²/m)^j. That requires α² < m, i.e. (m − η)²(1 + ε)² < m, which fails
   whenever η < m − √m. R5's η comes from compactness and could be tiny. So the published
   bound does not suffice. R5's bound is linear in β, because V₀ ≤ βE_in holds by
   barycentric minimisation, and that bound does suffice. **It's the one CAT(0)-specific
   improvement the construction needs, and it is correct.**
3. **Base graphs.** In Mendel–Naor's zigzag programme the open issue for general Hadamard
   spaces is the base graph; this is Question 5 of the Eskenazis survey. Lemma 11.3 plays
   that role here. It is exactly where cube exclusion enters, and
   [CAT0-EXPANDER-TEST.md](CAT0-EXPANDER-TEST.md) shows that hypothesis is sharp.

## What remains

- **Lemma 11.3**, the strict Grassmannian gap. Its averaging step (B_{r+s} ≤ B_r + B_s) is
  consistent with the exact Hilbert computation. Its equality argument, in particular the
  column-move connectivity at L2900–2912, is the last unverified link in §11. It's
  combinatorial over F₂ and could be checked by machine for m = 4: the vertex count of
  Gr(4, 8) is computed in the audit.
- **The preamble's post-processing** (duplication to powers of two, removing loops) was
  not re-checked here.
