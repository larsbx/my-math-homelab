"""R5 Lemma 11.3, equality case: the connectivity step, checked by machine.

Setting: W = F₂^{2m}, m-dimensional subspaces, and ordered pairs (P, P′) of class r,
meaning dim(P + P′) = m + r. At equality every quadrilateral (K + R_i + S_j) of type (r, 1)
has equal opposite sides:

    δ(K+R₀+S₀, K+R₁+S₀) = δ(K+R₀+S₁, K+R₁+S₁).

R5 claims that these identities make δ constant on each class 0 < r < m. That is a
connectivity statement about the graph on class-r pairs joined by these moves.

Three checks:
  * the literal tuple-level claim (single-column moves out of the span connect independent
    tuples of length < 2m with a fixed prefix), exhaustively for small n, plus a control
    at length n where it must fail;
  * the pair-level claim by direct union-find (m = 2);
  * the pair-level claim for m ≤ 4 by a certificate. The move graph is GL(2m, 2)-invariant
    and GL is transitive on class r, so the component of x₀ is everything iff
    ⟨Stab(x₀), g⟩ = GL, where g x₀ is a neighbour. Closing elementary transvections of
    Stab(x₀) under conjugation by these generators and reaching *all* transvections proves
    that, since transvections generate SL(2m, 2) = GL(2m, 2).
Vectors are int bitmasks; e_k = 1 << k.
"""
from __future__ import annotations

import itertools
from collections import deque

from r5_ports import _span, subspaces


# ---- tuple level -------------------------------------------------------------------------
def _n_extensions(n: int, f: int, k: int) -> int:
    out = 1
    for i in range(k):
        out *= 2**n - 2 ** (f + i)
    return out


def tuple_moves_connected(n: int, f: int, k: int) -> bool:
    """Free k-tuples extending the prefix e_0..e_{f−1}; one move replaces a free column by a
    vector outside span(prefix + tuple). Connected iff BFS reaches every extension."""
    prefix = [1 << i for i in range(f)]
    start = tuple(1 << (f + i) for i in range(k))
    seen, q = {start}, deque([start])
    while q:
        t = q.popleft()
        sp = _span(prefix + list(t))
        outside = [v for v in range(1, 2**n) if v not in sp]
        for p in range(k):
            for v in outside:
                u = t[:p] + (v,) + t[p + 1:]
                if u not in seen:
                    seen.add(u)
                    q.append(u)
    return len(seen) == _n_extensions(n, f, k)


# ---- pair level, directly ----------------------------------------------------------------
def direct_components(m: int, r: int) -> int:
    """Union-find over class-r ordered pairs, joined by every (r, 1) quadrilateral."""
    n = 2 * m
    index = {_span(b): i for i, b in enumerate(subspaces(m))}
    pairs = [(i, j) for (P, i), (Q, j) in itertools.product(index.items(), repeat=2)
             if len(P & Q) == 2 ** (m - r)]
    parent = {p: p for p in pairs}

    def find(p):
        while parent[p] != p:
            parent[p] = parent[parent[p]]
            p = parent[p]
        return p
    sizes = (m - r - 1, r, r, 1, 1)
    for cols in itertools.permutations(range(1, 2**n), sum(sizes)):
        if len(_span(cols)) != 2 ** sum(sizes):
            continue
        cuts = list(itertools.accumulate(sizes, initial=0))
        K, R0, R1, (s0,), (s1,) = (list(cols[a:b]) for a, b in zip(cuts, cuts[1:]))
        sp = lambda *vs: index[_span([*K, *vs])]  # noqa: E731
        a = (sp(*R0, s0), sp(*R1, s0))
        b = (sp(*R0, s1), sp(*R1, s1))
        parent[find(a)] = find(b)
    return len({find(p) for p in pairs})


# ---- pair level, by a transvection certificate ------------------------------------------
def _blocks(m: int, r: int) -> dict[str, list[int]]:
    """Basis blocks: I = P∩P′ (last index is S₀), R₀, R₁, C (first index is S₁)."""
    return {"I": list(range(m - r)), "R0": list(range(m - r, m)),
            "R1": list(range(m, m + r)), "C": list(range(m + r, 2 * m))}


def _allowed(m: int, r: int) -> list[tuple[int, int]]:
    """Elementary transvections b_j ↦ b_j + b_i that fix P = I+R₀ and P′ = I+R₁."""
    B = _blocks(m, r)
    ok = {"I": B["I"], "R0": B["I"] + B["R0"], "R1": B["I"] + B["R1"], "C": range(2 * m)}
    return [(i, j) for name, js in B.items() for j in js for i in ok[name] if i != j]


def _swap(x: int, a: int, b: int) -> int:
    return x ^ (((x >> a ^ x >> b) & 1) * ((1 << a) | (1 << b)))


def certificate(m: int, r: int, with_move: bool = True) -> bool:
    n, B = 2 * m, _blocks(m, r)
    s0, s1 = B["I"][-1], B["C"][0]
    P, P1 = _span([1 << k for k in B["I"] + B["R0"]]), _span([1 << k for k in B["I"] + B["R1"]])
    K = [1 << k for k in B["I"][:-1]]
    R0, R1 = [1 << k for k in B["R0"]], [1 << k for k in B["R1"]]
    g = lambda x: _swap(x, s0, s1)  # noqa: E731   swaps S₀ ↔ S₁, fixes K, R₀, R₁
    assert ({g(v) for v in P}, {g(v) for v in P1}) == (_span(K + R0 + [1 << s1]), _span(K + R1 + [1 << s1]))
    gens = []                                   # involutions: (on vectors, on functionals)
    for i, j in _allowed(m, r):
        t = (lambda x, i=i, j=j: x ^ (((x >> j) & 1) << i),
             lambda f, i=i, j=j: f ^ (((f >> i) & 1) << j))
        assert {t[0](v) for v in P} == P and {t[0](v) for v in P1} == P1
        gens.append(t)
    if with_move:
        gens.append((g, g))
    seeds = {(1 << j, 1 << i) for i, j in _allowed(m, r)}       # (φ, v) with x ↦ x + φ(x)v
    seen, q = set(seeds), deque(seeds)
    while q:
        phi, v = q.popleft()
        for hv, hf in gens:                                     # h t h⁻¹ = (φ∘h, h v)
            u = (hf(phi), hv(v))
            if u not in seen:
                seen.add(u)
                q.append(u)
    return len(seen) == (2**n - 1) * (2 ** (n - 1) - 1)


# ---- the cube presentation ---------------------------------------------------------------
def cube_ok(m: int, ell: int) -> bool:
    """ℓ disjoint column pairs + m − ℓ common columns: P_σ has class = Hamming(σ, τ) < m."""
    a, b = [1 << i for i in range(ell)], [1 << (ell + i) for i in range(ell)]
    common = [1 << (2 * ell + i) for i in range(m - ell)]
    spaces = {s: _span(common + [(b if c else a)[i] for i, c in enumerate(s)])
              for s in itertools.product((0, 1), repeat=ell)}
    for (s, P), (t, Q) in itertools.product(spaces.items(), repeat=2):
        d = sum(x != y for x, y in zip(s, t))
        if len(P) != 2**m or len(_span(list(P | Q))) != 2 ** (m + d) or d >= m:
            return False
    return True
