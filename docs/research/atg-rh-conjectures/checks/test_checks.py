"""Self-tests for the C1–C5 harnesses. Run from this directory: python3 -m pytest -q"""
from __future__ import annotations

import itertools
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


Q_TAIL = [2 ** k for k in (10, 100, 1000)]


def test_relative_gap():
    assert geometry.relative_gap(lambda S, q: 0.9 * geometry.atg_bound(S, q), UNIT_SQUARE, 4) == approx(0.1)


def test_persistent_deficits_flag_only_nonvanishing_gaps():
    exact = lambda S, q: geometry.atg_bound(S, q)  # noqa: E731
    zero = lambda S, q: 0.0  # noqa: E731
    ninety = lambda S, q: 0.9 * geometry.atg_bound(S, q)  # noqa: E731
    assert geometry.persistent_deficits(exact, [UNIT_SQUARE], Q_TAIL) == []
    assert geometry.persistent_deficits(zero, [UNIT_SQUARE], Q_TAIL) == [UNIT_SQUARE]
    assert geometry.persistent_deficits(ninety, [UNIT_SQUARE], Q_TAIL) == [UNIT_SQUARE]


def test_finite_size_deficit_is_not_a_counterexample():
    # Codex review on PR #22: cost = max(0, V1·log2 q − 1) satisfies the asymptotic C2.
    offset = lambda S, q: max(0.0, geometry.atg_bound(S, q) - 1)  # noqa: E731
    assert geometry.relative_gap(offset, UNIT_SQUARE, 2 ** 20) > 0
    assert geometry.persistent_deficits(offset, [UNIT_SQUARE], Q_TAIL) == []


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


def test_audit_clean_only_when_every_expected_theorem_reports():
    assert audit.audit(CLEAN, ["RH", "Triv"]).clean
    assert audit.audit(DIRTY, ["RH", "GRH"]).nonstandard == {"GRH": frozenset({"FerreroWashington"})}
    assert not audit.audit(DIRTY, ["RH", "GRH"]).clean


def test_audit_parses_primed_names():
    text = ("'C2Core.jungC2'' depends on axioms: [propext, Classical.choice, Quot.sound]\n"
            "'C2Core.CAT0.comp'' does not depend on any axioms")
    a = audit.audit(text, ["C2Core.jungC2'", "C2Core.CAT0.comp'"])
    assert a.clean and set(a.report) == {"C2Core.jungC2'", "C2Core.CAT0.comp'"}


def test_audit_rejects_lean_errors_and_missing_theorems():
    # Codex review on PR #22: a clean RH report plus an elaboration error must not pass.
    text = "'RH' depends on axioms: [propext, Classical.choice, Quot.sound]\n" \
           "AxiomAudit.lean:16:15: error: unknown identifier 'DirichletLZerosOnLine'"
    r = audit.audit(text, ["RH", "DirichletLZerosOnLine"])
    assert r.missing == ("DirichletLZerosOnLine",)
    assert len(r.errors) == 1 and not r.clean


def test_audit_requires_expected_names():
    with pytest.raises(ValueError):
        audit.audit(CLEAN, [])


# ---- C3: adelic log-widths W_v ----------------------------------------------------------
def _rand_point(rng, m, d=1):
    return [tuple(F(rng.choice([-1, 1]) * rng.randint(1, 60), rng.randint(1, 40)) for _ in range(d))
            for _ in range(m + 1)]


def test_W_is_the_same_hull_width_at_every_place():
    S = [(F(1),), (F(12),), (F(1, 18),)]
    assert heights.W(S, "inf") == pytest.approx(math.log(12 * 18))
    assert heights.W(S, 2) == pytest.approx(3 * math.log(2))   # log|·|_2 ∈ {0, -2log2, log2}
    assert heights.W(S, 3) == pytest.approx(3 * math.log(3))   # log|·|_3 ∈ {0, -log3, 2log3}
    assert heights.W(S, 5) == 0


def test_W_is_torus_invariant_at_each_place():
    rng = random.Random(3)
    for _ in range(10):
        S = _rand_point(rng, 3, d=2)
        lam = (F(rng.randint(1, 50), rng.randint(1, 50)), F(-rng.randint(1, 50), rng.randint(1, 50)))
        T = heights.scale(S, lam)
        for v in ["inf", *heights.places_of(S + T)]:
            assert heights.W(T, v) == pytest.approx(heights.W(S, v), abs=1e-3)


def test_theorem_A_adelic_width_is_h_plus_h_inverse():
    rng = random.Random(4)
    for m in (1, 2, 4):
        for _ in range(10):
            S = _rand_point(rng, m)
            P = [s[0] for s in S]
            assert heights.adelic_width(S) == pytest.approx(heights.height(P) + heights.height(heights.inverse(P)))


def test_P1_adelic_width_is_exactly_twice_the_height():
    for a in (F(7), F(3, 8), F(-10, 9)):
        assert heights.adelic_width([(F(1),), (a,)]) == pytest.approx(2 * heights.height([F(1), a]))


def test_literal_C3_fails_for_m_ge_2():
    # [1 : a : b], a < b coprime: adelic width = log b + log ab ≈ 3h, not h + O(1).
    for k in (10, 20, 40):
        a, b = F(2 ** k + 1), F(2 ** k + 3)
        P = [F(1), a, b]
        ratio = heights.adelic_width([(x,) for x in P]) / heights.height(P)
        assert ratio > 2.9


def test_abc_triple_widths_and_radical():
    a, b, c = 3, 125, 128
    S = [(F(a),), (F(b),), (F(c),)]
    finite = sum(heights.W(S, p) for p in heights.places_of(S))
    assert finite == pytest.approx(math.log(a * b * c))
    assert heights.support(S) == pytest.approx(math.log(30))  # log rad(abc)


