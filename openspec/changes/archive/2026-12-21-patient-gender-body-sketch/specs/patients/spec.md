# Spec Delta

## MODIFIED Requirements

### Requirement: Patient record
The app SHALL let the user create, edit, search, and archive patients. Each patient SHALL have one name, a date of birth, a gender, an optional contact note, and created and updated timestamps. Gender SHALL be Female, Male, or Not specified. A new patient SHALL default to Not specified. The list SHALL show an empty state when there are no patients. Search SHALL be case-insensitive and diacritic-insensitive, and a query SHALL match the start of the name or the start of a word in the name. The patient editor SHALL use opaque Direction A cards and SHALL expose gender for create and edit. Saving a new patient SHALL select that patient.

#### Scenario: Create patient
- **WHEN** the user enters a name and a date of birth and taps Save
- **THEN** the patient SHALL appear in the list and SHALL be selected

#### Scenario: Search
- **WHEN** the user types "Mül"
- **THEN** a patient named "Müller" SHALL remain visible and a patient named "Ada Beispiel" SHALL NOT

#### Scenario: Empty list
- **WHEN** the store has no patients
- **THEN** the list SHALL show the empty state in the system language

#### Scenario: Save gender
- **WHEN** the user sets gender to Female, Male, or Not specified and taps Save
- **THEN** the stored patient SHALL keep that gender

## ADDED Requirements

### Requirement: Sample patient gender
The synthetic seed SHALL set Ada Beispiel to Female and Theo Müller to Male.

#### Scenario: Seed genders
- **WHEN** the sample seed is installed
- **THEN** Ada Beispiel SHALL be Female and Theo Müller SHALL be Male
