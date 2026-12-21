# Spec Delta

## ADDED Requirements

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
