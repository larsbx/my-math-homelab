"""C3 harness: Weil heights and the adelic log-widths W_v.

    h(x) = Σ_v log max_i |x_i|_v      (v ∈ {∞} ∪ primes)

W_v (see CONJECTURES.md, C3): for S = (s_0, …, s_m), s_i ∈ (Q^*)^d, map each s_i to its
log image L_v(s_i) = (log|s_i1|_v, …, log|s_id|_v) ∈ R^d and take the first intrinsic
volume of the convex hull — the same C2 width at every place; at p it is the hull of
valuations (−v_p · log p), a Newton-polygon hull. Over Q, so n_v = 1 throughout.
"""
from __future__ import annotations

import math
from fractions import Fraction
from collections.abc import Sequence

import geometry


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


# ---- adelic log-widths -----------------------------------------------------------------
Place = object  # "inf" or a prime


def log_abs(x: Fraction, v: Place) -> float:
    return math.log(abs(x)) if v == "inf" else -vp(Fraction(x), v) * math.log(v)


def log_image(S: Sequence[Sequence[Fraction]], v: Place) -> list[tuple[float, ...]]:
    return [tuple(log_abs(c, v) for c in s) for s in S]


def W(S: Sequence[Sequence[Fraction]], v: Place) -> float:
    """V1(conv L_v(S)): exact for d ≤ 2, mean-width quadrature for d = 3."""
    L = log_image(S, v)
    d = len(L[0])
    if d == 1:
        return max(L)[0] - min(L)[0]
    return geometry.half_perimeter(L) if d == 2 else geometry.V1(L)


def places_of(S: Sequence[Sequence[Fraction]]) -> list[int]:
    """Primes where some coordinate is not a unit; W_p = 0 at every other prime."""
    return places([c for s in S for c in s])


def adelic_width(S: Sequence[Sequence[Fraction]]) -> float:
    return sum(W(S, v) for v in ["inf", *places_of(S)])


def support(S: Sequence[Sequence[Fraction]]) -> float:
    """Σ log p over primes with W_p(S) > 0 (log rad(abc) for a coprime abc triple)."""
    return sum(math.log(p) for p in places_of(S) if W(S, p) > 0)


def _linear(S, u, v) -> list[float]:
    return [sum(a * b for a, b in zip(u, x)) for x in log_image(S, v)]


def adelic_support(S: Sequence[Sequence[Fraction]], u: Sequence[float]) -> float:
    """Support function of Π(S) = Σ_v conv L_v(S) (Minkowski sum): Σ_v max_i ⟨u, L_v(s_i)⟩."""
    return sum(max(_linear(S, u, v)) for v in ["inf", *places_of(S)])


def adelic_directional_width(S: Sequence[Sequence[Fraction]], u: Sequence[float]) -> float:
    """Width of Π(S) along u: Σ_v width of ⟨u, L_v(S)⟩ — the integrand of Theorem B."""
    return adelic_support(S, u) + adelic_support(S, [-a for a in u])


def inverse(P: Sequence[Fraction]) -> list[Fraction]:
    return [1 / Fraction(c) for c in P]


def scale(S: Sequence[Sequence[Fraction]], lam: Sequence[Fraction]) -> list[tuple[Fraction, ...]]:
    """Torus action (Q^*)^d: coordinatewise rescaling."""
    return [tuple(c * l for c, l in zip(s, lam)) for s in S]


def monomial(s: Sequence[Fraction], u: Sequence[int]) -> Fraction:
    return math.prod((Fraction(c) ** e for c, e in zip(s, u)), start=Fraction(1))
