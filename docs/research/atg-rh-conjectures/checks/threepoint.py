"""C3 open part: a candidate for H and P_v on free tensors placed at three points.

Three points admit *point weights*: the Gromov products θ_x = (|xy| + |xz| − |yz|)/2 satisfy
θ_x + θ_y = |xy| = W({x, y}) and θ_x + θ_y + θ_z = ½·Per = W(S). (Four points in general
do not: W is not modular.) With them, Strassen's support functional rescaled to total
weight W(S),

    H_θ(T) = max_{P on supp T} Σ_i θ_i·H(P_i)            (P_i the i-th marginal),

is |θ|·log F^{θ/|θ|}(T) on free tensors (Christandl–Vrana–Zuiddam: quantum functionals equal
support functionals there), hence monotone under restriction, additive on ⊗ and soft_{W(I)}
on block sums on I. The adelic candidate adds the coefficients and, at infinity, the joint
entropy that raises every temperature by λ/2:

    P_p(T) = max_P [Σ θ_i H(P_i) + λ·𝔼_P log|T_e|_p],
    P_∞(T) = max_P [Σ θ_i H(P_i) + (λ/2)·H(P) + λ·𝔼_P log|T_e|].

Both reproduce the ⊗/⊕ recursion of adelic.tree_P exactly (tested), so they extend the
proved part of C3. Whether the preprint's P_v equals them on the W-tensor is the conjecture.
A tensor is a dict {(i, j, k): coefficient}; natural logs throughout.
"""
from __future__ import annotations

import itertools
import math
from collections.abc import Mapping, Sequence
from fractions import Fraction

import geometry
import heights

Index = tuple[int, int, int]
Tensor = Mapping[Index, Fraction]
H3 = math.log(3) - 2 / 3 * math.log(2)  # h(1/3): log asymptotic subrank of W


# ---- geometry ---------------------------------------------------------------------------
def _star(S: Sequence[Sequence[float]]) -> list[float]:
    """Gromov product at each point against the first two others: the only candidate weights."""
    d = lambda i, j: math.dist(S[i], S[j])  # noqa: E731
    return [(d(a, b) + d(a, c) - d(b, c)) / 2
            for a in range(len(S)) for b, c in [[i for i in range(len(S)) if i != a][:2]]]


def gromov(S: Sequence[Sequence[float]]) -> tuple[float, float, float]:
    assert len(S) == 3
    return tuple(_star(S))


def is_star_metric(S, tol: float = 1e-9) -> bool:
    """d(a, b) = θ_a + θ_b with θ ≥ 0: the wire prices of any quantum functional have this form."""
    th = _star(S)
    return min(th) >= -tol and all(abs(th[a] + th[b] - math.dist(S[a], S[b])) <= tol
                                   for a, b in itertools.combinations(range(len(S)), 2))


def four_point(S, tol: float = 1e-9) -> bool:
    """Buneman's four-point condition on every quadruple: the metric is a tree metric, i.e. a
    nonnegative sum of compatible (laminar) cut metrics. These are the wire metrics of laminar
    quantum functionals."""
    d = lambda i, j: math.dist(S[i], S[j])  # noqa: E731
    def ok(a, b, c, e):
        s = sorted((d(a, b) + d(c, e), d(a, c) + d(b, e), d(a, e) + d(b, c)))
        return s[2] - s[1] <= tol
    return all(ok(*q) for q in itertools.combinations(range(len(S)), 4))


def point_weights(S, tol: float = 1e-9) -> tuple[float, ...] | None:
    """θ with W(I) = Σ_{i∈I} θ_i for every I ⊆ S, |I| ≥ 2 (planar S), or None if there is none.

    These are exactly the weights a quantum functional F^{θ/W(S)} needs to be compatible
    with the flat law on S. They exist on every 3-point set and on no 4 distinct planar points.
    """
    th = _star(S)
    subsets = (I for k in range(2, len(S) + 1) for I in itertools.combinations(range(len(S)), k))
    ok = min(th) >= -tol and all(
        abs(geometry.half_perimeter([S[i] for i in I]) - sum(th[i] for i in I)) <= tol for I in subsets)
    return tuple(th) if ok else None


def width(S, I: Sequence[int]) -> float:
    """W(I) for |I| ≥ 2, as the sum of point weights."""
    th = gromov(S)
    return sum(th[i] for i in I)


# ---- tensors ----------------------------------------------------------------------------
def is_free(T: Tensor) -> bool:
    """Any two support elements differ in at least two coordinates."""
    s = [e for e, c in T.items() if c]
    return all(sum(a != b for a, b in zip(e, f)) >= 2 for i, e in enumerate(s) for f in s[i + 1:])


def ghz(r: int) -> dict[Index, Fraction]:
    return {(i, i, i): Fraction(1) for i in range(r)}


def wire(r: int, I: tuple[int, int]) -> dict[Index, Fraction]:
    return {tuple(i if k in I else 0 for k in range(3)): Fraction(1) for i in range(r)}


def w_tensor() -> dict[Index, Fraction]:
    return {(0, 0, 1): Fraction(1), (0, 1, 0): Fraction(1), (1, 0, 0): Fraction(1)}


def little_cw(q: int) -> dict[Index, Fraction]:
    return {e: Fraction(1) for i in range(1, q + 1) for e in ((0, i, i), (i, 0, i), (i, i, 0))}


