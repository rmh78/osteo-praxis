# Spec Delta

## ADDED Requirements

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
