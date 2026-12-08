# treatment-result Specification

## Purpose
Step 4: what was treated and why (school point 5) and the closing conversation with the patient (school point 6),
plus the app's change assessment and optional pain scale.

## Requirements

### Requirement: Change assessment (app addition)
Step 4 SHALL offer a change assessment for this session with the values better, same, and worse, or no selection, plus an optional note.

#### Scenario: Values
- **WHEN** the user opens step 4
- **THEN** the change control offers better, same, and worse, and it can be left unset

### Requirement: Treatment text and session change
Step 4 SHALL store a free-text treatment note and a change assessment for this session with the values better, same, worse, or not set, plus an optional note. The screen SHALL NOT offer a technique category list.

#### Scenario: Change stored
- **WHEN** the user writes a treatment note and selects better
- **THEN** both values SHALL be stored on the appointment
