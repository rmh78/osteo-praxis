# Proposal

## Why

The osteopath already dictates the anamnesis on this iPad during the dictation test. The appointment still expects typed fields. A wrong extraction must not wipe a typed value or force a second dictation. Instant swipe delete on a patient or an appointment is too easy to trigger.

## What Changes

- Add `AppointmentNote` as the value type for the eight anamnesis fields, dictated markers, pending offers, the follow-up update, and stored transcripts. Prefill writes empty fields and keeps typed text with an offer. Edit, confirm, accept, and dismiss are pure functions. A second dictation appends a transcript and never concatenates field text.
- Persist those columns on `Appointment` with SwiftData defaults so a C03 store still opens. Do not change `StoreSchemaMark`. Do not retire C03 stores. Audio is not stored.
- Extract the shared recording cycle into `DictationEngine`. `DictationSession` keeps ratings and test-set navigation and still cancels on interruption. `AppointmentDictation` keeps the transcript on interruption, then deletes the audio. Cancel still deletes without a transcript.
- When the model cannot extract, save the transcript and leave the fields for manual entry. Microphone denied uses the existing message and a Settings button.
- On the anamnesis step, show Record and Stop, read-only transcripts, a dictated caption with confirm, and accept or dismiss for an offer. Follow-up uses the same control for `updateSinceLast` and leaves the previous anamnesis read-only.
- Replace swipe delete on the patient list with archive. Archived patients are hidden unless the list is toggled. Patient detail and the appointment screen delete only after a confirmation that states the appointment count.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `voice-dictation`: Appointment dictation shares the recording engine. Audio is deleted after recognition. The appointment stores text only.
- `patients`: Archive hides a patient. Confirmed delete states the appointment count and still cascade-deletes appointments.
- `ai-structuring`: Empty fields take a kept proposal. Non-empty fields keep their text and show an offer. Model unavailable still stores the transcript.
- `localization`: New appointment dictation, archive, and delete strings ship in German and English.

## Impact

- The practice flow gains a mic on the anamnesis step. The dictation test stays behind the internal channel and `-uiTestDictationRoot`.
- UI tests use `-uiTestFixtures` and fictional seed patients only. `-uiTestModelUnavailable` keeps speech ready and turns the model off. `-uiTestUnavailable` stays the dictation-test flag for speech asset missing and model off.
- No network, no iCloud, no diagnosis, no red-flag detection, no free-form summary, and no body sketch.

## Non-goals

- Calendar, billing, consent, episodes, a body sketch, and iCloud.
- A diagnosis, a red-flag alert, or a treatment suggestion.
- Live volatile text while speaking, and a keep-audio control.
