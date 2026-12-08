# Spec Delta

## ADDED Requirements

### Requirement: Test-set strings
The test-set list, the read-aloud prompt, the expected and extracted labels, the five match states, and the extraction-status heading SHALL have German and English values in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each new test-set key has a translated German value and a translated English value
