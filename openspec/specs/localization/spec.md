# localization Specification

## Purpose
Ship every UI string and the PDF output in German (development language) and English, enforced by a missing-key check in CI.

## Requirements

### Requirement: DE and EN
All UI strings, PDFs and catalogs SHALL exist in German (development language) and English via String Catalog;
the app follows the system language with an in-app override.

#### Scenario: Missing translation fails CI
- **WHEN** a string key lacks DE or EN
- **THEN** the CI localization check SHALL fail

### Requirement: Domain terms not translated
Notation (FRS, NSR, HVT, SSB, Barré) SHALL be identical in both languages. A spinal chip SHALL keep the segment and the motion code, and SHALL use a short side token.

#### Scenario: EN UI
- **WHEN** the UI language is English and the user stores L4, FRS, and right
- **THEN** the chip SHALL read "L4 FRS R", with FRS unchanged and the side as the short token

#### Scenario: German chip
- **WHEN** the user stores L4, FRS, and right and the language is German
- **THEN** the chip SHALL read "L4 FRS re"

### Requirement: Dictation test strings
Every dictation-test string, including model availability and store-open failure, SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each dictation-test key has a translated German value and a translated English value

### Requirement: General exam strings
Every string added for the system grid, test rows, spinal chips, leading system, dysfunction rows, and the step status SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value

### Requirement: Lock and failure strings
The lock screen, the dictation failures, the discard and delete actions, and the export note SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value

### Requirement: Lock biometry strings
The lock screen SHALL have German and English text for Touch ID, Face ID, Optic ID, passcode-only unlock, the missing-passcode explanation, and the Settings button. `NSFaceIDUsageDescription` SHALL have German and English text.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value

### Requirement: Test-set strings
The test-set list, the read-aloud prompt, the expected and extracted labels, the five match states, and the extraction-status heading SHALL have German and English values in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each new test-set key has a translated German value and a translated English value

### Requirement: Spike strings
The extraction spike title, run control, variant names, summary labels, and the DEBUG toggle SHALL have German and English values in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each new spike key has a translated German value and a translated English value

### Requirement: Extraction tuning strings
The previous-prompt control and the `overlong` match label SHALL have a German value and an English value in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** the previous-prompt key and the `overlong` key each have a translated German value and a translated English value

### Requirement: Spike summary heading states the pass rule
The spike summary heading SHALL have a German value and an English value. The English value SHALL say that a pass is a match where a value is expected. The German value SHALL say that a pass is a Treffer bei gesetztem Soll.

#### Scenario: Catalog
- **WHEN** the string catalog is checked
- **THEN** `spike.summary` is "Passed: matches where a value is expected" in English and "Bestanden: Treffer bei gesetztem Soll" in German

### Requirement: Patient and appointment strings
Every string added for the patient list, the patient editor, the appointment steps, the follow-up reference, the hypothesis gate, and the pain correction SHALL have German and English text.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value

### Requirement: Appointment dictation and archive strings
Every string added for appointment dictation, dictated captions, offers, model unavailable, microphone denied, archive, unarchive, and confirmed delete SHALL have German and English text. Existing keys SHALL be reused when the wording already exists.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value

#### Scenario: Dictated caption
- **WHEN** a field is dictated and the system language is German
- **THEN** the caption reads Diktiert

#### Scenario: Dictated caption in English
- **WHEN** a field is dictated and the system language is English
- **THEN** the caption reads Dictated

### Requirement: Eight anamnesis fields stay labeled
Phase 1 SHALL show the existing field name above each of the eight anamnesis fields. The name SHALL stay visible when the field is empty, typed, dictated, or showing a proposal. That name SHALL be the field's accessibility label. A typed value that the osteopath owns SHALL be captioned "Deine Eingabe" in German and "Your entry" in English. A pending proposal SHALL be captioned "Vorschlag aus Diktat" in German and "Dictation proposal" in English.

#### Scenario: Empty field in German
- **WHEN** phase 1 is open in German and a field has no text
- **THEN** the field name is visible, including "Seit wann" for since-when

#### Scenario: Empty field in English
- **WHEN** phase 1 is open in English and a field has no text
- **THEN** the field name is visible, including "Since when"

