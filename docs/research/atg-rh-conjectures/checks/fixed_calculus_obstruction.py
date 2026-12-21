"""Exact witnesses for fixed-length post-product calculus and tensor periodicity.

This extends small_cloud_obstruction.py using the same literal definitions.
Input Poincare upper bounds are certified separately from witness lower ratios.
The parameterized no-uniform-C statement belongs to Lean; these certificates
independently replay finite matrix powers and detect normalization mistakes.
"""
from __future__ import annotations

import argparse
import copy
import json
from fractions import Fraction as F
from pathlib import Path
from typing import Any

from small_cloud_obstruction import (
    InvalidCertificate, Matrix, decode_matrix, encode_matrix, energy, multiply,
    products, projection_inputs, rational, require, symm_stoch, var_e,
)


def lazy_matrix(matrix: Matrix) -> Matrix:
    return tuple(tuple((value + F(i == j)) / 2 for j, value in enumerate(row))
                 for i, row in enumerate(matrix))


def cesaro_matrix(matrix: Matrix, length: int) -> Matrix:
    require(isinstance(length, int) and not isinstance(length, bool) and length > 0,
            "Cesaro length must be a positive integer")
    symm_stoch(matrix)
    size = len(matrix)
    power = tuple(tuple(F(i == j) for j in range(size)) for i in range(size))
    total = [[F(0) for _ in range(size)] for _ in range(size)]
    for _ in range(length):
        power = multiply(power, matrix)
        for i in range(size):
            for j in range(size):
                total[i][j] += power[i][j]
    result = tuple(tuple(value / length for value in row) for row in total)
    symm_stoch(result)
    return result


