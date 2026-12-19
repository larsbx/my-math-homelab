"""C1 harness: does the formal RH proof take Ferrero–Washington (or anything) as an axiom?

Feed it the output of `lake env lean AxiomAudit.lean` (one `#print axioms` per headline
theorem) and name every theorem the file audits. The audit is clean iff Lean reported no
error, every named theorem has a report, and each depends only on Lean's three standard
axioms. Run: lake env lean AxiomAudit.lean 2>&1 | python3 axiom_audit.py THM1 THM2 ...
"""
from __future__ import annotations

import re
import sys
from collections.abc import Sequence
from dataclasses import dataclass

STANDARD = frozenset({"propext", "Classical.choice", "Quot.sound"})
# Names may contain primes (`foo'`), so match lazily up to the `' depends` that follows.
_HEAD = re.compile(r"'(\S+?)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)")
_ERROR = re.compile(r"^.*\berror:.*$", re.MULTILINE)  # Lean: "file:l:c: error: msg"


def parse(text: str) -> dict[str, frozenset[str]]:
    """theorem name → axioms, from Lean's `#print axioms` output (lists may wrap lines)."""
    flat = " ".join(text.split())
    return {m[1]: frozenset(a.strip() for a in (m[2] or "").split(",") if a.strip())
            for m in _HEAD.finditer(flat)}


def nonstandard(report: dict[str, frozenset[str]]) -> dict[str, frozenset[str]]:
    return {t: ax - STANDARD for t, ax in report.items() if ax - STANDARD}


@dataclass(frozen=True)
class Audit:
    report: dict[str, frozenset[str]]
    errors: tuple[str, ...]
    missing: tuple[str, ...]
    nonstandard: dict[str, frozenset[str]]

    @property
    def clean(self) -> bool:
        return not (self.errors or self.missing or self.nonstandard)


def audit(text: str, expected: Sequence[str]) -> Audit:
    if not expected:
        raise ValueError("name every theorem the audit must cover")
    report = parse(text)
    return Audit(report=report,
                 errors=tuple(m.strip() for m in _ERROR.findall(text)),
                 missing=tuple(t for t in expected if t not in report),
                 nonstandard=nonstandard(report))


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit("usage: ... | python3 axiom_audit.py THM1 [THM2 ...]")
    a = audit(sys.stdin.read(), sys.argv[1:])
    for e in a.errors:
        print(f"ERROR   {e}")
    for t in a.missing:
        print(f"MISSING {t}: no `#print axioms` report")
    for t, ax in sorted(a.report.items()):
        print(f"{'FAIL' if t in a.nonstandard else 'ok  '}    {t}: {sorted(ax)}")
    sys.exit(0 if a.clean else 1)
