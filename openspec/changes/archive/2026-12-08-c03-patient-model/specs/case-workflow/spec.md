# Spec Delta

## ADDED Requirements

### Requirement: Appointment owns the documentation
Every documentation field for a visit SHALL belong to one appointment of one patient. The user SHALL open a visit only by selecting a patient and then an appointment, or by tapping "Create appointment now". That action SHALL set the start to the current date and time and the status to in progress. A planned appointment SHALL keep the status planned until the user changes it. Status values SHALL be planned, in progress, and completed.

#### Scenario: Create appointment now
- **WHEN** the user taps "Create appointment now" for a patient with no appointment
- **THEN** an in-progress appointment starting now SHALL open on step 1, and it SHALL be marked as a first appointment

#### Scenario: Delete patient
- **WHEN** the user deletes a patient who has appointments
- **THEN** those appointments SHALL be deleted with the patient

#### Scenario: Delete appointment
- **WHEN** the user deletes one appointment
- **THEN** the patient and the other appointments SHALL remain

### Requirement: Four steps, three phases
The appointment screen SHALL show four steps. Step 1 anamnesis and step 2 visual findings and the examination text of step 3 SHALL be phase 1. The working hypothesis on step 3 SHALL be phase 2. Step 4 SHALL be phase 3. The user SHALL be able to move between the steps. Step 2 SHALL be a text field and SHALL say that a body sketch comes later.

#### Scenario: Move to therapy
- **WHEN** the user taps step 4
- **THEN** the treatment text and the change assessment SHALL be visible
