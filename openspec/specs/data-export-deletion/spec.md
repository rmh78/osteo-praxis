# data-export-deletion (GDPR) Specification

## Purpose
Let the user export a case or a patient's data and delete a patient, in line with GDPR Art. 15, 17 and 20 and the retention duty.

## Requirements

### Requirement: PDF per case (planned)
The app SHALL export a case as PDF (DE or EN): patient master data, date, the 4 steps incl. working hypothesis and closing conversation, safety checklist with decisions,
techniques, result, audit summary, therapist name. Shared only via the system share sheet on user action.

#### Scenario: Export case
- **WHEN** the user taps Export PDF on a done case
- **THEN** a PDF ≤ 2 MB SHALL be generated in ≤ 3 s and the share sheet SHALL open; the temp file SHALL be deleted after sharing

### Requirement: Full export (Art. 15/20) (planned)
The app SHALL export one patient (PDF + JSON) and the whole database (encrypted ZIP with user-set password, JSON
schema versioned) for backup/portability.

#### Scenario: Round trip
- **WHEN** a full export is imported into an empty install (DEBUG test)
- **THEN** all entities SHALL be restored identically

### Requirement: Deletion (Art. 17) with retention check (planned)
Deleting a patient SHALL require confirmation and SHALL remove all related data (cases, transcripts, audio, PDFs,
consent) locally and from CloudKit. If the latest case is younger than the configured retention period
(default 10 years, open item), the app SHALL warn and require explicit override with reason.

#### Scenario: Delete
- **WHEN** the user confirms deletion
- **THEN** a test query SHALL find no records referencing the patient ID, locally and (if sync on) after sync