def tensor_matrix(left: Matrix, right: Matrix) -> Matrix:
    symm_stoch(left)
    symm_stoch(right)
    n, q = len(left), len(right)
    result = tuple(tuple(left[i // q][j // q] * right[i % q][j % q]
                         for j in range(n * q)) for i in range(n * q))
    symm_stoch(result)
    return result


def slow_inputs(q: int, beta: int) -> tuple[Matrix, Matrix, list[int], list[F]]:
    require(isinstance(q, int) and not isinstance(q, bool) and q >= 2,
            "cloud size must be an integer at least two")
    require(isinstance(beta, int) and not isinstance(beta, bool) and beta >= 1,
            "cloud bound must be a positive integer")
    base, _, matching, _ = projection_inputs(q)
    p = F(1, beta)
    cloud = tuple(tuple((1 - p) * F(i == j) + p / q for j in range(q))
                  for i in range(q))
    witness = [F(0) if a == 0 else F(2 * u - 1) for u in range(2) for a in range(q)]
    return base, cloud, matching, witness


def make_slow_certificate(q: int = 8, beta: int = 4, length: int = 4,
                          coefficient: F = F(1), additive: F = F(4)) -> dict[str, Any]:
    base, cloud, matching, witness = slow_inputs(q, beta)
    matrices = products(base, cloud, matching)
    post = {name: cesaro_matrix(lazy_matrix(matrices[name]), length)
            for name in ("repl", "zigzag")}
    variance = var_e(witness)
    candidate = coefficient * F(q, 2) + additive
    record: dict[str, Any] = {
        "schema": "c2-fixed-calculus-v1", "Q": q, "beta": beta, "length": length,
        "base": encode_matrix(base), "cloud": encode_matrix(cloud),
        "matching": matching, "witness": [str(x) for x in witness],
        "products": {name: encode_matrix(matrix) for name, matrix in matrices.items()},
        "post_calculus": {name: encode_matrix(matrix) for name, matrix in post.items()},
        "kappa_input_upper": str(F(q, 2)), "beta_input_upper": str(beta),
        "upper_certificate_arguments": {
            "base": "pairMatrix: variance=d^2/2, energy=d^2/Q for every map",
            "cloud": "slowCloudMatrix: energy=variance/beta for every map",
        },
        "variance": str(variance),
        "candidate": {"coefficient": str(coefficient), "additive": str(additive),
                      "upper": str(candidate)},
        "observations": {},
        "scope": "exact finite rational replay; post-calculus matrices are not rounded",
    }
    for name in post:
        raw_energy, post_energy = energy(matrices[name], witness), energy(post[name], witness)
        record["observations"][name] = {
            "raw_energy": str(raw_energy), "raw_ratio_lower": str(variance / raw_energy),
            "post_energy": str(post_energy), "post_ratio_lower": str(variance / post_energy),
            "generic_energy_factor": str(F(length * length, 2)),
            "candidate_refuted": variance > candidate * post_energy,
        }
    verify_slow_certificate(record)
    return record


def verify_slow_certificate(record: dict[str, Any]) -> None:
    require(record["schema"] == "c2-fixed-calculus-v1", "unknown certificate schema")
    q, beta, length = record["Q"], record["beta"], record["length"]
    base, cloud, matching, witness = slow_inputs(q, beta)
    require(decode_matrix(record["base"]) == base, "base differs from certified family")
    require(decode_matrix(record["cloud"]) == cloud, "cloud differs from certified family")
    require(record["matching"] == matching, "wrong realizing matching")
    require([rational(v) for v in record["witness"]] == witness, "wrong matching-invariant witness")
    require(rational(record["kappa_input_upper"]) == F(q, 2), "wrong base upper certificate")
    require(rational(record["beta_input_upper"]) == beta, "wrong cloud upper certificate")
    matrices = products(base, cloud, matching)
    for name, matrix in matrices.items():
        require(decode_matrix(record["products"][name]) == matrix, "wrong raw product matrix")
    variance = var_e(witness)
    require(variance == F(2 * (q - 1), q) == rational(record["variance"]),
            "wrong variance normalization")
    p = F(1, beta)
    # Closed forms are independent of the matrix-power computation below.
    require(energy(matrices["repl"], witness) == p * (q - 1) / (q * q),
            "replacement energy disagrees with closed form")
    require(energy(matrices["zigzag"], witness) ==
            2 * p * (q - 1) * (2 * q + p * (q - 2)) / (q ** 3),
            "zigzag energy disagrees with closed form")
    candidate = record["candidate"]
    candidate_upper = rational(candidate["coefficient"]) * F(q, 2) + rational(candidate["additive"])
    require(rational(candidate["upper"]) == candidate_upper, "wrong candidate upper value")
    for name in ("repl", "zigzag"):
        expected = cesaro_matrix(lazy_matrix(matrices[name]), length)
        actual = decode_matrix(record["post_calculus"][name])
        require(actual == expected, "post-calculus matrix does not equal the declared lazy power average")
        raw_energy, post_energy = energy(matrices[name], witness), energy(actual, witness)
        require(raw_energy > 0 and post_energy > 0, "witness energy is not positive")
        factor = F(length * length, 2)
        require(post_energy <= factor * raw_energy, "general metric energy estimate failed")
        expected_observation = {
            "raw_energy": str(raw_energy), "raw_ratio_lower": str(variance / raw_energy),
            "post_energy": str(post_energy), "post_ratio_lower": str(variance / post_energy),
            "generic_energy_factor": str(factor),
            "candidate_refuted": variance > candidate_upper * post_energy,
        }
        require(record["observations"][name] == expected_observation,
                "stored energy, lower bound, or strict-refutation flag is wrong")


def tensor_periodicity_certificate() -> dict[str, Any]:
    swap = ((F(0), F(1)), (F(1), F(0)))
    raw = tensor_matrix(swap, swap)
    lazy = tensor_matrix(lazy_matrix(swap), lazy_matrix(swap))
    witness = [F(0), F(1), F(1), F(0)]
    require(var_e(witness) == F(1, 2) and energy(raw, witness) == 0,
            "raw tensor counterexample failed")
    require(lazy == tuple(tuple(F(1, 4) for _ in range(4)) for _ in range(4)),
            "lazy tensor is not the complete matrix")
    return {
        "input": encode_matrix(swap), "input_one_map_upper": "1/2",
        "raw_tensor": encode_matrix(raw), "lazy_tensor": encode_matrix(lazy),
        "witness": [str(x) for x in witness], "variance": "1/2",
        "raw_energy": "0", "lazy_energy": str(energy(lazy, witness)),
        "lazy_all_metric_upper": "1",
        "scope": "raw tensor has no finite one-map bound; lazy tensor is exactly J/4",
    }


def verify_report(report: dict[str, Any]) -> None:
    require(report["schema"] == "c2-product-calculus-report-v1", "unknown report schema")
    for record in report["slow_cloud_certificates"]:
        verify_slow_certificate(record)
    require(report["tensor_periodicity"] == tensor_periodicity_certificate(),
            "tensor periodicity certificate mismatch")


def negative_controls(record: dict[str, Any]) -> list[dict[str, str]]:
    cases = []
    wrong_length = copy.deepcopy(record)
    wrong_length["length"] += 1
    cases.append(("altered length without recomputing powers", wrong_length))
    wrong_beta = copy.deepcopy(record)
    wrong_beta["beta_input_upper"] = str(record["beta"] - 1)
    cases.append(("understated cloud upper certificate", wrong_beta))
    omitted_lazy = copy.deepcopy(record)
    omitted_lazy["post_calculus"]["repl"] = encode_matrix(
        cesaro_matrix(decode_matrix(record["products"]["repl"]), record["length"]))
    cases.append(("omitted lazification", omitted_lazy))
    wrong_flag = copy.deepcopy(record)
    wrong_flag["observations"]["zigzag"]["candidate_refuted"] = not \
        wrong_flag["observations"]["zigzag"]["candidate_refuted"]
    cases.append(("inverted strict-refutation flag", wrong_flag))
    result = []
    for name, mutation in cases:
        try:
            verify_slow_certificate(mutation)
        except InvalidCertificate as error:
            result.append({"control": name, "result": "rejected", "reason": str(error)})
        else:
            raise InvalidCertificate(f"negative control was accepted: {name}")
    return result


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verify", type=Path)
    parser.add_argument("--q", type=int, default=8)
    parser.add_argument("--beta", type=int, default=4)
    parser.add_argument("--length", type=int, default=4)
    args = parser.parse_args()
    if args.verify:
        verify_report(json.loads(args.verify.read_text()))
        print(json.dumps({"verified": True, "arithmetic": "exact rational"}))
        return
    certificate = make_slow_certificate(args.q, args.beta, args.length)
    report = {"schema": "c2-product-calculus-report-v1", "arithmetic": "exact rational",
              "slow_cloud_certificates": [certificate],
              "tensor_periodicity": tensor_periodicity_certificate(),
              "negative_controls": negative_controls(certificate)}
    verify_report(report)
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
