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

### Requirement: Eight anamnesis fields stay labeled
Phase 1 SHALL show the existing field name above each of the eight anamnesis fields. The name SHALL stay visible when the field is empty, typed, dictated, or showing a proposal. That name SHALL be the field's accessibility label. A typed value that the osteopath owns SHALL be captioned "Deine Eingabe" in German and "Your entry" in English. A pending proposal SHALL be captioned "Vorschlag aus Diktat" in German and "Dictation proposal" in English.

#### Scenario: Empty field in German
- **WHEN** phase 1 is open in German and a field has no text
- **THEN** the field name is visible, including "Seit wann" for since-when

#### Scenario: Empty field in English
- **WHEN** phase 1 is open in English and a field has no text
- **THEN** the field name is visible, including "Since when"

#### Scenario: Typed value and proposal
- **WHEN** a field keeps the osteopath's text and shows a proposal
- **THEN** the field name, "Deine Eingabe" or "Your entry", and "Vorschlag aus Diktat" or "Dictation proposal" are all visible
