---
title: "Universal expanders for CAT(0) spaces of bounded dimension"
subtitle: "An extraction of §11 of an unrefereed preprint, with independent checks"
date: "17 December 2026 (draft)"
---

> **Status.** The argument below is not ours. It is the construction of "port graphs" in
> §11.1 of *Euclidean geometry in the asymptotic spectrum of tensors* (OpenAI preprint,
> 24 November 2026, unrefereed; cited as [R5]). There it serves as a lemma about
> "spectral spaces". This note isolates it, states it for arbitrary classes of CAT(0)
> spaces, and records which steps we checked and how (§7). If it is correct, it gives a
> positive answer, in every finite dimension, to the strong form of Question 5 in
> [Esk22]. We would be grateful for expert scrutiny, especially of Lemma 3.4 and
> Lemma 5.2.
>
> To typeset: `pandoc -s C2-NOTE.md -o C2-NOTE.tex`.

## 1. Statement

Graphs are finite regular multigraphs, with loops allowed. A loop counts as one arc. For
a symmetric stochastic matrix $M$ on a finite set $V$, and a map $x\colon V\to X$ into a
metric space, set

$$
\mathcal V(x)=\frac{1}{|V|^2}\sum_{i,j\in V}d(x_i,x_j)^2,\qquad
\mathcal E_M(x)=\frac{1}{|V|}\sum_{i,j\in V}M_{ij}\,d(x_i,x_j)^2 .
$$

$M$ has **bound** $\gamma$ on a class $\mathcal X$ if $\mathcal V(x)\le\gamma\,\mathcal E_M(x)$
for all $x$ into all $X\in\mathcal X$. Write $\gamma(M,\mathcal X)$ for the least such
$\gamma$. For a graph, $M$ is its normalised adjacency matrix. In the notation of
[MN15, Esk22] this is $\gamma(A_G,d_X^2)$. Let $Q_\ell=\{0,1\}^\ell\subset\mathbb R^\ell$
carry the Euclidean metric.

**Theorem A.** Let $\ell\ge2$, and let $\mathcal X$ be a class of complete CAT(0) spaces
satisfying

> **(U)** for all $X_k\in\mathcal X$, $\lambda_k>0$, $p_k\in X_k$ and every non-principal
> ultrafilter, the ultralimit of $(\lambda_kX_k,p_k)$ contains no isometric copy of $Q_\ell$.

Then there are $b\in\mathbb N$ and $b$-regular graphs $\Gamma_k$ with $|\Gamma_k|\to\infty$ and
$\sup_k\gamma(\Gamma_k,\mathcal X)<\infty$.

**Corollary B.** For every $n\ge1$ there are $b$-regular graphs $\Gamma_k$ with $|\Gamma_k|\to\infty$
and
$$\sup_k\ \sup\{\gamma(\Gamma_k,X): X \text{ complete CAT(0)},\ \dim X\le n\}<\infty,$$
where $\dim$ is Kleiner's geometric dimension. For CAT(0) spaces, $\dim X\le n$ iff every
compact subset of $X$ has topological dimension $\le n$ [Kle; CL10, §2.1].

*Proof of B from A, with $\ell=n+1$.* Let $X_k$ be complete CAT(0) with $\dim X_k\le n$,
and let $Y$ be an ultralimit of $(\lambda_kX_k,p_k)$. Rescaling preserves both CAT(0) and
$\dim$, and $Y$ is complete CAT(0) [BH, II.3.10]. Let $c_n=\sqrt{n/2(n+1)}$.

- **$\dim Y\le n$.** This is [Lyt05, Lemma 11.1], restated in [CL10, §2.1]. Here is a
  direct proof from the Jung criterion [CL10, Thm 1.3]: a CAT(0) space has
  $\dim\le n$ iff $\mathrm{rad}(B)\le c_n\,\mathrm{diam}(B)$ for every bounded $B$; and when
  $\dim>n$, its proof exhibits a *finite* $B$ (of $n+2$ points) with strict inequality.
  Suppose $\dim Y>n$ and take such a $B=\{\omega\text{-}\lim b^i_k\}$. With
  $B_k=\{b^i_k\}$ we have $\mathrm{diam}\,B=\omega\text{-}\lim\mathrm{diam}\,B_k$, and the
  circumcentres of the $B_k$ have an ultralimit within $\omega\text{-}\lim\mathrm{rad}\,B_k$
  of every point of $B$, so $\mathrm{rad}\,B\le\omega\text{-}\lim\mathrm{rad}\,B_k$ (the
  argument of [Iz23, Prop. 6.10]). Hence $\mathrm{rad}\,B_k>c_n\mathrm{diam}\,B_k$ for
  $\omega$-almost every $k$, contradicting $\dim X_k\le n$.