def test_theorem_B_planar_width_is_mean_of_monomial_heights():
    rng = random.Random(5)
    S = _rand_point(rng, 3, d=2)
    # V1 = (π/2)·mean width; the width along u summed over places is linear in u
    lhs = heights.adelic_width(S)
    us = geometry.directions(2, 4000)
    rhs = math.pi / 2 * sum(heights.adelic_directional_width(S, u) for u in us) / len(us)
    assert lhs == pytest.approx(rhs, rel=2e-3)
    for u in [(1, 0), (0, 1), (1, 1), (2, -3)]:
        mono = [heights.monomial(s, u) for s in S]
        assert heights.adelic_directional_width(S, u) == pytest.approx(
            heights.height(mono) + heights.height(heights.inverse(mono)))


def test_adelic_polytope_support_is_monomial_height():
    rng = random.Random(6)
    for _ in range(5):
        S = _rand_point(rng, 3, d=2)
        for u in [(1, 0), (0, 1), (1, 1), (2, -3), (-1, 4)]:
            assert heights.adelic_support(S, u) == pytest.approx(
                heights.height([heights.monomial(s, u) for s in S]))


def test_adelic_polytope_contains_origin_and_is_torus_invariant():
    rng = random.Random(7)
    S = _rand_point(rng, 3, d=2)
    T = heights.scale(S, (F(9, 4), F(-5, 7)))
    for u in geometry.directions(2, 50):
        assert heights.adelic_support(S, u) >= -1e-12            # 0 ∈ Π(S)
        assert heights.adelic_support(T, u) == pytest.approx(heights.adelic_support(S, u))


# ---- ATG model (extracted): C2 oracle -----------------------------------------------------
import adelic  # noqa: E402

TRIANGLE = [(0.0, 0.0), (1.0, 0.0), (0.5, math.sqrt(3) / 2)]


@pytest.mark.parametrize("S", [UNIT_SQUARE, TRIANGLE, UNIT_CUBE, [(0, 0, 0), (3, 4, 0)]])
def test_gaussian_mean_width_is_kubota_V1(S):
    # paper: W(S) = sqrt(2π)·E max_x ⟨G, x⟩; equals V1(conv S) in every dimension
    assert geometry.gaussian_mean_width(S) == approx(geometry.V1(S))


def test_ghz_value_matches_paper_examples():
    assert geometry.ghz_value([(0, 0), (1, 0)], 2 ** 7) == approx(7)          # wire: length · log2 q
    assert geometry.ghz_value(TRIANGLE, 2) == approx(1.5)                      # 3/2 per shared bit
    assert geometry.ghz_value(TRIANGLE + [(0.5, 0.2)], 2) == approx(1.5)       # hull points are free


def test_C2_holds_with_zero_gap_for_the_extracted_oracle():
    configs = [UNIT_SQUARE, TRIANGLE, UNIT_CUBE]
    assert geometry.persistent_deficits(geometry.ghz_value, configs, Q_TAIL, gap=1e-3) == []


# ---- ATG model (extracted): adelic local functionals on weighted GHZ tensors -------------
def _rand_coeffs(rng, r):
    return [F(rng.choice([-1, 1]) * rng.randint(1, 10 ** rng.randint(1, 5)), rng.randint(1, 10 ** rng.randint(0, 3)))
            for _ in range(r)]


def test_paper_example_diag_1_p_m():
    # T = diag(1, p^m), unit wire, v | p: P_v(T) = log(1 + p^{-mλ}) (natural log)
    for p, m, lam in [(2, 1, 1.0), (3, 2, 0.5), (5, 1, 2.0)]:
        assert adelic.P([F(1), F(p ** m)], p, W=1.0, lam=lam) == pytest.approx(math.log(1 + p ** (-m * lam)))


def test_ghz_values_at_each_place():
    c = [F(1)] * 5
    assert adelic.P(c, 7, W=2.0, lam=3.0) == pytest.approx(2.0 * math.log(5))
    assert adelic.P(c, "inf", W=2.0, lam=3.0) == pytest.approx(3.5 * math.log(5))


def test_product_inequality_and_closed_form():
    rng = random.Random(8)
    for _ in range(300):
        c, W, lam = _rand_coeffs(rng, rng.randint(2, 6)), rng.choice([0.2, 1, 3]), 10 ** rng.uniform(-2, 1.5)
        direct = adelic.lambda_height(c, W, lam)
        assert direct == pytest.approx(adelic.lambda_height_closed(c, W, lam), rel=1e-9, abs=1e-9)
        assert direct >= 0.5 * math.log(len(c)) - 1e-9   # product inequality, sharpened


def test_lambda_height_interpolates_half_log_r_to_euclidean_height():
    rng = random.Random(9)
    for _ in range(20):
        c, W = _rand_coeffs(rng, 4), 1.0
        lams = [10 ** k for k in (-4, -2, 0, 2, 4)]
        hs = [adelic.lambda_height(c, W, l) for l in lams]
        assert hs == sorted(hs)                                              # nondecreasing in λ
        assert adelic.lambda_height(c, W, 1e-8) == pytest.approx(0.5 * math.log(4), abs=1e-5)
        assert hs[-1] == pytest.approx(adelic.euclidean_height(c), rel=1e-3)


def test_zero_temperature_limit_is_the_adelic_log_polytope():
    # λ → ∞ on the weighted GHZ tensor of S^u recovers h_Π(S)(u), up to [0, ½ log r] at ∞
    rng = random.Random(10)
    S = _rand_point(rng, 3, d=2)
    for u in [(1, 0), (0, 1), (2, -1)]:
        mono = [heights.monomial(s, u) for s in S]
        gap = adelic.euclidean_height(mono) - heights.adelic_support(S, u)
        assert -1e-9 <= gap <= 0.5 * math.log(len(S)) + 1e-9


def test_zero_width_placement_closed_form_and_constant_height():
    # Codex review on PR #24: W(S) = 0 (coincident points) — soft_0 = max, β_v = ∞ at finite v
    c = [F(1), F(2)]
    for lam in (1e-6, 1.0, 100.0):
        assert adelic.lambda_height_closed(c, 0.0, lam) == pytest.approx(adelic.lambda_height(c, 0.0, lam))
        assert adelic.lambda_height(c, 0.0, lam) == pytest.approx(adelic.euclidean_height(c))


