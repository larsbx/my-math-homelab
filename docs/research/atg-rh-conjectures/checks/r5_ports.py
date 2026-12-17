"""R5 §11.1.2–11.1.3 (port graphs), checked step by step.

Each inequality of the two constructions is evaluated on trees, which are CAT(0) but not
Hilbert, using exact tree barycentres (cat0_expanders.barycenter_of):

  §11.1.2  vertex laws under a random linear map W → E (exact enumeration), the
           regular-multigraph rounding (energy at least halves);
  §11.1.3  the barycentric flow  E_{A^h} ≥ D_h + Σ_{g<h} E_g  and  E_G(x^g) ≤ 4E_g,
           the lazy Cesàro bound  γ(S) ≤ max{12, 48γ/t},
           the port involution realising S, and the three replacement-step estimates.

Matrices are lists of rows (Fractions where exactness matters).
"""
from __future__ import annotations

import itertools
import random
from collections import Counter
from collections.abc import Sequence
from fractions import Fraction

import cat0_expanders as cx
from cat0_expanders import Point, Tree, barycenter_of, pdist, vertex

Matrix = list[list[Fraction]]
def flow_start(T: Tree, v: int) -> Point:
    return vertex(v)


# ---- matrices and energies ---------------------------------------------------------------
def lazy(adj: cx.Adj) -> Matrix:
    n, d = len(adj), len(adj[0])
    return [[Fraction(int(i == j), 2) + (Fraction(1, 2 * d) if j in adj[i] else 0) for j in range(n)]
            for i in range(n)]


def _mul(A: Matrix, B: Matrix) -> Matrix:
    cols = list(zip(*B))
    return [[sum(a * b for a, b in zip(row, col) if a) for col in cols] for row in A]


def power(A: Matrix, h: int) -> Matrix:
    P = [[Fraction(int(i == j)) for j in range(len(A))] for i in range(len(A))]
    for _ in range(h):
        P = _mul(P, A)
    return P


def cesaro(A: Matrix, t: int) -> Matrix:
    """S = t⁻¹ Σ_{h=1}^t A^h."""
    acc, P = [[Fraction(0)] * len(A) for _ in A], A
    for _ in range(t):
        acc = [[x + y for x, y in zip(r, s)] for r, s in zip(acc, P)]
        P = _mul(P, A)
    return [[x / t for x in r] for r in acc]


def energy(M, d2) -> float:
    return sum(float(m) * d2[i][j] for i, row in enumerate(M) for j, m in enumerate(row) if m) / len(M)


def variance(d2) -> float:
    return sum(map(sum, d2)) / len(d2) ** 2


def sq(T: Tree):
    return lambda xs, ys: [[pdist(T, p, q) ** 2 for q in ys] for p in xs]


# ---- §11.1.3: barycentric flow -----------------------------------------------------------
def flow(T: Tree, A: Matrix, xs: Sequence[Point], steps: int) -> list[list[Point]]:
    """x^{g+1}_i = barycentre of (x^g_j) under row i of A."""
    out = [list(xs)]
    for _ in range(steps):
        prev = out[-1]
        out.append([barycenter_of(T, [prev[j] for j, a in enumerate(row) if a],
                                  [float(a) for a in row if a]) for row in A])
    return out


def flow_energy(T: Tree, A: Matrix, fl: list[list[Point]], g: int) -> float:
    """E_g = |V|⁻¹ Σ A_ij d(x^{g+1}_i, x^g_j)²."""
    return sum(float(a) * pdist(T, fl[g + 1][i], fl[g][j]) ** 2
               for i, row in enumerate(A) for j, a in enumerate(row) if a) / len(A)


# ---- §11.1.2: vertex laws on the Grassmannian -------------------------------------------
def _span(vs: Sequence[int]) -> frozenset[int]:
    s = {0}
    for v in vs:
        s |= {x ^ v for x in s}
    return frozenset(s)


def _rref(vs: Sequence[int]) -> tuple[int, ...]:
    rows = []
    for v in vs:
        for r in rows:
            v = min(v, v ^ r)
        if v:
            rows = [min(r, r ^ v) for r in rows] + [v]
    return tuple(sorted(rows))


def subspaces(m: int) -> list[tuple[int, ...]]:
    """Ordered bases (reduced echelon) of all m-dim subspaces of F₂^{2m}."""
    seen: dict[frozenset[int], tuple[int, ...]] = {}
    for vs in itertools.combinations(range(1, 2 ** (2 * m)), m):
        if len(sp := _span(vs)) == 2**m and sp not in seen:
            seen[sp] = _rref(vs)
    return list(seen.values())


def _apply(img: Sequence[int], v: int) -> int:
    out = 0
    for k, e in enumerate(img):
        if v >> k & 1:
            out ^= e
    return out


