# Proposal

## Why

Step 3 is still the old free-text examination. The osteopath needs the school grid, her own test rows, and a working hypothesis that actually blocks finishing.

## What Changes

- Replace the Step 3 text fields with a full-width exam: inspection reviewed, the ten-system grid, test rows, spinal chips, a leading-system picker, and the working hypothesis.
- Keep a system open until its quick test is filled. The stepper lists those systems and stays movable.
- A test row without a patient side stays incomplete, so Step 3 is not done.
- Store each spinal chip as segment, motion, and side, and show the short form.
- Block "Termin abschließen / Complete appointment" while the hypothesis text is empty, and move to that field.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `examination-findings`: Step 3 records the ten systems, sided test rows, spinal chips, and an empty leading system.
- `working-hypothesis`: The hypothesis section holds the required text, ranked dysfunction rows, optional time order, and catalog autocomplete.
- `case-workflow`: An empty hypothesis keeps the case open and shows the missing-hypothesis message on Step 3.
- `localization`: The new exam strings exist in German and English. The spinal chip uses a short side token.

## Impact

- One `examJSON` column on `Appointment`, default empty. The hypothesis string stays where it is. `StoreSchemaMark` stays `c03`.
- Custom pattern and structure names live in UserDefaults. They are not read from other appointments.
- UI tests use the fictional seed patients only.

## Non-goals

- Templates, the global exam sheet, NRS, ROM, the radiating neuro-test block, symptom-area carry-over, and follow-up delta.
