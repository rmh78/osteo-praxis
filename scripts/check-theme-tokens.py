#!/usr/bin/env python3
"""Fail when Swift views introduce raw colors or fixed system font sizes outside the theme."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCAN_ROOT = ROOT / "OsteoPraxis"
FORBIDDEN = (
    "Color(red:",
    "Color(hex:",
    ".font(.system(size:",
)
# Step 1-4 and Safety Checklist still own local drawing. PR 2 removes these files.
ALLOWLIST = {
    SCAN_ROOT / "InspectionStep.swift",
    SCAN_ROOT / "GeneralExamStep.swift",
    SCAN_ROOT / "SafetyChecklistView.swift",
}


def main() -> int:
    violations: list[str] = []
    for path in sorted(SCAN_ROOT.rglob("*.swift")):
        if path in ALLOWLIST:
            continue
        if path.name == "OsteoTheme.swift":
            continue
        text = path.read_text(encoding="utf-8")
        for line_number, line in enumerate(text.splitlines(), start=1):
            stripped = line.strip()
            if stripped.startswith("//"):
                continue
            for token in FORBIDDEN:
                if token in line:
                    relative = path.relative_to(ROOT)
                    violations.append(f"{relative}:{line_number}: {token}")
    if violations:
        print("theme token guard failed:")
        print("\n".join(violations))
        return 1
    print("theme token guard passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
