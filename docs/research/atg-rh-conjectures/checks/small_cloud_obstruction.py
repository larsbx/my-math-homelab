"""Exact rational certificates for C2 cloud-projection obstructions.

The matrices and normalizations are those of C2Core.Replacement and
C2Core.Projection: inner = I tensor H, repl = (inner + P_mu)/2,
zigzag = inner P_mu inner, varE = sum_(i,j) d^2/N^2, and
energy = sum_(i,j) M_ij d^2/N. Fractions are exact throughout.

Two families are included. ``projection`` has a two-state base switching
with probability 1/Q and the complete cloud on Q ports. ``fixed_degree``
has a Q-regular reflecting base path, a degree-two reflecting cloud path,
and a matching-invariant integer witness. The latter detects growth of
the base coefficient with cloud size even while cloud degree stays two.

Canonical path loads certify *upper* bounds for every metric target;
the explicit real witnesses certify only *lower* bounds. Finite replay
does not replace a universal Lean proof of the parameterized family.
"""
from __future__ import annotations

import argparse
import copy
import json
from fractions import Fraction as F
from pathlib import Path
from typing import Any, Sequence

Matrix = tuple[tuple[F, ...], ...]


class InvalidCertificate(ValueError):
    """A claimed finite certificate failed an exact check."""


def require(condition: bool, message: str) -> None:
    if not condition:
        raise InvalidCertificate(message)


def rational(value: str | int | F) -> F:
    require(not isinstance(value, float), "floating point input is not an exact certificate")
    return F(value)


def encode_matrix(matrix: Matrix) -> list[list[str]]:
    return [[str(v) for v in row] for row in matrix]


def decode_matrix(matrix: Sequence[Sequence[str | int]]) -> Matrix:
    return tuple(tuple(rational(v) for v in row) for row in matrix)


def symm_stoch(matrix: Matrix) -> None:
    n = len(matrix)
    require(n > 0 and all(len(row) == n for row in matrix), "matrix must be nonempty and square")
    require(all(v >= 0 for row in matrix for v in row), "matrix has a negative entry")
    require(all(sum(row) == 1 for row in matrix), "matrix is not row stochastic")
    require(all(matrix[i][j] == matrix[j][i] for i in range(n) for j in range(n)),
            "matrix is not symmetric")


def var_e(witness: Sequence[F]) -> F:
    n = len(witness)
    require(n > 0, "empty witness")
    return sum(((x - y) ** 2 for x in witness for y in witness), F(0)) / (n * n)


def energy(matrix: Matrix, witness: Sequence[F]) -> F:
    n = len(matrix)
    require(n == len(witness) and n > 0, "witness dimension mismatch")
    return sum((matrix[i][j] * (witness[i] - witness[j]) ** 2
                for i in range(n) for j in range(n)), F(0)) / n


def multiply(left: Matrix, right: Matrix) -> Matrix:
    n = len(left)
    require(n == len(right), "product dimension mismatch")
    # Sparse row accumulation is still exact and includes every nonzero term.
    result = [[F(0) for _ in range(n)] for _ in range(n)]
    for i, row in enumerate(left):
        for k, a in enumerate(row):
            if a:
                for j, b in enumerate(right[k]):
                    if b:
                        result[i][j] += a * b
    return tuple(tuple(row) for row in result)


def path_adjacency(n: int, degree: int) -> tuple[tuple[int, ...], ...]:
    require(n >= 2 and degree >= 2, "reflecting paths need n, degree >= 2")
    result = [[0 for _ in range(n)] for _ in range(n)]
    for i in range(n):
        for j in (i - 1, i + 1):
            if 0 <= j < n:
                result[i][j] = 1
        result[i][i] = degree - sum(result[i])
    return tuple(tuple(row) for row in result)


def walk_matrix(adjacency: Sequence[Sequence[int]], degree: int) -> Matrix:
    require(degree > 0, "positive degree required")
    require(all(sum(row) == degree for row in adjacency), "adjacency is not regular")
    matrix = tuple(tuple(F(v, degree) for v in row) for row in adjacency)
    symm_stoch(matrix)
    return matrix


