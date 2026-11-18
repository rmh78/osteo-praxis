# Spec Delta

## ADDED Requirements

### Requirement: Dictation test strings
Every dictation-test string, including model availability and store-open failure, SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each dictation-test key has a translated German value and a translated English value
