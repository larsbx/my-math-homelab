"""Extracted ATG adelic model on weighted GHZ tensors (natural logs, as in the preprint).

Adelic comparison preprint, Theorem 'Adelic comparison theorem for tensors', item 2: P_v is
additive on products, P_v(c) = λ·log|c|_v on scalars, and a direct sum on S combines by
soft_w with w = W(S) at finite places and w = W(S) + λ/2 at infinity. H uses w = W(S) and
vanishes on scalars. For T_c = Σ_i c_i ⊗_{x∈S} e_i (a direct sum of the scalars c_i on S)
these rules force

    P_v(T_c) = soft_{w_v}(λ·log|c_i|_v),    H(T_c) = W(S)·log r,   r = #c.

Over Q(i) with c ∈ Q: one complex place, and the places above p contribute the p-adic term.
"""
from __future__ import annotations

import math
from collections.abc import Sequence
from fractions import Fraction

import heights


def soft(w: float, a: Sequence[float]) -> float:
    """soft_w(a) = w·log Σ_j e^{a_j / w}; soft_0 = max."""
    m = max(a)
    return m if w == 0 else m + w * math.log(sum(math.exp((x - m) / w) for x in a))


def _w(v, W: float, lam: float) -> float:
    return W + lam / 2 if v == "inf" else W


def P(c: Sequence[Fraction], v, W: float, lam: float) -> float:
    return soft(_w(v, W, lam), [lam * heights.log_abs(Fraction(x), v) for x in c])


def H(c: Sequence[Fraction], W: float) -> float:
    return W * math.log(len(c))


def _places(c):
    return ["inf", *heights.places([Fraction(x) for x in c])]


def lambda_height(c: Sequence[Fraction], W: float, lam: float) -> float:
    """(1/λ)·Σ_v n_v (P_v(T_c) − H(T_c)); the product inequality says it is ≥ 0."""
    return sum(P(c, v, W, lam) - H(c, W) for v in _places(c)) / lam


def power_mean_log(a: Sequence[float], beta: float) -> float:
    """M_β(a) = (1/β)·log mean_i e^{β a_i}: log of the β-power mean of e^{a_i}; M_∞ = max."""
    m = max(a)
    if math.isinf(beta):
        return m
    return m + math.log(sum(math.exp(beta * (x - m)) for x in a) / len(a)) / beta


def _beta(v, W: float, lam: float) -> float:
    """Inverse temperature λ / w_v; a zero-width placement (W = 0) is β = ∞ at finite v."""
    w = _w(v, W, lam)
    return math.inf if w == 0 else lam / w


def lambda_height_closed(c: Sequence[Fraction], W: float, lam: float) -> float:
    """½·log r + Σ_v M_{β_v}(log|c|_v),  β_v = λ / w_v.

    Each M_β is nondecreasing in β (power-mean inequality) and β_v increases with λ. For
    W(S) > 0 it runs from the mean (λ → 0; the means cancel by the product formula) to the
    max at finite places and to the quadratic mean at infinity (β → 2). For W(S) = 0,
    β_v = ∞ at finite places and 2 at infinity for every λ, so the λ-height is constant
    and equals euclidean_height.
    """
    return 0.5 * math.log(len(c)) + sum(
        power_mean_log([heights.log_abs(Fraction(x), v) for x in c], _beta(v, W, lam)) for v in _places(c))


def euclidean_height(c: Sequence[Fraction]) -> float:
    """Height with the Euclidean norm at infinity and max norms at primes: lim_{λ→∞} λ-height."""
    return 0.5 * math.log(sum(float(Fraction(x)) ** 2 for x in c)) + sum(
        max(heights.log_abs(Fraction(x), p) for x in c) for p in heights.places([Fraction(x) for x in c]))