#### Scenario: Typed value and proposal
- **WHEN** a field keeps the osteopath's text and shows a proposal
- **THEN** the field name, "Deine Eingabe" or "Your entry", and "Vorschlag aus Diktat" or "Dictation proposal" are all visible

### Requirement: Spike cohort labels
The spike summary heading, the baseline cohort label, the practice cohort label, the total label, and the drop label SHALL each have a translated German value and a translated English value. The heading SHALL say that the score counts matches where a value is expected.

#### Scenario: Catalog
- **WHEN** the string catalog check runs
- **THEN** those keys have a translated German value and a translated English value

### Requirement: Spike run and metric strings
The run control SHALL say that it starts both variants. Mean latency, p95 latency, and peak memory SHALL each have a translated German value and a translated English value.

#### Scenario: German run control
- **WHEN** the UI language is German
- **THEN** the run control reads `Beide Varianten starten`

#### Scenario: English run control
- **WHEN** the UI language is English
- **THEN** the run control reads `Run both variants`

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** `spike.run`, `spike.metric.meanLatency`, `spike.metric.p95Latency`, and `spike.metric.peakMemory` each have `state: translated` for German and for English

### Requirement: Patient gender strings
The patient editor gender label and the Female, Male, and Not specified values SHALL have German and English text in the string catalog. German SHALL use `Geschlecht`, `Frau`, `Mann`, and `Keine Angabe`. English SHALL use `Gender`, `Female`, `Male`, and `Not specified`.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** `patient.gender`, `patient.gender.female`, `patient.gender.male`, and `patient.gender.notSpecified` each have a translated German value and a translated English value

#### Scenario: German editor
- **WHEN** the patient editor is open in German
- **THEN** the gender control shows Frau, Mann, and Keine Angabe

#### Scenario: English editor
- **WHEN** the patient editor is open in English
- **THEN** the gender control shows Female, Male, and Not specified

### Requirement: Inspection strings
Every string added for the body sketch, the six pin categories, patient side, inspection direction, the posture chip, breathing, skin, and pin editing SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value

#### Scenario: Patient side in German
- **WHEN** step 2 is open in German and a pin row is visible
- **THEN** the side control is labelled "Patientenseite"

#### Scenario: Patient side in English
- **WHEN** step 2 is open in English and a pin row is visible
- **THEN** the side control is labelled "Patient side"

### Requirement: Safety checklist strings
Every string added for the safety checklist, the static hint, the decision, the follow-up confirmation, and
the settings editor SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value

#### Scenario: Marker in German
- **WHEN** the checklist is open and the system language is German
- **THEN** the header marker reads App-Zusatz

#### Scenario: Marker in English
- **WHEN** the checklist is open and the system language is English
- **THEN** the header marker reads App addition

### Requirement: Appointment shell strings
Every string added for the appointment overflow menu, the date and status editor, and the shortened complete action SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each appointment-shell key has a translated German value and a translated English value

#### Scenario: Complete in German
- **WHEN** an appointment is open and the system language is German
- **THEN** the primary toolbar action reads Abschließen

#### Scenario: Complete in English
- **WHEN** an appointment is open and the system language is English
- **THEN** the primary toolbar action reads Complete

### Requirement: Direction A remaining-surface strings
Every string added for Save & Start First Appointment, the selected safety-decision badge, and the treatment note field SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** `patient.saveAndStartFirst`, `safety.decision.selected`, and `appointment.treatment.note` each have a translated German value and a translated English value

#### Scenario: German start action
- **WHEN** the create-patient editor is open and the system language is German
- **THEN** the secondary create action reads Speichern & Ersttermin starten

#### Scenario: English start action
- **WHEN** the create-patient editor is open and the system language is English
- **THEN** the secondary create action reads Save & Start First Appointment

### Requirement: Patient list overflow strings
The patient-list overflow label SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** `patient.more` has a translated German value and a translated English value

#### Scenario: German overflow
- **WHEN** the patient list is open and the system language is German
- **THEN** the overflow control is labelled "Mehr"

#### Scenario: English overflow
- **WHEN** the patient list is open and the system language is English
- **THEN** the overflow control is labelled "More"
