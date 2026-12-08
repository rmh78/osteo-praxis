# Design

## Context

An appointment already stores its documentation on one `Appointment` row. Follow-up anamnesis keeps a JSON snapshot and does not copy the old text into the editable fields. Step 4 is the treatment section. There is no settings screen yet.

The checklist is documentation. Completeness is the only gate.

## Data model

`SafetyRecord` is the value stored in `Appointment.safetyJSON`.

- `snapshotted` distinguishes "not created yet" from "the osteopath removed every item".
- `items` freeze `textDE`, `textEN`, both explanation strings, and an optional answer (`yes`, `no`, `notAssessed`). `nil` means unanswered.
- `decision` and `rationale` belong to the record, not to one item. Any yes uses that one pair.
- `confirmation` holds the prior appointment id, the confirmation time, and a frozen copy of the prior items.

`SafetyChecklist` is pure. JSON is parsed at the boundary. Invalid JSON becomes an unsnapshotted empty record.

`SafetyCatalog` stores the editable list in UserDefaults under `safety.catalog.items`. The first read seeds the 12 defaults. A UI-test launch clears that key so cases do not leak between tests.

`ensureSnapshot` returns an existing snapshot unchanged. A new appointment copies only active items.

The painkiller item ships with the explanation "verfälscht die Schmerzangabe" / "may mask pain reports". Other items have an empty explanation. A custom item is a user-typed pair of titles. The app does not add items from the body region.

## Gate

Step 4 stays on the checklist until `isComplete`. Complete means a confirmation, or a snapshot whose every item has an answer and, when any answer is yes, a decision and a non-empty rationale. An empty active list is complete. The same hint string is shown for every yes. There is no count of yes answers and no color tied to the answer.

Finishing the last required edit while Step 4 is open replaces the checklist with treatment and saves the JSON.

## Follow-up

The prior appointment is the other visit with the latest start. Its answers are shown read-only, with the date, only when that checklist is complete. "Confirm unchanged" is a normal button. It is not selected in advance. Confirming stores the reference and unlocks Step 4 without copying those answers onto the new items. A later answer clears the confirmation.

## Dictation

`ExtractedAnamnesis` has no safety field. `AppointmentAnamnesis.prefill` does not write `safetyJSON`. `unchangedByDictation` returns the same record for any transcript, including "nachts schlimmer".

## Screens

The checklist uses the full width under the stepper, the same pane Step 2 uses for the sketch. Answer controls are a three-part segmented row at 44 points. The header shows "Safe Signs" and "App-Zusatz" / "App addition". Settings is a sheet from the patient list.

## Rejected alternative

Separate SwiftData models for the check, each answer, and the catalog would match the draft entity sketch and add a migration, a relationship, and a second writer for the same appointment. The JSON record already matches `priorAnamnesisJSON` and keeps the snapshot on the visit that owns it.

## Sample patient

`SAMPLE_PATIENT` is a Swift compilation condition. Debug and the `TestFlight` configuration define it on the app and the unit-test bundle. Release does not. The patient names and example notes sit inside that condition, so a Release binary does not contain them.

Debug still installs the seed only when the process has `-uiTestPatientSeed`. A TestFlight launch installs it when the store is empty. `ci_post_clone.sh` selects the `TestFlight` configuration for the archive only when the workflow is `Release to TestFlight`. Any other archive, including an App Store archive, stays on Release.

## Persistence

`safetyJSON` defaults to `""`. `StoreSchemaMark.current` stays `c03`. Existing rows open as not snapshotted and receive the current catalog the first time that appointment is shown.
