# Spec Delta

## ADDED Requirements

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
