# Proposal

## Why

PR 29 finished Direction A, but three iPad Air 11-inch layouts still get in the way of documentation. Landscape Step 2 stacks six pin-category chips above the body sketch, which truncates "Schonhaltung / Bewegung" and shrinks the sketch. The follow-up safety checklist puts "Vorherige Angaben" above the current items, so the osteopath scrolls past prior answers before recording this visit. The patient-list title "Patienten" truncates because Settings, Add, and More share the sidebar toolbar.

## What Changes

- In a wide layout, keep only the figure and view segmented controls above the Step 2 body sketch. Move the six category chips to a two-column grid at the top of the right column.
- Keep every category label fully visible in German and English, in portrait and landscape.
- In a wide layout, show the safety checklist items and the four decision cards on the left, and the previous visit's answers on the right when they exist.
- Keep the narrow safety checklist in one column with a 720 pt maximum.
- Move Settings into the patient-list overflow menu so the sidebar title "Patienten" / "Patients" stays fully visible. Keep Add and More in the top bar.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `case-workflow`: Wide Step 2 gives the body sketch most of the left card. Category chips sit on the right and do not truncate.
- `safety-checklist`: Wide follow-up checklists use two columns. Current answers stay on the left. Previous answers sit on the right.
- `patients`: The patient-list toolbar keeps Add and More. Settings opens from More.
- `design-system`: Wide documentation layouts keep the 900 pt breakpoint. Narrow layouts stay single column.
- `localization`: The patient-list overflow label exists in German and English.

## Impact

- Documentation fields, gates, dictation, and persistence stay the same.
- This change stays documentation-only. It does not generate diagnoses, red-flag alerts, or treatment suggestions.
- Phase 1 and Phase 3 headings stay unchanged.
- Screenshots use the synthetic seed patients Ada Beispiel and Theo Müller.

## Non-goals

- Liquid Glass on cards, inputs, chips, sheets, or popovers.
- Network calls, real patient data, or MDR-regulated suggestions.
- Changing the "Phase 1. Anamnese und Befunde" or "Phase 3. Behandlung und Ergebnis" headings.
