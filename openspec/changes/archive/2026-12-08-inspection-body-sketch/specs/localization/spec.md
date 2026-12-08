# Spec Delta

## ADDED Requirements

### Requirement: Inspection strings
Every string added for the body sketch, the female and male figures, the six pin categories, patient side, inspection direction, the posture chip, breathing, skin, and pin editing SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value

#### Scenario: Patient side in German
- **WHEN** step 2 is open in German and a pin row is visible
- **THEN** the side control is labelled "Patientenseite"

#### Scenario: Patient side in English
- **WHEN** step 2 is open in English and a pin row is visible
- **THEN** the side control is labelled "Patient side"
