"""C4 harness: empirical K(ε) = max c / rad(abc)^{1+ε} over coprime a + b = c ≤ N.

C4 predicts log K(ε) = O(1/ε). The empirical values are lower bounds for the true K(ε);
`slope` fits log K against 1/ε. Run: python3 abc_quality.py 20000
"""
from __future__ import annotations

import math
import sys
from math import gcd


def radicals(N: int) -> list[int]:
    rad = [1] * (N + 1)
    for p in range(2, N + 1):
        if rad[p] == 1:  # p prime: untouched so far
            for m in range(p, N + 1, p):
                rad[m] *= p
    return rad


def triples(N: int):
    """(a, b, c, rad(abc)) for coprime a < b, a + b = c ≤ N."""
    rad = radicals(N)
    for c in range(3, N + 1):
        for a in range(1, (c + 1) // 2):
            if gcd(a, c) == 1:
                yield a, c - a, c, rad[a] * rad[c - a] * rad[c]


def quality(a: int, b: int, c: int, r: int) -> float:
    return math.log(c) / math.log(r)


def K(eps: float, N: int) -> float:
    return max(c / r ** (1 + eps) for _, _, c, r in triples(N))


def slope(eps_grid, N: int) -> float:
    """Least-squares slope of log K(ε) against 1/ε."""
    xs = [1 / e for e in eps_grid]
    ys = [math.log(K(e, N)) for e in eps_grid]
    mx, my = sum(xs) / len(xs), sum(ys) / len(ys)
    return sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs)


if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 5000
    best = sorted(triples(N), key=lambda t: -quality(*t))[:5]
    for t in best:
        print(f"{t[0]} + {t[1]} = {t[2]}   rad = {t[3]}   q = {quality(*t):.4f}")
    grid = [0.05, 0.1, 0.2, 0.3, 0.5]
    for e in grid:
        print(f"K({e}) >= {K(e, N):.3f}")
    print(f"slope of log K vs 1/eps: {slope(grid, N):.4f}")
