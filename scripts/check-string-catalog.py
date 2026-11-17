#!/usr/bin/env python3
import json
import sys
from pathlib import Path

path = Path("OsteoPraxis/Localizable.xcstrings")
catalog = json.loads(path.read_text(encoding="utf-8"))
missing = []
for key, entry in catalog.get("strings", {}).items():
    localizations = entry.get("localizations", {})
    for language in ("de", "en"):
        unit = localizations.get(language, {}).get("stringUnit", {})
        if unit.get("state") != "translated" or not unit.get("value"):
            missing.append(f"{key} missing {language}")
if missing:
    print("\n".join(missing))
    sys.exit(1)
print(f"{len(catalog.get('strings', {}))} keys have de and en")
