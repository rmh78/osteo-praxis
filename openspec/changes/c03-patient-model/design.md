# Design

## Context

C02 stores dictation trials in one SwiftData store with file protection `.complete`, excluded from backup. The practice flow needs a patient and one appointment that owns the note. The four steps the osteopath already uses stay on screen. The stored record has three phases.

Two shapes were compared. Separate phase tables give each phase its own delete rule and make the screen assemble three objects. One `Appointment` row owns every field, so one delete removes the note and the screen reads one object. The one-row shape is the one to build.

## Data model

`Patient`

- `patientID: UUID`
- `name: String`
- `dateOfBirth: Date`
- `contactNote: String`, empty when omitted
- `createdAt`, `updatedAt`
- `appointments: [Appointment]`, cascade delete

`Appointment`

- `appointmentID: UUID`
- `patient: Patient?`, nullify when the appointment is deleted
- `startsAt: Date`
- `statusRaw`: `planned`, `inProgress`, or `completed`
- `createdAt`, `updatedAt`
- Phase 1: `chiefComplaint`, `sinceWhen`, `trigger`, `localisation`, `painText`, `character`, `aggravatingFactors`, `relievingFactors`, `anamnesisNote`, `visualFindingsNote`, `examinationNote`, `mainSymptom`
- Follow-up: `isFollowUp`, `priorAnamnesisJSON` (a copy taken at creation), `updateSinceLast`
- Phase 2: `hypothesis`
- Phase 3: `treatmentNote`, `changeAssessmentRaw` (`better`, `same`, `worse`, or empty), `changeNote`

`painText` is the visible pain field. `PainEntry` reads it as empty, a valid integer 0...10, or needs correction. `-1` typed into the field needs correction. The extraction sentinel `-1` still means "no score" and does not fill the field. Any other integer outside 0...10 is stored as text and shown.

## Relationships and delete rules

- Deleting a patient deletes that patient's appointments.
- Deleting an appointment deletes its fields with the row. The patient stays.
- A follow-up does not keep a live link to the previous appointment. It stores `priorAnamnesisJSON` so a later edit of the previous visit does not change the reference.

## Steps and phases

| Step | On screen | Phase |
|---|---|---|
| 1 Anamnesis | Eight dictation fields, free text, and on a follow-up the previous anamnesis plus the update field | 1 |
| 2 Visual findings | One text field. The footer says a body sketch comes later | 1 |
| 3 Examination | General examination, main symptom, and the working hypothesis | 1 and 2 |
| 4 Therapy | Treatment text and the change assessment | 3 |

`AppointmentCompletion.canComplete` is true only when the hypothesis has a non-whitespace character. Completing then sets status to `completed`. Clearing the hypothesis on a completed appointment returns the status to `inProgress`.

"Create appointment now" sets `startsAt` to the current date and status to `inProgress`. "Plan appointment" sets status to `planned`. The first appointment for a patient is not a follow-up. Each later appointment copies the previous appointment's anamnesis into `priorAnamnesisJSON` and leaves the editable fields empty.

## Store migration

`StoreSchemaMark` writes `schema-mark.txt` with the value `c03` next to the store. If the store file exists and the mark does not, the store, `-wal`, and `-shm` move into a `c02-dropped-<uuid>` folder in the same protected directory, and a new store is created. That drops existing dictation trials. They are test data. A marked store is opened as-is. New installs write the mark and do not drop anything.

`DictationTrial` and the CSV no longer have `audioKept`.

The folder stays file protection `.complete` and excluded from backup. CloudKit stays off.

## Extraction

`SchemaMapping.pain` keeps every integer except the sentinel `-1`. `SpanGuard` still refuses to keep a score outside 0...10, and it stores the proposal. `AppointmentAnamnesis.applying` copies that proposal into `painText`. The field shows "Schmerzangabe prüfen" / "Check the pain value".

`NegatedPhrase` drops an aggravating value when the value starts with `kein` or `keine`, or when one of those tokens sits in the four transcript tokens before the value. "keine Schmerzen beim Bücken" drops "beim Bücken". "Schmerzen beim Bücken" keeps it.

## Screens

1. Patient list, empty and filled, with search.
2. Patient editor, add and edit.
3. Patient detail with appointments.
4. Appointment, four steps, including the follow-up reference and the hypothesis-required message.

UI tests launch with fictional names only (`Ada Beispiel`, `Theo Müller`, `Nora Beispiel`).

## Non-goals

No diagnosis suggestion, no rule engine, no technique list, no body sketch, no consent record, no calendar sync, no billing, and no iCloud in this change.
