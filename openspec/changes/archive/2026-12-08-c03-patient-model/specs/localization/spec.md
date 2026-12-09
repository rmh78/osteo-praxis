# Spec Delta

## ADDED Requirements

### Requirement: Patient and appointment strings
Every string added for the patient list, the patient editor, the appointment steps, the follow-up reference, the hypothesis gate, and the pain correction SHALL have German and English text.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value