# ---- C3 open part: beyond weighted GHZ tensors --------------------------------------------
def _rand_matrix(rng, m, n, rank=None):
    def q():
        return F(rng.choice([-1, 1]) * rng.randint(0, 12), rng.choice([1, 1, 2, 3, 5]))
    if rank is None:
        return [[q() for _ in range(n)] for _ in range(m)]
    A = [[q() for _ in range(rank)] for _ in range(m)]
    B = [[q() for _ in range(n)] for _ in range(rank)]
    return [[sum(A[i][k] * B[k][j] for k in range(rank)) for j in range(n)] for i in range(m)]


def test_diagonal_matrix_is_the_weighted_wire():
    c = [F(3), F(-1, 4), F(10)]
    M = [[c[i] if i == j else F(0) for j in range(3)] for i in range(3)]
    for lam in (0.1, 1.0, 10.0):
        assert adelic.matrix_lambda_height(M, 1.0, lam) == pytest.approx(adelic.lambda_height(c, 1.0, lam))


def test_local_singular_values_hadamard():
    M = [[F(1), F(1)], [F(1), F(-1)]]
    assert adelic.local_log_singular_values(M, 2) == pytest.approx([0.0, -math.log(2)])  # Smith: 1, 2
    assert adelic.local_log_singular_values(M, "inf") == pytest.approx([0.5 * math.log(2)] * 2)
    assert 2 in adelic.matrix_places(M)                                                # entries are units at 2


def test_matrix_values_are_invariant_under_signed_permutations():
    rng = random.Random(11)
    M = _rand_matrix(rng, 3, 3)
    PM = [[-M[2][j] for j in range(3)], M[0], M[1]]
    for lam in (0.3, 3.0):
        assert adelic.matrix_lambda_height(PM, 1.0, lam) == pytest.approx(adelic.matrix_lambda_height(M, 1.0, lam))


def test_local_comparison_bound_item_3():
    # P_v(M) ≤ H(M) + λ·log F_v(M) at every place (Euclidean F at ∞, max norm at p)
    rng = random.Random(12)
    for _ in range(40):
        M = _rand_matrix(rng, rng.randint(1, 4), rng.randint(1, 4))
        if adelic.rank(M) == 0:
            continue
        W, lam = rng.choice([0.5, 1, 2]), 10 ** rng.uniform(-1, 1.5)
        for v in adelic.matrix_places(M):
            assert adelic.matrix_P(M, v, W, lam) <= adelic.matrix_H(M, W) + lam * adelic.log_F(M, v) + 1e-9


def test_matrix_lambda_height_monotone_with_both_limits():
    rng = random.Random(13)
    for (m, n, r) in [(3, 3, None), (3, 4, None), (4, 4, 2), (2, 3, 1)]:
        M = _rand_matrix(rng, m, n, r)
        k = adelic.rank(M)
        hs = [adelic.matrix_lambda_height(M, 1.0, 10 ** e) for e in (-3, -1, 0, 1, 3)]
        assert all(a <= b + 1e-9 for a, b in zip(hs, hs[1:]))
        assert adelic.matrix_lambda_height(M, 1.0, 1e-7) == pytest.approx(
            0.5 * math.log(k) + adelic.plucker_height(M) / k, abs=1e-4)
        assert adelic.matrix_lambda_height(M, 1.0, 1e5) == pytest.approx(adelic.frobenius_height(M), rel=1e-3)


def test_invertible_square_matrix_small_lambda_limit_is_half_log_r():
    rng = random.Random(14)
    M = _rand_matrix(rng, 3, 3)
    assert adelic.plucker_height(M) == pytest.approx(0.0, abs=1e-12)   # ∧^3 M = det, a scalar
    assert adelic.matrix_lambda_height(M, 2.0, 1e-7) == pytest.approx(0.5 * math.log(3), abs=1e-4)


# tensors built from scalars by ⊗ and ⊕ on point sets of width W > 0
GHZ = ("sum", 1.0, [("c", F(2)), ("c", F(1, 3)), ("c", F(5))])
TREE = ("sum", 1.5, [("prod", [GHZ, ("c", F(7))]),
                     ("sum", 0.8, [("c", F(1, 2)), ("c", F(9))]),
                     ("c", F(-4, 5))])


def test_tree_reduces_to_weighted_ghz():
    for lam in (0.2, 2.0):
        assert adelic.tree_lambda_height(GHZ, lam) == pytest.approx(adelic.lambda_height([F(2), F(1, 3), F(5)], 1.0, lam))


def test_tree_products_add():
    T2 = ("prod", [GHZ, TREE])
    for lam in (0.2, 2.0):
        assert adelic.tree_lambda_height(T2, lam) == pytest.approx(
            adelic.tree_lambda_height(GHZ, lam) + adelic.tree_lambda_height(TREE, lam))


def test_tree_limits_entropy_and_height():
    for T in (GHZ, TREE, ("prod", [GHZ, TREE])):
        assert adelic.tree_lambda_height(T, 1e-7) == pytest.approx(0.5 * adelic.gibbs_entropy(T), abs=1e-4)
        assert adelic.tree_lambda_height(T, 1e5) == pytest.approx(
            adelic.entries_height(adelic.entries(T)), rel=1e-3)
        hs = [adelic.tree_lambda_height(T, 10 ** e) for e in (-3, -1, 0, 1, 3)]
        assert all(a <= b + 1e-9 for a, b in zip(hs, hs[1:]))


def test_gap_sum_identity():
    # Σ_v n_v gap_v = λ·(h_F(T) − h_λ(T)) ≥ 0: the abstract's "gaps ≤ λ·height", made exact
    for lam in (0.1, 1.0, 10.0):
        gaps = adelic.tree_gap_sum(TREE, lam)
        assert gaps == pytest.approx(lam * (adelic.entries_height(adelic.entries(TREE)) - adelic.tree_lambda_height(TREE, lam)))
        assert gaps >= -1e-9


# ---- C3: three-point tensors (W-tensor, little Coppersmith–Winograd) ---------------------
import threepoint as tp  # noqa: E402

