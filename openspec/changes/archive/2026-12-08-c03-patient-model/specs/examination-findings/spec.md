# Spec Delta

## ADDED Requirements

### Requirement: C03 anamnesis fields stay editable
Step 1 SHALL show chief complaint, since when, trigger, localisation, pain intensity, character, aggravating factors, relieving factors, and a free-text anamnesis note. Each field SHALL be editable in place. Step 3 SHALL show a general examination note and the main symptom.

#### Scenario: Edit a dictated field
- **WHEN** a field already contains text
- **THEN** the user SHALL be able to change that text without recording again

### Requirement: Visual findings text
Step 2 SHALL store visual findings as text. It SHALL NOT store a body sketch in this change.

#### Scenario: Placeholder
- **WHEN** the user opens step 2
- **THEN** the screen SHALL explain that a body sketch comes later and SHALL offer a text field
