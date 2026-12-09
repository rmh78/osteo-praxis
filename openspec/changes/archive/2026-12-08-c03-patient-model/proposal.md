# Proposal

## Why

Documentation has to belong to one appointment for one patient. The dictation test can stay, and the practice flow starts at the patient list.

## What Changes

- Add a local patient and appointment record. The osteopath picks a patient, then an appointment or "Create appointment now", then works in four steps.
- Map those steps onto three phases. Phase 1 is anamnesis and findings (the eight dictation fields, free text, a visual-findings text field, and the general examination with the main symptom). Phase 2 is the osteopath's own working hypothesis, required before the appointment can be completed. Phase 3 is treatment text and a better, same, or worse change for this session.
- On a follow-up, show the previous anamnesis as read-only text and an empty editable "update since last time" field. Do not copy the old text into the editable fields.
- Keep every dictation field visible and editable. A pain integer outside 0...10 stays on screen for correction. The prompt sentinel -1 still means no score was stated.
- Drop an aggravating factor that `kein` or `keine` directly negates, including "keine Schmerzen beim Bücken".
- Retire an on-disk store that has no C03 schema mark. Those rows are dictation-test data. Remove the always-false `audioKept` column from the trial model and the CSV.
- Merge the archived C00 dictation-test requirements into `openspec/specs/`. The old keep-audio control stays removed. The spec now says the recording is always deleted and the CSV has no `audioKept` column.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `patients`: The C03 record is name, date of birth, and an optional contact note, with search and an empty list.
- `case-workflow`: One appointment owns the documentation. Four steps map onto three phases. "Create appointment now" opens the session.
- `working-hypothesis`: The hypothesis is the osteopath's own text and is required before completion. The app does not suggest a diagnosis.
- `treatment-result`: Phase 3 stores treatment text and a change assessment for this session. No technique catalog.
- `examination-findings`: Step 2 is a text field. A body sketch is out of this change.
- `ai-structuring`: An out-of-range pain value stays visible. A directly negated aggravating factor is dropped.
- `localization`: The new screens have German and English strings.
- `voice-dictation`: The trial CSV no longer has an `audioKept` column.

## Impact

- The app opens on the patient list after unlock. The dictation test stays available behind `-uiTestDictationRoot` and, on an internal build, behind a button.
- UI tests for the patient flow use fictional seed patients only.
- No network, no analytics, no iCloud, no calendar sync, and no billing.
- The app still only stores what the osteopath writes. It does not generate a diagnosis, a red flag, or a treatment suggestion.

## Non-goals

- Consent, episodes, a safety checklist, a technique catalog, a body sketch, audit history, and exam timers.
- Calendar sync, billing, and iCloud.
- A rule engine or any suggested diagnosis. That stays outside the EU MDR boundary for this app.