- **Cube filling.** An isometric $Q_{n+1}$ in a CAT(0) space spans an isometric solid
  cube $[0,1]^{n+1}$, which is compact and convex [R5, §4.4]. The argument uses only
  convexity of the metric [BH, II.2.2], (P1) in its general form, (P1′), and Lemma 2.1,
  so it holds in every CAT(0) space; we rechecked it line by line
  (`CITED-FACTS-CHECK.md`).
- **Conclusion.** The cube is a compact set of topological dimension $n+1$, so
  $\dim Y\ge n+1$, a contradiction. (Alternatively: a small regular $(n+1)$-simplex in the
  convex flat cube has circumradius $c_{n+1}\mathrm{diam}>c_n\mathrm{diam}$, violating
  the Jung criterion. The cube's vertex set alone does not: its ratio is
  $\tfrac12\le c_n$.) Hence (U) holds. $\square$

**Corollary C₂.** One sequence of bounded-degree graphs is an expander sequence, with a
uniform constant, for every CAT(0) space of dimension $\le2$.

**Context.**
- **The δ method.** Every classical expander is uniform over any family with
  Izeki–Nayatani invariant $\sup\delta<1$ [IN05, Toy10, Toy11]. This covers smooth
  Hadamard manifolds, cocompact spaces and spaces with "bounded singularities".
- **Dimension 2 is beyond it.** Kondo's space [Kon12] is a Euclidean cone over expanders
  and has $\delta=1$. Mendel–Naor [MN15] show that random regular graphs are *not*
  expanders for Euclidean cones over random graphs, with $\gamma\gtrsim(\log n)^2$. Both
  spaces are 2-dimensional. So the graphs in C₂ must be special: they cannot be random,
  and by Proposition 6.1 they must have bounded girth.
- **In dimension 1** there is nothing to prove: R-trees have $\delta=0$, so every graph
  satisfies $\gamma\le2/\lambda_1$ (§6).

## 2. CAT(0) preliminaries

**(P1) Midpoint inequality.** If $m$ is the midpoint of $[x,y]$, then
$d(z,m)^2\le\tfrac12d(z,x)^2+\tfrac12d(z,y)^2-\tfrac14d(x,y)^2$. More generally, for
$p=[x,y]_s$: $d(z,p)^2\le(1-s)d(z,x)^2+s\,d(z,y)^2-s(1-s)d(x,y)^2$ [BH, II.1].

**(P1′) Equality case.** If (P1) is an equality, the triangles $\Delta(x,m,z)$ and
$\Delta(m,y,z)$ are flat. Indeed, by the law of cosines (P1) is an equality iff the
comparison angles of the two triangles at $m$ sum to $\pi$. The Alexandrov angles at $m$
sum to at least $\angle_m(x,y)=\pi$ and are bounded by the comparison angles
[BH, II.1.7(4)], so each equals its comparison angle, and the Flat Triangle Lemma
[BH, II.2.9] applies. (An angle-free proof of the part used below, that every point of
$[x,y]$ is at its comparison distance from every point of $[x,z]$ and of $[y,z]$, is
formalized in `lean/` as `CAT0.p1_eq`: along a geodesic $d(q,\beta_s)^2-s^2$ is convex,
so $d^2$ minus its comparison value is convex and $\le0$, and one interior zero makes it
vanish.)

**(P2) Barycentres** [Stu03]. A finitely supported probability measure $\mu$ on a complete
CAT(0) space has a unique minimiser $b$ of $z\mapsto\int d(z,y)^2\,d\mu(y)$. For all $z$,
$$\int d(z,y)^2\,d\mu\ \ge\ d(z,b)^2+\int d(b,y)^2\,d\mu .$$

**Lemma 2.1 (quadrilateral inequality and its equality case).** For points $A,B,C,D$,
$$d(A,C)^2+d(B,D)^2\le d(A,B)^2+d(B,C)^2+d(C,D)^2+d(D,A)^2 .$$
At equality, $d(A,B)=d(C,D)$ and $d(B,C)=d(D,A)$.

*Proof.* Let $M$ be the midpoint of $[A,C]$, and write $XY$ for $d(X,Y)$.
- **The inequality.** Apply (P1) with $z=B$ and with $z=D$, and use
  $BD^2\le(BM+MD)^2\le2BM^2+2MD^2$. Adding gives the inequality.
- **$M$ bisects $BD$.** At equality all three steps are sharp, so $BM=MD=BD/2$ and $M$ is
  the midpoint of $[B,D]$.
- **The other diagonal.** Apply (P1) on $[B,D]$ with $z=A$ and $z=C$, where
  $AM=CM=AC/2$. The sum is the inequality again, which is an equality, so both
  applications are sharp.
- **Conclusion.** The four sharp instances say that the two squared sides at each vertex
  sum to $\tfrac12(AC^2+BD^2)$. Comparing vertices gives $AB=CD$ and $BC=DA$. $\square$

