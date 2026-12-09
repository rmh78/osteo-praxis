# Spec Delta

## ADDED Requirements

### Requirement: Extraction tuning strings
The previous-prompt control and the `overlong` match label SHALL have a German value and an English value in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** the previous-prompt key and the `overlong` key each have a translated German value and a translated English value
