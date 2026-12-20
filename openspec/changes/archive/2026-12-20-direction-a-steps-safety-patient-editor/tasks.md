# Tasks

## 1. OpenSpec

- [x] 1.1 Write the design-system, case-workflow, patients, safety-checklist, and localization deltas.

## 2. Shared primitives and steps

- [x] 2.1 Let `OsteoTextField` carry an accessibility identifier. Let `OsteoChoiceChips` accept an optional selection.
- [x] 2.2 Restyle Step 1 and Step 4 as Direction A workspaces with the 900 pt breakpoint.
- [x] 2.3 Restyle Step 2 and Step 3, including the compact three-status system control, and remove raw colors and fixed system font sizes.
- [x] 2.4 Restyle `SafetyChecklistView` with opaque cards and a visible selected decision.

## 3. Patient editor

- [x] 3.1 Restyle `PatientEditor` with `OsteoCard` and `OsteoTextField`.
- [x] 3.2 Select the new patient on Save. Add Save & Start First Appointment.

## 4. Guard and verification

- [x] 4.1 Empty the token-guard allowlist and run `python3 scripts/check-theme-tokens.py`.
- [x] 4.2 Add UI tests for Steps 1–4, the selected safety decision, patient auto-select, and Save & Start First Appointment.
- [x] 4.3 Capture DE and EN portrait and landscape screenshots. Run the build, unit tests, UI tests, string catalog check, network guard, and `openspec validate --all --strict`.
