# Spec Delta

## ADDED Requirements

### Requirement: Spike strings
The extraction spike title, run control, variant names, summary labels, and the DEBUG toggle SHALL have German and English values in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each new spike key has a translated German value and a translated English value
