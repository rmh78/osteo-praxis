# patients Specification

## Purpose
Manage patient master data and the GDPR Art. 9 consent record, and give a read-only overview of the patient's own prior documentation.

## Requirements

### Requirement: Patient record
The app SHALL let the user create, edit, search and archive patients with: first name, last name,
date of birth, sex (optional), phone, e-mail, address (optional), occupation, notes.
Required: last name, first name, date of birth.

#### Scenario: Create patient
- **WHEN** the user enters first name, last name and date of birth and taps Save
- **THEN** the patient SHALL appear in the patient list sorted by last name within 200 ms

#### Scenario: Search
- **WHEN** the user types ≥ 2 characters in the search field
- **THEN** the list SHALL filter by name prefix (diacritic- and case-insensitive, "Mül" matches "Müller")

### Requirement: Consent record (GDPR Art. 9)
Each patient SHALL have a consent record (date, version of consent text, how obtained: paper/signature on iPad,
optional scanned/signed PDF). Starting a case for a patient without valid consent SHALL show a blocking
prompt offering "Record consent now".

#### Scenario: Missing consent
- **WHEN** the user starts a case for a patient without consent
- **THEN** the app SHALL show the consent prompt before step 1 opens

### Requirement: Patient overview
The patient detail SHALL show: master data, consent status, episodes, appointment history (newest first),
last documented findings/techniques (read-only), and a link to trends.

#### Scenario: Prior documentation visible
- **WHEN** the user opens a patient with previous cases
- **THEN** the last case's working hypothesis and techniques SHALL be shown as read-only summary with date
