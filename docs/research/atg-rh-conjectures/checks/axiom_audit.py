"""C1 harness: does the formal RH proof take Ferrero–Washington (or anything) as an axiom?

Feed it the output of `lake env lean AxiomAudit.lean` (one `#print axioms` per headline
theorem). Exit status 0 iff every theorem depends only on Lean's three standard axioms.
Run: lake env lean AxiomAudit.lean | python3 axiom_audit.py
"""
from __future__ import annotations

import re
import sys

STANDARD = frozenset({"propext", "Classical.choice", "Quot.sound"})
_HEAD = re.compile(r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)")


def parse(text: str) -> dict[str, frozenset[str]]:
    """theorem name → axioms, from Lean's `#print axioms` output (lists may wrap lines)."""
    flat = " ".join(text.split())
    return {m[1]: frozenset(a.strip() for a in (m[2] or "").split(",") if a.strip())
            for m in _HEAD.finditer(flat)}


def nonstandard(report: dict[str, frozenset[str]]) -> dict[str, frozenset[str]]:
    return {t: ax - STANDARD for t, ax in report.items() if ax - STANDARD}


if __name__ == "__main__":
    report = parse(sys.stdin.read())
    if not report:
        sys.exit("no `#print axioms` output found")
    bad = nonstandard(report)
    for t, ax in sorted(report.items()):
        print(f"{'FAIL' if t in bad else 'ok  '} {t}: {sorted(ax)}")
    sys.exit(1 if bad else 0)
