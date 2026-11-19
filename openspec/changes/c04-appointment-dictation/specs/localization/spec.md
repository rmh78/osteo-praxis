# Spec Delta

## ADDED Requirements

### Requirement: Appointment dictation and archive strings
Every string added for appointment dictation, dictated captions, offers, model unavailable, microphone denied, archive, unarchive, and confirmed delete SHALL have German and English text. Existing keys SHALL be reused when the wording already exists.

#### Scenario: Catalog check
- **WHEN** the string catalog check runs
- **THEN** each of those keys has a translated German value and a translated English value

#### Scenario: Dictated caption
- **WHEN** a field is dictated and the system language is German
- **THEN** the caption reads Diktiert

#### Scenario: Dictated caption in English
- **WHEN** a field is dictated and the system language is English
- **THEN** the caption reads Dictated
