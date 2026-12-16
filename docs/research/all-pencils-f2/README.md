# All-pencils inequality over F_2: Lean formalization targets

Pure-mathematics extractions from the Gowers-U4-F2 Frontier Map v1.0 (selector-compression
terminus), staged for formalization in Lean 4 / Mathlib.

**No claim about the U^4 inverse theorem is made here.** The content is finite linear
algebra over `ZMod 2`: for a matrix subspace `S`, with `B(S)` the average of `2^(-rank A)`
over `S` and `rho(S)` the pencil partition rank, the target theorem is
`B(S) <= (3/4)^rho(S)` for `dim S <= 3` in every ambient size.

| File | Content | Status |
| --- | --- | --- |
| `EXTRACTIONS.md` | 26 statements in five tiers, proof routes, suggested order, exclusions | prose; proofs are in the frontier-map notes |
| `AllPencils.lean` | definitions and theorem statements | type-checks on Lean 4.37.0 + Mathlib; bookkeeping lemmas proved, the other 23 theorems are `sorry` |
| `ArithmeticGram.lean` | rational trigonometry as Gram determinants; lattice heights, Kronecker/slope identities, integrality floor, decomposable sublattices; Bost's tensor conjecture as a `Prop` | type-checks on Lean 4.37.0 + Mathlib; 26 theorems proved, 1 `sorry` (submodularity of height, a known theorem) |
| `checks/check_n4.py` | independent n = 4 check of the inequality and the diagonal calibration | runs standalone (`python3 check_n4.py 4 2500`) |
| `checks/check_misc.py` | exponent bound, equality cases at n = 4, tensor-relation rank bound | run from `checks/` |

This directory is documentation: it is not a locked programme root, carries no claim
namespace, and nothing in it is executed by this repository's CI. If the formalization
grows into a programme it should move to its own source repository and be imported under
`programs/` through `policy/source-locks.toml` like every other programme.
