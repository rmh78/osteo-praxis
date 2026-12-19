# Spec Delta

## MODIFIED Requirements

### Requirement: Four steps
A case SHALL be documented in four steps shown as a single-row stepper with status (empty / in progress / done):
1 Anamnesis, 2 Inspection, 3 General exam, 4 Treatment & close. The user SHALL be able to move freely between
steps 1–3 at any time; autosave SHALL persist input ≤ 1 s after the last edit. The stepper SHALL NOT repeat a second title for the current step.

#### Scenario: Navigate steps
- **WHEN** the user taps step 3 in the stepper during step 1
- **THEN** step 3 SHALL open and step 1 input SHALL already be persisted

### Requirement: Appointment owns the documentation
Every documentation field for a visit SHALL belong to one appointment of one patient. The user SHALL open a visit only by selecting a patient and then an appointment, or by tapping "Create appointment now". That action SHALL set the start to the current date and time and the status to in progress. A planned appointment SHALL keep the status planned until the user changes it. Status values SHALL be planned, in progress, and completed. The appointment screen SHALL show the patient name as the navigation title and the date and status in the toolbar chrome. Date and status SHALL be editable from a toolbar popover. Delete SHALL live in an overflow control and SHALL ask for confirmation.

#### Scenario: Create appointment now
- **WHEN** the user taps "Create appointment now" for a patient with no appointment
- **THEN** an in-progress appointment starting now SHALL open on step 1, and it SHALL be marked as a first appointment

#### Scenario: Delete patient
- **WHEN** the user deletes a patient who has appointments
- **THEN** those appointments SHALL be deleted with the patient

#### Scenario: Delete appointment
- **WHEN** the user deletes one appointment
- **THEN** the patient and the other appointments SHALL remain

#### Scenario: Edit date from the toolbar
- **WHEN** the user opens the date and status control in the appointment toolbar
- **THEN** the date picker and status control SHALL be available without a permanent metadata form on the canvas

### Requirement: Gates before treatment and completion
Step 4 SHALL stay locked until the safety checklist of this case is complete (see safety-checklist). Tapping
Step 4 while that checklist is incomplete SHALL show the checklist in place and SHALL keep the treatment
fields hidden. Completing the checklist SHALL unlock Step 4 immediately. The case SHALL NOT be finished until
the working hypothesis is filled (see working-hypothesis). Both gates SHALL check completeness only and SHALL
NOT evaluate content.

#### Scenario: Finish blocked without hypothesis
- **WHEN** the user taps "Abschließen" or "Complete" while the working hypothesis is empty
- **THEN** the app SHALL keep the case open, show Step 3 at the hypothesis field, and show "Arbeitshypothese fehlt" or "Working hypothesis missing"

#### Scenario: Treatment locked
- **WHEN** the user taps step 4 and the safety checklist is incomplete
- **THEN** the app SHALL show the checklist and SHALL NOT show the treatment fields

#### Scenario: Treatment unlocks
- **WHEN** the checklist becomes complete while step 4 is showing the checklist
- **THEN** the treatment fields SHALL appear
