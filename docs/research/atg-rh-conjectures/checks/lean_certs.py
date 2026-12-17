"""Emit lean/C2Core/Certificate.lean (Lemma 3.2's GL(2m, 2) certificate as Lean proofs)
and lean/C2Core/Lemma32.lean (Lemma 3.2 itself, one instance per class).

For each m ≤ 4 and 0 < r < m: the stabiliser generators and the move g of
`lemma113.certificate`, and for every elementary transvection a word in them, found by the
same conjugation closure (h t h⁻¹ with h an involution gives the word h·w·h).
Run from this directory:
  python3 lean_certs.py > ../lean/C2Core/Certificate.lean
  python3 lean_certs.py --lemma32 > ../lean/C2Core/Lemma32.lean
"""
from __future__ import annotations

import sys
from collections import deque

import lemma113 as L


def words(m: int, r: int) -> dict[tuple[int, int], list[int]]:
    """(i, j) ↦ indices into [allowed transvections…, g] whose product is 1 + E_ij."""
    B, al = L._blocks(m, r), L._allowed(m, r)
    s0, s1 = B["I"][-1], B["C"][0]

    def act(k: int, phi: int, v: int) -> tuple[int, int]:
        if k == len(al):
            return L._swap(phi, s0, s1), L._swap(v, s0, s1)
        i, j = al[k]
        return phi ^ (((phi >> i) & 1) << j), v ^ (((v >> j) & 1) << i)

    word = {(1 << j, 1 << i): [k] for k, (i, j) in enumerate(al)}   # (φ, v): x ↦ x + φ(x)v
    q = deque(word)
    while q:
        u = q.popleft()
        for k in range(len(al) + 1):
            w = act(k, *u)
            if w not in word:
                word[w] = [k, *word[u], k]
                q.append(w)
    n = 2 * m
    return {(i, j): word[(1 << j, 1 << i)] for i in range(n) for j in range(n) if i != j}


def fs(xs) -> str:
    return "{" + ", ".join(map(str, sorted(xs))) + "}"


def block(m: int, r: int) -> str:
    n, B, al = 2 * m, L._blocks(m, r), L._allowed(m, r)
    s0, s1 = B["I"][-1], B["C"][0]
    P, P1 = B["I"] + B["R0"], B["I"] + B["R1"]
    gP, gP1 = ([s1 if x == s0 else x for x in S] for S in (P, P1))
    gens = ", ".join(f"transvection {i} {j} 1" for i, j in al)
    table = ", ".join(f"(({i}, {j}), {w})" for (i, j), w in words(m, r).items())
    ns = f"Cert{m}{r}"
    inv_cases = " | ".join(["rfl"] * (len(al) + 1)) + "\n" + "".join(
        f"  · exact inv_self (by decide)\n" for _ in al) + "  · exact g_sq\n"
    W = words(m, r)
    wlemmas = "".join(f"""
theorem w_{i}_{j} : ((words {i} {j}).map (gens.getD · 0)).prod = transvection {i} {j} 1 := by
  decide +kernel
""" for (i, j) in W)
    bullets = "\n".join(f"    · exact absurd rfl h" if i == j else f"    · exact ⟨by decide, w_{i}_{j}⟩"
                         for i in range(n) for j in range(n))
    return f"""
namespace {ns}
/-! m = {m}, class r = {r}: x₀ = (P, P′) in Gr({m}, 𝔽₂^{n}). -/

def P : Finset (Fin {n}) := {fs(P)}
def P' : Finset (Fin {n}) := {fs(P1)}
def gP : Finset (Fin {n}) := {fs(gP)}
def gP' : Finset (Fin {n}) := {fs(gP1)}
def s₀ : Fin {n} := {s0}
def s₁ : Fin {n} := {s1}
/-- The move g = swap(e_s₀, e_s₁): replaces S₀ = ⟨e_s₀⟩ by S₁ = ⟨e_s₁⟩ and fixes K, R₀, R₁. -/
def g : Mat {n} :=
  1 + single s₀ s₀ 1 + single s₁ s₁ 1 + single s₀ s₁ 1 + single s₁ s₀ 1
/-- Elementary transvections fixing P and P′, then g. -/
def gens : List (Mat {n}) := [{gens}, g]
def table : List ((ℕ × ℕ) × List ℕ) := [{table}]
def words (i j : Fin {n}) : List ℕ := (table.lookup (i.val, j.val)).getD []

theorem dims : P.card = {m} ∧ P'.card = {m} ∧ (P ∪ P').card = {m} + {r} := by decide

theorem stab : ∀ k < {len(al)}, MapsInto P P (gens.getD k 0) ∧ MapsInto P' P' (gens.getD k 0) := by
  decide +kernel

/-- g sends (P, P′) = (K+R₀+S₀, K+R₁+S₀) to (K+R₀+S₁, K+R₁+S₁): a (★)-neighbour. -/
theorem move : gP = insert s₁ (P.erase s₀) ∧ gP' = insert s₁ (P'.erase s₀) ∧ s₀ ∈ P ∩ P' ∧
    s₁ ∉ P ∪ P' ∧ MapsInto P gP g ∧ MapsInto P' gP' g := by
  decide +kernel

theorem g_sq : g * g = 1 := by decide +kernel

theorem invols : ∀ M ∈ gens, M * M = 1 := by
  intro M hM
  simp only [gens, List.mem_cons, List.not_mem_nil, or_false] at hM
  rcases hM with {inv_cases}
{wlemmas}
theorem generate : Subgroup.closure {{u : GL (Fin {n}) (ZMod 2) | u.1 ∈ gens}} = ⊤ :=
  closure_eq_top_of_table gens invols words fun i j h => by
    fin_cases i <;> fin_cases j
{bullets}

end {ns}
"""


