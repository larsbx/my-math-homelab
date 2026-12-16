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


# ---- beyond weighted GHZ tensors ----------------------------------------------------------
# (1) Matrices on a wire of length W. Local maps with ‖g‖_v ≤ 1 and ‖g⁻¹‖_v ≤ 1 cannot
# change P_v (item 2 applied both ways): GL(O_v) at p, unitary groups at ∞. Smith normal form
# and the SVD therefore make M v-isometric to the weighted wire on its local singular values
# σ^(v), so P_v(M) = soft_{w_v}(λ·log σ^(v)) and H(M) = W·log rank M.

Matrix = Sequence[Sequence[Fraction]]


def _echelon_pivots(M: Matrix) -> list[Fraction]:
    A = [[Fraction(x) for x in row] for row in M]
    piv, col = [], 0
    for r in range(len(A)):
        while col < (len(A[0]) if A else 0):
            k = next((i for i in range(r, len(A)) if A[i][col]), None)
            if k is not None:
                break
            col += 1
        else:
            break
        A[r], A[k] = A[k], A[r]
        for i in range(r + 1, len(A)):
            f = A[i][col] / A[r][col]
            A[i] = [a - f * b for a, b in zip(A[i], A[r])]
        piv.append(A[r][col])
        col += 1
    return piv


def rank(M: Matrix) -> int:
    return len(_echelon_pivots(M))


def p_adic_elementary_valuations(M: Matrix, p: int) -> list[int]:
    """v_p of the Smith invariants: pivot on a least-valuation entry; every row and column
    operation used has v_p(multiplier) ≥ 0, i.e. lies in GL(Z_(p))."""
    A = [[Fraction(x) for x in row] for row in M]
    vals = []
    while A and A[0]:
        nz = [(heights.vp(a, p), i, j) for i, row in enumerate(A) for j, a in enumerate(row) if a]
        if not nz:
            break
        v, i, j = min(nz)
        a = A[i][j]
        rest_rows = [row for k, row in enumerate(A) if k != i]
        reduced = [[x - (row[j] / a) * y for x, y in zip(row, A[i])] for row in rest_rows]
        A = [[x for k, x in enumerate(row) if k != j] for row in reduced]
        vals.append(v)
    return vals


def _jacobi_eigenvalues(S: list[list[float]], sweeps: int = 100) -> list[float]:
    A = [row[:] for row in S]
    n = len(A)
    for _ in range(sweeps):
        off = sum(A[i][j] ** 2 for i in range(n) for j in range(n) if i != j)
        if off < 1e-30:
            break
        for p in range(n):
            for q in range(p + 1, n):
                if abs(A[p][q]) < 1e-300:
                    continue
                th = 0.5 * math.atan2(2 * A[p][q], A[q][q] - A[p][p])
                c, s = math.cos(th), math.sin(th)
                for k in range(n):
                    akp, akq = A[k][p], A[k][q]
                    A[k][p], A[k][q] = c * akp - s * akq, s * akp + c * akq
                for k in range(n):
                    apk, aqk = A[p][k], A[q][k]
                    A[p][k], A[q][k] = c * apk - s * aqk, s * apk + c * aqk
    return [A[i][i] for i in range(n)]


def local_log_singular_values(M: Matrix, v) -> list[float]:
    """log σ_i^(v) for the rank-many nonzero local singular values of M."""
    r = rank(M)
    if v != "inf":
        return [-e * math.log(v) for e in p_adic_elementary_valuations(M, v)]
    G = [[float(sum(Fraction(M[k][i]) * Fraction(M[k][j]) for k in range(len(M))))
          for j in range(len(M[0]))] for i in range(len(M[0]))]
    eig = sorted(_jacobi_eigenvalues(G), reverse=True)[:r]
    return [0.5 * math.log(e) for e in eig]


def _minors(M: Matrix, k: int) -> list[Fraction]:
    from itertools import combinations
    def det(A):
        piv = _echelon_pivots(A)
        if len(piv) < len(A):
            return Fraction(0)
        # sign-free determinant up to ±: |det| = |∏ pivots| (row swaps only flip sign)
        return abs(math.prod(piv, start=Fraction(1)))
    return [d for rows in combinations(range(len(M)), k) for cols in combinations(range(len(M[0])), k)
            if (d := det([[M[i][j] for j in cols] for i in rows]))]


