"""Self-tests for the C1–C5 harnesses. Run from this directory: python3 -m pytest -q"""
from __future__ import annotations

import math
import random
from fractions import Fraction as F

import pytest

import abc_quality as abc
import axiom_audit as audit
import geometry
import heights
import zeta_frontier as zeta

approx = lambda x: pytest.approx(x, rel=2e-3)  # noqa: E731


# ---- C2: intrinsic volume ---------------------------------------------------------------
UNIT_SQUARE = [(0, 0), (1, 0), (1, 1), (0, 1)]
UNIT_CUBE = [(x, y, z) for x in (0, 1) for y in (0, 1) for z in (0, 1)]


def test_cauchy_formula_square():
    assert geometry.half_perimeter(UNIT_SQUARE) == pytest.approx(2)
    assert geometry.V1(UNIT_SQUARE) == approx(2)


def test_cauchy_formula_random_planar_sets():
    rng = random.Random(1)
    for _ in range(5):
        S = [(rng.random(), rng.random()) for _ in range(12)]
        assert geometry.V1(S) == approx(geometry.half_perimeter(S))


@pytest.mark.parametrize("d", [2, 3])
def test_segment_V1_is_length_in_every_dimension(d):
    a, b = (0.0,) * d, (3.0,) + (4.0,) + (0.0,) * (d - 2)
    assert geometry.V1([a, b]) == approx(5)


def test_unit_cube_V1_is_three():
    # Σ_edges ℓ·(π − dihedral)/(2π) = 12 · 1 · (π/2)/(2π) = 3
    assert geometry.V1(UNIT_CUBE) == approx(3)


def test_interior_points_do_not_change_bound():
    assert geometry.atg_bound(UNIT_SQUARE + [(0.5, 0.5)], 2 ** 10) == approx(20)


def test_falsifier_flags_only_violations():
    honest = lambda S, q: geometry.atg_bound(S, q)  # noqa: E731
    cheat = lambda S, q: 0.0  # noqa: E731
    assert geometry.falsify_C2(honest, [UNIT_SQUARE], 4) == []
    assert geometry.falsify_C2(cheat, [UNIT_SQUARE], 4) == [UNIT_SQUARE]


# ---- C3: heights ------------------------------------------------------------------------
def test_height_examples():
    assert heights.height([F(1), F(2)]) == pytest.approx(math.log(2))
    assert heights.height([F(1, 2), F(1, 3)]) == pytest.approx(math.log(3))


def test_product_formula_projective_invariance():
    rng = random.Random(2)
    for _ in range(20):
        x = [F(rng.randint(-50, 50) or 1, rng.randint(1, 30)) for _ in range(3)]
        lam = F(rng.randint(1, 99), rng.randint(1, 99))
        assert heights.height([lam * c for c in x]) == pytest.approx(heights.height(x))


# ---- C4: abc ----------------------------------------------------------------------------
def test_radicals():
    rad = abc.radicals(100)
    assert (rad[1], rad[8], rad[12], rad[97], rad[100]) == (1, 2, 6, 97, 10)


def test_best_small_triple():
    best = max(abc.triples(200), key=lambda t: abc.quality(*t))
    assert best == (3, 125, 128, 30)  # q = log 128 / log 30 ≈ 1.4266


def test_K_is_monotone_in_eps():
    Ks = [abc.K(e, 500) for e in (0.1, 0.3, 0.5)]
    assert Ks == sorted(Ks, reverse=True)


# ---- C5: Mertens / Chebyshev ------------------------------------------------------------
def test_mobius_and_mertens():
    mu, M = zeta.mobius(30), zeta.mertens(1000)
    assert (mu[1], mu[6], mu[12], mu[30]) == (1, 1, 0, -1)
    assert (M[10], M[100], M[1000]) == (-1, 1, 2)


def test_chebyshev_bias_favours_3_mod_4():
    nat, log_ = zeta.chebyshev_bias(20_000)
    assert nat > 0.9 and log_ > 0.9


# ---- C1: axiom audit --------------------------------------------------------------------
CLEAN = "'RH' depends on axioms: [propext,\n Classical.choice, Quot.sound]\n'Triv' does not depend on any axioms"
DIRTY = CLEAN + "\n'GRH' depends on axioms: [propext, FerreroWashington, Quot.sound]"


def test_audit_parses_wrapped_lists():
    assert audit.parse(CLEAN) == {"RH": audit.STANDARD, "Triv": frozenset()}


def test_audit_flags_extra_axioms():
    assert audit.nonstandard(audit.parse(CLEAN)) == {}
    assert audit.nonstandard(audit.parse(DIRTY)) == {"GRH": frozenset({"FerreroWashington"})}