DECIDED = ("hP hP' hgP hgP' hK h0 h1 hsum hc hc' hgc hgc' hPP' hgg hP'g hgP0 hPg hP'g'").split()


def lemma32_block(m: int, r: int) -> str:
    n, c = 2 * m, f"Cert{m}{r}"
    decided = "\n".join(f"  {h} := by decide +kernel" for h in DECIDED)
    return f"""
/-- The certificate for m = {m}, class r = {r}, as a `CoordCert`. -/
def {c}.cc : CoordCert {n} {m} {r} where
  P := {c}.P
  P' := {c}.P'
  gP := {c}.gP
  gP' := {c}.gP'
  Kc := ({c}.P ∩ {c}.P').erase {c}.s₀
  R0 := {c}.P \\ {c}.P'
  R1 := {c}.P' \\ {c}.P
  s₀ := {c}.s₀
  s₁ := {c}.s₁
  gens := {c}.gens
  N := {len(L._allowed(m, r))}
  g := {c}.g
  hlen := by decide +kernel
  hlast := rfl
  hstab := {c}.stab
  hmP := {c}.move.2.2.2.2.1
  hmP' := {c}.move.2.2.2.2.2
  hgen := {c}.generate
{decided}

/-- Lemma 3.2 for m = {m}, class r = {r}: δ is constant on class-{r} pairs in Gr({m}, 𝔽₂^{n}). -/
theorem lemma32_{m}_{r} {{α : Type*}} (δ : Pair {n} → α) (hδ : ∀ x y, Star {m} {r} x y → δ x = δ y) :
    ∀ x, ClassR {m} {r} x → δ x = δ {c}.cc.x₀ :=
  lemma32_coord {c}.cc δ hδ
"""


def full_block(m: int) -> str:
    n = 2 * m
    cases = "".join(f"if h{r} : k = {r} then h{r} ▸ Cert{m}{r}.cc else "
                    for r in range(1, m))
    return f"""
/-- Lemma 3.2 for m = {m}: `B₁ = 1` and `B_{m} = {m}` force `d(f(U), f(V))² = r` on class r. -/
theorem lemma32_full_{m} {{X : Type*}} [MetricSpace X] (S : MidpointSpace X) (f : Sub {n} → X)
    (hB1 : ∀ x, ClassR {m} 1 x → B f x = 1) (hBm : ∀ x, ClassR {m} {m} x → B f x = {m}) :
    ∀ r, 0 < r → r < {m} → ∀ x, ClassR {m} r x → sqd f x = r :=
  lemma32_avg S f (fun k h0 hk => {cases}absurd hk (by omega)) hB1 (by exact_mod_cast hBm)
"""


def main_lemma32(ms: list[int]) -> None:
    print("""/-
# C2-NOTE Lemma 3.2 for m ≤ 4

GENERATED by `checks/lean_certs.py --lemma32`; do not edit. For each class 0 < r < m: the
`Certificate` as a `CoordCert`; any δ that the (★) identities make equal on (★)-related pairs
is constant on class r (`lemma32_coord`); and, for each m, the full Lemma 3.2: `B₁ = 1` and
`B_m = m` force d² = r on class r (`lemma32_avg`).
-/
import C2Core.Certificate
import C2Core.Averaging

namespace C2Core""")
    for m in ms:
        for r in range(1, m):
            print(lemma32_block(m, r))
        print(full_block(m))
    print("end C2Core")


def main(ms: list[int]) -> None:
    print("""/-
# C2-NOTE Lemma 3.2: the GL(2m, 𝔽₂) certificates, m ≤ 4

GENERATED by `checks/lean_certs.py`; do not edit. For each m and class 0 < r < m, the
elementary transvections fixing P and P′, together with the move g, generate GL(2m, 𝔽₂).
Every hypothesis is checked by the kernel (`decide +kernel`, no `native_decide`).
-/
import C2Core.Grassmann

set_option maxRecDepth 1000000
set_option maxHeartbeats 0

open Matrix

namespace C2Core""")
    for m in ms:
        for r in range(1, m):
            print(block(m, r))
    print("end C2Core")


if __name__ == "__main__":
    args = sys.argv[1:]
    run = main_lemma32 if args[:1] == ["--lemma32"] else main
    run([int(a) for a in args if a != "--lemma32"] or [2, 3, 4])