## 3. The Grassmannian gap ([R5, Lemma 11.3])

**Setting.**
- Fix $m>\ell$. Let $W=\mathbb F_2^{2m}$ and $\mathcal G=\mathrm{Gr}(m,W)$.
- An ordered pair $(U,V)$ in $\mathcal G$ has **class** $r$ if $\dim(U+V)=m+r$, for
  $0\le r\le m$.
- For $f\colon\mathcal G\to X$, $B_r(f)$ is the mean of $d(f(U),f(V))^2$ over class-$r$
  pairs.
- $\mathrm{GL}(W)$ is transitive on each class.

**Lemma 3.1.** $B_{r+s}\le B_r+B_s$ for $r,s\ge1$ with $r+s\le m$. Hence $B_r\le rB_1$.

*Proof.* Take $K,R_0,R_1,S_0,S_1$ in direct sum, of dimensions $m-r-s,r,r,s,s$. The four
spaces $K+R_i+S_j$ form a quadrilateral whose diagonals have class $r+s$ and whose sides
have classes $r,s,r,s$. Apply Lemma 2.1 to $f\circ g$ and average over
$g\in\mathrm{GL}(W)$. Each pair is then uniform on its class. $\square$

**Lemma 3.2 (equality).** Suppose $B_1(f)=1$ and $B_m(f)=m$. Then for every $0<r<m$, every
class-$r$ pair satisfies $d(f(U),f(V))^2=r$.

*Proof.* **Every quadrilateral is flat.** For $0<r<m$,
$m=B_m\le B_r+B_{m-r}\le r+(m-r)$, so $B_r=r$ for all $r$. Each averaged inequality of
Lemma 3.1 is then an equality, and its deficits are nonnegative, so every single
quadrilateral is an equality configuration. Lemma 2.1 applied to type $(r,1)$ gives

$$
d\big(f(K{+}R_0{+}S_0),f(K{+}R_1{+}S_0)\big)=d\big(f(K{+}R_0{+}S_1),f(K{+}R_1{+}S_1)\big).\tag{$\star$}
$$

It remains to show that the identities $(\star)$ connect all class-$r$ pairs.

