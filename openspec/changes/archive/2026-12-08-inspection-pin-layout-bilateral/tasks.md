# Tasks

## 1. Marks

- [x] 1.1 Derive bilateral Front and Back marks from one stored point, including clamp and the midline collapse. Verify with `InspectionGeometryTests`.

## 2. Editor and sketch

- [x] 2.1 Put the category menu and the four patient-side choices on one row, in German and English, without ellipsis. Draw the mirror on Front and Back, and the paired badge on Side and on a collapsed midline. Verify with `InspectionUITests` on the iPad Air 11-inch (M4) simulator. This Mac has the iOS 27.0 runtime. iOS 27.2 is not installed.
- [x] 2.2 Capture `docs/screenshots/inspection-pin-layout-bilateral/inspection-pin-layout-bilateral-de.png` and `inspection-pin-layout-bilateral-en.png` from that simulator. Each shot shows the one-row editor and a bilateral pin on both sides of Front.

## 3. Spec

- [x] 3.1 Add the change `inspection-pin-layout-bilateral` and record it on the roadmap. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`, `python3 scripts/check-string-catalog.py`, and `sh scripts/check-network.sh`.
