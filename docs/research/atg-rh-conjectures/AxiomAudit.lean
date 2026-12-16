/-
# C1 axiom audit — run inside the Alpöge RH Lean archive

Copy into the archive's root, replace the import and theorem names with the five headline
theorems (the riemann-rev map names `RiemannZetaZerosOnLine` and `DirichletLZerosOnLine`;
check the archive for the exact identifiers), then:

    lake env lean AxiomAudit.lean 2>&1 | python3 checks/axiom_audit.py THM1 THM2 ...

Pass every theorem printed below. Exit 0 iff Lean reported no error, each named theorem
has a report, and each depends only on `propext`, `Classical.choice`, `Quot.sound`.
Any other name (e.g. one standing for Ferrero–Washington) is the answer to C1's first question.
-/
import RiemannHypothesis  -- FILL IN: the archive's root module

#print axioms RiemannZetaZerosOnLine  -- FILL IN
#print axioms DirichletLZerosOnLine   -- FILL IN