def grassmann_laws(m: int, N: int) -> bool:
    """Under a uniform linear φ: F₂^{2m} → E = F₂^{log N}, with ω_U = (φ(u_1), …, φ(u_m)):
    complementary U, V give independent uniform vertices of Ω = E^m; adjacent U, V are
    independent given φ|_{U∩V}, each uniform on a fiber of size N, and those fibers
    partition Ω."""
    bases = subspaces(m)
    spans = [_span(b) for b in bases]
    phis = list(itertools.product(range(N), repeat=2 * m))
    omega = lambda b, img: tuple(_apply(img, u) for u in b)  # noqa: E731
    for (U, SU), (V, SV) in itertools.permutations(zip(bases, spans), 2):
        meet = SU & SV
        if len(meet) == 1:
            if set(Counter((omega(U, f), omega(V, f)) for f in phis).values()) != {1}:
                return False
        elif len(meet) == 2 ** (m - 1):
            K = _rref([v for v in meet if v])
            by_c: dict[tuple, Counter] = {}
            for f in phis:
                by_c.setdefault(omega(K, f), Counter())[(omega(U, f), omega(V, f))] += 1
            fU, fV = [], []
            for cnt in by_c.values():
                FU, FV = {a for a, _ in cnt}, {b for _, b in cnt}
                if len(FU) != N or len(FV) != N or len(set(cnt.values())) != 1 or len(cnt) != N * N:
                    return False
                fU.append(FU), fV.append(FV)
            for F in (fU, fV):
                if sum(map(len, F)) != N**m or len(set().union(*F)) != N**m:
                    return False
    return True


# ---- §11.1.2: rounding to a regular multigraph -------------------------------------------
def random_sparse_stochastic(n: int, rng: random.Random, k: int = 3) -> Matrix:
    """Random convex combination of k symmetric involutions: symmetric, stochastic, sparse."""
    ws = [Fraction(rng.randint(1, 9)) for _ in range(k)]
    ws = [w / sum(ws) for w in ws]
    M = [[Fraction(0)] * n for _ in range(n)]
    for w in ws:
        perm = list(range(n))
        rng.shuffle(perm)
        inv = list(range(n))
        for a, b in zip(perm[::2], perm[1::2]):
            inv[a], inv[b] = b, a
        for i in range(n):
            M[i][inv[i]] += w
    return M


def rounding_degree(M: Matrix) -> int:
    """Power of two h with 2·C ≤ h ≤ 4·C, C = max row support."""
    C, h = max(sum(1 for x in r if x) for r in M), 1
    while h < 2 * C:
        h *= 2
    return h


def round_regular(M: Matrix, h: int) -> list[list[int]]:
    """Arc counts ⌈h M_uv / 2⌉, rows padded to h with loops (R5's rounding)."""
    n = len(M)
    R = [[-(-h * M[i][j] // 2) for j in range(n)] for i in range(n)]
    for i in range(n):
        assert sum(R[i]) <= h, "row overflow"
        R[i][i] += h - sum(R[i])
    return R


# ---- §11.1.3: balanced replacement with the Cesàro walk ----------------------------------
def port_involution(S: Matrix, Q: int) -> dict[tuple[int, int], tuple[int, int]]:
    """Partition cloud u into parts of sizes Q·S_uv; pair part (u, v) with part (v, u)."""
    n = len(S)
    cnt = [[Q * s for s in r] for r in S]
    assert all(c.denominator == 1 for r in cnt for c in r)
    start = [[sum(int(c) for c in cnt[u][:v]) for v in range(n)] for u in range(n)]
    inv = {}
    for u in range(n):
        for v in range(n):
            for k in range(int(cnt[u][v])):
                inv[(u, start[u][v] + k)] = (v, start[v][u] + k)
    return inv


def realizes(inv, S: Matrix, Q: int) -> bool:
    if any(inv[inv[p]] != p for p in inv):
        return False
    flows = Counter((u, inv[(u, p)][0]) for (u, p) in inv)
    return all(flows[(u, v)] == Q * S[u][v] for u in range(len(S)) for v in range(len(S)))


def replacement_terms(T: Tree, outer: cx.Adj, H: cx.Adj, S: Matrix, inv, x):
    """(V0, E_in, E_match, E_S(y), V(y), V(x)) for x on ports and y_u = cloud barycentres."""
    n, Q, dH = len(outer), len(H), len(H[0])
    y = [barycenter_of(T, [x[(u, p)] for p in range(Q)], [1.0] * Q) for u in range(n)]
    ports = [(u, p) for u in range(n) for p in range(Q)]
    d = lambda a, b: pdist(T, a, b) ** 2  # noqa: E731
    V0 = sum(d(x[q], y[q[0]]) for q in ports) / len(ports)
    Ein = sum(d(x[(u, p)], x[(u, r)]) / dH for u in range(n) for p in range(Q) for r in H[p]) / len(ports)
    Em = sum(d(x[q], x[inv[q]]) for q in ports) / len(ports)
    ESy = energy(S, [[d(a, b) for b in y] for a in y])
    Vy = variance([[d(a, b) for b in y] for a in y])
    Vx = variance([[d(x[a], x[b]) for b in ports] for a in ports])
    return V0, Ein, Em, ESy, Vy, Vx
