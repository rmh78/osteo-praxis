# Proposal

## Why

Step 2 still stores visual findings as one text field and tells the osteopath that a body sketch comes later. Inspection is the place where posture, scars, skin, swelling, tissue, and guarding are located on the body. A text box does not keep that location.

## What Changes

- Replace the Step 2 placeholder with an iPad layout. The body sketch leads, or sits on top when the width is compact. Finding rows and the global inspection fields follow.
- Show three views, Front, Back, and Side, on a female or male clinical figure. The figure defaults to female. Switching it keeps the pins. Front and Back label the patient-side edges. Side is one neutral profile and has no R or L edge labels.
- Place a pin by tapping the active view. Each pin stores the view, normalized coordinates, one of six categories, patient side, and an optional note. Dragging moves the pin. The row can edit or delete it.
- On Front and Back, suggest patient side from the horizontal position. On Side, leave patient side unset until the osteopath chooses it.
- Add inspection direction, an optional posture chip, breathing, and skin. Keep the existing visual-findings note.
- Store the new fields on the current appointment row. Do not change the schema mark. An older appointment keeps its visual-findings note and starts with no pins.
- Do not show standing, sitting, or supine tabs.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `examination-findings`: Step 2 records pins on a body sketch and the inspection fields named above. Position tabs are not shown.
- `localization`: Every new inspection string ships in German and English.

## Impact

- Step 2 of an appointment changes for every visit. The other three steps stay as they are.
- The practice store gains string columns with defaults. `StoreSchemaMark` stays `c03`.
- The app records what the osteopath enters. It does not score, interpret, or suggest a finding. That keeps the documentation-only MDR boundary.

## Non-goals

- Position tabs, Apple Pencil drawing, and the rest of C07 (school-order anamnesis, the system grid, and laterality on test rows).
- A diagnosis, a red-flag alert, or a treatment suggestion.