EQUI = [(0.0, 0.0), (1.0, 0.0), (0.5, math.sqrt(3) / 2)]
H3 = math.log(3) - 2 / 3 * math.log(2)  # h(1/3) in nats


def _triangles(n, seed=7):
    rng = random.Random(seed)
    return [[(rng.uniform(-2, 2), rng.uniform(-2, 2)) for _ in range(3)] for _ in range(n)]


def test_gromov_weights_realise_W_on_every_subset():
    for S in [EQUI, *_triangles(50)]:
        th = tp.gromov(S)
        assert min(th) >= -1e-12
        for i, j in ((0, 1), (1, 2), (0, 2)):
            assert th[i] + th[j] == pytest.approx(math.dist(S[i], S[j]))
        assert sum(th) == pytest.approx(geometry.half_perimeter(S))


def test_support_H_on_ghz_and_wires():
    for S in _triangles(10):
        assert tp.support_H(tp.ghz(4), S) == pytest.approx(geometry.half_perimeter(S) * math.log(4), rel=1e-6)
        assert tp.support_H(tp.wire(3, (0, 2)), S) == pytest.approx(math.dist(S[0], S[2]) * math.log(3), rel=1e-6)


def test_non_free_tensors_are_refused():
    vector = {(0, 0, 0): 1, (1, 0, 0): 1}  # one leg only: not free, and not in a free basis
    assert not tp.is_free(vector)
    with pytest.raises(ValueError):
        tp.support_H(vector, EQUI)


def _random_tree(rng, legs=(0, 1, 2), depth=3):
    """A ⊗/⊕ tree on 3 points; each sum is block-diagonal on a set I with |I| ≥ 2."""
    if depth == 0 or rng.random() < 0.25:
        return ("c", F(rng.choice([1, 2, 3, 5, 6, 10]), rng.choice([1, 2, 3, 7])))
    if rng.random() < 0.4:
        return ("prod", [_random_tree(rng, legs, depth - 1) for _ in range(2)])
    I = tuple(sorted(rng.sample(legs, rng.choice([2, 3]) if len(legs) == 3 else 2)))
    return ("sum", I, [_random_tree(rng, I, depth - 1) for _ in range(rng.choice([2, 3]))])


def test_free_model_reproduces_the_tree_recursion():
    rng = random.Random(3)
    for S in _triangles(6):
        for _ in range(8):
            tree = _random_tree(rng)
            T, abstract = tp.explicit(tree), tp.to_adelic(tree, S)
            assert tp.is_free(T)
            assert tp.support_H(T, S) == pytest.approx(adelic.tree_H(abstract), abs=1e-7)
            for lam in (0.3, 2.0):
                for v in ["inf", *heights.places(list(T.values()))]:
                    assert tp.model_P(T, S, v, lam) == pytest.approx(adelic.tree_P(abstract, v, lam), abs=1e-7)


def test_W_tensor_sandwich():
    Wt = tp.w_tensor()
    assert tp.is_free(Wt)
    assert tp.support_H(Wt, EQUI) == pytest.approx(1.5 * H3, rel=1e-6)  # meets the subrank bound
    for S in [EQUI, *_triangles(20)]:
        lo, hi = tp.w_bounds_H(S)
        assert lo - 1e-9 <= tp.support_H(Wt, S) <= hi + 1e-9
        for lam in (0.1, 1.0, 10.0):
            for v in ("inf", 2):
                lo, hi = tp.w_bounds_P(S, v, lam)
                assert lo - 1e-9 <= tp.model_P(Wt, S, v, lam) <= hi + 1e-9


def _random_free(rng, n=6, dim=3):
    supp = []
    while len(supp) < n:
        e = tuple(rng.randrange(dim) for _ in range(3))
        if all(sum(a != b for a, b in zip(e, f)) >= 2 for f in supp):
            supp.append(e)
    return {e: F(rng.choice([1, 2, 3, 5, 6]), rng.choice([1, 2, 5])) for e in supp}


def test_model_lambda_height_monotone_bounded_and_tends_to_h_F():
    rng = random.Random(11)
    cases = [tp.w_tensor(), tp.little_cw(2), tp.little_cw(3)] + [_random_free(rng) for _ in range(6)]
    for T in cases:
        S = _triangles(1, seed=len(T))[0]
        hF = adelic.entries_height(list(T.values()))
        hs = [tp.model_lambda_height(T, S, 10 ** e) for e in (-2, -1, 0, 1, 2, 4)]
        assert all(b >= a - 1e-7 for a, b in zip(hs, hs[1:]))
        assert -1e-9 <= hs[0] and hs[-1] <= hF + 1e-9
        assert hs[-1] == pytest.approx(hF, abs=2e-3)


def test_equilateral_W_has_constant_lambda_height():
    for lam in (0.01, 1.0, 100.0):
        assert tp.model_lambda_height(tp.w_tensor(), EQUI, lam) == pytest.approx(0.5 * math.log(3), abs=1e-6)


def test_collinear_W_is_determined_and_the_model_meets_it():
    S = [(0.0, 0.0), (1.0, 0.0), (2.0, 0.0)]
    lo, hi = tp.w_bounds_H(S)
    assert lo == pytest.approx(hi) == pytest.approx(2 * math.log(2))
    assert tp.support_H(tp.w_tensor(), S) == pytest.approx(hi, rel=1e-7)
    # λ → 0: ½·Ent of the λ = 0 maximiser (here P = (½, 0, ½)); λ → ∞: h_F = ½·log 3
    assert tp.model_lambda_height(tp.w_tensor(), S, 1e-6) == pytest.approx(0.5 * math.log(2), abs=1e-4)
    assert tp.model_lambda_height(tp.w_tensor(), S, 1e6) == pytest.approx(0.5 * math.log(3), abs=1e-4)