def matrix_places(M: Matrix) -> list:
    """∞ and every prime where some local singular value is not a unit: primes of the entries
    and primes of the maximal nonzero minors (a unimodular-at-p matrix has all σ_p = 1)."""
    r = rank(M)
    nums = [Fraction(x) for row in M for x in row if x] + _minors(M, r)
    return ["inf", *heights.places(nums)]


def matrix_H(M: Matrix, W: float) -> float:
    return W * math.log(rank(M))


def matrix_P(M: Matrix, v, W: float, lam: float) -> float:
    return soft(_w(v, W, lam), [lam * a for a in local_log_singular_values(M, v)])


def log_F(M: Matrix, v) -> float:
    xs = [Fraction(x) for row in M for x in row if x]
    if v == "inf":
        return 0.5 * math.log(sum(float(x) ** 2 for x in xs))
    return max(heights.log_abs(x, v) for x in xs)


def matrix_lambda_height(M: Matrix, W: float, lam: float) -> float:
    return sum(matrix_P(M, v, W, lam) - matrix_H(M, W) for v in matrix_places(M)) / lam


def frobenius_height(M: Matrix) -> float:
    """h_F(M) = Σ_v log F_v(M): the λ → ∞ limit."""
    return sum(log_F(M, v) for v in matrix_places(M))


def entries_height(xs: Sequence[Fraction]) -> float:
    return frobenius_height([list(xs)])


def plucker_height(M: Matrix) -> float:
    """Height of ∧^r M (r = rank) with Euclidean norm at ∞: λ → 0 gives ½·log r + this / r."""
    return entries_height(_minors(M, rank(M)))


# (2) Tensors built from scalars by ⊗ and ⊕. Trees: ("c", x) | ("prod", [T…]) |
# ("sum", W, [T…]) — a direct sum on a point set of width W > 0. P_v is additive on "prod"
# and combines "sum" by soft_{W} (finite v) or soft_{W+λ/2} (∞); H likewise with soft_W.


def tree_P(T, v, lam: float) -> float:
    kind = T[0]
    if kind == "c":
        return lam * heights.log_abs(Fraction(T[1]), v)
    if kind == "prod":
        return sum(tree_P(t, v, lam) for t in T[1])
    return soft(_w(v, T[1], lam), [tree_P(t, v, lam) for t in T[2]])


def tree_H(T) -> float:
    kind = T[0]
    if kind == "c":
        return 0.0
    if kind == "prod":
        return sum(tree_H(t) for t in T[1])
    return soft(T[1], [tree_H(t) for t in T[2]])


def entries(T) -> list[Fraction]:
    """Nonzero entries: leaf products, one per position (direct sums use disjoint blocks)."""
    kind = T[0]
    if kind == "c":
        return [Fraction(T[1])]
    if kind == "prod":
        out = [Fraction(1)]
        for t in T[1]:
            out = [a * b for a in out for b in entries(t)]
        return out
    return [e for t in T[2] for e in entries(t)]


def gibbs(T) -> list[float]:
    """λ = 0 Gibbs measure on entries: at a sum, softmax(H(child)/W); product measure at ⊗."""
    kind = T[0]
    if kind == "c":
        return [1.0]
    if kind == "prod":
        out = [1.0]
        for t in T[1]:
            out = [a * b for a in out for b in gibbs(t)]
        return out
    hs = [tree_H(t) / T[1] for t in T[2]]
    m = max(hs)
    z = sum(math.exp(h - m) for h in hs)
    return [math.exp(h - m) / z * g for t, h in zip(T[2], hs) for g in gibbs(t)]


def gibbs_entropy(T) -> float:
    return -sum(p * math.log(p) for p in gibbs(T) if p > 0)


def _tree_places(T) -> list:
    return ["inf", *heights.places(entries(T))]


def tree_lambda_height(T, lam: float) -> float:
    H = tree_H(T)
    return sum(tree_P(T, v, lam) - H for v in _tree_places(T)) / lam


def tree_gap_sum(T, lam: float) -> float:
    """Σ_v n_v (H + λ·log F_v − P_v); zero at every place where all entries are units."""
    H, xs = tree_H(T), entries(T)
    return sum(H + lam * log_F([xs], v) - tree_P(T, v, lam) for v in _tree_places(T))
