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
Notation (FRS, NSR, HVT, SSB, Barré) SHALL be identical in both languages.

#### Scenario: EN UI
- **WHEN** the UI language is English
- **THEN** "C4 FRS re" SHALL be shown as "C4 FRS right" (side translated, pattern not)

### Requirement: Dictation test strings
Every dictation-test string, including model availability and store-open failure, SHALL have German and English text in the string catalog.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each dictation-test key has a translated German value and a translated English value