def test_point_weights_exist_on_three_points_only():
    """A quantum functional F^θ on the sites prices a label on I at Σ_{i∈I} θ_i; compatibility
    with the flat law needs W(I) = Σ_{i∈I} θ_i for every |I| ≥ 2."""
    for S in _triangles(20):
        assert tp.point_weights(S) == pytest.approx(tp.gromov(S))
    rng = random.Random(5)
    quads = [[(0, 0), (1, 0), (1, 1), (0, 1)],               # convex position
             [(0, 0), (1, 0), (2, 0), (3, 0)],               # collinear
             [(0, 0), (1, 0), (2, 0), (1, 1)],               # three collinear
             [(0, 0), (1, 0), (0.5, math.sqrt(3) / 2), (0.5, math.sqrt(3) / 6)]]  # centred: a star metric
    quads += [[(rng.uniform(-1, 1), rng.uniform(-1, 1)) for _ in range(4)] for _ in range(30)]
    for S in quads:
        assert tp.point_weights(S) is None
    assert tp.is_star_metric(quads[3]) and not tp.is_star_metric(quads[0])  # pairs alone don't decide


def test_laminar_cut_metrics_are_tree_metrics_and_the_plane_is_not():
    """A laminar weighting prices a wire at the total weight of the sets separating its ends: a
    nested-cut (tree) metric. Lines are such metrics (Botero et al. 2026 anchor spectral points
    for them); four planar points in convex position are not, so R5's flats of dimension ≥ 2
    claim wire metrics no known spectral point gives."""
    line = [(0.0, 0.0), (0.25, 0.0), (0.5, 0.0), (1.0, 0.0)]
    prefixes = [{0}, {0, 1}, {0, 1, 2}]
    weights = [0.25, 0.25, 0.5]
    cut = lambda a, b: sum(w for A, w in zip(prefixes, weights) if (a in A) != (b in A))  # noqa: E731
    assert all(cut(a, b) == pytest.approx(math.dist(line[a], line[b])) for a in range(4) for b in range(4))
    assert tp.four_point(line)
    assert not tp.four_point([(0, 0), (1, 0), (1, 1), (0, 1)])
    rng = random.Random(9)
    for _ in range(30):
        S = [(rng.uniform(-1, 1), rng.uniform(-1, 1)) for _ in range(4)]
        assert not tp.four_point(S)  # generic planar quadruples are not tree metrics


# ---- R5 §11: the implied CAT(0) expander statement -------------------------------------
import cat0_expanders as cx  # noqa: E402

HEAWOOD = cx.lcf(14, [5, -5])
TUTTE_COXETER = cx.lcf(30, [-13, -9, 7, -7, 9, 13])


def test_lcf_cages_have_known_girth_and_degree():
    for adj, g in ((HEAWOOD, 6), (cx.lcf(24, [12, 7, -7]), 7),
                   (TUTTE_COXETER, 8)):
        assert {len(nb) for nb in adj} == {3}
        assert cx.girth(adj) == g


def test_spectral_gap_of_complete_graph_and_cycle():
    k5 = [frozenset(j for j in range(5) if j != i) for i in range(5)]
    assert cx.spectral_gap(k5) == pytest.approx(1 + 1 / 4, rel=1e-9)
    c8 = [frozenset({(i - 1) % 8, (i + 1) % 8}) for i in range(8)]
    assert cx.spectral_gap(c8) == pytest.approx(1 - math.cos(2 * math.pi / 8), rel=1e-9)


def test_closure_balances_any_polygon_admissible_weights():
    rng = random.Random(3)
    for _ in range(200):
        a = [rng.random() ** 3 for _ in range(rng.randint(2, 7))]
        if max(a) > sum(a) / 2:
            continue
        us = cx.closure(a)
        assert all(abs(math.hypot(*u) - 1) < 1e-12 for u in us)
        assert math.hypot(sum(w * u[0] for w, u in zip(a, us)),
                          sum(w * u[1] for w, u in zip(a, us))) < 1e-9


def test_tree_barycenter_and_zero_izeki_nayatani_embedding():
    rng = random.Random(4)
    for _ in range(60):
        T = cx.random_tree(rng.randint(2, 12), rng)
        pts = [rng.randrange(len(T.adj)) for _ in range(rng.randint(1, 9))]
        w = [rng.random() for _ in pts]
        b = cx.barycenter(T, pts, w)
        phi = cx.flat_embedding(T, pts, w, b)          # into R^2
        D = T.dist
        for (x, p), (y, q) in itertools.combinations(zip(pts, phi), 2):
            assert math.dist(p, q) <= D[x][y] + 1e-9    # 1-Lipschitz
        for x, p in zip(pts, phi):
            assert math.hypot(*p) == pytest.approx(b.dist(T, x), abs=1e-9)
        mean = [sum(wi * p[k] for wi, p in zip(w, phi)) for k in (0, 1)]
        assert math.hypot(*mean) < 1e-8 * (1 + sum(w))  # δ(T) = 0


def test_every_expander_is_a_tree_expander_with_twice_the_hilbert_constant():
    rng = random.Random(5)
    for _ in range(25):
        G = cx.random_regular(rng.choice((20, 30, 40)), 3, rng)
        lam = cx.spectral_gap(G)
        T = cx.random_tree(rng.randint(2, 15), rng)
        f = [rng.randrange(len(T.adj)) for _ in G]
        V, E = cx.energies(G, lambda i, j: T.dist[f[i]][f[j]] ** 2)
        assert V <= 2 * E / lam * (1 + 1e-6)


def test_cone_over_a_graph_defeats_it_at_rate_girth_squared():
    for adj in (cx.lcf(10, [5]), HEAWOOD, cx.lcf(24, [12, 7, -7]), TUTTE_COXETER,
                cx.lcf(126, cx.TUTTE_12_CAGE)):
        g = cx.girth(adj)
        ratio, bound = cx.cone_ratio(adj), cx.cone_lower_bound(adj)
        assert ratio >= bound > 0
    assert cx.girth(cx.lcf(126, cx.TUTTE_12_CAGE)) == 12
    assert cx.cone_ratio(cx.lcf(126, cx.TUTTE_12_CAGE)) > 4 * cx.cone_ratio(HEAWOOD)


