# Spec Delta

## ADDED Requirements

### Requirement: Variant C spike strings
The variant C section, the two C variant names, download, delete, advertised size, download progress, ready state, failed state, Simulator banner, metric labels, and the run control SHALL each have a translated German value and a translated English value. The run control SHALL NOT say that it starts only both variants A and B.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each new `spike.*` key has `state: translated` for German and for English

#### Scenario: Run control
- **WHEN** the UI language is German or English
- **THEN** the run control does not claim that it starts only both variants
