/-
# C1 axiom audit — run inside the Alpöge RH Lean archive

Copy into the archive's root, replace the import and theorem names with the five headline
theorems (the riemann-rev map names `RiemannZetaZerosOnLine` and `DirichletLZerosOnLine`;
check the archive for the exact identifiers), then:

    lake env lean AxiomAudit.lean | python3 checks/axiom_audit.py

Exit 0 iff each theorem depends only on `propext`, `Classical.choice`, `Quot.sound`.
Any other name (e.g. one standing for Ferrero–Washington) is the answer to C1's first question.
-/
import RiemannHypothesis  -- FILL IN: the archive's root module

#print axioms RiemannZetaZerosOnLine  -- FILL IN
#print axioms DirichletLZerosOnLine   -- FILL IN
