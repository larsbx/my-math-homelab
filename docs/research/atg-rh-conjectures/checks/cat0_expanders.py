"""R5 §11's implied metric statement, tested where it can be.

Statement (what Prop. 11.2 uses, abstracted): a class 𝒳 of complete CAT(0) spaces, closed
under rescaling and ultralimits, none containing an isometric cube Q_ℓ = {0,1}^ℓ, admits
bounded-degree regular graphs G_n with sup_n γ(G_n, 𝒳) < ∞, where for G's normalized
adjacency and any x: V → X ∈ 𝒳,

    V(x) = |V|⁻² Σ_{i,j} d(x_i, x_j)²  ≤  γ · E_G(x),   E_G(x) = |V|⁻¹ Σ_{i,j} G_ij d(x_i, x_j)².

Three checks:
  * ℓ = 2, dimension 1 (R-trees): Izeki–Nayatani δ(T) = 0 by an explicit planar map, hence
    γ(G, trees) ≤ 2/λ₁(G) for *every* graph: classical expanders already suffice.
  * dimension 2 (excludes Q_3): the Euclidean cone over G itself, with edge angle 2π/girth,
    is CAT(0) and forces γ ≳ girth²: common expanders for this class need bounded girth.
  * Lemma 11.3's gap B_m ≤ (m − η)·B_1 on the Grassmannian, for Hilbert targets, is a
    finite eigenvalue problem on a distance-regular graph: η_H is explicit.
Graphs are adjacency lists of frozensets (simple, regular).
"""
from __future__ import annotations

import itertools
import math
import random
from collections import deque
from collections.abc import Callable, Sequence
from dataclasses import dataclass
from fractions import Fraction

Adj = list[frozenset[int]]

TUTTE_12_CAGE = [17, 27, -13, -59, -35, 35, -11, 13, -53, 53, -27, 21, 57, 11, -21, -57, 59, -17]


# ---- graphs ------------------------------------------------------------------------------
def lcf(n: int, pattern: Sequence[int]) -> Adj:
    """Hamiltonian cubic graph in LCF notation [pattern]^(n/len)."""
    nb = [{(i - 1) % n, (i + 1) % n} for i in range(n)]
    for i in range(n):
        j = (i + pattern[i % len(pattern)]) % n
        nb[i].add(j), nb[j].add(i)
    return [frozenset(s) for s in nb]


def random_regular(n: int, d: int, rng: random.Random) -> Adj:
    """Uniform-ish simple connected d-regular graph (configuration model with rejection)."""
    while True:
        stubs = [v for v in range(n) for _ in range(d)]
        rng.shuffle(stubs)
        pairs = list(zip(stubs[::2], stubs[1::2]))
        if any(a == b for a, b in pairs) or len({frozenset(p) for p in pairs}) < len(pairs):
            continue
        nb = [set() for _ in range(n)]
        for a, b in pairs:
            nb[a].add(b), nb[b].add(a)
        adj = [frozenset(s) for s in nb]
        if all(x < n for x in bfs(adj, 0)):
            return adj


def bfs(adj: Adj, s: int) -> list[int]:
    dist = [len(adj)] * len(adj)
    dist[s], q = 0, deque([s])
    while q:
        u = q.popleft()
        for v in adj[u]:
            if dist[v] > dist[u] + 1:
                dist[v] = dist[u] + 1
                q.append(v)
    return dist


def girth(adj: Adj) -> int:
    best = math.inf
    for s in range(len(adj)):
        dist, par, q = {s: 0}, {s: -1}, deque([s])
        while q:
            u = q.popleft()
            for v in adj[u]:
                if v not in dist:
                    dist[v], par[v] = dist[u] + 1, u
                    q.append(v)
                elif par[u] != v:
                    best = min(best, dist[u] + dist[v] + 1)
    return int(best)


def spectral_gap(adj: Adj, tol: float = 1e-13) -> float:
    """λ₁ = 1 − μ₂ for the normalized adjacency of a regular graph (lazy power iteration on 1⊥)."""
    n, d = len(adj), len(adj[0])
    rng = random.Random(0)
    x = [rng.gauss(0, 1) for _ in range(n)]
    rq_old = math.inf
    for _ in range(200000):
        m = sum(x) / n
        x = [xi - m for xi in x]
        nrm = math.sqrt(sum(xi * xi for xi in x))
        x = [xi / nrm for xi in x]
        y = [(x[i] + sum(x[j] for j in adj[i]) / d) / 2 for i in range(n)]
        rq = sum(a * b for a, b in zip(x, y))
        if abs(rq - rq_old) < tol:
            break
        rq_old, x = rq, y
    return 1 - (2 * rq - 1)


