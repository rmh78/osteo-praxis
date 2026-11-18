# Spec Delta

## ADDED Requirements

### Requirement: Lock and failure strings
The lock screen, the dictation failures, the discard and delete actions, and the export note SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value
