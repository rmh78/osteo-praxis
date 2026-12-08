# working-hypothesis Specification

## Purpose
The therapist's own working hypothesis ("These") at the end of step 3: dysfunctions linked to the symptoms,
primary versus secondary. Required before a case can be finished; never generated or suggested by the app.

## Requirements

### Requirement: Required working hypothesis
Step 3 SHALL end with a working-hypothesis section marked "school flow". A case SHALL NOT be finished while its hypothesis text is empty. Follow-ups SHALL show the previous hypothesis read-only and require at least a confirmation or an update.

#### Scenario: Required
- **WHEN** the hypothesis is empty and the user taps "Termin abschließen" or "Complete appointment"
- **THEN** finishing SHALL be blocked, the case SHALL stay open, and the screen SHALL show "Arbeitshypothese fehlt" or "Working hypothesis missing" at the hypothesis field

#### Scenario: Follow-up confirmation
- **WHEN** the user taps "unverändert / unchanged" on the previous hypothesis in a follow-up
- **THEN** the case SHALL store the confirmation with reference to the previous case and count as filled

### Requirement: Content structure
The hypothesis SHALL have required free text, dysfunction rows each ranked primary or secondary, and an optional time-order field. A new row SHALL NOT start with a rank selected.

#### Scenario: Primary and secondary
- **WHEN** the user adds one dysfunction as primary and another as secondary
- **THEN** both SHALL be stored with the rank the user chose

### Requirement: Dysfunction notation
Autocomplete for structure and pattern SHALL offer only the static catalog and custom entries the user saved. It SHALL NOT offer text taken from a case.

#### Scenario: Static autocomplete
- **WHEN** the user types "FR" in the pattern field
- **THEN** autocomplete SHALL offer "FRS" from the catalog and SHALL NOT offer a sentence that exists only in a case

### Requirement: No generated hypothesis
The app SHALL NOT propose, rank, or pre-fill a hypothesis or a dysfunction.

#### Scenario: Empty by default
- **WHEN** the hypothesis section opens for a new case
- **THEN** the text SHALL be empty and no dysfunction row SHALL be present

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
