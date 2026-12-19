# Design

## Context

`AppointmentScreen` currently stacks a `Form` with `.frame(maxHeight: 340)` above a second pane for inspection, exam, and the locked checklist. Date, status, and a 2×2 stepper live in that form. `PracticeRoot` already sets `columnVisibility` to `.detailOnly` whenever an appointment is open, including landscape widths that can keep the sidebar.

There is no theme type. Inspection pins use raw `Color(red:)` and fixed system font sizes. Those files stay on an allowlist until PR 2.

## Data shape

`OsteoTheme` is the single token owner.

- Colors come from asset catalog names and are exposed as `ShapeStyle` values such as `Color.osteoCanvas`.
- Spacing is an 8 pt scale.
- Radii are `card` 14, `control` 10, `pill` 999.
- Layout metrics that must follow Dynamic Type use `@ScaledMetric(relativeTo:)`.

`EnvironmentValues.osteoTheme` defaults to `OsteoTheme.standard`.
`EnvironmentValues.osteoLayoutWidth` holds the root container width.
`isWideOsteoLayout` is `osteoLayoutWidth >= 900`.

Rejected alternative: pass width and theme as explicit view parameters. That threads the same values through every appointment child and duplicates the breakpoint check.

## Appointment shell

The navigation title is the patient name. `navigationSubtitle` is available on the iOS 27 SDK, so the subtitle shows date and status.

A toolbar calendar button opens a popover with the date picker, status control, and first-visit or follow-up label. Existing identifiers `appointment.date`, `appointment.status`, `appointment.kind.first`, and `appointment.kind.followUp` stay on hidden labels in that chrome so current UI tests still find them. The subtitle already shows the date and status.

Complete uses `.borderedProminent` tinted with the theme accent. Delete moves into an overflow toolbar button. A toolbar `Menu` received the tap on this iPadOS 27 simulator and did not present its items. The overflow button opens a confirmation dialog with a destructive Delete action, then the existing delete confirmation alert. The date and status popover opens from the appointment screen and shows the date picker, status control, and visit kind.

The four steps sit in one opaque row under the toolbar. `TabsPickerStyle` exists on iOS 27, but a custom single-row control keeps the current `appointment.step.*` button identifiers and the therapy lock overlay. Each step has a scaled minimum height of 44 pt. The extra `appointment.stepTitle` row is removed. Phase labels inside step content stay for PR 2.

Anamnesis, unlocked therapy, and the locked checklist share one `ScrollView` on `osteoCanvas`, with content in `OsteoCard`. Inspection and exam keep their own internal scrolling and fill the remaining height under the stepper, because those steps already own split panes and pin dragging. The 340 pt form cap is gone for every step.

`SafetyChecklistView` currently emits `Section` views, so it only worked inside a `Form`. The outer sections become a `VStack`. Item rows stay unchanged.

## Layout width

`PracticeRoot` reads its width with `onGeometryChange(for: CGFloat.self)` and writes `osteoLayoutWidth`. When an appointment is open and the width is below 900 pt, the sidebar collapses. At 900 pt and above, the sidebar stays available. Narrow layouts center single-column content at a 720 pt maximum width. Inspection and exam keep the full detail width so their split panes and pin editor stay inside the existing layout checks.

## Liquid Glass

System navigation and toolbar chrome keep the platform material. Cards, fields, chips, and the stepper stay opaque. The app does not set `.glassEffect`, custom toolbar backgrounds, or `.presentationBackground`.

## Token guard

`scripts/check-theme-tokens.py` scans `OsteoPraxis/**/*.swift`. It fails on `Color(red:`, `Color(hex:`, and `.font(.system(size:` outside `OsteoTheme`. The allowlist is:

- `OsteoPraxis/InspectionStep.swift`
- `OsteoPraxis/GeneralExamStep.swift`
- `OsteoPraxis/SafetyChecklistView.swift`

PR 2 removes those files from the allowlist. The Linux CI checks job runs the script.

## Screenshots

UI tests attach appointment-shell screenshots in German and English, portrait and landscape, including the date popover and overflow menu. Files land in `docs/screenshots/design-system-and-appointment-shell/`. Seed patients Ada Beispiel and Theo Müller are the only names used.
