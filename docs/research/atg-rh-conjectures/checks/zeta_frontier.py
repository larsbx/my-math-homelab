"""C5 harness: statistics that RH/GRH alone do not settle.

* Gonek ratio  M(x) / (√x · (log log log x)^{5/4})  — C5 predicts it stays bounded.
* Chebyshev bias  share of x ≤ N with π(x;4,3) > π(x;4,1); Rubinstein–Sarnak (GRH + LI)
  give logarithmic density δ ≈ 0.9959.

Run: python3 zeta_frontier.py 1000000
"""
from __future__ import annotations

import math
import sys


def mobius(N: int) -> list[int]:
    mu, primes, comp = [1] * (N + 1), [], [False] * (N + 1)
    mu[0] = 0
    for i in range(2, N + 1):
        if not comp[i]:
            primes.append(i)
            mu[i] = -1
        for p in primes:
            if i * p > N:
                break
            comp[i * p] = True
            if i % p == 0:
                mu[i * p] = 0
                break
            mu[i * p] = -mu[i]
    return mu


def mertens(N: int) -> list[int]:
    M, s = [0] * (N + 1), 0
    for n, m in enumerate(mobius(N)):
        s += m
        M[n] = s
    return M


def gonek_ratio(M: list[int], x: int) -> float:
    return abs(M[x]) / (math.sqrt(x) * math.log(math.log(math.log(x))) ** 1.25)


def chebyshev_bias(N: int) -> tuple[float, float]:
    """(natural share, logarithmic share) of x ∈ [3, N] with π(x;4,3) > π(x;4,1)."""
    sieve = bytearray([1]) * (N + 1)
    sieve[:2] = b"\x00\x00"
    for p in range(2, math.isqrt(N) + 1):
        if sieve[p]:
            sieve[p * p::p] = bytearray(len(range(p * p, N + 1, p)))
    nat = 0
    logd = logtot = 0.0
    d = 0
    for x in range(3, N + 1):
        if sieve[x]:
            d += 1 if x % 4 == 3 else -1
        w = 1 / x
        logtot += w
        if d > 0:
            nat += 1
            logd += w
    return nat / (N - 2), logd / logtot


if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 10 ** 6
    M = mertens(N)
    xs = [10 ** k for k in range(3, int(math.log10(N)) + 1)]
    for x in xs:
        print(f"x = {x:>10}  M = {M[x]:>6}  M/√x = {M[x] / math.sqrt(x):+.4f}  Gonek = {gonek_ratio(M, x):.4f}")
    worst = max(range(10 ** 4, N + 1), key=lambda x: gonek_ratio(M, x))
    print(f"max Gonek ratio on [1e4, N]: {gonek_ratio(M, worst):.4f} at x = {worst}")
    nat, log_ = chebyshev_bias(N)
    print(f"Chebyshev bias 4;3 vs 4;1 up to N: natural {nat:.4f}, logarithmic {log_:.4f} (R–S: 0.9959)")
