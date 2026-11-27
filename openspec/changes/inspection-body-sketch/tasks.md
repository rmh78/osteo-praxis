# Tasks

## 1. Pin model

- [x] 1.1 Add `InspectionPin`, the category registry, coordinate clamping, and Front, Back, and Side patient-side defaults. Verify with `InspectionGeometryTests` and `InspectionPinsCodecTests`.
- [x] 1.2 Persist pins, direction, posture, breathing, and skin on `Appointment`. Leave `StoreSchemaMark` at `c03` and keep `visualFindingsNote`. Verify with `InspectionStoreTests`.

## 2. Step 2

- [x] 2.1 Replace the placeholder with the body sketch, pin rows, and global fields in German and English. Verify with `python3 scripts/check-string-catalog.py` and `InspectionUITests` on the iPad Air 11-inch (M4) simulator. This Mac has the iOS 27.0 runtime. iOS 27.2 is not installed.
- [x] 2.2 Capture `docs/screenshots/inspection-body-sketch/inspection-body-sketch-de.png` and `inspection-body-sketch-en.png` from that simulator. Each shot shows a pin and filled global fields.

## 3. Specs

- [x] 3.1 Add the change `inspection-body-sketch` and record it on the roadmap. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict` and `sh scripts/check-network.sh`.

## 4. Clinical figures

- [x] 4.1 Replace the drawn outline with the six template images and a female or male choice stored on the appointment. An empty value stays female, and pins keep their coordinates. Verify with `InspectionStoreTests`, `assetNameResolvesEveryFigureAndView`, and `InspectionUITests`.
