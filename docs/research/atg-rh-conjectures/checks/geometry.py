"""C2 harness: first intrinsic volume V1 of conv(S), and the conjectured ATG lower bound.

V1 is computed from the mean width w̄ (Kubota/Cauchy):
    V1(K) = d·κ_d / (2·κ_{d-1}) · w̄(K),   κ_k = volume of the unit k-ball.
In the plane this is Cauchy's formula V1 = Per/2; for a segment of length L it is L in
every dimension. Width in direction u is max⟨x,u⟩ − min⟨x,u⟩ over S (hull not needed).
"""
from __future__ import annotations

import math
from collections.abc import Sequence
from typing import Callable

Point = Sequence[float]


def ball_volume(k: int) -> float:
    return math.pi ** (k / 2) / math.gamma(k / 2 + 1)


def width(S: Sequence[Point], u: Point) -> float:
    proj = [sum(a * b for a, b in zip(x, u)) for x in S]
    return max(proj) - min(proj)


def directions(d: int, n: int) -> list[tuple[float, ...]]:
    """Deterministic near-uniform directions on S^{d-1} (d = 2 exact grid, d = 3 Fibonacci)."""
    if d == 2:
        return [(math.cos(t), math.sin(t)) for t in (math.pi * (i + 0.5) / n for i in range(n))]
    if d == 3:
        g = math.pi * (3 - math.sqrt(5))
        return [(math.sqrt(1 - z * z) * math.cos(g * i), math.sqrt(1 - z * z) * math.sin(g * i), z)
                for i, z in ((i, 1 - (2 * i + 1) / n) for i in range(n))]
    raise ValueError("only d ∈ {2, 3} implemented")


def mean_width(S: Sequence[Point], n: int = 20_000) -> float:
    d = len(S[0])
    return sum(width(S, u) for u in directions(d, n)) / n


def V1(S: Sequence[Point], n: int = 20_000) -> float:
    d = len(S[0])
    return d * ball_volume(d) / (2 * ball_volume(d - 1)) * mean_width(S, n)


def gaussian_mean_width(S: Sequence[Point], n: int = 20_000) -> float:
    """The ATG paper's W(S) = sqrt(2π)·E max_{x∈S} ⟨G, x⟩, G ~ N(0, I_d).

    G = R·U with R = |G| independent of U uniform on the sphere, so
    W = sqrt(2π)·E R·E_U max⟨U, x⟩ = sqrt(2π)·E R · w̄/2, E R = √2·Γ((d+1)/2)/Γ(d/2).
    """
    d = len(S[0])
    ER = math.sqrt(2) * math.gamma((d + 1) / 2) / math.gamma(d / 2)
    return math.sqrt(2 * math.pi) * ER * mean_width(S, n) / 2


def ghz_value(S: Sequence[Point], q: int) -> float:
    """Extracted ATG cost of one shared index (GHZ tensor D_S(q)): W(S)·log2 q.

    Exact for every geometric/spectral functional on a Euclidean flat (arithmetic
    preprint, Theorem 'Flat diagonal law'; flats exist in every dimension).
    """
    return gaussian_mean_width(S) * math.log2(q)


def half_perimeter(S: Sequence[Point]) -> float:
    """Exact ½·Per(conv S) in the plane (monotone-chain hull)."""
    P = sorted(set(map(tuple, S)))
    if len(P) < 2:
        return 0.0

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    def chain(pts):
        h: list = []
        for p in pts:
            while len(h) >= 2 and cross(h[-2], h[-1], p) <= 0:
                h.pop()
            h.append(p)
        return h[:-1]

    hull = chain(P) + chain(P[::-1])
    return sum(math.dist(hull[i], hull[(i + 1) % len(hull)]) for i in range(len(hull))) / 2


def atg_bound(S: Sequence[Point], q: int) -> float:
    """Conjectured (C2) leading-order lower bound V1(conv S)·log2 q. In R^2 it is the published one."""
    return V1(S) * math.log2(q)


CostOracle = Callable[[Sequence[Point], int], float]


def relative_gap(cost: CostOracle, S: Sequence[Point], q: int) -> float:
    """1 − cost / (V1·log2 q): positive means cost falls short of the bound at this q."""
    return 1 - cost(S, q) / atg_bound(S, q)


def persistent_deficits(cost: CostOracle, configs: Sequence[Sequence[Point]],
                        qs: Sequence[int], gap: float = 0.01) -> list:
    """Configurations whose relative gap is ≥ `gap` at every q in `qs` (a growing tail).

    C2 is asymptotic: a shortfall at finite q that vanishes relative to log q is allowed.
    Only a gap bounded away from 0 along the tail makes a *candidate* counterexample;
    no finite run proves one. No cost oracle exists yet: extract it from the ATG paper.
    """
    return [S for S in configs if all(relative_gap(cost, S, q) >= gap for q in qs)]
