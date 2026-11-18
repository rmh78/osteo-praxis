#!/usr/bin/env python3
import json
import sys
from pathlib import Path

catalogs = (
    Path("OsteoPraxis/Localizable.xcstrings"),
    Path("OsteoPraxis/InfoPlist.xcstrings"),
)
missing = []
for path in catalogs:
    catalog = json.loads(path.read_text(encoding="utf-8"))
    count = 0
    for key, entry in catalog.get("strings", {}).items():
        count += 1
        localizations = entry.get("localizations", {})
        for language in ("de", "en"):
            unit = localizations.get(language, {}).get("stringUnit", {})
            if unit.get("state") != "translated" or not unit.get("value"):
                missing.append(f"{path.name}: {key} missing {language}")
    print(f"{path.name}: {count} keys")
if missing:
    print("\n".join(missing))
    sys.exit(1)
print("de and en are present")
