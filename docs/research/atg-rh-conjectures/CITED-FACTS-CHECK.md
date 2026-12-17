# C₂'s two cited facts, checked at source

**Scope.** [C2-NOTE.md](C2-NOTE.md) derived Corollary B (and so C₂) from Theorem A using
two facts it cited but did not check:

1. Ultralimits of rescaled CAT(0) spaces of dimension ≤ n have dimension ≤ n.
2. An isometric Q_ℓ in a CAT(0) space spans an isometric solid cube (R5 §4.4).

Both hold. Fact 1's citation was wrong in the note and is now fixed, and the note now
proves it directly. Code: [`checks/cited_facts.py`](checks/cited_facts.py), with three tests.

## Verdicts

| Fact | Source read | Verdict |
| --- | --- | --- |
| 1. Ultralimit dimension bound | Caprace–Lytchak (CL10) §2.1 and Lemma A.2; Izeki–Karlsson (IK24) Prop. 6; Izeki (Iz23) Prop. 6.10 | ✓ stated for sequences of spaces in CL10 §2.1, with Lytchak's proof sketched in IK24. Direct proof added to the note |
| Citation of fact 1 | CL10 and IK24 reference lists | ✗ in the note, now fixed: Lemma 11.1 is in Lytchak, *Rigidity of spherical buildings and joins*, GAFA 15 (2005), not *Open map theorem* |
| 2. Cube filling, R5 §4.4 | R5 `paper.txt` L1134–1168 | ✓ valid in every CAT(0) space, checked line by line below |
| Kleiner's dimension = sup of topological dimensions of compact subsets | CL10 §1 and §2.1, quoting Kleiner (Math. Z. 1999) | ✓ as recorded there; Kleiner itself not read (paywalled) |

## Fact 1: ultralimits

**What the sources say.**
- CL10 §2.1: "if (X_i, x_i) is a sequence of pointed CAT(κ) spaces of geometric dimension
  ≤ n, then their ultralimit … is a CAT(κ) space of dimension at most n, see [Lyt05b,
  Lemma 11.1]". This covers varying spaces, which (U) needs. Rescaling changes neither
  CAT(0) nor dimension.
- IK24 Prop. 6 reproduces Lytchak's argument with barycentric simplices: a nondegenerate
  simplex in the limit is a limit of simplices in the X_k, and degeneracy passes to limits.
  I checked the one step it leaves implicit, that degeneracy is closed. Barycentres commute
  with ultralimits, by strong convexity of Σα_i d(x_i,·)². They are uniformly continuous
  in the weights on bounded sets, so σ_k(α) = σ_k(β_k) with β_k ∈ ∂Δ gives
  σ(α) = σ(ω-lim β_k) ∈ σ(∂Δ).

**A second, direct proof** (now in the note) uses the Jung criterion, CL10 Thm 1.3: a CAT(0)
space has dim ≤ n iff rad(B) ≤ c_n·diam(B) for all bounded B, where c_n = √(n/2(n+1)). Its
converse half, via Kleiner Thm 7.1, produces a violating set of n + 2 points. The
inequality survives ultralimits on finite sets: diam passes to the limit exactly, and the
limit of the circumcentres witnesses rad ≤ ω-lim rad. This is Iz23's argument for
Prop. 6.10. So a strict violation in the limit is a strict violation in ω-almost every X_k.

## Fact 2: R5 §4.4, line by line

Take corners A, B, C, D with the distances of an a × b rectangle, E_s = [A,B]_s and
F_t = [D,C]_t. Each step uses only CAT(0) tools: convexity of the metric, the CAT(0)
inequality (P1), its equality case (P1′), and Lemma 2.1.

| R5 step | Justification in a general CAT(0) space | Tight in the model? |
| --- | --- | --- |
| (4.5) is an equality; m bisects AC and BD | Lemma 2.1 | ✓ |
| Δ(A,m,B), Δ(m,C,B), etc. are flat ⇒ d(E_s,m), d(F_s,m) take model values | (P1′): sharp (P1) ⇒ angle sum π ⇒ Flat Triangle Lemma (BH II.2.9) | ✓ |
| d(E_s,C)², d(E_s,D)² ≤ model | (P1) general form on AB | ✓ |
| d(E_s,C)², d(E_s,D)² ≥ model | (P1) on AC and on BD with z = E_s | ✓ |
| d(E_s,F_s) ≤ b | convexity of the metric (BH II.2.2) | ✓ |
| d(E_s,F_s) ≥ b | (4.5) on A, E_s, F_s, D, with both diagonals known | ✓ |
| t ↦ d(E_s,F_t)² − a²(t−s)² − b² is convex, vanishes at 0, s, 1, hence ≡ 0 | (P1) general form on DC; a convex function vanishing at 0, s and 1, with 0 < s < 1, vanishes on [0,1] | ✓ |
| Rectangles → cubes | fill one coordinate at a time; at each stage, two parallel segments have a Euclidean rectangle as endpoints, so the rectangle step applies | — |

R5's "Lemma 4.4" is the equality case (P1′). R5 proves it for its spectral spaces by
rescaling; in a CAT(0) space it is the angle argument above. The note now states (P1′)
with its proof.

**Machine check.** `rectangle_slacks(a, b, s, t)` evaluates the slack of every bound above
in the Euclidean rectangle, in exact rationals. All 14 slacks are 0 at 200 random
(a, b, s, t), so each bound is exactly tight and equality propagates as R5 claims. A
control shows the quadrilateral slack is |A − B + C − D|², which is not trivially zero.
A second test explains why the filling is needed. The cube's vertex set has
(rad/diam)² = 1/4 ≤ c_n², so Q_{n+1} alone never violates the n-dimensional Jung bound,
whereas a regular (n+1)-simplex does: c_{n+1}² > c_n². This is checked exactly for n ≤ 7.

## Sources (untrusted copies in the session scratchpad; SHA-256 prefixes)

- CL10: arXiv:0810.2895v2, `766715280ec1667b`
- IK24: arXiv:2404.19273v2, `38ca74a6bcd4b51f`
- Iz23: arXiv:2204.00206v2, `ed25170be050a356`
- R5: `paper.txt`, as in [R5-PLANAR-AUDIT.md](R5-PLANAR-AUDIT.md)

**Not read:** Lytchak 2005 itself (GAFA, not on arXiv) and Kleiner 1999 (Math. Z.). Both
statements are confirmed only as quoted by CL10. The direct proof of fact 1 depends on
CL10 Thm 1.3, and through it on Lang–Schroeder 1997 and Kleiner Thm 7.1.