def energies(adj: Adj, d2: Callable[[int, int], float]) -> tuple[float, float]:
    """(V, E_G) for squared image distances d2(i, j)."""
    n, d = len(adj), len(adj[0])
    V = sum(d2(i, j) for i in range(n) for j in range(n)) / n**2
    E = sum(d2(i, j) for i in range(n) for j in adj[i]) / (n * d)
    return V, E


# ---- R-trees: δ = 0 ----------------------------------------------------------------------
@dataclass(frozen=True)
class Tree:
    adj: list[dict[int, float]]          # neighbour → edge length
    dist: list[list[float]]


def random_tree(k: int, rng: random.Random) -> Tree:
    adj: list[dict[int, float]] = [{} for _ in range(k)]
    for v in range(1, k):
        u, ell = rng.randrange(v), rng.uniform(0.1, 2)
        adj[u][v] = adj[v][u] = ell
    dist = []
    for s in range(k):
        ds, st = {s: 0.0}, [s]
        while st:
            u = st.pop()
            for v, ell in adj[u].items():
                if v not in ds:
                    ds[v] = ds[u] + ell
                    st.append(v)
        dist.append([ds[v] for v in range(k)])
    return Tree(adj, dist)


@dataclass(frozen=True)
class Point:
    """The point at distance t from a along the edge (a, c)."""
    a: int
    c: int
    t: float

    def dist(self, T: Tree, x: int) -> float:
        ell = T.adj[self.a][self.c] if self.c != self.a else 0.0
        return min(T.dist[x][self.a] + self.t, T.dist[x][self.c] + ell - self.t)


def vertex(x: int) -> Point:
    return Point(x, x, 0.0)


def _ends(T: Tree, p: Point) -> list[tuple[int, float]]:
    return [(p.a, 0.0)] if p.c == p.a else [(p.a, p.t), (p.c, T.adj[p.a][p.c] - p.t)]


def _pos(T: Tree, p: Point, a: int, c: int) -> float | None:
    """Position of p along the edge a→c, or None if p is not on that closed edge."""
    ell = T.adj[a][c]
    if p.c == p.a:
        return 0.0 if p.a == a else ell if p.a == c else None
    if {p.a, p.c} != {a, c}:
        return None
    return p.t if p.a == a else ell - p.t


def pdist(T: Tree, p: Point, q: Point) -> float:
    if p.c != p.a and (pos := _pos(T, q, p.a, p.c)) is not None:
        return abs(pos - p.t)
    if q.c != q.a and (pos := _pos(T, p, q.a, q.c)) is not None:
        return abs(pos - q.t)
    return min(dp + T.dist[u][v] + dq for u, dp in _ends(T, p) for v, dq in _ends(T, q))


def barycenter_of(T: Tree, pts: Sequence[Point], w: Sequence[float]) -> Point:
    """argmin_z Σ w d(p, z)². On an edge a→c each term is (τ − κ)² for a fixed κ, so the
    restricted minimiser is the clipped weighted mean; the energy is convex on the tree."""
    if len(T.adj) == 1:
        return vertex(0)
    W = sum(w[: len(pts)])

    def edge_min(a: int, c: int) -> tuple[float, Point]:
        ell = T.adj[a][c]
        def kappa(p: Point) -> float:
            pos = _pos(T, p, a, c)
            if pos is not None:
                return pos
            da, dc = pdist(T, p, vertex(a)), pdist(T, p, vertex(c))
            return -da if da < dc else ell + dc
        z = Point(a, c, min(max(sum(wi * kappa(p) for p, wi in zip(pts, w)) / W, 0.0), ell))
        return sum(wi * pdist(T, p, z) ** 2 for p, wi in zip(pts, w)), z
    return min((edge_min(a, c) for a in range(len(T.adj)) for c in T.adj[a] if a < c),
               key=lambda fz: fz[0])[1]


def barycenter(T: Tree, pts: Sequence[int], w: Sequence[float]) -> Point:
    return barycenter_of(T, [vertex(x) for x in pts], w)


def closure(a: Sequence[float]) -> list[tuple[float, float]]:
    """Unit vectors u_i ∈ R² with Σ a_i u_i = 0, given a_i ≥ 0 and max a ≤ Σa/2."""
    i0 = max(range(len(a)), key=a.__getitem__)
    L, rest = a[i0], sorted((i for i in range(len(a)) if i != i0), key=lambda i: -a[i])
    P: list[int] = []
    Q: list[int] = []
    for i in rest:                                 # greedy balance: |p − q| ≤ max(rest) ≤ L
        (P if sum(a[j] for j in P) <= sum(a[j] for j in Q) else Q).append(i)
    p, q = sum(a[j] for j in P), sum(a[j] for j in Q)
    if L == 0:
        return [(1.0, 0.0)] * len(a)
    # p·v1 + q·v2 = (−L, 0): triangle with sides L, p, q
    ca = max(-1.0, min(1.0, (q * q - L * L - p * p) / (2 * L * p))) if p > 0 else -1.0
    v1 = (ca, 2 * _area(L, p, q) / (L * p) if p > 0 else 0.0)   # stable sine (Kahan–Heron)
    v2 = ((-L - p * v1[0]) / q, (-p * v1[1]) / q) if q > 0 else (-1.0, 0.0)
    u = {i0: (1.0, 0.0)} | {j: v1 for j in P} | {j: v2 for j in Q}
    return [u[i] for i in range(len(a))]


