# Proposal

## Why

The pin editor spends a full row on the four patient-side choices, and a bilateral pin still draws as one icon. On the iPad that row crowds the sketch and the inspection fields, and the sketch does not show that the finding is on both sides.

## What Changes

- Put the category menu and the four patient-side choices on one row in the pin editor. The words stay complete in German and English.
- Draw a bilateral pin on Front and Back at the stored point and at the horizontal mirror. Dragging either icon keeps that icon under the finger and the other icon mirrored. Left, right, and midline draw one icon.
- On Side, and when the two Front or Back points land on the same spot, draw one icon plus a paired badge. Side does not mirror the x coordinate.
- Keep one stored point on the pin. Do not add a column or a second pin.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `examination-findings`: The pin editor row is one line, and a bilateral pin draws a mirrored mark on Front and Back.

## Impact

- Step 2 of an appointment changes for every visit. The stored pin JSON stays the same shape. `StoreSchemaMark` stays `c03`.
- The app still records what the osteopath enters. It does not score, interpret, or suggest a finding.

## Non-goals

- A second stored coordinate, position tabs, Apple Pencil drawing, and any change to the safety checklist.
