"""Exact checks behind the two cited facts in C2-NOTE.md (see CITED-FACTS-CHECK.md).

1. R5 §4.4, rectangle filling: every bound the argument uses is tight in the Euclidean
   rectangle model, so equality propagates. `rectangle_slacks` lists each bound's slack.
2. Caprace–Lytchak Thm 1.3 (Jung criterion): dim ≤ n iff rad ≤ √(n/2(n+1))·diam. A regular
   (n+1)-simplex violates it; the vertex set of a cube does not, which is why the cube must
   be filled before dimension can be read off.

Exact arithmetic throughout (Fraction); only squared distances occur.
"""
from __future__ import annotations

import itertools
from collections.abc import Sequence
from fractions import Fraction as F

Pt = Sequence[F]


def d2(p: Pt, q: Pt) -> F:
    return sum((F(x) - F(y)) ** 2 for x, y in zip(p, q, strict=True))


def mid(p: Pt, q: Pt) -> tuple[F, ...]:
    return tuple((F(x) + F(y)) / 2 for x, y in zip(p, q, strict=True))


def cn(z: Pt, x: Pt, y: Pt) -> F:
    """Slack of (4.3): d(z,x)² + d(z,y)² − 2d(z,m)² − ½d(x,y)², m the midpoint of xy."""
    return d2(z, x) + d2(z, y) - 2 * d2(z, mid(x, y)) - d2(x, y) / 2


def chord(z: Pt, x: Pt, y: Pt, s: F, target: Pt) -> F:
    """Slack of (4.4) at the point `target` = [x, y]_s: RHS − d(z, target)²."""
    return (1 - s) * d2(z, x) + s * d2(z, y) - s * (1 - s) * d2(x, y) - d2(z, target)


def quad_slack(q: Sequence[Pt]) -> F:
    """Slack of (4.5) for the cyclic quadrilateral A, B, C, D."""
    a, b, c, d = q
    return d2(a, b) + d2(b, c) + d2(c, d) + d2(d, a) - d2(a, c) - d2(b, d)


def rectangle_slacks(a: F, b: F, s: F, t: F) -> dict[str, F]:
    """Every inequality used in R5 §4.4, evaluated in the model rectangle (0,0),(a,0),(a,b),(0,b)."""
    A, B, C, D = (F(0), F(0)), (a, F(0)), (a, b), (F(0), b)
    m, Es, Fs, Ft = mid(A, C), (s * a, F(0)), (s * a, b), (t * a, b)
    return {
        "(4.5) equality": quad_slack((A, B, C, D)),
        "m is the midpoint of BD": d2(m, mid(B, D)),
        **{f"(4.3) on AC, z={n}": cn(z, A, C) for n, z in (("B", B), ("D", D))},
        **{f"(4.3) on BD, z={n}": cn(z, B, D) for n, z in (("A", A), ("C", C))},
        "(4.4) upper bound, d(Es,C)": chord(C, A, B, s, Es),
        "(4.4) upper bound, d(Es,D)": chord(D, A, B, s, Es),
        "(4.3) lower bound, d(Es,C) via AC": cn(Es, A, C),
        "(4.3) lower bound, d(Es,D) via BD": cn(Es, B, D),
        "(3.4) d(Es,Fs) <= b": b**2 - d2(Es, Fs),
        "(4.5) on A,Es,Fs,D": quad_slack((A, Es, Fs, D)),
        "(4.4) on DC from Es": chord(Es, D, C, t, Ft),
        "convex function vanishes": d2(Es, Ft) - a**2 * (t - s) ** 2 - b**2,
    }


def jung_sq(n: int) -> F:
    """Square of the n-dimensional Jung constant √(n / 2(n+1))."""
    return F(n, 2 * (n + 1))


def regular_simplex(k: int) -> list[tuple[F, ...]]:
    """The k-simplex spanned by the standard basis of Q^{k+1}."""
    return [tuple(F(int(i == j)) for j in range(k + 1)) for i in range(k + 1)]


def cube(k: int) -> list[tuple[F, ...]]:
    return [tuple(map(F, v)) for v in itertools.product((0, 1), repeat=k)]


def ratio_sq(pts: Sequence[Pt]) -> F:
    """(rad/diam)² with the centroid as centre; exact for the symmetric sets used here,
    whose circumcentre is the centroid."""
    c = tuple(sum(col) / len(pts) for col in zip(*pts, strict=True))
    return max(d2(c, p) for p in pts) / max(d2(p, q) for p in pts for q in pts)
