# Design

## Context

C03 stores the eight anamnesis fields on one `Appointment` row and fills them with `AppointmentAnamnesis.applying`. That write always replaced the current text. The dictation test owns recording, transcription, extraction, and audio deletion in `DictationSession`. The patient list full-swipe deletes a patient and every appointment.

C04 needs the same on-device pipeline on the appointment, a write that never clobbers typed text, and a reversible archive instead of instant delete.

## Data model

`AppointmentNote` is a pure value next to `AppointmentAnamnesis`:

- `fields: AnamnesisFields`
- `dictated: Set<AnamnesisField>`
- `offers: [AnamnesisField: String]`
- `updateSinceLast: String`
- `updateDictated: Bool`
- `updateOffer: String?`
- `transcripts: [String]`

`AppointmentAnamnesis.prefill(transcript:outcome:into:followUp:)` returns a new note.

- Always append the trimmed transcript. Never store audio.
- A proposal is a kept SpanGuard value, or for pain only an out-of-range value that `PainEntry` marks `.needsCorrection`. Dropped non-pain proposals are ignored.
- Empty field: write the proposal, insert `dictated`, clear that field's offer.
- Non-empty field: leave the text and `dictated` as they are. Store the proposal in `offers` when it differs.
- `outcome == nil`: append the transcript only.
- Follow-up applies the same empty or non-empty rule to `updateSinceLast` with the whole transcript. It does not write `priorAnamnesisJSON`.
- First visit does not write `updateSinceLast`.

Edit writes the text and removes the field from `dictated` and `offers`. Confirm removes the dictated marker and keeps the text. Accept writes the offer, removes it, and inserts `dictated`. Dismiss removes the offer only. The update field has the same four operations.

`AppointmentAnamnesis.applying` stays the empty-field write so `outOfRangePainStaysAProposal` still passes. It does not overwrite a non-empty field.

The view binds keystrokes through `edit`. Prefill assigns the whole note, so a programmatic write does not clear `dictated`.

## Persistence

New `Appointment` columns use SwiftData defaults. `StoreSchemaMark` stays `c03`. Existing C03 rows open as notes with empty transcripts, no dictated fields, and no offers.

- `transcriptsJSON`, default `"[]"`
- `dictatedFieldsJSON`, default `"[]"`
- `offersJSON`, default `"[]"`, an array of `{field, text}`
- `updateSinceLastDictated`, default `false`
- `updateOffer`, default `""` meaning no offer

`Patient.archivedAt: Date? = nil`. `PatientListFilter.visible(patients:query:showArchived:)` hides archived patients when `showArchived` is false, shows only archived patients when it is true, then applies the existing folded name search and sort.

`PatientDeletion.appointmentCount` is `patient.appointments.count`. Deleting the patient still cascade-deletes appointments. Deleting one appointment deletes that row only.

## Dictation engine

`DictationEngine` owns start, stop, transcribe, extract, interrupt, and delete-after-recognition.

`DictationSession` keeps test-set navigation, ratings, and `TrialDraft`. Its interruption policy is cancel, which deletes the file. Existing unit tests stay on that path.

`AppointmentDictation` is a second `@MainActor @Observable` owner. Its interruption policy is `.keepTranscript`: stop and transcribe what was captured, then delete the audio. Cancel still deletes without a transcript.

`DictationComposition` builds both. `-uiTestFixtures` uses `FixtureSpeech`, `FixtureExtractor`, `AllowedMicrophone`, `IdleCapture`, and `recordsAudio false`. `-uiTestModelUnavailable` keeps speech `.ready` and sets the model to `.appleIntelligenceOff`. `-uiTestUnavailable` is unchanged.

When the model cannot extract, the engine returns the transcript and a nil outcome. The appointment shows `PipelineMessages` for the model and saves the transcript. Fields stay manual.

File protection and `RecordingFolder` stay as they are. The appointment stores text only.

`OsteoPraxisApp` creates `AppointmentDictation` and passes it through `RootView` and `PracticeRoot` into `AppointmentScreen`. The internal test-dictation button stays on `gate.channel == .internal`. It is not shown on the hidden channel.

## Screens

On the anamnesis step, above the eight fields:

- Record and Stop (`appointment.dictate`, `appointment.dictate.stop`). While recording, `appointment.dictation.recording`.
- Model-unavailable copy (`appointment.modelUnavailable`) plus existing `availability.*` keys.
- Microphone denied (`appointment.microphoneDenied`) and Settings (`appointment.openSettings`).
- Read-only transcripts (`appointment.transcript`).
- The existing field name (`appointment.label.<field>`) stays above the text field in every state. That name is the field's accessibility label.
- A value the osteopath owns is captioned `appointment.entry` ("Deine Eingabe" / "Your entry").
- Dictated caption (`appointment.dictated.<field>`) and confirm (`appointment.confirm.<field>`). The text field stays editable.
- A proposal is captioned `appointment.proposal` ("Vorschlag aus Diktat" / "Dictation proposal"), then the offer text (`appointment.offer.<field>`), Accept, and Dismiss.
- Follow-up uses the same control on `appointment.updateSinceLast`. Previous anamnesis stays read-only.

Patient list trailing swipe archives (`patient.archive`, full swipe allowed). Toolbar toggle `patient.showArchived`. Archived rows unarchive (`patient.unarchive`). Patient detail Delete presents `patient.delete.confirm` with the appointment count. Appointment screen Delete presents `appointment.delete.confirm`. Instant swipe delete is removed from both lists.

## Screenshots

`c04-recording-de`, `c04-dictated-de`, `c04-offer-de`, `c04-unavailable-de`, `c04-archive-de`, `c04-delete-de`, `c04-dictated-en`.

Unavailable uses `-uiTestModelUnavailable`. Archive is the patient list with the archive swipe visible. Delete is the confirmation for Ada Beispiel and the label contains `2`. One English shot is the dictated-fields state.

## Alternatives

One `DictationSession` with an appointment mode would mix trial ratings into the practice owner. Two owners of one engine keep the test session's public behaviour and give the appointment its own interruption policy.

Writing offers into the field and asking the osteopath to undo them would force another dictation after a bad extraction. The offer sits beside the typed text instead.

Retiring the C03 store would drop live appointment rows. Defaults on new columns keep those rows.

## Non-goals

No diagnosis suggestion, no red-flag detection, no free-form summary, no body sketch, no iCloud, and no calendar in this change.