**Presentations.** A *presentation* of a class-$r$ pair is an independent tuple
$(u_1,\dots,u_r,w_1,\dots,w_r,s_1,\dots,s_{m-r})$ with the pair equal to
$(S+U,\,S+U')$, where $U=\langle u\rangle$, $U'=\langle w\rangle$ and $S=\langle s\rangle$.
Every class-$r$ pair has one.

*Claim T.* Let $\tau$ be an independent tuple of length $<2m$ with a prescribed subtuple
$F$. The moves "replace one non-prescribed column by a vector outside $\langle\tau\rangle$"
connect all independent tuples of that length that contain $F$ in the same positions.

*Proof of T.* **Single-column changes reduce to moves.** Take any change $c\mapsto v$ of
one free column that keeps the tuple independent.
- If $v\notin\langle\tau\rangle$, it is a move.
- Otherwise pick $y\notin\langle\tau\rangle$; one exists because the length is $<2m$.
  Replace $c$ by $y$; then $v\notin\langle\tau-c+y\rangle$. Indeed, $v=o+\epsilon y$
  with $o\in\langle\tau-c\rangle$ forces either $y\in\langle\tau\rangle$ or
  $v\in\langle\tau-c\rangle$, and both are excluded. Now replace $y$ by $v$.

**Such changes connect all tuples.** Extend two tuples to bases $\beta,\beta'$ of $W$. Then
$\beta'=\beta X$, where $X$ is the identity on the coordinates of $F$. Such $X$ are
generated by elementary column operations "add column $j$ to column $i$" with
$i\notin F$, since over $\mathbb F_2$ the group is generated by transvections. Each
operation either changes one column of the tuple, keeping it independent, or changes a
column outside it. $\square$

**Constancy in the completion.**
- Fix $(u,w)$. Replacing a completion column $s_k$ by $s'\notin\langle u,w,s\rangle$ is an
  instance of $(\star)$, with $K=\langle s_{\neq k}\rangle$, $R_0=U$, $R_1=U'$,
  $S_0=\langle s_k\rangle$ and $S_1=\langle s'\rangle$. The direct sum has dimension
  $m+r+1\le2m$.
- By T, with $F=(u,w)$ and length $m+r<2m$, the distance is a function $\varphi(u,w)$ of
  $(u,w)$ alone.

**Constancy in $(u,w)$.**
- Replace one column $z$ of $(u,w)$ by $z'\notin\langle u,w\rangle$. Choose a completion
  containing $z+z'$; this is possible because $m-r\ge1$. Then $S+U$ and $S+U'$ do not
  change, so $\varphi$ is invariant.
- By T, with $F=\varnothing$ and length $2r<2m$, $\varphi$ is constant. It therefore
  equals $B_r=r$. $\square$

*Formal status.* Lean proves Lemma 3.2 for every $m$ by a different connectivity argument,
so Claim T is not needed: the stabiliser of the base pair and one $(\star)$-move generate
$\mathrm{GL}(2m,\mathbb F_2)$ by Steinberg commutators (`generate`, `lemma32_gen`), and the
averaging step finishes as above (`lemma32_full_gen`). Lemma 3.1 is proved for every type
$(r,s)$ (`lemma31`, `lemma31_linear`).

**Lemma 3.3 (cube).** Under the conclusion of Lemma 3.2, $f$ contains an isometric $Q_\ell$.

*Proof.* Take independent columns $a_1,b_1,\dots,a_\ell,b_\ell,c_1,\dots,c_{m-\ell}$; their
number $m+\ell$ is at most $2m$. Put $e^0_i=a_i$ and $e^1_i=b_i$, and for
$\sigma\in\{0,1\}^\ell$ let $P_\sigma=\langle c_1,\dots,c_{m-\ell},e^{\sigma_1}_1,\dots,e^{\sigma_\ell}_\ell\rangle$. The pair $(P_\sigma,P_\tau)$ has class
equal to the Hamming distance $|\sigma-\tau|$, which is $<m$. Hence
$d(f(P_\sigma),f(P_\tau))^2=|\sigma-\tau|$. $\square$

**Lemma 3.4 (gap).** Assume (U). There is an $\eta>0$, depending on $\mathcal X$ and $m$, with
$B_m(f)\le(m-\eta)B_1(f)$ for all $X\in\mathcal X$ and all $f\colon\mathcal G\to X$.

*Proof.*
- **Normalise.** If $B_1=0$ then $B_m=0$. Otherwise suppose the lemma fails. Then there
  are $f_k\colon\mathcal G\to X_k$, rescaled so that $B_1=1$, with $B_m\to m$.
- **Bounded data.** Every squared distance in class $r$ is at most $N_r\cdot r$, where
  $N_r$ is the number of class-$r$ pairs. So the finitely many distances are bounded.
- **Pass to the limit.** In the ultralimit of $(X_k,f_k(U_0))$ the maps converge to an
  $f$ with $B_1=1$ and $B_m=m$.
- **Contradiction.** Lemmas 3.2 and 3.3 then give an isometric $Q_\ell$ in the
  ultralimit, which (U) forbids. $\square$

*Sharpness.* Without (U), $\eta$ can be $0$.
- **The example.** Let $K=\mathbb F_2((t))$, $O=\mathbb F_2[[t]]$ and $L_0=O^{2m}$. The
  map $U\mapsto tL_0+\tilde UO$ embeds $(\mathcal G,\sqrt{2r})$ isometrically into the
  Bruhat–Tits building of $\mathrm{PGL}_{2m}(K)$. The reason: an $\mathbb F_2$-basis
  adapted to $U$ and $U'$ lifts to an apartment that contains both lattices, at the
  vertices $1-1_I$ and $1-1_J$.
- **Hilbert space.** In contrast, $\sup B_m/B_1=2-2^{1-m}$, computed exactly for
  $m\le6$. So Hilbert space has a large gap even though it contains every cube.

## 4. Sparse matrices with slowly growing bound ([R5, §11.1.2])

Fix $m$ a power of two with $m>\ell$. Shrink $\eta$ so that $m-\eta>1$, and pick $\varepsilon>0$
with $1<\alpha:=(m-\eta)(1+\varepsilon)<m$. Bounds are taken on $\mathcal X$.

**Lemma 4.1.** For every power of two $D\ge2$ and every $j\ge0$, there is a symmetric
stochastic matrix $M_{D,j}$ on $D^{m^j}$ points with row support $\le C_jD$ and bound
$\le C'\alpha^j$. Here $C'$ is independent of $D$ and $j$.

*Proof.* Induct on $j$. Take $M_{D,0}=J/D$, which has bound $1$. Given $M=M_{D,j}$ on $N$
points with bound $\gamma$, let $E=\mathbb F_2^{\log_2N}$ and $\Omega=E^m$.

**Vertex laws.** Fix an ordered basis of each $U\in\mathcal G$. A uniform linear
$\phi\colon W\to E$ defines $\omega_U(\phi)=(\phi u_1,\dots,\phi u_m)\in\Omega$.
- $\omega_U$ is uniform.
- For complementary $U,V$, the variables $\omega_U,\omega_V$ are independent.
- For an adjacent pair, with $I=U\cap V$ of dimension $m-1$, they are independent given
  $\rho=\phi|_I$. Each is uniform on a fiber $F_U(\rho)$, respectively $F_V(\rho)$, of
  size $N$. For each endpoint these fibers partition $\Omega$; they are the fibers of a
  surjective linear map $\Omega\to\mathrm{Hom}(I,E)$.

**Apply the gap.** Given $x\colon\Omega\to X$, Lemma 3.4 applied to $U\mapsto x(\omega_U)$ and
averaged over $\phi$ gives
$$\mathcal V(x)\le(m-\eta)\cdot\mathrm{avg}_{(U,V)\ \mathrm{adj}}\ \mathbb E\,d(x_{\omega_U},x_{\omega_V})^2 .$$

**Compare through a permutation.** Fix an adjacent pair $(U,V)$.
- Choose bijections $F_U(\rho)\to F_V(\rho)$. Together they form a permutation $\pi$ of
  $\Omega$. Let $P=(\Pi+\Pi^{\top})/2$, where $\Pi$ is its permutation matrix.
- Let $G_{UV}$ be the direct sum of copies of $M$ on the fibers $F_U(\rho)$.
- Write $a=\omega_U$ and $b=\omega_V$. Then $\pi^{-1}b$ and $a$ are independent and uniform
  on $F_U(\rho)$, and $b$ is uniform on $\Omega$. Hence
$$\mathbb E\,d(x_a,x_b)^2\le(1+\varepsilon)\gamma\,\mathcal E_{G_{UV}}(x)+(1+\tfrac1\varepsilon)\,\mathcal E_{P}(x).$$

**Normalise.** Average over adjacent pairs and normalise by
$c=(1+\varepsilon)\gamma+1+1/\varepsilon$. The resulting symmetric stochastic matrix has bound
$\alpha\gamma+(m-\eta)(1+1/\varepsilon)$, size $N^m$, and row support at most a fixed multiple
of the old support plus a constant. Iterating gives $\gamma_j\le C'\alpha^j$. $\square$

**Lemma 4.2 (rounding).** Let $M$ have row support $\le s$ and bound $\gamma$, and let $h$
be a power of two with $2s\le h\le4s$. The arc counts $\lceil hM_{uv}/2\rceil$, with each
row padded by loops to total $h$, form an $h$-regular multigraph with bound $\le2\gamma$.

*Proof.* Before padding, each row sum is $\le h/2+s\le h$. Off the diagonal the new
normalised entries are $\ge M_{uv}/2$. $\square$

## 5. Amplification ([R5, §11.1.3])

**Lemma 5.1 (lazy Cesàro).** Let $G$ have bound $\gamma\ge1$, put $A=(I+G)/2$, let $t$ be
even, and let $S=t^{-1}\sum_{h=1}^tA^h$. Then $S$ has bound $\le\max\{12,48\gamma/t\}$.

*Proof.*
- **Barycentric flow.** Set $x^0=x$, and let $x^{g+1}_i$ be the barycentre of
  $(x^g_j)_j$ with weights $A_{ij}$. Put
  $E_g=|V|^{-1}\sum A_{ij}d(x^{g+1}_i,x^g_j)^2$ and
  $D_g=|V|^{-1}\sum_i d(x^g_i,x_i)^2$.
- **The flow inequality.** Run a stationary walk $i_0,\dots,i_h$. Apply (P2) at each step
  backwards from $i_h$, with test point $x_{i_0}$. This gives
  $\mathcal E_{A^h}(x)\ge D_h+\sum_{g<h}E_g$.
- **Choose $g$.** Summing over $h\le t$, and using $D_0=0$, gives some $g<t/2$ with
  $D_g+\tfrac t2E_g\le2\mathcal E_S(x)$.
- **Laziness.** Comparing through $x^{g+1}_i$ gives $\mathcal E_G(x^g)\le4E_g$, because
  half of each row of $A$ stays put.
- **Assemble.** $\mathcal V(x)\le3(2D_g+\mathcal V(x^g))\le6D_g+12\gamma E_g$. Considering
  the cases $\gamma\le t/4$ and $\gamma>t/4$ gives the bound. $\square$

**Lemma 5.2 (one replacement step).** Suppose:
- $\Gamma$ is $b$-regular on $V$ with bound $\gamma\ge1$;
- $t$ is even and $t(2b)^t$ divides $Q$;
- $H$ is $(b/2)$-regular on $[Q]$ with bound $\beta\ge1$.

Then there is a $b$-regular graph $\Gamma'$ on $V\times[Q]$ with bound
$\le C_1\beta\,(1+C_0(1+\gamma/t))$, where $C_0=48$ and $C_1=54$.

*Proof.*

**Construction.** This is the balanced replacement product [RVW02, Def. 6.6] of the
$Q$-regular multigraph of $S$ with $H$. The entries of $S$ lie in $(t(2b)^t)^{-1}\mathbb Z$,
so $QS$ is integral.
- Split cloud $u$ into parts of sizes $QS_{uv}$.
- Match part $(u,v)$ with part $(v,u)$; for $u=v$ use fixed points. This is an involution
  $\mu$ of the ports.
- $\Gamma'$ uses $H$ inside each cloud and $\mu$ between clouds, with $b/2$ arcs each. Its
  matrix is $\tfrac12(I\otimes H)+\tfrac12\mu$.

**Energy terms.** Let $y_u$ be the barycentre of cloud $u$, and let $V_0$ be the mean
squared distance from a port to its own barycentre. Then:
- $V_0\le\beta\,\mathcal E_{\rm in}$, by minimisation;
- $\mathcal E_S(y)\le3(2V_0+\mathcal E_{\rm match})$, by three segments, since $\mu$ preserves
  the uniform law;
- $\mathcal V(x)\le3(2V_0+\mathcal V(y))$.

With $\mathcal V(y)\le C_0(1+\gamma/t)\,\mathcal E_S(y)$ and
$\mathcal E_{\Gamma'}=\tfrac12(\mathcal E_{\rm in}+\mathcal E_{\rm match})$, these combine
to the stated bound. $\square$

*Remark.* [MN14, Thm 1.13(V)] bounds the balanced replacement product by
$6\gamma_+(G_1)\gamma_+(G_2)^2$. That is quadratic in $\beta$, and below it would require
$\alpha^2<m$. Lemma 5.2 needs, and proves, a bound linear in $\beta$; the linearity comes
from CAT(0) barycentres.

*Proof of Theorem A.*
- **Fix $j$.** Let $\beta=\max\{1,2C'\alpha^j\}$ and let $t$ be the largest power of two
  $\le m^j/4$, so $m^j/8<t\le m^j/4$. (Not $t=m^j/4$: that is a power of two only when $m$
  is.) Choose $j$ so large that $t\ge2$ and $C_1C_0\beta/t\le\tfrac12$. This is possible because
  $\beta/t=O((\alpha/m)^j)$.
- **Fix $D$, then the cloud graph.** Choose a power of two $D$ so large that
  $t(16C_jD)^t\le D^{4t}=:Q$. Let $H$ be the rounding (Lemma 4.2) of $M_{D,j}$. It is
  $h$-regular, with $h\le4C_jD$ a power of two. Put $b=2h$. Everything is a power of two,
  so $t(2b)^t$ divides $Q$.
- **Iterate.** Start from one vertex with $b$ loops, and apply Lemma 5.2 repeatedly. Then
  $\gamma_{k+1}\le C_1\beta(1+C_0)+\gamma_k/2$, so every $\gamma_k$ is bounded and
  $|\Gamma_k|=Q^k$. $\square$

## 6. Remarks

**Proposition 6.1 (necessary bounded girth).** Let $G$ be $d$-regular with girth $g$.
Then $\mathrm{Cone}(G)$, with edge angle $2\pi/g$, is a 2-dimensional CAT(0) space. Send
the vertices to radius $1$. This gives
$$\gamma\ \ge\ (1-\beta_g)\,\frac{g^2}{2\pi^2},$$
where $\beta_g$ is the fraction of pairs at distance $<g/4$. By the Moore bound, $\beta_g\to0$
as $g\to\infty$. So every family witnessing C₂ has bounded girth.

**Further remarks.**
- **Effectivity.** $\eta$ comes from compactness, so neither $b$ nor the constant is
  explicit. Explicit bounds would need an effective form of Lemma 3.4 on the class.
- **Dimension 1.** An R-tree has $\delta=0$: the map
  $\varphi(x)=d(x,b)\,u_{\mathrm{branch}(x)}$ into $\mathbb R^2$, with polygon-closing
  unit vectors, works. Hence $\gamma(G,\text{trees})\le2/\lambda_1(G)$ for *every* graph.
- **Questions.**
  - Can (U) be weakened to a quantitative local condition?
  - Is the dependence on $n$ necessary?
  - Do the $\Gamma_k$ of C₂ also work for some CAT(0) spaces of infinite dimension?

## 7. What was checked

Code and tests are in `checks/` of this directory; 87 tests pass. Rows marked **Lean** are
also proved in `lean/` (Lean 4 + Mathlib, kernel-checked, standard axioms only; see
`lean/README.md` for exactly what is and is not formalized).

| Step | How | Where |
| --- | --- | --- |
| Lemma 2.1 | by hand; **Lean** (`quad_ineq`, `quad_eq`, from (P1) and unique midpoints; CAT(0) spaces have both, `CAT0.midpointSpace`) | §2, `lean/` |
| Lemma 3.1, its Hilbert value and building sharpness | exact rational computation, $m\le6$; proof; **Lean** for type $(k,1)$ (`CoordCert.step_le`) and for every type $(r,s)$ on $\mathrm{Gr}(m,\mathbb F_2^{2m})$, with $B_r\le rB_1$ (`lemma31`, `lemma31_linear`) | `CAT0-EXPANDER-TEST.md` |
| Lemma 3.2, connectivity | exhaustive tuple-move BFS ($n=4,6$), union-find ($m=2$), $\mathrm{GL}(2m,2)$ transvection certificate ($m\le4$), with controls; **Lean**: for $m\le4$ and every class, the certificate ⟨Stab gens, g⟩ = GL(2m, 2) and the whole reduction (transitivity, invariance, orbit argument), so δ is constant on class r (`lemma32_m_r`); and the averaging step, so B₁ = 1, B_m = m give d² = r on class r for maps into any `MidpointSpace` (`lemma32_full_m`); **Lean, every $m$**: generation by Steinberg commutators instead of a certificate (`lemma32_full_gen`) | `LEMMA113-CHECK.md`, `lemma113.py`, `lean/` |
| Lemma 3.3 | exhaustive, $m\le4$; **Lean**: the classes (`cube_classes`) and the isometric cube from Lemma 3.2's conclusion (`lemma33`; `cube_4_3` for C₂); **Lean, every $\ell<m$**: the counts in $\mathbb F_2^{m+m}$ and the isometric cube (`lemma33_gen`, `cube_of_gap_zero`) | `lemma113.py`, `lean/` |
| Lemma 3.4 | **Lean**: for $m=4$ on CAT(0) spaces with the 2-dimensional Jung bound (`lemma34`), by the compactness argument above, with ultralimits built in `Ultra.lean`, shown CAT(0) (`UData.cat0`) and Jung (`UData.jung`); with Theorem A this gives C₂ in Jung form (`jungC2`); **Lean, every $m$, $n$**: from the cube obstruction `NoCube n ℓ` with $\ell<m$ (`lemma34_gen`), so Corollary B in Jung form reduces to `NoCube n ℓ` for one $\ell$ (`jungCn_of_noCube`; `jungC2'` rederives C₂) | `lean/` |
| Lemma 4.1, vertex laws | exact enumeration, $m=2$, $N\in\{2,4\}$; **Lean**: in full for every $m$, $k$, from Lemma 3.4's gap as a hypothesis (`lemma41_of_gap`) | `r5_ports.py`, `lean/` |
| Lemma 4.2 | randomised property test; **Lean**: in full, on any metric space, for h ≥ 2s (`round_bound`) | `r5_ports.py`, `lean/` |
| (P2) | **Lean**: existence, uniqueness and the variance inequality in complete CAT(0) spaces (`CAT0.p2`) | `lean/` |
| Lemma 5.1 | by hand; each inequality evaluated on trees with exact barycentres (tight; a mutation check fails 72/72); **Lean**: in full, for any γ ≥ 0 (`CAT0.lazy_cesaro`) | `R5-PORTS-CHECK.md`, `lean/` |
| Theorem A | **Lean, in full under (U)** (`theoremA_U`, with (U) as `UCond`: free ultrafilters, any scales and base points); the assembly from Lemma 3.4's gap (`theoremA`; bound 5292β for every Γ_k); `jungC2_of_gap` reduces C₂ (Jung form) to that gap. The proof's choice of t is corrected above | `lean/` |
| Lemma 5.2 | by hand; the involution and the three estimates evaluated on trees; **Lean**: in full, as a graph statement with Γ′ chosen before the space (`lemma52`), bound 54β(1 + 48(1 + γ/t)) | `r5_ports.py`, `lean/` |
| Prop. 6.1 and the tree bound | proofs; cages up to the Tutte 12-cage; 60 random trees | `cat0_expanders.py` |
| Corollary B: ultralimit dimension | statement checked at source [Lyt05 via CL10 §2.1, IK24 Prop. 6]; direct proof from [CL10, Thm 1.3] given above | `CITED-FACTS-CHECK.md` |
| Corollary B: cube filling | R5 §4.4 checked line by line for general CAT(0); every bound exactly tight in the model; **Lean**: tightness for all real $a,b,s,t$, the convexity step, (P1′) (`CAT0.p1_eq`), the rectangle step (`CAT0.rectangle`) and the full filling (`CAT0.cube_fill`, `cube_4_3_fill`) | `CITED-FACTS-CHECK.md`, `cited_facts.py`, `lean/` |
| Corollary B: Jung constants, simplex vs cube | exact, $n\le7$; **Lean**, all $n$ | `cited_facts.py`, `lean/` |
| Corollary B: Jung violation, $n=2$ | **Lean**: in any CAT(0) space the vertex tetrahedron of the isometric $Q_3$ has $\mathrm{rad}^2\ge\tfrac34>c_2^2\,\mathrm{diam}^2$ (`cube_4_3_jung`) | `lean/` |
| Corollary B: Jung violation, every $n$, and Corollary B (Jung form) | **Lean**: for $\ell=2^k\ge n+2$, the $\ell$ weight-one vertices of an isometric $Q_\ell$ (a regular simplex, $\mathrm{diam}^2=2$) have, for every $y$, some squared distance $\ge(\ell-1)/\ell>c_n^2\cdot2$: (P1) applied $k$ times in the filled cube bounds the mean of $d(y,\cdot)^2$ below by the Euclidean variance (`dyadic_var`, `noCube_pow`). With Lemmas 3.2–3.4 for every $m$ this gives Corollary B in Jung form for every $n$ (`jungCn`; `jungCn_esk` in [Esk22]'s terms). The test set is cube vertices only; the filled cube supplies the midpoints |
| §3: $B_r$ as a class mean | **Lean**: GL-mean = class mean, by orbit–stabilizer (`B_class_mean`) | `lean/` |

Applying Corollary B with $n=2$ (so $\ell=3$) needs only $m=4$, which is exactly the case
the certificate covers.

**Definitions.** C₂ is stated in Lean as `JungC2`, with "dimension $\le2$" replaced by the
Jung bound (the two agree by [CL10, Thm 1.3], cited). A Lean proof means C₂ only if the
definitions match this note and the literature. The three main ones are now settled
against the sources: `CAT0` with completeness is proved equivalent to [Esk22, §5.3]'s CN
definition (`eskCAT0_iff`, via Bruhat–Tits); $\gamma$ is proved equal to [Esk22]'s and
within a factor in $[1,2]$ of [MN15]'s (`hasBound_iff_esk`, `hasBound_iff_mn`); and the
finite form of the Jung criterion is checked in [CL10]'s proof of Thm 1.3. `jungC2_esk`
states C₂ (Jung form) in [Esk22]'s own definitions, as an answer to [Esk22, Q5] on the Jung
class; `jungCn_esk` does the same on the $n$-dimensional Jung class for every $n$
(Corollary B, Jung form). What is left to review (short transcriptions of the sources' definitions) is listed
in `lean/README.md`, "Definitions to review", and marked **Review:** in the Lean sources.

## References

- [BH] M. Bridson, A. Haefliger, *Metric spaces of non-positive curvature*, Springer 1999.
- [Esk22] A. Eskenazis, *Average distortion embeddings, nonlinear spectral gaps, and a metric
  John theorem (after Assaf Naor)*, Sém. Bourbaki 1188, arXiv:2201.12620.
- [IN05] H. Izeki, S. Nayatani, *Combinatorial harmonic maps and discrete-group actions on
  Hadamard spaces*, Geom. Dedicata 114 (2005).
- [CL10] P.-E. Caprace, A. Lytchak, *At infinity of finite-dimensional CAT(0) spaces*,
  Math. Ann. 346 (2010) 1–21, arXiv:0810.2895.
- [IK24] H. Izeki, A. Karlsson, *Torsion groups of subexponential growth cannot act on
  finite-dimensional CAT(0)-spaces without a fixed point*, arXiv:2404.19273.
- [Iz23] H. Izeki, *Isometric group actions with vanishing rate of escape on CAT(0)
  spaces*, arXiv:2204.00206.
- [Kle] B. Kleiner, *The local structure of length spaces with curvature bounded above*,
  Math. Z. 231 (1999).
- [Kon12] T. Kondo, *CAT(0) spaces and expanders*, Math. Z. 271 (2012) 343–355.
- [Lyt05] A. Lytchak, *Rigidity of spherical buildings and joins*, Geom. Funct. Anal. 15
  (2005) 720–752, Lemma 11.1.
- [MN13] M. Mendel, A. Naor, *Spectral calculus and Lipschitz extension for barycentric
  metric spaces*, AGMS 1 (2013), arXiv:1301.3963.
- [MN14] M. Mendel, A. Naor, *Nonlinear spectral calculus and super-expanders*, Publ. IHÉS
  119 (2014), arXiv:1207.4705.
- [MN15] M. Mendel, A. Naor, *Expanders with respect to Hadamard spaces and random graphs*,
  Duke Math. J. 164 (2015), arXiv:1306.5434.
- [R5] OpenAI, *Euclidean geometry in the asymptotic spectrum of tensors*, preprint,
  24 Nov 2026, github.com/openai/math (unrefereed).
- [RVW02] O. Reingold, S. Vadhan, A. Wigderson, *Entropy waves, the zig-zag graph product,
  and new constant-degree expanders*, Ann. Math. 155 (2002).
- [Stu03] K.-T. Sturm, *Probability measures on metric spaces of nonpositive curvature*,
  Contemp. Math. 338 (2003).
- [Toy10] T. Toyoda, *CAT(0) spaces on which a certain type of singularity is bounded*, Kodai
  Math. J. 33 (2010), arXiv:1010.1963.
- [Toy11] T. Toyoda, *Fixed point property for a CAT(0) space which admits a proper cocompact
  group action*, arXiv:1102.0729.