def path_routing(adjacency: Sequence[Sequence[int]], degree: int) -> dict[str, Any]:
    """Count length-weighted directed arc loads for all monotone path routes.

    The upper bound is K*degree/n, using Routing.hasBound_of_routing's
    normalization. A load is divided by that arc's integer multiplicity.
    """
    matrix = walk_matrix(adjacency, degree)
    n = len(matrix)
    loads = [[0 for _ in range(n)] for _ in range(n)]
    routes = []
    for i in range(n):
        for j in range(n):
            direction = 1 if i <= j else -1
            route = list(range(i, j + direction, direction))
            length = len(route) - 1
            require(route[0] == i and route[-1] == j, "bad route endpoints")
            for u, v in zip(route, route[1:]):
                require(adjacency[u][v] > 0, "route uses missing arc")
                loads[u][v] += length
            routes.append({"from": i, "to": j, "vertices": route})
    constant = max((F(loads[i][j], adjacency[i][j])
                    for i in range(n) for j in range(n) if adjacency[i][j]), default=F(0))
    require(all(F(loads[i][j]) <= constant * adjacency[i][j]
                for i in range(n) for j in range(n)), "routing load exceeds certificate")
    return {"degree": degree, "adjacency": [list(row) for row in adjacency],
            "routes": routes, "directed_loads": loads, "K": str(constant),
            "upper_all_metrics": str(constant * degree / n),
            "argument": "d(i,j)^2 <= route_length * sum(route step distances^2)"}


