# Spec Delta

## MODIFIED Requirements

### Requirement: Hypothesis required before completion
Step 3 SHALL end with a working hypothesis. The appointment SHALL NOT become completed while that text is empty. The hypothesis SHALL be text the user types or dictates. The app SHALL NOT propose, rank, or pre-fill a diagnosis or a hypothesis. The empty state of a new appointment SHALL show no hypothesis.

#### Scenario: Finish blocked
- **WHEN** the user taps "Abschließen" or "Complete" while the hypothesis is empty
- **THEN** the appointment stays open, Step 3 SHALL be shown at the hypothesis field, and the screen SHALL show "Arbeitshypothese fehlt" or "Working hypothesis missing"

#### Scenario: Finish allowed
- **WHEN** the hypothesis contains the user's own text and the user taps "Complete"
- **THEN** the status SHALL become completed
