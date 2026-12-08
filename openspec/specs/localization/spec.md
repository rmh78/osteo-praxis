# localization Specification

## Purpose
Ship every UI string and the PDF output in German (development language) and English, enforced by a missing-key check in CI.

## Requirements

### Requirement: DE and EN
All UI strings, PDFs and catalogs SHALL exist in German (development language) and English via String Catalog;
the app follows the system language with an in-app override.

#### Scenario: Missing translation fails CI
- **WHEN** a string key lacks DE or EN
- **THEN** the CI localization check SHALL fail

### Requirement: Domain terms not translated
Notation (FRS, NSR, HVT, SSB, Barré) SHALL be identical in both languages. A spinal chip SHALL keep the segment and the motion code, and SHALL use a short side token.

#### Scenario: EN UI
- **WHEN** the UI language is English and the user stores L4, FRS, and right
- **THEN** the chip SHALL read "L4 FRS R", with FRS unchanged and the side as the short token

#### Scenario: German chip
- **WHEN** the user stores L4, FRS, and right and the language is German
- **THEN** the chip SHALL read "L4 FRS re"

### Requirement: Dictation test strings
Every dictation-test string, including model availability and store-open failure, SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each dictation-test key has a translated German value and a translated English value

### Requirement: General exam strings
Every string added for the system grid, test rows, spinal chips, leading system, dysfunction rows, and the step status SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value
