"""Exact counterexample replay and adversarial controls for the C2 product gap."""
from __future__ import annotations

import copy
from fractions import Fraction as F

import pytest

import small_cloud_obstruction as obstruction


@pytest.mark.parametrize("q", [2, 3, 5, 8])
def test_complete_cloud_projection_preserves_or_doubles_ratio(q):
    certificate = obstruction.make_certificate("projection", 2, q)
    values = certificate["exact_values"]
    assert F(values["ratio_zigzag"]) == F(q, 2)
    assert F(values["ratio_repl"]) == q
    assert F(certificate["beta_input_upper"]) == 1
    assert all(row["result"] == "rejected" for row in obstruction.adversarial_controls(certificate))


@pytest.mark.parametrize("n,q", [(2, 2), (3, 2), (2, 3), (4, 5), (5, 8)])
def test_fixed_degree_integer_witness_and_routing(n, q):
    certificate = obstruction.make_certificate("fixed_degree", n, q)
    values = certificate["exact_values"]
    assert F(values["perm"]) == 0
    assert F(values["repl"]) == F(q - 1, 2 * q)
    assert F(values["zigzag"]) == F(2 * n * q - n - 2, n * q)
    assert F(values["ratio_repl"]) == F(q * ((q - 1) * n * n + 2), 3)
    upper = certificate["upper_certificates"]
    assert upper["cloud"]["degree"] == 2
    assert F(upper["base"]["upper_all_metrics"]) == F(q, 2) * (n * n // 4)
    assert F(upper["cloud"]["upper_all_metrics"]) == q * q // 4
    for r in range(1, n):
        assert upper["base"]["directed_loads"][r - 1][r] == F(n * r * (n - r), 2)
    assert all(row["result"] == "rejected" for row in obstruction.adversarial_controls(certificate))


def test_additive_term_defeated_with_fixed_cloud_and_growing_base():
    small = obstruction.make_certificate("fixed_degree", 2, 8, F(1), F(100))
    large = obstruction.make_certificate("fixed_degree", 8, 8, F(1), F(100))
    assert small["beta_input_upper"] == large["beta_input_upper"] == "64"
    assert not small["candidate"]["repl_refuted"]
    assert large["candidate"]["repl_refuted"]


def test_strict_threshold_equality_is_not_a_counterexample():
    certificate = obstruction.make_certificate("projection", 2, 6, F(1), F(3))
    assert certificate["candidate"]["upper"] == "6"
    assert not certificate["candidate"]["repl_refuted"]
    assert not certificate["candidate"]["zigzag_refuted"]


def test_corrupt_lower_bound_and_routing_are_rejected():
    original = obstruction.make_certificate("fixed_degree", 3, 4)
    for modify in (
        lambda c: c["exact_values"].update(ratio_repl="99999"),
        lambda c: c["upper_certificates"]["base"].update(K="0"),
        lambda c: c["upper_certificates"]["base"]["directed_loads"][0].__setitem__(1, 0),
        lambda c: c["candidate"].update(repl_refuted=False),
    ):
        certificate = copy.deepcopy(original)
        modify(certificate)
        with pytest.raises(obstruction.InvalidCertificate):
            obstruction.verify_certificate(certificate)


def test_wrong_matching_can_be_stochastic_and_still_not_realise_base():
    base, cloud, matching, _ = obstruction.fixed_degree_inputs(3, 4)
    # Identity is a genuine involution and permutation; Realises must be checked separately.
    with pytest.raises(obstruction.InvalidCertificate, match="Realises"):
        obstruction.products(base, cloud, list(range(len(matching))))


def test_three_cycle_permutation_is_rejected_as_noninvolutive():
    base, cloud, matching, _ = obstruction.projection_inputs(3)
    matching = list(range(len(matching)))
    matching[0], matching[1], matching[2] = 1, 2, 0
    with pytest.raises(obstruction.InvalidCertificate, match="involutive"):
        obstruction.products(base, cloud, matching)


def test_floats_and_invalid_dimensions_refused():
    with pytest.raises(obstruction.InvalidCertificate, match="floating point"):
        obstruction.rational(0.1)
    with pytest.raises(obstruction.InvalidCertificate):
        obstruction.make_certificate("fixed_degree", 1, 4)
    with pytest.raises(obstruction.InvalidCertificate):
        obstruction.make_certificate("projection", 2, 0)