def test_hamming_scheme_attains_the_cube_ratio_exactly():
    for n in range(2, 7):
        assert cx.max_ratio(*cx.hamming(n)) == n             # η = 0: Hilbert holds Q_n


def test_grassmann_scheme_obeys_r5_averaged_quadrilateral_bound():
    for m in (2, 3, 4):
        b, c, th = cx.grassmann(2, 2 * m, m)
        for j in range(1, m + 1):
            om = cx.omegas(b, c, th[j])
            for r in range(1, m + 1):                     # B_r ≤ r·B_1 (Lemma 11.3 proof)
                assert 1 - om[r] <= r * (1 - om[1])
        assert cx.max_ratio(b, c, th) < m                 # strict: explicit η > 0 in Hilbert


def test_grassmann_hilbert_ratio_closed_form():
    for m in range(2, 7):                                 # sup_Hilbert B_m/B_1 = 2 − 2^{1−m}
        assert cx.max_ratio(*cx.grassmann(2, 2 * m, m)) == 2 - F(2) ** (1 - m)


# ---- R5 §11.1.2–11.1.3, step by step on trees (non-Hilbert CAT(0)) -----------------------
import r5_ports as rp  # noqa: E402


def _random_points(T, k, rng):
    pts = []
    for _ in range(k):
        a = rng.randrange(len(T.adj))
        c = rng.choice(list(T.adj[a])) if T.adj[a] else a
        pts.append(cx.Point(a, c, rng.uniform(0, T.adj[a][c]) if c != a else 0.0))
    return pts


def test_tree_barycenter_of_points_beats_a_fine_grid():
    rng = random.Random(6)
    for _ in range(40):
        T = cx.random_tree(rng.randint(2, 8), rng)
        pts, w = _random_points(T, rng.randint(1, 6), rng), [rng.random() for _ in range(6)]
        b = cx.barycenter_of(T, pts, w)
        F = lambda z: sum(wi * cx.pdist(T, p, z) ** 2 for p, wi in zip(pts, w))  # noqa: E731
        grid = [cx.Point(a, c, ell * s / 50) for a in range(len(T.adj))
                for c, ell in T.adj[a].items() for s in range(51)]
        assert F(b) <= min(map(F, grid)) + 1e-9


def test_barycentric_flow_inequalities_on_trees():
    rng = random.Random(7)
    for _ in range(12):
        G = cx.random_regular(16, 3, rng)
        A = rp.lazy(G)
        T = cx.random_tree(rng.randint(3, 10), rng)
        xs = [rp.flow_start(T, rng.randrange(len(T.adj))) for _ in G]
        flow = rp.flow(T, A, xs, 6)
        d2 = rp.sq(T)
        for h in range(1, 7):                              # E_{A^h} ≥ D_h + Σ_{g<h} E_g
            lhs = rp.energy(rp.power(A, h), d2(xs, xs))
            D_h = sum(cx.pdist(T, p, q) ** 2 for p, q in zip(flow[h], xs)) / len(G)
            assert lhs >= D_h + sum(rp.flow_energy(T, A, flow, g) for g in range(h)) - 1e-9
        for g in range(6):                                 # E_G(x^g) ≤ 4 E_g
            Gm = [[(1 / 3 if j in G[i] else 0) for j in range(16)]
                  for i in range(16)]
            assert rp.energy(Gm, d2(flow[g], flow[g])) <= 4 * rp.flow_energy(T, A, flow, g) + 1e-9


def test_lazy_cesaro_bound_on_trees():
    rng = random.Random(8)
    for _ in range(10):
        G = cx.random_regular(20, 3, rng)
        gamma = 2 / cx.spectral_gap(G)                     # valid tree bound (T1)
        T = cx.random_tree(rng.randint(3, 12), rng)
        xs = [rp.flow_start(T, rng.randrange(len(T.adj))) for _ in G]
        d2 = rp.sq(T)(xs, xs)
        for t in (2, 4, 8):
            S = rp.cesaro(rp.lazy(G), t)
            assert rp.variance(d2) <= max(12, 48 * gamma / t) * rp.energy(S, d2) + 1e-9


def test_grassmannian_vertex_laws_are_exact():
    for m, N in ((2, 2), (2, 4)):
        assert rp.grassmann_laws(m, N)                     # complementary: independent uniform
        #                                                    adjacent: fibers of size N, partition


def test_rounding_to_a_regular_multigraph_loses_at_most_half():
    rng = random.Random(9)
    for _ in range(20):
        n = rng.randint(3, 9)
        M = rp.random_sparse_stochastic(n, rng)
        h = rp.rounding_degree(M)
        R = rp.round_regular(M, h)
        assert all(sum(r) == h for r in R) and all(R[i][j] == R[j][i] for i in range(n) for j in range(n))
        for i in range(n):
            for j in range(n):
                if i != j:
                    assert R[i][j] / h >= M[i][j] / 2 - 1e-12


def test_balanced_replacement_step_inequalities_on_trees():
    rng = random.Random(10)
    outer = [frozenset({(i - 1) % 5, (i + 1) % 5}) for i in range(5)]      # b = 2, t = 2
    S = rp.cesaro(rp.lazy(outer), 2)
    Q = 2 * 4 ** 2                                                          # t(2b)^t = 32
    inv = rp.port_involution(S, Q)
    assert rp.realizes(inv, S, Q)
    H = cx.random_regular(Q, 3, rng)
    for _ in range(5):
        T = cx.random_tree(rng.randint(3, 12), rng)
        x = {(u, p): rp.flow_start(T, rng.randrange(len(T.adj))) for u in range(5) for p in range(Q)}
        V0, Ein, Ematch, ES_y, Vy, Vx = rp.replacement_terms(T, outer, H, S, inv, x)
        assert ES_y <= 3 * (2 * V0 + Ematch) + 1e-9
        assert Vx <= 3 * (2 * V0 + Vy) + 1e-9
        assert V0 <= (2 / cx.spectral_gap(H)) * Ein + 1e-9                  # V0 ≤ β E_in