def _explicit(tree) -> tuple[dict[Index, Fraction], tuple[int, int, int]]:
    kind = tree[0]
    if kind == "c":
        return {(0, 0, 0): Fraction(tree[1])}, (1, 1, 1)
    if kind == "prod":
        T, dims = {(0, 0, 0): Fraction(1)}, (1, 1, 1)
        for child in tree[1]:
            U, du = _explicit(child)
            T = {tuple(a * n + b for a, b, n in zip(e, f, du)): x * y for e, x in T.items() for f, y in U.items()}
            dims = tuple(a * b for a, b in zip(dims, du))
        return T, dims
    I, T, off = tree[1], {}, (0, 0, 0)
    for child in tree[2]:
        U, du = _explicit(child)
        assert all(du[k] == 1 for k in range(3) if k not in I), "children of a sum on I live on I"
        T |= {tuple(a + o for a, o in zip(e, off)): x for e, x in U.items()}
        off = tuple(o + (n if k in I else 0) for k, (o, n) in enumerate(zip(off, du)))
    return T, tuple(max(o, 1) for o in off)


def explicit(tree) -> dict[Index, Fraction]:
    """Tree ("c", x) | ("prod", [..]) | ("sum", I, [..]) → its tensor (block sums on I)."""
    return _explicit(tree)[0]


def to_adelic(tree, S):
    """The same tree in adelic.py's format, with each sum on I labelled by W(I)."""
    kind = tree[0]
    if kind == "c":
        return tree
    if kind == "prod":
        return ("prod", [to_adelic(t, S) for t in tree[1]])
    return ("sum", width(S, tree[1]), [to_adelic(t, S) for t in tree[2]])


# ---- the variational functional ---------------------------------------------------------
def _entropy(p: Sequence[float]) -> float:
    return -sum(x * math.log(x) for x in p if x > 0)


def _objective(supp, P, th, a, g) -> float:
    marg = [{} for _ in range(3)]
    for e, p in zip(supp, P):
        for i in range(3):
            marg[i][e[i]] = marg[i].get(e[i], 0.0) + p
    return (sum(t * _entropy(m.values()) for t, m in zip(th, marg)) + a * _entropy(P)
            + sum(p * x for p, x in zip(P, g)))


def _lse(xs) -> float:
    m = max(xs)
    return m + math.log(sum(math.exp(x - m) for x in xs))


def maximise(T: Tensor, th, a: float = 0.0, g: Sequence[float] | None = None,
             iters: int = 200_000, gap: float = 1e-9) -> tuple[float, list[float]]:
    """max over P on supp T of Σθ_i H(P_i) + a·H(P) + 𝔼_P g, by mirror ascent (concave).

    Iterates on log P, so mass may decay to e^{-10⁴} without underflow. Stops once the
    Frank–Wolfe gap max_e ∇_e − ⟨∇, P⟩, an upper bound on f* − f(P), is below
    gap·(1 + max|g|); raises if that certificate is not reached.
    """
    supp = [e for e, c in T.items() if c]
    if not is_free(T):
        raise ValueError("support functionals are basis-independent only on free tensors")
    g = list(g) if g is not None else [0.0] * len(supp)
    eta = 1.0 / (sum(th) + a + 1e-300)
    lp = [-math.log(len(supp))] * len(supp)
    tol = gap * (1 + max(map(abs, g)))
    for _ in range(iters):
        lm = [{k: _lse([x for e, x in zip(supp, lp) if e[i] == k]) for k in {e[i] for e in supp}}
              for i in range(3)]
        grad = [-sum(t * lm[i][e[i]] for i, t in enumerate(th)) - a * x + y for e, x, y in zip(supp, lp, g)]
        if max(grad) - sum(math.exp(x) * d for x, d in zip(lp, grad)) < tol:
            break
        new = [x + eta * d for x, d in zip(lp, grad)]
        z = _lse(new)
        lp = [x - z for x in new]
    else:
        raise RuntimeError("mirror ascent did not certify the maximum")
    P = [math.exp(x) for x in lp]
    return _objective(supp, P, th, a, g), P


def support_H(T: Tensor, S) -> float:
    return maximise(T, gromov(S))[0]


def model_P(T: Tensor, S, v, lam: float) -> float:
    g = [lam * heights.log_abs(Fraction(c), v) for c in T.values() if c]
    return maximise(T, gromov(S), lam / 2 if v == "inf" else 0.0, g)[0]


def model_lambda_height(T: Tensor, S, lam: float) -> float:
    H = support_H(T, S)
    places = ["inf", *heights.places([Fraction(c) for c in T.values() if c])]
    return sum(model_P(T, S, v, lam) - H for v in places) / lam


# ---- what the rules of thm:Aprices prove for the W-tensor -------------------------------
def w_bounds_H(S) -> tuple[float, float]:
    """Proved for H from item 1. Lower: W^{⊗n} restricts to GHZ of rate h(1/3) (asymptotic
    subrank; a degeneration of order e costs only log(e+1)), or one functional at a point
    gives a rank-2 wire. Upper: border rank 2, by the same transfer."""
    th = gromov(S)
    lo = max(sum(th) * H3, *(width(S, I) * math.log(2) for I in ((0, 1), (1, 2), (0, 2))))
    return lo, sum(th) * math.log(2)


def w_bounds_P(S, v, lam: float) -> tuple[float, float]:
    """Proved for P_v from item 2 and 3. Lower: the coordinate functional at one point (norm 1
    at every place) leaves a rank-2 wire, at temperature w_v = W + λ/2 at infinity. Upper:
    P_v ≤ H + λ·log F_v with F_∞ = √3, F_p = 1, and H ≤ W(S)·log 2."""
    dt = lam / 2 if v == "inf" else 0.0
    lo = max((width(S, I) + dt) * math.log(2) for I in ((0, 1), (1, 2), (0, 2)))
    return lo, w_bounds_H(S)[1] + (lam * 0.5 * math.log(3) if v == "inf" else 0.0)
