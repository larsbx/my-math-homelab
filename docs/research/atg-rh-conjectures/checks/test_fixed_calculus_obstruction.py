"""Independent boundary cases and corrupted-evidence rejection controls."""
import copy
from fractions import Fraction as F

import pytest

from fixed_calculus_obstruction import (
    InvalidCertificate, cesaro_matrix, lazy_matrix, make_slow_certificate,
    negative_controls, tensor_periodicity_certificate, verify_report,
    verify_slow_certificate,
)


def test_average_starts_at_one_and_includes_last_power():
    # Swap alternates between swap and identity. Three powers average to
    # (2 swap + identity)/3, detecting starts-at-zero and end-exclusive bugs.
    swap = ((F(0), F(1)), (F(1), F(0)))
    assert cesaro_matrix(swap, 3) == ((F(1, 3), F(2, 3)), (F(2, 3), F(1, 3)))
    assert cesaro_matrix(lazy_matrix(swap), 7) == ((F(1, 2), F(1, 2)),) * 2


@pytest.mark.parametrize("length", [0, -1, F(1, 2), True])
def test_reject_invalid_length(length):
    with pytest.raises(InvalidCertificate):
        cesaro_matrix(((F(1),),), length)


def test_fixed_calculus_refutes_candidate_with_separate_input_certificates():
    certificate = make_slow_certificate()
    assert certificate["kappa_input_upper"] == "4"
    assert certificate["beta_input_upper"] == "4"
    assert certificate["candidate"]["upper"] == "8"
    assert certificate["observations"]["repl"]["raw_ratio_lower"] == "64"
    assert certificate["observations"]["zigzag"]["raw_ratio_lower"] == "512/35"
    assert all(certificate["observations"][name]["candidate_refuted"]
               for name in ("repl", "zigzag"))
    assert all(control["result"] == "rejected" for control in negative_controls(certificate))


def test_equal_candidate_is_not_strict_refutation():
    certificate = make_slow_certificate(q=2, beta=1, length=1)
    ratio = F(certificate["observations"]["zigzag"]["post_ratio_lower"])
    exact = make_slow_certificate(q=2, beta=1, length=1, coefficient=F(0), additive=ratio)
    assert exact["observations"]["zigzag"]["candidate_refuted"] is False


def test_reject_float_witness_and_wrong_variance():
    original = make_slow_certificate(q=2, beta=2, length=2)
    for key, value in (("witness", [0.0, -1, 0, 1]), ("variance", "2")):
        mutation = copy.deepcopy(original)
        mutation[key] = value
        with pytest.raises(InvalidCertificate):
            verify_slow_certificate(mutation)


def test_tensor_periodicity_has_zero_energy_and_positive_variance():
    tensor = tensor_periodicity_certificate()
    assert tensor["variance"] == "1/2" and tensor["raw_energy"] == "0"
    assert tensor["lazy_energy"] == "1/2"
    report = {"schema": "c2-product-calculus-report-v1", "slow_cloud_certificates": [],
              "tensor_periodicity": tensor}
    verify_report(report)
    report["tensor_periodicity"]["raw_energy"] = "1/2"
    with pytest.raises(InvalidCertificate):
        verify_report(report)
