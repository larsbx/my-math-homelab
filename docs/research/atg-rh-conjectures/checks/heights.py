"""C3 harness: the right-hand side, a Weil height on P^n(Q) as a sum of local terms.

    h(x) = Σ_v log max_i |x_i|_v      (v ∈ {∞} ∪ primes)

Projective invariance h(λx) = h(x) is the product formula. C3 conjectures that the sum of
local ATG hull widths equals this up to O(1); the left-hand side is not yet defined.
"""
from __future__ import annotations

import math
from fractions import Fraction
from collections.abc import Sequence


def factor(n: int) -> dict[int, int]:
    n, f, p = abs(n), {}, 2
    while p * p <= n:
        while n % p == 0:
            f[p] = f.get(p, 0) + 1
            n //= p
        p += 1
    if n > 1:
        f[n] = f.get(n, 0) + 1
    return f


def vp(x: Fraction, p: int) -> int:
    return factor(x.numerator).get(p, 0) - factor(x.denominator).get(p, 0)


def places(x: Sequence[Fraction]) -> list[int]:
    return sorted({p for c in x if c for p in (*factor(c.numerator), *factor(c.denominator))})


def local_terms(x: Sequence[Fraction]) -> dict[object, float]:
    """{'inf': log max|x_i|, p: log max |x_i|_p} over the finitely many places that matter."""
    nz = [Fraction(c) for c in x if c]
    terms: dict[object, float] = {"inf": math.log(max(abs(c) for c in nz))}
    for p in places(nz):
        terms[p] = -min(vp(c, p) for c in nz) * math.log(p)
    return terms


def height(x: Sequence[Fraction]) -> float:
    return sum(local_terms(x).values())
