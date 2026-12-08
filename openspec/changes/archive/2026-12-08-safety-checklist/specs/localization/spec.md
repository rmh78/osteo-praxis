# Spec Delta

## ADDED Requirements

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
