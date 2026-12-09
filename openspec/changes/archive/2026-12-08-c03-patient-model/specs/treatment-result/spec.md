# Spec Delta

## ADDED Requirements

### Requirement: Treatment text and session change
Step 4 SHALL store a free-text treatment note and a change assessment for this session with the values better, same, worse, or not set, plus an optional note. The screen SHALL NOT offer a technique category list.

#### Scenario: Change stored
- **WHEN** the user writes a treatment note and selects better
- **THEN** both values SHALL be stored on the appointment
