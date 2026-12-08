# Spec Delta

## ADDED Requirements

### Requirement: Lock biometry strings
The lock screen SHALL have German and English text for Touch ID, Face ID, Optic ID, passcode-only unlock, the missing-passcode explanation, and the Settings button. `NSFaceIDUsageDescription` SHALL have German and English text.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value
