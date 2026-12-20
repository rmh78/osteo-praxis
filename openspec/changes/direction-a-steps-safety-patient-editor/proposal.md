# Proposal

## Why

PR 28 shipped Direction A tokens and the appointment shell, but Steps 1–4, the safety checklist, and the patient editor still use raw colors, frameless fields, and stacked system buttons. Portrait and landscape also disagree on column layout. Creating a patient leaves the previous selection in place, so the osteopath cannot start the first appointment from the editor.

## What Changes

- Restyle Steps 1–4 with opaque `OsteoCard` surfaces, `OsteoTextField` inputs, and the shared segmented and chip controls.
- Use `osteoLayoutWidth` so a width of 900 pt or more shows a two-column workspace, and a narrower width shows one column with a 720 pt maximum.
- Replace the three stacked system-state buttons with one compact `OsteoSegmentedControl` row.
- Restyle the safety checklist as opaque cards and give each of the four decisions a visible selected state.
- Restyle `PatientEditor` with Direction A cards and fields. Saving a new patient selects that patient. **Save & Start First Appointment** creates the patient, selects them, creates an in-progress first appointment, and opens Step 1.
- Remove the token-guard allowlist. Every Swift view file now uses theme tokens.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `design-system`: Steps 1–4, the safety checklist, and the patient editor use Direction A. The token-guard allowlist is empty.
- `case-workflow`: Landscape steps use two columns. Saving a new patient selects that patient. The editor can save and open the first appointment on Step 1.
- `patients`: The patient editor uses opaque cards. Create can continue into the first appointment.
- `safety-checklist`: The checklist uses opaque cards. The selected decision has an accent border, accent-soft fill, and a selected badge.
- `localization`: New patient-editor and decision-selected strings exist in German and English.

## Impact

- Documentation fields, gates, dictation, and persistence stay the same.
- This change stays documentation-only. It does not generate diagnoses, red-flag alerts, or treatment suggestions.
- Screenshots use the synthetic seed patients Ada Beispiel and Theo Müller, plus newly typed test names.

## Non-goals

- Liquid Glass on cards, inputs, chips, sheets, or popovers.
- Network calls, real patient data, or MDR-regulated suggestions.