# ---- R5 Lemma 11.3: the connectivity step ------------------------------------------------
import lemma113 as l113  # noqa: E402


def test_single_column_moves_connect_independent_tuples_shorter_than_n():
    # R5: tuples of length < 2m with a fixed prefix; move = replace one free column
    # by a vector outside the current total span.
    for n, f, k in ((4, 0, 1), (4, 0, 2), (4, 0, 3), (4, 1, 2), (4, 2, 1), (4, 1, 1),
                    (6, 0, 2), (6, 2, 2), (6, 4, 1), (6, 2, 3), (6, 3, 2)):
        assert l113.tuple_moves_connected(n, f, k)


def test_tuple_moves_disconnect_full_bases():
    # control: at length n there is no vector outside the span, so nothing moves
    assert not l113.tuple_moves_connected(4, 2, 2)
    assert not l113.tuple_moves_connected(4, 0, 4)


def test_r1_quadrilateral_sides_make_each_class_one_component_m2_direct():
    assert l113.direct_components(2, 1) == 1


def test_transvection_certificate_agrees_with_direct_count_and_has_teeth():
    assert l113.certificate(2, 1)
    for m in (2, 3, 4):
        assert not l113.certificate(m, 1, with_move=False)   # stabiliser alone: proper


def test_lemma_113_connectivity_for_m_up_to_4():
    for m in (2, 3, 4):
        for r in range(1, m):
            assert l113.certificate(m, r), (m, r)


def test_cube_presentation_has_hamming_sum_dimensions():
    for m in (2, 3, 4):
        for ell in range(1, m):
            assert l113.cube_ok(m, ell)


# ---- C₂ cited facts: R5 §4.4 rectangle filling, Jung criterion ---------------------------
import cited_facts as cf  # noqa: E402

RATIONALS = [F(p, q) for p in range(1, 7) for q in range(1, 5)]


def test_rectangle_step_bounds_are_tight_in_the_model():
    rng = random.Random(4)
    for _ in range(200):
        a, b = rng.choice(RATIONALS), rng.choice(RATIONALS)
        s, t = (F(rng.randint(0, 12), 12) for _ in range(2))
        for name, slack in cf.rectangle_slacks(a, b, s, t).items():
            assert slack == 0, name


def test_quadrilateral_slack_is_not_trivially_zero():
    # control: in the plane the slack of (4.5) is |A − B + C − D|², zero only on parallelograms
    assert cf.quad_slack(((0, 0), (2, 0), (2, 1), (0, 2))) == 1


def test_jung_regular_simplex_violates_and_cube_vertices_do_not():
    for n in range(1, 8):
        c2 = cf.jung_sq(n)
        assert cf.ratio_sq(cf.regular_simplex(n + 1)) == cf.jung_sq(n + 1) > c2
        assert cf.ratio_sq(cf.cube(n + 1)) == F(1, 4) <= c2


# ---- Lean certificate is in sync with its generator ------------------------------------
@pytest.mark.parametrize("name", ["Certificate", "Lemma32"])
def test_lean_files_match_generator(name):
    import contextlib
    import io
    import pathlib

    import lean_certs

    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        {"Certificate": lean_certs.main, "Lemma32": lean_certs.main_lemma32}[name]([2, 3, 4])
    path = pathlib.Path(__file__).parent.parent / "lean" / "C2Core" / f"{name}.lean"
    assert buf.getvalue() == path.read_text()


# ---- C₂ clouds: Cayley-generator search with certified (b, γ) brackets -------------------
import cayley_search as cs  # noqa: E402


def test_groups_have_the_right_order_and_inverses():
    for G, n in ((cs.cyclic(12), 12), (cs.dihedral(7), 14), (cs.symmetric(4), 24),
                 (cs.affine(7), 42), (cs.sl2(5), 120), (cs.psl2(5), 60), (cs.psl2(7), 168)):
        assert len(G) == n
        e = G.identity
        assert all(G.mul[g][G.inv[g]] == e == G.mul[G.inv[g]][g] for g in range(n))
        assert all(G.mul[e][g] == g for g in range(n))


def test_complete_graph_closes_the_bracket_exactly():
    """Cay(Z_n, Z_n∖0) = K_n: every bound equals (n−1)/n (`complete_bound` has bound 1 with loops)."""
    for n in (3, 5, 8):
        G = cs.cyclic(n)
        c = cs.certify(G, cs.symmetrize(G, range(1, n)))
        assert c.lower_real == c.upper == F(n - 1, n)


def test_routing_closed_form_matches_generic_load_count():
    rng = random.Random(11)
    for G in (cs.cyclic(10), cs.dihedral(6), cs.symmetric(4), cs.psl2(5)):
        for _ in range(3):
            S = cs.random_generators(G, rng.choice((3, 4)), rng)  # 2 would only give dihedral groups
            words = cs.geodesic_words(G, S)
            assert cs.routing_constant(G, S, words) == cs.generic_routing_constant(G, S, words)


def test_words_are_geodesic_and_evaluate_correctly():
    rng = random.Random(12)
    G = cs.psl2(7)
    S = cs.random_generators(G, 4, rng)
    words = cs.geodesic_words(G, S)
    dist = cx.bfs(cs.cayley(G, S), G.identity)
    for z, w in enumerate(words):
        assert cs.evaluate(G, w) == z and len(w) == dist[z]


def test_upper_bound_holds_in_every_metric_target():
    """The routing bound uses only the triangle inequality: trees, the plane, the graph's own
    path metric and the cone over the graph (a 2-dim CAT(0) space) all obey it."""
    rng = random.Random(13)
    for G in (cs.dihedral(8), cs.symmetric(4), cs.affine(5)):
        S = cs.random_generators(G, 4, rng)
        adj, c = cs.cayley(G, S), cs.certify(G, S)
        D = [cx.bfs(adj, s) for s in range(len(adj))]
        assert c.metric_floor == F(sum(d * d for row in D for d in row), len(adj) ** 2)
        assert c.metric_floor <= c.upper                    # own path metric, exactly
        assert cx.cone_ratio(adj) <= c.upper * (1 + 1e-9)   # cone over the graph
        for _ in range(5):
            T = cx.random_tree(rng.randint(2, 9), rng)
            f = [rng.randrange(len(T.adj)) for _ in adj]
            V, E = cx.energies(adj, lambda i, j: T.dist[f[i]][f[j]] ** 2)
            assert V <= c.upper * E * (1 + 1e-9)
            pts = [(rng.gauss(0, 1), rng.gauss(0, 1)) for _ in adj]
            V, E = cx.energies(adj, lambda i, j: math.dist(pts[i], pts[j]) ** 2)
            assert V <= c.upper * E * (1 + 1e-9)


