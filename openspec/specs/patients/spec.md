# patients Specification

## Purpose
Manage patient master data and the GDPR Art. 9 consent record, and give a read-only overview of the patient's own prior documentation.

## Requirements

### Requirement: Patient record
The app SHALL let the user create, edit, search, and archive patients. Each patient SHALL have one name, a date of birth, an optional contact note, and created and updated timestamps. The list SHALL show an empty state when there are no patients. Search SHALL be case-insensitive and diacritic-insensitive, and a query SHALL match the start of the name or the start of a word in the name. The patient editor SHALL use opaque Direction A cards. Saving a new patient SHALL select that patient.

#### Scenario: Create patient
- **WHEN** the user enters a name and a date of birth and taps Save
- **THEN** the patient SHALL appear in the list and SHALL be selected

#### Scenario: Search
- **WHEN** the user types "Mül"
- **THEN** a patient named "Müller" SHALL remain visible and a patient named "Ada Beispiel" SHALL NOT

#### Scenario: Empty list
- **WHEN** the store has no patients
- **THEN** the list SHALL show the empty state in the system language

### Requirement: Patient gender
Each patient SHALL have a gender of Female, Male, or Not specified. A new patient SHALL default to Not specified. The patient editor SHALL expose gender for create and edit.

#### Scenario: Save gender
- **WHEN** the user sets gender to Female, Male, or Not specified and taps Save
- **THEN** the stored patient SHALL keep that gender

### Requirement: Consent record (GDPR Art. 9) (planned)
Each patient SHALL have a consent record (date, version of consent text, how obtained: paper/signature on iPad,
optional scanned/signed PDF). Starting a case for a patient without valid consent SHALL show a blocking
prompt offering "Record consent now".

#### Scenario: Missing consent
- **WHEN** the user starts a case for a patient without consent
- **THEN** the app SHALL show the consent prompt before step 1 opens

### Requirement: Patient overview (planned)
The patient detail SHALL show: master data, consent status, episodes, appointment history (newest first),
last documented findings/techniques (read-only), and a link to trends.

#### Scenario: Prior documentation visible
- **WHEN** the user opens a patient with previous cases
- **THEN** the last case's working hypothesis and techniques SHALL be shown as read-only summary with date

### Requirement: Archive instead of swipe delete
The patient list SHALL NOT delete a patient from a destructive full swipe. Trailing swipe SHALL archive the patient. Archive MAY complete as a full swipe because it is reversible. A toolbar toggle SHALL switch the list to archived patients.

#### Scenario: Archive hides the patient
- **WHEN** `showArchived` is false and a patient has `archivedAt` set
- **THEN** `PatientListFilter.visible` SHALL omit that patient

#### Scenario: Unarchive
- **WHEN** an archived patient is unarchived
- **THEN** the patient SHALL appear in the default list and SHALL NOT appear in the archived list

#### Scenario: Archived list
- **WHEN** `showArchived` is true
- **THEN** the list SHALL show only archived patients and search SHALL still apply

### Requirement: Confirmed patient delete
Patient detail SHALL present Delete. Confirming SHALL cascade-delete the patient's appointments. The confirmation text SHALL include `PatientDeletion.appointmentCount`.

#### Scenario: Count in the dialog
- **WHEN** the osteopath deletes Ada Beispiel, who has two appointments
- **THEN** the confirmation dialog is `patient.delete.confirm`, the action is `patient.delete.confirm.action`, and the label contains `2`

### Requirement: Confirmed appointment delete
The appointment screen SHALL present Delete with a confirmation. Confirming SHALL delete that appointment row only. The appointment list SHALL NOT offer instant swipe delete.

#### Scenario: Delete one appointment
- **WHEN** the osteopath confirms appointment delete
- **THEN** that row is gone and the patient remains

### Requirement: Sample patient gender
The synthetic seed SHALL set Ada Beispiel to Female and Theo Müller to Male.

#### Scenario: Seed genders
- **WHEN** the sample seed is installed
- **THEN** Ada Beispiel SHALL be Female and Theo Müller SHALL be Male

### Requirement: Sample patient build flag
A TestFlight build SHALL compile the fictional seed patients and SHALL install them when the store is empty.
An App Store build SHALL NOT contain that fixture. The fixture SHALL be compiled only when the build
configuration defines `SAMPLE_PATIENT`. The Release configuration SHALL NOT define that flag.

#### Scenario: TestFlight store is empty
- **WHEN** a TestFlight build launches with an empty store
- **THEN** the fictional sample patient and the example appointment data SHALL be present

#### Scenario: App Store archive
- **WHEN** the app is archived with the Release configuration
- **THEN** the sample patient fixture SHALL NOT be part of the binary

### Requirement: Patient list toolbar title
The patient-list title SHALL render fully as "Patienten" in German and "Patients" in English, in portrait and landscape. The top bar SHALL keep Add and More. Settings SHALL open from More.

#### Scenario: Landscape title
- **WHEN** the patient list is visible on iPad Air 11-inch landscape
- **THEN** the sidebar title SHALL show "Patienten" or "Patients" in full

#### Scenario: Settings from More
- **WHEN** the user opens More on the patient list and taps Settings
- **THEN** the settings screen SHALL open
