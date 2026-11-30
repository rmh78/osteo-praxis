# Spec Delta

## ADDED Requirements

### Requirement: General exam strings
Every string added for the system grid, test rows, spinal chips, leading system, dysfunction rows, and the step status SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value

## MODIFIED Requirements

### Requirement: Domain terms not translated
Notation (FRS, NSR, HVT, SSB, Barré) SHALL be identical in both languages. A spinal chip SHALL keep the segment and the motion code, and SHALL use a short side token.

#### Scenario: EN UI
- **WHEN** the UI language is English and the user stores L4, FRS, and right
- **THEN** the chip SHALL read "L4 FRS R", with FRS unchanged and the side as the short token

#### Scenario: German chip
- **WHEN** the user stores L4, FRS, and right and the language is German
- **THEN** the chip SHALL read "L4 FRS re"