def products(base: Matrix, cloud: Matrix, matching: Sequence[int]) -> dict[str, Matrix]:
    symm_stoch(base)
    symm_stoch(cloud)
    n, q = len(base), len(cloud)
    size = n * q
    require(len(matching) == size and sorted(matching) == list(range(size)),
            "matching is not a permutation")
    require(all(matching[matching[p]] == p for p in range(size)),
            "matching is not involutive")
    for u in range(n):
        for v in range(n):
            count = sum(matching[u * q + a] // q == v for a in range(q))
            require(F(count) == q * base[u][v], "matching does not satisfy Realises")
    inner = tuple(tuple(cloud[p % q][r % q] if p // q == r // q else F(0)
                        for r in range(size)) for p in range(size))
    perm = tuple(tuple(F(matching[p] == r) for r in range(size)) for p in range(size))
    repl = tuple(tuple((inner[p][r] + perm[p][r]) / 2
                       for r in range(size)) for p in range(size))
    zigzag = multiply(multiply(inner, perm), inner)
    for matrix in (inner, perm, repl, zigzag):
        symm_stoch(matrix)
    return {"inner": inner, "perm": perm, "repl": repl, "zigzag": zigzag}


def projection_inputs(q: int) -> tuple[Matrix, Matrix, list[int], list[F]]:
    require(q >= 2, "projection family requires Q >= 2")
    base = ((F(q - 1, q), F(1, q)), (F(1, q), F(q - 1, q)))
    cloud = tuple(tuple(F(1, q) for _ in range(q)) for _ in range(q))
    matching = list(range(2 * q))
    matching[0], matching[q] = q, 0
    witness = [F(u) for u in range(2) for _ in range(q)]
    return base, cloud, matching, witness


def fixed_degree_inputs(n: int, q: int) -> tuple[Matrix, Matrix, list[int], list[F]]:
    require(n >= 2 and q >= 2, "fixed-degree family requires n, Q >= 2")
    base = walk_matrix(path_adjacency(n, q), q)
    cloud = walk_matrix(path_adjacency(q, 2), 2)
    matching = list(range(n * q))
    for u in range(n - 1):
        a, b = u * q + q - 1, (u + 1) * q
        matching[a], matching[b] = b, a
    witness = [F((q - 1) * u + a) for u in range(n) for a in range(q)]
    return base, cloud, matching, witness


def closed_values(family: str, n: int, q: int) -> dict[str, F]:
    if family == "projection":
        return {"variance": F(1, 2), "inner": F(0), "perm": F(1, q),
                "repl": F(1, 2 * q), "zigzag": F(1, q),
                "ratio_repl": F(q), "ratio_zigzag": F(q, 2)}
    require(family == "fixed_degree", "unknown family")
    variance = F((q - 1) ** 2 * (n * n - 1) + q * q - 1, 6)
    zigzag = F(2 * n * q - n - 2, n * q)
    return {"variance": variance, "inner": F(q - 1, q), "perm": F(0),
            "repl": F(q - 1, 2 * q), "zigzag": zigzag,
            "ratio_repl": F(q * ((q - 1) * n * n + 2), 3),
            "ratio_zigzag": variance / zigzag}


def make_certificate(family: str, n: int, q: int,
                     coefficient: F = F(1), additive: F = F(0)) -> dict[str, Any]:
    require(family in {"projection", "fixed_degree"}, "unknown family")
    if family == "projection":
        n = 2
        base, cloud, matching, witness = projection_inputs(q)
        kappa, beta = F(q, 2), F(1)
        upper = {"base": {"upper_all_metrics": str(kappa),
                           "argument": "pairMatrix: var=d^2/2 and energy=d^2/Q"},
                 "cloud": {"upper_all_metrics": "1",
                            "argument": "complete cloud: energy equals varE for every map"}}
    else:
        base, cloud, matching, witness = fixed_degree_inputs(n, q)
        kappa, beta = F(q * n * n), F(q * q)
        upper = {"base": path_routing(path_adjacency(n, q), q),
                 "cloud": path_routing(path_adjacency(q, 2), 2)}
        require(rational(upper["base"]["upper_all_metrics"]) <= kappa,
                "base upper certificate is too large")
        require(rational(upper["cloud"]["upper_all_metrics"]) <= beta,
                "cloud upper certificate is too large")
    matrices = products(base, cloud, matching)
    measured = {"variance": var_e(witness)}
    measured.update({name: energy(matrix, witness) for name, matrix in matrices.items()})
    measured.update({"ratio_repl": measured["variance"] / measured["repl"],
                     "ratio_zigzag": measured["variance"] / measured["zigzag"]})
    expected = closed_values(family, n, q)
    require(measured == expected, "independent pair/edge sums disagree with closed formulas")
    bound = coefficient * kappa + additive
    certificate = {
        "schema": "c2-small-cloud-obstruction-v1", "family": family, "n": n, "Q": q,
        "port_order": "u*Q+q", "base": encode_matrix(base), "cloud": encode_matrix(cloud),
        "matching": matching, "witness": [str(v) for v in witness],
        "products": {name: encode_matrix(matrix) for name, matrix in matrices.items()},
        "exact_values": {name: str(value) for name, value in measured.items()},
        "upper_certificates": upper, "kappa_input_upper": str(kappa),
        "beta_input_upper": str(beta),
        "candidate": {"coefficient": str(coefficient), "additive": str(additive),
                      "upper": str(bound),
                      "repl_refuted": measured["ratio_repl"] > bound,
                      "zigzag_refuted": measured["ratio_zigzag"] > bound},
        "scope": "exact finite rational replay; witness ratios are lower bounds only",
    }
    verify_certificate(certificate)
    return certificate


def verify_certificate(certificate: dict[str, Any]) -> None:
    """Recompute all data; reject structural and numerical certificate mutations."""
    require(certificate["schema"] == "c2-small-cloud-obstruction-v1", "unknown schema")
    family, n, q = certificate["family"], certificate["n"], certificate["Q"]
    require(isinstance(n, int) and isinstance(q, int) and n >= 2 and q >= 2,
            "invalid dimensions")
    base, cloud = decode_matrix(certificate["base"]), decode_matrix(certificate["cloud"])
    require((len(base), len(cloud)) == (n, q), "declared dimensions do not match matrices")
    matrices = products(base, cloud, certificate["matching"])
    for name, matrix in matrices.items():
        require(matrix == decode_matrix(certificate["products"][name]),
                f"stored {name} matrix disagrees with definition")
    witness = [rational(v) for v in certificate["witness"]]
    require(len(witness) == n * q, "witness dimension mismatch")
    expected = closed_values(family, n, q)
    measured = {"variance": var_e(witness)}
    measured.update({name: energy(matrix, witness) for name, matrix in matrices.items()})
    require(measured["repl"] > 0 and measured["zigzag"] > 0, "zero witness energy")
    measured.update({"ratio_repl": measured["variance"] / measured["repl"],
                     "ratio_zigzag": measured["variance"] / measured["zigzag"]})
    require(measured == expected, "witness fails parameterized closed formulas")
    require(measured == {key: rational(value) for key, value in certificate["exact_values"].items()},
            "stored exact values disagree with direct sums")
    if family == "projection":
        ref_base, ref_cloud, _, _ = projection_inputs(q)
        require(n == 2 and base == ref_base and cloud == ref_cloud, "wrong projection-family matrices")
        kappa, beta = F(q, 2), F(1)
        require(rational(certificate["upper_certificates"]["base"]["upper_all_metrics"]) == kappa,
                "wrong pair upper certificate")
        require(rational(certificate["upper_certificates"]["cloud"]["upper_all_metrics"]) == beta,
                "wrong complete-cloud upper certificate")
    else:
        require(family == "fixed_degree", "unknown family")
        require(base == walk_matrix(path_adjacency(n, q), q), "wrong reflecting base")
        require(cloud == walk_matrix(path_adjacency(q, 2), 2), "wrong reflecting cloud")
        for name, size, degree in (("base", n, q), ("cloud", q, 2)):
            require(certificate["upper_certificates"][name] == path_routing(path_adjacency(size, degree), degree),
                    f"{name} routing certificate mismatch")
        kappa, beta = F(q * n * n), F(q * q)
    require(rational(certificate["kappa_input_upper"]) == kappa, "wrong kappa")
    require(rational(certificate["beta_input_upper"]) == beta, "wrong beta")
    candidate = certificate["candidate"]
    bound = rational(candidate["coefficient"]) * kappa + rational(candidate["additive"])
    require(rational(candidate["upper"]) == bound, "wrong candidate upper value")
    for product in ("repl", "zigzag"):
        require(candidate[product + "_refuted"] == (measured["ratio_" + product] > bound),
                "wrong strict-refutation flag")


def adversarial_controls(certificate: dict[str, Any]) -> list[dict[str, str]]:
    mutations = []
    doubled = copy.deepcopy(certificate)
    doubled["products"]["repl"] = [[str(2 * rational(v)) for v in row]
                                     for row in doubled["products"]["repl"]]
    mutations.append(("removed replacement factor 1/2", doubled))
    wrong = copy.deepcopy(certificate)
    wrong["matching"] = list(range(certificate["n"] * certificate["Q"]))
    mutations.append(("identity matching violates Realises", wrong))
    nonstochastic = copy.deepcopy(certificate)
    nonstochastic["cloud"][0][0] = str(rational(nonstochastic["cloud"][0][0]) + 1)
    mutations.append(("nonstochastic cloud", nonstochastic))
    results = []
    for name, mutation in mutations:
        try:
            verify_certificate(mutation)
        except InvalidCertificate as error:
            results.append({"control": name, "result": "rejected", "reason": str(error)})
        else:
            raise InvalidCertificate(f"adversarial control was incorrectly accepted: {name}")
    return results


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--family", choices=["both", "projection", "fixed_degree"], default="both")
    parser.add_argument("--n", type=int, default=4, help="number of base path vertices")
    parser.add_argument("--q", type=int, default=8, help="cloud vertex count")
    parser.add_argument("--coefficient", type=F, default=F(1))
    parser.add_argument("--additive", type=F, default=F(0))
    parser.add_argument("--verify", type=Path, help="replay a previously generated JSON report")
    args = parser.parse_args()
    if args.verify:
        report = json.loads(args.verify.read_text())
        for certificate in report["certificates"]:
            verify_certificate(certificate)
        print(json.dumps({"verified": len(report["certificates"]), "arithmetic": "exact rational"}))
        return
    families = ["projection", "fixed_degree"] if args.family == "both" else [args.family]
    certificates = [make_certificate(family, args.n, args.q, args.coefficient, args.additive)
                    for family in families]
    print(json.dumps({"arithmetic": "exact rational", "certificates": certificates,
                      "adversarial_controls": [adversarial_controls(c) for c in certificates]}, indent=2))


if __name__ == "__main__":
    main()
