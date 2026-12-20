# Design

## Context

`AppointmentScreen` hosts Step 1 and Step 4 in one `OsteoCard` with frameless `TextField`s. `InspectionStep` and `GeneralExamStep` still branch on `horizontalSizeClass`, draw with `Color.secondary` and `Color.accentColor`, and keep the token-guard allowlist. `SafetyChecklistView` uses bordered buttons with no selected fill. `PatientEditor` is a `Form` of frameless fields. Saving a new patient dismisses the sheet and leaves `selectedPatientID` unchanged.

## Data shape

Layout ownership stays on the environment.

- `osteoLayoutWidth >= 900` is the wide breakpoint.
- Each migrated step reads that width and chooses two columns or one column.
- Single-column content keeps `maxWidth: 720`.

Patient creation returns a result, not a side effect hidden in the editor.

- `PatientEditor` writes the `Patient`.
- The caller receives the created patient and whether the osteopath asked to start the first appointment.
- `PracticeRoot` sets `selectedPatientID` and, when asked, inserts an in-progress appointment and pushes `AppointmentRoute`.

Rejected alternative: keep selection inside `PatientEditor`. The editor does not own the split-view selection or the appointment path.

## Step layouts

Wide Step 1 puts the dictation card and the prior-visit card on the left. Structured `OsteoTextField`s and the safety answer chips sit on the right.

Wide Step 2 pins the body-sketch card on the left, with figure and view `OsteoSegmentedControl`s. Pin rows and posture fields sit on the right.

Wide Step 3 puts the system-check card on the left. Each system uses one `OsteoSegmentedControl` for not assessed, unremarkable, and finding. Tests and the working hypothesis sit on the right.

Wide Step 4 puts treatment and re-test fields on the left. Follow-up change and the safety confirmation sit on the right. Step 4 keeps one heading.

Narrow layouts stack the same cards in one column.

Inspection category colors stay as RGB values on `InspectionCategoryStyle`. `OsteoTheme` is the only file that turns those values into `Color`. Pin marks use opaque `osteoCard` fills and Dynamic Type fonts.

## Safety decisions

Each of the four decisions is a full-width button with a 44 pt minimum height. The selected decision uses an `osteoAccent` border, an `osteoAccentSoft` fill, and a selected badge. Answer states use `OsteoChoiceChips`.

## Patient editor

The sheet keeps the native Cancel and Save toolbar and does not set `.presentationBackground`. Name is required. Birth date uses `DatePicker`. Contact note is a multiline `OsteoTextField`. Create shows **Save & Start First Appointment**. Edit keeps Save only.

## Token guard

`ALLOWLIST` is empty. `OsteoTheme.swift` remains the only Swift file allowed to construct raw colors.

## Screenshots

UI tests capture PatientEditor, Steps 1–4, and the safety checklist in German and English, portrait and landscape. Files land in `docs/screenshots/direction-a-steps-safety-patient-editor/`.
