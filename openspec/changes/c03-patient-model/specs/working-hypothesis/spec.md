# Spec Delta

## ADDED Requirements

### Requirement: Hypothesis required before completion
The appointment SHALL NOT become completed while the working hypothesis is empty. The hypothesis SHALL be text the user types or dictates. The app SHALL NOT propose, rank, or pre-fill a diagnosis. The empty state of a new appointment SHALL show no hypothesis.

#### Scenario: Finish blocked
- **WHEN** the user taps "Complete appointment" while the hypothesis is empty
- **THEN** the appointment stays open, the examination step SHALL be shown, and the screen SHALL show "Arbeitshypothese fehlt" or "Working hypothesis missing"

#### Scenario: Finish allowed
- **WHEN** the hypothesis contains the user's own text and the user taps "Complete appointment"
- **THEN** the status SHALL become completed

### Requirement: Follow-up shows the previous anamnesis
A follow-up appointment SHALL copy the previous appointment's anamnesis into a read-only reference and SHALL show an editable "update since last time" field. The copy SHALL NOT be written into the editable anamnesis fields.

#### Scenario: Second appointment
- **WHEN** the user creates an appointment for a patient who already has one
- **THEN** the new appointment SHALL show the previous chief complaint as read-only text, the update field SHALL be empty, and the editable chief complaint SHALL be empty
