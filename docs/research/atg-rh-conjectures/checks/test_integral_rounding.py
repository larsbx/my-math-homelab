"""Exact controls for RoundingUpper and the actual fixed-degree rounded family.

This is finite rational evidence for the literal definitions, independent of
Lean's parameterized proof.  In particular, the first negative control shows
why the existing support condition alone cannot justify an upper comparison.
"""
from fractions import Fraction as F

import pytest

from fixed_calculus_obstruction import cesaro_matrix, lazy_matrix
from small_cloud_obstruction import (
    InvalidCertificate, energy, fixed_degree_inputs, path_adjacency, products,
    require, symm_stoch, var_e, walk_matrix,
)


def literal_round(matrix, degree):
    """The repository's off-diagonal ceilings and loop padding, exactly."""
    symm_stoch(matrix)
    require(isinstance(degree, int) and not isinstance(degree, bool) and degree > 0,
            "rounded degree must be a positive integer")
    support = max(sum(value != 0 for value in row) for row in matrix)
    require(degree >= 2 * support, "insufficient support room")
    arcs = [[0 for _ in matrix] for _ in matrix]
    for u, row in enumerate(matrix):
        for v, value in enumerate(row):
            if u != v:
                scaled = degree * value / 2
                arcs[u][v] = -(-scaled.numerator // scaled.denominator)
        arcs[u][u] = degree - sum(arcs[u])
    require(all(value >= 0 for row in arcs for value in row), "negative loop padding")
    return walk_matrix(arcs, degree)


def integral_round(matrix, denominator, degree):
    require(isinstance(denominator, int) and not isinstance(denominator, bool)
            and denominator > 0, "denominator must be a positive integer")
    require(all((denominator * value).denominator == 1 for row in matrix for value in row),
            "claimed denominator does not clear every entry")
    require(degree >= 2 * denominator, "rounded degree is below twice the denominator")
    return literal_round(matrix, degree)


def test_support_room_alone_can_increase_energy():
    matrix = ((F(9, 10), F(1, 10)), (F(1, 10), F(9, 10)))
    witness = (F(0), F(1))
    rounded = literal_round(matrix, 4)  # 4 = 2 * row support, but 4 < 2 * denominator.
    assert energy(matrix, witness) == F(1, 10)
    assert energy(rounded, witness) == F(1, 4)


def test_false_denominator_and_inadequate_degree_are_rejected():
    matrix = ((F(9, 10), F(1, 10)), (F(1, 10), F(9, 10)))
    with pytest.raises(InvalidCertificate, match="does not clear"):
        integral_round(matrix, 2, 4)
    with pytest.raises(InvalidCertificate, match="below twice"):
        integral_round(matrix, 10, 4)


@pytest.mark.parametrize("base_degree,length,extra_degree", [(2, 1, 0), (3, 2, 0), (3, 2, 1)])
def test_cesaro_denominator_controls_both_energy_directions(base_degree, length, extra_degree):
    graph = walk_matrix(path_adjacency(3, base_degree), base_degree)
    matrix = cesaro_matrix(lazy_matrix(graph), length)
    denominator = length * (2 * base_degree) ** length
    rounded = integral_round(matrix, denominator, 2 * denominator + extra_degree)
    witness = (F(0), F(2), F(5))
    original_energy, rounded_energy = energy(matrix, witness), energy(rounded, witness)
    assert original_energy / 2 <= rounded_energy <= original_energy
    if extra_degree == 0:
        assert rounded_energy == original_energy / 2


def fixed_degree_rounding_values():
    """Recompute the room-boundary example; omit dense matrices from the returned report."""
    n, q, length = 2, 256, 2
    base, cloud, matching, witness = fixed_degree_inputs(n, q)
    raw = products(base, cloud, matching)
    denominator = length * 8 ** length
    assert q == 2 * denominator
    variance = var_e(witness)
    assert variance == F((q - 1) ** 2 * (n * n - 1) + q * q - 1, 6)
    candidate = F(q * n * n + 100)
    result = {
        "n": n, "Q": q, "cloud_degree": 2, "raw_degree": 4,
        "length": length, "cesaro_denominator": denominator, "rounded_degree": q,
        "kappa_input_upper": str(F(q * n * n)), "beta_input_upper": str(F(q * q)),
        "candidate_upper": str(candidate), "variance": str(variance), "products": {},
        "scope": "exact finite replay; general input upper bounds and parameterized obstruction are Lean theorems",
    }
    for name, divisor in (("repl", 6), ("zigzag", 48)):
        assert all((4 * value).denominator == 1 for row in raw[name] for value in row)
        matrix = cesaro_matrix(lazy_matrix(raw[name]), length)
        rounded = integral_round(matrix, denominator, q)
        before, after = energy(matrix, witness), energy(rounded, witness)
        assert 0 < after == before / 2
        assert before <= F(length * length, 2) * energy(raw[name], witness)
        conservative_lower = F(q * ((q - 1) * n * n + 2), divisor)
        assert candidate < conservative_lower <= variance / after
        result["products"][name] = {
            "post_calculus_energy": str(before), "rounded_energy": str(after),
            "rounded_ratio_lower": str(variance / after),
            "conservative_formal_lower": str(conservative_lower), "candidate_refuted": True,
        }
    return result


def test_fixed_degree_obstruction_survives_actual_preparation():
    values = fixed_degree_rounding_values()
    assert values["kappa_input_upper"] == "1024"
    assert values["beta_input_upper"] == "65536"
    assert values["candidate_upper"] == "1124"
