# Spec Delta

## ADDED Requirements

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
