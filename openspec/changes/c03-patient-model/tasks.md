# Tasks

## 1. Model and migration

- [x] 1.1 Add `Patient` and `Appointment` with the cascade and nullify delete rules. Verify with `createEditAndSearchPatients`, `deletingAPatientDeletesAppointmentsAndDeletingAnAppointmentKeepsThePatient`, and `followUpCopiesThePreviousAnamnesisAsReadOnlyText`.
- [x] 1.2 Retire an unmarked store and remove `audioKept`. Verify with `unmarkedStoreIsRetiredAndAMarkedStoreStays` and `csvIncludesTimingsCountsAndEscapedTranscript`.

## 2. Phases and extraction

- [x] 2.1 Require a hypothesis before completion. Verify with `emptyHypothesisBlocksCompletionAndClearsACompletedStatus` and the UI test `testPhasesFollowUpAndHypothesisGateInGerman`.
- [x] 2.2 Keep an out-of-range pain value and drop a directly negated aggravating factor. Verify with `outOfRangePainStaysAProposal` and `keineSchmerzenBeimBueckenDropsTheAggravatingFactor`.

## 3. Screens

- [x] 3.1 Ship the patient list, detail, editor, and appointment steps in German and English. Verify with `python3 scripts/check-string-catalog.py` and the patient UI tests on iPad Air 11-inch (M4), iOS 27.2.
- [x] 3.2 Capture Simulator screenshots: empty list DE, filled list DE, patient detail DE, follow-up DE, visual findings DE, examination DE, therapy DE, pain correction DE, hypothesis required DE, filled list EN, follow-up EN.

## 4. Specs

- [x] 4.1 Add the change `c03-patient-model` and merge the archived C00 dictation-test requirements into `openspec/specs/`. Update the C03 roadmap row. Verify with `OPENSPEC_TELEMETRY=0 npx -y @fission-ai/openspec@2.1.0 validate --all --strict`.