def test_bracket_is_ordered_and_lower_bound_is_the_fiedler_ratio():
    rng = random.Random(14)
    for G in (cs.cyclic(9), cs.dihedral(5), cs.psl2(5)):
        S = cs.random_generators(G, 4, rng)
        c = cs.certify(G, S)
        adj = cs.cayley(G, S)
        assert c.lower_real <= c.upper
        assert float(c.lower_real) == pytest.approx(1 / cx.spectral_gap(adj), rel=1e-5)
        assert c.lower_cone <= float(c.upper) * (1 + 1e-9)


def test_cycle_routing_constant_is_the_sum_of_squares():
    for n in (7, 11):  # odd n: unique geodesics, K = Σ_{z=1}^{(n−1)/2} z²
        G = cs.cyclic(n)
        c = cs.certify(G, cs.symmetrize(G, [1]))
        k = (n - 1) // 2
        assert c.K == k * (k + 1) * (2 * k + 1) // 6
        assert c.upper == F(2 * c.K, n)


def test_cloud_benchmark_matches_theorem_A_constants():
    b = cs.cloud_benchmark(F(3, 2), h=4, Q=10**6)
    assert (b.degree, b.gamma, b.tau_min) == (8, 5292 * F(3, 2), 2592 * 3 // 2)
    assert b.tau is None and b.log2_Q_needed > 10**4     # small clouds are not admissible
    small = cs.cloud_benchmark(F(1, 2), h=1, Q=2 * 2592 * 4 ** (2 * 2592))
    assert small.gamma == 5292 and small.tau == 2592    # β is raised to 1, as Lean needs β ≥ 1


def test_search_ranks_by_certified_upper_bound():
    rng = random.Random(15)
    res = cs.search(cs.psl2(5), h=4, trials=12, rng=rng, keep=3)
    assert len(res) == 3
    assert [c.upper for c in res] == sorted(c.upper for c in res)
    assert all(len(c.gens) == 4 and c.lower_real <= c.upper for c in res)
    assert all(cs.generates(cs.psl2(5), c.gens) for c in res)


def test_amplifier_constants_are_fixed_points_of_their_lean_bounds():
    """`lemma52_fixed`: 54β(1 + 48(1 + γ/t)) ≤ γ at γ = 5292β, t = 5184β; `round_fixed`:
    (12 + 72·max(12, 48γ/t))β ≤ γ at γ = 876β, t = 3504β, with equality."""
    for beta in (F(1), F(3, 2), F(41, 10)):
        g, t = 5292 * beta, 5184 * beta
        assert 54 * beta * (1 + 48 * (1 + g / t)) <= g
        g, t = cs.ROUND.gamma * beta, cs.ROUND.t_coeff * beta
        assert (12 + 72 * max(12, 48 * g / t)) * beta == g


def test_round_amplifier_needs_room_not_divisibility():
    tau = 3504 // 2                                         # β = 1
    D = 2 * tau * 4 ** (2 * tau)                            # h = 1
    for Q in (2 * D, 2 * D + 1, 3 * D + 7):
        assert cs.cloud_benchmark(F(1), h=1, Q=Q, amp=cs.ROUND).tau == tau
        assert cs.cloud_benchmark(F(1), h=1, Q=Q, amp=cs.REPLACE).tau is None
    assert cs.cloud_benchmark(F(1), h=1, Q=2 * D - 1, amp=cs.ROUND).tau is None


def test_round_amplifier_improves_both_constants():
    for beta, h in ((F(1), 3), (F(4), 4), (F(82, 5), 4)):
        r = cs.cloud_benchmark(beta, h, 168, amp=cs.ROUND)
        p = cs.cloud_benchmark(beta, h, 168, amp=cs.REPLACE)
        assert r.degree == p.degree == 2 * h
        assert r.gamma == 876 * beta < p.gamma == 5292 * beta
        assert r.log2_Q_needed < p.log2_Q_needed
        assert r.tau is None and p.tau is None              # PSL₂(7)-sized clouds: neither


def test_certificate_row_reports_every_amplifier():
    G = cs.psl2(5)
    row = cs.certify(G, cs.random_generators(G, 4, random.Random(15))).row()
    assert set(row["amplifiers"]) == {"replAmplifier", "roundAmplifier"}
    assert all(not a["admissible"] for a in row["amplifiers"].values())


def test_no_expander_lower_bound_reads_the_round_amplifier_in_reverse():
    """`lt_of_boundOn_of_not_isExpanderSeq`: with no expanders, β > τ/1752 for the largest
    τ ≥ 1752 with 4τ(4h)^{2τ} ≤ Q, so β ≳ log₂Q / (3504·log₂ 4h)."""
    h = 1
    Q0 = 4 * 1752 * 4 ** 3504
    assert cs.no_expander_lower_bound(Q0 - 1, h) is None   # too small: vacuous
    assert cs.no_expander_lower_bound(Q0, h) == 1
    assert cs.no_expander_lower_bound(168, 4) is None       # PSL₂(7)
    Q1 = 4 * 1800 * 4 ** 3600
    assert cs.no_expander_lower_bound(Q1, h) == F(1800, 1752)
    assert cs.no_expander_lower_bound(Q1 - 1, h) == F(1799, 1752)
    lb, rough = cs.no_expander_lower_bound(Q1, h), math.log2(Q1) / (3504 * math.log2(4 * h))
    assert float(lb) <= rough < float(lb) * 1.01