def _area(*sides: float) -> float:
    a, b, c = sorted(sides, reverse=True)
    return math.sqrt(max(0.0, (a + (b + c)) * (c - (a - b)) * (c + (a - b)) * (a + (b - c)))) / 4


def _branch(T: Tree, b: Point, x: int) -> int:
    """First step from b towards x, as a vertex label (a or c for edge points)."""
    if b.t > 0 and b.c != b.a and b.t < T.adj[b.a][b.c]:
        return b.a if T.dist[x][b.a] < T.dist[x][b.c] else b.c
    v = b.a if b.t == 0 or b.c == b.a else b.c
    return next((u for u, ell in T.adj[v].items()
                 if math.isclose(T.dist[x][u], T.dist[x][v] - ell, abs_tol=1e-12)), v)


def flat_embedding(T: Tree, pts: Sequence[int], w: Sequence[float], b: Point) -> list[tuple[float, float]]:
    """φ(x) = d(x, b)·u_branch(x): 1-Lipschitz, radius-preserving, with w-mean 0, so δ(T) = 0."""
    br = [_branch(T, b, x) for x in pts]
    keys = sorted(set(br))
    a = [sum(wi * b.dist(T, x) for x, wi, k in zip(pts, w, br) if k == key) for key in keys]
    u = dict(zip(keys, closure(a)))
    return [(b.dist(T, x) * u[k][0], b.dist(T, x) * u[k][1]) for x, k in zip(pts, br)]


# ---- Euclidean cones over graphs: the girth obstruction ----------------------------------
def cone_ratio(adj: Adj) -> float:
    """V/E for G → Cone(G, edge angle θ = 2π/girth), vertices at radius 1. Cone is CAT(0)."""
    th = 2 * math.pi / girth(adj)
    D = [bfs(adj, s) for s in range(len(adj))]
    V, E = energies(adj, lambda i, j: 2 - 2 * math.cos(min(math.pi, th * D[i][j])))
    return V / E


def cone_lower_bound(adj: Adj) -> float:
    """(1 − β)·g²/(2π²), β = fraction of ordered pairs at graph distance < g/4."""
    g, n = girth(adj), len(adj)
    beta = sum(dij < g / 4 for s in range(n) for dij in bfs(adj, s)) / n**2
    return (1 - beta) * g * g / (2 * math.pi**2)


# ---- Lemma 11.3 on distance-regular graphs, Hilbert targets -----------------------------
def _qint(q: int, x: int) -> int:
    return (q**x - 1) // (q - 1)


def grassmann(q: int, n: int, k: int):
    """Intersection arrays b_i, c_i and eigenvalues θ_j of the Grassmann graph J_q(n, k)."""
    D = min(k, n - k)
    b = [q ** (2 * i + 1) * _qint(q, k - i) * _qint(q, n - k - i) for i in range(D)]
    c = [None] + [_qint(q, i) ** 2 for i in range(1, D + 1)]
    th = [q ** (j + 1) * _qint(q, k - j) * _qint(q, n - k - j) - _qint(q, j) for j in range(D + 1)]
    return b, c, th


def hamming(n: int):
    return [n - i for i in range(n)], [None] + list(range(1, n + 1)), [n - 2 * j for j in range(n + 1)]


def omegas(b, c, theta) -> list[Fraction]:
    """Normalized spherical function ω(r) of eigenvalue θ: θ ω_r = c_r ω_{r−1} + a_r ω_r + b_r ω_{r+1}."""
    D, k = len(b), b[0]
    a = [k - b[i] - (c[i] or 0) if i < D else k - c[D] for i in range(D + 1)]
    om = [Fraction(1), Fraction(theta, k)]
    for r in range(1, D):
        om.append(((theta - a[r]) * om[r] - c[r] * om[r - 1]) / b[r])
    return om


def max_ratio(b, c, th) -> Fraction:
    """sup over Hilbert maps of B_D / B_1 = max_{j ≥ 1} (1 − ω_j(D)) / (1 − ω_j(1))."""
    D = len(b)
    return max((1 - om[D]) / (1 - om[1]) for om in (omegas(b, c, t) for t in th[1:]))
